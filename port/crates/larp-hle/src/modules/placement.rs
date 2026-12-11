//! Which of the host's processors the title runs on.
//!
//! The console is uniform: eight cores of one kind with two hardware
//! threads each, seven of them the title's, which are the fourteen
//! processors its masks count. The title places its threads by those
//! numbers with `SetThreadGroupAffinity`, its only placement call (the five
//! recording threads share 8 to 12). On the console that only keeps groups
//! of threads apart; it says nothing about which of a host's cores are the
//! better ones, and a host has kinds: cores with a larger shared cache, or
//! cores of a faster class.
//!
//! `LARP_CORES` says what is done:
//! - `fast`, the default: the threads that run the title are bound to the
//!   host's better cores ([`better`]), with the layer's threads that do a
//!   frame's work beside them, and the title's masks are not passed on: the
//!   host's scheduler spreads those threads over those cores. Every other
//!   thread runs on all the processors the process was started with, so
//!   that compiles and writes do not take processors from the title's
//!   threads while the others idle: the layer's pipeline workers, its
//!   writers and watchers, the emulated console units (storage, XMA), and
//!   the host libraries' threads (the host D3D12's, the card driver's, the
//!   host's thread pool). The process itself is not bound: a thread's mask
//!   must lie inside its process's. A new thread starts with its process's
//!   mask, not its creator's (on Windows; Wine's server does the same), so
//!   each thread is bound by itself, before it runs anything of its own:
//!   - the title's main thread first thing (`spawn_main`'s start, [`title_thread`]);
//!   - every thread a title image creates: the title's `CreateThread` is
//!     this module's, which creates it suspended and binds it ([`CreateThread`]);
//!   - the layer's threads that run title code (the task queues' workers,
//!     delayed deliveries and completions, input callbacks, suspend
//!     routines) as each starts ([`title_thread`]);
//!   - the layer's frame threads as each starts (`larp_gpu::on_frame_thread`).
//!
//!   A mask a title image gives a thread with `SetThreadAffinityMask` (the
//!   video library's, for its own threads: one console processor) is not
//!   passed on either ([`SetThreadAffinityMask`]): it would take the thread
//!   off those cores, or put it on one processor of them.
//!
//!   A thread the card driver starts from the host's own side under Proton
//!   is not a Windows thread: it takes its creator's mask (Linux), which is
//!   all of the process's processors unless a bound thread created it. A host
//!   whose cores are all alike to the process binds nothing.
//! - `title`: the process is not bound, and a mask of console processors is
//!   translated: each console processor is one host core, taken in the
//!   host's order, and the thread may run on every hardware thread of the
//!   cores its mask names. (The call as it was put the five recording
//!   threads on two cores and a half on Windows, which numbers a core's two
//!   hardware threads next to each other: the other hardware thread of a
//!   recording thread's core busy for 76 to 84% of its running time, kernel
//!   traces.) A host that cannot give each console processor
//!   a core of its own gets no placement.
//! - `free`: nothing is bound and no mask is passed on.
#![allow(non_snake_case)]
// Title code calls this through its import table, passing pointers the real
// API would trust.
#![allow(clippy::not_unsafe_ptr_arg_deref)]

use std::ffi::c_void;
use std::sync::atomic::AtomicU64;
use std::sync::atomic::Ordering::Relaxed;
use std::sync::{Mutex, OnceLock};

use crate::modules::files::host;
use crate::{HleModule, hle_export};

/// `GROUP_AFFINITY`.
#[repr(C)]
#[derive(Clone, Copy)]
pub struct GroupAffinity {
    mask: usize,
    group: u16,
    reserved: [u16; 3],
}

/// Processors the console gives a title, numbered from 0.
const CONSOLE_PROCESSORS: usize = 14;

/// Why the host has no core for each console processor.
#[derive(Clone, Copy)]
enum NoCores {
    /// The host would not describe its cores.
    NotTold,
    /// Its processors are in more than one group: a thread's mask names
    /// processors of one group only.
    Groups,
    /// It has this many cores of its fastest kind, fewer than the console
    /// has processors.
    Few(usize),
}

/// The host's cores of its fastest kind in the host's order, as the mask of
/// each core's processors: the first [`CONSOLE_PROCESSORS`] of them, one
/// for each console processor.
fn cores() -> &'static Result<[u64; CONSOLE_PROCESSORS], NoCores> {
    static CORES: OnceLock<Result<[u64; CONSOLE_PROCESSORS], NoCores>> = OnceLock::new();
    CORES.get_or_init(|| {
        let cores = host_cores();
        match &cores {
            Ok(cores) => tracing::info!(
                "thread placement: a console processor is a host core; console processors 0 to {} are the host's \
                 processors {}",
                CONSOLE_PROCESSORS - 1,
                cores.iter().map(|&core| listed(core)).collect::<Vec<_>>().join(", ")
            ),
            Err(why) => tracing::info!(
                "thread placement: the host has no core for each of the console's {CONSOLE_PROCESSORS} processors \
                 ({}); the title's placement of its threads is not passed on",
                match why {
                    NoCores::NotTold => "it would not describe its cores".to_owned(),
                    NoCores::Groups => "its processors are in more than one group".to_owned(),
                    NoCores::Few(cores) => format!("it has {cores} cores of its fastest kind"),
                }
            ),
        }
        cores
    })
}

/// `RelationProcessorCore`.
const CORE: u32 = 0;
/// `RelationCache`.
const CACHE: u32 = 2;

/// The host's description of itself by `relation`
/// (`GetLogicalProcessorInformationEx`): of each entry, its bytes.
fn described(relation: u32) -> Option<Vec<Vec<u8>>> {
    let describe = host!("kernel32.dll", "GetLogicalProcessorInformationEx": extern "system" fn(u32, *mut u8, *mut u32) -> i32);
    let mut len = 0u32;
    describe(relation, std::ptr::null_mut(), &mut len);
    // (In 8-byte words: the entries hold 8-byte masks.)
    let mut words = vec![0u64; (len as usize).div_ceil(8)];
    if len == 0 || describe(relation, words.as_mut_ptr().cast(), &mut len) == 0 {
        return None;
    }
    let bytes: Vec<u8> = words.iter().flat_map(|w| w.to_le_bytes()).take(len as usize).collect();
    let mut entries = Vec::new();
    let mut at = 0;
    while at + 8 <= bytes.len() {
        let size = word(&bytes, at + 4, 4) as usize;
        if size < 8 || at + size > bytes.len() {
            return None;
        }
        if word(&bytes, at, 4) as u32 == relation {
            entries.push(bytes[at..at + size].to_vec());
        }
        at += size;
    }
    Some(entries)
}

/// The `n` bytes of `bytes` at `at` as a number.
fn word(bytes: &[u8], at: usize, n: usize) -> u64 {
    bytes[at..at + n].iter().rev().fold(0u64, |v, &b| v << 8 | u64::from(b))
}

/// The host's cores: of each, its efficiency class and its processors.
fn classed_cores() -> Result<Vec<(u8, u64)>, NoCores> {
    /// A `SYSTEM_LOGICAL_PROCESSOR_INFORMATION_EX` of a core with one group:
    /// relationship and size, flags, efficiency class, 20 reserved bytes,
    /// the group count at 30, the group's mask at 32 and its number at 40.
    const ENTRY: usize = 48;
    let mut found = Vec::new();
    for entry in described(CORE).ok_or(NoCores::NotTold)? {
        if entry.len() < ENTRY {
            return Err(NoCores::NotTold);
        }
        if word(&entry, 30, 2) != 1 || word(&entry, 40, 2) != 0 {
            return Err(NoCores::Groups);
        }
        found.push((entry[9], word(&entry, 32, 8)));
    }
    Ok(found)
}

/// The processors under the largest L3 cache(s), restricted to the fastest core class.
///
/// On symmetric multi-CCD CPUs, equally sized L3 domains would otherwise be
/// unioned and disable `fast` placement. Pick the lowest-numbered domain only
/// when it can provide all console processors; otherwise preserve the union.
fn largest_cache_mask(caches: &[(u64, u64)], fast: u64) -> u64 {
    let largest = caches
        .iter()
        .filter(|(_, mask)| *mask & fast != 0)
        .map(|(size, _)| *size)
        .max();
    let Some(largest) = largest else {
        return 0;
    };
    let mut masks: Vec<u64> = caches
        .iter()
        .filter(|(size, mask)| *size == largest && *mask & fast != 0)
        .map(|(_, mask)| *mask & fast)
        .collect();
    masks.sort_unstable();
    masks.dedup();
    masks.sort_unstable_by_key(|mask| mask.trailing_zeros());
    if masks.len() > 1
        && let Some(mask) = masks
            .iter()
            .copied()
            .find(|mask| mask.count_ones() >= CONSOLE_PROCESSORS as u32)
    {
        return mask;
    }
    masks.into_iter().fold(0, |all, mask| all | mask)
}

/// The host's better cores, as a mask of their processors: of its cores of
/// the fastest class, those under the largest third-level cache where cache
/// sizes differ, or one sufficiently large domain when equal-sized L3 caches
/// span multiple CCDs; otherwise all of that class. `None` where the host
/// does not describe its cores or has several processor groups.
fn better() -> Option<u64> {
    /// A cache's entry: its level at 8, its size at 12, its processors'
    /// mask at 40 and their group at 48.
    const ENTRY: usize = 56;
    let cores = classed_cores().ok()?;
    let fastest = cores.iter().map(|core| core.0).max()?;
    let fast = cores.iter().filter(|core| core.0 == fastest).fold(0, |all, core| all | core.1);
    // (size, the processors under it) of each third-level cache over them.
    let caches: Vec<(u64, u64)> = described(CACHE)
        .unwrap_or_default()
        .iter()
        .filter(|entry| entry.len() >= ENTRY && entry[8] == 3 && word(entry, 48, 2) == 0)
        .map(|entry| (word(entry, 12, 4), word(entry, 40, 8)))
        .filter(|cache| cache.1 & fast != 0)
        .collect();
    let under = largest_cache_mask(&caches, fast);
    Some(if under & fast != 0 { under & fast } else { fast })
}

/// What `LARP_CORES` asks for (the module's text).
#[derive(Clone, Copy, Debug, PartialEq)]
enum Mode {
    Fast,
    Title,
    Free,
}

/// The mode, read when first asked ([`start`]).
fn mode() -> Mode {
    static MODE: OnceLock<Mode> = OnceLock::new();
    *MODE.get_or_init(|| {
        let mode = parse_mode(std::env::var_os("LARP_CORES").as_deref());
        if mode == Mode::Free {
            tracing::info!("thread placement: LARP_CORES=free; nothing is bound");
        }
        mode
    })
}

/// `LARP_CORES` (`fast`, `title` or `free`), as [`larp_core::switch::word`]
/// reads it: anything else is [`Mode::Fast`].
fn parse_mode(value: Option<&std::ffi::OsStr>) -> Mode {
    match larp_core::switch::word_in("LARP_CORES", value, &["fast", "title", "free"]) {
        Some("title") => Mode::Title,
        Some("free") => Mode::Free,
        _ => Mode::Fast,
    }
}

/// Opt-in: `LARP_SUBMIT_CORE_ALONE=1` reserves the highest-numbered P-core
/// exclusively for the layer's GPU frame/submit threads on hybrid/multi-core
/// CPUs with at least 4 P-cores, keeping title threads off that core.
fn submit_core_alone() -> bool {
    static ON: OnceLock<bool> = OnceLock::new();
    *ON.get_or_init(|| {
        std::env::var("LARP_SUBMIT_CORE_ALONE").ok().is_some_and(|v| {
            matches!(v.trim().to_ascii_lowercase().as_str(), "1" | "on" | "true")
        })
    })
}

/// The dedicated P-core mask for `Side::Layer` when `LARP_SUBMIT_CORE_ALONE=1`
/// is active and the CPU exposes at least 4 P-cores.
fn reserved_submit_core(allowed: usize) -> Option<usize> {
    if !submit_core_alone() {
        return None;
    }
    let pcores = larp_core::cpu::pcore_masks();
    if pcores.len() < 4 {
        return None;
    }
    // Use the highest-numbered P-core so CPU 0's OS timer/DPC traffic stays away.
    let mask = *pcores.last()? & allowed;
    (mask != 0).then_some(mask)
}

/// `LARP_LOWPRIO_ECORES` (default ON on hybrid CPUs in `Mode::Fast`; `0`/`off`
/// disables): moves title threads that lower themselves to `priority < 0`
/// (`BELOW_NORMAL`/`LOWEST`/`IDLE`) onto E-cores so background RAGE work stops
/// competing for P-cores, and immediately restores `title_mask` when they
/// return to `priority >= 0`.
fn parse_lowprio_ecores(raw: Option<&str>) -> bool {
    raw.is_none_or(|v| {
        !matches!(
            v.trim().to_ascii_lowercase().as_str(),
            "0" | "off" | "false" | "no"
        )
    })
}

fn lowprio_ecores_enabled() -> bool {
    static ON: OnceLock<bool> = OnceLock::new();
    *ON.get_or_init(|| {
        let on = parse_lowprio_ecores(std::env::var("LARP_LOWPRIO_ECORES").ok().as_deref());
        tracing::info!(
            on,
            "thread placement: low-priority title thread E-core offload (LARP_LOWPRIO_ECORES)"
        );
        on
    })
}

/// Computes `(title_mask, layer_mask)` given P-core `wanted` mask, optional
/// `reserved_submit` core (`LARP_SUBMIT_CORE_ALONE=1`), and optional explicit
/// `title_override` (`LARP_TITLE_CORES`).
fn compute_bound_masks(
    wanted: usize,
    reserved_submit: Option<usize>,
    title_override: Option<usize>,
) -> (usize, usize) {
    let (mut title_mask, layer_mask) = match reserved_submit {
        Some(submit) if (wanted & !submit) != 0 => (wanted & !submit, submit),
        _ => (wanted, wanted),
    };
    if let Some(custom) = title_override {
        title_mask = custom;
    }
    (title_mask, layer_mask)
}

/// Target affinity mask for a title thread whose priority was just set via
/// `SetThreadPriority`: `priority < 0` routes to `ecores_mask`, `priority >= 0`
/// restores `title_mask` (never leaves a normal/high-prio thread on E-cores).
fn affinity_for_title_priority(
    priority: i32,
    title_mask: usize,
    ecores_mask: Option<usize>,
) -> Option<usize> {
    let ecores = ecores_mask.filter(|&m| m != 0)?;
    if priority < THREAD_PRIORITY_NORMAL {
        Some(ecores)
    } else {
        Some(title_mask)
    }
}

/// E-core mask usable by `SetThreadPriority` offload (filtered by process
/// affinity and active only in `Mode::Fast` when `LARP_LOWPRIO_ECORES` is on).
static LOWPRIO_ECORES_MASK: AtomicU64 = AtomicU64::new(0);
/// Full process affinity mask observed in [`chosen`] so soft E-core CPU-set
/// affinity can allow spill onto idle P-core siblings.
static PROCESS_ALLOWED_MASK: AtomicU64 = AtomicU64::new(0);
/// Round-robin physical P-core counter for staggering `SetThreadIdealProcessorEx`
/// across distinct physical P-cores (`0, 2, 4, 6, 8, 10` on 6P+4E) to reduce SMT
/// port contention between title recording/subrender threads.
static NEXT_TITLE_PCORE: std::sync::atomic::AtomicUsize = std::sync::atomic::AtomicUsize::new(0);

/// Picks the primary logical processor (`mask.trailing_zeros()`) of the next
/// physical P-core intersecting `title_mask`, staggering threads across distinct
/// physical P-cores before sharing SMT siblings.
fn next_ideal_pcore(title_mask: usize, pcore_masks: &[usize], ticket: usize) -> Option<u8> {
    let mut primaries = [0u8; 64];
    let mut count = 0usize;
    for &mask in pcore_masks {
        let usable = mask & title_mask;
        if usable != 0 && count < primaries.len() {
            primaries[count] = usable.trailing_zeros() as u8;
            count += 1;
        }
    }
    if count == 0 {
        return None;
    }
    Some(primaries[ticket % count])
}

/// Reads the mode and, in [`Mode::Fast`], which processors threads are
/// bound to, and has the layer's frame threads bound as they start. Called
/// once, before any title code runs.
pub fn start() {
    super::cpu_prof::start();
    if bound_masks().is_some() {
        larp_gpu::on_frame_thread(frame_thread);
        #[cfg(feature = "diagnostics")]
        larp_gpu::on_report(report);
    }
}

/// Optional explicit override for `Side::Layer` (`larp-submit`/relay) thread
/// priority via `LARP_FRAME_PRIORITY` (`normal`, `above_normal`, `highest`).
/// Unset preserves the exact default (`above_normal` when sharing cores with
/// title threads, `normal` when `LARP_SUBMIT_CORE_ALONE=1` isolates a core).
fn parse_frame_priority(raw: Option<&str>) -> Option<i32> {
    let val = raw?.trim().to_ascii_lowercase();
    match val.as_str() {
        "" => None,
        "normal" | "0" => Some(THREAD_PRIORITY_NORMAL),
        "above_normal" | "above-normal" | "abovenormal" | "1" => Some(THREAD_PRIORITY_ABOVE_NORMAL),
        "highest" | "high" | "2" => Some(THREAD_PRIORITY_HIGHEST),
        other => {
            tracing::warn!(
                value = other,
                "thread placement: ignoring unknown LARP_FRAME_PRIORITY (expected normal|above_normal|highest)"
            );
            None
        }
    }
}

fn frame_priority_override() -> Option<i32> {
    static PRIO: OnceLock<Option<i32>> = OnceLock::new();
    *PRIO.get_or_init(|| parse_frame_priority(std::env::var("LARP_FRAME_PRIORITY").ok().as_deref()))
}

fn resolved_frame_priority(title_mask: usize, layer_mask: usize, override_prio: Option<i32>) -> i32 {
    override_prio.unwrap_or(if title_mask == layer_mask {
        THREAD_PRIORITY_ABOVE_NORMAL
    } else {
        THREAD_PRIORITY_NORMAL
    })
}

fn priority_label(prio: i32) -> &'static str {
    match prio {
        THREAD_PRIORITY_NORMAL => "normal",
        THREAD_PRIORITY_ABOVE_NORMAL => "above_normal",
        THREAD_PRIORITY_HIGHEST => "highest",
        _ => "custom",
    }
}

/// Optional explicit override for `Side::Title` affinity via `LARP_TITLE_CORES`:
/// `all` (all process-allowed cores, e.g. 6P+4E), `pcores` (all P-cores),
/// hex mask (`0xfff`), or CPU list/ranges (`0-11`, `0-9,12-15`). Unset keeps
/// the default placement untouched.
fn parse_title_cores(raw: Option<&str>, allowed: usize, pcores: usize) -> Option<usize> {
    let val = raw?.trim();
    if val.is_empty() {
        return None;
    }
    let lower = val.to_ascii_lowercase();
    let parsed = match lower.as_str() {
        "all" => Some(allowed),
        "pcores" | "p-cores" | "fast" => Some(pcores),
        _ if lower.starts_with("0x") => usize::from_str_radix(&lower[2..], 16).ok(),
        _ => {
            let mut mask = 0usize;
            let mut valid = true;
            for part in lower.split(',') {
                let part = part.trim();
                if part.is_empty() {
                    continue;
                }
                if let Some((lo, hi)) = part.split_once('-') {
                    let (Ok(a), Ok(b)) = (lo.trim().parse::<u32>(), hi.trim().parse::<u32>()) else {
                        valid = false;
                        break;
                    };
                    if a > b || b >= usize::BITS {
                        valid = false;
                        break;
                    }
                    for cpu in a..=b {
                        mask |= 1usize << cpu;
                    }
                } else if let Ok(cpu) = part.parse::<u32>()
                    && cpu < usize::BITS
                {
                    mask |= 1usize << cpu;
                } else {
                    valid = false;
                    break;
                }
            }
            valid.then_some(mask)
        }
    };
    let mask = parsed.map(|m| m & allowed).filter(|&m| m != 0);
    if mask.is_none() {
        tracing::warn!(
            value = val,
            "thread placement: ignoring invalid/empty LARP_TITLE_CORES (expected all|pcores|0xMASK|a-b)"
        );
    }
    mask
}

fn ideal_pcore_enabled() -> bool {
    static ON: OnceLock<bool> = OnceLock::new();
    *ON.get_or_init(|| {
        std::env::var_os("LARP_IDEAL_PCORE")
            .and_then(|v| v.to_str().map(|s| s.trim().to_ascii_lowercase()))
            .is_some_and(|v| matches!(v.as_str(), "1" | "on" | "true" | "yes"))
    })
}

/// Masks `(title_mask, layer_mask)` in [`Mode::Fast`]. Normally both equal the
/// host's better cores (`0-11` on a 6P+4E CPU). With `LARP_SUBMIT_CORE_ALONE=1`,
/// `layer_mask` gets its own dedicated P-core and `title_mask` gets the rest.
fn bound_masks() -> Option<(usize, usize)> {
    static BOUND: OnceLock<Option<(usize, usize)>> = OnceLock::new();
    *BOUND.get_or_init(|| if mode() == Mode::Fast { chosen() } else { None })
}

fn bound_to() -> Option<usize> {
    bound_masks().map(|(title, _)| title)
}

fn chosen() -> Option<(usize, usize)> {
    let process = host!("kernel32.dll", "GetCurrentProcess": extern "system" fn() -> *mut c_void)();
    let get = host!("kernel32.dll", "GetProcessAffinityMask": extern "system" fn(*mut c_void, *mut usize, *mut usize) -> i32);
    let (mut allowed, mut system) = (0usize, 0usize);
    if get(process, &mut allowed, &mut system) == 0 {
        tracing::warn!("thread placement: the host would not say the process's processors; nothing is bound");
        return None;
    }
    let Some(better) = better() else {
        tracing::info!("thread placement: the host does not describe its cores in one group; nothing is bound");
        return None;
    };
    // (Inside what the process was started with.)
    let wanted = (better & allowed as u64) as usize;
    if wanted == 0 || wanted == allowed {
        tracing::info!(
            processors = listed(allowed as u64),
            "thread placement: the host's cores are all alike to the process; nothing is bound"
        );
        return None;
    }
    let title_override = parse_title_cores(
        std::env::var("LARP_TITLE_CORES").ok().as_deref(),
        allowed,
        wanted,
    );
    let (title_mask, layer_mask) =
        compute_bound_masks(wanted, reserved_submit_core(wanted), title_override);
    let frame_prio = resolved_frame_priority(title_mask, layer_mask, frame_priority_override());
    let ecore_raw = larp_core::cpu::ecore_mask().map(|m| m & allowed).filter(|&m| m != 0);
    PROCESS_ALLOWED_MASK.store(allowed as u64, Relaxed);
    if lowprio_ecores_enabled()
        && let Some(ec) = ecore_raw
    {
        LOWPRIO_ECORES_MASK.store(ec as u64, Relaxed);
    }
    let ecores = if larp_core::cpu::bg_ecores_enabled() {
        ecore_raw.map(|m| listed(m as u64))
    } else {
        None
    };
    tracing::info!(
        title = listed(title_mask as u64),
        frame = listed(layer_mask as u64),
        frame_priority = priority_label(frame_prio),
        title_cores_override = title_override.is_some(),
        lowprio_ecores = LOWPRIO_ECORES_MASK.load(Relaxed) != 0,
        ecores = ecores.as_deref().unwrap_or("off"),
        free = listed(allowed as u64),
        submit_core_alone = title_mask != layer_mask,
        "thread placement: title and frame threads bound to P-cores; background workers offloaded to E-cores when available (LARP_BG_ECORES)"
    );
    Some((title_mask, layer_mask))
}

/// Whose a bound thread is.
#[derive(Clone, Copy)]
enum Side {
    Title,
    Layer,
}

/// Threads bound so far: the title's, the layer's frame threads; and binds
/// the host refused.
static BOUND_THREADS: [AtomicU64; 3] = [const { AtomicU64::new(0) }; 3];

/// Binds `thread` to [`bound_masks`]'s processors for `side`, if any.
fn bind(thread: *mut c_void, side: Side) {
    let Some((title_mask, layer_mask)) = bound_masks() else { return };
    let mask = match side {
        Side::Title => title_mask,
        Side::Layer => layer_mask,
    };
    // Clear any stale E-core soft CPU-set hint before pinning to P-cores.
    // SAFETY: `thread` is a valid Win32 handle/pseudo-handle with set-info rights.
    unsafe {
        let _ = larp_core::cpu::clear_thread_cpu_sets(thread);
    }
    let set = host!("kernel32.dll", "SetThreadAffinityMask": extern "system" fn(*mut c_void, usize) -> usize);
    if set(thread, mask) == 0 {
        if BOUND_THREADS[2].fetch_add(1, Relaxed) == 0 {
            tracing::warn!(
                error = %std::io::Error::last_os_error(),
                "thread placement: the host refused to bind a thread; it runs on all of the process's processors"
            );
        }
        return;
    }
    if matches!(side, Side::Title) && ideal_pcore_enabled() {
        let ticket = NEXT_TITLE_PCORE.fetch_add(1, Relaxed);
        if let Some(ideal) = next_ideal_pcore(title_mask, larp_core::cpu::pcore_masks(), ticket) {
            // SAFETY: `thread` just succeeded `SetThreadAffinityMask`.
            unsafe {
                let _ = larp_core::cpu::set_thread_ideal_processor(thread, ideal);
            }
        }
    }
    // SAFETY: `thread` just succeeded `SetThreadAffinityMask` (requires
    // `THREAD_SET_INFORMATION`), so opting it into Win11 `HighQoS` is valid.
    unsafe {
        let _ = larp_core::cpu::set_thread_high_qos_handle(thread);
    }
    BOUND_THREADS[side as usize].fetch_add(1, Relaxed);
}

fn current_thread() -> *mut c_void {
    host!("kernel32.dll", "GetCurrentThread": extern "system" fn() -> *mut c_void)()
}

/// Binds the calling thread, one that runs title code, where the title's
/// threads run (the module's text). Called first by such a thread.
pub fn title_thread() {
    bind(current_thread(), Side::Title);
    larp_core::cpu::set_thread_high_qos();
}

/// Win32 thread priority levels for `Side::Layer` (`larp-submit`/relay).
const THREAD_PRIORITY_NORMAL: i32 = 0;
const THREAD_PRIORITY_ABOVE_NORMAL: i32 = 1;
const THREAD_PRIORITY_HIGHEST: i32 = 2;

fn parse_mmcss(raw: Option<&str>) -> bool {
    raw.is_none_or(|v| {
        !matches!(
            v.trim().to_ascii_lowercase().as_str(),
            "0" | "off" | "false" | "no"
        )
    })
}

fn mmcss_enabled() -> bool {
    static ON: OnceLock<bool> = OnceLock::new();
    *ON.get_or_init(|| parse_mmcss(std::env::var("LARP_MMCSS").ok().as_deref()))
}

/// Strictly limits MMCSS `"Games"` registration to `Side::Layer` submit/relay
/// threads (`larp-submit`, `larp-relay`). Never register `Side::Title` or
/// `larp-wide-*` workers, which would exceed Windows' 80% `SystemResponsiveness`
/// MMCSS CPU budget and trigger periodic 10 ms priority demotions.
fn should_register_mmcss(thread_name: Option<&str>) -> bool {
    matches!(thread_name, Some("larp-submit" | "larp-relay"))
}

struct AvrtFns {
    set_characteristics: unsafe extern "system" fn(*const u16, *mut u32) -> *mut c_void,
    set_priority: Option<unsafe extern "system" fn(*mut c_void, i32) -> i32>,
}

fn avrt_fns() -> Option<&'static AvrtFns> {
    static FNS: OnceLock<Option<AvrtFns>> = OnceLock::new();
    FNS.get_or_init(|| {
        use windows_sys::Win32::System::LibraryLoader::{
            GetModuleHandleW, GetProcAddress, LoadLibraryW,
        };
        const AVRT_DLL: [u16; 9] = [
            b'a' as u16, b'v' as u16, b'r' as u16, b't' as u16, b'.' as u16, b'd' as u16,
            b'l' as u16, b'l' as u16, 0,
        ];
        // SAFETY: NUL-terminated UTF-16 module name; `avrt.dll` stays loaded for
        // the process lifetime once resolved.
        let module = unsafe {
            let h = GetModuleHandleW(AVRT_DLL.as_ptr());
            if !h.is_null() { h } else { LoadLibraryW(AVRT_DLL.as_ptr()) }
        };
        if module.is_null() {
            return None;
        }
        // SAFETY: valid `avrt.dll` module handle and NUL-terminated ASCII names.
        let set_char =
            unsafe { GetProcAddress(module, c"AvSetMmThreadCharacteristicsW".as_ptr().cast()) }?;
        let set_prio =
            unsafe { GetProcAddress(module, c"AvSetMmThreadPriority".as_ptr().cast()) };
        // SAFETY: signatures match Windows SDK `avrt.h` (`HANDLE(LPCWSTR, LPDWORD)`
        // and `BOOL(HANDLE, AVRT_PRIORITY)`).
        unsafe {
            Some(AvrtFns {
                set_characteristics: std::mem::transmute::<
                    unsafe extern "system" fn() -> isize,
                    unsafe extern "system" fn(*const u16, *mut u32) -> *mut c_void,
                >(set_char),
                set_priority: set_prio.map(|p| {
                    std::mem::transmute::<
                        unsafe extern "system" fn() -> isize,
                        unsafe extern "system" fn(*mut c_void, i32) -> i32,
                    >(p)
                }),
            })
        }
    })
    .as_ref()
}

fn register_layer_mmcss(thread_name: &str) {
    if !mmcss_enabled() {
        return;
    }
    let Some(avrt) = avrt_fns() else {
        return;
    };
    const GAMES: [u16; 6] = [
        b'G' as u16, b'a' as u16, b'm' as u16, b'e' as u16, b's' as u16, 0,
    ];
    const AVRT_PRIORITY_HIGH: i32 = 1;
    let mut task_index: u32 = 0;
    // SAFETY: NUL-terminated UTF-16 task name and valid out pointer; `larp-submit`
    // and `larp-relay` live for the duration of the process.
    let handle = unsafe { (avrt.set_characteristics)(GAMES.as_ptr(), &mut task_index) };
    if handle.is_null() {
        tracing::debug!(
            thread = thread_name,
            error = %std::io::Error::last_os_error(),
            "thread placement: MMCSS Games registration refused"
        );
        return;
    }
    let boosted = avrt
        .set_priority
        .is_some_and(|set_prio| unsafe { set_prio(handle, AVRT_PRIORITY_HIGH) != 0 });
    tracing::info!(
        thread = thread_name,
        task_index,
        high_priority = boosted,
        "thread placement: MMCSS Games registered (LARP_MMCSS=0 to disable)"
    );
}

/// [`title_thread`] for a thread of the layer's that does a frame's work
/// (`larp_gpu::on_frame_thread`). By default elevates to `ABOVE_NORMAL` when
/// sharing P-cores with title threads (`LARP_SUBMIT_CORE_ALONE=0`); explicit
/// `LARP_FRAME_PRIORITY` (`normal`/`above_normal`/`highest`) overrides.
fn frame_thread() {
    let thread = current_thread();
    bind(thread, Side::Layer);
    larp_core::cpu::set_thread_high_qos();
    if let Some((title_mask, layer_mask)) = bound_masks() {
        let prio = resolved_frame_priority(title_mask, layer_mask, frame_priority_override());
        if prio != THREAD_PRIORITY_NORMAL {
            let set_prio = host!("kernel32.dll", "SetThreadPriority": extern "system" fn(*mut c_void, i32) -> i32);
            set_prio(thread, prio);
        }
    }
    let current = std::thread::current();
    if should_register_mmcss(current.name()) {
        register_layer_mmcss(current.name().unwrap_or(""));
    }
}

/// Pins a background HLE thread to efficiency cores (with below-normal priority)
/// on hybrid CPUs when `LARP_BG_ECORES` is enabled.
#[allow(dead_code)]
pub fn background_thread(label: &str) {
    larp_core::cpu::pin_background_thread(label);
}

/// Pins a background HLE thread to efficiency cores without lowering priority
/// (for real-time audio decoders/DSP workers).
#[allow(dead_code)]
pub fn background_thread_normal(label: &str) {
    larp_core::cpu::pin_background_thread_normal(label);
}

/// The report's line, when threads were bound since the last one.
#[cfg(feature = "diagnostics")]
fn report() {
    static SAID: Mutex<[u64; 3]> = Mutex::new([0; 3]);
    let now: [u64; 3] = std::array::from_fn(|i| BOUND_THREADS[i].load(Relaxed));
    let mut said = SAID.lock().unwrap_or_else(|e| e.into_inner());
    if *said == now {
        return;
    }
    *said = now;
    tracing::debug!(
        "thread placement: bound to the better cores so far: {} title threads, {} of the layer's frame threads; \
         {} binds refused",
        now[0],
        now[1],
        now[2]
    );
}

/// `CREATE_SUSPENDED`.
const CREATE_SUSPENDED: u32 = 4;

/// A title image's new thread, bound where the title's threads run (the
/// module's text) before it runs: created suspended, bound, then let go
/// unless the title asked for it suspended.
pub extern "system" fn CreateThread(
    attributes: *const c_void,
    stack: usize,
    start: *const c_void,
    parameter: *mut c_void,
    flags: u32,
    id: *mut u32,
) -> *mut c_void {
    let create = host!("kernel32.dll", "CreateThread": extern "system" fn(*const c_void, usize, *const c_void, *mut c_void, u32, *mut u32) -> *mut c_void);
    if bound_to().is_none() {
        return create(attributes, stack, start, parameter, flags, id);
    }
    let thread = create(attributes, stack, start, parameter, flags | CREATE_SUSPENDED, id);
    if thread.is_null() {
        return thread;
    }
    bind(thread, Side::Title);
    if flags & CREATE_SUSPENDED == 0 {
        host!("kernel32.dll", "ResumeThread": extern "system" fn(*mut c_void) -> u32)(thread);
    }
    thread
}

/// A title image's mask for a thread: in [`Mode::Fast`] not passed on (the
/// module's text; the answer is the mask the thread is taken to have, the
/// better cores); in the other modes the host's call as it is.
pub extern "system" fn SetThreadAffinityMask(thread: *mut c_void, mask: usize) -> usize {
    static SAID: std::sync::Once = std::sync::Once::new();
    match bound_to() {
        Some(bound) => {
            SAID.call_once(|| {
                tracing::debug!(
                    asked = listed(mask as u64),
                    "thread placement: a title image places a thread with SetThreadAffinityMask; not passed on"
                )
            });
            bound
        }
        None => host!("kernel32.dll", "SetThreadAffinityMask": extern "system" fn(*mut c_void, usize) -> usize)(thread, mask),
    }
}

fn host_cores() -> Result<[u64; CONSOLE_PROCESSORS], NoCores> {
    // (efficiency class, the core's processors)
    let found = classed_cores()?;
    // On a host with two kinds of core, the faster kind (the higher class).
    let fastest = found.iter().map(|core| core.0).max().ok_or(NoCores::NotTold)?;
    let mut masks: Vec<u64> = found.iter().filter(|core| core.0 == fastest && core.1 != 0).map(|core| core.1).collect();
    masks.sort_unstable_by_key(|mask| mask.trailing_zeros());
    if masks.len() < CONSOLE_PROCESSORS {
        return Err(NoCores::Few(masks.len()));
    }
    Ok(std::array::from_fn(|k| masks[k]))
}

/// The processors of `mask` as text: "8-12", "0-7, 13".
fn listed(mask: u64) -> String {
    let mut out: Vec<String> = Vec::new();
    let mut n = 0;
    while n < 64 {
        if mask >> n & 1 == 0 {
            n += 1;
            continue;
        }
        let first = n;
        while n < 64 && mask >> n & 1 == 1 {
            n += 1;
        }
        out.push(if n - 1 == first { format!("{first}") } else { format!("{first}-{}", n - 1) });
    }
    out.join(", ")
}

/// What the layer does with a mask the title places a thread with, in
/// [`Mode::Title`].
enum Placed {
    /// A mask of console processors: these host processors.
    Host(u64),
    /// A mask of console processors on a host with no core for each: the
    /// thread is not placed.
    Dropped,
    /// Not console processors (no processor, or one past the console's:
    /// the title's mask of "all", which it makes from the host's own
    /// count): to the host as it is.
    AsItIs,
}

fn placed(mask: u64) -> Placed {
    if mask == 0 || mask >> CONSOLE_PROCESSORS != 0 {
        return Placed::AsItIs;
    }
    match cores() {
        Ok(cores) => Placed::Host(
            (0..CONSOLE_PROCESSORS).filter(|k| mask >> k & 1 == 1).fold(0, |host, k| host | cores[k]),
        ),
        Err(_) => Placed::Dropped,
    }
}

/// Says each mask of console processors the title places threads with once,
/// with what became of it.
fn said(mask: u64, host: Option<u64>, done: bool) {
    static SAID: Mutex<Vec<u64>> = Mutex::new(Vec::new());
    let mut said = SAID.lock().unwrap_or_else(|e| e.into_inner());
    if said.contains(&mask) {
        return;
    }
    said.push(mask);
    match host {
        Some(host) => tracing::debug!(
            console = listed(mask),
            host = listed(host),
            accepted = done,
            "thread placement: the title places a thread on console processors; it runs on the host's"
        ),
        None => tracing::debug!(console = listed(mask), "thread placement: the title places a thread on console processors; not passed on"),
    }
}

/// The title's placement of a thread: not passed on, or translated from the
/// console's processors to the host's, by the mode (the module's text).
pub extern "system" fn SetThreadGroupAffinity(
    thread: *mut c_void,
    affinity: *const GroupAffinity,
    previous: *mut GroupAffinity,
) -> i32 {
    let set = host!("kernel32.dll", "SetThreadGroupAffinity": extern "system" fn(*mut c_void, *const GroupAffinity, *mut GroupAffinity) -> i32);
    if affinity.is_null() {
        return set(thread, affinity, previous);
    }
    // SAFETY: the title passes a `GROUP_AFFINITY`.
    let asked = unsafe { affinity.read_unaligned() };
    let placed = if mode() == Mode::Title { placed(asked.mask as u64) } else { Placed::Dropped };
    match placed {
        Placed::AsItIs => set(thread, affinity, previous),
        Placed::Host(mask) => {
            // (The group as the title has it: it reads the thread's own
            // first, and the cores are all of group 0.)
            let host = GroupAffinity { mask: mask as usize, ..asked };
            let done = set(thread, &host, previous);
            said(asked.mask as u64, Some(mask), done != 0);
            done
        }
        Placed::Dropped => {
            said(asked.mask as u64, None, true);
            if previous.is_null() {
                return 1;
            }
            // What the thread has, as the call would have told it.
            let get = host!("kernel32.dll", "GetThreadGroupAffinity": extern "system" fn(*mut c_void, *mut GroupAffinity) -> i32);
            get(thread, previous)
        }
    }
}

/// Whether `LARP_ALLOW_TITLE_TIME_CRITICAL=1` disables clamping title
/// `SetThreadPriority(priority > THREAD_PRIORITY_HIGHEST)` down to `HIGHEST`.
fn parse_allow_title_time_critical(raw: Option<&str>) -> bool {
    raw.is_some_and(|v| {
        matches!(
            v.trim().to_ascii_lowercase().as_str(),
            "1" | "on" | "true" | "yes"
        )
    })
}

fn allow_title_time_critical() -> bool {
    static ALLOW: OnceLock<bool> = OnceLock::new();
    *ALLOW.get_or_init(|| {
        parse_allow_title_time_critical(
            std::env::var("LARP_ALLOW_TITLE_TIME_CRITICAL").ok().as_deref(),
        )
    })
}

/// Clamps title thread priorities above `THREAD_PRIORITY_HIGHEST` (such as
/// `THREAD_PRIORITY_TIME_CRITICAL = 15`) down to `THREAD_PRIORITY_HIGHEST` (2)
/// by default so title audio/IO threads cannot preempt `larp-submit` or render
/// threads on shared P-cores.
fn clamp_title_priority(priority: i32, allow_time_critical: bool) -> i32 {
    if !allow_time_critical && priority > THREAD_PRIORITY_HIGHEST {
        THREAD_PRIORITY_HIGHEST
    } else {
        priority
    }
}

/// Intercepts title `SetThreadPriority`: clamps `priority > THREAD_PRIORITY_HIGHEST`
/// (`TIME_CRITICAL = 15`) down to `THREAD_PRIORITY_HIGHEST` (`2`) unless
/// `LARP_ALLOW_TITLE_TIME_CRITICAL=1`, forwards the priority change to the
/// host, and when `LARP_LOWPRIO_ECORES=1` on a hybrid CPU in `Mode::Fast`,
/// moves `priority < 0` background title threads onto E-cores (`12-15`) and
/// restores `title_mask` (`0-11`) immediately if raised back to `priority >= 0`.
pub extern "system" fn SetThreadPriority(thread: *mut c_void, priority: i32) -> i32 {
    let effective = clamp_title_priority(priority, allow_title_time_critical());
    if effective != priority {
        static CLAMPED: std::sync::Once = std::sync::Once::new();
        CLAMPED.call_once(|| {
            tracing::info!(
                requested = priority,
                clamped = effective,
                "thread placement: clamped title TIME_CRITICAL priority to HIGHEST (LARP_ALLOW_TITLE_TIME_CRITICAL=1 to disable)"
            );
        });
    }
    let set_prio = host!("kernel32.dll", "SetThreadPriority": extern "system" fn(*mut c_void, i32) -> i32);
    let ok = set_prio(thread, effective);
    if ok != 0
        && let Some((title_mask, _)) = bound_masks()
    {
        let ecores = match LOWPRIO_ECORES_MASK.load(Relaxed) as usize {
            0 => None,
            m => Some(m),
        };
        if let Some(target_mask) = affinity_for_title_priority(effective, title_mask, ecores) {
            let set_aff = host!("kernel32.dll", "SetThreadAffinityMask": extern "system" fn(*mut c_void, usize) -> usize);
            if effective >= THREAD_PRIORITY_NORMAL {
                // SAFETY: `thread` just succeeded `SetThreadPriority` (requires
                // `THREAD_SET_INFORMATION`), so clearing CPU sets and restoring
                // P-core affinity + `HighQoS` is valid.
                unsafe {
                    let _ = larp_core::cpu::clear_thread_cpu_sets(thread);
                }
                let _ = set_aff(thread, target_mask);
                unsafe {
                    let _ = larp_core::cpu::set_thread_high_qos_handle(thread);
                }
            } else {
                let ecore_sets = larp_core::cpu::ecore_cpu_sets();
                let allowed = PROCESS_ALLOWED_MASK.load(Relaxed) as usize;
                let used_soft = larp_core::cpu::soft_affinity_enabled()
                    && !ecore_sets.is_empty()
                    && allowed != 0
                    && set_aff(thread, allowed) != 0
                    // SAFETY: `thread` just succeeded `SetThreadPriority`.
                    && unsafe { larp_core::cpu::set_thread_cpu_sets(thread, ecore_sets) };
                if !used_soft {
                    let _ = set_aff(thread, target_mask);
                }
                static SAID: std::sync::Once = std::sync::Once::new();
                SAID.call_once(|| {
                    tracing::info!(
                        priority = effective,
                        ecores = listed(target_mask as u64),
                        soft_affinity = used_soft,
                        "thread placement: routed low-priority title thread to E-cores (LARP_LOWPRIO_ECORES=0 to disable)"
                    );
                });
            }
        }
    }
    ok
}

pub(crate) fn module() -> HleModule {
    HleModule {
        name: "placement",
        dlls: &[
            "kernel32.dll",
            "kernelbase.dll",
            "api-ms-win-core-processtopology-*",
            "api-ms-win-core-processthreads-*",
        ],
        exports: vec![
            hle_export!(SetThreadGroupAffinity),
            hle_export!(SetThreadAffinityMask),
            hle_export!(SetThreadPriority),
            hle_export!(CreateThread),
        ],
    }
}

#[cfg(test)]
mod tests {
    use super::{CONSOLE_PROCESSORS, Mode, largest_cache_mask, parse_mode};
    use std::ffi::OsStr;

    #[test]
    fn cores_mode_reads_each_word_whatever_its_case() {
        let mode = |v: &str| parse_mode(Some(OsStr::new(v)));
        assert_eq!(parse_mode(None), Mode::Fast, "unset");
        assert_eq!(mode("fast"), Mode::Fast);
        assert_eq!(mode("title"), Mode::Title);
        assert_eq!(mode("free"), Mode::Free);
        assert_eq!(mode("FREE"), Mode::Free);
        assert_eq!(mode(" Title\r"), Mode::Title);
    }

    #[test]
    fn cores_mode_reads_empty_and_other_values_as_fast() {
        let mode = |v: &str| parse_mode(Some(OsStr::new(v)));
        for value in ["", " ", "fre", "freely", "1"] {
            assert_eq!(mode(value), Mode::Fast, "{value:?}");
        }
    }

    #[test]
    fn symmetric_l3_domains_choose_one_console_sized_domain() {
        let first = 0xffff;
        let second = 0xffff_0000;
        assert_eq!(
            largest_cache_mask(&[(32, second), (32, first)], first | second),
            first
        );
    }

    #[test]
    fn symmetric_l3_domains_smaller_than_console_keep_the_union() {
        let first = 0x0fff;
        let second = 0x0fff_0000;
        assert_eq!(
            largest_cache_mask(&[(32, first), (32, second)], first | second),
            first | second
        );
    }

    #[test]
    fn symmetric_l3_tie_uses_the_exact_console_processor_threshold() {
        let fourteen = (1u64 << CONSOLE_PROCESSORS) - 1;
        let second_fourteen = fourteen << 16;
        assert_eq!(
            largest_cache_mask(
                &[(32, second_fourteen), (32, fourteen)],
                fourteen | second_fourteen
            ),
            fourteen
        );

        let thirteen = (1u64 << (CONSOLE_PROCESSORS - 1)) - 1;
        let second_thirteen = thirteen << 16;
        assert_eq!(
            largest_cache_mask(
                &[(32, second_thirteen), (32, thirteen)],
                thirteen | second_thirteen
            ),
            thirteen | second_thirteen
        );
    }

    #[test]
    fn unequal_l3_sizes_keep_the_largest_domain() {
        let first = 0xffff;
        let second = 0xffff_0000;
        assert_eq!(
            largest_cache_mask(&[(32, first), (96, second)], first | second),
            second
        );
    }

    #[test]
    fn a_single_largest_l3_domain_keeps_existing_selection() {
        let larger_cache = 0x0fff;
        let smaller_cache = 0xffff_0000;
        assert_eq!(
            largest_cache_mask(
                &[(96, larger_cache), (32, smaller_cache)],
                larger_cache | smaller_cache
            ),
            larger_cache
        );
    }

    #[test]
    fn selected_l3_mask_is_limited_to_the_fastest_class() {
        let first = 0xffff;
        let fastest = 0x00ff;
        assert_eq!(largest_cache_mask(&[(96, first)], fastest), fastest);
    }

    #[test]
    fn no_l3_cache_data_returns_an_empty_mask() {
        assert_eq!(largest_cache_mask(&[], u64::MAX), 0);
    }

    #[test]
    fn frame_priority_parses_overrides_and_keeps_defaults() {
        use super::{
            THREAD_PRIORITY_ABOVE_NORMAL, THREAD_PRIORITY_HIGHEST, THREAD_PRIORITY_NORMAL,
            parse_frame_priority, resolved_frame_priority,
        };
        assert_eq!(parse_frame_priority(None), None);
        assert_eq!(parse_frame_priority(Some("")), None);
        assert_eq!(parse_frame_priority(Some("normal")), Some(THREAD_PRIORITY_NORMAL));
        assert_eq!(parse_frame_priority(Some(" ABOVE_NORMAL ")), Some(THREAD_PRIORITY_ABOVE_NORMAL));
        assert_eq!(parse_frame_priority(Some("above-normal")), Some(THREAD_PRIORITY_ABOVE_NORMAL));
        assert_eq!(parse_frame_priority(Some("highest")), Some(THREAD_PRIORITY_HIGHEST));
        assert_eq!(parse_frame_priority(Some("bogus")), None);

        // Unset preserves exact default behavior: normal when isolated, above_normal when shared.
        assert_eq!(resolved_frame_priority(0x03ff, 0x0c00, None), THREAD_PRIORITY_NORMAL);
        assert_eq!(resolved_frame_priority(0x0fff, 0x0fff, None), THREAD_PRIORITY_ABOVE_NORMAL);
        assert_eq!(
            resolved_frame_priority(0x03ff, 0x0c00, Some(THREAD_PRIORITY_HIGHEST)),
            THREAD_PRIORITY_HIGHEST
        );
    }

    #[test]
    fn title_cores_parses_keywords_hex_and_ranges() {
        use super::parse_title_cores;
        let allowed = 0xffffusize; // 0-15 (6P+4E)
        let pcores = 0x0fffusize;  // 0-11 (6P)
        assert_eq!(parse_title_cores(None, allowed, pcores), None);
        assert_eq!(parse_title_cores(Some(" "), allowed, pcores), None);
        assert_eq!(parse_title_cores(Some("all"), allowed, pcores), Some(0xffff));
        assert_eq!(parse_title_cores(Some("PCORES"), allowed, pcores), Some(0x0fff));
        assert_eq!(parse_title_cores(Some("0x3ff"), allowed, pcores), Some(0x03ff));
        assert_eq!(parse_title_cores(Some("0-9,12-15"), allowed, pcores), Some(0xf3ff));
        assert_eq!(parse_title_cores(Some("0-11"), allowed, pcores), Some(0x0fff));
        assert_eq!(parse_title_cores(Some("0-31"), allowed, pcores), Some(0xffff));
        assert_eq!(parse_title_cores(Some("invalid"), allowed, pcores), None);
    }

    #[test]
    fn lowprio_ecores_routes_negative_priority_to_ecores_and_restores_pcores() {
        use super::{affinity_for_title_priority, parse_lowprio_ecores};
        assert!(parse_lowprio_ecores(None));
        assert!(parse_lowprio_ecores(Some("1")));
        assert!(!parse_lowprio_ecores(Some("0")));
        assert!(!parse_lowprio_ecores(Some("off")));

        let pcores = 0x0fffusize;
        let ecores = Some(0xf000usize);
        // Low priorities (< 0) route to E-cores.
        assert_eq!(affinity_for_title_priority(-1, pcores, ecores), Some(0xf000));
        assert_eq!(affinity_for_title_priority(-2, pcores, ecores), Some(0xf000));
        assert_eq!(affinity_for_title_priority(-15, pcores, ecores), Some(0xf000));
        // Normal / high / clamped time-critical (>= 0) ALWAYS restore P-cores.
        assert_eq!(affinity_for_title_priority(0, pcores, ecores), Some(0x0fff));
        assert_eq!(affinity_for_title_priority(1, pcores, ecores), Some(0x0fff));
        assert_eq!(affinity_for_title_priority(2, pcores, ecores), Some(0x0fff));
        assert_eq!(
            affinity_for_title_priority(super::clamp_title_priority(15, false), pcores, ecores),
            Some(0x0fff)
        );
        assert_eq!(affinity_for_title_priority(15, pcores, ecores), Some(0x0fff));
        // Disabled (None or 0) leaves affinity untouched.
        assert_eq!(affinity_for_title_priority(-1, pcores, None), None);
        assert_eq!(affinity_for_title_priority(-1, pcores, Some(0)), None);
    }

    #[test]
    fn title_time_critical_priority_is_clamped_by_default_with_opt_out() {
        use super::{
            THREAD_PRIORITY_HIGHEST, clamp_title_priority, parse_allow_title_time_critical,
        };
        // Default OFF (clamping ON).
        assert!(!parse_allow_title_time_critical(None));
        assert!(!parse_allow_title_time_critical(Some("")));
        assert!(!parse_allow_title_time_critical(Some("0")));
        assert!(!parse_allow_title_time_critical(Some("off")));
        assert!(!parse_allow_title_time_critical(Some("false")));
        // Opt-out enables TIME_CRITICAL passthrough.
        for v in ["1", " 1 ", "on", "ON", "true", "yes"] {
            assert!(parse_allow_title_time_critical(Some(v)), "{v:?}");
        }

        // Clamped when opt-out is false.
        assert_eq!(clamp_title_priority(15, false), THREAD_PRIORITY_HIGHEST);
        assert_eq!(clamp_title_priority(3, false), THREAD_PRIORITY_HIGHEST);
        for p in [-15, -2, -1, 0, 1, 2] {
            assert_eq!(clamp_title_priority(p, false), p);
            assert_eq!(clamp_title_priority(p, true), p);
        }
        // Unclamped when opt-out is true.
        assert_eq!(clamp_title_priority(15, true), 15);
        assert_eq!(clamp_title_priority(3, true), 3);
    }

    #[test]
    fn submit_core_alone_off_gives_all_pcores_to_title_and_elevates_frame_priority() {
        use super::{
            THREAD_PRIORITY_ABOVE_NORMAL, THREAD_PRIORITY_NORMAL, compute_bound_masks,
            resolved_frame_priority,
        };
        let pcores = 0x0fffusize; // 0-11 (6P)
        let (title_off, layer_off) = compute_bound_masks(pcores, None, None);
        assert_eq!(title_off, 0x0fff);
        assert_eq!(layer_off, 0x0fff);
        assert_eq!(
            resolved_frame_priority(title_off, layer_off, None),
            THREAD_PRIORITY_ABOVE_NORMAL
        );

        // Contrast with SCA=1 (reserved core 5 = 0x0c00): title=0-9, frame=10-11, prio=normal.
        let (title_on, layer_on) = compute_bound_masks(pcores, Some(0x0c00), None);
        assert_eq!(title_on, 0x03ff);
        assert_eq!(layer_on, 0x0c00);
        assert_eq!(
            resolved_frame_priority(title_on, layer_on, None),
            THREAD_PRIORITY_NORMAL
        );
    }

    #[test]
    fn mmcss_only_targets_submit_and_relay_layer_threads() {
        use super::{parse_mmcss, should_register_mmcss};
        assert!(parse_mmcss(None));
        assert!(parse_mmcss(Some("1")));
        assert!(!parse_mmcss(Some("0")));
        assert!(!parse_mmcss(Some("off")));

        assert!(should_register_mmcss(Some("larp-submit")));
        assert!(should_register_mmcss(Some("larp-relay")));
        assert!(!should_register_mmcss(Some("larp-wide-0")));
        assert!(!should_register_mmcss(Some("larp-wide-3")));
        assert!(!should_register_mmcss(Some("larp-textures")));
        assert!(!should_register_mmcss(Some("larp-late-wait")));
        assert!(!should_register_mmcss(None));
    }

    #[test]
    fn ideal_pcore_staggers_across_physical_pcore_primary_threads() {
        use super::next_ideal_pcore;
        let pcores = [0x0003usize, 0x000c, 0x0030, 0x00c0, 0x0300, 0x0c00];
        let got: Vec<u8> = (0..8)
            .map(|t| next_ideal_pcore(0x0fff, &pcores, t).unwrap())
            .collect();
        assert_eq!(got, vec![0, 2, 4, 6, 8, 10, 0, 2]);
        // Respects reserved submit core mask (`0x03ff` -> only cores 0..4).
        let got_sca: Vec<u8> = (0..6)
            .map(|t| next_ideal_pcore(0x03ff, &pcores, t).unwrap())
            .collect();
        assert_eq!(got_sca, vec![0, 2, 4, 6, 8, 0]);
        assert_eq!(next_ideal_pcore(0x0fff, &[], 0), None);
    }
}
