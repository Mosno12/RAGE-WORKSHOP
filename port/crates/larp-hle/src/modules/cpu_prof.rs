//! Zero-per-frame-overhead 30s OS per-thread CPU profiler (`LARP_HOSTMEM_LOG=1`
//! or `LARP_CPU_PROFILE=1`), optional `LARP_RIP_PROFILE=1` instruction-pointer
//! (`Rip`) hot-spot sampler, and NVIDIA/D3D background driver thread E-core
//! pinner (`LARP_PIN_DRIVER_ECORES`, default ON on hybrid CPUs).
//!
//! Runs on a single E-core background timer thread (`larp-cpu-prof`) that:
//! - Sweeps every 5s for the first 60s (then every 30s) when
//!   `LARP_PIN_DRIVER_ECORES=1` to pin `D3D Background Thread*` (and low-prio
//!   `NV*` shader compiler threads) onto efficiency cores (`12-15`), reclaiming
//!   P-cores for title rendering & recording.
//! - Logs one concise `INFO` block every 30s when `LARP_HOSTMEM_LOG=1`,
//!   `LARP_CPU_PROFILE=1`, or `LARP_RIP_PROFILE=1` showing total cores consumed
//!   and the top 16 busiest threads (`tid`, `name`, `prio`, `cpu%`, `user_ms/s`,
//!   `kern_ms/s`, `ideal_cpu`). Adds 0 ns to title/render/submit hot paths.
//! - When `LARP_RIP_PROFILE=1` is explicitly enabled (default OFF, decoupled
//!   from `LARP_CPU_PROFILE=1` so CPU profiling never injects `SuspendThread`
//!   hitches every 300 ms), samples active `prio >= 0` threads every 300 ms via
//!   a deadlock-free `SuspendThread` -> `GetThreadContext` -> `ResumeThread`
//!   window, buckets `Rip` at 64-byte granularity, resolves against host DLLs
//!   and the manually-mapped Xbox `title` image, and logs the top 12 hot buckets
//!   every 30s alongside `process_cpu`.

use std::collections::{HashMap, HashSet};
use std::ffi::c_void;
use std::sync::{Once, OnceLock};
use std::time::{Duration, Instant};

use windows_sys::Win32::Foundation::{
    CloseHandle, FILETIME, HANDLE, HMODULE, INVALID_HANDLE_VALUE, LocalFree,
};
use windows_sys::Win32::System::Diagnostics::Debug::{CONTEXT, GetThreadContext};
use windows_sys::Win32::System::LibraryLoader::{GetModuleHandleA, GetProcAddress};
use windows_sys::Win32::System::ProcessStatus::{
    K32EnumProcessModules, K32GetModuleBaseNameW, K32GetModuleInformation, MODULEINFO,
};
use windows_sys::Win32::System::Threading::{
    GetCurrentProcess, GetCurrentProcessId, GetCurrentThreadId, GetThreadPriority, GetThreadTimes,
    OpenThread, ResumeThread, SuspendThread, THREAD_QUERY_LIMITED_INFORMATION,
};
use windows_sys::core::BOOL;

const TH32CS_SNAPTHREAD: u32 = 0x0000_0004;
const THREAD_SUSPEND_RESUME: u32 = 0x0002;
const THREAD_GET_CONTEXT: u32 = 0x0008;
const THREAD_SET_INFORMATION: u32 = 0x0020;
const THREAD_QUERY_INFORMATION: u32 = 0x0040;
/// `CONTEXT_AMD64 (0x0010_0000) | CONTEXT_CONTROL (0x0000_0001)` — reads only
/// control registers (`Rip`, `Rsp`, `SegCs`, `EFlags`) for minimal overhead.
const CONTEXT_CONTROL_AMD64: u32 = 0x0010_0001;

const FAST_SWEEP_INTERVAL: Duration = Duration::from_secs(5);
const FAST_SWEEP_WINDOW: Duration = Duration::from_secs(60);
const REPORT_INTERVAL: Duration = Duration::from_secs(30);
const RIP_SAMPLE_INTERVAL: Duration = Duration::from_millis(300);
const TOP_THREADS: usize = 16;
const TOP_RIP_BUCKETS: usize = 12;
const RIP_BUCKET_ALIGN_MASK: u64 = !63u64;

#[repr(C)]
#[derive(Clone, Copy)]
struct ThreadEntry32 {
    dw_size: u32,
    cnt_usage: u32,
    th32_thread_id: u32,
    th32_owner_process_id: u32,
    tp_base_pri: i32,
    tp_delta_pri: i32,
    dw_flags: u32,
}

#[repr(C)]
#[derive(Clone, Copy, Default)]
struct ProcessorNumber {
    group: u16,
    number: u8,
    reserved: u8,
}

#[link(name = "kernel32")]
unsafe extern "system" {
    fn CreateToolhelp32Snapshot(flags: u32, process_id: u32) -> HANDLE;
    fn Thread32First(snapshot: HANDLE, entry: *mut ThreadEntry32) -> BOOL;
    fn Thread32Next(snapshot: HANDLE, entry: *mut ThreadEntry32) -> BOOL;
    fn GetThreadIdealProcessorEx(thread: HANDLE, ideal: *mut ProcessorNumber) -> BOOL;
    fn SetThreadAffinityMask(thread: HANDLE, mask: usize) -> usize;
}

type GetThreadDescriptionFn = unsafe extern "system" fn(HANDLE, *mut *mut u16) -> i32;

fn get_thread_description_fn() -> Option<GetThreadDescriptionFn> {
    static FN: OnceLock<Option<GetThreadDescriptionFn>> = OnceLock::new();
    *FN.get_or_init(|| {
        // SAFETY: `kernel32.dll` is always loaded in every Win32 process; symbol
        // name is NUL-terminated ASCII.
        let module = unsafe { GetModuleHandleA(c"kernel32.dll".as_ptr().cast()) };
        if module.is_null() {
            return None;
        }
        // SAFETY: valid module handle and NUL-terminated symbol name.
        let proc = unsafe { GetProcAddress(module, c"GetThreadDescription".as_ptr().cast()) }?;
        // SAFETY: Win32 `GetThreadDescription` has signature `HRESULT(HANDLE, PWSTR*)`.
        Some(unsafe { std::mem::transmute::<unsafe extern "system" fn() -> isize, GetThreadDescriptionFn>(proc) })
    })
}

fn env_true(name: &str) -> bool {
    std::env::var(name).ok().is_some_and(|v| {
        matches!(
            v.trim().to_ascii_lowercase().as_str(),
            "1" | "on" | "true" | "yes"
        )
    })
}

fn parse_bool_default_on(raw: Option<&str>) -> bool {
    raw.is_none_or(|v| {
        !matches!(
            v.trim().to_ascii_lowercase().as_str(),
            "0" | "off" | "false" | "no"
        )
    })
}

/// Whether `LARP_CPU_PROFILE=1` is active (default `false`; 0 ns when off).
pub(crate) fn cpu_profile_enabled() -> bool {
    static ON: OnceLock<bool> = OnceLock::new();
    *ON.get_or_init(|| env_true("LARP_CPU_PROFILE"))
}

fn parse_rip_profile(rip_env: Option<&str>) -> bool {
    rip_env.is_some_and(|v| {
        matches!(
            v.trim().to_ascii_lowercase().as_str(),
            "1" | "on" | "true" | "yes"
        )
    })
}

/// Whether `LARP_RIP_PROFILE=1` instruction-pointer sampling is active
/// (default `false`; strictly decoupled from `LARP_CPU_PROFILE=1` so CPU
/// profiling never stalls title threads with `SuspendThread` every 300 ms).
fn rip_profile_enabled() -> bool {
    static ON: OnceLock<bool> = OnceLock::new();
    *ON.get_or_init(|| parse_rip_profile(std::env::var("LARP_RIP_PROFILE").ok().as_deref()))
}

/// Whether the 30s OS per-thread CPU profiler should emit reports
/// (`LARP_HOSTMEM_LOG=1`, `LARP_CPU_PROFILE=1`, or `LARP_RIP_PROFILE=1`).
fn profiler_enabled() -> bool {
    static ON: OnceLock<bool> = OnceLock::new();
    *ON.get_or_init(|| cpu_profile_enabled() || rip_profile_enabled() || env_true("LARP_HOSTMEM_LOG"))
}

/// When an E-core mask has at least 4 logical CPUs, keeps only the upper half
/// of set bits (e.g. `0xf000` -> `0xc000`, CPUs 14-15) so the lower E-cores
/// (e.g. 12-13) stay dedicated to `dstorage` decompression and `texevents`.
/// When fewer than 4 set bits are present, returns `ecore_mask` unchanged.
fn narrow_driver_ecore_mask(ecore_mask: usize) -> usize {
    let bits = ecore_mask.count_ones();
    if bits < 4 {
        return ecore_mask;
    }
    let drop_low = bits - (bits / 2);
    let mut m = ecore_mask;
    for _ in 0..drop_low {
        m &= m - 1;
    }
    m
}

fn parse_hex_mask(raw: &str) -> Option<usize> {
    let s = raw.trim();
    let hex = s
        .strip_prefix("0x")
        .or_else(|| s.strip_prefix("0X"))
        .unwrap_or(s);
    usize::from_str_radix(hex, 16).ok().filter(|&m| m != 0)
}

/// Target E-core affinity mask for `LARP_PIN_DRIVER_ECORES` (default ON on
/// hybrid CPUs where an E-core mask is present; `0`/`off` disables; optional
/// `LARP_DRIVER_ECORE_MASK=0x...` hex override).
fn driver_ecore_mask() -> Option<usize> {
    static MASK: OnceLock<Option<usize>> = OnceLock::new();
    *MASK.get_or_init(|| {
        let on = parse_bool_default_on(std::env::var("LARP_PIN_DRIVER_ECORES").ok().as_deref());
        let mask = if on {
            std::env::var("LARP_DRIVER_ECORE_MASK")
                .ok()
                .and_then(|v| parse_hex_mask(&v))
                .or_else(|| {
                    larp_core::cpu::ecore_mask()
                        .map(narrow_driver_ecore_mask)
                        .filter(|&m| m != 0)
                })
        } else {
            None
        };
        tracing::info!(
            on = mask.is_some(),
            mask = format_args!("{:#x}", mask.unwrap_or(0)),
            "driver_ecores: NVIDIA/D3D background thread E-core pinning (LARP_PIN_DRIVER_ECORES)"
        );
        mask
    })
}

/// True for driver-internal background shader-compiler threads that steal
/// P-cores during 3D play (`D3D Background Thread*` or low-priority `NV*`).
fn is_driver_background_thread(name: &str, prio: i32) -> bool {
    name.starts_with("D3D Background Thread")
        || (prio <= -2 && (name.starts_with("NV") || name.starts_with("nv")))
}

#[inline]
fn filetime_to_100ns(ft: FILETIME) -> u64 {
    (u64::from(ft.dwHighDateTime) << 32) | u64::from(ft.dwLowDateTime)
}

fn read_thread_name(handle: HANDLE) -> String {
    let Some(get_desc) = get_thread_description_fn() else {
        return String::new();
    };
    let mut ptr: *mut u16 = std::ptr::null_mut();
    // SAFETY: valid thread handle and out pointer; freed below via `LocalFree`.
    let hr = unsafe { get_desc(handle, &mut ptr) };
    if hr < 0 || ptr.is_null() {
        return String::new();
    }
    let name = {
        // SAFETY: `GetThreadDescription` returns a NUL-terminated UTF-16 string.
        let mut len = 0usize;
        while len < 256 && unsafe { *ptr.add(len) } != 0 {
            len += 1;
        }
        // SAFETY: `ptr[..len]` is valid UTF-16 code units.
        let slice = unsafe { std::slice::from_raw_parts(ptr, len) };
        String::from_utf16_lossy(slice)
    };
    // SAFETY: `GetThreadDescription` allocates with `LocalAlloc`.
    unsafe { LocalFree(ptr as *mut c_void) };
    name
}

#[derive(Clone, Debug)]
struct ThreadSample {
    tid: u32,
    name: String,
    prio: i32,
    ideal_cpu: Option<u32>,
    user_100ns: u64,
    kern_100ns: u64,
}

#[derive(Clone, Debug)]
struct ThreadDelta {
    tid: u32,
    name: String,
    prio: i32,
    ideal_cpu: Option<u32>,
    user_ms: f64,
    kern_ms: f64,
}

fn snapshot_process_threads() -> Vec<ThreadSample> {
    // SAFETY: plain query.
    let pid = unsafe { GetCurrentProcessId() };
    // SAFETY: valid Toolhelp snapshot flags.
    let snap = unsafe { CreateToolhelp32Snapshot(TH32CS_SNAPTHREAD, 0) };
    if snap.is_null() || snap == INVALID_HANDLE_VALUE {
        return Vec::new();
    }
    let mut out = Vec::with_capacity(64);
    let mut entry = ThreadEntry32 {
        dw_size: std::mem::size_of::<ThreadEntry32>() as u32,
        cnt_usage: 0,
        th32_thread_id: 0,
        th32_owner_process_id: 0,
        tp_base_pri: 0,
        tp_delta_pri: 0,
        dw_flags: 0,
    };
    // SAFETY: `entry.dw_size` is initialized to `size_of::<ThreadEntry32>()`.
    let mut ok = unsafe { Thread32First(snap, &mut entry) } != 0;
    while ok {
        if entry.th32_owner_process_id == pid {
            let tid = entry.th32_thread_id;
            // Request `THREAD_QUERY_INFORMATION` so `GetThreadIdealProcessorEx` succeeds;
            // fall back to `THREAD_QUERY_LIMITED_INFORMATION` if restricted.
            // SAFETY: queries info for a thread in our own process.
            let mut h = unsafe { OpenThread(THREAD_QUERY_INFORMATION, 0, tid) };
            if h.is_null() {
                // SAFETY: fallback limited query on our own process's thread.
                h = unsafe { OpenThread(THREAD_QUERY_LIMITED_INFORMATION, 0, tid) };
            }
            if !h.is_null() {
                let mut creation = FILETIME { dwLowDateTime: 0, dwHighDateTime: 0 };
                let mut exit = FILETIME { dwLowDateTime: 0, dwHighDateTime: 0 };
                let mut kernel = FILETIME { dwLowDateTime: 0, dwHighDateTime: 0 };
                let mut user = FILETIME { dwLowDateTime: 0, dwHighDateTime: 0 };
                // SAFETY: valid handle and out pointers.
                let times_ok = unsafe { GetThreadTimes(h, &mut creation, &mut exit, &mut kernel, &mut user) } != 0;
                if times_ok {
                    // SAFETY: valid thread handle.
                    let prio = unsafe { GetThreadPriority(h) };
                    let mut ideal = ProcessorNumber::default();
                    // SAFETY: valid thread handle and out pointer.
                    let ideal_cpu = (unsafe { GetThreadIdealProcessorEx(h, &mut ideal) } != 0)
                        .then(|| u32::from(ideal.group) * 64 + u32::from(ideal.number));
                    let name = read_thread_name(h);
                    out.push(ThreadSample {
                        tid,
                        name,
                        prio,
                        ideal_cpu,
                        user_100ns: filetime_to_100ns(user),
                        kern_100ns: filetime_to_100ns(kernel),
                    });
                }
                // SAFETY: handle returned by `OpenThread`.
                unsafe { CloseHandle(h) };
            }
        }
        // SAFETY: valid snapshot handle and initialized `entry`.
        ok = unsafe { Thread32Next(snap, &mut entry) } != 0;
    }
    // SAFETY: handle returned by `CreateToolhelp32Snapshot`.
    unsafe { CloseHandle(snap) };
    out
}

/// Pins any unpinned driver background threads (`D3D Background Thread*`,
/// low-prio `NV*`) found in `snap` to `ecore_mask`, pruning exited TIDs from
/// `pinned_tids`. Returns `(newly_pinned, failed)`.
fn pin_driver_threads(
    snap: &[ThreadSample],
    ecore_mask: usize,
    pinned_tids: &mut HashSet<u32>,
) -> (usize, usize) {
    // Prune exited TIDs so recycled thread IDs are re-checked if ever reused.
    let live: HashSet<u32> = snap.iter().map(|s| s.tid).collect();
    pinned_tids.retain(|tid| live.contains(tid));

    let mut newly = 0usize;
    let mut failed = 0usize;
    for s in snap {
        if pinned_tids.contains(&s.tid) || !is_driver_background_thread(&s.name, s.prio) {
            continue;
        }
        // `SetThreadAffinityMask` requires `THREAD_SET_INFORMATION` (`0x0020`).
        // SAFETY: opens a thread in our own process to bind its affinity mask.
        let h = unsafe {
            OpenThread(
                THREAD_SET_INFORMATION | THREAD_QUERY_LIMITED_INFORMATION,
                0,
                s.tid,
            )
        };
        if h.is_null() {
            failed += 1;
            continue;
        }
        // SAFETY: valid handle with `THREAD_SET_INFORMATION` and valid E-core mask.
        let prev = unsafe { SetThreadAffinityMask(h, ecore_mask) };
        if prev != 0 && s.name.starts_with("D3D Background Thread") {
            // SAFETY: `h` has `THREAD_SET_INFORMATION`; safe fallback if host
            // refuses `ThreadPowerThrottling` (`EcoQoS`).
            unsafe {
                let _ = larp_core::cpu::set_thread_eco_qos_handle(h);
            }
        }
        // SAFETY: handle returned by `OpenThread`.
        unsafe { CloseHandle(h) };
        if prev != 0 {
            pinned_tids.insert(s.tid);
            newly += 1;
        } else {
            failed += 1;
        }
    }
    (newly, failed)
}

fn compute_deltas(
    prev: &HashMap<u32, (u64, u64)>,
    current: &[ThreadSample],
) -> (Vec<ThreadDelta>, HashMap<u32, (u64, u64)>) {
    let mut next_prev = HashMap::with_capacity(current.len());
    let mut deltas = Vec::with_capacity(current.len());
    for s in current {
        let (pu, pk) = prev.get(&s.tid).copied().unwrap_or((0, 0));
        let du = s.user_100ns.saturating_sub(pu) as f64 / 10_000.0;
        let dk = s.kern_100ns.saturating_sub(pk) as f64 / 10_000.0;
        next_prev.insert(s.tid, (s.user_100ns, s.kern_100ns));
        deltas.push(ThreadDelta {
            tid: s.tid,
            name: s.name.clone(),
            prio: s.prio,
            ideal_cpu: s.ideal_cpu,
            user_ms: du,
            kern_ms: dk,
        });
    }
    deltas.sort_by(|a, b| {
        (b.user_ms + b.kern_ms)
            .partial_cmp(&(a.user_ms + a.kern_ms))
            .unwrap_or(std::cmp::Ordering::Equal)
            .then_with(|| a.tid.cmp(&b.tid))
    });
    (deltas, next_prev)
}

fn format_report(deltas: &[ThreadDelta], wall_s: f64) -> String {
    use std::fmt::Write;
    let wall_ms = (wall_s * 1000.0).max(1.0);
    let user_ms_total: f64 = deltas.iter().map(|d| d.user_ms).sum();
    let kern_ms_total: f64 = deltas.iter().map(|d| d.kern_ms).sum();
    let total_cores = (user_ms_total + kern_ms_total) / wall_ms;
    let user_cores = user_ms_total / wall_ms;
    let kern_cores = kern_ms_total / wall_ms;

    let mut msg = String::with_capacity(1024);
    let _ = write!(
        msg,
        "process_cpu: total_cores_used={total_cores:.2} user_cores={user_cores:.2} kern_cores={kern_cores:.2} threads={} wall_s={wall_s:.1}",
        deltas.len()
    );
    for d in deltas.iter().take(TOP_THREADS) {
        let tot_ms = d.user_ms + d.kern_ms;
        if tot_ms < 0.05 {
            break;
        }
        let cpu_pct = (tot_ms / wall_ms) * 100.0;
        let user_ms_s = d.user_ms / wall_s.max(0.001);
        let kern_ms_s = d.kern_ms / wall_s.max(0.001);
        let ideal = match d.ideal_cpu {
            Some(c) => format!("{c}"),
            None => "-".to_owned(),
        };
        let label = if d.name.is_empty() { "<unnamed>" } else { d.name.as_str() };
        let _ = write!(
            msg,
            "\n  tid={} name=\"{}\" prio={} cpu={cpu_pct:.1}% user={user_ms_s:.1}ms/s kern={kern_ms_s:.1}ms/s ideal_cpu={ideal}",
            d.tid, label, d.prio
        );
    }
    msg
}

#[repr(C, align(16))]
struct AlignedContext(CONTEXT);

/// Suspends `tid` for the minimum possible window, reads `Rip` into a
/// 16-byte-aligned stack `CONTEXT` with `CONTEXT_CONTROL_AMD64`, and
/// immediately resumes the thread.
///
/// Deadlock-safety invariant: between `SuspendThread` and `ResumeThread` there
/// are ZERO heap allocations, ZERO locks, ZERO logging calls, and ZERO module
/// queries. Even if `tid` holds the process heap lock, loader lock, or a
/// tracing mutex, sampling cannot deadlock.
fn sample_thread_rip(tid: u32) -> Option<u64> {
    // Never suspend ourselves.
    // SAFETY: plain query.
    if tid == unsafe { GetCurrentThreadId() } {
        return None;
    }
    // SAFETY: opens a thread in our own process to inspect its control context.
    let h = unsafe {
        OpenThread(
            THREAD_SUSPEND_RESUME | THREAD_GET_CONTEXT | THREAD_QUERY_LIMITED_INFORMATION,
            0,
            tid,
        )
    };
    if h.is_null() {
        return None;
    }
    // SAFETY: valid handle with `THREAD_SUSPEND_RESUME`; `tid != current`.
    let prev_suspend = unsafe { SuspendThread(h) };
    if prev_suspend == u32::MAX {
        // SAFETY: handle returned by `OpenThread`.
        unsafe { CloseHandle(h) };
        return None;
    }
    // SAFETY: `CONTEXT` is POD; zero-initialization plus `ContextFlags` is
    // required before `GetThreadContext`.
    let mut ctx: AlignedContext = unsafe { std::mem::zeroed() };
    ctx.0.ContextFlags = CONTEXT_CONTROL_AMD64;
    // SAFETY: `ctx.0` is 16-byte aligned and valid for the call duration.
    let ok = unsafe { GetThreadContext(h, &mut ctx.0) };
    let rip = (ok != 0).then_some(ctx.0.Rip);
    // SAFETY: immediately balances the successful `SuspendThread` above.
    unsafe { ResumeThread(h) };
    // SAFETY: handle returned by `OpenThread`.
    unsafe { CloseHandle(h) };
    rip
}

#[derive(Clone, Debug, PartialEq, Eq)]
struct ModuleRange {
    base: u64,
    end: u64,
    name: String,
}

/// Captures loaded host PE modules plus the manually-mapped Xbox `title` image
/// (from `crate::runtime::main_image()`), sorted by base address. Called once
/// per 30s report outside any thread suspension.
fn snapshot_modules() -> Vec<ModuleRange> {
    let mut ranges = Vec::with_capacity(64);
    if let Some(base) = crate::runtime::main_image() {
        let size = crate::runtime::image_size(base);
        if size > 0 {
            ranges.push(ModuleRange {
                base: base as u64,
                end: (base as u64).saturating_add(size as u64),
                name: "title".to_owned(),
            });
        }
    }

    // SAFETY: pseudo-handle for current process.
    let proc = unsafe { GetCurrentProcess() };
    let mut mods: Vec<HMODULE> = vec![std::ptr::null_mut(); 256];
    let mut needed: u32 = 0;
    // SAFETY: `mods` byte length matches buffer capacity.
    let mut ok = unsafe {
        K32EnumProcessModules(
            proc,
            mods.as_mut_ptr(),
            (mods.len() * std::mem::size_of::<HMODULE>()) as u32,
            &mut needed,
        )
    } != 0;
    if ok {
        let count = (needed as usize) / std::mem::size_of::<HMODULE>();
        if count > mods.len() {
            mods.resize(count, std::ptr::null_mut());
            // SAFETY: resized buffer to accommodate all loaded modules.
            ok = unsafe {
                K32EnumProcessModules(
                    proc,
                    mods.as_mut_ptr(),
                    (mods.len() * std::mem::size_of::<HMODULE>()) as u32,
                    &mut needed,
                )
            } != 0;
        }
    }
    if ok {
        let count = ((needed as usize) / std::mem::size_of::<HMODULE>()).min(mods.len());
        let mut name_buf = [0u16; 260];
        for &hmod in &mods[..count] {
            if hmod.is_null() {
                continue;
            }
            // SAFETY: `MODULEINFO` is POD.
            let mut info: MODULEINFO = unsafe { std::mem::zeroed() };
            let info_ok = unsafe {
                K32GetModuleInformation(
                    proc,
                    hmod,
                    &mut info,
                    std::mem::size_of::<MODULEINFO>() as u32,
                )
            } != 0;
            if !info_ok || info.SizeOfImage == 0 {
                continue;
            }
            // SAFETY: valid process/module handles and UTF-16 output buffer.
            let nlen = unsafe {
                K32GetModuleBaseNameW(proc, hmod, name_buf.as_mut_ptr(), name_buf.len() as u32)
            } as usize;
            let name = if nlen > 0 {
                String::from_utf16_lossy(&name_buf[..nlen.min(name_buf.len())])
            } else {
                "<unknown>".to_owned()
            };
            let base = info.lpBaseOfDll as usize as u64;
            let end = base.saturating_add(u64::from(info.SizeOfImage));
            ranges.push(ModuleRange { base, end, name });
        }
    }
    ranges.sort_by_key(|r| r.base);
    ranges
}

fn resolve_rip(modules: &[ModuleRange], addr: u64) -> String {
    let idx = modules.partition_point(|r| r.base <= addr);
    if let Some(m) = modules[..idx].iter().rev().find(|r| addr < r.end) {
        format!("{}+{:#x}", m.name, addr - m.base)
    } else {
        format!("{addr:#x}")
    }
}

/// Walks current-process threads cheaply (no thread-name or ideal-CPU queries),
/// skips `self_tid`, `prio < 0`, and idle threads with zero CPU delta since the
/// previous tick, then samples `Rip` on each active thread into 64-byte buckets.
fn sample_active_threads_rip(
    self_tid: u32,
    prev_cpu: &mut HashMap<u32, u64>,
    buckets: &mut HashMap<u64, u32>,
) {
    // SAFETY: plain query.
    let pid = unsafe { GetCurrentProcessId() };
    // SAFETY: valid Toolhelp snapshot flags.
    let snap = unsafe { CreateToolhelp32Snapshot(TH32CS_SNAPTHREAD, 0) };
    if snap.is_null() || snap == INVALID_HANDLE_VALUE {
        return;
    }
    let mut entry = ThreadEntry32 {
        dw_size: std::mem::size_of::<ThreadEntry32>() as u32,
        cnt_usage: 0,
        th32_thread_id: 0,
        th32_owner_process_id: 0,
        tp_base_pri: 0,
        tp_delta_pri: 0,
        dw_flags: 0,
    };
    let mut next_prev = HashMap::with_capacity(prev_cpu.len().max(32));
    // SAFETY: `entry.dw_size` is initialized to `size_of::<ThreadEntry32>()`.
    let mut ok = unsafe { Thread32First(snap, &mut entry) } != 0;
    while ok {
        if entry.th32_owner_process_id == pid {
            let tid = entry.th32_thread_id;
            if tid != self_tid {
                // SAFETY: limited query on a thread in our own process.
                let h = unsafe { OpenThread(THREAD_QUERY_LIMITED_INFORMATION, 0, tid) };
                if !h.is_null() {
                    // SAFETY: valid thread handle.
                    let prio = unsafe { GetThreadPriority(h) };
                    let mut active = false;
                    if prio >= 0 {
                        let mut creation = FILETIME { dwLowDateTime: 0, dwHighDateTime: 0 };
                        let mut exit = FILETIME { dwLowDateTime: 0, dwHighDateTime: 0 };
                        let mut kernel = FILETIME { dwLowDateTime: 0, dwHighDateTime: 0 };
                        let mut user = FILETIME { dwLowDateTime: 0, dwHighDateTime: 0 };
                        // SAFETY: valid handle and out pointers.
                        if unsafe { GetThreadTimes(h, &mut creation, &mut exit, &mut kernel, &mut user) } != 0 {
                            let total = filetime_to_100ns(user).saturating_add(filetime_to_100ns(kernel));
                            let prev = prev_cpu.get(&tid).copied();
                            next_prev.insert(tid, total);
                            active = prev.map_or(total > 0, |p| total > p);
                        }
                    }
                    // SAFETY: handle returned by `OpenThread`.
                    unsafe { CloseHandle(h) };
                    if active {
                        if let Some(rip) = sample_thread_rip(tid) {
                            *buckets.entry(rip & RIP_BUCKET_ALIGN_MASK).or_insert(0) += 1;
                        }
                    }
                }
            }
        }
        // SAFETY: valid snapshot handle and initialized `entry`.
        ok = unsafe { Thread32Next(snap, &mut entry) } != 0;
    }
    // SAFETY: handle returned by `CreateToolhelp32Snapshot`.
    unsafe { CloseHandle(snap) };
    *prev_cpu = next_prev;
}

fn format_rip_report(
    buckets: &HashMap<u64, u32>,
    modules: &[ModuleRange],
    wall_s: f64,
) -> String {
    use std::fmt::Write;
    let total: u64 = buckets.values().map(|&c| u64::from(c)).sum();
    let mut ranked: Vec<(u64, u32)> = buckets.iter().map(|(&addr, &hits)| (addr, hits)).collect();
    ranked.sort_by(|a, b| b.1.cmp(&a.1).then_with(|| a.0.cmp(&b.0)));

    let mut msg = String::with_capacity(512);
    let _ = write!(
        msg,
        "rip_profile: samples={total} buckets={} wall_s={wall_s:.1}",
        ranked.len()
    );
    if total == 0 {
        return msg;
    }
    for (addr, hits) in ranked.into_iter().take(TOP_RIP_BUCKETS) {
        let pct = (f64::from(hits) / (total as f64)) * 100.0;
        let resolved = resolve_rip(modules, addr);
        let _ = write!(msg, "\n  {pct:5.1}% ({hits:4}) {resolved}");
    }
    msg
}

/// Starts the background E-core timer thread once when the 30s CPU profiler
/// (`LARP_HOSTMEM_LOG=1` / `LARP_CPU_PROFILE=1`), the `Rip` sampler
/// (`LARP_RIP_PROFILE=1`), or driver E-core pinning (`LARP_PIN_DRIVER_ECORES`,
/// default ON on hybrid CPUs) is active.
pub(crate) fn start() {
    let rip_prof = rip_profile_enabled();
    let log_prof = profiler_enabled();
    let pin_mask = driver_ecore_mask();
    if !log_prof && !rip_prof && pin_mask.is_none() {
        return;
    }
    static STARTED: Once = Once::new();
    STARTED.call_once(|| {
        let detailed = cpu_profile_enabled();
        let spawned = std::thread::Builder::new()
            .name("larp-cpu-prof".into())
            .spawn(move || {
                larp_core::cpu::pin_background_thread_eco("cpu-prof");
                // SAFETY: plain query.
                let self_tid = unsafe { GetCurrentThreadId() };
                let started_at = Instant::now();
                let mut pinned_tids: HashSet<u32> = HashSet::new();
                let initial = snapshot_process_threads();
                if let Some(mask) = pin_mask {
                    let (newly, failed) = pin_driver_threads(&initial, mask, &mut pinned_tids);
                    if newly > 0 || failed > 0 {
                        tracing::info!(
                            newly_pinned = newly,
                            total_pinned = pinned_tids.len(),
                            failed,
                            mask = format_args!("{mask:#x}"),
                            "driver_ecores: pinned NVIDIA/D3D background threads to E-cores"
                        );
                    }
                }
                let mut prev: HashMap<u32, (u64, u64)> = initial
                    .iter()
                    .map(|s| (s.tid, (s.user_100ns, s.kern_100ns)))
                    .collect();
                let mut rip_prev_cpu: HashMap<u32, u64> = if rip_prof {
                    initial
                        .iter()
                        .filter(|s| s.tid != self_tid && s.prio >= 0)
                        .map(|s| (s.tid, s.user_100ns.saturating_add(s.kern_100ns)))
                        .collect()
                } else {
                    HashMap::new()
                };
                let mut rip_buckets: HashMap<u64, u32> = HashMap::new();
                let mut last_pin = Instant::now();
                let mut last_report = Instant::now();
                loop {
                    let pin_interval =
                        if pin_mask.is_some() && started_at.elapsed() < FAST_SWEEP_WINDOW {
                            FAST_SWEEP_INTERVAL
                        } else {
                            REPORT_INTERVAL
                        };
                    if !rip_prof {
                        // Zero-overhead default path: identical 5s/30s cadence,
                        // zero Rip sampling wakeups.
                        std::thread::sleep(pin_interval);
                        let snap = snapshot_process_threads();
                        if let Some(mask) = pin_mask {
                            let (newly, failed) = pin_driver_threads(&snap, mask, &mut pinned_tids);
                            if newly > 0 || failed > 0 {
                                tracing::info!(
                                    newly_pinned = newly,
                                    total_pinned = pinned_tids.len(),
                                    failed,
                                    mask = format_args!("{mask:#x}"),
                                    "driver_ecores: pinned NVIDIA/D3D background threads to E-cores"
                                );
                            }
                        }
                        if log_prof
                            && last_report.elapsed() >= REPORT_INTERVAL - Duration::from_millis(500)
                        {
                            let now = Instant::now();
                            let wall_s = now.duration_since(last_report).as_secs_f64().max(0.001);
                            last_report = now;
                            let (deltas, next_prev) = compute_deltas(&prev, &snap);
                            prev = next_prev;
                            let report = format_report(&deltas, wall_s);
                            tracing::info!("{report}");
                            if detailed {
                                let wait_report = super::waits::take_profile_report(wall_s);
                                tracing::info!("{wait_report}");
                            }
                        }
                        continue;
                    }

                    // Opt-in `LARP_RIP_PROFILE=1` path: sample active `prio >= 0`
                    // threads every 300 ms.
                    std::thread::sleep(RIP_SAMPLE_INTERVAL);
                    sample_active_threads_rip(self_tid, &mut rip_prev_cpu, &mut rip_buckets);

                    let need_pin = pin_mask.is_some() && last_pin.elapsed() >= pin_interval;
                    let need_report =
                        last_report.elapsed() >= REPORT_INTERVAL - Duration::from_millis(150);
                    if !need_pin && !need_report {
                        continue;
                    }
                    let snap = snapshot_process_threads();
                    if need_pin {
                        last_pin = Instant::now();
                        if let Some(mask) = pin_mask {
                            let (newly, failed) = pin_driver_threads(&snap, mask, &mut pinned_tids);
                            if newly > 0 || failed > 0 {
                                tracing::info!(
                                    newly_pinned = newly,
                                    total_pinned = pinned_tids.len(),
                                    failed,
                                    mask = format_args!("{mask:#x}"),
                                    "driver_ecores: pinned NVIDIA/D3D background threads to E-cores"
                                );
                            }
                        }
                    }
                    if need_report {
                        let now = Instant::now();
                        let wall_s = now.duration_since(last_report).as_secs_f64().max(0.001);
                        last_report = now;
                        let (deltas, next_prev) = compute_deltas(&prev, &snap);
                        prev = next_prev;
                        let report = format_report(&deltas, wall_s);
                        tracing::info!("{report}");
                        let modules = snapshot_modules();
                        let rip_report = format_rip_report(&rip_buckets, &modules, wall_s);
                        rip_buckets.clear();
                        tracing::info!("{rip_report}");
                        if detailed {
                            let wait_report = super::waits::take_profile_report(wall_s);
                            tracing::info!("{wait_report}");
                        }
                    }
                }
            });
        match spawned {
            Ok(_) => tracing::info!(
                interval_s = REPORT_INTERVAL.as_secs(),
                log_prof,
                cpu_profile = detailed,
                rip_profile = rip_prof,
                pin_driver_ecores = pin_mask.is_some(),
                "process_cpu: background profiler / driver E-core pinner started"
            ),
            Err(error) => tracing::warn!(%error, "process_cpu: failed to start profiler thread"),
        }
    });
}

#[cfg(test)]
mod tests {
    use super::*;
    use std::sync::Arc;
    use std::sync::atomic::{AtomicBool, AtomicU32, Ordering};

    #[test]
    fn driver_background_thread_matcher_is_precise() {
        assert!(is_driver_background_thread("D3D Background Thread 0", -15));
        assert!(is_driver_background_thread("D3D Background Thread 7", 0));
        assert!(is_driver_background_thread("NVCompilerWorker", -2));
        assert!(is_driver_background_thread("nv_bg_thread", -15));
        assert!(!is_driver_background_thread("NVPresentThread", 0));
        assert!(!is_driver_background_thread("NVPresentThread", -1));
        assert!(!is_driver_background_thread("larp-submit", 1));
        assert!(!is_driver_background_thread("", -15));
    }

    #[test]
    fn pin_driver_ecores_flag_defaults_on_and_respects_disable() {
        assert!(parse_bool_default_on(None));
        assert!(parse_bool_default_on(Some("")));
        assert!(parse_bool_default_on(Some("1")));
        assert!(parse_bool_default_on(Some("on")));
        assert!(!parse_bool_default_on(Some("0")));
        assert!(!parse_bool_default_on(Some("off")));
        assert!(!parse_bool_default_on(Some("FALSE")));
        assert!(!parse_bool_default_on(Some("no")));
    }

    #[test]
    fn narrow_driver_ecore_mask_splits_upper_half_when_4_or_more() {
        assert_eq!(narrow_driver_ecore_mask(0xf000), 0xc000);
        assert_eq!(narrow_driver_ecore_mask(0xff00), 0xf000);
        assert_eq!(narrow_driver_ecore_mask(0x300), 0x300);
        assert_eq!(narrow_driver_ecore_mask(0x7000), 0x7000);
        assert_eq!(narrow_driver_ecore_mask(0), 0);
        assert_eq!(narrow_driver_ecore_mask(0b1010_1010), 0b1010_0000);
    }

    #[test]
    fn parse_hex_mask_accepts_prefixed_and_bare_hex() {
        assert_eq!(parse_hex_mask("0xc000"), Some(0xc000));
        assert_eq!(parse_hex_mask(" 0XC000 "), Some(0xc000));
        assert_eq!(parse_hex_mask("f000"), Some(0xf000));
        assert_eq!(parse_hex_mask("0x0"), None);
        assert_eq!(parse_hex_mask("0"), None);
        assert_eq!(parse_hex_mask(""), None);
        assert_eq!(parse_hex_mask("not_hex"), None);
    }

    #[test]
    fn snapshot_enumerates_current_thread_and_computes_delta() {
        // SAFETY: plain query.
        let me = unsafe { GetCurrentThreadId() };
        let before = snapshot_process_threads();
        let me_before = before
            .iter()
            .find(|s| s.tid == me)
            .expect("current thread missing from Toolhelp snapshot");
        assert!(
            me_before.ideal_cpu.is_some(),
            "expected GetThreadIdealProcessorEx to succeed with THREAD_QUERY_INFORMATION"
        );
        let prev: HashMap<u32, (u64, u64)> = before
            .iter()
            .map(|s| (s.tid, (s.user_100ns, s.kern_100ns)))
            .collect();

        // Burn a tiny amount of CPU so GetThreadTimes advances on this thread.
        let mut acc = 0u64;
        let t0 = Instant::now();
        while t0.elapsed() < Duration::from_millis(25) {
            for i in 0..10_000u64 {
                acc = acc.wrapping_mul(6364136223846793005).wrapping_add(i);
            }
            std::hint::black_box(acc);
        }

        let after = snapshot_process_threads();
        let (deltas, next_prev) = compute_deltas(&prev, &after);
        assert!(next_prev.contains_key(&me));
        let mine = deltas.iter().find(|d| d.tid == me).expect("delta for current thread");
        assert!(
            mine.user_ms + mine.kern_ms > 0.0,
            "expected positive CPU time delta for busy thread, got {:?}",
            mine
        );
        let report = format_report(&deltas, 0.025);
        assert!(report.contains("process_cpu: total_cores_used="), "{report}");
        assert!(report.contains(&format!("tid={me} ")), "{report}");
        assert!(!report.contains(&format!("tid={me} ")) || !report.contains("ideal_cpu=-"), "{report}");
    }

    #[test]
    fn resolve_rip_maps_modules_and_unknown_addresses() {
        let modules = vec![
            ModuleRange {
                base: 0x0001_4000_0000,
                end: 0x0001_4800_0000,
                name: "title".to_owned(),
            },
            ModuleRange {
                base: 0x7ff8_0000_0000,
                end: 0x7ff8_0100_0000,
                name: "nvwgf2umx.dll".to_owned(),
            },
        ];
        assert_eq!(resolve_rip(&modules, 0x0001_4000_1240), "title+0x1240");
        assert_eq!(
            resolve_rip(&modules, 0x7ff8_0000_0000),
            "nvwgf2umx.dll+0x0"
        );
        assert_eq!(resolve_rip(&modules, 0x7ff8_0100_0000), "0x7ff801000000");
        assert_eq!(resolve_rip(&modules, 0x1000), "0x1000");

        let mut buckets = HashMap::new();
        buckets.insert(0x0001_4000_1240 & RIP_BUCKET_ALIGN_MASK, 7);
        buckets.insert(0x7ff8_0000_00c0 & RIP_BUCKET_ALIGN_MASK, 3);
        let report = format_rip_report(&buckets, &modules, 30.0);
        assert!(report.contains("rip_profile: samples=10 buckets=2 wall_s=30.0"), "{report}");
        assert!(report.contains("70.0% (   7) title+0x1240"), "{report}");
        assert!(report.contains("30.0% (   3) nvwgf2umx.dll+0xc0"), "{report}");
    }

    #[test]
    fn rip_profile_is_decoupled_from_cpu_profile_and_opt_in_only() {
        assert!(!parse_rip_profile(None));
        assert!(!parse_rip_profile(Some("")));
        assert!(!parse_rip_profile(Some("0")));
        assert!(!parse_rip_profile(Some("off")));
        assert!(parse_rip_profile(Some("1")));
        assert!(parse_rip_profile(Some("on")));
        assert!(parse_rip_profile(Some("true")));
        assert!(parse_rip_profile(Some("yes")));
    }

    #[test]
    fn rip_sampler_samples_busy_worker_thread_and_resolves_module() {
        // Guard against self-suspension must refuse the current thread.
        // SAFETY: plain query.
        let self_tid = unsafe { GetCurrentThreadId() };
        assert!(sample_thread_rip(self_tid).is_none());

        let stop = Arc::new(AtomicBool::new(false));
        let worker_tid = Arc::new(AtomicU32::new(0));
        let stop_w = Arc::clone(&stop);
        let tid_w = Arc::clone(&worker_tid);
        let worker = std::thread::spawn(move || {
            // SAFETY: plain query.
            tid_w.store(unsafe { GetCurrentThreadId() }, Ordering::Release);
            let mut acc = 1u64;
            while !stop_w.load(Ordering::Relaxed) {
                for i in 0..5_000u64 {
                    acc = acc.wrapping_mul(6364136223846793005).wrapping_add(i);
                }
                std::hint::black_box(acc);
            }
        });

        let mut tid = 0;
        let wait_start = Instant::now();
        while tid == 0 && wait_start.elapsed() < Duration::from_secs(2) {
            tid = worker_tid.load(Ordering::Acquire);
            std::thread::yield_now();
        }
        assert_ne!(tid, 0, "worker failed to publish its OS thread ID");

        let mut prev_cpu: HashMap<u32, u64> = HashMap::new();
        let mut buckets: HashMap<u64, u32> = HashMap::new();
        let mut direct_rip = None;
        for _ in 0..8 {
            std::thread::sleep(Duration::from_millis(8));
            if direct_rip.is_none() {
                direct_rip = sample_thread_rip(tid);
            }
            sample_active_threads_rip(self_tid, &mut prev_cpu, &mut buckets);
        }

        stop.store(true, Ordering::Relaxed);
        worker.join().expect("worker thread must join cleanly after sampling");

        let rip = direct_rip.expect("expected SuspendThread+GetThreadContext to yield worker Rip");
        assert_ne!(rip, 0);
        let modules = snapshot_modules();
        assert!(!modules.is_empty(), "expected host modules from K32EnumProcessModules");
        let resolved = resolve_rip(&modules, rip);
        assert!(
            resolved.contains("+0x"),
            "expected worker Rip {rip:#x} to resolve inside a loaded module, got {resolved}"
        );
        assert!(
            !buckets.is_empty(),
            "expected sample_active_threads_rip to collect >=1 bucket from busy worker"
        );
        assert!(
            buckets.keys().all(|&addr| addr & 63 == 0),
            "all buckets must be 64-byte aligned"
        );
        let report = format_rip_report(&buckets, &modules, 0.064);
        assert!(report.contains("rip_profile: samples="), "{report}");
        assert!(report.contains("+0x"), "{report}");
    }
}
