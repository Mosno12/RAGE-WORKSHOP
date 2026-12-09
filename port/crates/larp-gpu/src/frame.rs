//! Frame pacing: the title sets a frame interval and waits for each frame
//! to begin. Ours is a clock started by the first interval set, ticking
//! once per interval; the token is the frame number. Each event kind
//! (origin, vblank, flip) happens once per tick, so two waits for the same
//! kind never end on the same tick: the title polls the origin
//! with "token on time-out" (starting its next frame at once) and is paced
//! by a blocking wait for the flip before each present.
//!
//! shortcut: event offsets are ignored (every event is at the tick); tie
//! the clock to presentation if a title paces by them.
#![allow(clippy::not_unsafe_ptr_arg_deref)]

use std::sync::Mutex;
use std::sync::atomic::{AtomicU64, Ordering};
use std::time::{Duration, Instant};

use crate::object::{HRESULT, S_FALSE, S_OK, This};

/// What a wait returns when its time is up first.
const TIMEOUT: HRESULT = S_FALSE;
/// The frame-origin event: the one that starts frames and makes tokens.
const ORIGIN: u32 = 0;
/// Make the frame's token even if the wait times out (the title starts the
/// frame early).
const TOKEN_ON_TIMEOUT: u32 = 2;
const SIXTIETH: Duration = Duration::from_micros(16_667);
/// Hybrid spin tail for fallback `std::thread::sleep` when a high-resolution
/// waitable timer is unavailable: sleep the coarse bulk, then spin-wait the
/// final 1.5 ms to avoid Windows 1-2 ms timer resolution overshoot.
const FALLBACK_SPIN_TAIL: Duration = Duration::from_micros(1_500);
/// Tight spin tail used after a Windows high-resolution waitable timer
/// (`CREATE_WAITABLE_TIMER_HIGH_RESOLUTION`, ~0.5 ms granularity).
#[cfg(windows)]
const HIRES_SPIN_TAIL: Duration = Duration::from_micros(350);

#[cfg(windows)]
fn relative_due_100ns(duration: Duration) -> Option<i64> {
    let ticks = (duration.as_nanos() / 100).min(i64::MAX as u128) as i64;
    (ticks > 0).then_some(-ticks)
}

#[cfg(windows)]
struct HiResTimer(windows_sys::Win32::Foundation::HANDLE);

#[cfg(windows)]
impl HiResTimer {
    fn new() -> Self {
        use windows_sys::Win32::System::Threading::{
            CREATE_WAITABLE_TIMER_HIGH_RESOLUTION, CREATE_WAITABLE_TIMER_MANUAL_RESET,
            CreateWaitableTimerExW, TIMER_ALL_ACCESS,
        };
        // SAFETY: unnamed manual-reset high-resolution waitable timer owned by
        // this thread's TLS slot and closed in `Drop`.
        let handle = unsafe {
            CreateWaitableTimerExW(
                std::ptr::null(),
                std::ptr::null(),
                CREATE_WAITABLE_TIMER_MANUAL_RESET | CREATE_WAITABLE_TIMER_HIGH_RESOLUTION,
                TIMER_ALL_ACCESS,
            )
        };
        Self(handle)
    }

    #[inline]
    fn sleep(&self, duration: Duration) -> bool {
        use windows_sys::Win32::System::Threading::{SetWaitableTimer, WaitForSingleObject};
        if self.0.is_null() {
            return false;
        }
        let Some(due_100ns) = relative_due_100ns(duration) else {
            return true;
        };
        // SAFETY: `self.0` is a valid waitable timer handle owned by this thread;
        // `due_100ns` outlives the call; non-alertable wait until signalled.
        unsafe {
            if SetWaitableTimer(self.0, &due_100ns, 0, None, std::ptr::null(), 0) == 0 {
                return false;
            }
            WaitForSingleObject(self.0, u32::MAX);
        }
        true
    }
}

#[cfg(windows)]
impl Drop for HiResTimer {
    fn drop(&mut self) {
        if !self.0.is_null() {
            // SAFETY: handle returned by `CreateWaitableTimerExW` and owned
            // solely by this `HiResTimer`.
            unsafe {
                windows_sys::Win32::Foundation::CloseHandle(self.0);
            }
        }
    }
}

#[cfg(windows)]
thread_local! {
    static HIRES_TIMER: HiResTimer = HiResTimer::new();
}

#[cfg(windows)]
#[inline]
fn hires_sleep(duration: Duration) -> bool {
    HIRES_TIMER.try_with(|t| t.sleep(duration)).unwrap_or(false)
}

fn precise_sleep(duration: Duration) {
    if duration.is_zero() {
        return;
    }
    let deadline = Instant::now() + duration;
    #[cfg(windows)]
    {
        let used_hires = if let Some(coarse) = duration.checked_sub(HIRES_SPIN_TAIL)
            && !coarse.is_zero()
        {
            hires_sleep(coarse)
        } else {
            true
        };
        if !used_hires
            && let Some(coarse) = duration.checked_sub(FALLBACK_SPIN_TAIL)
            && !coarse.is_zero()
        {
            std::thread::sleep(coarse);
        }
    }
    #[cfg(not(windows))]
    {
        if let Some(coarse) = duration.checked_sub(FALLBACK_SPIN_TAIL)
            && !coarse.is_zero()
        {
            std::thread::sleep(coarse);
        }
    }
    while Instant::now() < deadline {
        std::hint::spin_loop();
    }
}

struct Clock {
    start: Instant,
    interval: Duration,
    /// The tick number at `start` (ticks go on across interval changes).
    first: u64,
}

static CLOCK: Mutex<Option<Clock>> = Mutex::new(None);
static FRAME: AtomicU64 = AtomicU64::new(0);

fn clock() -> std::sync::MutexGuard<'static, Option<Clock>> {
    CLOCK.lock().unwrap_or_else(|e| e.into_inner())
}

/// Device method: a frame every `length` microseconds. The period is how
/// many intervals a frame may take to reach the display (pipeline depth),
/// not part of the rate.
pub(crate) extern "system" fn set_interval(
    _: This,
    _output: This,
    length: u32,
    _period: u32,
    _flags: u32,
) -> HRESULT {
    let interval = match length {
        0 => SIXTIETH,
        us => Duration::from_micros(u64::from(us)),
    };
    tracing::info!(?interval, "frame interval: asked by the title");
    // A new interval starts from now, after the last tick handed out.
    let first = LAST
        .iter()
        .map(|t| t.load(Ordering::Relaxed))
        .max()
        .unwrap_or(0);
    *clock() = Some(Clock {
        start: Instant::now(),
        interval,
        first,
    });
    S_OK
}

/// Device method: events are scheduled at every tick.
pub(crate) extern "system" fn schedule(
    _: This,
    _kind: u32,
    _offset: u32,
    _list: *const u8,
    _flags: u32,
) -> HRESULT {
    S_OK
}

/// Frames begun so far (frame waits that ended).
pub fn current() -> u64 {
    FRAME.load(Ordering::Relaxed)
}

/// Per event kind (origin, vblank, flip and later kinds): the last tick a
/// wait for it ended on.
static LAST: [AtomicU64; 3] = [const { AtomicU64::new(0) }; 3];

fn last(kind: u32) -> &'static AtomicU64 {
    &LAST[(kind as usize).min(LAST.len() - 1)]
}

/// The next tick after now and after the last one a wait for `kind` ended
/// on (an event happens once per tick: a wait woken a little early must not
/// let the next one end on the same tick), and how long until it.
fn next_tick(kind: u32) -> (u64, Duration, Duration) {
    let mut clock = clock();
    let c = clock.get_or_insert_with(|| Clock {
        start: Instant::now(),
        interval: SIXTIETH,
        first: 0,
    });
    let elapsed = c.start.elapsed().as_nanos();
    let interval = c.interval;
    let interval_ns = interval.as_nanos().max(1);
    let tick =
        (c.first + (elapsed / interval_ns + 1) as u64).max(last(kind).load(Ordering::Relaxed) + 1);
    let at = u128::from(tick - c.first) * interval_ns;
    (
        tick,
        Duration::from_nanos(at.saturating_sub(elapsed) as u64),
        interval,
    )
}
/// Device method: blocks until the next tick (or the time-out); an origin
/// wait then hands out the new frame's token. Other events keep the token
/// the title passes. Ticks are absolute (start plus whole intervals), so
/// lateness never accumulates.
pub(crate) extern "system" fn wait(
    _: This,
    kind: u32,
    timeout_ms: u32,
    _list: *const u8,
    flags: u32,
    token: *mut u64,
) -> HRESULT {
    larp_tracy::title_thread_name("title: waits for frame events");
    let _zones = crate::submitzones::enter(crate::submitzones::Place::FrameWait);
    let origin = kind == ORIGIN;
    let (mut tick, mut wait, interval) = next_tick(kind);
    let limit = Duration::from_millis(u64::from(timeout_ms));
    // A poll: its time is up before the clock's next tick can come.
    let _timed = crate::framewaits::call(if limit < interval {
        crate::framewaits::Call::EventPoll
    } else {
        crate::framewaits::Call::EventWait
    });
    // A blocking wait for an event that has happened since the last wait
    // for it ended (a frame took longer than a tick) ends at once, on the
    // tick that passed: sleeping on to the next one cost 17 ms of every
    // 730 ms frame (one run: "2.0 frame waits sleeping 16.8 ms"). Polls (a
    // time-out shorter than a tick) answer as before.
    if limit >= wait && tick > last(kind).load(Ordering::Relaxed) + 1 {
        tick -= 1;
        wait = Duration::ZERO;
    }
    crate::framewaits::slept(wait.min(limit).as_micros() as u64);
    let hr = if wait > limit {
        precise_sleep(limit);
        TIMEOUT
    } else {
        precise_sleep(wait);
        last(kind).fetch_max(tick, Ordering::Relaxed);
        S_OK
    };
    #[cfg(feature = "diagnostics")]
    {
        use crate::copystat::{C, add};
        add(C::PaceWaits, 1);
        add(C::PaceUs, wait.min(limit).as_micros() as u64);
    }
    // A frame begun on a time-out takes no tick: its flip still does.
    if origin && (hr == S_OK || flags & TOKEN_ON_TIMEOUT != 0) {
        // Tokens count frames (consecutive), not ticks.
        let frame = FRAME.fetch_add(1, Ordering::Relaxed) + 1;
        // The title's frame as it begins one: the origin event's new token.
        larp_tracy::frame_mark_named!("title frame (origin event)");
        crate::host::tick();
        crate::stall::start();
        crate::reflex::submit_begin();
        if !token.is_null() {
            // SAFETY: checked non-null; the title passes its token.
            unsafe { token.write(frame) };
        }
    }
    #[cfg(feature = "diagnostics")]
    tracing::trace!(
        kind,
        timeout_ms,
        flags,
        hr,
        tick,
        wait_us = wait.as_micros() as u64,
        frame = current(),
        "frame wait: returned"
    );
    hr
}

/// Device method: no statistics are kept, so none are returned.
pub(crate) extern "system" fn statistics(
    _: This,
    _token: u64,
    _kinds: u32,
    count: *mut u32,
    _out: *mut u8,
) -> HRESULT {
    if !count.is_null() {
        // SAFETY: checked non-null.
        unsafe { count.write(0) };
    }
    S_OK
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn precise_sleep_handles_zero_and_sub_ms() {
        precise_sleep(Duration::ZERO);
        let t0 = Instant::now();
        precise_sleep(Duration::from_micros(200));
        assert!(t0.elapsed() >= Duration::from_micros(150));
    }

    #[test]
    fn precise_sleep_handles_multi_ms_with_hires_timer() {
        let target = Duration::from_millis(4);
        let t0 = Instant::now();
        precise_sleep(target);
        let elapsed = t0.elapsed();
        assert!(elapsed >= Duration::from_micros(3_800), "woke too early: {elapsed:?}");
        #[cfg(windows)]
        {
            assert_eq!(relative_due_100ns(Duration::ZERO), None);
            assert_eq!(relative_due_100ns(Duration::from_nanos(99)), None);
            assert_eq!(relative_due_100ns(Duration::from_micros(1)), Some(-10));
            assert_eq!(relative_due_100ns(Duration::from_millis(4)), Some(-40_000));
            let timer = HiResTimer::new();
            assert!(!timer.0.is_null(), "CREATE_WAITABLE_TIMER_HIGH_RESOLUTION should succeed on Windows 10+");
        }
    }
}
