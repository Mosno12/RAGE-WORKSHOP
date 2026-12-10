//! The console's audio DSP (`chad.dll`): streams that convolve blocks of
//! float samples with an impulse response (reverb), or run other block
//! transforms, on a coprocessor.
//!
//! A title connects once with a memory block for the DSP, activates
//! streams, and submits one command per block (gains, an input and an
//! output buffer). Activation hands back a status block whose second word is
//! the ticket of the last completed command and whose fourth is its result;
//! the title checks it one block later and treats a late command as an
//! overrun. Commands complete when submitted here.
//!
//! Mono 1024-sample convolution streams are computed on the CPU using
//! partitioned frequency-domain convolution ([`convolution`]) with a 1024-point
//! real-to-complex and complex-to-real FFT ([`fft`]). Unsupported stream kinds,
//! channel counts, or block sizes output silence.
#![allow(non_snake_case)]
#![allow(clippy::not_unsafe_ptr_arg_deref)]

use std::ffi::c_void;
use std::sync::atomic::{AtomicI32, AtomicU32, Ordering};
use std::sync::mpsc::{Sender, channel};
use std::sync::{Mutex, OnceLock};

mod convolution;
mod fft;

use convolution::ConvolutionState;

use super::xasync::E_INVALIDARG;
use super::xgameruntime::{HRESULT, S_OK};
use crate::{HleModule, hle_export};

const E_POINTER: HRESULT = 0x8000_4003_u32 as i32;
const E_OUTOFMEMORY: HRESULT = 0x8007_000E_u32 as i32;

const CONVOLUTION: u32 = 1;
/// Option bits that need a stereo stream, and one convolution refuses.
const STEREO_OPTIONS: u32 = 2 | 8;
const NOT_FOR_CONVOLUTION: u32 = 4;

const BLOCK_SIZE: usize = 1024;
const IR_SENTINEL: u32 = 0xFFFF_ACE1;

/// Whether the CPU convolution reverb is enabled. Read once so the audio
/// command path does not query the process environment for every block.
fn reverb_enabled_value(value: Option<&str>) -> bool {
    !value.is_some_and(|v| {
        matches!(
            v.trim().to_ascii_lowercase().as_str(),
            "0" | "off" | "false" | "no"
        )
    })
}

fn reverb_enabled() -> bool {
    static ENABLED: OnceLock<bool> = OnceLock::new();
    *ENABLED.get_or_init(|| {
        let enabled = reverb_enabled_value(std::env::var("LARP_DSP_REVERB").ok().as_deref());
        if !enabled {
            tracing::info!("audio DSP: CPU convolution reverb disabled; passing dry input through");
        }
        enabled
    })
}

/// Checks whether `desc` describes a supported mono 1024-sample convolution
/// stream without allocating `ConvolutionState` buffers.
fn is_mono_convolution_desc(desc: &StreamDesc) -> bool {
    let (kind, frames, channels, ir_floats, ir) = (
        desc.kind,
        desc.frames,
        desc.channels,
        desc.ir_floats,
        desc.ir,
    );
    if kind != CONVOLUTION || channels != 1 || frames != BLOCK_SIZE as u32 || ir.is_null() {
        return false;
    }
    let mut num_partitions = (ir_floats as usize) / fft::FFT_SIZE;
    if num_partitions == 0 {
        return false;
    }
    // SAFETY: `num_partitions * FFT_SIZE` floats of the title's, per `StreamDesc`.
    let ir_slice = unsafe { std::slice::from_raw_parts(ir, num_partitions * fft::FFT_SIZE) };
    if ir_slice[(num_partitions - 1) * fft::FFT_SIZE].to_bits() == IR_SENTINEL {
        num_partitions -= 1;
    }
    num_partitions > 0
}

/// Dry bypass for a convolution stream, preserving the DSP command's gain ramp.
///
/// Uses raw pointers rather than `&[f32]` / `&mut [f32]` so in-place processing
/// (`input == output`) is free of Rust aliasing UB.
///
/// # Safety
/// If `samples > 0`, `input` must be valid for `samples` reads of `f32` and
/// `output` must be valid for `samples` writes of `f32`. `input` and `output`
/// may be disjoint or identical (`input == output`).
unsafe fn dry_passthrough_ptr(
    input: *const f32,
    output: *mut f32,
    samples: usize,
    gains: [f32; 2],
) {
    if samples == 0 {
        return;
    }
    let gain_step = (gains[1] - gains[0]) / (samples as f32);
    for i in 0..samples {
        // SAFETY: caller guarantees `input` and `output` cover `samples` floats
        // and are disjoint or identical.
        unsafe {
            let sample = *input.add(i);
            *output.add(i) = sample * (gains[0] + gain_step * i as f32);
        }
    }
}

pub struct Dsp {
    max_streams: u32,
    active: Mutex<u32>,
}

/// What activation describes.
#[repr(C, packed)]
pub struct StreamDesc {
    kind: u32,
    options: u32,
    frames: u32,
    channels: u32,
    ir_floats: u32,
    ir: *const f32,
}

/// The status block a stream's owner polls.
#[repr(C)]
pub struct Status {
    submitted: AtomicU32,
    completed: AtomicU32,
    reserved: u32,
    result: AtomicI32,
}

const _: () = {
    assert!(std::mem::size_of::<Status>() == 16);
    assert!(std::mem::offset_of!(Status, submitted) == 0);
    assert!(std::mem::offset_of!(Status, completed) == 4);
    assert!(std::mem::offset_of!(Status, result) == 12);
};

pub struct Stream {
    dsp: *mut Dsp,
    frames: u32,
    channels: u32,
    id: u32,
    asynchronous: bool,
    dry_bypass: bool,
    in_flight: AtomicU32,
    last_ticket: AtomicU32,
    convolution: Mutex<Option<ConvolutionState>>,
    spare: Mutex<Vec<Vec<f32>>>,
    status: Box<Status>,
}

static NEXT_STREAM_ID: AtomicU32 = AtomicU32::new(0);

/// `LARP_DSP_ASYNC` (default ON outside unit tests; `0`/`off` runs inline).
fn asynchronous() -> bool {
    static ON: OnceLock<bool> = OnceLock::new();
    *ON.get_or_init(|| {
        let on = !cfg!(test)
            && std::env::var("LARP_DSP_ASYNC")
                .ok()
                .is_none_or(|v| !matches!(v.trim().to_ascii_lowercase().as_str(), "0" | "off" | "false"));
        tracing::info!(
            on,
            threads = worker_threads(),
            "audio DSP: async E-core convolution pool (LARP_DSP_ASYNC, LARP_DSP_THREADS)"
        );
        on
    })
}

/// `LARP_DSP_THREADS` (default `2`, clamped `1..=8`).
fn worker_threads() -> usize {
    std::env::var("LARP_DSP_THREADS")
        .ok()
        .and_then(|v| v.trim().parse::<usize>().ok())
        .map_or(2, |n| n.clamp(1, 8))
}

struct Job {
    stream: *const Stream,
    input: Option<Vec<f32>>,
    gains: [f32; 2],
    output: *mut f32,
    ticket: u32,
}

// SAFETY: `XDspDeactivate` waits until `in_flight == 0` before freeing `Stream`,
// and the title keeps `output` alive until `status.completed` reaches `ticket`.
unsafe impl Send for Job {}

fn workers() -> &'static [Mutex<Sender<Job>>] {
    static WORKERS: OnceLock<Vec<Mutex<Sender<Job>>>> = OnceLock::new();
    WORKERS.get_or_init(|| {
        (0..worker_threads())
            .map(|i| {
                let (tx, rx) = channel::<Job>();
                let name = format!("larp-dsp-{i}");
                std::thread::Builder::new()
                    .name(name)
                    .spawn(move || {
                        use windows_sys::Win32::System::Threading::{
                            GetCurrentThread, SetThreadPriority, THREAD_PRIORITY_ABOVE_NORMAL,
                        };
                        larp_core::cpu::pin_background_thread_normal("dsp");
                        // Stay below the 2.7 ms XMA decoder (`+2`) on E-cores to prevent
                        // priority-inversion audio crackles during streaming bursts.
                        // SAFETY: current thread pseudo handle.
                        let _ = unsafe {
                            SetThreadPriority(GetCurrentThread(), THREAD_PRIORITY_ABOVE_NORMAL)
                        };
                        while let Ok(job) = rx.recv() {
                            run(job);
                        }
                    })
                    .expect("audio DSP thread");
                Mutex::new(tx)
            })
            .collect()
    })
}

fn run(job: Job) {
    // SAFETY: `in_flight > 0` guarantees `Stream` stays alive until we decrement it below.
    let stream = unsafe { &*job.stream };
    if !job.output.is_null() {
        if super::apu::no_audio_output() {
            let samples = (stream.frames * stream.channels) as usize;
            // SAFETY: the title's output buffer holds one block of the stream.
            unsafe { std::ptr::write_bytes(job.output, 0, samples) };
        } else {
            let mut conv = stream
                .convolution
                .lock()
                .unwrap_or_else(|e| e.into_inner());
            if let (Some(conv), Some(input)) = (conv.as_mut(), job.input.as_deref()) {
                // SAFETY: mono 1024-sample convolution stream; title provides one `BLOCK_SIZE` output.
                let output = unsafe { std::slice::from_raw_parts_mut(job.output, BLOCK_SIZE) };
                conv.process(input, output, job.gains);
            } else {
                let samples = (stream.frames * stream.channels) as usize;
                // SAFETY: the title's output buffer holds one block of the stream.
                unsafe { std::ptr::write_bytes(job.output, 0, samples) };
            }
        }
    }
    if let Some(block) = job.input {
        let mut spares = stream.spare.lock().unwrap_or_else(|e| e.into_inner());
        if spares.len() < 4 {
            spares.push(block);
        }
    }
    stream.status.result.store(S_OK, Ordering::Relaxed);
    stream.status.completed.store(job.ticket, Ordering::Release);
    stream.in_flight.fetch_sub(1, Ordering::AcqRel);
}

/// One block of work.
#[repr(C)]
pub struct Command {
    gains: [f32; 2],
    input: *const f32,
    output: *mut f32,
    reserved: u64,
}

pub extern "system" fn XDspConnectWithMaximumStreamLimit(
    base: *mut c_void,
    base_length: u32,
    ir_seconds: u32,
    max_streams: u32,
    max_channels: u32,
    out: *mut *mut Dsp,
) -> HRESULT {
    if base.is_null()
        || !(0x1_0000..=0x1F40_0000).contains(&base_length)
        || ir_seconds > 0x80
        || max_streams > 0x100
        || max_channels > 2
    {
        return E_INVALIDARG;
    }
    if out.is_null() {
        return E_POINTER;
    }
    tracing::debug!(
        base_length,
        ir_seconds,
        max_streams,
        max_channels,
        "audio DSP: connected"
    );
    let dsp = Box::new(Dsp {
        max_streams,
        active: Mutex::new(0),
    });
    // SAFETY: checked non-null.
    unsafe { out.write(Box::into_raw(dsp)) };
    S_OK
}

pub extern "system" fn XDspDisconnect(dsp: *mut Dsp) -> HRESULT {
    if dsp.is_null() {
        return E_INVALIDARG;
    }
    // SAFETY: made by `XDspConnectWithMaximumStreamLimit`; disconnected
    // once, after its streams.
    drop(unsafe { Box::from_raw(dsp) });
    S_OK
}

fn valid(desc: &StreamDesc) -> bool {
    let (kind, options, frames, channels) = (desc.kind, desc.options, desc.frames, desc.channels);
    let shape = if kind == CONVOLUTION {
        (1..=2).contains(&channels)
            && matches!(frames, 0x200 | 0x400)
            && options & NOT_FOR_CONVOLUTION == 0
    } else {
        channels == 1 && matches!(frames, 0x200 | 0x400 | 0x800)
    };
    shape && (options & STEREO_OPTIONS == 0 || channels == 2)
}

pub extern "system" fn XDspActivate(
    dsp: *mut Dsp,
    desc: *const StreamDesc,
    status: *mut *const Status,
    stream: *mut *mut Stream,
) -> HRESULT {
    activate_inner(dsp, desc, status, stream, reverb_enabled())
}

fn activate_inner(
    dsp: *mut Dsp,
    desc: *const StreamDesc,
    status: *mut *const Status,
    stream: *mut *mut Stream,
    reverb: bool,
) -> HRESULT {
    if status.is_null() || stream.is_null() {
        return E_POINTER;
    }
    if dsp.is_null() || desc.is_null() {
        return E_INVALIDARG;
    }
    // SAFETY: checked non-null; the title passes its description.
    let desc = unsafe { &*desc };
    if !valid(desc) {
        return E_INVALIDARG;
    }
    let (kind, options, frames, channels) = (desc.kind, desc.options, desc.frames, desc.channels);
    tracing::trace!(
        kind,
        options,
        frames,
        channels,
        "audio DSP stream: activated"
    );
    {
        // SAFETY: a connection from `XDspConnectWithMaximumStreamLimit`.
        let dsp = unsafe { &*dsp };
        let mut active = dsp.active.lock().unwrap_or_else(|e| e.into_inner());
        if *active >= dsp.max_streams {
            return E_OUTOFMEMORY;
        }
        *active += 1;
    }
    let (convolution, dry_bypass) = if reverb {
        (ConvolutionState::from_desc(desc), false)
    } else {
        (None, is_mono_convolution_desc(desc))
    };
    let async_stream = convolution.is_some() && asynchronous();
    let id = NEXT_STREAM_ID.fetch_add(1, Ordering::Relaxed);
    let samples = (desc.frames * desc.channels) as usize;
    let initial_spares = if convolution.is_some() {
        vec![vec![0.0f32; samples]]
    } else {
        Vec::new()
    };
    let new = Box::new(Stream {
        dsp,
        frames: desc.frames,
        channels: desc.channels,
        id,
        asynchronous: async_stream,
        dry_bypass,
        in_flight: AtomicU32::new(0),
        last_ticket: AtomicU32::new(0),
        convolution: Mutex::new(convolution),
        spare: Mutex::new(initial_spares),
        status: Box::new(Status {
            submitted: AtomicU32::new(0),
            completed: AtomicU32::new(0),
            reserved: 0,
            result: AtomicI32::new(S_OK),
        }),
    });
    // SAFETY: checked non-null.
    unsafe {
        status.write(&*new.status);
        stream.write(Box::into_raw(new));
    }
    S_OK
}

pub extern "system" fn XDspDeactivate(stream: *mut Stream) -> HRESULT {
    if stream.is_null() {
        return E_INVALIDARG;
    }
    // SAFETY: made by `XDspActivate`; wait for in-flight worker jobs before freeing.
    let in_flight = unsafe { &(*stream).in_flight };
    let since = std::time::Instant::now();
    while in_flight.load(Ordering::Acquire) != 0 {
        if since.elapsed() > std::time::Duration::from_secs(5) {
            tracing::warn!(
                "audio DSP: stream commands still running after 5 s; keeping stream alive"
            );
            return S_OK;
        }
        std::thread::yield_now();
    }
    // SAFETY: made by `XDspActivate`; deactivated once, no job in flight.
    let stream = unsafe { Box::from_raw(stream) };
    // SAFETY: the connection outlives its streams.
    let dsp = unsafe { &*stream.dsp };
    *dsp.active.lock().unwrap_or_else(|e| e.into_inner()) -= 1;
    S_OK
}

/// Processes one block and publishes completion: mono 1024-sample convolution
/// runs on dedicated E-core workers (`LARP_DSP_ASYNC`); unsupported modes write silence.
pub extern "system" fn XDspSubmitCommand(
    stream: *mut Stream,
    command: *const Command,
    ticket: *mut u32,
) -> HRESULT {
    if stream.is_null() || command.is_null() {
        return E_INVALIDARG;
    }
    // SAFETY: a stream from `XDspActivate`, the title's command; shared ref avoids
    // aliasing the atomic `Status` block polled concurrently by the title.
    let (stream, command) = unsafe { (&*stream, &*command) };
    let samples = (stream.frames * stream.channels) as usize;
    if stream.dry_bypass {
        if !command.output.is_null() {
            if !command.input.is_null() {
                // SAFETY: title provides one block; raw-pointer loop handles `input == output`.
                unsafe {
                    dry_passthrough_ptr(command.input, command.output, samples, command.gains);
                }
            } else {
                // SAFETY: the title's output buffer holds one block of the stream.
                unsafe { std::ptr::write_bytes(command.output, 0, samples) };
            }
        }
        let next = stream
            .last_ticket
            .fetch_add(1, Ordering::AcqRel)
            .wrapping_add(1);
        stream.status.submitted.store(next, Ordering::Release);
        stream.status.result.store(S_OK, Ordering::Relaxed);
        stream.status.completed.store(next, Ordering::Release);
        if !ticket.is_null() {
            // SAFETY: optional out parameter.
            unsafe { ticket.write(next) };
        }
        return S_OK;
    }
    let input = if !command.output.is_null() && !command.input.is_null() {
        // SAFETY: title provides one block; copy now because `input` may alias `output`.
        let raw_in = unsafe { std::slice::from_raw_parts(command.input, samples) };
        let mut block = stream
            .spare
            .lock()
            .unwrap_or_else(|e| e.into_inner())
            .pop()
            .unwrap_or_default();
        block.resize(samples, 0.0);
        block.copy_from_slice(raw_in);
        Some(block)
    } else {
        None
    };
    let next = stream
        .last_ticket
        .fetch_add(1, Ordering::AcqRel)
        .wrapping_add(1);
    stream.status.submitted.store(next, Ordering::Release);
    let job = Job {
        stream,
        input,
        gains: command.gains,
        output: command.output,
        ticket: next,
    };
    stream.in_flight.fetch_add(1, Ordering::AcqRel);
    if stream.asynchronous {
        let pool = workers();
        let sent = pool[stream.id as usize % pool.len()]
            .lock()
            .unwrap_or_else(|e| e.into_inner())
            .send(job);
        if let Err(std::sync::mpsc::SendError(job)) = sent {
            run(job);
        }
    } else {
        run(job);
    }
    if !ticket.is_null() {
        // SAFETY: optional out parameter.
        unsafe { ticket.write(next) };
    }
    S_OK
}

pub(crate) fn module() -> HleModule {
    HleModule {
        name: "dsp",
        dlls: &["chad.dll"],
        exports: vec![
            hle_export!(XDspConnectWithMaximumStreamLimit),
            hle_export!(XDspDisconnect),
            hle_export!(XDspActivate),
            hle_export!(XDspDeactivate),
            hle_export!(XDspSubmitCommand),
        ],
    }
}

#[cfg(test)]
pub(super) fn test_desc(kind: u32, frames: u32, channels: u32, ir: &[f32]) -> StreamDesc {
    StreamDesc {
        kind,
        options: 0,
        frames,
        channels,
        ir_floats: ir.len() as u32,
        ir: if ir.is_empty() {
            std::ptr::null()
        } else {
            ir.as_ptr()
        },
    }
}

#[cfg(test)]
mod tests {
    use super::fft::{FFT_SIZE, IFFT_SCALE};
    use super::*;

    #[test]
    fn reverb_switch_defaults_on_and_accepts_off_values() {
        assert!(reverb_enabled_value(None));
        assert!(reverb_enabled_value(Some("1")));
        assert!(reverb_enabled_value(Some("true")));
        assert!(!reverb_enabled_value(Some("0")));
        assert!(!reverb_enabled_value(Some("off")));
        assert!(!reverb_enabled_value(Some(" false ")));
        assert!(!reverb_enabled_value(Some("no")));
    }

    #[test]
    fn dry_bypass_preserves_input_and_gain_ramp() {
        let input = vec![1.0f32; BLOCK_SIZE];
        let mut output = vec![0.0f32; BLOCK_SIZE];
        // SAFETY: disjoint buffers of `BLOCK_SIZE` floats.
        unsafe {
            dry_passthrough_ptr(input.as_ptr(), output.as_mut_ptr(), BLOCK_SIZE, [0.25, 0.75]);
        }
        assert!((output[0] - 0.25).abs() < 1e-6);
        assert!((output[BLOCK_SIZE - 1] - (0.25 + 0.5 * 1023.0 / 1024.0)).abs() < 1e-6);
    }

    #[test]
    fn dry_bypass_in_place_input_equals_output_preserves_gain_ramp() {
        let mut buf: Vec<f32> = (0..BLOCK_SIZE).map(|i| (i as f32 + 1.0) * 0.5).collect();
        let orig = buf.clone();
        let ptr = buf.as_mut_ptr();
        // SAFETY: identical pointer for `BLOCK_SIZE` floats; raw-pointer loop is aliasing-safe.
        unsafe {
            dry_passthrough_ptr(ptr as *const f32, ptr, BLOCK_SIZE, [0.25, 0.75]);
        }
        for (i, (&actual, &before)) in buf.iter().zip(orig.iter()).enumerate() {
            let gain = 0.25 + 0.5 * (i as f32 / BLOCK_SIZE as f32);
            let expected = before * gain;
            assert!(
                (actual - expected).abs() < 1e-5,
                "in-place sample {i}: {actual} vs {expected}"
            );
        }
    }

    #[test]
    fn reverb_disabled_stream_runs_inline_in_place_without_async_pool() {
        let mut dsp_mem = vec![0u8; 0x1_0000];
        let mut dsp = std::ptr::null_mut();
        assert_eq!(
            XDspConnectWithMaximumStreamLimit(
                dsp_mem.as_mut_ptr().cast(),
                dsp_mem.len() as u32,
                1,
                4,
                2,
                &mut dsp,
            ),
            S_OK
        );

        let mut ir = vec![0.0f32; FFT_SIZE];
        ir[0] = 1.0;
        let desc = test_desc(CONVOLUTION, BLOCK_SIZE as u32, 1, &ir);
        let mut status_ptr = std::ptr::null();
        let mut stream = std::ptr::null_mut();
        assert_eq!(activate_inner(dsp, &desc, &mut status_ptr, &mut stream, false), S_OK);
        assert!(!stream.is_null());

        // SAFETY: `stream` is live until `XDspDeactivate`.
        unsafe {
            assert!(!(*stream).asynchronous);
            assert!((*stream).dry_bypass);
            assert!((*stream).convolution.lock().unwrap().is_none());
        }

        // Submit an in-place (`input == output`) command.
        let mut buf: Vec<f32> = (0..BLOCK_SIZE).map(|i| (i as f32) * 0.125 - 10.0).collect();
        let orig = buf.clone();
        let ptr = buf.as_mut_ptr();
        let cmd = Command {
            gains: [0.25, 0.75],
            input: ptr.cast_const(),
            output: ptr,
            reserved: 0,
        };
        let mut ticket = 0u32;
        assert_eq!(XDspSubmitCommand(stream, &cmd, &mut ticket), S_OK);
        assert_eq!(ticket, 1);

        // SAFETY: `status_ptr` points to the stream's live status block until deactivation.
        let status = unsafe { &*status_ptr };
        assert_eq!(
            (
                status.submitted.load(Ordering::Acquire),
                status.completed.load(Ordering::Acquire),
                status.result.load(Ordering::Acquire),
            ),
            (1, 1, S_OK)
        );
        for (i, (&actual, &before)) in buf.iter().zip(orig.iter()).enumerate() {
            let gain = 0.25 + 0.5 * (i as f32 / BLOCK_SIZE as f32);
            let expected = before * gain;
            assert!(
                (actual - expected).abs() < 1e-5,
                "bypass submit sample {i}: {actual} vs {expected}"
            );
        }

        assert_eq!(XDspDeactivate(stream), S_OK);
        assert_eq!(XDspDisconnect(dsp), S_OK);
    }

    #[test]
    fn unsupported_modes_output_silence_and_publish_completion() {
        let mut dsp_mem = vec![0u8; 0x1_0000];
        let mut dsp = std::ptr::null_mut();
        let hr = XDspConnectWithMaximumStreamLimit(
            dsp_mem.as_mut_ptr().cast(),
            dsp_mem.len() as u32,
            1,
            4,
            2,
            &mut dsp,
        );
        assert_eq!(hr, S_OK);
        assert!(!dsp.is_null());

        let dummy_ir = vec![1.0f32; FFT_SIZE];
        for (kind, frames, channels, ir) in [
            (CONVOLUTION, BLOCK_SIZE as u32, 2, &[][..]),
            (CONVOLUTION, 0x200, 1, dummy_ir.as_slice()),
            (2, BLOCK_SIZE as u32, 1, &[][..]),
        ] {
            let desc = test_desc(kind, frames, channels, ir);
            let mut status_ptr = std::ptr::null();
            let mut stream = std::ptr::null_mut();
            assert_eq!(XDspActivate(dsp, &desc, &mut status_ptr, &mut stream), S_OK);
            assert!(!status_ptr.is_null());
            assert!(!stream.is_null());

            let samples = (frames * channels) as usize;
            let input = vec![1.0f32; samples];
            let mut output = vec![1.0f32; samples + 16];
            let cmd = Command {
                gains: [1.0, 1.0],
                input: input.as_ptr(),
                output: output.as_mut_ptr(),
                reserved: 0,
            };
            let mut ticket = 0u32;
            assert_eq!(XDspSubmitCommand(stream, &cmd, &mut ticket), S_OK);
            assert_eq!(ticket, 1);
            assert!(output[..samples].iter().all(|&s| s == 0.0));
            assert!(output[samples..].iter().all(|&s| s == 1.0));

            // SAFETY: `status_ptr` points to the stream's live status block until deactivation.
            let status = unsafe { &*status_ptr };
            assert_eq!(status.submitted.load(Ordering::Acquire), 1);
            assert_eq!(status.completed.load(Ordering::Acquire), 1);
            assert_eq!(status.result.load(Ordering::Acquire), S_OK);

            assert_eq!(XDspDeactivate(stream), S_OK);
        }

        assert_eq!(XDspDisconnect(dsp), S_OK);
    }

    #[test]
    fn active_mono_convolution_runs_through_submit_command() {
        let mut dsp_mem = vec![0u8; 0x1_0000];
        let mut dsp = std::ptr::null_mut();
        assert_eq!(
            XDspConnectWithMaximumStreamLimit(
                dsp_mem.as_mut_ptr().cast(),
                dsp_mem.len() as u32,
                1,
                4,
                2,
                &mut dsp,
            ),
            S_OK
        );

        let mut ir = vec![0.0f32; FFT_SIZE];
        ir[2 * 4] = 1.0;
        let desc = test_desc(CONVOLUTION, BLOCK_SIZE as u32, 1, &ir);
        let mut status_ptr = std::ptr::null();
        let mut stream = std::ptr::null_mut();
        assert_eq!(XDspActivate(dsp, &desc, &mut status_ptr, &mut stream), S_OK);

        let mut input = vec![0.0f32; BLOCK_SIZE];
        input[0] = 1.0;
        let mut output = vec![0.0f32; BLOCK_SIZE];
        let cmd = Command {
            gains: [0.25, 0.75],
            input: input.as_ptr(),
            output: output.as_mut_ptr(),
            reserved: 0,
        };
        let mut ticket = 0u32;
        assert_eq!(XDspSubmitCommand(stream, &cmd, &mut ticket), S_OK);
        assert_eq!(ticket, 1);

        // SAFETY: `status_ptr` points to the stream's live status block until deactivation.
        let status = unsafe { &*status_ptr };
        assert_eq!(
            (
                status.submitted.load(Ordering::Acquire),
                status.completed.load(Ordering::Acquire),
                status.result.load(Ordering::Acquire),
            ),
            (1, 1, S_OK)
        );

        for (i, &sample) in output.iter().enumerate() {
            let n = (BLOCK_SIZE + i) as f32;
            let gain = 0.25 + 0.5 * (i as f32 / BLOCK_SIZE as f32);
            let expected = 2.0
                * (2.0 * std::f32::consts::PI * 4.0 * n / FFT_SIZE as f32).cos()
                * IFFT_SCALE
                * gain;
            assert!(
                (sample - expected).abs() < 1e-5,
                "sample {i}: {sample} vs {expected}"
            );
        }

        assert_eq!(XDspDeactivate(stream), S_OK);
        assert_eq!(XDspDisconnect(dsp), S_OK);
    }
}

/// Sizes and offsets matching GDK `xdspaudio.h`.
#[cfg(test)]
mod abi {
    use super::*;

    #[test]
    fn layouts_match_the_console() {
        assert_layout!(StreamDesc, 28, {
            kind: 0,
            options: 4,
            frames: 8,
            channels: 12,
            ir_floats: 16,
            ir: 20,
        });
        assert_layout!(Status, 16, {
            submitted: 0,
            completed: 4,
            reserved: 8,
            result: 12,
        });
        assert_layout!(Command, 32, {
            gains: 0,
            input: 8,
            output: 16,
            reserved: 24,
        });
    }
}
