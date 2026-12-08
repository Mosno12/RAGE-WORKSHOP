//! Hybrid CPU topology detection (Intel P-core / E-core) and background
//! thread placement.
//!
//! Uses minimal `kernel32` FFI directly so every workspace crate can share
//! hybrid-core queries and E-core offloading with zero extra dependencies.

use std::sync::OnceLock;

/// Opt-out switch (`LARP_BG_ECORES`, default ON; set `0`/`off`/`false`/`no` to
/// disable pinning background threads to hybrid E-cores).
pub fn bg_ecores_enabled() -> bool {
    static ON: OnceLock<bool> = OnceLock::new();
    *ON.get_or_init(|| flag_on(std::env::var_os("LARP_BG_ECORES").as_deref()))
}

fn flag_on(value: Option<&std::ffi::OsStr>) -> bool {
    value
        .and_then(|v| v.to_str())
        .map(str::trim)
        .is_none_or(|v| {
            v != "0"
                && !v.eq_ignore_ascii_case("off")
                && !v.eq_ignore_ascii_case("false")
                && !v.eq_ignore_ascii_case("no")
        })
}

/// Detected single-group hybrid topology (present only when cores have more
/// than one efficiency class within the process affinity mask).
#[derive(Debug, Clone, PartialEq, Eq)]
struct HybridTopology {
    pcore_masks: Vec<usize>,
    ecore_count: usize,
    pcore_mask: usize,
    ecore_mask: usize,
}

fn classify_cores(cores: &[(u8, u64)], allowed: u64) -> Option<HybridTopology> {
    let mut visible: Vec<(u8, u64)> = cores
        .iter()
        .filter_map(|&(class, mask)| {
            let masked = mask & allowed;
            (masked != 0).then_some((class, masked))
        })
        .collect();
    if visible.is_empty() {
        return None;
    }
    let min_class = visible.iter().map(|c| c.0).min()?;
    let max_class = visible.iter().map(|c| c.0).max()?;
    if min_class == max_class {
        return None;
    }
    visible.sort_unstable_by_key(|c| c.1.trailing_zeros());
    let mut pcore_masks = Vec::new();
    let mut pcore_mask = 0u64;
    let mut ecore_mask = 0u64;
    let mut ecore_count = 0usize;
    for (class, mask) in visible {
        if class == max_class {
            pcore_masks.push(mask as usize);
            pcore_mask |= mask;
        } else {
            ecore_count += 1;
            ecore_mask |= mask;
        }
    }
    if pcore_mask == 0 || ecore_mask == 0 {
        return None;
    }
    Some(HybridTopology {
        pcore_masks,
        ecore_count,
        pcore_mask: pcore_mask as usize,
        ecore_mask: ecore_mask as usize,
    })
}

#[cfg(windows)]
mod sys {
    use std::ffi::c_void;

    pub(super) const RELATION_PROCESSOR_CORE: u32 = 0;
    pub(super) const THREAD_PRIORITY_BELOW_NORMAL: i32 = -1;
    // `THREAD_INFORMATION_CLASS::ThreadPowerThrottling` (`processthreadsapi.h`).
    const THREAD_POWER_THROTTLING: u32 = 3;
    const THREAD_POWER_THROTTLING_CURRENT_VERSION: u32 = 1;
    const THREAD_POWER_THROTTLING_EXECUTION_SPEED: u32 = 0x1;

    #[repr(C)]
    struct ThreadPowerThrottlingState {
        version: u32,
        control_mask: u32,
        state_mask: u32,
    }

    #[link(name = "kernel32")]
    unsafe extern "system" {
        pub(super) fn GetCurrentProcess() -> *mut c_void;
        pub(super) fn GetCurrentThread() -> *mut c_void;
        pub(super) fn GetProcessAffinityMask(
            process: *mut c_void,
            process_mask: *mut usize,
            system_mask: *mut usize,
        ) -> i32;
        pub(super) fn SetThreadAffinityMask(thread: *mut c_void, mask: usize) -> usize;
        pub(super) fn SetThreadPriority(thread: *mut c_void, priority: i32) -> i32;
        pub(super) fn SetThreadInformation(
            thread: *mut c_void,
            class: u32,
            info: *const c_void,
            size: u32,
        ) -> i32;
        pub(super) fn GetLogicalProcessorInformationEx(
            relationship: u32,
            buffer: *mut u8,
            returned_length: *mut u32,
        ) -> i32;
    }

    fn read_le(bytes: &[u8], at: usize, len: usize) -> u64 {
        bytes[at..at + len]
            .iter()
            .rev()
            .fold(0u64, |acc, &b| (acc << 8) | u64::from(b))
    }

    pub(super) fn detect_hybrid() -> Option<super::HybridTopology> {
        // SAFETY: querying our own process affinity mask into stack locals.
        let (mut allowed, mut system) = (0usize, 0usize);
        if unsafe { GetProcessAffinityMask(GetCurrentProcess(), &mut allowed, &mut system) } == 0
            || allowed == 0
        {
            return None;
        }
        let mut len = 0u32;
        // SAFETY: size query with null output pointer.
        let _ = unsafe {
            GetLogicalProcessorInformationEx(
                RELATION_PROCESSOR_CORE,
                std::ptr::null_mut(),
                &mut len,
            )
        };
        if len == 0 {
            return None;
        }
        // Aligned 8-byte buffer for GROUP_AFFINITY entries.
        let mut words = vec![0u64; (len as usize).div_ceil(8)];
        // SAFETY: `words` is 8-byte aligned and holds at least `len` bytes.
        let ok = unsafe {
            GetLogicalProcessorInformationEx(
                RELATION_PROCESSOR_CORE,
                words.as_mut_ptr().cast(),
                &mut len,
            )
        };
        if ok == 0 {
            return None;
        }
        let bytes: Vec<u8> = words
            .iter()
            .flat_map(|w| w.to_le_bytes())
            .take(len as usize)
            .collect();
        // `SYSTEM_LOGICAL_PROCESSOR_INFORMATION_EX` for `RelationProcessorCore`
        // with 1 group: relation (0..4), size (4..8), flags (8),
        // efficiency_class (9), group_count (30..32), mask (32..40), group (40..42).
        const ENTRY_MIN: usize = 48;
        let mut cores = Vec::new();
        let mut at = 0usize;
        while at + 8 <= bytes.len() {
            let rel = read_le(&bytes, at, 4) as u32;
            let size = read_le(&bytes, at + 4, 4) as usize;
            if size < 8 || at + size > bytes.len() {
                return None;
            }
            if rel == RELATION_PROCESSOR_CORE {
                if size < ENTRY_MIN {
                    return None;
                }
                let entry = &bytes[at..at + size];
                if read_le(entry, 30, 2) != 1 || read_le(entry, 40, 2) != 0 {
                    return None;
                }
                cores.push((entry[9], read_le(entry, 32, 8)));
            }
            at += size;
        }
        super::classify_cores(&cores, allowed as u64)
    }

    pub(super) fn apply_pin(mask: usize, lower_priority: bool) {
        // SAFETY: pseudo-handle of the calling thread; `mask` lies inside the
        // process affinity mask from `GetProcessAffinityMask`.
        unsafe {
            let thread = GetCurrentThread();
            let _ = SetThreadAffinityMask(thread, mask);
            if lower_priority {
                let _ = SetThreadPriority(thread, THREAD_PRIORITY_BELOW_NORMAL);
            }
        }
    }

    pub(super) unsafe fn set_thread_qos(thread: *mut c_void, eco: bool) -> bool {
        let state = ThreadPowerThrottlingState {
            version: THREAD_POWER_THROTTLING_CURRENT_VERSION,
            control_mask: THREAD_POWER_THROTTLING_EXECUTION_SPEED,
            state_mask: if eco { THREAD_POWER_THROTTLING_EXECUTION_SPEED } else { 0 },
        };
        // SAFETY: caller guarantees `thread` is a valid handle or pseudo-handle
        // with `THREAD_SET_INFORMATION`; `state` is 12-byte POD outliving call.
        unsafe {
            SetThreadInformation(
                thread,
                THREAD_POWER_THROTTLING,
                (&raw const state).cast(),
                std::mem::size_of::<ThreadPowerThrottlingState>() as u32,
            ) != 0
        }
    }

    pub(super) fn set_current_thread_qos(eco: bool) -> bool {
        // SAFETY: pseudo-handle of the calling thread always has full rights.
        unsafe { set_thread_qos(GetCurrentThread(), eco) }
    }
}

#[cfg(not(windows))]
mod sys {
    pub(super) fn detect_hybrid() -> Option<super::HybridTopology> {
        None
    }

    pub(super) fn apply_pin(_mask: usize, _lower_priority: bool) {}

    pub(super) unsafe fn set_thread_qos(_thread: *mut std::ffi::c_void, _eco: bool) -> bool {
        false
    }

    pub(super) fn set_current_thread_qos(_eco: bool) -> bool {
        false
    }
}

fn topology() -> Option<&'static HybridTopology> {
    static TOPO: OnceLock<Option<HybridTopology>> = OnceLock::new();
    TOPO.get_or_init(sys::detect_hybrid).as_ref()
}

/// Number of physical performance cores (P-cores) on a hybrid CPU (e.g. `Some(6)`
/// on an i5-13400F 6P+4E), or `None` on a uniform / non-hybrid CPU.
pub fn pcore_count() -> Option<usize> {
    topology().map(|t| t.pcore_masks.len())
}

/// Number of physical efficiency cores (E-cores) on a hybrid CPU (e.g. `Some(4)`
/// on an i5-13400F 6P+4E), or `None` on a uniform / non-hybrid CPU.
pub fn ecore_count() -> Option<usize> {
    topology().map(|t| t.ecore_count)
}

/// Logical-processor affinity mask of the hybrid E-cores within the process
/// affinity mask, or `None` on a non-hybrid CPU.
pub fn ecore_mask() -> Option<usize> {
    topology().map(|t| t.ecore_mask)
}

/// Logical-processor affinity mask of the hybrid P-cores within the process
/// affinity mask, or `None` on a non-hybrid CPU.
pub fn pcore_mask() -> Option<usize> {
    topology().map(|t| t.pcore_mask)
}

/// Per-physical-P-core logical-processor masks (empty on a non-hybrid CPU).
pub fn pcore_masks() -> &'static [usize] {
    topology().map_or(&[], |t| t.pcore_masks.as_slice())
}

/// Pins the current thread to the hybrid E-cores (when `LARP_BG_ECORES` is on,
/// the default) and lowers its priority to `THREAD_PRIORITY_BELOW_NORMAL`.
/// Safe no-op on non-hybrid CPUs or when `LARP_BG_ECORES=0`.
pub fn pin_background_thread(_label: &str) {
    if !bg_ecores_enabled() {
        return;
    }
    if let Some(mask) = ecore_mask() {
        sys::apply_pin(mask, true);
    }
}

/// Pins the current thread to the hybrid E-cores (when `LARP_BG_ECORES` is on,
/// the default) without changing its thread priority (for audio/texture helpers
/// that manage their own priority). Safe no-op on non-hybrid CPUs.
pub fn pin_background_thread_normal(_label: &str) {
    if !bg_ecores_enabled() {
        return;
    }
    if let Some(mask) = ecore_mask() {
        sys::apply_pin(mask, false);
    }
}

/// Pins an idle/housekeeping thread to hybrid E-cores (when `LARP_BG_ECORES` is
/// on, the default), lowers its priority to `THREAD_PRIORITY_BELOW_NORMAL`, and
/// enables Windows 11 `EcoQoS` (`THREAD_POWER_THROTTLING_EXECUTION_SPEED`) so it
/// does not draw from the package P-core turbo power budget.
///
/// Only use on low-urgency housekeeping threads (`cpu-prof`, sweepers, reapers,
/// trimmers). Never use on `dstorage`, `texevents`, audio (`xma`/`apu`/`dsp`),
/// or active PSO compile workers.
pub fn pin_background_thread_eco(_label: &str) {
    if bg_ecores_enabled()
        && let Some(mask) = ecore_mask()
    {
        sys::apply_pin(mask, true);
    }
    let _ = sys::set_current_thread_qos(true);
}

/// Marks the current thread `HighQoS` (`ControlMask = EXECUTION_SPEED`,
/// `StateMask = 0`) so Windows 11 Dynamic QoS / Intel Thread Director avoids
/// downclocking or core-parking P-core threads in borderless mode.
pub fn set_thread_high_qos() {
    let _ = sys::set_current_thread_qos(false);
}

/// Marks a Win32 thread handle `HighQoS` (`ControlMask = EXECUTION_SPEED`,
/// `StateMask = 0`). Returns `false` if the host refuses or does not support it.
///
/// # Safety
/// `thread` must be a valid Win32 thread handle (or `GetCurrentThread()`
/// pseudo-handle) with `THREAD_SET_INFORMATION` access.
pub unsafe fn set_thread_high_qos_handle(thread: *mut std::ffi::c_void) -> bool {
    // SAFETY: forwarded to `sys::set_thread_qos` with caller's invariants.
    unsafe { sys::set_thread_qos(thread, false) }
}

/// Marks a Win32 thread handle `EcoQoS` (`ControlMask = EXECUTION_SPEED`,
/// `StateMask = EXECUTION_SPEED`). Returns `false` if the host refuses or does
/// not support it.
///
/// # Safety
/// `thread` must be a valid Win32 thread handle (or `GetCurrentThread()`
/// pseudo-handle) with `THREAD_SET_INFORMATION` access.
pub unsafe fn set_thread_eco_qos_handle(thread: *mut std::ffi::c_void) -> bool {
    // SAFETY: forwarded to `sys::set_thread_qos` with caller's invariants.
    unsafe { sys::set_thread_qos(thread, true) }
}

#[cfg(test)]
mod tests {
    use super::*;
    use std::ffi::OsStr;

    #[test]
    fn flag_defaults_on_and_disables_cleanly() {
        assert!(flag_on(None));
        assert!(flag_on(Some(OsStr::new("1"))));
        assert!(flag_on(Some(OsStr::new("on"))));
        assert!(flag_on(Some(OsStr::new(""))));
        for off in ["0", "off", "OFF", "false", "no", " 0 ", "\toff\r\n"] {
            assert!(!flag_on(Some(OsStr::new(off))), "{off:?} should disable");
        }
    }

    #[test]
    fn classifies_6p_4e_raptor_lake_topology() {
        let cores = [
            (1, 0b0000_0000_0000_0011u64),
            (1, 0b0000_0000_0000_1100),
            (1, 0b0000_0000_0011_0000),
            (1, 0b0000_0000_1100_0000),
            (1, 0b0000_0011_0000_0000),
            (1, 0b0000_1100_0000_0000),
            (0, 0b0001_0000_0000_0000),
            (0, 0b0010_0000_0000_0000),
            (0, 0b0100_0000_0000_0000),
            (0, 0b1000_0000_0000_0000),
        ];
        let topo = classify_cores(&cores, 0xFFFF).expect("hybrid 6P+4E");
        assert_eq!(topo.pcore_masks.len(), 6);
        assert_eq!(topo.ecore_count, 4);
        assert_eq!(topo.pcore_mask, 0x0FFF);
        assert_eq!(topo.ecore_mask, 0xF000);
    }

    #[test]
    fn uniform_cpu_returns_none() {
        let uniform = [(0, 0x3u64), (0, 0xC), (0, 0x30), (0, 0xC0)];
        assert!(classify_cores(&uniform, 0xFF).is_none());
    }

    #[test]
    fn process_affinity_subset_masks_out_unusable_ecores() {
        let cores = [(1, 0x3u64), (1, 0xC), (0, 0x10), (0, 0x20)];
        // Process pinned to P-cores only -> not hybrid for this process.
        assert!(classify_cores(&cores, 0xF).is_none());
        // Process has 1 E-core available.
        let topo = classify_cores(&cores, 0x1F).expect("partial E-core subset");
        assert_eq!(topo.pcore_masks.len(), 2);
        assert_eq!(topo.ecore_count, 1);
        assert_eq!(topo.ecore_mask, 0x10);
    }
}
