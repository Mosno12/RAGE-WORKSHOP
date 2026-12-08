//! Asynchronous GPU submission lane (`LARP_OPT_ASYNC_SUBMIT`).
//!
//! Moves `Host::submit` preparation (write-watch queries, shadow refreshes,
//! snapshots, uploads, `ExecuteCommandLists`) and `Host::present` off the
//! title's submitting/present threads onto a dedicated `ABOVE_NORMAL`
//! `larp-submit` worker thread, preserving strict per-queue submission order
//! and cross-queue wait/signal/value-gate semantics.
//!
//! Frame depth is strictly capped at `frames_most = 1` to respect RAGE
//! `TileHeap` fence-retirement invariants.

use std::collections::VecDeque;
use std::sync::atomic::{AtomicU64, Ordering};
use std::sync::{Arc, Condvar, Mutex, OnceLock};
use std::time::{Duration, Instant};

use crate::object::This;

/// Maximum consecutive ready parts coalesced into one `Host::submit`
/// (`LARP_OPT_JOIN_PARTS`).
pub(crate) const MAX_JOIN_PARTS: usize = 8;
/// Maximum host lists combined across joined parts in one submission.
pub(crate) const MAX_JOIN_LISTS: usize = 64;
/// Hybrid spin window when blocked on a CPU-writable memory value gate.
const VALUE_SPIN_US: u64 = 200;

/// Reference-counted handle to a console `Fence` object (`IUnknown::AddRef`/`Release`),
/// keeping the fence alive while queued in the async lane even if the title releases it.
pub(crate) struct FenceRef(usize);

impl FenceRef {
    pub(crate) fn retain(this: This) -> Self {
        if !this.is_null() {
            crate::object::add_ref(this);
        }
        Self(this as usize)
    }

    #[inline]
    pub(crate) fn as_this(&self) -> This {
        self.0 as This
    }

    #[inline]
    pub(crate) fn addr(&self) -> usize {
        self.0
    }
}

impl Clone for FenceRef {
    fn clone(&self) -> Self {
        Self::retain(self.as_this())
    }
}

impl Drop for FenceRef {
    fn drop(&mut self) {
        if self.0 != 0 {
            let this = self.as_this();
            // SAFETY: `this` is a live `crate::object::Object` whose vtable slot 2
            // is `IUnknown::Release`.
            unsafe {
                let table = (*this).table();
                let release: extern "system" fn(This) -> u32 = std::mem::transmute(*table.add(2));
                release(this);
            }
        }
    }
}

/// One queued queue-side operation in submission order.
enum Job {
    Wait(FenceRef, u64),
    Value(crate::list::ValueWait),
    Run {
        kind: u32,
        lists: Vec<crate::list::Detached>,
        order: Vec<usize>,
        after: [u64; 2],
    },
    Signal(FenceRef, u64),
    Present {
        texture: Option<Arc<crate::resource::HostTexture>>,
        over: Vec<Arc<crate::resource::HostTexture>>,
        frame: u64,
        resource: usize,
    },
}

// SAFETY: D3D12 COM objects and detached command lists are free-threaded and
// owned exclusively by the lane once enqueued until handed to `larp-submit`.
unsafe impl Send for Job {}

struct Entry {
    number: u64,
    queue: usize,
    job: Job,
}

enum Ask {
    Wait(FenceRef, u64),
    Value(crate::list::ValueWait),
    Present,
}

impl Job {
    fn ask(&self) -> Option<Ask> {
        match self {
            Job::Wait(fence, val) => Some(Ask::Wait(fence.clone(), *val)),
            Job::Value(wait) => Some(Ask::Value(*wait)),
            Job::Present { .. } => Some(Ask::Present),
            Job::Run { .. } | Job::Signal(..) => None,
        }
    }

    fn shows(&self) -> bool {
        matches!(self, Job::Present { .. })
    }

    fn runs(&self) -> bool {
        matches!(self, Job::Run { .. })
    }
}

struct LaneState {
    items: VecDeque<Entry>,
    next: u64,
    running: Option<usize>,
    asked: u64,
    served: u64,
    presents: usize,
    runs: usize,
    /// Per-queue cross-queue fence marks accumulated from met `Wait`/`Value`
    /// gates, consumed by the next `Run` on that queue.
    after_by_queue: Vec<(usize, [u64; 2])>,
    work_sleeping: bool,
    moved_waiters: usize,
}

impl LaneState {
    const fn new() -> Self {
        Self {
            items: VecDeque::new(),
            next: 0,
            running: None,
            asked: 0,
            served: 0,
            presents: 0,
            runs: 0,
            after_by_queue: Vec::new(),
            work_sleeping: false,
            moved_waiters: 0,
        }
    }

    fn merge_after(&mut self, queue: usize, after: [u64; 2]) {
        if after == [0; 2] {
            return;
        }
        if let Some(entry) = self.after_by_queue.iter_mut().find(|e| e.0 == queue) {
            entry.1[0] = entry.1[0].max(after[0]);
            entry.1[1] = entry.1[1].max(after[1]);
        } else {
            self.after_by_queue.push((queue, after));
        }
    }

    fn take_after(&mut self, queue: usize) -> [u64; 2] {
        if let Some(i) = self.after_by_queue.iter().position(|e| e.0 == queue) {
            self.after_by_queue.swap_remove(i).1
        } else {
            [0; 2]
        }
    }

    fn put(&mut self, queue: usize, job: Job) {
        self.presents += usize::from(job.shows());
        self.runs += usize::from(job.runs());
        let number = self.next;
        self.next += 1;
        self.items.push_back(Entry { number, queue, job });
    }
}

struct Lane {
    state: Mutex<LaneState>,
    work: Condvar,
    moved: Condvar,
}

impl Lane {
    const fn new() -> Self {
        Self {
            state: Mutex::new(LaneState::new()),
            work: Condvar::new(),
            moved: Condvar::new(),
        }
    }

    fn lock(&self) -> std::sync::MutexGuard<'_, LaneState> {
        self.state.lock().unwrap_or_else(|e| e.into_inner())
    }

    fn push_one(&self, queue: usize, job: Job) {
        let wake = {
            let mut state = self.lock();
            state.put(queue, job);
            state.asked += 1;
            std::mem::replace(&mut state.work_sleeping, false)
        };
        if wake {
            self.work.notify_one();
        }
    }

    fn push_vec(&self, queue: usize, jobs: Vec<Job>) {
        if jobs.is_empty() {
            return;
        }
        let wake = {
            let mut state = self.lock();
            for job in jobs {
                state.put(queue, job);
            }
            state.asked += 1;
            std::mem::replace(&mut state.work_sleeping, false)
        };
        if wake {
            self.work.notify_one();
        }
    }

    fn push_behind(&self, queue: usize, always: bool, job: Job, now: impl FnOnce()) {
        let wake = {
            let mut state = self.lock();
            if always || state.running == Some(queue) || state.items.iter().any(|e| e.queue == queue) {
                state.put(queue, job);
                state.asked += 1;
                std::mem::replace(&mut state.work_sleeping, false)
            } else {
                drop(state);
                now();
                return;
            }
        };
        if wake {
            self.work.notify_one();
        }
    }

    fn wake(&self) {
        let wake = {
            let mut state = self.lock();
            if state.items.is_empty() {
                return;
            }
            state.asked += 1;
            std::mem::replace(&mut state.work_sleeping, false)
        };
        if wake {
            self.work.notify_one();
        }
    }

    fn drain(&self) {
        let mut state = self.lock();
        if state.items.is_empty() && state.running.is_none() {
            return;
        }
        state.asked += 1;
        let ticket = state.asked;
        if std::mem::replace(&mut state.work_sleeping, false) {
            self.work.notify_one();
        }
        state.moved_waiters += 1;
        while state.served < ticket {
            state = self.moved.wait(state).unwrap_or_else(|e| e.into_inner());
        }
        state.moved_waiters -= 1;
    }

    fn wait_presents(&self, most: usize) {
        let mut state = self.lock();
        if state.presents <= most {
            return;
        }
        state.moved_waiters += 1;
        while state.presents > most {
            state = self.moved.wait(state).unwrap_or_else(|e| e.into_inner());
        }
        state.moved_waiters -= 1;
    }

    fn wait_runs(&self, most: usize) {
        let mut state = self.lock();
        if !(state.runs > most && state.served < state.asked) {
            return;
        }
        state.moved_waiters += 1;
        while state.runs > most && state.served < state.asked {
            state = self.moved.wait(state).unwrap_or_else(|e| e.into_inner());
        }
        state.moved_waiters -= 1;
    }

    fn serve(&self) -> ! {
        let mut heads: Vec<(u64, usize, Option<Ask>)> = Vec::with_capacity(8);
        let mut blocked_values: Vec<crate::list::ValueWait> = Vec::with_capacity(4);
        loop {
            let (asked, limit) = {
                let mut state = self.lock();
                while state.asked == state.served {
                    if state.items.is_empty() {
                        state.work_sleeping = true;
                        let _noted = crate::stall::doing(crate::stall::Doing::Idle, 0);
                        state = self.work.wait(state).unwrap_or_else(|e| e.into_inner());
                        state.work_sleeping = false;
                    } else if !blocked_values.is_empty() {
                        // Brief hybrid spin outside the lock so CPU-written memory value gates
                        // wake in microseconds instead of sleeping 1-15 ms on Windows timers.
                        drop(state);
                        let met_fast = spin_check_values(&blocked_values);
                        state = self.lock();
                        if met_fast || state.asked != state.served {
                            break;
                        }
                        state.work_sleeping = true;
                        let (guard, timed) = self
                            .work
                            .wait_timeout(state, Duration::from_millis(1))
                            .unwrap_or_else(|e| e.into_inner());
                        state = guard;
                        state.work_sleeping = false;
                        if timed.timed_out() {
                            break;
                        }
                    } else {
                        state.work_sleeping = true;
                        let (guard, timed) = self
                            .work
                            .wait_timeout(state, Duration::from_millis(1))
                            .unwrap_or_else(|e| e.into_inner());
                        state = guard;
                        state.work_sleeping = false;
                        if timed.timed_out() {
                            break;
                        }
                    }
                }
                (state.asked, state.next)
            };
            blocked_values.clear();
            while self.step_with(limit, &mut heads, &mut blocked_values) {}
            let wake_moved = {
                let mut state = self.lock();
                state.served = state.served.max(asked);
                state.moved_waiters > 0
            };
            if wake_moved {
                self.moved.notify_all();
            }
        }
    }

    fn step_with(
        &self,
        limit: u64,
        heads: &mut Vec<(u64, usize, Option<Ask>)>,
        blocked_values: &mut Vec<crate::list::ValueWait>,
    ) -> bool {
        heads.clear();
        let (entry, forced, met_after): (Entry, bool, [u64; 2]) = {
            let mut state = self.lock();
            let Some(front) = state.items.front() else {
                return false;
            };
            if front.number >= limit {
                return false;
            }
            let first_ask = front.job.ask();
            if first_ask.is_none() || matches!(first_ask, Some(Ask::Present)) {
                // Fast path: oldest entry in the entire lane is immediately runnable
                // (a Present at index 0 has nothing ahead of it).
                let entry = state.items.pop_front().unwrap();
                state.running = Some(entry.queue);
                (entry, false, [0; 2])
            } else {
                let mut first_present = false;
                heads.push((front.number, front.queue, first_ask));
                for e in state.items.iter().skip(1).take_while(|e| e.number < limit) {
                    if e.job.shows() {
                        first_present = true;
                    }
                    if !heads.iter().any(|h| h.1 == e.queue) {
                        heads.push((e.number, e.queue, e.job.ask()));
                    }
                }
                let first_num = heads[0].0;
                drop(state);

                let mut chosen: Option<(u64, [u64; 2])> = None;
                for (num, _, ask) in heads.iter() {
                    match ask {
                        None => {
                            chosen = Some((*num, [0; 2]));
                            break;
                        }
                        Some(Ask::Present) => {
                            if *num == first_num {
                                chosen = Some((*num, [0; 2]));
                                break;
                            }
                        }
                        Some(Ask::Wait(fence, val)) => {
                            if crate::fence::value(fence.as_this()) >= *val {
                                chosen = Some((*num, [0; 2]));
                                break;
                            }
                            if let Some(after) = crate::host::late_fence_met(fence.addr(), *val) {
                                chosen = Some((*num, after));
                                break;
                            }
                        }
                        Some(Ask::Value(wait)) => {
                            if let Some(after) = crate::queue::value_met(wait) {
                                chosen = Some((*num, after));
                                break;
                            }
                        }
                    }
                }

                let (target_num, forced, met_after) = if let Some((num, after)) = chosen {
                    (num, false, after)
                } else if first_present {
                    // Present is queued behind unmet waits: force the oldest head
                    // so waits never stall across frame boundaries.
                    (first_num, true, [0; 2])
                } else {
                    for (_, _, ask) in heads.iter() {
                        if let Some(Ask::Value(wait)) = ask {
                            blocked_values.push(*wait);
                        }
                    }
                    return false;
                };

                let mut state = self.lock();
                let Some(pos) = state.items.iter().position(|e| e.number == target_num) else {
                    return false;
                };
                let entry = state.items.remove(pos).unwrap();
                state.running = Some(entry.queue);
                (entry, forced, met_after)
            }
        };

        let Entry { queue, job, .. } = entry;
        let shows = job.shows();
        let mut consumed_runs = usize::from(job.runs());
        let mut trailing_signals: Vec<(FenceRef, u64)> = Vec::new();

        match job {
            Job::Wait(fence, val) => {
                if !forced && met_after != [0; 2] {
                    self.lock().merge_after(queue, met_after);
                }
                if forced {
                    STATS[FORCED].fetch_add(1, Ordering::Relaxed);
                    static ONCE: AtomicU64 = AtomicU64::new(0);
                    if ONCE.fetch_add(1, Ordering::Relaxed) < 8 {
                        tracing::warn!(
                            queue = format_args!("{queue:#x}"),
                            fence = format_args!("{:#x}", fence.addr()),
                            target = val,
                            now = crate::fence::value(fence.as_this()),
                            "async submit: a queue stood at an unmet fence wait at a present; running on"
                        );
                    }
                }
            }
            Job::Value(wait) => {
                if !forced && met_after != [0; 2] {
                    self.lock().merge_after(queue, met_after);
                }
                if forced {
                    STATS[FORCED].fetch_add(1, Ordering::Relaxed);
                    static SEEN: AtomicU64 = AtomicU64::new(0);
                    if SEEN.fetch_add(1, Ordering::Relaxed) < 16 {
                        tracing::warn!(
                            queue = format_args!("{queue:#x}"),
                            ?wait,
                            "async submit: a wait for a memory value was not met at a present; running on"
                        );
                    }
                }
            }
            Job::Signal(fence, val) => {
                if !crate::host::late_signal(fence.addr(), val) {
                    crate::fence::set(fence.as_this(), val);
                }
            }
            Job::Run {
                kind,
                mut lists,
                mut order,
                mut after,
            } => {
                let queued_after = self.lock().take_after(queue);
                after[0] = after[0].max(queued_after[0]);
                after[1] = after[1].max(queued_after[1]);

                // Coalesce consecutive ready parts of the same queue (`LARP_OPT_JOIN_PARTS`).
                if crate::perf_flags::opt_join_parts() && !forced {
                    let mut parts_joined = 1usize;
                    while parts_joined < MAX_JOIN_PARTS && order.len() < MAX_JOIN_LISTS {
                        let next_entry = {
                            let mut state = self.lock();
                            let Some(pos) = state
                                .items
                                .iter()
                                .position(|e| e.queue == queue && e.number < limit)
                            else {
                                break;
                            };
                            match &state.items[pos].job {
                                Job::Wait(fence, val) => {
                                    let val = *val;
                                    let met_by_trailing = trailing_signals
                                        .iter()
                                        .any(|(f, v)| f.addr() == fence.addr() && *v >= val);
                                    if met_by_trailing || crate::fence::value(fence.as_this()) >= val {
                                        state.items.remove(pos);
                                        continue;
                                    }
                                    if let Some(more_after) = crate::host::late_fence_met(fence.addr(), val) {
                                        after[0] = after[0].max(more_after[0]);
                                        after[1] = after[1].max(more_after[1]);
                                        state.items.remove(pos);
                                        continue;
                                    }
                                    break;
                                }
                                Job::Value(wait) => {
                                    if let Some(more_after) = crate::queue::value_met(wait) {
                                        after[0] = after[0].max(more_after[0]);
                                        after[1] = after[1].max(more_after[1]);
                                        state.items.remove(pos);
                                        continue;
                                    }
                                    break;
                                }
                                Job::Signal(..) => {
                                    if let Some(Entry {
                                        job: Job::Signal(f, v),
                                        ..
                                    }) = state.items.remove(pos)
                                    {
                                        trailing_signals.push((f, v));
                                    }
                                    continue;
                                }
                                Job::Run {
                                    kind: next_kind,
                                    lists: next_lists,
                                    order: next_order,
                                    ..
                                } => {
                                    if *next_kind != kind
                                        || order.len() + next_order.len() > MAX_JOIN_LISTS
                                        || !crate::host::joinable(&lists, &order, next_lists, next_order)
                                    {
                                        break;
                                    }
                                    state.items.remove(pos)
                                }
                                Job::Present { .. } => break,
                            }
                        };
                        let Some(Entry {
                            job:
                                Job::Run {
                                    lists: more_lists,
                                    order: more_order,
                                    after: more_after,
                                    ..
                                },
                            ..
                        }) = next_entry
                        else {
                            break;
                        };
                        let base = lists.len();
                        order.extend(more_order.into_iter().map(|i| i + base));
                        lists.extend(more_lists);
                        after[0] = after[0].max(more_after[0]);
                        after[1] = after[1].max(more_after[1]);
                        parts_joined += 1;
                        consumed_runs += 1;
                        STATS[JOINED].fetch_add(1, Ordering::Relaxed);
                    }
                }

                let began = Instant::now();
                if let Some(host) = crate::host::host() {
                    host.execute_late(lists, order, crate::queues::for_kind(kind), after);
                } else {
                    drop(lists);
                }
                QUEUED_RUNS.fetch_sub(consumed_runs as u64, Ordering::Release);
                for (fence, val) in trailing_signals {
                    if !crate::host::late_signal(fence.addr(), val) {
                        crate::fence::set(fence.as_this(), val);
                    }
                }
                STATS[BUSY_US].fetch_add(began.elapsed().as_micros() as u64, Ordering::Relaxed);
            }
            Job::Present {
                texture,
                over,
                frame,
                resource,
            } => {
                let began = Instant::now();
                crate::queue::run_present_body(
                    texture.as_deref(),
                    &over,
                    frame,
                    resource as This,
                );
                STATS[BUSY_US].fetch_add(began.elapsed().as_micros() as u64, Ordering::Relaxed);
            }
        }

        let wake_moved = {
            let mut state = self.lock();
            state.running = None;
            state.presents -= usize::from(shows);
            state.runs -= consumed_runs;
            state.moved_waiters > 0
        };
        if wake_moved {
            self.moved.notify_all();
        }
        true
    }
}

/// Polls blocked memory-value waits briefly (`VALUE_SPIN_US`) before sleeping
/// on the condvar, cutting CPU gate wake latency from 1-15 ms to microseconds.
fn spin_check_values(waits: &[crate::list::ValueWait]) -> bool {
    let deadline = Instant::now() + Duration::from_micros(VALUE_SPIN_US);
    let mut iters = 0u32;
    loop {
        if waits.iter().any(|w| w.met()) {
            return true;
        }
        if Instant::now() >= deadline {
            return false;
        }
        iters += 1;
        if iters < 32 {
            std::hint::spin_loop();
        } else {
            // SAFETY: plain Win32 yield to runnable threads on this core.
            unsafe { windows_sys::Win32::System::Threading::SwitchToThread() };
            iters = 0;
        }
    }
}

static LANE: Lane = Lane::new();
/// Count of `Job::Run` submissions currently queued in `LANE` or being prepared
/// by `larp-submit` before `Host::submit` has pushed their `Flight`. Checked by
/// `host::retire` / `host::bury` so objects are never dropped ahead of queued runs.
static QUEUED_RUNS: AtomicU64 = AtomicU64::new(0);

static STATS: [AtomicU64; 6] = [const { AtomicU64::new(0) }; 6];
const RUNS: usize = 0;
const PRESENTS: usize = 1;
const JOINED: usize = 2;
const FORCED: usize = 3;
const BUSY_US: usize = 4;
const WAIT_PRESENT_US: usize = 5;

thread_local! {
    /// True on the `larp-submit` worker thread so `drain()` never self-deadlocks.
    static ON_SUBMIT_THREAD: std::cell::Cell<bool> = const { std::cell::Cell::new(false) };
}

/// Maximum in-flight presents allowed when `present()` returns: STRICTLY capped
/// at `1` (`frames_most = 1`) to preserve RAGE `TileHeap` fence-retirement safety.
fn frames_most() -> usize {
    static MOST: OnceLock<usize> = OnceLock::new();
    *MOST.get_or_init(|| {
        std::env::var("LARP_SUBMIT_FRAMES")
            .ok()
            .and_then(|v| v.trim().parse::<usize>().ok())
            .unwrap_or(1)
            .min(1)
    })
}

fn runs_most() -> usize {
    static MOST: OnceLock<usize> = OnceLock::new();
    *MOST.get_or_init(|| {
        std::env::var("LARP_SUBMIT_DEPTH")
            .ok()
            .and_then(|v| v.trim().parse::<usize>().ok())
            .unwrap_or(64)
            .max(1)
    })
}

fn started() -> bool {
    static ON: OnceLock<bool> = OnceLock::new();
    *ON.get_or_init(|| {
        if !crate::host::late() {
            return false;
        }
        let worker = || {
            crate::host::frame_thread();
            // SAFETY: raising our own submit worker thread priority to at least
            // ABOVE_NORMAL without clobbering a higher priority already set by
            // `frame_thread()` (e.g. `LARP_FRAME_PRIORITY=highest` -> `+2`).
            unsafe {
                use windows_sys::Win32::System::Threading::{
                    GetCurrentThread, GetThreadPriority, SetThreadPriority,
                    THREAD_PRIORITY_ABOVE_NORMAL,
                };
                let thread = GetCurrentThread();
                let cur = GetThreadPriority(thread);
                if cur != i32::MAX && cur < THREAD_PRIORITY_ABOVE_NORMAL {
                    SetThreadPriority(thread, THREAD_PRIORITY_ABOVE_NORMAL);
                }
            }
            ON_SUBMIT_THREAD.set(true);
            let ended = std::panic::catch_unwind(std::panic::AssertUnwindSafe(|| LANE.serve()));
            if ended.is_err() {
                crate::host::fail(format_args!("async submit worker (larp-submit) panicked"));
            }
        };
        match std::thread::Builder::new().name("larp-submit".into()).spawn(worker) {
            Ok(_) => {
                tracing::info!(
                    frames_most = frames_most(),
                    runs_most = runs_most(),
                    join_parts = crate::perf_flags::opt_join_parts(),
                    "queues: async submit worker started (LARP_OPT_ASYNC_SUBMIT)"
                );
                true
            }
            Err(e) => {
                tracing::warn!(error = %e, "queues: failed to start larp-submit; falling back to sync submit");
                false
            }
        }
    })
}

#[cfg(test)]
thread_local! {
    static FORCE_SYNC_TEST: std::cell::Cell<bool> = const { std::cell::Cell::new(false) };
}

#[cfg(test)]
pub(crate) struct SyncTestGuard(bool);

#[cfg(test)]
impl Drop for SyncTestGuard {
    fn drop(&mut self) {
        FORCE_SYNC_TEST.with(|f| f.set(self.0));
    }
}

#[cfg(test)]
pub(crate) fn sync_for_test() -> SyncTestGuard {
    let prev = FORCE_SYNC_TEST.with(|f| f.replace(true));
    SyncTestGuard(prev)
}

#[inline]
pub(crate) fn on() -> bool {
    #[cfg(test)]
    if FORCE_SYNC_TEST.with(|f| f.get()) {
        return false;
    }
    crate::perf_flags::opt_async_submit()
        && crate::host::late()
        && crate::host::host_if_initialized().is_some()
        && !crate::pix::forward_enabled()
        && started()
}

#[inline]
pub(crate) fn queued_runs() -> u64 {
    QUEUED_RUNS.load(Ordering::Acquire)
}

pub(crate) fn wake() {
    if crate::perf_flags::opt_async_submit() {
        LANE.wake();
    }
}

pub(crate) fn drain() {
    if !crate::perf_flags::opt_async_submit() || ON_SUBMIT_THREAD.get() {
        return;
    }
    if !on() {
        return;
    }
    LANE.drain();
}

pub(crate) fn submit(queue_addr: usize, kind: u32, lists: &[This]) {
    let first = lists
        .iter()
        .position(|&l| crate::list::cut_list(l))
        .unwrap_or(lists.len());
    let mut jobs = Vec::new();
    let mut run_count = 0u64;
    if first > 0 {
        let (taken, order) = crate::list::detach(&lists[..first]);
        jobs.push(Job::Run {
            kind,
            lists: taken,
            order,
            after: [0; 2],
        });
        run_count += 1;
    }
    if first < lists.len() {
        for (waits, taken, order) in crate::list::detach_parts(&lists[first..]) {
            jobs.extend(waits.into_iter().map(Job::Value));
            jobs.push(Job::Run {
                kind,
                lists: taken,
                order,
                after: [0; 2],
            });
            run_count += 1;
        }
    }
    if jobs.is_empty() {
        return;
    }
    let before = QUEUED_RUNS.fetch_add(run_count, Ordering::AcqRel);
    STATS[RUNS].fetch_add(run_count, Ordering::Relaxed);
    LANE.push_vec(queue_addr, jobs);
    let most = runs_most();
    if before + run_count > most as u64 {
        LANE.wait_runs(most);
    }
}

pub(crate) fn signal(queue_addr: usize, fence: This, value: u64) {
    let fence_ref = FenceRef::retain(fence);
    LANE.push_behind(queue_addr, false, Job::Signal(fence_ref, value), || {
        if !crate::host::late_signal(fence as usize, value) {
            crate::fence::set(fence, value);
        }
    });
}

pub(crate) fn wait(queue_addr: usize, fence: This, value: u64) {
    let always = crate::fence::value(fence) < value;
    let fence_ref = FenceRef::retain(fence);
    LANE.push_behind(queue_addr, always, Job::Wait(fence_ref, value), || {});
}

pub(crate) fn present(
    queue_addr: usize,
    texture: Option<Arc<crate::resource::HostTexture>>,
    over: Vec<Arc<crate::resource::HostTexture>>,
    frame: u64,
    resource: This,
) {
    STATS[PRESENTS].fetch_add(1, Ordering::Relaxed);
    LANE.push_one(
        queue_addr,
        Job::Present {
            texture,
            over,
            frame,
            resource: resource as usize,
        },
    );
    let began = Instant::now();
    LANE.wait_presents(frames_most());
    STATS[WAIT_PRESENT_US].fetch_add(began.elapsed().as_micros() as u64, Ordering::Relaxed);
}

/// Snapshot of queued lane state for `crate::stall`.
pub(crate) fn report() -> Option<String> {
    if !crate::perf_flags::opt_async_submit() {
        return None;
    }
    let Ok(state) = LANE.state.try_lock() else {
        return Some("async submit lane: locked".into());
    };
    if state.items.is_empty() && state.running.is_none() {
        return None;
    }
    let front = match state.items.front().map(|e| &e.job) {
        None => "idle".to_string(),
        Some(Job::Wait(f, v)) => format!(
            "fence {:#x} -> {} (now {})",
            f.addr(),
            v,
            crate::fence::value(f.as_this())
        ),
        Some(Job::Value(w)) => format!("value {w:?} (now {:?})", w.now()),
        Some(Job::Run { order, .. }) => format!("run ({} lists)", order.len()),
        Some(Job::Signal(f, v)) => format!("signal {:#x} -> {}", f.addr(), v),
        Some(Job::Present { frame, .. }) => format!("present frame {frame}"),
    };
    Some(format!(
        "async submit lane: {} items ({} runs, {} presents, running={:?}, total_runs={}, total_presents={}, joined={}, forced={}, busy_ms={}, wait_present_ms={}); front={front}",
        state.items.len(),
        state.runs,
        state.presents,
        state.running.map(|q| format!("{q:#x}")),
        STATS[RUNS].load(Ordering::Relaxed),
        STATS[PRESENTS].load(Ordering::Relaxed),
        STATS[JOINED].load(Ordering::Relaxed),
        STATS[FORCED].load(Ordering::Relaxed),
        STATS[BUSY_US].load(Ordering::Relaxed) / 1000,
        STATS[WAIT_PRESENT_US].load(Ordering::Relaxed) / 1000,
    ))
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn frames_most_never_exceeds_one() {
        assert!(frames_most() <= 1);
    }

    #[test]
    fn lane_state_merges_and_takes_after_marks() {
        let mut s = LaneState::new();
        s.merge_after(0x100, [5, 0]);
        s.merge_after(0x100, [3, 9]);
        assert_eq!(s.take_after(0x100), [5, 9]);
        assert_eq!(s.take_after(0x100), [0, 0]);
    }
}
