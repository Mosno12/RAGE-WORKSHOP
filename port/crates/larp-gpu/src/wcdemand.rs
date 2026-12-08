//! The title's write-combined heap, committed as it is used.
//!
//! The title commits the whole heap at start (`xmem_init_memtype_heaps`,
//! the console's size for it) and its allocator hands out ranges of it;
//! an allocation that finds no room stops the title at a break. The
//! allocator keeps its books beside the heap, not in it, and takes and
//! frees through two entries of its class (`xmem_extheap_alloc_vfn`,
//! `xmem_extheap_free_vfn`).
//! Nothing of the title's needs a byte of the heap
//! outside a live allocation, and none relies on an allocation's memory
//! being cleared.
//!
//! So the heap is only reserved here ([`on_demand`], asked by
//! `XMemVirtualAlloc`), at a size no quality option reaches, and the two
//! entries are detoured: an allocation's pages are committed when the
//! allocator hands it out ([`allocated`]), and when it is freed the pages
//! no neighbour shares are given back ([`freeing`]). The process then
//! holds what the title has allocated, not the console's worst case.
//!
//! The pages are given back before the allocator hears of the free: until
//! then no other allocation can be handed their range, and one handed a
//! neighbouring range meanwhile commits its own pages again before its
//! caller has the address.
//!
//! On the console a freed range stays readable. A read or write of the
//! heap outside a live allocation (the title's after a free, or one of
//! ours of a buffer just released) faults here; the handler commits the
//! page and has the instruction run again, and the count is in the memory
//! line ([`figures`]).

use std::collections::{BTreeMap, VecDeque};
use std::sync::{Condvar, Mutex, OnceLock};
use std::sync::atomic::{AtomicBool, AtomicU64, AtomicUsize, Ordering::Relaxed};

use windows_sys::Win32::System::Memory::{MEM_COMMIT, MEM_DECOMMIT, VirtualAlloc, VirtualFree};
use windows_sys::Win32::System::SystemInformation::{GlobalMemoryStatusEx, MEMORYSTATUSEX};

/// The host's page.
const PAGE: usize = 4096;
/// Minimum idle age before deferred WC-heap pages may be batch-decommitted
/// when idle bytes exceed the warm ceiling.
const DEFER_AGE_MS: u64 = 10_000;
/// Maximum bytes decommitted in a single background trim step so the lock
/// hold stays brief even during massive streaming transitions.
const TRIM_STEP_BYTES: usize = 2 << 20;

/// The title's allocator object for the heap, 0 until [`arm`].
static ALLOCATOR: AtomicUsize = AtomicUsize::new(0);
/// The heap's reservation and the protection its pages are committed with,
/// zeros until [`reserved`].
static RANGE: [AtomicUsize; 2] = [const { AtomicUsize::new(0) }; 2];
static PROTECT: AtomicUsize = AtomicUsize::new(0);

struct HeapState {
    /// Live allocations by address: their lengths.
    live: BTreeMap<usize, usize>,
    /// Reservation base for `committed_bits`.
    base: usize,
    /// Total 4 KiB pages covered by `committed_bits`.
    pages: usize,
    /// 1 bit per 4 KiB page currently committed in Windows VM (live or warm-idle).
    committed_bits: Vec<u64>,
    /// Freed unshared page ranges `[from, to)` waiting for lazy background
    /// decommit if total idle committed memory exceeds [`warm_ceiling`].
    deferred: VecDeque<(usize, usize, u64)>,
    /// Approximate bytes in `deferred` kept warm-committed for zero-syscall reuse.
    idle_bytes: usize,
}

impl HeapState {
    const fn new() -> Self {
        Self {
            live: BTreeMap::new(),
            base: 0,
            pages: 0,
            committed_bits: Vec::new(),
            deferred: VecDeque::new(),
            idle_bytes: 0,
        }
    }

    fn init(&mut self, base: usize, len: usize) {
        let pages = len.div_ceil(PAGE);
        self.base = base;
        self.pages = pages;
        self.committed_bits = vec![0u64; pages.div_ceil(64)];
        self.deferred.clear();
        self.idle_bytes = 0;
    }

    #[inline]
    fn page_range(&self, from: usize, to: usize) -> Option<(usize, usize)> {
        if self.pages == 0 || from < self.base || to <= from {
            return None;
        }
        let first = (from - self.base) / PAGE;
        let end = ((to - self.base) / PAGE).min(self.pages);
        (first < end).then_some((first, end))
    }

    fn all_committed(&self, from: usize, to: usize) -> bool {
        let Some((first, end)) = self.page_range(from, to) else {
            return false;
        };
        bits_all_set(&self.committed_bits, first, end)
    }

    fn mark_committed(&mut self, from: usize, to: usize) -> usize {
        let Some((first, end)) = self.page_range(from, to) else {
            return 0;
        };
        bits_set(&mut self.committed_bits, first, end) * PAGE
    }

    fn clear_committed(&mut self, from: usize, to: usize) {
        if let Some((first, end)) = self.page_range(from, to) {
            bits_clear(&mut self.committed_bits, first, end);
        }
    }
}

fn bits_all_set(bits: &[u64], first: usize, end: usize) -> bool {
    let mut p = first;
    while p < end {
        let word = p >> 6;
        let bit = p & 63;
        let take = (64 - bit).min(end - p);
        let mask = if take == 64 { u64::MAX } else { ((1u64 << take) - 1) << bit };
        if (bits[word] & mask) != mask {
            return false;
        }
        p += take;
    }
    true
}

/// Sets bits `[first, end)` and returns how many bits were ALREADY `1`.
fn bits_set(bits: &mut [u64], first: usize, end: usize) -> usize {
    let mut already = 0usize;
    let mut p = first;
    while p < end {
        let word = p >> 6;
        let bit = p & 63;
        let take = (64 - bit).min(end - p);
        let mask = if take == 64 { u64::MAX } else { ((1u64 << take) - 1) << bit };
        already += (bits[word] & mask).count_ones() as usize;
        bits[word] |= mask;
        p += take;
    }
    already
}

fn bits_clear(bits: &mut [u64], first: usize, end: usize) {
    let mut p = first;
    while p < end {
        let word = p >> 6;
        let bit = p & 63;
        let take = (64 - bit).min(end - p);
        let mask = if take == 64 { u64::MAX } else { ((1u64 << take) - 1) << bit };
        bits[word] &= !mask;
        p += take;
    }
}

/// Clips `[from, to)` against any currently-live allocations in `live`,
/// returning sub-ranges of whole 4 KiB pages that no live allocation touches.
fn clip_against_live(live: &BTreeMap<usize, usize>, from: usize, to: usize, out: &mut Vec<(usize, usize)>) {
    out.clear();
    if from >= to {
        return;
    }
    let mut cur = from;
    if let Some((&a, &n)) = live.range(..from).next_back() {
        let live_end = (a + n).next_multiple_of(PAGE);
        if live_end > cur {
            cur = live_end;
        }
    }
    if cur >= to {
        return;
    }
    for (&a, &n) in live.range(cur..to) {
        let live_start = a & !(PAGE - 1);
        if live_start > cur {
            out.push((cur, live_start.min(to)));
        }
        let live_end = (a + n).next_multiple_of(PAGE);
        if live_end > cur {
            cur = live_end;
        }
        if cur >= to {
            return;
        }
    }
    if cur < to {
        out.push((cur, to));
    }
}

/// Live allocations + committed-page bitmap + lazy decommit ring.
static STATE: Mutex<HeapState> = Mutex::new(HeapState::new());
/// Wakeup for the lazy E-core trimmer thread when idle committed bytes exceed ceiling.
static TRIM_WAKE: (Mutex<bool>, Condvar) = (Mutex::new(false), Condvar::new());
static TRIM_STARTED: AtomicBool = AtomicBool::new(false);
/// Bytes committed now and at most, pages committed by the handler, and
/// commits the host refused; then, since [`figures`] last took them, the
/// commits of [`allocated`], nanoseconds in them, the decommits of
/// [`freeing`] and nanoseconds in them (each under the live allocations'
/// lock, in every build).
static COUNTS: [AtomicU64; 8] = [const { AtomicU64::new(0) }; 8];
const COMMITS: usize = 4;
const COMMIT_NS: usize = 5;
const DECOMMITS: usize = 6;
const DECOMMIT_NS: usize = 7;
/// Frames presented when [`figures`] last took the per-frame counts.
static FIGURES_FRAME: AtomicU64 = AtomicU64::new(0);

fn now_ms() -> u64 {
    static START: OnceLock<std::time::Instant> = OnceLock::new();
    START.get_or_init(std::time::Instant::now).elapsed().as_millis() as u64
}

fn warm_ceiling() -> usize {
    static CEILING: OnceLock<usize> = OnceLock::new();
    *CEILING.get_or_init(|| {
        if let Ok(v) = std::env::var("LARP_WCHEAP_WARM_MB")
            && let Ok(mb) = v.trim().parse::<usize>()
        {
            tracing::info!(warm_mb = mb, "write-combined heap: warm ceiling (LARP_WCHEAP_WARM_MB)");
            return mb.saturating_mul(1 << 20);
        }
        let mut status: MEMORYSTATUSEX = unsafe { std::mem::zeroed() };
        status.dwLength = std::mem::size_of::<MEMORYSTATUSEX>() as u32;
        let total_gib = if unsafe { GlobalMemoryStatusEx(&mut status) } != 0 {
            status.ullTotalPhys >> 30
        } else {
            16
        };
        let mb = if total_gib >= 24 {
            1024
        } else if total_gib >= 16 {
            512
        } else {
            256
        };
        tracing::info!(total_gib, warm_mb = mb, "write-combined heap: deferred decommit warm ceiling");
        mb << 20
    })
}

fn wake_trimmer() {
    if !TRIM_STARTED.swap(true, Relaxed) {
        let _ = std::thread::Builder::new().name("larp-wcheap-trim".into()).spawn(trim_worker);
    }
    let mut pending = TRIM_WAKE.0.lock().unwrap_or_else(|e| e.into_inner());
    *pending = true;
    TRIM_WAKE.1.notify_one();
}

fn trim_worker() {
    larp_core::cpu::pin_background_thread("wcheap-trim");
    let mut clipped: Vec<(usize, usize)> = Vec::new();
    loop {
        {
            let mut pending = TRIM_WAKE.0.lock().unwrap_or_else(|e| e.into_inner());
            while !*pending {
                pending = TRIM_WAKE.1.wait(pending).unwrap_or_else(|e| e.into_inner());
            }
            *pending = false;
        }
        let ceiling = warm_ceiling();
        loop {
            let mut trimmed_this_step = 0usize;
            let more = {
                let mut state = state();
                let now = now_ms();
                while trimmed_this_step < TRIM_STEP_BYTES
                    && (state.idle_bytes > ceiling || state.deferred.len() > 8192)
                {
                    let Some(&(from, to, freed_at)) = state.deferred.front() else {
                        state.idle_bytes = 0;
                        break;
                    };
                    // Keep recently-freed pages warm unless idle bytes are well above ceiling.
                    if state.idle_bytes <= ceiling.saturating_add(ceiling / 2)
                        && now.saturating_sub(freed_at) < DEFER_AGE_MS
                    {
                        break;
                    }
                    state.deferred.pop_front();
                    state.idle_bytes = state.idle_bytes.saturating_sub(to - from);
                    clip_against_live(&state.live, from, to, &mut clipped);
                    for &(a, b) in &clipped {
                        if a < b && state.all_committed(a, b) {
                            let started = std::time::Instant::now();
                            // SAFETY: whole pages of the heap reservation verified outside `state.live`
                            // under `STATE` lock, so no live allocation can occupy or claim them concurrently.
                            unsafe { VirtualFree(a as *mut _, b - a, MEM_DECOMMIT) };
                            COUNTS[DECOMMIT_NS].fetch_add(started.elapsed().as_nanos() as u64, Relaxed);
                            COUNTS[DECOMMITS].fetch_add(1, Relaxed);
                            state.clear_committed(a, b);
                            trimmed_this_step += b - a;
                        }
                    }
                }
                if state.deferred.is_empty() {
                    state.idle_bytes = 0;
                }
                (state.idle_bytes > ceiling || state.deferred.len() > 8192)
                    && trimmed_this_step >= TRIM_STEP_BYTES
            };
            if !more {
                break;
            }
            std::thread::yield_now();
        }
    }
}

/// The detours on the allocator's entries are in place for the allocator
/// object at `allocator`: from now on the heap's reservation is not
/// committed. Call before the title runs.
pub fn arm(allocator: usize) {
    ALLOCATOR.store(allocator, Relaxed);
}

/// Whether a reservation with these arguments of `XMemVirtualAlloc` is the
/// heap's and is to be made without its commit.
pub fn on_demand(kind: u32, flags: u64, protect: u32) -> bool {
    ALLOCATOR.load(Relaxed) != 0 && crate::regions::is_wc_heap(kind, flags, protect)
}

/// The heap was reserved at `[base, base + len)`, its pages to be
/// committed with the host protection `protect`.
pub fn reserved(base: usize, len: usize, protect: u32) {
    PROTECT.store(protect as usize, Relaxed);
    state().init(base, len);
    RANGE[1].store(base + len, Relaxed);
    RANGE[0].store(base, Relaxed);
    install();
}

fn in_range(at: usize) -> bool {
    let base = RANGE[0].load(Relaxed);
    base != 0 && base <= at && at < RANGE[1].load(Relaxed)
}

fn state() -> std::sync::MutexGuard<'static, HeapState> {
    STATE.lock().unwrap_or_else(|e| e.into_inner())
}

/// The allocator object `allocator` handed out `[at, at + len)`: its pages
/// are committed before the caller has the address.
pub fn allocated(allocator: usize, at: usize, len: usize) {
    if at == 0 || allocator != ALLOCATOR.load(Relaxed) || !in_range(at) {
        return;
    }
    let len = len.max(1);
    let (from, to) = (at & !(PAGE - 1), (at + len).next_multiple_of(PAGE));
    let defer = crate::perf_flags::opt_wcheap_defer_decommit();
    let mut state = state();
    state.live.insert(at, len);
    if defer && state.all_committed(from, to) {
        // Warm-committed fast path: zero kernel VirtualAlloc syscall and zero zero-page faults.
        state.idle_bytes = state.idle_bytes.saturating_sub(to - from);
        let now = COUNTS[0].fetch_add((to - from) as u64, Relaxed) + (to - from) as u64;
        COUNTS[1].fetch_max(now, Relaxed);
        return;
    }
    let started = std::time::Instant::now();
    // SAFETY: pages of the heap's reservation; committing a committed page
    // leaves it as it is.
    let done = unsafe { VirtualAlloc(from as *const _, to - from, MEM_COMMIT, PROTECT.load(Relaxed) as u32) };
    COUNTS[COMMIT_NS].fetch_add(started.elapsed().as_nanos() as u64, Relaxed);
    COUNTS[COMMITS].fetch_add(1, Relaxed);
    if done.is_null() {
        let error = std::io::Error::last_os_error();
        COUNTS[3].fetch_add(1, Relaxed);
        tracing::error!(at = format_args!("{at:#x}"), len, %error, "write-combined heap: an allocation's pages could not be committed");
        return;
    }
    let reused = state.mark_committed(from, to);
    if defer && reused > 0 {
        state.idle_bytes = state.idle_bytes.saturating_sub(reused);
    }
    let now = COUNTS[0].fetch_add((to - from) as u64, Relaxed) + (to - from) as u64;
    COUNTS[1].fetch_max(now, Relaxed);
}

/// The allocator object `allocator` is about to free the allocation at
/// `at`: the pages no live neighbour shares are given back (or kept warm-committed
/// when `LARP_OPT_WCHEAP_DEFER_DECOMMIT` is enabled).
pub fn freeing(allocator: usize, at: usize) {
    if at == 0 || allocator != ALLOCATOR.load(Relaxed) || !in_range(at) {
        return;
    }
    let defer = crate::perf_flags::opt_wcheap_defer_decommit();
    let wake = {
        let mut state = state();
        let Some(len) = state.live.remove(&at) else {
            return;
        };
        let below = state.live.range(..at).next_back().map_or(0, |(&a, &n)| a + n);
        let above = state.live.range(at..).next().map_or(usize::MAX, |(&a, _)| a);
        let from = (at & !(PAGE - 1)).max(below.next_multiple_of(PAGE));
        let to = (at + len).next_multiple_of(PAGE).min(above & !(PAGE - 1));
        // What the commit counted and this does not give back stays counted
        // with the neighbours that share it: the figure is pages, not bytes
        // asked for, and a page two allocations share was counted by each.
        COUNTS[0].fetch_sub(((at + len).next_multiple_of(PAGE) - (at & !(PAGE - 1))) as u64, Relaxed);
        if from < to {
            if defer {
                let now = now_ms();
                if let Some(back) = state.deferred.back_mut()
                    && back.1 == from
                {
                    back.1 = to;
                    back.2 = now;
                } else {
                    state.deferred.push_back((from, to, now));
                }
                state.idle_bytes = state.idle_bytes.saturating_add(to - from);
                state.idle_bytes > warm_ceiling() || state.deferred.len() > 8192
            } else {
                let started = std::time::Instant::now();
                // SAFETY: whole pages of the heap's reservation that no live
                // allocation reaches; the allocator has not freed the range yet,
                // so none is handed it meanwhile.
                unsafe { VirtualFree(from as *mut _, to - from, MEM_DECOMMIT) };
                COUNTS[DECOMMIT_NS].fetch_add(started.elapsed().as_nanos() as u64, Relaxed);
                COUNTS[DECOMMITS].fetch_add(1, Relaxed);
                state.clear_committed(from, to);
                false
            }
        } else {
            false
        }
    };
    if wake {
        wake_trimmer();
    }
}

/// Bytes of the heap committed for live allocations now and at most (a
/// page two allocations share counted for each), pages the handler
/// committed for an access outside a live allocation, and commits the host
/// refused; then per frame since the last call, commits, milliseconds in
/// them, decommits and milliseconds in them. `None` while the heap is the
/// title's own commit.
pub(crate) fn figures() -> Option<([u64; 4], [f64; 4])> {
    if RANGE[0].load(Relaxed) == 0 {
        return None;
    }
    let now = crate::queue::presented();
    let frames = now.saturating_sub(FIGURES_FRAME.swap(now, Relaxed)).max(1) as f64;
    let per_frame = [COMMITS, COMMIT_NS, DECOMMITS, DECOMMIT_NS].map(|i| {
        let n = COUNTS[i].swap(0, Relaxed) as f64 / frames;
        if i == COMMIT_NS || i == DECOMMIT_NS { n / 1e6 } else { n }
    });
    Some((std::array::from_fn(|i| COUNTS[i].load(Relaxed)), per_frame))
}

/// Installs the handler for an access of the heap outside a live
/// allocation, once.
fn install() {
    use windows_sys::Win32::Foundation::{EXCEPTION_ACCESS_VIOLATION, NTSTATUS};
    use windows_sys::Win32::System::Diagnostics::Debug::{
        AddVectoredExceptionHandler, EXCEPTION_CONTINUE_EXECUTION, EXCEPTION_CONTINUE_SEARCH, EXCEPTION_POINTERS,
    };
    unsafe extern "system" fn outside(info: *mut EXCEPTION_POINTERS) -> i32 {
        // SAFETY: the system passes the exception being dispatched.
        let r = unsafe { &*(*info).ExceptionRecord };
        if r.ExceptionCode != EXCEPTION_ACCESS_VIOLATION as NTSTATUS || r.NumberParameters < 2 {
            return EXCEPTION_CONTINUE_SEARCH;
        }
        let (what, at) = (r.ExceptionInformation[0], r.ExceptionInformation[1]);
        if what > 1 || !in_range(at) {
            return EXCEPTION_CONTINUE_SEARCH;
        }
        let page = at & !(PAGE - 1);
        // SAFETY: a page of the heap's reservation. No lock is taken: a
        // free giving the same page back at this moment leaves it to fault
        // once more.
        if unsafe { VirtualAlloc(page as *const _, PAGE, MEM_COMMIT, PROTECT.load(Relaxed) as u32) }.is_null() {
            return EXCEPTION_CONTINUE_SEARCH;
        }
        if COUNTS[2].fetch_add(1, Relaxed) < 8 {
            tracing::warn!(
                at = format_args!("{at:#x}"),
                code = format_args!("{:#x}", r.ExceptionAddress as usize),
                write = what == 1,
                "write-combined heap: an access outside a live allocation, its page committed"
            );
        }
        EXCEPTION_CONTINUE_EXECUTION
    }
    static ONCE: std::sync::Once = std::sync::Once::new();
    // SAFETY: a handler that reads the record it is given and commits
    // memory of ours.
    ONCE.call_once(|| unsafe {
        AddVectoredExceptionHandler(1, Some(outside));
    });
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn committed_bitmap_tracks_multi_word_ranges() {
        let mut bits = vec![0u64; 4];
        assert!(!bits_all_set(&bits, 0, 1));
        assert_eq!(bits_set(&mut bits, 60, 132), 0);
        assert!(bits_all_set(&bits, 60, 132));
        assert!(!bits_all_set(&bits, 59, 132));
        assert!(!bits_all_set(&bits, 60, 133));
        assert_eq!(bits_set(&mut bits, 62, 130), 68);
        bits_clear(&mut bits, 64, 128);
        assert!(!bits_all_set(&bits, 60, 132));
        assert!(bits_all_set(&bits, 60, 64));
        assert!(bits_all_set(&bits, 128, 132));
    }

    #[test]
    fn clip_against_live_preserves_reallocated_pages() {
        let mut live = BTreeMap::new();
        live.insert(0x10000, 0x2500); // touches pages 0x10000..0x13000
        live.insert(0x16000, 0x1000); // touches page 0x16000..0x17000
        let mut out = Vec::new();
        clip_against_live(&live, 0x11000, 0x19000, &mut out);
        assert_eq!(out, vec![(0x13000, 0x16000), (0x17000, 0x19000)]);
    }
}
