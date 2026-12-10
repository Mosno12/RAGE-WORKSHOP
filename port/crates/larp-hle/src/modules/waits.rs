//! The title's `Sleep`, passed to the host with the call's place in the
//! title noted for the frame's waits (`larp_gpu::framewaits`): its
//! polls sleep where its render thread ends a frame and where one of its
//! pools has run out, and only the place tells those apart.
//!
//! The optional `LARP_WAIT_SPIN_US` setting lets all title-imported non-alertable single-object waits poll briefly
//! before blocking; it has no caller-RVA filter. It is off by default; see the FAQ before enabling it.
#![allow(non_snake_case)]

use std::ffi::c_void;
use std::hint::spin_loop;
use std::sync::OnceLock;
use std::sync::atomic::{AtomicU64, Ordering};
use std::time::{Duration, Instant};

use windows_sys::Win32::Foundation::{CloseHandle, GetLastError, HANDLE, WAIT_TIMEOUT};
use windows_sys::Win32::System::LibraryLoader::{GetModuleHandleA, GetProcAddress};
use windows_sys::Win32::System::Threading::{
    CREATE_WAITABLE_TIMER_HIGH_RESOLUTION, CREATE_WAITABLE_TIMER_MANUAL_RESET,
    CreateWaitableTimerExW, SetWaitableTimer, TIMER_ALL_ACCESS,
    WaitForMultipleObjects as host_wait_for_multiple_objects,
    WaitForMultipleObjectsEx as host_wait_for_multiple_objects_ex,
    WaitForSingleObject as host_wait_for_single_object,
    WaitForSingleObjectEx as host_wait_for_single_object_ex,
};
use windows_sys::core::BOOL;

use super::cpu_prof::cpu_profile_enabled;
use crate::{HleModule, hle_export, runtime};

const ERROR_TIMEOUT: u32 = 1460;

struct WaitBucket {
    calls: AtomicU64,
    total_us: AtomicU64,
    timeouts: AtomicU64,
}

impl WaitBucket {
    const fn new() -> Self {
        Self {
            calls: AtomicU64::new(0),
            total_us: AtomicU64::new(0),
            timeouts: AtomicU64::new(0),
        }
    }

    #[inline]
    fn record(&self, elapsed: Duration, timed_out: bool) {
        self.calls.fetch_add(1, Ordering::Relaxed);
        self.total_us.fetch_add(elapsed.as_micros() as u64, Ordering::Relaxed);
        if timed_out {
            self.timeouts.fetch_add(1, Ordering::Relaxed);
        }
    }

    fn take(&self) -> (u64, u64, u64) {
        (
            self.calls.swap(0, Ordering::Relaxed),
            self.total_us.swap(0, Ordering::Relaxed),
            self.timeouts.swap(0, Ordering::Relaxed),
        )
    }
}

static STAT_SLEEP_0: WaitBucket = WaitBucket::new();
static STAT_SLEEP_GT0: WaitBucket = WaitBucket::new();
static STAT_WFSO: WaitBucket = WaitBucket::new();
static STAT_WFSO_EX: WaitBucket = WaitBucket::new();
static STAT_WFMO: WaitBucket = WaitBucket::new();
static STAT_WAIT_ON_ADDR: WaitBucket = WaitBucket::new();

/// Swaps and formats all HLE wait/sync counters recorded under `LARP_CPU_PROFILE=1`.
pub(crate) fn take_profile_report(wall_s: f64) -> String {
    let entries = [
        ("sleep0", STAT_SLEEP_0.take()),
        ("sleep>0", STAT_SLEEP_GT0.take()),
        ("wfso", STAT_WFSO.take()),
        ("wfso_ex", STAT_WFSO_EX.take()),
        ("wfmo", STAT_WFMO.take()),
        ("wait_addr", STAT_WAIT_ON_ADDR.take()),
    ];
    format_wait_report(&entries, wall_s)
}

fn format_wait_report(entries: &[(&str, (u64, u64, u64))], wall_s: f64) -> String {
    use std::fmt::Write;
    let s = wall_s.max(0.001);
    let mut out = String::with_capacity(256);
    let _ = write!(out, "hle_wait_profile (wall_s={wall_s:.1}):");
    let mut any = false;
    for &(name, (calls, total_us, timeouts)) in entries {
        if calls == 0 {
            continue;
        }
        any = true;
        let calls_s = calls as f64 / s;
        let ms_s = (total_us as f64 / 1000.0) / s;
        let avg_us = total_us as f64 / calls as f64;
        let _ = write!(
            out,
            " {name}={calls_s:.0}/s({ms_s:.1}ms/s,avg={avg_us:.0}us,to={timeouts})"
        );
    }
    if !any {
        out.push_str(" (no title wait calls)");
    }
    out
}

/// `Sleep(ms)`: the return address is the place, and it is on the stack
/// only here, before any frame of ours.
#[unsafe(naked)]
extern "system" fn Sleep(_ms: u32) {
    core::arch::naked_asm!("mov rdx, [rsp]", "jmp {from}", from = sym sleep_from)
}

/// Whether bounded per-thread backoff for `Sleep(0)` spin storms is active
/// (`LARP_OPT_SLEEP0_BACKOFF`, default ON; set `0`/`off`/`false`/`no` to disable).
fn sleep0_backoff_enabled() -> bool {
    static ON: OnceLock<bool> = OnceLock::new();
    *ON.get_or_init(|| {
        let on = std::env::var_os("LARP_OPT_SLEEP0_BACKOFF")
            .and_then(|v| v.into_string().ok())
            .is_none_or(|v| {
                !matches!(
                    v.trim().to_ascii_lowercase().as_str(),
                    "0" | "off" | "false" | "no"
                )
            });
        tracing::info!(on, "perf: bounded Sleep(0) spin-storm backoff (LARP_OPT_SLEEP0_BACKOFF)");
        on
    })
}

/// Per-thread consecutive `Sleep(0)` spin-storm tracker.
///
/// Short/isolated `Sleep(0)` yields (`streak < 8`) pass straight to the host
/// with zero added delay. Sustained back-to-back `Sleep(0)` spin loops at the
/// same caller site (observed at ~299k/s `NtYieldExecution` in title waits)
/// substitute brief user-mode `PAUSE` spins on 3/4 (`streak < 64`) or 7/8
/// (`streak >= 64`) iterations, cutting kernel transitions by up to 87.5%
/// without ever injecting a 1 ms `Sleep(1)` latency spike.
#[derive(Clone, Copy)]
struct Sleep0Backoff {
    last_place: usize,
    streak: u32,
}

#[derive(Clone, Copy, Debug, PartialEq, Eq)]
enum Sleep0Action {
    /// Call host `Sleep(0)` immediately.
    Yield,
    /// Brief user-mode `spin_loop` pause (`n` iterations), skipping the kernel syscall.
    Pause(u32),
}

impl Sleep0Backoff {
    const fn new() -> Self {
        Self { last_place: 0, streak: 0 }
    }

    #[inline]
    fn reset(&mut self) {
        self.streak = 0;
        self.last_place = 0;
    }

    #[inline]
    fn step(&mut self, place: usize) -> Sleep0Action {
        if place != self.last_place {
            self.last_place = place;
            self.streak = 1;
            return Sleep0Action::Yield;
        }
        self.streak = self.streak.saturating_add(1);
        if self.streak <= 8 {
            Sleep0Action::Yield
        } else if self.streak <= 64 {
            if self.streak & 3 == 0 {
                Sleep0Action::Yield
            } else {
                Sleep0Action::Pause(16)
            }
        } else if self.streak & 7 == 0 {
            Sleep0Action::Yield
        } else {
            Sleep0Action::Pause(64)
        }
    }
}

fn parse_hires_sleep(raw: Option<&str>) -> bool {
    raw.is_none_or(|v| {
        !matches!(
            v.trim().to_ascii_lowercase().as_str(),
            "0" | "off" | "false" | "no"
        )
    })
}

/// Whether short `Sleep(1..=15)` waits use a per-thread high-resolution
/// waitable timer (`LARP_OPT_HIRES_SLEEP`, default ON).
fn hires_sleep_enabled() -> bool {
    static ON: OnceLock<bool> = OnceLock::new();
    *ON.get_or_init(|| {
        let on = parse_hires_sleep(std::env::var("LARP_OPT_HIRES_SLEEP").ok().as_deref());
        tracing::info!(
            on,
            "waits: high-resolution waitable timer for Sleep(1..=15) (LARP_OPT_HIRES_SLEEP)"
        );
        on
    })
}

struct HiResTimer(HANDLE);

impl HiResTimer {
    fn new() -> Self {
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
    fn sleep_ms(&self, ms: u32) -> bool {
        if self.0.is_null() {
            return false;
        }
        // Negative due time: relative interval in 100-nanosecond units.
        let due_100ns = -(i64::from(ms) * 10_000);
        // SAFETY: `self.0` is a valid waitable timer handle owned by this thread;
        // `due_100ns` outlives the call; non-alertable wait matches Win32 `Sleep`.
        unsafe {
            if SetWaitableTimer(self.0, &due_100ns, 0, None, std::ptr::null(), 0) == 0 {
                return false;
            }
            host_wait_for_single_object(self.0, u32::MAX);
        }
        true
    }
}

impl Drop for HiResTimer {
    fn drop(&mut self) {
        if !self.0.is_null() {
            // SAFETY: handle returned by `CreateWaitableTimerExW` and owned
            // solely by this `HiResTimer`.
            unsafe {
                CloseHandle(self.0);
            }
        }
    }
}

thread_local! {
    static SLEEP0_BACKOFF: std::cell::Cell<Sleep0Backoff> = const {
        std::cell::Cell::new(Sleep0Backoff::new())
    };
    static HIRES_TIMER: HiResTimer = HiResTimer::new();
}

#[inline]
fn host_sleep(ms: u32) {
    if (1..=15).contains(&ms) {
        if hires_sleep_enabled() && HIRES_TIMER.try_with(|t| t.sleep_ms(ms)).unwrap_or(false) {
            return;
        }
        // Fallback when `HiResTimer` is disabled or unavailable: ensure 1 ms timer
        // resolution (`timeBeginPeriod(1)`) so short waits do not overshoot to 15.6 ms.
        runtime::use_console_timers();
    }
    // SAFETY: plain wait.
    unsafe { windows_sys::Win32::System::Threading::Sleep(ms) };
}

/// `Sleep(ms)` called from `caller`.
extern "system" fn sleep_from(ms: u32, caller: usize) {
    // An offset past the image's end is a caller above the title, and
    // reads as one.
    let place = runtime::main_image()
        .and_then(|base| caller.checked_sub(base))
        .unwrap_or(0);
    if ms != 0 {
        if sleep0_backoff_enabled() {
            SLEEP0_BACKOFF.with(|cell| {
                let mut state = cell.get();
                if state.streak != 0 {
                    state.reset();
                    cell.set(state);
                }
            });
        }
    } else if sleep0_backoff_enabled() {
        let action = SLEEP0_BACKOFF.with(|cell| {
            let mut state = cell.get();
            let act = state.step(place);
            cell.set(state);
            act
        });
        if let Sleep0Action::Pause(iters) = action {
            if cpu_profile_enabled() {
                let t0 = Instant::now();
                for _ in 0..iters {
                    spin_loop();
                }
                STAT_SLEEP_0.record(t0.elapsed(), false);
            } else {
                for _ in 0..iters {
                    spin_loop();
                }
            }
            return;
        }
    }
    if cpu_profile_enabled() {
        let t0 = Instant::now();
        larp_gpu::framewaits::title_sleep(place, ms, || host_sleep(ms));
        let bucket = if ms == 0 { &STAT_SLEEP_0 } else { &STAT_SLEEP_GT0 };
        bucket.record(t0.elapsed(), false);
        return;
    }
    larp_gpu::framewaits::title_sleep(place, ms, || host_sleep(ms));
}

/// Maximum spin window accepted from the environment. Longer windows
/// have already shown diminishing returns and can steal time from workers.
const MAX_WAIT_SPIN_US: u32 = 200;

/// Poll cadence while the title's wait is in its short spin window.
const WAIT_POLL_INTERVAL: Duration = Duration::from_micros(1);

/// Parse the opt-in spin window, keeping malformed values and unset values off.
fn parse_wait_spin_us(raw: Option<&str>) -> u32 {
    raw.and_then(|value| value.trim().parse::<u32>().ok())
        .unwrap_or(0)
        .min(MAX_WAIT_SPIN_US)
}

/// The spin window is fixed at module initialization, before title imports are resolved.
fn wait_spin_us() -> u32 {
    static SPIN_US: OnceLock<u32> = OnceLock::new();
    *SPIN_US.get_or_init(|| {
        let raw = std::env::var("LARP_WAIT_SPIN_US").ok();
        let requested = raw
            .as_deref()
            .and_then(|value| value.trim().parse::<u32>().ok());
        let spin_us = parse_wait_spin_us(raw.as_deref());

        if let Some(requested) = requested {
            if requested > MAX_WAIT_SPIN_US {
                tracing::warn!(
                    requested_us = requested,
                    max_us = MAX_WAIT_SPIN_US,
                    "LARP_WAIT_SPIN_US was clamped"
                );
            }
        } else if raw.is_some() {
            tracing::warn!("invalid LARP_WAIT_SPIN_US; wait polling remains disabled");
        }

        if spin_us != 0 {
            tracing::info!(
                spin_us,
                "opt-in title wait polling enabled (non-alertable single-object waits)"
            );
        }
        spin_us
    })
}

/// Poll a waitable object briefly before making the requested blocking wait.
///
/// A zero-timeout wait is not a peek: if the object is signaled, the call
/// performs the normal acquisition/auto-reset and that result belongs to
/// the caller. Only WAIT_TIMEOUT is safe to retry. If the object is signaled
/// after the last poll, it remains signaled for the final blocking wait.
///
/// A finite timeout can be extended by the spin window plus one in-flight poll;
/// INFINITE remains infinite because internal WAIT_TIMEOUT results are never returned.
#[inline]
fn wait_with_spin(timeout_ms: u32, spin_us: u32, mut wait: impl FnMut(u32) -> u32) -> u32 {
    if timeout_ms == 0 || spin_us == 0 {
        return wait(timeout_ms);
    }

    let deadline = Instant::now() + Duration::from_micros(u64::from(spin_us));
    let mut first_poll = true;
    loop {
        if !first_poll && Instant::now() >= deadline {
            break;
        }
        first_poll = false;

        let result = wait(0);
        if result != WAIT_TIMEOUT {
            return result;
        }

        let now = Instant::now();
        if now >= deadline {
            break;
        }

        let next_poll = now + WAIT_POLL_INTERVAL;
        while {
            let now = Instant::now();
            now < next_poll && now < deadline
        } {
            spin_loop();
        }
    }

    wait(timeout_ms)
}

/// Alertable waits are passed straight through so APC delivery remains exactly
/// the host API's responsibility.
#[inline]
fn wait_ex_with_spin(
    timeout_ms: u32,
    spin_us: u32,
    alertable: i32,
    mut wait: impl FnMut(u32, i32) -> u32,
) -> u32 {
    if alertable != 0 {
        return wait(timeout_ms, alertable);
    }

    wait_with_spin(timeout_ms, spin_us, |timeout| wait(timeout, alertable))
}

/// The title's WaitForSingleObject, with the optional poll-before-block path
/// and optional `LARP_CPU_PROFILE=1` wait accounting.
extern "system" fn WaitForSingleObject(handle: HANDLE, timeout_ms: u32) -> u32 {
    if cpu_profile_enabled() {
        let t0 = Instant::now();
        let res = wait_with_spin(timeout_ms, wait_spin_us(), |timeout| unsafe {
            host_wait_for_single_object(handle, timeout)
        });
        STAT_WFSO.record(t0.elapsed(), res == WAIT_TIMEOUT);
        return res;
    }
    wait_with_spin(timeout_ms, wait_spin_us(), |timeout| unsafe {
        host_wait_for_single_object(handle, timeout)
    })
}

/// The title's WaitForSingleObjectEx; alertable waits are never polled.
extern "system" fn WaitForSingleObjectEx(handle: HANDLE, timeout_ms: u32, alertable: i32) -> u32 {
    if cpu_profile_enabled() {
        let t0 = Instant::now();
        let res = wait_ex_with_spin(
            timeout_ms,
            wait_spin_us(),
            alertable,
            |timeout, alertable| unsafe { host_wait_for_single_object_ex(handle, timeout, alertable) },
        );
        STAT_WFSO_EX.record(t0.elapsed(), res == WAIT_TIMEOUT);
        return res;
    }
    wait_ex_with_spin(
        timeout_ms,
        wait_spin_us(),
        alertable,
        |timeout, alertable| unsafe { host_wait_for_single_object_ex(handle, timeout, alertable) },
    )
}

extern "system" fn WaitForMultipleObjects(
    count: u32,
    handles: *const HANDLE,
    wait_all: BOOL,
    timeout_ms: u32,
) -> u32 {
    let t0 = Instant::now();
    // SAFETY: passes through the title's wait arguments verbatim.
    let res = unsafe { host_wait_for_multiple_objects(count, handles, wait_all, timeout_ms) };
    STAT_WFMO.record(t0.elapsed(), res == WAIT_TIMEOUT);
    res
}

extern "system" fn WaitForMultipleObjectsEx(
    count: u32,
    handles: *const HANDLE,
    wait_all: BOOL,
    timeout_ms: u32,
    alertable: BOOL,
) -> u32 {
    let t0 = Instant::now();
    // SAFETY: passes through the title's wait arguments verbatim.
    let res = unsafe { host_wait_for_multiple_objects_ex(count, handles, wait_all, timeout_ms, alertable) };
    STAT_WFMO.record(t0.elapsed(), res == WAIT_TIMEOUT);
    res
}

type HostWaitOnAddressFn =
    unsafe extern "system" fn(*const c_void, *const c_void, usize, u32) -> BOOL;

fn host_wait_on_address() -> Option<HostWaitOnAddressFn> {
    static FN: OnceLock<Option<HostWaitOnAddressFn>> = OnceLock::new();
    *FN.get_or_init(|| {
        // SAFETY: `kernelbase.dll` is always loaded on Windows 10/11.
        let module = unsafe { GetModuleHandleA(c"kernelbase.dll".as_ptr().cast()) };
        if module.is_null() {
            return None;
        }
        // SAFETY: valid module handle and NUL-terminated symbol name.
        let proc = unsafe { GetProcAddress(module, c"WaitOnAddress".as_ptr().cast()) }?;
        // SAFETY: Win32 `WaitOnAddress` signature matches `HostWaitOnAddressFn`.
        Some(unsafe { std::mem::transmute::<unsafe extern "system" fn() -> isize, HostWaitOnAddressFn>(proc) })
    })
}

extern "system" fn WaitOnAddress(
    address: *const c_void,
    compare_address: *const c_void,
    address_size: usize,
    timeout_ms: u32,
) -> BOOL {
    let Some(host_fn) = host_wait_on_address() else {
        return 0;
    };
    let t0 = Instant::now();
    // SAFETY: passes through the title's futex arguments verbatim.
    let ok = unsafe { host_fn(address, compare_address, address_size, timeout_ms) };
    // SAFETY: reads thread-local last error without altering it.
    let timed_out = ok == 0 && unsafe { GetLastError() } == ERROR_TIMEOUT;
    STAT_WAIT_ON_ADDR.record(t0.elapsed(), timed_out);
    ok
}

pub(crate) fn module() -> HleModule {
    let mut exports = vec![hle_export!(Sleep)];
    let profiling = cpu_profile_enabled();
    // Do not install wait hooks at all unless explicitly enabled. The default
    // path therefore adds no per-wait branch or atomic read.
    if wait_spin_us() != 0 || profiling {
        exports.push(hle_export!(WaitForSingleObject));
        exports.push(hle_export!(WaitForSingleObjectEx));
    }
    if profiling {
        exports.push(hle_export!(WaitForMultipleObjects));
        exports.push(hle_export!(WaitForMultipleObjectsEx));
        if host_wait_on_address().is_some() {
            exports.push(hle_export!(WaitOnAddress));
        }
    }

    HleModule {
        name: "waits",
        dlls: &["kernel32.dll", "kernelbase.dll", "api-ms-win-core-synch-*"],
        exports,
    }
}

#[cfg(test)]
mod tests {
    use super::*;
    use windows_sys::Win32::Foundation::{CloseHandle, WAIT_OBJECT_0, WAIT_TIMEOUT};
    use windows_sys::Win32::System::Threading::{
        CreateEventW, CreateMutexW, ReleaseMutex, SetEvent,
    };

    #[test]
    fn spin_setting_is_off_by_default_and_bounded() {
        assert_eq!(parse_wait_spin_us(None), 0);
        assert_eq!(parse_wait_spin_us(Some("0")), 0);
        assert_eq!(parse_wait_spin_us(Some(" 50 ")), 50);
        assert_eq!(parse_wait_spin_us(Some("200")), 200);
        assert_eq!(parse_wait_spin_us(Some("201")), MAX_WAIT_SPIN_US);
        assert_eq!(parse_wait_spin_us(Some("not-a-number")), 0);
    }

    #[test]
    fn signaled_poll_result_is_returned_without_a_second_wait() {
        let mut calls = Vec::new();
        let result = wait_with_spin(100, 50, |timeout| {
            calls.push(timeout);
            WAIT_OBJECT_0
        });

        assert_eq!(result, WAIT_OBJECT_0);
        assert_eq!(calls, [0]);
    }

    #[test]
    fn zero_timeout_is_not_extended_by_the_spin_window() {
        let mut calls = Vec::new();
        let result = wait_with_spin(0, 50, |timeout| {
            calls.push(timeout);
            WAIT_TIMEOUT
        });

        assert_eq!(result, WAIT_TIMEOUT);
        assert_eq!(calls, [0]);
    }

    #[test]
    fn disabled_spin_uses_the_original_timeout_once() {
        let mut calls = Vec::new();
        let result = wait_with_spin(17, 0, |timeout| {
            calls.push(timeout);
            WAIT_TIMEOUT
        });

        assert_eq!(result, WAIT_TIMEOUT);
        assert_eq!(calls, [17]);
    }

    #[test]
    fn final_wait_keeps_the_callers_original_timeout() {
        for original_timeout in [17, u32::MAX] {
            let mut calls = Vec::new();
            let result = wait_with_spin(original_timeout, 1, |timeout| {
                calls.push(timeout);
                if timeout == 0 {
                    WAIT_TIMEOUT
                } else {
                    WAIT_OBJECT_0
                }
            });

            assert_eq!(result, WAIT_OBJECT_0);
            assert_eq!(calls.first(), Some(&0));
            assert_eq!(calls.last(), Some(&original_timeout));
        }
    }

    #[test]
    fn non_timeout_statuses_are_returned_without_retrying() {
        for status in [0x80, u32::MAX] {
            let mut calls = 0;
            let result = wait_with_spin(17, 50, |_| {
                calls += 1;
                status
            });

            assert_eq!(result, status);
            assert_eq!(calls, 1);
        }
    }

    #[test]
    fn alertable_waits_bypass_polling() {
        let mut calls = Vec::new();
        let result = wait_ex_with_spin(17, 50, 1, |timeout, alertable| {
            calls.push((timeout, alertable));
            WAIT_TIMEOUT
        });

        assert_eq!(result, WAIT_TIMEOUT);
        assert_eq!(calls, [(17, 1)]);
    }

    #[test]
    fn auto_reset_event_poll_consumes_the_signal_exactly_once() {
        // SAFETY: create and close an event owned by this test.
        let event = unsafe { CreateEventW(std::ptr::null(), 0, 0, std::ptr::null()) };
        assert!(!event.is_null());
        // SAFETY: event is valid and owned by this test.
        assert_ne!(unsafe { SetEvent(event) }, 0);

        let result = wait_ex_with_spin(u32::MAX, 50, 0, |timeout, alertable| unsafe {
            host_wait_for_single_object_ex(event, timeout, alertable)
        });
        assert_eq!(result, WAIT_OBJECT_0);

        // The successful poll was the caller's wait and consumed the auto-reset
        // signal; it must not be consumed a second time.
        // SAFETY: event remains valid until CloseHandle below.
        assert_eq!(
            unsafe { host_wait_for_single_object(event, 0) },
            WAIT_TIMEOUT
        );
        // SAFETY: close the handle created above.
        assert_ne!(unsafe { CloseHandle(event) }, 0);
    }

    #[test]
    fn abandoned_mutex_result_is_returned_and_ownership_is_granted_once() {
        // SAFETY: create and close a mutex owned by this test.
        let mutex = unsafe { CreateMutexW(std::ptr::null(), 0, std::ptr::null()) };
        assert!(!mutex.is_null());

        let mutex_handle = mutex as usize;
        let owner = std::thread::spawn(move || {
            // SAFETY: the parent keeps the mutex handle open until this thread joins.
            assert_eq!(
                unsafe { host_wait_for_single_object(mutex_handle as HANDLE, u32::MAX) },
                WAIT_OBJECT_0
            );
            // Exiting while owning the mutex deliberately makes it abandoned.
        });
        owner.join().expect("mutex owner thread");

        let mut calls = Vec::new();
        let result = wait_ex_with_spin(1_000, 50, 0, |timeout, alertable| {
            calls.push(timeout);
            // SAFETY: the mutex remains valid and is not owned by another thread.
            unsafe { host_wait_for_single_object_ex(mutex, timeout, alertable) }
        });

        assert_eq!(result, 0x80); // WAIT_ABANDONED_0
        assert_eq!(calls, [0]);
        // SAFETY: WAIT_ABANDONED granted ownership to this thread.
        assert_ne!(unsafe { ReleaseMutex(mutex) }, 0);
        // SAFETY: close the mutex created above.
        assert_ne!(unsafe { CloseHandle(mutex) }, 0);
    }

    #[test]
    fn signal_after_the_spin_window_is_seen_by_the_final_wait() {
        // SAFETY: create an event shared with the signaling test thread.
        let event = unsafe { CreateEventW(std::ptr::null(), 0, 0, std::ptr::null()) };
        assert!(!event.is_null());

        let signal_handle = event as usize;
        let signaler = std::thread::spawn(move || {
            std::thread::sleep(Duration::from_millis(5));
            // SAFETY: the parent keeps the event alive until this thread joins.
            assert_ne!(unsafe { SetEvent(signal_handle as HANDLE) }, 0);
        });

        let result = wait_ex_with_spin(1_000, 50, 0, |timeout, alertable| unsafe {
            host_wait_for_single_object_ex(event, timeout, alertable)
        });
        assert_eq!(result, WAIT_OBJECT_0);
        signaler.join().expect("event signaler thread");

        // SAFETY: close the handle created above after the signaler has joined.
        assert_ne!(unsafe { CloseHandle(event) }, 0);
    }

    #[test]
    fn wait_profile_buckets_swap_and_format() {
        let bucket = WaitBucket::new();
        bucket.record(Duration::from_micros(250), false);
        bucket.record(Duration::from_micros(750), true);
        let snap = bucket.take();
        assert_eq!(snap, (2, 1000, 1));
        assert_eq!(bucket.take(), (0, 0, 0));

        let text = format_wait_report(&[("wfso", snap), ("sleep0", (0, 0, 0))], 2.0);
        assert!(text.contains("hle_wait_profile"), "{text}");
        assert!(text.contains("wfso=1/s(0.5ms/s,avg=500us,to=1)"), "{text}");
        assert!(!text.contains("sleep0"), "{text}");

        let empty = format_wait_report(&[("wfso", (0, 0, 0))], 30.0);
        assert!(empty.contains("(no title wait calls)"), "{empty}");
    }

    #[test]
    fn sleep0_backoff_yields_immediately_then_reduces_kernel_yields_without_sleep1() {
        let mut b = Sleep0Backoff::new();
        // First 8 calls at the same site yield directly.
        for _ in 0..8 {
            assert_eq!(b.step(0x1234), Sleep0Action::Yield);
        }
        // Next 56 calls yield 1 in 4 (14 yields, 42 pauses).
        let (mut yields_mid, mut pauses_mid) = (0u32, 0u32);
        for _ in 0..56 {
            match b.step(0x1234) {
                Sleep0Action::Yield => yields_mid += 1,
                Sleep0Action::Pause(16) => pauses_mid += 1,
                other => panic!("unexpected mid action {other:?}"),
            }
        }
        assert_eq!(yields_mid, 14);
        assert_eq!(pauses_mid, 42);

        // Sustained spin storm (>= 65) yields 1 in 8 (87.5% kernel syscall reduction).
        let (mut yields_hi, mut pauses_hi) = (0u32, 0u32);
        for _ in 0..64 {
            match b.step(0x1234) {
                Sleep0Action::Yield => yields_hi += 1,
                Sleep0Action::Pause(64) => pauses_hi += 1,
                other => panic!("unexpected high action {other:?}"),
            }
        }
        assert_eq!(yields_hi, 8);
        assert_eq!(pauses_hi, 56);

        // Switching caller site or resetting immediately returns to direct Yield.
        assert_eq!(b.step(0x5678), Sleep0Action::Yield);
        b.reset();
        assert_eq!(b.step(0x1234), Sleep0Action::Yield);
    }

    #[test]
    fn hires_sleep_1ms_stays_within_high_resolution_bound() {
        assert!(parse_hires_sleep(None));
        assert!(parse_hires_sleep(Some("1")));
        assert!(!parse_hires_sleep(Some("0")));
        assert!(!parse_hires_sleep(Some("off")));
        assert!(!parse_hires_sleep(Some("false")));
        assert!(!parse_hires_sleep(Some("no")));

        // Run on a fresh thread so `HIRES_TIMER`'s `Drop` (`CloseHandle`) path is
        // exercised cleanly on thread exit as well.
        let p95 = std::thread::spawn(|| {
            let has_timer = HIRES_TIMER.with(|t| !t.0.is_null());
            if !has_timer {
                return None;
            }
            for _ in 0..3 {
                sleep_from(1, 0);
            }
            let mut samples = Vec::with_capacity(40);
            for _ in 0..40 {
                let t0 = Instant::now();
                sleep_from(1, 0);
                samples.push(t0.elapsed());
            }
            samples.sort_unstable();
            Some(samples[(samples.len() * 95) / 100])
        })
        .join()
        .expect("hires sleep test thread");

        if let Some(p95) = p95 {
            assert!(
                p95 < Duration::from_millis(2),
                "expected high-res sleep_from(1) p95 < 2.0 ms, got {p95:?}"
            );
        }
    }
}
