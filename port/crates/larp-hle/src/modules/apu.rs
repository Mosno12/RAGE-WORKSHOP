//! The console's audio decoder (`xapu.dll`): Opus packets in, float PCM out,
//! and its sample-rate converter (Opus decoded then converted, or float PCM
//! converted), driven by a pitch that ramps toward a target.
//!
//! A title connects once for one kind of processing, gets a block of memory
//! for its packets and output, and then queues per-stream commands
//! (activate, process, reset, deactivate) and dequeues one result per
//! command. We decode each command when it is queued, so its result is ready
//! at once; the order of results is the order of commands.
#![allow(non_snake_case)]
#![allow(clippy::not_unsafe_ptr_arg_deref)]

use std::alloc::Layout;
use std::cell::UnsafeCell;
use std::collections::VecDeque;
use std::ffi::c_void;
use std::sync::atomic::{AtomicBool, AtomicU32, AtomicU64, Ordering};
use std::sync::mpsc::{Sender, channel};
use std::sync::{Arc, Mutex, OnceLock};

use opus_pure::OpusDecoder;
use windows_sys::Win32::Foundation::{CloseHandle, HANDLE};
use windows_sys::Win32::System::Threading::{
    CreateEventW, GetCurrentThread, SetEvent, SetThreadPriority, THREAD_PRIORITY_ABOVE_NORMAL,
};

use super::xasync::E_INVALIDARG;
use super::xgameruntime::{HRESULT, S_OK};
use crate::{HleModule, hle_export};

const E_NOTIMPL: HRESULT = 0x8000_4001_u32 as i32;
const E_OUTOFMEMORY: HRESULT = 0x8007_000E_u32 as i32;
const QUEUE_FULL: HRESULT = 0x8AC8_1000_u32 as i32;
/// No result yet, which titles poll for.
pub(crate) const PENDING_RESULTS: HRESULT = 0x8AC8_1001_u32 as i32;
const INVALID_COMMAND: HRESULT = 0x8AC8_1002_u32 as i32;
const INVALID_STREAM: HRESULT = 0x8AC8_1003_u32 as i32;
const ALREADY_ACTIVE: HRESULT = 0x8AC8_1005_u32 as i32;
const BAD_PACKET: HRESULT = 0x8AC8_1008_u32 as i32;

/// Processing kinds (`XApuProcessType`).
const DECODE_OPUS: u32 = 1;
const DECODE_CONVERT_OPUS: u32 = 2;
const CONVERT_PCM: u32 = 3;

const ACTIVATE: u32 = 1;
const DEACTIVATE: u32 = 2;
const PROCESS: u32 = 3;
const NOTIFY: u32 = 4;
const RESET: u32 = 5;

/// Command options: signal the connection's event when the result is ready;
/// give out converted frames without waiting for a whole output; (with a
/// reset) reset the decoder only.
const SIGNAL: u32 = 1;
const FLUSH: u32 = 2;
const RESET_DECODER: u32 = 4;
/// Connect options.
const DEINTERLEAVED_INPUT: u32 = 2;
const DEINTERLEAVED_OUTPUT: u32 = 4;
const RESULT_EVENT: u32 = 8;

/// The longest Opus packet duration at 48 kHz (120 ms).
const MAX_FRAMES: usize = 5760;

#[repr(C)]
pub struct ConnectInput {
    process: u32,
    streams: u32,
    commands_per_stream: u32,
    memory: u32,
    frames_per_output: u32,
    options: u32,
}

#[repr(C)]
pub struct ConnectOutput {
    memory: *mut c_void,
    result_event: HANDLE,
}

/// What every command starts with, and what its result echoes.
#[repr(C, packed)]
#[derive(Clone, Copy)]
pub struct CommandId {
    kind: u32,
    stream: u32,
    sequence: u32,
    options: u32,
    context: u64,
}

#[repr(C, packed)]
struct Activate {
    id: CommandId,
    channels: u32,
    init_length: u32,
    init: *const c_void,
    start_pitch: f32,
    processing_length: u32,
    processing: *mut c_void,
}

#[repr(C, packed)]
#[derive(Clone, Copy)]
struct Process {
    id: CommandId,
    pitch_ramp: f32,
    target_pitch: f32,
    first_frame: u32,
    frame_count: u32,
    input_length: u32,
    input: *const u8,
    output_length: u32,
    output: *mut u8,
}

#[repr(C, packed)]
#[derive(Clone, Copy)]
pub struct ApuResult {
    id: CommandId,
    state: u32,
    state_data: u64,
    usec: u64,
    error: HRESULT,
    frames: u32,
    output_length: u32,
    output: *mut u8,
    pitch: f32,
    input_length: u32,
    input: *const u8,
}

// SAFETY: the raw pointers are title addresses carried through, never
// dereferenced after the result is made.
unsafe impl Send for ApuResult {}

pub struct Connection {
    memory: *mut u8,
    layout: Layout,
    options: u32,
    per_stream: u32,
    /// `XApuProcessType`, and the frames of each converted output.
    process: u32,
    chunk: usize,
    /// Decode on dedicated E-core worker threads (`LARP_APU_ASYNC`), else inline.
    asynchronous: bool,
    shared: Arc<Shared>,
    state: Mutex<State>,
}

/// Shared state accessed by both title threads and E-core APU decoder workers.
struct Shared {
    /// Result event `HANDLE` stored as `usize` (`0` for none).
    event: usize,
    /// One mutex per stream; per-stream commands are routed to a single worker in order.
    streams: Vec<Mutex<Option<Stream>>>,
    /// Commands currently queued or running on workers.
    in_flight: AtomicU32,
}

struct State {
    /// Results not yet dequeued, per stream.
    queued: Vec<u32>,
    results: VecDeque<Arc<Slot>>,
    commands: u32,
    dequeued: u32,
}

/// One command's result slot, populated asynchronously by a single worker and
/// published to `XApuDequeueResult` via `done` (`Release`/`Acquire`).
///
/// Safety invariant:
/// - Before `done` becomes `true`, only the sole `Job` producer accesses
///   `result`.
/// - The producer writes `result`, stores `done = true` with `Release`, and
///   never touches `result` again.
/// - `XApuDequeueResult` checks `is_done()` (`Acquire`) and pops the slot
///   under `Connection::state` (`Mutex<State>`), ensuring a single consumer
///   reads `result` after the `Release` store.
struct Slot {
    done: AtomicBool,
    result: UnsafeCell<ApuResult>,
}

// SAFETY: `ApuResult` is `Copy + Send` and `done` (`Release`/`Acquire`)
// strictly serializes the single producer write before the single consumer
// read.
unsafe impl Sync for Slot {}
// SAFETY: `ApuResult` is `Send`.
unsafe impl Send for Slot {}

impl Slot {
    fn new(result: ApuResult) -> Self {
        Self {
            done: AtomicBool::new(false),
            result: UnsafeCell::new(result),
        }
    }

    #[inline]
    fn is_done(&self) -> bool {
        self.done.load(Ordering::Acquire)
    }

    /// Reads the initial `ApuResult` before the producer executes the command.
    ///
    /// # Safety
    /// Must only be called by the sole `Job` producer prior to [`Self::publish`].
    #[inline]
    unsafe fn take_initial(&self) -> ApuResult {
        // SAFETY: sole producer has exclusive access to `result` prior to `publish`.
        unsafe { *self.result.get() }
    }

    /// Writes the completed `ApuResult` and publishes it with `Release` ordering.
    ///
    /// # Safety
    /// Must be called at most once by the sole `Job` producer; no producer
    /// access to `result` may occur afterwards.
    #[inline]
    unsafe fn publish(&self, result: ApuResult) {
        // SAFETY: sole producer has exclusive access to `result` prior to the
        // `Release` store.
        unsafe {
            *self.result.get() = result;
        }
        self.done.store(true, Ordering::Release);
    }

    /// Copies out the published `ApuResult` after observing `is_done() == true`.
    ///
    /// # Safety
    /// Caller must have observed `self.is_done() == true` (with `Acquire`) and
    /// hold exclusive consumer ownership (popped under `Connection::state`).
    #[inline]
    unsafe fn read_published(&self) -> ApuResult {
        debug_assert!(self.done.load(Ordering::Acquire));
        // SAFETY: `Acquire` load of `done == true` synchronizes-with `publish`'s
        // `Release` store; producer never writes again.
        unsafe { *self.result.get() }
    }
}

fn lock(c: &Connection) -> std::sync::MutexGuard<'_, State> {
    c.state.lock().unwrap_or_else(|e| e.into_inner())
}

enum Command {
    Activate { channels: u32, start_pitch: f32 },
    Deactivate,
    Reset { decoder_only: bool },
    Notify,
    Process(Process),
}

struct Job {
    shared: Arc<Shared>,
    #[cfg(feature = "diagnostics")]
    handle: usize,
    options: u32,
    process: u32,
    chunk: usize,
    stream: usize,
    signal: bool,
    command: Command,
    slot: Arc<Slot>,
}

// SAFETY: `Process` pointers reference the connection's memory, which
// `XApuDisconnect` waits to free until `shared.in_flight == 0`.
unsafe impl Send for Job {}

/// `LARP_APU_ASYNC` (default ON outside unit tests; `0`/`off` forces synchronous decode).
fn asynchronous() -> bool {
    static ON: OnceLock<bool> = OnceLock::new();
    *ON.get_or_init(|| {
        let on = !cfg!(test)
            && std::env::var("LARP_APU_ASYNC")
                .ok()
                .is_none_or(|v| !matches!(v.trim().to_ascii_lowercase().as_str(), "0" | "off" | "false"));
        tracing::info!(
            on,
            threads = worker_threads(),
            "audio decoder: async E-core Opus pool (LARP_APU_ASYNC, LARP_APU_THREADS)"
        );
        on
    })
}

/// `LARP_APU_THREADS` (default `2`, clamped `1..=16`).
fn worker_threads() -> usize {
    std::env::var("LARP_APU_THREADS")
        .ok()
        .and_then(|v| v.trim().parse::<usize>().ok())
        .map_or(2, |n| n.clamp(1, 16))
}

/// `LARP_APU_PRIORITY` (default `THREAD_PRIORITY_ABOVE_NORMAL` = `+1`, clamped
/// `-2..=2`, strictly below `THREAD_PRIORITY_TIME_CRITICAL` = 15 so APU workers
/// never preempt XMA 2.7 ms rings or GPU submit threads on overlapping cores).
fn parse_worker_priority(raw: Option<&str>) -> i32 {
    raw.and_then(|v| v.trim().parse::<i32>().ok())
        .map_or(THREAD_PRIORITY_ABOVE_NORMAL, |p| p.clamp(-2, 2))
}

fn worker_priority() -> i32 {
    static PRIO: OnceLock<i32> = OnceLock::new();
    *PRIO.get_or_init(|| {
        let prio = parse_worker_priority(std::env::var("LARP_APU_PRIORITY").ok().as_deref());
        tracing::debug!(priority = prio, "audio decoder: worker priority (LARP_APU_PRIORITY)");
        prio
    })
}

/// Mode for `LARP_APU_NO_DEVICE_SKIP`: `Auto` (default ON outside tests),
/// `Off` (`0`/`off`/`false`), or `Force` (`force`, for testing).
#[derive(Clone, Copy, PartialEq, Eq, Debug)]
enum NoDeviceSkipMode {
    Auto,
    Off,
    Force,
}

fn parse_no_device_skip_mode(raw: Option<&str>) -> NoDeviceSkipMode {
    match raw.map(|v| v.trim().to_ascii_lowercase()).as_deref() {
        Some("0" | "off" | "false" | "no") => NoDeviceSkipMode::Off,
        Some("force") => NoDeviceSkipMode::Force,
        _ => NoDeviceSkipMode::Auto,
    }
}

fn no_device_skip_mode() -> NoDeviceSkipMode {
    static MODE: OnceLock<NoDeviceSkipMode> = OnceLock::new();
    *MODE.get_or_init(|| {
        if cfg!(test) {
            return NoDeviceSkipMode::Off;
        }
        parse_no_device_skip_mode(std::env::var("LARP_APU_NO_DEVICE_SKIP").ok().as_deref())
    })
}

/// Probes Windows Core Audio (`IMMDeviceEnumerator::GetDefaultAudioEndpoint`)
/// to check whether the host currently has an active audio render endpoint.
#[cfg(windows)]
fn host_has_audio_output() -> bool {
    use windows_sys::Win32::System::LibraryLoader::{GetProcAddress, LoadLibraryW};

    #[repr(C)]
    struct Guid {
        data1: u32,
        data2: u16,
        data3: u16,
        data4: [u8; 8],
    }

    const CLSID_MM_DEVICE_ENUMERATOR: Guid = Guid {
        data1: 0xBCDE_0395,
        data2: 0xE52F,
        data3: 0x467C,
        data4: [0x8E, 0x3D, 0xC4, 0x57, 0x92, 0x91, 0x69, 0x2E],
    };
    const IID_IMM_DEVICE_ENUMERATOR: Guid = Guid {
        data1: 0xA956_64D2,
        data2: 0x9614,
        data3: 0x4F35,
        data4: [0xA7, 0x46, 0xDE, 0x8D, 0xB6, 0x36, 0x17, 0xE6],
    };
    const CLSCTX_ALL: u32 = 0x17;
    const COINIT_MULTITHREADED: u32 = 0x0;
    const E_RENDER: u32 = 0;
    const E_CONSOLE: u32 = 0;
    const E_MULTIMEDIA: u32 = 1;

    type CoInitializeExFn = unsafe extern "system" fn(*const c_void, u32) -> i32;
    type CoUninitializeFn = unsafe extern "system" fn();
    type CoCreateInstanceFn =
        unsafe extern "system" fn(*const Guid, *mut c_void, u32, *const Guid, *mut *mut c_void) -> i32;
    type ReleaseFn = unsafe extern "system" fn(*mut c_void) -> u32;
    type GetDefaultEndpointFn =
        unsafe extern "system" fn(*mut c_void, u32, u32, *mut *mut c_void) -> i32;

    struct Ole32 {
        co_init: CoInitializeExFn,
        co_uninit: CoUninitializeFn,
        co_create: CoCreateInstanceFn,
    }

    static OLE32: OnceLock<Option<Ole32>> = OnceLock::new();
    let Some(ole) = OLE32
        .get_or_init(|| {
            const DLL: [u16; 10] = [
                b'o' as u16, b'l' as u16, b'e' as u16, b'3' as u16, b'2' as u16, b'.' as u16,
                b'd' as u16, b'l' as u16, b'l' as u16, 0,
            ];
            let m = unsafe { LoadLibraryW(DLL.as_ptr()) };
            if m.is_null() {
                return None;
            }
            unsafe {
                let p_init = GetProcAddress(m, c"CoInitializeEx".as_ptr().cast())?;
                let p_uninit = GetProcAddress(m, c"CoUninitialize".as_ptr().cast())?;
                let p_create = GetProcAddress(m, c"CoCreateInstance".as_ptr().cast())?;
                Some(Ole32 {
                    co_init: std::mem::transmute::<unsafe extern "system" fn() -> isize, CoInitializeExFn>(p_init),
                    co_uninit: std::mem::transmute::<unsafe extern "system" fn() -> isize, CoUninitializeFn>(p_uninit),
                    co_create: std::mem::transmute::<unsafe extern "system" fn() -> isize, CoCreateInstanceFn>(p_create),
                })
            }
        })
        .as_ref()
    else {
        // Cannot probe COM -> assume an audio output exists to stay safe.
        return true;
    };

    // SAFETY: standard COM initialization + IMMDeviceEnumerator probe on this thread.
    unsafe {
        let init_hr = (ole.co_init)(std::ptr::null(), COINIT_MULTITHREADED);
        let should_uninit = init_hr == 0 || init_hr == 1; // S_OK or S_FALSE
        let mut enumerator: *mut c_void = std::ptr::null_mut();
        let hr = (ole.co_create)(
            &CLSID_MM_DEVICE_ENUMERATOR,
            std::ptr::null_mut(),
            CLSCTX_ALL,
            &IID_IMM_DEVICE_ENUMERATOR,
            &mut enumerator,
        );
        let has_device = if hr >= 0 && !enumerator.is_null() {
            let vtbl = *(enumerator as *const *const *const c_void);
            let get_default: GetDefaultEndpointFn = std::mem::transmute(*vtbl.add(4));
            let release_enum: ReleaseFn = std::mem::transmute(*vtbl.add(2));
            let mut found = false;
            for role in [E_CONSOLE, E_MULTIMEDIA] {
                let mut dev: *mut c_void = std::ptr::null_mut();
                if get_default(enumerator, E_RENDER, role, &mut dev) >= 0 && !dev.is_null() {
                    let dvtbl = *(dev as *const *const *const c_void);
                    let release_dev: ReleaseFn = std::mem::transmute(*dvtbl.add(2));
                    release_dev(dev);
                    found = true;
                    break;
                }
            }
            release_enum(enumerator);
            found
        } else {
            // If enumerator creation itself failed unexpectedly, fail open.
            true
        };
        if should_uninit {
            (ole.co_uninit)();
        }
        has_device
    }
}

#[cfg(not(windows))]
fn host_has_audio_output() -> bool {
    true
}

/// Returns `true` when the host has no usable audio output device and heavy
/// Opus / PCM resampling / DSP convolution should be fast-skipped (while still
/// completing guest commands cleanly with silence so the title never stalls).
/// Re-probed every 2 seconds so plugging in headphones resumes real audio.
pub(crate) fn no_audio_output() -> bool {
    match no_device_skip_mode() {
        NoDeviceSkipMode::Off => return false,
        NoDeviceSkipMode::Force => return true,
        NoDeviceSkipMode::Auto => {}
    }
    static EPOCH: OnceLock<std::time::Instant> = OnceLock::new();
    static LAST_CHECK_MS: AtomicU64 = AtomicU64::new(0);
    static NO_OUTPUT: AtomicBool = AtomicBool::new(false);
    static PROBING: AtomicBool = AtomicBool::new(false);

    let now_ms = EPOCH.get_or_init(std::time::Instant::now).elapsed().as_millis() as u64 + 1;
    let last = LAST_CHECK_MS.load(Ordering::Relaxed);
    if last == 0 || now_ms.saturating_sub(last) >= 2_000 {
        if !PROBING.swap(true, Ordering::Acquire) {
            let silent = !host_has_audio_output();
            let was = NO_OUTPUT.swap(silent, Ordering::Release);
            LAST_CHECK_MS.store(now_ms, Ordering::Release);
            PROBING.store(false, Ordering::Release);
            if silent && !was {
                tracing::info!(
                    "audio decoder: no host audio output detected; fast-skipping Opus/DSP decode (LARP_APU_NO_DEVICE_SKIP=0 to disable)"
                );
            } else if !silent && was {
                tracing::info!("audio decoder: host audio output detected; resuming full Opus/DSP decode");
            }
            return silent;
        }
    }
    NO_OUTPUT.load(Ordering::Acquire)
}

/// Computes the exact 48 kHz sample count of an RFC 6716 Opus packet from its
/// TOC byte without decoding any audio frames.
fn opus_packet_frames_48k(packet: &[u8]) -> Option<usize> {
    let &toc = packet.first()?;
    let config = toc >> 3;
    let frame_samples = if config < 12 {
        match config & 3 {
            0 => 480,  // 10 ms
            1 => 960,  // 20 ms
            2 => 1920, // 40 ms
            _ => 2880, // 60 ms
        }
    } else if config < 16 {
        if config & 1 == 0 { 480 } else { 960 }
    } else {
        match config & 3 {
            0 => 120, // 2.5 ms
            1 => 240, // 5 ms
            2 => 480, // 10 ms
            _ => 960, // 20 ms
        }
    };
    let frames = match toc & 3 {
        0 => 1usize,
        1 | 2 => 2usize,
        _ => {
            let count = usize::from(*packet.get(1)? & 0x3F);
            if count == 0 {
                return None;
            }
            count
        }
    };
    let total = frames.checked_mul(frame_samples)?;
    (total <= MAX_FRAMES).then_some(total)
}

/// Dedicated E-core APU decoder worker pool; stream `s` always routes to `s % len`.
fn workers() -> &'static [Mutex<Sender<Job>>] {
    static WORKERS: OnceLock<Vec<Mutex<Sender<Job>>>> = OnceLock::new();
    WORKERS.get_or_init(|| {
        let prio = worker_priority();
        (0..worker_threads())
            .map(|i| {
                let (tx, rx) = channel::<Job>();
                let name = format!("larp-apu-{i}");
                std::thread::Builder::new()
                    .name(name)
                    .spawn(move || {
                        larp_core::cpu::pin_background_thread_normal("apu");
                        // SAFETY: current thread pseudo handle; `prio` is clamped to `-2..=2` (< TIME_CRITICAL).
                        let _ = unsafe { SetThreadPriority(GetCurrentThread(), prio) };
                        let mut pcm = Vec::with_capacity(MAX_FRAMES * 2);
                        while let Ok(job) = rx.recv() {
                            run(job, &mut pcm);
                        }
                    })
                    .expect("audio decoder thread");
                Mutex::new(tx)
            })
            .collect()
    })
}

thread_local! {
    static SYNC_PCM: std::cell::RefCell<Vec<f32>> = const { std::cell::RefCell::new(Vec::new()) };
}

fn run_sync(job: Job) {
    let mut job = Some(job);
    let _ = SYNC_PCM.try_with(|cell| {
        if let Ok(mut pcm) = cell.try_borrow_mut()
            && let Some(j) = job.take()
        {
            run(j, &mut pcm);
        }
    });
    if let Some(j) = job {
        let mut pcm = Vec::new();
        run(j, &mut pcm);
    }
}

fn run(job: Job, pcm: &mut Vec<f32>) {
    let Job {
        shared,
        #[cfg(feature = "diagnostics")]
        handle,
        options,
        process: kind,
        chunk,
        stream,
        signal,
        command,
        slot,
    } = job;
    // SAFETY: `run` is the sole producer for `slot` prior to `publish`.
    let mut result = unsafe { slot.take_initial() };
    let id = result.id;
    {
        let mut s = shared.streams[stream]
            .lock()
            .unwrap_or_else(|e| e.into_inner());
        match command {
            Command::Activate { channels, start_pitch } => {
                tracing::debug!(stream, channels, process = kind, "audio stream activated");
                result.error = if s.is_some() {
                    ALREADY_ACTIVE
                } else {
                    match Stream::new(kind, channels, start_pitch) {
                        Some(st) => {
                            *s = Some(st);
                            S_OK
                        }
                        None => {
                            tracing::warn!(
                                stream,
                                channels,
                                process = kind,
                                "audio decoder: a stream of these channels is not taken"
                            );
                            E_INVALIDARG
                        }
                    }
                };
            }
            Command::Deactivate => {
                *s = None;
                #[cfg(feature = "diagnostics")]
                opus_log(handle as *const Connection, stream, None);
            }
            Command::Reset { decoder_only } => {
                if let Some(st) = s.as_mut() {
                    st.reset(decoder_only);
                }
            }
            Command::Notify => {}
            Command::Process(command) => {
                let silent = no_audio_output();
                match s.as_mut() {
                    Some(st) if silent => {
                        st.was_silent = true;
                        if st.converter.is_some() {
                            st.convert_silent(options, chunk, &command, &mut result);
                        } else if let Some(d) = st.decoder.as_ref() {
                            process_silent(d.channels(), &command, &mut result);
                        } else {
                            result.error = INVALID_STREAM;
                        }
                    }
                    Some(st) => {
                        if st.was_silent {
                            st.was_silent = false;
                            st.resume_from_silence();
                        }
                        if st.converter.is_some() {
                            st.convert(options, chunk, &command, &mut result, pcm);
                        } else if let Some(d) = st.decoder.as_mut() {
                            process(d, options, &command, &mut result, pcm);
                        } else {
                            result.error = INVALID_STREAM;
                        }
                    }
                    None => result.error = INVALID_STREAM,
                }
                #[cfg(feature = "diagnostics")]
                opus_log(handle as *const Connection, stream, Some(result.frames));
            }
        }
    }
    report(&id, kind, &result);
    // SAFETY: sole producer publishes `result` once with `Release` and never
    // accesses `slot.result` afterwards.
    unsafe { slot.publish(result) };
    if signal && shared.event != 0 {
        // SAFETY: connection event stays open while `in_flight > 0`.
        let _ = unsafe { SetEvent(shared.event as HANDLE) };
    }
    shared.in_flight.fetch_sub(1, Ordering::AcqRel);
}

pub extern "system" fn XApuConnect(
    input: *const ConnectInput,
    output: *mut ConnectOutput,
    handle: *mut *mut Connection,
) -> HRESULT {
    if input.is_null() || output.is_null() || handle.is_null() {
        return E_INVALIDARG;
    }
    // SAFETY: checked non-null.
    let input = unsafe { &*input };
    if !(1..=500).contains(&input.streams)
        || !(1..=16).contains(&input.commands_per_stream)
        || input.memory == 0
    {
        return E_INVALIDARG;
    }
    // Converted outputs come in one of these sizes; decoding alone has none.
    match (input.process, input.frames_per_output) {
        (DECODE_OPUS, 0) => {}
        (DECODE_CONVERT_OPUS | CONVERT_PCM, 256 | 480 | 512 | 960 | 1024) => {}
        (DECODE_OPUS | DECODE_CONVERT_OPUS | CONVERT_PCM, _) => return E_INVALIDARG,
        (process, _) => {
            tracing::warn!(process, "audio decoder: unknown processing kind");
            return E_NOTIMPL;
        }
    }
    let Ok(layout) = Layout::from_size_align(input.memory as usize, 16) else {
        return E_INVALIDARG;
    };
    // SAFETY: non-zero size.
    let memory = unsafe { std::alloc::alloc_zeroed(layout) };
    if memory.is_null() {
        return E_OUTOFMEMORY;
    }
    let event = if input.options & RESULT_EVENT != 0 {
        // SAFETY: plain auto-reset event, no name.
        let event = unsafe { CreateEventW(std::ptr::null(), 0, 0, std::ptr::null()) };
        if event.is_null() {
            // SAFETY: allocated above with `layout`.
            unsafe { std::alloc::dealloc(memory, layout) };
            return E_OUTOFMEMORY;
        }
        event
    } else {
        std::ptr::null_mut()
    };
    let streams = input.streams as usize;
    tracing::info!(
        streams,
        memory = input.memory,
        options = input.options,
        "audio decoder connected"
    );
    let connection = Box::new(Connection {
        memory,
        layout,
        options: input.options,
        per_stream: input.commands_per_stream,
        process: input.process,
        chunk: input.frames_per_output as usize,
        asynchronous: asynchronous(),
        shared: Arc::new(Shared {
            event: event as usize,
            streams: (0..streams).map(|_| Mutex::new(None)).collect(),
            in_flight: AtomicU32::new(0),
        }),
        state: Mutex::new(State {
            queued: vec![0; streams],
            results: VecDeque::new(),
            commands: 0,
            dequeued: 0,
        }),
    });
    // SAFETY: checked non-null.
    unsafe {
        output.write(ConnectOutput {
            memory: memory.cast(),
            result_event: event,
        });
        handle.write(Box::into_raw(connection));
    }
    S_OK
}

pub extern "system" fn XApuDisconnect(handle: *mut Connection) -> HRESULT {
    if handle.is_null() {
        return E_INVALIDARG;
    }
    // SAFETY: made by `XApuConnect`; disconnected once.
    let connection = unsafe { Box::from_raw(handle) };
    let started = std::time::Instant::now();
    while connection.shared.in_flight.load(Ordering::Acquire) != 0 {
        if started.elapsed() > std::time::Duration::from_secs(5) {
            tracing::warn!(
                "audio decoder: commands still running at disconnect; keeping memory alive"
            );
            std::mem::forget(connection);
            return S_OK;
        }
        std::thread::yield_now();
    }
    if connection.shared.event != 0 {
        // SAFETY: our event.
        let _ = unsafe { CloseHandle(connection.shared.event as HANDLE) };
    }
    // SAFETY: allocated in `XApuConnect` with this layout.
    unsafe { std::alloc::dealloc(connection.memory, connection.layout) };
    S_OK
}

pub extern "system" fn XApuEnqueueCommand(
    handle: *mut Connection,
    command: *const CommandId,
    total: *mut u32,
) -> HRESULT {
    if handle.is_null() || command.is_null() {
        return E_INVALIDARG;
    }
    // SAFETY: a connection from `XApuConnect`; every command starts with an id.
    let (connection, id) = unsafe { (&*handle, command.read_unaligned()) };
    let mut state = lock(connection);
    let stream = id.stream as usize;
    if stream >= state.queued.len() {
        return INVALID_STREAM;
    }
    if state.queued[stream] >= connection.per_stream {
        return QUEUE_FULL;
    }
    let result = ApuResult {
        id,
        state: 0,
        state_data: 0,
        usec: 0,
        error: S_OK,
        frames: 0,
        output_length: 0,
        output: std::ptr::null_mut(),
        pitch: 1.0,
        input_length: 0,
        input: std::ptr::null(),
    };
    let command = match id.kind {
        ACTIVATE => {
            // SAFETY: an activate command is this struct.
            let activate = unsafe { command.cast::<Activate>().read_unaligned() };
            Command::Activate {
                channels: activate.channels,
                start_pitch: activate.start_pitch,
            }
        }
        DEACTIVATE => Command::Deactivate,
        RESET => Command::Reset {
            decoder_only: id.options & RESET_DECODER != 0,
        },
        NOTIFY => Command::Notify,
        // SAFETY: a process command is this struct.
        PROCESS => Command::Process(unsafe { command.cast::<Process>().read_unaligned() }),
        _ => return INVALID_COMMAND,
    };
    let slot = Arc::new(Slot::new(result));
    let job = Job {
        shared: connection.shared.clone(),
        #[cfg(feature = "diagnostics")]
        handle: handle as usize,
        options: connection.options,
        process: connection.process,
        chunk: connection.chunk,
        stream,
        signal: id.options & SIGNAL != 0,
        command,
        slot: slot.clone(),
    };
    state.queued[stream] += 1;
    state.commands = state.commands.wrapping_add(1);
    state.results.push_back(slot);
    if !total.is_null() {
        // SAFETY: optional out parameter.
        unsafe { total.write(state.commands) };
    }
    connection.shared.in_flight.fetch_add(1, Ordering::AcqRel);
    drop(state);
    if connection.asynchronous {
        let pool = workers();
        let sent = pool[stream % pool.len()]
            .lock()
            .unwrap_or_else(|e| e.into_inner())
            .send(job);
        if let Err(std::sync::mpsc::SendError(job)) = sent {
            run_sync(job);
        }
    } else {
        run_sync(job);
    }
    S_OK
}

/// The first commands of each outcome are logged (CodeFloe #243: music silent while voices and
/// effects play, with nothing in the log): the first packet decoded, and the first 16 refused
/// with what they were.
fn report(id: &CommandId, process: u32, result: &ApuResult) {
    use std::sync::atomic::{AtomicBool, AtomicU32, Ordering};
    static DECODED: AtomicBool = AtomicBool::new(false);
    static REFUSED: AtomicU32 = AtomicU32::new(0);
    let (kind, stream, error) = (id.kind, id.stream, result.error);
    let (frames, bytes, input) = (result.frames, result.input_length, result.input);
    if error == S_OK {
        if kind == PROCESS && frames > 0 && !DECODED.swap(true, Ordering::Relaxed) {
            tracing::info!(process, frames, bytes, "audio decoder: first packet decoded");
        }
        return;
    }
    if REFUSED.fetch_add(1, Ordering::Relaxed) >= 16 {
        return;
    }
    let head: Vec<u8> = if input.is_null() || bytes == 0 {
        Vec::new()
    } else {
        // SAFETY: the title's input in its connection memory, as decoded above.
        unsafe { std::slice::from_raw_parts(input, (bytes as usize).min(8)) }.to_vec()
    };
    tracing::warn!(
        kind,
        stream,
        process,
        error = format_args!("{error:#x}"),
        bytes,
        head = format_args!("{head:02x?}"),
        "audio decoder: command refused (the first 16 are logged)"
    );
}

/// An active stream: its Opus decoder (decoding kinds) and its converter
/// (converting kinds).
struct Stream {
    decoder: Option<OpusDecoder>,
    converter: Option<Converter>,
    was_silent: bool,
}

impl Stream {
    fn new(process: u32, channels: u32, start_pitch: f32) -> Option<Stream> {
        if !(1..=2).contains(&channels) {
            return None;
        }
        let channels = channels as usize;
        let decoder = match process {
            CONVERT_PCM => None,
            _ => Some(OpusDecoder::new(48_000, channels).ok()?),
        };
        let converter = (process != DECODE_OPUS).then(|| Converter::new(channels, start_pitch));
        Some(Stream { decoder, converter, was_silent: false })
    }

    /// Back to as activated: the decoder and the converter, or with
    /// `XApuCommandOptions::Decoder` the decoder only.
    fn reset(&mut self, decoder_only: bool) {
        if let Some(d) = &mut self.decoder {
            let _ = d.reset_state();
        }
        if let Some(c) = &mut self.converter
            && !decoder_only
        {
            c.reset();
        }
        self.was_silent = false;
    }

    /// Resynchronizes internal sample buffers if a host audio device returns
    /// after running in no-device fast-skip mode.
    fn resume_from_silence(&mut self) {
        if let Some(d) = &mut self.decoder {
            let _ = d.reset_state();
        }
        if let Some(c) = &mut self.converter {
            c.sync_from_silent();
        }
    }

    /// Fast-skip path for `DECODE_CONVERT_OPUS` / `CONVERT_PCM` when the host
    /// has no audio output device: advances pitch and frame accounting without
    /// running Opus decoding or sample interpolation, outputting silence.
    fn convert_silent(
        &mut self,
        options: u32,
        chunk: usize,
        command: &Process,
        result: &mut ApuResult,
    ) {
        let Some(converter) = &mut self.converter else {
            result.error = INVALID_STREAM;
            return;
        };
        let channels = converter.channels;
        let (input, input_length) = (command.input, command.input_length);
        let (output, output_length) = (command.output, command.output_length);
        (result.input, result.input_length, result.output) = (input, input_length, output);
        if output.is_null() || (input_length > 0 && input.is_null()) {
            result.error = E_INVALIDARG;
            return;
        }
        let incoming_frames = if input_length > 0 {
            // SAFETY: non-null `input` in the title's connection memory with `input_length > 0`.
            let bytes = unsafe { std::slice::from_raw_parts(input, input_length as usize) };
            if self.decoder.is_some() {
                let Some(decoded) = opus_packet_frames_48k(bytes) else {
                    result.error = BAD_PACKET;
                    return;
                };
                let first = (command.first_frame as usize).min(decoded);
                (decoded - first).min(command.frame_count as usize)
            } else {
                (bytes.len() / 4) / channels
            }
        } else {
            0
        };
        let (used_here, ready_after_run, kept_input) =
            converter.run_silent(incoming_frames, command.target_pitch, command.pitch_ramp);

        let deinterleaved = options & DEINTERLEAVED_OUTPUT != 0 && channels == 2;
        let flush = command.id.options & FLUSH != 0;
        let mut give = if ready_after_run >= chunk { chunk } else if flush { ready_after_run } else { 0 };
        let room = output_length as usize / 4;
        give = give.min(if deinterleaved { room.saturating_sub(chunk).min(chunk) } else { room / channels });
        let out_bytes = match (give, deinterleaved) {
            (0, _) => 0,
            (_, true) => (chunk + give) * 4,
            _ => give * channels * 4,
        };
        if out_bytes > 0 {
            // SAFETY: `out_bytes <= output_length` by `give` bound above.
            unsafe { std::ptr::write_bytes(output, 0, out_bytes) };
        }
        let left = converter.consume_silent_output(give);
        result.frames = give as u32;
        result.output_length = out_bytes as u32;
        result.pitch = converter.pitch;
        result.state = (u32::from(give > 0) * OUTPUT_READY)
            | if left >= chunk { MORE_OUTPUT_AVAILABLE } else { NEED_MORE_INPUT };
        result.state_data = (left as u64).min(0xffff)
            | (used_here as u64).min(0xffff) << 16
            | (kept_input as u64).min(0xffff) << 48;
    }

    /// One command of a converting kind: its frames (an Opus packet decoded,
    /// from `first_frame` on and at most `frame_count`, or the title's float
    /// PCM) go into the converter, and a whole output of converted frames
    /// comes out once there is one (all there is, with `Flush`).
    fn convert(
        &mut self,
        options: u32,
        chunk: usize,
        command: &Process,
        result: &mut ApuResult,
        pcm: &mut Vec<f32>,
    ) {
        let Some(converter) = &mut self.converter else {
            result.error = INVALID_STREAM;
            return;
        };
        let channels = converter.channels;
        let (input, input_length) = (command.input, command.input_length);
        let (output, output_length) = (command.output, command.output_length);
        (result.input, result.input_length, result.output) = (input, input_length, output);
        if output.is_null() || (input_length > 0 && input.is_null()) {
            result.error = E_INVALIDARG;
            return;
        }
        if input_length > 0 {
            // SAFETY: non-null `input` in the title's connection memory with `input_length > 0`.
            let bytes = unsafe { std::slice::from_raw_parts(input, input_length as usize) };
            match &mut self.decoder {
                Some(decoder) => {
                    let Some(kept) = decode_into_scratch(
                        decoder,
                        bytes,
                        pcm,
                        command.first_frame,
                        command.frame_count as usize,
                    ) else {
                        result.error = BAD_PACKET;
                        return;
                    };
                    converter.input.extend_from_slice(kept);
                }
                None => {
                    let chunks = bytes.as_chunks::<4>().0;
                    let count = chunks.len() / channels;
                    converter.input.reserve(count * channels);
                    if options & DEINTERLEAVED_INPUT != 0 && channels == 2 {
                        for i in 0..count {
                            converter.input.push(f32::from_le_bytes(chunks[i]));
                            converter.input.push(f32::from_le_bytes(chunks[count + i]));
                        }
                    } else {
                        converter.input.extend(
                            chunks[..count * channels]
                                .iter()
                                .map(|b| f32::from_le_bytes(*b)),
                        );
                    }
                }
            }
        }
        let total_input_frames = converter.input_frames();
        let used = converter.run(command.target_pitch, command.pitch_ramp);
        let used_here = used.min(total_input_frames);

        let deinterleaved = options & DEINTERLEAVED_OUTPUT != 0 && channels == 2;
        let ready = converter.output.len() / channels;
        let flush = command.id.options & FLUSH != 0;
        let mut give = if ready >= chunk { chunk } else if flush { ready } else { 0 };
        // Room: a deinterleaved output has its second channel at `chunk`.
        let room = output_length as usize / 4;
        give = give.min(if deinterleaved { room.saturating_sub(chunk).min(chunk) } else { room / channels });
        // SAFETY: inside the title's output buffer of `output_length` bytes
        // (checked against `room` above), written as bytes: it need not be
        // aligned.
        let write = |at: usize, v: f32| unsafe { output.add(at * 4).cast::<[u8; 4]>().write_unaligned(v.to_le_bytes()) };
        if deinterleaved {
            let mut out = converter.output.drain(..give * 2);
            for i in 0..give {
                if let (Some(l), Some(r)) = (out.next(), out.next()) {
                    write(i, l);
                    write(chunk + i, r);
                }
            }
        } else {
            for (i, sample) in converter.output.drain(..give * channels).enumerate() {
                write(i, sample);
            }
        }
        let left = converter.output.len() / channels;
        result.frames = give as u32;
        result.output_length = match (give, deinterleaved) {
            (0, _) => 0,
            (_, true) => ((chunk + give) * 4) as u32,
            _ => (give * channels * 4) as u32,
        };
        result.pitch = converter.pitch;
        result.state = (u32::from(give > 0) * OUTPUT_READY)
            | if left >= chunk { MORE_OUTPUT_AVAILABLE } else { NEED_MORE_INPUT };
        // As u16s: converted frames kept, input frames converted by this
        // command, an internal value, input frames kept unconverted.
        let kept = converter.input_frames() as u64;
        result.state_data = (left as u64).min(0xffff) | (used_here as u64).min(0xffff) << 16 | kept.min(0xffff) << 48;
    }
}

/// `XApuStateOptions`.
const OUTPUT_READY: u32 = 1;
const NEED_MORE_INPUT: u32 = 2;
const MORE_OUTPUT_AVAILABLE: u32 = 4;

/// The pitches the converter takes (1/8 to 8/1).
const PITCHES: std::ops::RangeInclusive<f32> = 0.125..=8.0;

/// A stream's sample-rate converter: `pitch` input frames per output frame,
/// read between neighbouring input frames (linear), the pitch moving toward
/// each command's target by its ramp rate per output frame.
struct Converter {
    channels: usize,
    start_pitch: f32,
    pitch: f32,
    /// Input frames not used up yet (interleaved, starting at `input_head`),
    /// and where in them the next output frame is read.
    input: Vec<f32>,
    input_head: usize,
    pos: f64,
    /// Converted frames not given out yet (interleaved).
    output: VecDeque<f32>,
    /// Silent frame counters used in no-device fast-skip mode (`Some((in_frames, out_frames))`).
    silent_frames: Option<(usize, usize)>,
}

impl Converter {
    fn new(channels: usize, start_pitch: f32) -> Converter {
        let start_pitch = if start_pitch.is_finite() { start_pitch.clamp(*PITCHES.start(), *PITCHES.end()) } else { 1.0 };
        Converter {
            channels,
            start_pitch,
            pitch: start_pitch,
            input: Vec::new(),
            input_head: 0,
            pos: 0.0,
            output: VecDeque::new(),
            silent_frames: None,
        }
    }

    fn reset(&mut self) {
        self.pitch = self.start_pitch;
        self.input.clear();
        self.input_head = 0;
        self.pos = 0.0;
        self.output.clear();
        self.silent_frames = None;
    }

    fn sync_from_silent(&mut self) {
        if let Some((in_frames, out_frames)) = self.silent_frames.take() {
            self.input.clear();
            self.input_head = 0;
            self.input.resize(in_frames * self.channels, 0.0);
            self.output.clear();
            self.output.resize(out_frames * self.channels, 0.0);
        }
    }

    /// Advances pitch, `pos`, and silent input/output frame counters identically
    /// to [`Self::run`] without storing or interpolating audio samples.
    /// Returns `(used_input_frames, ready_output_frames, remaining_input_frames)`.
    fn run_silent(&mut self, incoming_frames: usize, target: f32, ramp: f32) -> (usize, usize, usize) {
        let (mut frames, mut out_frames) = match self.silent_frames {
            Some(pair) => pair,
            None => {
                let in_f = self.input_frames();
                let out_f = self.output.len() / self.channels;
                self.input.clear();
                self.input_head = 0;
                self.output.clear();
                (in_f, out_f)
            }
        };
        frames = frames.saturating_add(incoming_frames);
        let target = if target.is_finite() {
            target.clamp(*PITCHES.start(), *PITCHES.end())
        } else {
            self.pitch
        };
        let ramp = ramp.abs();
        if ramp == 0.0 && self.pitch == target && frames > 1 {
            // Closed-form constant-pitch step: matches `while (pos as usize) + 1 < frames`.
            let limit = (frames - 1) as f64;
            if self.pos < limit {
                let step = f64::from(self.pitch);
                let mut produced = ((limit - self.pos) / step).ceil() as usize;
                while produced > 0 && ((self.pos + (produced - 1) as f64 * step) as usize) + 1 >= frames {
                    produced -= 1;
                }
                while ((self.pos + produced as f64 * step) as usize) + 1 < frames {
                    produced += 1;
                }
                self.pos += produced as f64 * step;
                out_frames = out_frames.saturating_add(produced);
            }
        } else {
            while (self.pos as usize) + 1 < frames {
                out_frames = out_frames.saturating_add(1);
                self.pos += f64::from(self.pitch);
                self.pitch = if ramp == 0.0 {
                    target
                } else if self.pitch < target {
                    (self.pitch + ramp).min(target)
                } else {
                    (self.pitch - ramp).max(target)
                };
            }
        }
        let used = (self.pos as usize).min(frames);
        let kept = frames - used;
        self.pos -= used as f64;
        self.silent_frames = Some((kept, out_frames));
        (used, out_frames, kept)
    }

    fn consume_silent_output(&mut self, give: usize) -> usize {
        if let Some((in_f, out_f)) = self.silent_frames {
            let left = out_f.saturating_sub(give);
            self.silent_frames = Some((in_f, left));
            left
        } else {
            0
        }
    }

    fn input_frames(&self) -> usize {
        (self.input.len() - self.input_head) / self.channels
    }

    /// Converts as far as the input reaches (an output frame needs the
    /// input frame after its position); the input frames used up.
    // shortcut: linear interpolation, not the hardware's filter.
    fn run(&mut self, target: f32, ramp: f32) -> usize {
        let channels = self.channels;
        let active = &self.input[self.input_head..];
        let frames = active.len() / channels;
        let target = if target.is_finite() { target.clamp(*PITCHES.start(), *PITCHES.end()) } else { self.pitch };
        let ramp = ramp.abs();
        while (self.pos as usize) + 1 < frames {
            let i = self.pos as usize;
            let t = (self.pos - i as f64) as f32;
            for c in 0..channels {
                let (a, b) = (active[i * channels + c], active[(i + 1) * channels + c]);
                self.output.push_back(a + (b - a) * t);
            }
            self.pos += f64::from(self.pitch);
            // No ramp: straight to the target.
            self.pitch = if ramp == 0.0 {
                target
            } else if self.pitch < target {
                (self.pitch + ramp).min(target)
            } else {
                (self.pitch - ramp).max(target)
            };
        }
        let used = (self.pos as usize).min(frames);
        self.input_head += used * channels;
        self.pos -= used as f64;
        self.compact_input();
        used
    }

    /// Reclaims consumed prefix without shifting on every command: clears
    /// immediately when empty, or compacts once at least half of `input` has
    /// been consumed.
    fn compact_input(&mut self) {
        if self.input_head == 0 {
            return;
        }
        let remaining = self.input.len() - self.input_head;
        if remaining == 0 {
            self.input.clear();
            self.input_head = 0;
        } else if self.input_head * 2 >= self.input.len() {
            self.input.copy_within(self.input_head.., 0);
            self.input.truncate(remaining);
            self.input_head = 0;
        }
    }
}

/// `LARP_VOICE_LOG=<ms>`: every `ms`, a line per active stream with the
/// frames decoded for it since it was activated (`None`: deactivated).
#[cfg(feature = "diagnostics")]
fn opus_log(connection: *const Connection, stream: usize, frames: Option<u32>) {
    use std::collections::BTreeMap;
    use std::time::Instant;
    type Log = (Option<Instant>, BTreeMap<(usize, usize), u64>);
    static LOG: Mutex<Log> = Mutex::new((None, BTreeMap::new()));
    let Some(ms) = super::audio::voice_log_ms() else {
        return;
    };
    let mut log = LOG.lock().unwrap_or_else(|e| e.into_inner());
    let key = (connection as usize, stream);
    let Some(frames) = frames else {
        log.1.remove(&key);
        return;
    };
    *log.1.entry(key).or_default() += u64::from(frames);
    if log.0.is_some_and(|t| t.elapsed().as_millis() < ms) {
        return;
    }
    log.0 = Some(Instant::now());
    for (&(connection, stream), &frames) in &log.1 {
        tracing::info!(
            connection = format_args!("{connection:#x}"),
            stream,
            frames,
            "Opus stream position"
        );
    }
}

/// Decodes one Opus packet into `pcm`, returning the requested frame slice
/// (`first_frame..`, at most `max_frames` frames), or `None` on a bad packet.
fn decode_into_scratch<'a>(
    decoder: &mut OpusDecoder,
    packet: &[u8],
    pcm: &'a mut Vec<f32>,
    first_frame: u32,
    max_frames: usize,
) -> Option<&'a [f32]> {
    let channels = decoder.channels();
    let needed = MAX_FRAMES * channels;
    if pcm.len() < needed {
        pcm.resize(needed, 0.0);
    }
    let decoded = decoder.decode(packet, MAX_FRAMES, &mut pcm[..needed]).ok()?;
    let first = (first_frame as usize).min(decoded);
    let count = (decoded - first).min(max_frames);
    Some(&pcm[first * channels..(first + count) * channels])
}

/// Fast-skip path for `DECODE_OPUS` when the host has no audio output device:
/// determines exact frame count from the Opus TOC byte and outputs silence.
fn process_silent(channels: usize, command: &Process, result: &mut ApuResult) {
    let (input, input_length) = (command.input, command.input_length);
    let (output, output_length) = (command.output, command.output_length);
    result.input = input;
    result.input_length = input_length;
    result.output = output;
    if input.is_null() || output.is_null() || input_length == 0 {
        result.error = E_INVALIDARG;
        return;
    }
    // SAFETY: the title's packet in its connection memory.
    let packet = unsafe { std::slice::from_raw_parts(input, input_length as usize) };
    let Some(decoded) = opus_packet_frames_48k(packet) else {
        result.error = BAD_PACKET;
        return;
    };
    let max_frames = (command.frame_count as usize).min(output_length as usize / (4 * channels));
    let first = (command.first_frame as usize).min(decoded);
    let frames = (decoded - first).min(max_frames);
    let bytes = frames * channels * 4;
    if bytes > 0 {
        // SAFETY: `bytes <= output_length` by `max_frames` bound above.
        unsafe { std::ptr::write_bytes(output, 0, bytes) };
    }
    result.frames = frames as u32;
    result.output_length = bytes as u32;
}

/// Decodes one packet into the command's output buffer, keeping the frames
/// from `first_frame` on, at most `frame_count` of them.
fn process(
    decoder: &mut OpusDecoder,
    options: u32,
    command: &Process,
    result: &mut ApuResult,
    pcm: &mut Vec<f32>,
) {
    let channels = decoder.channels();
    let (input, input_length) = (command.input, command.input_length);
    let (output, output_length) = (command.output, command.output_length);
    result.input = input;
    result.input_length = input_length;
    result.output = output;
    if input.is_null() || output.is_null() || input_length == 0 {
        result.error = E_INVALIDARG;
        return;
    }
    // SAFETY: the title's packet in its connection memory.
    let packet = unsafe { std::slice::from_raw_parts(input, input_length as usize) };
    let max_frames = (command.frame_count as usize).min(output_length as usize / (4 * channels));
    let Some(kept) = decode_into_scratch(decoder, packet, pcm, command.first_frame, max_frames) else {
        result.error = BAD_PACKET;
        return;
    };
    let frames = kept.len() / channels;
    let bytes = kept.len() * 4;
    if bytes > 0 {
        // SAFETY: `output` is non-null and holds at least `bytes <= output_length` bytes;
        // writing raw bytes avoids requiring 4-byte alignment on the title's `*mut u8`.
        let out = unsafe { std::slice::from_raw_parts_mut(output, bytes) };
        if options & DEINTERLEAVED_OUTPUT != 0 && channels == 2 {
            let (left, right) = out.split_at_mut(frames * 4);
            let (left, _) = left.as_chunks_mut::<4>();
            let (right, _) = right.as_chunks_mut::<4>();
            for (i, frame) in kept.as_chunks::<2>().0.iter().enumerate() {
                left[i] = frame[0].to_le_bytes();
                right[i] = frame[1].to_le_bytes();
            }
        } else {
            for (dst, &sample) in out.as_chunks_mut::<4>().0.iter_mut().zip(kept) {
                *dst = sample.to_le_bytes();
            }
        }
    }
    result.frames = frames as u32;
    result.output_length = bytes as u32;
}

pub extern "system" fn XApuDequeueResult(handle: *mut Connection, out: *mut ApuResult) -> HRESULT {
    if handle.is_null() || out.is_null() {
        return E_INVALIDARG;
    }
    // SAFETY: a connection from `XApuConnect`.
    let mut state = lock(unsafe { &*handle });
    if !state.results.front().is_some_and(|s| s.is_done()) {
        return PENDING_RESULTS;
    }
    let Some(slot) = state.results.pop_front() else {
        return PENDING_RESULTS;
    };
    // SAFETY: `is_done()` above observed `true` with `Acquire`, and `slot` was
    // popped exclusively under `Connection::state`.
    let result = unsafe { slot.read_published() };
    let stream = result.id.stream as usize;
    state.queued[stream] -= 1;
    state.dequeued = state.dequeued.wrapping_add(1);
    // SAFETY: the title passes room for one result.
    unsafe { out.write_unaligned(result) };
    S_OK
}

pub extern "system" fn XApuGetResultCount(handle: *mut Connection, total: *mut u32) -> u32 {
    if handle.is_null() {
        return 0;
    }
    // SAFETY: a connection from `XApuConnect`.
    let state = lock(unsafe { &*handle });
    if !total.is_null() {
        // SAFETY: optional out parameter.
        unsafe { total.write(state.dequeued) };
    }
    state.results.iter().take_while(|s| s.is_done()).count() as u32
}

pub(crate) fn module() -> HleModule {
    HleModule {
        name: "apu",
        dlls: &["xapu.dll"],
        exports: vec![
            hle_export!(XApuConnect),
            hle_export!(XApuDisconnect),
            hle_export!(XApuEnqueueCommand),
            hle_export!(XApuDequeueResult),
            hle_export!(XApuGetResultCount),
        ],
    }
}

#[cfg(test)]
mod tests {
    use super::*;
    use opus_pure::{Application, OpusEncoder};

    fn id(kind: u32, stream: u32) -> CommandId {
        CommandId {
            kind,
            stream,
            sequence: 7,
            options: 0,
            context: 0x1234,
        }
    }

    #[test]
    fn the_converter_follows_its_pitch() {
        // Pitch 1: the input as it is (behind by the one frame it needs).
        let mut c = Converter::new(1, 1.0);
        c.input.extend((0..100).map(|i| i as f32));
        assert_eq!(c.run(1.0, 0.0), 99);
        assert_eq!(c.output.iter().copied().collect::<Vec<_>>(), (0..99).map(|i| i as f32).collect::<Vec<_>>());
        // Pitch 2: every other frame; half as many.
        let mut c = Converter::new(2, 2.0);
        c.input.extend((0..200).flat_map(|i| [i as f32, -(i as f32)]));
        c.run(2.0, 0.0);
        assert_eq!(c.output.len() / 2, 100);
        assert_eq!((c.output[2], c.output[3]), (2.0, -2.0));
        // Pitch 0.5: between frames, twice as many.
        let mut c = Converter::new(1, 0.5);
        c.input.extend([0.0, 1.0, 2.0]);
        c.run(0.5, 0.0);
        assert_eq!(c.output.iter().copied().collect::<Vec<_>>(), [0.0, 0.5, 1.0, 1.5]);
        // A ramp moves the pitch by its rate per output frame, up to the target.
        let mut c = Converter::new(1, 1.0);
        c.input.extend(std::iter::repeat_n(0.0, 50));
        c.run(1.5, 0.01);
        assert!((c.pitch - 1.4).abs() < 0.02 || c.pitch == 1.5, "{}", c.pitch);
        c.input.extend(std::iter::repeat_n(0.0, 500));
        c.run(1.5, 0.01);
        assert_eq!(c.pitch, 1.5);
        // Pitches outside 1/8 to 8 are taken to the nearest.
        assert_eq!(Converter::new(1, 20.0).pitch, 8.0);
    }

    fn connect(process: u32, chunk: u32, options: u32) -> (*mut Connection, *mut u8) {
        let input = ConnectInput { process, streams: 2, commands_per_stream: 4, memory: 0x4_0000, frames_per_output: chunk, options };
        let mut output = ConnectOutput { memory: std::ptr::null_mut(), result_event: std::ptr::null_mut() };
        let mut handle = std::ptr::null_mut();
        assert_eq!(XApuConnect(&input, &mut output, &mut handle), S_OK);
        (handle, output.memory.cast())
    }

    fn run(handle: *mut Connection, command: *const CommandId) -> ApuResult {
        assert_eq!(XApuEnqueueCommand(handle, command, std::ptr::null_mut()), S_OK);
        let mut result = std::mem::MaybeUninit::<ApuResult>::zeroed();
        assert_eq!(XApuDequeueResult(handle, result.as_mut_ptr()), S_OK);
        // SAFETY: written above.
        unsafe { result.assume_init() }
    }

    fn activate(stream: u32, channels: u32, pitch: f32) -> Activate {
        Activate {
            id: id(ACTIVATE, stream),
            channels,
            init_length: 0,
            init: std::ptr::null(),
            start_pitch: pitch,
            processing_length: 0,
            processing: std::ptr::null_mut(),
        }
    }

    /// Float PCM converted at pitch 1 comes out in whole outputs of the
    /// connection's size, the rest kept; `Flush` gives out what there is.
    #[test]
    fn pcm_converts_in_whole_outputs() {
        // A converting kind needs an output size; decoding alone has none.
        let bad = ConnectInput { process: CONVERT_PCM, streams: 1, commands_per_stream: 1, memory: 0x1000, frames_per_output: 300, options: 0 };
        let mut out = ConnectOutput { memory: std::ptr::null_mut(), result_event: std::ptr::null_mut() };
        let mut h = std::ptr::null_mut();
        assert_eq!(XApuConnect(&bad, &mut out, &mut h), E_INVALIDARG);

        for deinterleaved in [false, true] {
            let options = if deinterleaved { DEINTERLEAVED_OUTPUT } else { 0 };
            let (handle, base) = connect(CONVERT_PCM, 256, options);
            let start = activate(0, 2, 1.0);
            let error = run(handle, (&raw const start).cast()).error;
            assert_eq!(error, S_OK);
            // 200 stereo frames: left counts up, right down.
            let frames = 200usize;
            let samples: Vec<f32> = (0..frames).flat_map(|i| [i as f32, -(i as f32)]).collect();
            // SAFETY: inside the connection memory.
            unsafe { std::ptr::copy_nonoverlapping(samples.as_ptr().cast::<u8>(), base, samples.len() * 4) };
            let mut command = Process {
                id: id(PROCESS, 0),
                pitch_ramp: 0.0,
                target_pitch: 1.0,
                first_frame: 0,
                frame_count: frames as u32,
                input_length: (samples.len() * 4) as u32,
                input: base,
                output_length: 256 * 2 * 4,
                output: base.wrapping_add(0x1_0000),
            };
            // 199 converted: less than an output, kept.
            let first = run(handle, (&raw const command).cast());
            let (error, given, state, data) = (first.error, first.frames, first.state, first.state_data);
            assert_eq!((error, given, state & NEED_MORE_INPUT), (S_OK, 0, NEED_MORE_INPUT));
            assert_eq!(data & 0xffff, 199, "converted and kept");
            // 399 converted: one output of 256 frames, 143 kept.
            let second = run(handle, (&raw const command).cast());
            let (given, state, data) = (second.frames, second.state, second.state_data);
            assert_eq!((given, state & OUTPUT_READY), (256, OUTPUT_READY));
            assert_eq!(data & 0xffff, 143);
            // SAFETY: the output just written.
            let pcm = unsafe { std::slice::from_raw_parts(base.wrapping_add(0x1_0000).cast::<f32>(), 512) };
            let frame = |i: usize| if deinterleaved { (pcm[i], pcm[256 + i]) } else { (pcm[2 * i], pcm[2 * i + 1]) };
            for i in [0, 1, 199, 200, 255] {
                assert_eq!(frame(i), ((i % 200) as f32, -((i % 200) as f32)), "frame {i}");
            }
            // Flush: the 143 kept (and what this command adds) at once.
            command.id.options = FLUSH;
            command.input_length = 0;
            let flushed = run(handle, (&raw const command).cast());
            let given = flushed.frames;
            assert_eq!(given, 143);
            assert_eq!(XApuDisconnect(handle), S_OK);
        }
    }

    /// Opus decoded and converted at pitch 2: half the frames, in outputs.
    #[test]
    fn decoded_opus_converts_at_its_pitch() {
        let tone: Vec<f32> = (0..960).map(|i| (i as f32 * 440.0 * std::f32::consts::TAU / 48_000.0).sin() * 0.5).collect();
        let mut encoder = OpusEncoder::new(48_000, 1, Application::Audio).unwrap();
        let mut packet = [0u8; 1500];
        let n = encoder.encode(&tone, 960, &mut packet).unwrap();
        let (handle, base) = connect(DECODE_CONVERT_OPUS, 480, 0);
        let start = activate(1, 1, 2.0);
        let error = run(handle, (&raw const start).cast()).error;
        assert_eq!(error, S_OK);
        // SAFETY: inside the connection memory.
        unsafe { std::ptr::copy_nonoverlapping(packet.as_ptr(), base, n) };
        let command = Process {
            id: id(PROCESS, 1),
            pitch_ramp: 0.0,
            target_pitch: 2.0,
            first_frame: 0,
            frame_count: u32::MAX,
            input_length: n as u32,
            input: base,
            output_length: 480 * 4,
            output: base.wrapping_add(0x1_0000),
        };
        // 960 frames at pitch 2: 480 out, one whole output.
        let result = run(handle, (&raw const command).cast());
        let (error, frames, pitch) = (result.error, result.frames, result.pitch);
        assert_eq!((error, frames, pitch), (S_OK, 480, 2.0));
        assert_eq!(XApuDisconnect(handle), S_OK);
    }

    #[test]
    fn decode_convert_opus_drains_and_flushes_empty_input_without_plc() {
        let tone: Vec<f32> = (0..960)
            .map(|i| (i as f32 * 440.0 * std::f32::consts::TAU / 48_000.0).sin() * 0.5)
            .collect();
        let mut encoder = OpusEncoder::new(48_000, 1, Application::Audio).unwrap();
        let mut packet = [0u8; 1500];
        let n = encoder.encode(&tone, 960, &mut packet).unwrap();

        let (handle, base) = connect(DECODE_CONVERT_OPUS, 256, 0);
        let start = activate(1, 1, 1.0);
        let error = run(handle, (&raw const start).cast()).error;
        assert_eq!(error, S_OK);
        // SAFETY: inside the connection memory.
        unsafe { std::ptr::copy_nonoverlapping(packet.as_ptr(), base, n) };
        let mut command = Process {
            id: id(PROCESS, 1),
            pitch_ramp: 0.0,
            target_pitch: 1.0,
            first_frame: 0,
            frame_count: u32::MAX,
            input_length: n as u32,
            input: base,
            output_length: 256 * 4,
            output: base.wrapping_add(0x1_0000),
        };
        // First call decodes 960 frames: emits 256, keeps 703 (1 frame held for interpolation).
        let first = run(handle, (&raw const command).cast());
        let (error, frames, state, kept_after_first) = (
            first.error,
            first.frames,
            first.state,
            (first.state_data & 0xffff) as u32,
        );
        assert_eq!((error, frames), (S_OK, 256));
        assert_ne!(state & MORE_OUTPUT_AVAILABLE, 0);
        assert!(kept_after_first >= 512, "expected multiple buffered chunks, got {kept_after_first}");

        // Drain with null input and `input_length == 0` must succeed without `E_INVALIDARG` or PLC.
        command.input = std::ptr::null();
        command.input_length = 0;
        let drain_null = run(handle, (&raw const command).cast());
        let (error, frames, kept_after_second) = (
            drain_null.error,
            drain_null.frames,
            (drain_null.state_data & 0xffff) as u32,
        );
        assert_eq!((error, frames), (S_OK, 256));
        assert_eq!(kept_after_second, kept_after_first - 256);

        // Drain with non-null input and `input_length == 0` must NOT invoke Opus PLC.
        command.input = base;
        let drain_empty = run(handle, (&raw const command).cast());
        let (error, frames, kept_after_third) = (
            drain_empty.error,
            drain_empty.frames,
            (drain_empty.state_data & 0xffff) as u32,
        );
        assert_eq!((error, frames), (S_OK, 256));
        assert_eq!(kept_after_third, kept_after_second - 256);

        // FLUSH with null empty input drains the exact tail and leaves 0 buffered frames.
        command.id.options = FLUSH;
        command.input = std::ptr::null();
        let flushed = run(handle, (&raw const command).cast());
        let (error, frames, left) = (
            flushed.error,
            flushed.frames,
            (flushed.state_data & 0xffff) as u32,
        );
        assert_eq!((error, frames, left), (S_OK, kept_after_third, 0));

        // Non-zero length with null input is still rejected.
        command.id.options = 0;
        command.input_length = 4;
        let bad = run(handle, (&raw const command).cast());
        assert_eq!({ bad.error }, E_INVALIDARG);

        assert_eq!(XApuDisconnect(handle), S_OK);
    }

    #[test]
    fn decodes_opus_as_the_title_drives_it() {
        assert_eq!(size_of::<ApuResult>(), 0x50);
        // 256 mono/stereo streams, two commands each, as the title connects.
        let input = ConnectInput {
            process: DECODE_OPUS,
            streams: 256,
            commands_per_stream: 2,
            memory: 0x10_4000,
            frames_per_output: 0,
            options: 1,
        };
        let mut output = ConnectOutput {
            memory: std::ptr::null_mut(),
            result_event: std::ptr::null_mut(),
        };
        let mut handle = std::ptr::null_mut();
        assert_eq!(XApuConnect(&input, &mut output, &mut handle), S_OK);
        let base = output.memory.cast::<u8>();

        let activate = Activate {
            id: id(ACTIVATE, 3),
            channels: 2,
            init_length: 0,
            init: std::ptr::null(),
            start_pitch: 1.0,
            processing_length: 0,
            processing: std::ptr::null_mut(),
        };
        assert_eq!(
            XApuEnqueueCommand(handle, (&raw const activate).cast(), std::ptr::null_mut()),
            S_OK
        );

        // A 20 ms stereo packet of a 440 Hz tone.
        let tone: Vec<f32> = (0..960 * 2)
            .map(|i| ((i / 2) as f32 * 440.0 * std::f32::consts::TAU / 48_000.0).sin() * 0.5)
            .collect();
        let mut encoder = OpusEncoder::new(48_000, 2, Application::Audio).unwrap();
        let mut packet = [0u8; 1500];
        let n = encoder.encode(&tone, 960, &mut packet).unwrap();
        // SAFETY: inside the connection memory.
        unsafe { std::ptr::copy_nonoverlapping(packet.as_ptr(), base, n) };
        let process = Process {
            id: id(PROCESS, 3),
            pitch_ramp: 0.0,
            target_pitch: 1.0,
            first_frame: 0,
            frame_count: 960,
            input_length: n as u32,
            input: base,
            output_length: 0xf00 * 2,
            output: base.wrapping_add(0x14000),
        };
        let mut total = 0;
        assert_eq!(
            XApuEnqueueCommand(handle, (&raw const process).cast(), &mut total),
            S_OK
        );
        assert_eq!(total, 2);
        // Two results queued for stream 3: its queue is full.
        assert_eq!(
            XApuEnqueueCommand(handle, (&raw const process).cast(), &mut total),
            QUEUE_FULL
        );
        assert_eq!(XApuGetResultCount(handle, std::ptr::null_mut()), 2);

        let mut result = std::mem::MaybeUninit::<ApuResult>::zeroed();
        assert_eq!(XApuDequeueResult(handle, result.as_mut_ptr()), S_OK);
        // SAFETY: written above.
        let first = unsafe { result.assume_init() };
        let (kind, error, context) = (first.id.kind, first.error, first.id.context);
        assert_eq!((kind, error, context), (ACTIVATE, S_OK, 0x1234));
        assert_eq!(XApuDequeueResult(handle, result.as_mut_ptr()), S_OK);
        // SAFETY: written above.
        let decoded = unsafe { result.assume_init() };
        let (kind, error, frames, length) = (
            decoded.id.kind,
            decoded.error,
            decoded.frames,
            decoded.output_length,
        );
        assert_eq!((kind, error, frames, length), (PROCESS, S_OK, 960, 960 * 8));
        // SAFETY: the decoder wrote 960 stereo frames there.
        let pcm =
            unsafe { std::slice::from_raw_parts(base.wrapping_add(0x14000).cast::<f32>(), 1920) };
        let energy: f32 = pcm.iter().map(|s| s * s).sum::<f32>() / 1920.0;
        assert!(energy > 0.01, "decoded a tone, energy {energy}");
        assert_eq!(
            XApuDequeueResult(handle, result.as_mut_ptr()),
            PENDING_RESULTS
        );
        let mut dequeued = 0;
        assert_eq!(XApuGetResultCount(handle, &mut dequeued), 0);
        assert_eq!(dequeued, 2);

        // A process on a stream that was never activated fails in its result.
        let mut stray = process;
        stray.id.stream = 4;
        assert_eq!(
            XApuEnqueueCommand(handle, (&raw const stray).cast(), &mut total),
            S_OK
        );
        assert_eq!(XApuDequeueResult(handle, result.as_mut_ptr()), S_OK);
        // SAFETY: written above.
        let error = unsafe { result.assume_init() }.error;
        assert_eq!(error, INVALID_STREAM);
        assert_eq!(XApuDisconnect(handle), S_OK);
    }

    #[test]
    fn decodes_into_unaligned_output_interleaved_and_deinterleaved() {
        let tone: Vec<f32> = (0..960 * 2)
            .map(|i| {
                let phase = (i / 2) as f32 * std::f32::consts::TAU / 48_000.0;
                if i % 2 == 0 {
                    (phase * 440.0).sin() * 0.5
                } else {
                    (phase * 880.0).sin() * 0.25
                }
            })
            .collect();
        let mut encoder = OpusEncoder::new(48_000, 2, Application::Audio).unwrap();
        let mut packet = [0u8; 1500];
        let n = encoder.encode(&tone, 960, &mut packet).unwrap();

        for (options, deinterleaved) in [(0u32, false), (DEINTERLEAVED_OUTPUT, true)] {
            let input = ConnectInput {
                process: DECODE_OPUS,
                streams: 4,
                commands_per_stream: 4,
                memory: 0x4_0000,
                frames_per_output: 0,
                options,
            };
            let mut output = ConnectOutput {
                memory: std::ptr::null_mut(),
                result_event: std::ptr::null_mut(),
            };
            let mut handle = std::ptr::null_mut();
            assert_eq!(XApuConnect(&input, &mut output, &mut handle), S_OK);
            let base = output.memory.cast::<u8>();

            // Invalid channel counts fail cleanly without activating the stream.
            for bad_channels in [0u32, 3, u32::MAX] {
                let bad = Activate {
                    id: id(ACTIVATE, 0),
                    channels: bad_channels,
                    init_length: 0,
                    init: std::ptr::null(),
                    start_pitch: 1.0,
                    processing_length: 0,
                    processing: std::ptr::null_mut(),
                };
                assert_eq!(
                    XApuEnqueueCommand(handle, (&raw const bad).cast(), std::ptr::null_mut()),
                    S_OK
                );
                let mut res = std::mem::MaybeUninit::<ApuResult>::zeroed();
                assert_eq!(XApuDequeueResult(handle, res.as_mut_ptr()), S_OK);
                // SAFETY: written by `XApuDequeueResult`.
                let err = unsafe { res.assume_init() }.error;
                assert_eq!(err, E_INVALIDARG, "channels={bad_channels}");
            }

            // Activate two identical stereo decoders so aligned and unaligned outputs match bit-for-bit.
            for stream in [0u32, 1] {
                let activate = Activate {
                    id: id(ACTIVATE, stream),
                    channels: 2,
                    init_length: 0,
                    init: std::ptr::null(),
                    start_pitch: 1.0,
                    processing_length: 0,
                    processing: std::ptr::null_mut(),
                };
                assert_eq!(
                    XApuEnqueueCommand(handle, (&raw const activate).cast(), std::ptr::null_mut()),
                    S_OK
                );
                let mut res = std::mem::MaybeUninit::<ApuResult>::zeroed();
                assert_eq!(XApuDequeueResult(handle, res.as_mut_ptr()), S_OK);
                // SAFETY: written by `XApuDequeueResult`.
                let err = unsafe { res.assume_init() }.error;
                assert_eq!(err, S_OK);
            }

            // SAFETY: inside the connection memory.
            unsafe { std::ptr::copy_nonoverlapping(packet.as_ptr(), base, n) };
            let aligned_out = base.wrapping_add(0x10000);
            let unaligned_out = base.wrapping_add(0x20001); // 1 mod 4: misaligned for f32

            for (stream, out_ptr, frame_count) in [
                (0u32, aligned_out, 960u32),
                (1u32, unaligned_out, 960u32),
                (1u32, base.wrapping_add(0x30003), 0u32), // zero frames at misaligned ptr
            ] {
                let proc_cmd = Process {
                    id: id(PROCESS, stream),
                    pitch_ramp: 0.0,
                    target_pitch: 1.0,
                    first_frame: 0,
                    frame_count,
                    input_length: n as u32,
                    input: base,
                    output_length: 960 * 8,
                    output: out_ptr,
                };
                assert_eq!(
                    XApuEnqueueCommand(handle, (&raw const proc_cmd).cast(), std::ptr::null_mut()),
                    S_OK
                );
                let mut res = std::mem::MaybeUninit::<ApuResult>::zeroed();
                assert_eq!(XApuDequeueResult(handle, res.as_mut_ptr()), S_OK);
                // SAFETY: written by `XApuDequeueResult`.
                let decoded = unsafe { res.assume_init() };
                let (err, frames, len) = (decoded.error, decoded.frames, decoded.output_length);
                assert_eq!((err, frames, len), (S_OK, frame_count, frame_count * 8));
            }

            // SAFETY: both output regions are inside connection memory and hold 960 * 8 bytes.
            let (aligned_bytes, unaligned_bytes) = unsafe {
                (
                    std::slice::from_raw_parts(aligned_out, 960 * 8),
                    std::slice::from_raw_parts(unaligned_out, 960 * 8),
                )
            };
            assert_eq!(
                unaligned_bytes, aligned_bytes,
                "unaligned output must match aligned output (deinterleaved={deinterleaved})"
            );
            let samples: Vec<f32> = unaligned_bytes
                .as_chunks::<4>()
                .0
                .iter()
                .map(|c| f32::from_le_bytes(*c))
                .collect();
            let energy: f32 = samples.iter().map(|s| s * s).sum::<f32>() / samples.len() as f32;
            assert!(
                energy > 0.01,
                "expected decoded tone (deinterleaved={deinterleaved}), energy={energy}"
            );
            assert_eq!(XApuDisconnect(handle), S_OK);
        }
    }

    #[test]
    fn converter_compacts_input_lazily_and_reuses_capacity() {
        let mut conv = Converter::new(2, 1.0);
        for f in 0..8 {
            conv.input.push(f as f32);
            conv.input.push(-(f as f32));
        }
        let cap_before = conv.input.capacity();
        let used = conv.run(1.0, 0.0);
        assert_eq!(used, 7);
        assert_eq!(conv.input_head, 0, ">= half consumed should trigger compaction");
        assert_eq!(conv.input_frames(), 1);
        assert_eq!(&conv.input, &[7.0, -7.0]);
        assert_eq!(conv.input.capacity(), cap_before);

        for f in 8..20 {
            conv.input.push(f as f32);
            conv.input.push(-(f as f32));
        }
        conv.input_head = 4; // 4 < 26 / 2
        conv.compact_input();
        assert_eq!(conv.input_head, 4, "prefix under half stays unshifted");
        assert_eq!(conv.input_frames(), 11);

        conv.reset();
        assert_eq!(conv.input_head, 0);
        assert_eq!(conv.input_frames(), 0);
        assert!(conv.output.is_empty());
    }

    #[test]
    fn decode_into_scratch_reuses_buffer_without_shrinking() {
        let tone: Vec<f32> = (0..960)
            .map(|i| (i as f32 * 440.0 * std::f32::consts::TAU / 48_000.0).sin() * 0.5)
            .collect();
        let mut encoder = OpusEncoder::new(48_000, 1, Application::Audio).unwrap();
        let mut packet = [0u8; 1500];
        let n = encoder.encode(&tone, 960, &mut packet).unwrap();

        let mut decoder = OpusDecoder::new(48_000, 1).unwrap();
        let mut scratch = Vec::new();
        let first_len = decode_into_scratch(&mut decoder, &packet[..n], &mut scratch, 0, 960)
            .expect("first decode")
            .len();
        assert_eq!(first_len, 960);
        let cap = scratch.capacity();
        let ptr = scratch.as_ptr();
        assert!(cap >= MAX_FRAMES);

        let second = decode_into_scratch(&mut decoder, &packet[..n], &mut scratch, 10, 100)
            .expect("second decode");
        assert_eq!(second.len(), 100);
        assert_eq!(scratch.capacity(), cap);
        assert_eq!(scratch.as_ptr(), ptr, "scratch buffer should be reused in place");
    }

    #[test]
    fn opus_toc_frame_count_matches_encoded_packets() {
        let tone: Vec<f32> = (0..960)
            .map(|i| (i as f32 * 440.0 * std::f32::consts::TAU / 48_000.0).sin() * 0.5)
            .collect();
        let mut encoder = OpusEncoder::new(48_000, 1, Application::Audio).unwrap();
        let mut packet = [0u8; 1500];
        for frames in [120usize, 240, 480, 960] {
            let n = encoder.encode(&tone[..frames], frames, &mut packet).unwrap();
            assert_eq!(opus_packet_frames_48k(&packet[..n]), Some(frames));
        }
        assert_eq!(opus_packet_frames_48k(&[]), None);
        // Code 3 with 0 frames is invalid.
        assert_eq!(opus_packet_frames_48k(&[0x03, 0x00]), None);
    }

    #[test]
    fn silent_converter_matches_full_converter_frame_accounting() {
        for (pitch, target, ramp) in [(1.0f32, 1.0f32, 0.0f32), (2.0, 2.0, 0.0), (0.5, 0.5, 0.0), (1.0, 1.5, 0.01)] {
            let mut full = Converter::new(2, pitch);
            let mut silent = Converter::new(2, pitch);
            full.input.resize(200 * 2, 0.0);
            let used_full = full.run(target, ramp);
            let out_full = full.output.len() / 2;
            let kept_full = full.input_frames();

            let (used_s, out_s, kept_s) = silent.run_silent(200, target, ramp);
            assert_eq!((used_s, out_s, kept_s), (used_full, out_full, kept_full));
            assert!((silent.pitch - full.pitch).abs() < 1e-6);
            assert!((silent.pos - full.pos).abs() < 1e-6);
        }
    }

    #[test]
    fn apu_worker_priority_is_clamped_below_time_critical() {
        assert_eq!(parse_worker_priority(None), THREAD_PRIORITY_ABOVE_NORMAL);
        assert_eq!(parse_worker_priority(Some("15")), 2);
        assert_eq!(parse_worker_priority(Some("-15")), -2);
        assert_eq!(parse_worker_priority(Some("0")), 0);
    }
}

/// Sizes and offsets as the console lays them out.
#[cfg(test)]
mod abi {
    use super::*;

    #[test]
    fn layouts_match_the_console() {
        assert_layout!(ConnectInput, 24, {
            process: 0, streams: 4, commands_per_stream: 8, memory: 12, frames_per_output: 16, options: 20,
        });
        assert_layout!(ConnectOutput, 16, { memory: 0, result_event: 8 });
        assert_layout!(CommandId, 24, { kind: 0, stream: 4, sequence: 8, options: 12, context: 16 });
        assert_layout!(Activate, 56, {
            id: 0, channels: 24, init_length: 28, init: 32, start_pitch: 40, processing_length: 44,
            processing: 48,
        });
        assert_layout!(Process, 64, {
            id: 0, pitch_ramp: 24, target_pitch: 28, first_frame: 32, frame_count: 36,
            input_length: 40, input: 44, output_length: 52, output: 56,
        });
        assert_layout!(ApuResult, 80, {
            id: 0, state: 24, state_data: 28, usec: 36, error: 44, frames: 48, output_length: 52,
            output: 56, pitch: 64, input_length: 68, input: 72,
        });
    }
}
