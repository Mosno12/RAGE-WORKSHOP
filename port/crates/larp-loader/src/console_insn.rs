//! Instructions of the console's processor that the host's may lack, done in
//! software.
//!
//! The title was compiled for the console's processor (Zen 2) and uses some
//! of its instructions that other processors do not have: `clzero`, `rdpru`,
//! `monitorx` and `mwaitx`, SSE4a's `extrq` and `insertq`, and `rdpid` and
//! `clwb`, which older processors lack. On a host without one, the
//! instruction raises an illegal-instruction exception; [`emulate`], called
//! by the crate's vectored handler on the faulting thread, does its work on
//! the thread's context and steps over it. Everything else is left to the
//! caller (`ud2`, the title's own trap, among it).
//!
//! The handler runs very often: the title zeroes memory with a `clzero` loop
//! all through a frame, one exception per 64-byte line. So that loop is
//! recognised and done whole in one exception, and Windows is asked as little
//! as possible. Whether memory may be written is asked once per region and
//! remembered per thread ([`Regions`]): a `VirtualQuery` walks the pages of
//! the region it answers for and takes milliseconds in the title's large
//! heaps. Whether the page after the faulting instruction's may be read, once
//! per instruction address ([`Answers`]). Nothing on the path of every
//! exception allocates or blocks.
//!
//! The decoding, the bit-field arithmetic and the loop's arithmetic touch no
//! Windows interface; the rest is compiled for Windows only.

use iced_x86::{Code, Decoder, DecoderError, DecoderOptions, OpKind, Register};
#[cfg(windows)]
use std::sync::Mutex;
#[cfg(windows)]
use std::sync::atomic::{AtomicBool, AtomicU32, AtomicU64, AtomicUsize, Ordering::Relaxed};
#[cfg(windows)]
use windows_sys::Win32::System::Diagnostics::Debug::{CONTEXT, FlushInstructionCache, M128A};
#[cfg(windows)]
use windows_sys::Win32::System::Memory::{
    MEM_COMMIT, MEM_RESERVE, MEMORY_BASIC_INFORMATION, PAGE_EXECUTE_READ, PAGE_EXECUTE_READWRITE,
    PAGE_EXECUTE_WRITECOPY, PAGE_GUARD, PAGE_NOACCESS, PAGE_NOCACHE, PAGE_READONLY, PAGE_READWRITE,
    PAGE_WRITECOMBINE, PAGE_WRITECOPY, VirtualAlloc, VirtualProtect, VirtualQuery,
};
#[cfg(windows)]
use windows_sys::Win32::System::Performance::QueryPerformanceCounter;
#[cfg(windows)]
use windows_sys::Win32::System::Threading::{GetCurrentProcess, GetCurrentProcessorNumber};

/// The host's page size: the faulting instruction's page is readable, the
/// next one need not be.
const PAGE: u64 = 0x1000;
/// The line `clzero` zeroes.
const LINE: u64 = 64;
/// The bytes decoded at `Rip`: the zeroing loop's four instructions at their
/// longest (15 bytes each).
const WINDOW: usize = 64;
/// The most bytes one exception zeroes in a loop; the loop resumes with the
/// next exception.
const ZERO_BUDGET: u64 = 1 << 30;
/// The answers a remembered region gives before it is forgotten, so that a
/// region freed or protected meanwhile does not stay writable for long.
const REGION_USES: u32 = 4096;
/// The lengths a `clwb` with a memory operand can have.
const CLWB_LEN: std::ops::RangeInclusive<u64> = 4..=15;
/// The bytes left in the faulting instruction's page from which the caller
/// tells a `clwb` (it reads no further than the page).
const CALLER_READS: u64 = 15;
/// The emulated count from which every power of two is reported.
const REPORT_FROM: u64 = 1 << 16;

/// The arithmetic flags in RFLAGS.
const CF: u32 = 1 << 0;
const PF: u32 = 1 << 2;
const AF: u32 = 1 << 4;
const ZF: u32 = 1 << 6;
const SF: u32 = 1 << 7;
const OF: u32 = 1 << 11;
const ARITHMETIC: u32 = CF | PF | AF | ZF | SF | OF;

/// The instructions handled, by what they do.
#[derive(Debug, Clone, Copy, PartialEq, Eq)]
enum Op {
    /// `clzero`; with an address-size prefix the address is EAX.
    Clzero {
        addr32: bool,
    },
    /// The title's zeroing loop at `Rip`: `clzero` (64-bit address), `add rax,
    /// 40h`, `cmp rax, limit`, `jb` back to the `clzero`. `limit` is a general
    /// register's number.
    ZeroLoop {
        limit: usize,
    },
    Rdpru,
    /// `rdpid`, into the general register of this number.
    Rdpid {
        reg: usize,
    },
    Monitorx,
    Mwaitx,
    /// `clwb`. `plain`: encoded as the caller's own handling knows it (`66`,
    /// a REX prefix or none, `0F AE`).
    Clwb {
        plain: bool,
    },
    /// SSE4a `extrq` on XMM register `dst`.
    Extrq {
        dst: usize,
        field: Field,
    },
    /// SSE4a `insertq` of XMM register `src`'s low bits into `dst`.
    Insertq {
        dst: usize,
        src: usize,
        field: Field,
    },
    /// A patched instruction replaced by another thread after this one faulted
    /// on it (`clwb` short jump, `monitorx` 3-byte NOP, or `mwaitx` `pause; nop`):
    /// resume at the same address.
    Replaced,
    /// A 5-byte `jmp rel32` placed over a patched `clzero` loop, `mwaitx`
    /// sequence, or SSE4a instruction by another thread: resume at the same
    /// address if `target` lies inside our JIT stub pool.
    ReplacedStub {
        target: u64,
    },
}

/// Where an `extrq` or `insertq` takes its field's length and index from.
#[derive(Debug, Clone, Copy, PartialEq, Eq)]
enum Field {
    /// The two immediates, length first.
    Immediate { len: u8, index: u8 },
    /// The source register: its low quadword for `extrq`, its high one for
    /// `insertq` (see [`field_of`]).
    Register(usize),
}

impl Op {
    /// The name in the log, and the bit that says it was logged once.
    fn kind(self) -> (&'static str, u32) {
        match self {
            Op::Clzero { .. } => ("clzero", 1 << 0),
            Op::ZeroLoop { .. } => ("clzero loop", 1 << 1),
            Op::Rdpru => ("rdpru", 1 << 2),
            Op::Rdpid { .. } => ("rdpid", 1 << 3),
            Op::Monitorx => ("monitorx", 1 << 4),
            Op::Mwaitx => ("mwaitx", 1 << 5),
            Op::Clwb { .. } => ("clwb", 1 << 6),
            Op::Extrq { .. } => ("extrq", 1 << 7),
            Op::Insertq { .. } => ("insertq", 1 << 8),
            Op::Replaced | Op::ReplacedStub { .. } => ("replaced insn", 1 << 9),
        }
    }
}

/// What the bytes at an address are.
#[derive(Debug, Clone, Copy, PartialEq, Eq)]
struct Decoded {
    /// None: nothing of this module's.
    op: Option<Op>,
    /// The address after the instruction, or after the loop's `jb`.
    next: u64,
    /// The bytes ended before the answer was certain: the instruction at
    /// the address, or the loop that may follow a `clzero`, runs past them.
    short: bool,
}

/// What the bytes at `ip` are, decoded in 64-bit mode.
fn classify(bytes: &[u8], ip: u64) -> Decoded {
    let mut decoder = Decoder::with_ip(64, bytes, ip, DecoderOptions::NONE);
    let ins = decoder.decode();
    let short = decoder.last_error() == DecoderError::NoMoreBytes;
    let next = ins.next_ip();
    let xmm = |i: u32| xmm_number(ins.op_register(i));
    let op = match ins.code() {
        Code::Clzeroq => match zero_loop(&mut decoder, ip) {
            Tail::Loop { limit, end } => {
                return Decoded {
                    op: Some(Op::ZeroLoop { limit }),
                    next: end,
                    short: false,
                };
            }
            Tail::Not => Some(Op::Clzero { addr32: false }),
            Tail::Short => {
                return Decoded {
                    op: Some(Op::Clzero { addr32: false }),
                    next,
                    short: true,
                };
            }
        },
        Code::Clzerod => Some(Op::Clzero { addr32: true }),
        Code::Rdpru => Some(Op::Rdpru),
        Code::Rdpid_r64 => gpr_number(ins.op0_register()).map(|reg| Op::Rdpid { reg }),
        Code::Monitorxq | Code::Monitorxd => Some(Op::Monitorx),
        Code::Mwaitx => Some(Op::Mwaitx),
        Code::Clwb_m8 if ins.op0_kind() == OpKind::Memory => Some(Op::Clwb {
            plain: matches!(
                bytes,
                [0x66, 0x0f, 0xae, ..] | [0x66, 0x40..=0x4f, 0x0f, 0xae, ..]
            ),
        }),
        Code::Extrq_xmm_imm8_imm8 => xmm(0).map(|dst| Op::Extrq {
            dst,
            field: Field::Immediate {
                len: ins.immediate8(),
                index: ins.immediate8_2nd(),
            },
        }),
        Code::Extrq_xmm_xmm => match (xmm(0), xmm(1)) {
            (Some(dst), Some(src)) => Some(Op::Extrq {
                dst,
                field: Field::Register(src),
            }),
            _ => None,
        },
        Code::Insertq_xmm_xmm_imm8_imm8 => match (xmm(0), xmm(1)) {
            (Some(dst), Some(src)) => Some(Op::Insertq {
                dst,
                src,
                field: Field::Immediate {
                    len: ins.immediate8(),
                    index: ins.immediate8_2nd(),
                },
            }),
            _ => None,
        },
        Code::Insertq_xmm_xmm => match (xmm(0), xmm(1)) {
            (Some(dst), Some(src)) => Some(Op::Insertq {
                dst,
                src,
                field: Field::Register(src),
            }),
            _ => None,
        },
        Code::Jmp_rel8_64
            if ins.len() == 2 && CLWB_LEN.contains(&ins.near_branch_target().wrapping_sub(ip)) =>
        {
            Some(Op::Replaced)
        }
        Code::Jmp_rel32_64 if ins.len() == 5 => Some(Op::ReplacedStub {
            target: ins.near_branch_target(),
        }),
        Code::Nopd | Code::Nopw | Code::Nopq | Code::Nop_rm16 | Code::Nop_rm32 | Code::Nop_rm64
            if bytes.starts_with(&[0x0f, 0x1f, 0x00]) =>
        {
            Some(Op::Replaced)
        }
        Code::Pause if bytes.starts_with(&[0xf3, 0x90, 0x90]) => Some(Op::Replaced),
        _ => None,
    };
    Decoded { op, next, short }
}

/// What follows a `clzero`.
#[derive(Debug, Clone, Copy, PartialEq, Eq)]
enum Tail {
    /// The zeroing loop, with its limit register's number and the address
    /// after its `jb`.
    Loop {
        limit: usize,
        end: u64,
    },
    Not,
    /// The bytes end before the loop could be told from other code.
    Short,
}

/// Whether the instructions after the `clzero` at `at` (the decoder is past
/// it) are the rest of the zeroing loop.
fn zero_loop(decoder: &mut Decoder<'_>, at: u64) -> Tail {
    // Each step decodes one instruction and checks it; the bytes running out
    // at any step leave the answer open.
    let mut next = || {
        let ins = decoder.decode();
        (decoder.last_error() != DecoderError::NoMoreBytes).then_some(ins)
    };
    let Some(add) = next() else {
        return Tail::Short;
    };
    let adds = matches!(
        add.code(),
        Code::Add_rm64_imm8 | Code::Add_rm64_imm32 | Code::Add_RAX_imm32
    ) && add.op0_kind() == OpKind::Register
        && add.op0_register() == Register::RAX
        && add.try_immediate(1).is_ok_and(|v| v == LINE);
    if !adds {
        return Tail::Not;
    }
    let Some(cmp) = next() else {
        return Tail::Short;
    };
    let limit = match cmp.code() {
        Code::Cmp_rm64_r64 | Code::Cmp_r64_rm64
            if cmp.op0_kind() == OpKind::Register
                && cmp.op1_kind() == OpKind::Register
                && cmp.op0_register() == Register::RAX
                && cmp.op1_register() != Register::RAX =>
        {
            gpr_number(cmp.op1_register())
        }
        _ => None,
    };
    let Some(limit) = limit else { return Tail::Not };
    let Some(jb) = next() else { return Tail::Short };
    if matches!(jb.code(), Code::Jb_rel8_64 | Code::Jb_rel32_64) && jb.near_branch_target() == at {
        Tail::Loop {
            limit,
            end: jb.next_ip(),
        }
    } else {
        Tail::Not
    }
}

/// A 64-bit general register's number in the encoding (RAX 0 to R15 15).
fn gpr_number(reg: Register) -> Option<usize> {
    reg.is_gpr64().then(|| reg.number())
}

/// An XMM register's number, for the 16 a context holds.
fn xmm_number(reg: Register) -> Option<usize> {
    (reg.is_xmm() && reg.number() < 16).then(|| reg.number())
}

/// The mask of a field of this length (six bits; 0 means 64).
fn field_mask(len: u8) -> u64 {
    match len & 63 {
        0 => u64::MAX,
        n => (1 << n) - 1,
    }
}

/// `extrq`: the field of `value` at `index`, moved down to bit 0 and
/// zero-extended. A field that runs past bit 63 gives the bits up to 63.
fn extrq(value: u64, len: u8, index: u8) -> u64 {
    (value >> (index & 63)) & field_mask(len)
}

/// `insertq`: `dst` with its field at `index` replaced by the low bits of
/// `src`. The bits of a field that would run past bit 63 are dropped.
fn insertq(dst: u64, src: u64, len: u8, index: u8) -> u64 {
    let mask = field_mask(len);
    let at = index & 63;
    (dst & !(mask << at)) | ((src & mask) << at)
}

/// A field's length and index as a register holds them: bits 5:0 and 13:8
/// of the quadword (`extrq`'s source's low one, `insertq`'s source's high
/// one).
fn field_of(control: u64) -> (u8, u8) {
    ((control & 63) as u8, ((control >> 8) & 63) as u8)
}

/// The arithmetic flags of `cmp a, b` (of `a - b`).
fn cmp_flags(a: u64, b: u64) -> u32 {
    let r = a.wrapping_sub(b);
    let mut flags = 0;
    if a < b {
        flags |= CF;
    }
    if (r as u8).count_ones().is_multiple_of(2) {
        flags |= PF;
    }
    if (a ^ b ^ r) & 0x10 != 0 {
        flags |= AF;
    }
    if r == 0 {
        flags |= ZF;
    }
    if r >> 63 != 0 {
        flags |= SF;
    }
    if ((a ^ b) & (a ^ r)) >> 63 != 0 {
        flags |= OF;
    }
    flags
}

/// A stretch of the zeroing loop's iterations.
#[derive(Debug, Clone, Copy, PartialEq, Eq)]
struct Run {
    /// Iterations run, 1 or more.
    iterations: u64,
    /// RAX after them.
    rax: u64,
    /// The arithmetic flags of the last one's `cmp`.
    flags: u32,
    /// That `cmp` found RAX below the limit: the loop goes on.
    more: bool,
}

/// The loop's next iterations from `rax`, `max` (1 or more) at most, as the
/// processor runs them: iteration k zeroes the line of `rax + 64k`, then
/// compares `rax + 64(k + 1)` with `limit`, going on while it is below. The
/// lines zeroed are the `iterations` lines from `rax`'s.
fn zero_loop_run(rax: u64, limit: u64, max: u64) -> Run {
    let start = u128::from(rax);
    let line = u128::from(LINE);
    // The iteration whose `cmp` first finds RAX not below, counted without
    // wrapping. RAX cannot wrap before it (a wrap passes every limit), only
    // at it: then the wrapped value is compared, as the processor does, and
    // the loop may go on from there.
    let until_end = (u128::from(limit).saturating_sub(start))
        .div_ceil(line)
        .max(1);
    let iterations = until_end.min(u128::from(max.max(1)));
    let after = (start + line * iterations) as u64;
    Run {
        iterations: iterations as u64,
        rax: after,
        flags: cmp_flags(after, limit),
        more: after < limit,
    }
}

/// Writable regions Windows named, remembered by a thread.
#[derive(Debug, Clone, Copy)]
struct Regions {
    /// Start, end, answers left (0: the slot is empty).
    slots: [(u64, u64, u32); 8],
    /// The slot the next region takes.
    next: usize,
}

impl Regions {
    const EMPTY: Regions = Regions {
        slots: [(0, 0, 0); 8],
        next: 0,
    };

    /// The end of a remembered region that holds `at`; each answer is one of
    /// the region's [`REGION_USES`].
    fn find(&mut self, at: u64) -> Option<u64> {
        let slot = self
            .slots
            .iter_mut()
            .find(|(start, end, uses)| *uses > 0 && *start <= at && at < *end)?;
        slot.2 -= 1;
        Some(slot.1)
    }

    fn remember(&mut self, start: u64, end: u64) {
        let i = self
            .slots
            .iter()
            .position(|s| s.2 == 0)
            .unwrap_or(self.next % self.slots.len());
        if let Some(slot) = self.slots.get_mut(i) {
            *slot = (start, end, REGION_USES);
        }
        self.next = (i + 1) % self.slots.len();
    }
}

/// Answers Windows gave a thread about the page after an instruction's: the
/// instruction's address, and whether that page is readable.
#[derive(Debug, Clone, Copy)]
struct Answers {
    slots: [Option<(u64, bool)>; 8],
    next: usize,
}

impl Answers {
    const EMPTY: Answers = Answers {
        slots: [None; 8],
        next: 0,
    };

    fn get(&self, at: u64) -> Option<bool> {
        self.slots
            .iter()
            .flatten()
            .find(|(a, _)| *a == at)
            .map(|(_, readable)| *readable)
    }

    fn put(&mut self, at: u64, readable: bool) {
        let i = self.next % self.slots.len();
        if let Some(slot) = self.slots.get_mut(i) {
            *slot = Some((at, readable));
        }
        self.next = (i + 1) % self.slots.len();
    }
}

/// Per-thread direct-mapped cache of decoded instructions keyed on `(rip, bytes[0..16])`
/// so repeated faults at unpatched sites skip `iced-x86` decoding while automatically
/// invalidating if another thread patches the bytes at `rip`.
#[derive(Debug, Clone, Copy)]
struct DecodeSlot {
    rip: u64,
    head: u64,
    tail: u64,
    decoded: Decoded,
}

impl DecodeSlot {
    const EMPTY: DecodeSlot = DecodeSlot {
        rip: 0,
        head: 0,
        tail: 0,
        decoded: Decoded {
            op: None,
            next: 0,
            short: false,
        },
    };
}

#[derive(Debug, Clone, Copy)]
struct DecodeCache {
    slots: [DecodeSlot; 16],
}

impl DecodeCache {
    const EMPTY: DecodeCache = DecodeCache {
        slots: [DecodeSlot::EMPTY; 16],
    };

    #[inline]
    fn slot_index(rip: u64) -> usize {
        ((rip as usize) ^ ((rip as usize) >> 5)) & 15
    }

    #[inline]
    fn get(&self, rip: u64, head: u64, tail: u64) -> Option<Decoded> {
        let s = self.slots[Self::slot_index(rip)];
        (s.rip == rip && rip != 0 && s.head == head && s.tail == tail).then_some(s.decoded)
    }

    #[inline]
    fn put(&mut self, rip: u64, head: u64, tail: u64, decoded: Decoded) {
        if rip != 0 && !decoded.short && decoded.next.saturating_sub(rip) <= 16 {
            self.slots[Self::slot_index(rip)] = DecodeSlot {
                rip,
                head,
                tail,
                decoded,
            };
        }
    }
}

/// Whether `LARP_<name>` is enabled (default ON; `0` or `off` disables).
#[cfg(windows)]
fn env_on(name: &str) -> bool {
    std::env::var(name)
        .ok()
        .is_none_or(|v| !matches!(v.trim().to_ascii_lowercase().as_str(), "0" | "off" | "false"))
}

/// Whether writable-region and decode caches are active. On by default;
/// `LARP_CLZERO_ASK=1` disables region caching.
#[cfg(windows)]
fn remembers() -> bool {
    static ON: std::sync::OnceLock<bool> = std::sync::OnceLock::new();
    *ON.get_or_init(|| std::env::var_os("LARP_CLZERO_ASK").is_none_or(|v| v != "1"))
}

/// Whether `clzero` loops are JIT-patched to plain-store stubs on first fault.
/// On by default; `LARP_PATCH_CLZERO=0` disables.
#[cfg(windows)]
fn patches_clzero() -> bool {
    static ON: std::sync::OnceLock<bool> = std::sync::OnceLock::new();
    *ON.get_or_init(|| env_on("LARP_PATCH_CLZERO"))
}

/// Whether `monitorx` and `mwaitx` are JIT-patched on first fault.
/// On by default; `LARP_PATCH_WAITS=0` disables.
#[cfg(windows)]
fn patches_waits() -> bool {
    static ON: std::sync::OnceLock<bool> = std::sync::OnceLock::new();
    *ON.get_or_init(|| env_on("LARP_PATCH_WAITS"))
}

/// Whether `mov ecx, imm32; xor eax, eax; mwaitx` is JIT-patched to a `tpause`
/// stub when the host CPU supports WAITPKG (`CPUID.7.0:ECX[5]`).
/// On by default on WAITPKG CPUs; `LARP_WAIT_TPAUSE=0` keeps `pause; nop`.
#[cfg(windows)]
fn tpause_waits() -> bool {
    static ON: std::sync::OnceLock<bool> = std::sync::OnceLock::new();
    *ON.get_or_init(|| {
        #[cfg(target_arch = "x86_64")]
        let waitpkg = std::arch::x86_64::__cpuid_count(7, 0).ecx & (1 << 5) != 0;
        #[cfg(not(target_arch = "x86_64"))]
        let waitpkg = false;
        waitpkg && env_on("LARP_WAIT_TPAUSE")
    })
}

/// Whether immediate-form SSE4a `extrq`/`insertq` are JIT-patched to SSE2 stubs
/// on first fault. On by default; `LARP_PATCH_SSE4A=0` disables.
#[cfg(windows)]
fn patches_sse4a() -> bool {
    static ON: std::sync::OnceLock<bool> = std::sync::OnceLock::new();
    *ON.get_or_init(|| env_on("LARP_PATCH_SSE4A"))
}

/// Maximum `tpause` wait in TSC cycles (~10 us at 3-4 GHz).
const TPAUSE_MOST: u32 = 32 << 10;

/// Size of each RWX stub region reserved within `jmp rel32` reach of faulting code.
const STUBS_LEN: usize = 64 << 10;

/// `jmp rel32` at `at` to `to`, if within signed 32-bit displacement reach.
fn jump(at: usize, to: usize) -> Option<[u8; 5]> {
    let rel = i32::try_from(to as i64 - (at as i64 + 5)).ok()?;
    let [a, b, c, d] = rel.to_le_bytes();
    Some([0xe9, a, b, c, d])
}

/// The aligned 16 bytes `word` around address `at` with the bytes at `at` replaced;
/// `None` if they cross the 16-byte boundary.
#[cfg(test)]
fn with_patch(word: u128, at: usize, patch: &[u8]) -> Option<u128> {
    let offset = at & 15;
    if offset + patch.len() > 16 {
        return None;
    }
    let mut bytes = word.to_le_bytes();
    bytes[offset..offset + patch.len()].copy_from_slice(patch);
    Some(u128::from_le_bytes(bytes))
}

/// Plain-store JIT stub for a canonical 12-byte `clzero` loop at `at`:
/// `clzero; add rax, 0x40; cmp rax, reg; jb -12`.
/// Supports both `0x39` (`CMP r/m64, r64`) and `0x3B` (`CMP r64, r/m64`) encodings
/// with `reg != rax`. Preserves all registers (including `rcx`) and flags.
fn clzero_stub(at: usize, stub: usize, cmp: [u8; 3]) -> Option<Vec<u8>> {
    let valid_39 = matches!(cmp[0], 0x48 | 0x4c)
        && cmp[1] == 0x39
        && (cmp[2] & 0xc7) == 0xc0
        && !(cmp[0] == 0x48 && cmp[2] == 0xc0);
    let valid_3b = matches!(cmp[0], 0x48 | 0x49)
        && cmp[1] == 0x3b
        && (cmp[2] & 0xf8) == 0xc0
        && !(cmp[0] == 0x48 && cmp[2] == 0xc0);
    if !valid_39 && !valid_3b {
        return None;
    }
    let mut code = vec![
        0x51, // push rcx
        0x48, 0x89, 0xc1, // mov rcx, rax
        0x48, 0x83, 0xe1, 0xc0, // and rcx, -64
    ];
    for k in 0..8u8 {
        code.extend([0x48, 0xc7, 0x41, k * 8, 0, 0, 0, 0]); // mov qword [rcx + 8k], 0
    }
    code.push(0x59); // pop rcx
    code.extend([0x48, 0x83, 0xc0, 0x40]); // add rax, 0x40
    code.extend(cmp);
    let back = -(code.len() as i64 + 2);
    code.extend([0x72, i8::try_from(back).ok()? as u8]); // jb start
    let end = stub + code.len();
    code.extend(jump(end, at + 12)?);
    Some(code)
}

/// `tpause` JIT stub replacing `mov ecx, imm32; xor eax, eax; mwaitx` ending at `back`.
/// Uses C0.1 (`ecx = 1`) bounded to `min(ebx, TPAUSE_MOST)` when `imm & 2 != 0`, then
/// restores `edx`, `ecx = imm`, `eax = 0` and jumps to `back`.
fn tpause_stub(back: usize, imm: u32, stub: usize) -> Option<Vec<u8>> {
    let most = TPAUSE_MOST.to_le_bytes();
    let mut code = vec![0x52, 0x0f, 0x31]; // push rdx; rdtsc
    if imm & 2 != 0 {
        code.extend([0x89, 0xd9, 0x81, 0xf9]); // mov ecx, ebx; cmp ecx, most
        code.extend(most);
        code.extend([0x76, 0x05]); // jbe past mov ecx, most
    }
    code.push(0xb9); // mov ecx, most
    code.extend(most);
    code.extend([0x01, 0xc8, 0x83, 0xd2, 0x00]); // add eax, ecx; adc edx, 0
    code.extend([0xb9, 1, 0, 0, 0]); // mov ecx, 1 (C0.1)
    code.extend([0x66, 0x0f, 0xae, 0xf1]); // tpause ecx
    code.push(0x5a); // pop rdx
    code.push(0xb9); // mov ecx, imm
    code.extend(imm.to_le_bytes());
    code.extend([0x31, 0xc0]); // xor eax, eax
    code.extend(jump(stub + code.len(), back)?);
    Some(code)
}

/// `op xmm(reg), xmm(rm)` with legacy `prefix`.
fn xmm_rr(prefix: u8, op: &[u8], reg: u8, rm: u8) -> Vec<u8> {
    let rex = 0x40 | ((reg >> 3) & 1) << 2 | ((rm >> 3) & 1);
    let mut code = vec![prefix];
    if rex != 0x40 {
        code.push(rex);
    }
    code.push(0x0f);
    code.extend(op);
    code.push(0xc0 | ((reg & 7) << 3) | (rm & 7));
    code
}

/// `op xmm(reg), [rsp]` with legacy `prefix`.
fn xmm_rsp(prefix: u8, op: u8, reg: u8) -> Vec<u8> {
    let mut code = vec![prefix];
    if reg >= 8 {
        code.push(0x44);
    }
    code.extend([0x0f, op, 0x04 | ((reg & 7) << 3), 0x24]);
    code
}

/// SSE2 JIT stub for immediate-form SSE4a `extrq`/`insertq` at `at` of length `len`.
/// Matches the software emulation exactly (low qword computed, high qword zeroed, all
/// other XMM registers and flags preserved).
fn sse4a_stub(at: usize, len: usize, op: Op, stub: usize) -> Option<Vec<u8>> {
    let mut fix = Vec::new();
    let mut code = Vec::new();
    let pand_const = |code: &mut Vec<u8>, fix: &mut Vec<(usize, usize)>, reg: u8, k: usize| {
        code.push(0x66);
        if reg >= 8 {
            code.push(0x44);
        }
        code.extend([0x0f, 0xdb, 0x05 | ((reg & 7) << 3), 0, 0, 0, 0]);
        fix.push((code.len(), k));
    };
    let consts: Vec<u64> = match op {
        Op::Extrq {
            dst,
            field: Field::Immediate { len: l, index: idx },
        } => {
            let dst = u8::try_from(dst).ok()?;
            let mut shift = xmm_rr(0x66, &[0x73], 2, dst); // psrlq dst, idx
            shift.push(idx & 63);
            code.extend(shift);
            pand_const(&mut code, &mut fix, dst, 0);
            vec![field_mask(l)]
        }
        Op::Insertq {
            dst,
            src,
            field: Field::Immediate { len: l, index: idx },
        } => {
            let dst = u8::try_from(dst).ok()?;
            let src = u8::try_from(src).ok()?;
            let idx = idx & 63;
            let mask = field_mask(l);
            let field = mask << idx;
            let t = (0..16u8).find(|&r| r != dst && r != src)?;
            code.extend([0x48, 0x8d, 0x64, 0x24, 0xf0]); // lea rsp, [rsp - 16]
            code.extend(xmm_rsp(0xf3, 0x7f, t)); // movdqu [rsp], t
            code.extend(xmm_rr(0x66, &[0x6f], t, src)); // movdqa t, src
            pand_const(&mut code, &mut fix, t, 0);
            let mut shift = xmm_rr(0x66, &[0x73], 6, t); // psllq t, idx
            shift.push(idx);
            code.extend(shift);
            pand_const(&mut code, &mut fix, dst, 1);
            code.extend(xmm_rr(0x66, &[0xeb], dst, t)); // por dst, t
            code.extend(xmm_rsp(0xf3, 0x6f, t)); // movdqu t, [rsp]
            code.extend([0x48, 0x8d, 0x64, 0x24, 0x10]); // lea rsp, [rsp + 16]
            vec![mask, !field]
        }
        _ => return None,
    };
    code.extend(jump(stub + code.len(), at + len)?);
    code.resize(code.len().next_multiple_of(16), 0xcc);
    let base = code.len();
    for c in &consts {
        code.extend(c.to_le_bytes());
        code.extend(0u64.to_le_bytes());
    }
    for (end, k) in fix {
        let rel = i32::try_from(base + 16 * k - end).ok()?;
        code[end - 4..end].copy_from_slice(&rel.to_le_bytes());
    }
    Some(code)
}

#[cfg(windows)]
thread_local! {
    static REGIONS: std::cell::Cell<Regions> = const { std::cell::Cell::new(Regions::EMPTY) };
    static ANSWERS: std::cell::Cell<Answers> = const { std::cell::Cell::new(Answers::EMPTY) };
    static DECODED: std::cell::Cell<DecodeCache> = const { std::cell::Cell::new(DecodeCache::EMPTY) };
}

/// Maximum distinct `monitorx`/`mwaitx` wait sites tracked in [`WAIT_SITES`].
const SITES: usize = 64;

/// Lock-free record of wait sites tried by [`patch_wait`]: each non-zero entry
/// holds a site address and whether it was patched (`true`) or refused (`false`).
/// Written only while [`REPLACING`] is held; read lock-free by any faulting thread.
#[cfg(windows)]
struct Sites {
    addrs: [AtomicU64; SITES],
    patched: [AtomicBool; SITES],
}

#[cfg(windows)]
impl Sites {
    const fn new() -> Self {
        Self {
            addrs: [const { AtomicU64::new(0) }; SITES],
            patched: [const { AtomicBool::new(false) }; SITES],
        }
    }

    fn find(&self, at: u64) -> Option<bool> {
        use std::sync::atomic::Ordering::Acquire;
        if at == 0 {
            return None;
        }
        for i in 0..SITES {
            let entry = self.addrs[i].load(Acquire);
            if entry == 0 {
                return None;
            }
            if entry == at {
                return Some(self.patched[i].load(Relaxed));
            }
        }
        None
    }

    fn full(&self) -> bool {
        self.addrs[SITES - 1].load(std::sync::atomic::Ordering::Acquire) != 0
    }

    fn put(&self, at: u64, patched: bool) {
        use std::sync::atomic::Ordering::{Acquire, Release};
        if at == 0 {
            return;
        }
        for i in 0..SITES {
            let entry = self.addrs[i].load(Acquire);
            if entry == at {
                return;
            }
            if entry == 0 {
                self.patched[i].store(patched, Relaxed);
                self.addrs[i].store(at, Release);
                return;
            }
        }
    }
}

/// Wait sites tried (`patch_wait`).
#[cfg(windows)]
static WAIT_SITES: Sites = Sites::new();
/// Wait sites patched, refused, and skipped because [`WAIT_SITES`] was full (diagnostics).
#[cfg(windows)]
static SITES_PATCHED: AtomicU64 = AtomicU64::new(0);
#[cfg(windows)]
static SITES_REFUSED: AtomicU64 = AtomicU64::new(0);
#[cfg(windows)]
static SITES_FULL: AtomicU64 = AtomicU64::new(0);

/// Decides, once before any title code runs, whether `monitorx` and `mwaitx`
/// are patched where they fault (`LARP_PATCH_WAITS`, default ON).
#[cfg(windows)]
pub(crate) fn configure() {
    let on = patches_waits();
    tracing::debug!(
        patch_waits = on,
        tpause = tpause_waits(),
        "console instructions: wait patching configured"
    );
}

#[cfg(not(windows))]
pub(crate) fn configure() {}

/// Whether `[at, at + len)` lies in a mapped title code section.
/// `None` when the image list lock is busy (try again later).
#[cfg(windows)]
fn check_title_code(at: usize, len: u32) -> Option<bool> {
    #[cfg(test)]
    {
        let _ = (at, len);
        Some(true)
    }
    #[cfg(not(test))]
    {
        crate::threads::in_title_code(at, len)
    }
}

/// Exceptions handled (diagnostics).
#[cfg(windows)]
static EMULATED: AtomicU64 = AtomicU64::new(0);
/// Questions to Windows about memory (diagnostics).
#[cfg(windows)]
static QUERIES: AtomicU64 = AtomicU64::new(0);
/// Bytes the zeroing loops zeroed (diagnostics).
#[cfg(windows)]
static ZEROED: AtomicU64 = AtomicU64::new(0);
/// Console-only instruction sites JIT-patched in place (diagnostics).
#[cfg(windows)]
static PATCHED: AtomicU64 = AtomicU64::new(0);
/// The kinds of [`Op`] logged once, by [`Op::kind`]'s bits.
#[cfg(windows)]
static LOGGED: AtomicU32 = AtomicU32::new(0);
/// Non-blocking guard serializing code-page `VirtualProtect` + atomic patching
/// inside the VEH handler so two threads never race on restoring protection and
/// a faulting thread never blocks on a mutex.
#[cfg(windows)]
static REPLACING: AtomicBool = AtomicBool::new(false);
/// Reserved RWX stub regions `(base, used)` within `jmp rel32` reach of patched sites.
#[cfg(windows)]
static STUBS: Mutex<Vec<(usize, usize)>> = Mutex::new(Vec::new());
/// Lock-free mirror of `(base, end)` for every allocated stub region so
/// [`in_stubs`] inside the VEH handler never contends on [`STUBS`].
#[cfg(windows)]
static STUB_RANGES: [(AtomicUsize, AtomicUsize); 32] =
    [const { (AtomicUsize::new(0), AtomicUsize::new(0)) }; 32];

#[cfg(windows)]
fn publish_stub_range(index: usize, base: usize, end: usize) {
    use std::sync::atomic::Ordering::Release;
    if let Some((b, e)) = STUB_RANGES.get(index) {
        b.store(base, Relaxed);
        e.store(end, Release);
    }
}

/// Whether `target` lies inside one of our allocated JIT stub regions.
#[cfg(windows)]
fn in_stubs(target: usize) -> bool {
    use std::sync::atomic::Ordering::Acquire;
    for (b, e) in &STUB_RANGES {
        let end = e.load(Acquire);
        if end == 0 {
            break;
        }
        let base = b.load(Relaxed);
        if target >= base && target < end {
            return true;
        }
    }
    if let Ok(stubs) = STUBS.try_lock() {
        return stubs
            .iter()
            .any(|&(base, used)| target >= base && target < base + used);
    }
    false
}

/// Reserves a 64 KiB RWX region within `jmp rel32` reach of `at`.
#[cfg(windows)]
fn near(at: usize) -> Option<usize> {
    let at = at & !0xffff;
    (0x10_0000..0x7000_0000)
        .step_by(0x10_0000)
        .flat_map(|d| [at.checked_sub(d), at.checked_add(d)])
        .flatten()
        .find_map(|place| {
            // SAFETY: reserves free memory at the hint address or returns null.
            let got = unsafe {
                VirtualAlloc(
                    place as *const _,
                    STUBS_LEN,
                    MEM_COMMIT | MEM_RESERVE,
                    PAGE_EXECUTE_READWRITE,
                )
            } as usize;
            (got != 0).then_some(got)
        })
}

/// Allocates and writes a stub generated by `body` into a `STUBS` region within
/// `jmp rel32` reach of `at`. Performs `VirtualAlloc` outside the `STUBS` lock
/// so concurrent threads never contend during region reservation.
#[cfg(windows)]
fn put_stub(at: usize, body: impl FnOnce(usize) -> Option<Vec<u8>>) -> Option<usize> {
    let reach = |place: usize| jump(at, place).is_some() && jump(at, place + STUBS_LEN).is_some();
    let lock_stubs = || {
        #[cfg(test)]
        {
            Some(STUBS.lock().unwrap_or_else(|e| e.into_inner()))
        }
        #[cfg(not(test))]
        {
            STUBS.try_lock().ok()
        }
    };
    {
        let mut stubs = lock_stubs()?;
        if let Some(i) = stubs
            .iter()
            .position(|&(place, used)| reach(place) && used + 256 <= STUBS_LEN)
        {
            let (place, used) = &mut stubs[i];
            let stub = *place + *used;
            let body = body(stub)?;
            if *used + body.len() > STUBS_LEN {
                return None;
            }
            // SAFETY: inside our RWX stub region, not yet reachable by any jump.
            unsafe { std::ptr::copy_nonoverlapping(body.as_ptr(), stub as *mut u8, body.len()) };
            *used += body.len().next_multiple_of(16);
            publish_stub_range(i, *place, *place + *used);
            return Some(stub);
        }
    }
    let new_place = near(at)?;
    let mut stubs = lock_stubs()?;
    stubs.push((new_place, 0));
    let room = stubs.len() - 1;
    let (place, used) = &mut stubs[room];
    let stub = *place + *used;
    let body = body(stub)?;
    if *used + body.len() > STUBS_LEN {
        return None;
    }
    // SAFETY: inside our RWX stub region, not yet reachable by any jump.
    unsafe { std::ptr::copy_nonoverlapping(body.as_ptr(), stub as *mut u8, body.len()) };
    *used += body.len().next_multiple_of(16);
    publish_stub_range(room, *place, *place + *used);
    Some(stub)
}

/// Acquires [`REPLACING`]: non-blocking in production VEH handlers, spinning
/// with yield in unit tests where parallel test cases invoke `emulate` once.
#[cfg(windows)]
fn acquire_replacing() -> bool {
    #[cfg(test)]
    {
        while REPLACING.swap(true, std::sync::atomic::Ordering::Acquire) {
            std::thread::yield_now();
        }
        true
    }
    #[cfg(not(test))]
    {
        !REPLACING.swap(true, std::sync::atomic::Ordering::Acquire)
    }
}

/// Atomically replaces `N` bytes at `at` (which must equal `was`) with `new`
/// using an aligned 8-byte CAS (`AtomicU64`) or 16-byte CAS (`cmpxchg16b`).
/// Caller must hold [`REPLACING`].
///
/// # Safety
/// `at` points to mapped code and `new` is semantically equivalent to `was`.
#[cfg(windows)]
unsafe fn patch_locked<const N: usize>(
    at: usize,
    was: [u8; N],
    new: [u8; N],
) -> Result<(), &'static str> {
    #[cfg(target_arch = "x86_64")]
    {
        use std::sync::atomic::Ordering::SeqCst;
        let fits8 = (at & 7) + N <= 8;
        let fits16 = (at & 15) + N <= 16;
        if !fits16 {
            return Err("crosses a 16-byte boundary");
        }
        if !fits8 && !std::is_x86_feature_detected!("cmpxchg16b") {
            return Err("no 16-byte compare-exchange");
        }
        let width = if fits8 { 8usize } else { 16usize };
        let word = (at & !(width - 1)) as *mut u8;
        let offset = at - (word as usize);
        let here = offset..offset + N;
        let mut old = 0u32;
        // SAFETY: aligned 8- or 16-byte block inside one mapped code page, temporarily RWX.
        unsafe {
            if VirtualProtect(word.cast(), width, PAGE_EXECUTE_READWRITE, &mut old) == 0 {
                return Err("its protection cannot be changed");
            }
            let swap = |now: u128, next: u128| -> u128 {
                if width == 8 {
                    let cell = AtomicU64::from_ptr(word.cast());
                    let found = cell.compare_exchange(now as u64, next as u64, SeqCst, SeqCst);
                    u128::from(found.unwrap_or_else(|found| found))
                } else {
                    std::arch::x86_64::cmpxchg16b(word.cast(), now, next, SeqCst, SeqCst)
                }
            };
            let mut now = swap(0, 0);
            let mut done = Err("its bytes kept changing");
            for _ in 0..4 {
                let bytes = &now.to_le_bytes()[here.clone()];
                if bytes == new {
                    done = Ok(());
                    break;
                }
                if bytes != was {
                    done = Err("its bytes did not match");
                    break;
                }
                let mut next_bytes = now.to_le_bytes();
                next_bytes[here.clone()].copy_from_slice(&new);
                let next_word = u128::from_le_bytes(next_bytes);
                let there = swap(now, next_word);
                if there == now {
                    done = Ok(());
                    break;
                }
                now = there;
            }
            let _ = VirtualProtect(word.cast(), width, old, &mut old);
            let _ = FlushInstructionCache(GetCurrentProcess(), word.cast(), width);
            done
        }
    }
    #[cfg(not(target_arch = "x86_64"))]
    {
        let _ = (at, was, new);
        Err("unsupported architecture")
    }
}

/// Non-blocking wrapper around [`patch_locked`] acquiring [`REPLACING`].
///
/// # Safety
/// `at` points to mapped code and `new` is semantically equivalent to `was`.
#[cfg(windows)]
unsafe fn patch<const N: usize>(at: usize, was: [u8; N], new: [u8; N]) -> bool {
    if !acquire_replacing() {
        return false;
    }
    // SAFETY: forwarded from caller; `REPLACING` is held.
    let ok = unsafe { patch_locked(at, was, new) }.is_ok();
    REPLACING.store(false, std::sync::atomic::Ordering::Release);
    ok
}

/// Checks whether `[va, va + bytes)` is committed and readable (no `PAGE_NOACCESS` or
/// `PAGE_GUARD`).
#[cfg(windows)]
fn readable_range(va: usize, bytes: usize) -> bool {
    let Some(info) = query(va as u64) else {
        return false;
    };
    info.State == MEM_COMMIT
        && info.Protect & (PAGE_NOACCESS | PAGE_GUARD) == 0
        && (info.BaseAddress as usize).saturating_add(info.RegionSize) >= va.saturating_add(bytes)
}

/// JIT-patches a canonical 12-byte `clzero` loop at `at` to jump to a plain-store stub.
///
/// # Safety
/// `at` points to mapped title code whose 12 bytes are `code`.
#[cfg(windows)]
unsafe fn patch_clzero(at: usize, code: &[u8]) -> bool {
    let &[a, b, c, d, e, _, _, x, y, z, 0x72, 0xf4] = code else {
        return false;
    };
    let cmp = [x, y, z];
    if (at & 15) + 5 > 16
        || check_title_code(at, 12) != Some(true)
        || clzero_stub(at, at, cmp).is_none()
    {
        return false;
    }
    let Some(stub) = put_stub(at, |stub| clzero_stub(at, stub, cmp)) else {
        return false;
    };
    let Some(jmp) = jump(at, stub) else {
        return false;
    };
    // SAFETY: `at` is mapped title code and `stub` reproduces the 12-byte loop.
    unsafe { patch::<5>(at, [a, b, c, d, e], jmp) }
}

/// Prepares a `tpause` JIT stub for `mov ecx, imm32; xor eax, eax; mwaitx`
/// (with `mwaitx` at `at`) outside [`REPLACING`], returning `(start, old5, jmp5)`.
///
/// # Safety
/// `at` points to an `mwaitx` in mapped title code.
#[cfg(windows)]
unsafe fn prepare_mwaitx_tpause(at: usize) -> Option<(usize, [u8; 5], [u8; 5])> {
    let start = at.checked_sub(7)?;
    if !tpause_waits()
        || (start & 15) + 5 > 16
        || check_title_code(start, 7) != Some(true)
        || !readable_range(start, 7)
    {
        return None;
    }
    let mut before = [0u8; 7];
    // SAFETY: `readable_range(start, 7)` succeeded above.
    unsafe { std::ptr::copy_nonoverlapping(start as *const u8, before.as_mut_ptr(), 7) };
    let [0xb9, a, b, c, d, 0x31 | 0x33, 0xc0] = before else {
        return None;
    };
    let imm = u32::from_le_bytes([a, b, c, d]);
    let stub = put_stub(start, |stub| tpause_stub(at + 3, imm, stub))?;
    let jmp = jump(start, stub)?;
    Some((start, [before[0], before[1], before[2], before[3], before[4]], jmp))
}

/// Patches a faulting `monitorx` or `mwaitx` at `at` once, recording the site
/// in [`WAIT_SITES`] (up to [`SITES`] = 64 sites). When the table is full,
/// warns once and leaves additional sites on the software emulation path.
///
/// # Safety
/// `at` is the faulting instruction address with at least 3 readable bytes in `code`.
#[cfg(windows)]
unsafe fn patch_wait(at: u64, op: Op, code: &[u8]) {
    if !patches_waits() || code.len() < 3 || WAIT_SITES.find(at).is_some() {
        return;
    }
    if WAIT_SITES.full() {
        if SITES_FULL.fetch_add(1, Relaxed) == 0 {
            tracing::warn!(
                at = format_args!("{at:#x}"),
                "console instructions: all {SITES} wait sites are taken; waits at other sites are emulated at every execution"
            );
        }
        return;
    }
    let replacement = match op {
        Op::Monitorx => [0x0f, 0x1f, 0x00], // 3-byte NOP
        Op::Mwaitx => [0xf3, 0x90, 0x90],   // pause; nop
        _ => return,
    };
    // Prepare any `tpause` stub before acquiring `REPLACING` so `VirtualAlloc`
    // never runs while holding the code-patching guard.
    let prepared_tpause = if matches!(op, Op::Mwaitx) {
        // SAFETY: `at` is the faulting `mwaitx` in mapped code.
        unsafe { prepare_mwaitx_tpause(at as usize) }
    } else {
        None
    };
    if !acquire_replacing() {
        return;
    }
    // Another thread may have tried the site, or taken the last slot,
    // meanwhile; a site is patched only when it can be remembered.
    if WAIT_SITES.find(at).is_none() && !WAIT_SITES.full() {
        let tried = match check_title_code(at as usize, 3) {
            None => Ok(false),
            Some(false) => Err("outside the title's code"),
            Some(true) => {
                if let Some((start, old5, jmp5)) = prepared_tpause
                    && unsafe { patch_locked::<5>(start, old5, jmp5) }.is_ok()
                {
                    tracing::info!(
                        at = format_args!("{at:#x}"),
                        "mwaitx patched to tpause stub (LARP_WAIT_TPAUSE=0 for pause)"
                    );
                    Ok(true)
                } else {
                    // SAFETY: `at` lies in mapped title code and `REPLACING` is held.
                    unsafe {
                        patch_locked::<3>(at as usize, [code[0], code[1], code[2]], replacement)
                    }
                    .map(|()| true)
                }
            }
        };
        match tried {
            Ok(false) => {}
            Ok(true) => {
                WAIT_SITES.put(at, true);
                SITES_PATCHED.fetch_add(1, Relaxed);
                PATCHED.fetch_add(1, Relaxed);
                let name = op.kind().0;
                tracing::debug!(
                    at = format_args!("{at:#x}"),
                    "console instruction: patched {name} in place"
                );
            }
            Err(why) => {
                WAIT_SITES.put(at, false);
                SITES_REFUSED.fetch_add(1, Relaxed);
                tracing::debug!(
                    at = format_args!("{at:#x}"),
                    "console instruction: wait left to emulation: {why}"
                );
            }
        }
    }
    REPLACING.store(false, std::sync::atomic::Ordering::Release);
}

/// JIT-patches an immediate-form SSE4a `extrq`/`insertq` at `at` (5..=8 bytes) to an
/// equivalent SSE2 stub.
///
/// # Safety
/// `at` points to mapped title code whose bytes are `code`.
#[cfg(windows)]
unsafe fn patch_sse4a(at: usize, code: &[u8], op: Op) -> bool {
    let len = code.len();
    if !(5..=8).contains(&len) || (at & 15) + len > 16 || check_title_code(at, len as u32) != Some(true) {
        return false;
    }
    let Some(stub) = put_stub(at, |stub| sse4a_stub(at, len, op, stub)) else {
        return false;
    };
    let Some(jmp) = jump(at, stub) else {
        return false;
    };
    let mut new = [0x90u8; 8];
    new[..5].copy_from_slice(&jmp);
    let mut was = [0u8; 8];
    was[..len].copy_from_slice(code);
    // SAFETY: `at` is mapped title code and `stub` implements `op`.
    unsafe {
        match len {
            5 => patch::<5>(
                at,
                [was[0], was[1], was[2], was[3], was[4]],
                [new[0], new[1], new[2], new[3], new[4]],
            ),
            6 => patch::<6>(
                at,
                [was[0], was[1], was[2], was[3], was[4], was[5]],
                [new[0], new[1], new[2], new[3], new[4], new[5]],
            ),
            7 => patch::<7>(
                at,
                [was[0], was[1], was[2], was[3], was[4], was[5], was[6]],
                [new[0], new[1], new[2], new[3], new[4], new[5], new[6]],
            ),
            8 => patch::<8>(at, was, new),
            _ => false,
        }
    }
}

/// Zeroes a 64-byte line with volatile stores when `writable_end` refused it because
/// the page is committed/reserved but write-protected (e.g., pager/write-watch guard).
/// Returns `false` without writing if the address is free memory.
///
/// # Safety
/// The title owns `line`, as it owns the destination of the emulated `clzero`.
#[cfg(windows)]
unsafe fn zero_through_fault(line: u64) -> bool {
    let Some(info) = query(line) else {
        return false;
    };
    if info.State != MEM_COMMIT && info.State != MEM_RESERVE {
        return false;
    }
    let words = line as *mut u64;
    for i in 0..8 {
        // SAFETY: committed or reserved memory owned by the title; any guard fault
        // is handled by the pager/write-watch VEH or propagates like a normal store.
        unsafe { words.add(i).write_volatile(0) };
    }
    true
}

/// Does the work of the instruction at `ctx.Rip` if it is one the console's
/// processor has and this one may lack. Returns -1
/// (`EXCEPTION_CONTINUE_EXECUTION`) when it did, `ctx` then holding the
/// state the instruction would have left; 0 when it did not, `ctx`
/// unchanged.
///
/// # Safety
/// `ctx` is the faulting thread's context, from the exception being dispatched.
#[cfg(windows)]
pub(crate) unsafe fn emulate(ctx: &mut CONTEXT) -> i32 {
    let rip = ctx.Rip;
    let mut bytes = [0u8; WINDOW];
    let room = (PAGE - (rip & (PAGE - 1))).min(WINDOW as u64) as usize;
    // SAFETY: `room` bytes from `Rip` stay inside its page, which the
    // processor fetched the instruction from.
    unsafe { std::ptr::copy_nonoverlapping(rip as *const u8, bytes.as_mut_ptr(), room) };
    let cacheable = room >= 16 && remembers();
    let (head, tail) = if cacheable {
        (
            u64::from_le_bytes(bytes[0..8].try_into().unwrap()),
            u64::from_le_bytes(bytes[8..16].try_into().unwrap()),
        )
    } else {
        (0, 0)
    };
    let mut valid_len = room;
    let decoded = if cacheable
        && let Ok(Some(hit)) = DECODED.try_with(|c| c.get().get(rip, head, tail))
    {
        hit
    } else {
        let mut decoded = classify(bytes.get(..room).unwrap_or(&[]), rip);
        if decoded.short && room < WINDOW && next_page_readable(rip) {
            // SAFETY: the rest of the window lies in the page after `Rip`'s,
            // which Windows said is readable.
            unsafe { std::ptr::copy_nonoverlapping(rip as *const u8, bytes.as_mut_ptr(), WINDOW) };
            valid_len = WINDOW;
            decoded = classify(&bytes, rip);
        }
        if cacheable {
            let _ = DECODED.try_with(|c| {
                let mut cache = c.get();
                cache.put(rip, head, tail, decoded);
                c.set(cache);
            });
        }
        decoded
    };
    let Some(op) = decoded.op else {
        // Another thread may have patched a wait site right as this thread faulted on it.
        return if WAIT_SITES.find(rip) == Some(true) { -1 } else { 0 };
    };
    // SAFETY: forwarded from the caller.
    if !unsafe { apply(ctx, op, decoded.next, &bytes[..valid_len]) } {
        return 0;
    }
    let (name, bit) = op.kind();
    if LOGGED.fetch_or(bit, Relaxed) & bit == 0 {
        tracing::debug!(
            at = format_args!("{rip:#x}"),
            "console instruction: emulating {name}"
        );
    }
    let count = EMULATED.fetch_add(1, Relaxed) + 1;
    if count >= REPORT_FROM && count.is_power_of_two() {
        tracing::debug!(
            emulated = count,
            patched = PATCHED.load(Relaxed),
            wait_sites_patched = SITES_PATCHED.load(Relaxed),
            wait_sites_refused = SITES_REFUSED.load(Relaxed),
            wait_sites_full = SITES_FULL.load(Relaxed),
            memory_queries = QUERIES.load(Relaxed),
            zeroed_mib = ZEROED.load(Relaxed) >> 20,
            "console instructions"
        );
    }
    -1
}

/// Does `op`'s work on `ctx`, `next` the address after it. False when it
/// cannot be done (memory that may not be written), `ctx` then unchanged.
///
/// # Safety
/// As [`emulate`].
#[cfg(windows)]
unsafe fn apply(ctx: &mut CONTEXT, op: Op, next: u64, code: &[u8]) -> bool {
    let rip = ctx.Rip;
    let insn_len = next.saturating_sub(rip) as usize;
    match op {
        Op::Clzero { addr32 } => {
            let address = if addr32 {
                ctx.Rax & 0xffff_ffff
            } else {
                ctx.Rax
            };
            let line = address & !(LINE - 1);
            if writable_end(line).is_some() {
                // SAFETY: the line lies in a region Windows said is writable
                // (lines are aligned, regions are whole pages).
                unsafe { std::ptr::write_bytes(line as *mut u8, 0, LINE as usize) };
            } else if !unsafe { zero_through_fault(line) } {
                return false;
            }
        }
        Op::ZeroLoop { limit } => {
            if insn_len == 12
                && code.len() >= 12
                && patches_clzero()
                // SAFETY: `rip` is mapped title code where the `clzero` loop faulted.
                && unsafe { patch_clzero(rip as usize, &code[..12]) }
            {
                PATCHED.fetch_add(1, Relaxed);
            }
            let Some(limit) = gpr(ctx, limit).map(|r| *r) else {
                return false;
            };
            // SAFETY: forwarded from the caller.
            return unsafe { zero(ctx, limit, next) };
        }
        Op::Rdpru => {
            // MPERF and APERF; any other register reads as zero.
            let value = if ctx.Rcx as u32 <= 1 {
                let mut count = 0i64;
                // SAFETY: writes the counter to a local.
                unsafe { QueryPerformanceCounter(&mut count) };
                count as u64
            } else {
                0
            };
            ctx.Rax = value & 0xffff_ffff;
            ctx.Rdx = value >> 32;
        }
        Op::Rdpid { reg } => {
            // SAFETY: no arguments; reads the thread's processor number.
            let processor = unsafe { GetCurrentProcessorNumber() };
            let Some(r) = gpr(ctx, reg) else { return false };
            *r = u64::from(processor);
        }
        Op::Monitorx => {
            if insn_len == 3 && code.len() >= 3 {
                // SAFETY: 3-byte `monitorx` in mapped title code.
                unsafe { patch_wait(rip, Op::Monitorx, code) };
            }
        }
        Op::Mwaitx => {
            if insn_len == 3 && code.len() >= 3 {
                // SAFETY: 3-byte `mwaitx` in mapped title code.
                unsafe { patch_wait(rip, Op::Mwaitx, code) };
            }
            std::hint::spin_loop();
        }
        Op::Clwb { plain } => {
            // SAFETY: the instruction's bytes, which the processor fetched.
            let replaced = unsafe { jump_over(rip, insn_len) };
            // One that stays faults at every execution, and the title
            // writes whole buffers back with a loop of them: the caller
            // does such a loop in one exception, so it is left to the
            // caller wherever the caller knows it: in its plain encoding,
            // with enough of the page left for the caller to read.
            if !replaced && plain && PAGE - (rip & (PAGE - 1)) >= CALLER_READS {
                return false;
            }
        }
        Op::Extrq { dst, field } => {
            if matches!(field, Field::Immediate { .. })
                && code.len() >= insn_len
                && patches_sse4a()
                // SAFETY: immediate-form SSE4a instruction in mapped title code.
                && unsafe { patch_sse4a(rip as usize, &code[..insn_len], op) }
            {
                PATCHED.fetch_add(1, Relaxed);
            }
            // SAFETY: an exception's context carries the XMM registers.
            let xmm = unsafe { &mut ctx.Anonymous.FltSave.XmmRegisters };
            let (len, index) = match field {
                Field::Immediate { len, index } => (len, index),
                Field::Register(src) => match xmm.get(src) {
                    Some(s) => field_of(s.Low),
                    None => return false,
                },
            };
            let Some(d) = xmm.get_mut(dst) else {
                return false;
            };
            *d = M128A {
                Low: extrq(d.Low, len, index),
                High: 0,
            };
        }
        Op::Insertq { dst, src, field } => {
            if matches!(field, Field::Immediate { .. })
                && code.len() >= insn_len
                && patches_sse4a()
                // SAFETY: immediate-form SSE4a instruction in mapped title code.
                && unsafe { patch_sse4a(rip as usize, &code[..insn_len], op) }
            {
                PATCHED.fetch_add(1, Relaxed);
            }
            // SAFETY: as above.
            let xmm = unsafe { &mut ctx.Anonymous.FltSave.XmmRegisters };
            let Some(&s) = xmm.get(src) else { return false };
            let (len, index) = match field {
                Field::Immediate { len, index } => (len, index),
                Field::Register(_) => field_of(s.High as u64),
            };
            let Some(d) = xmm.get_mut(dst) else {
                return false;
            };
            *d = M128A {
                Low: insertq(d.Low, s.Low, len, index),
                High: 0,
            };
        }
        Op::Replaced => return true,
        Op::ReplacedStub { target } => return in_stubs(target as usize),
    }
    ctx.Rip = next;
    true
}

/// The zeroing loop at `ctx.Rip`, `end` the address after its `jb`: runs
/// it to its end, region by region, or until a line that may not be written
/// or [`ZERO_BUDGET`]; then `Rip` stays at the `clzero` and the loop goes on
/// from there (with a fault of the processor's own at a line it may not
/// write). False when not even the first line may be written.
///
/// # Safety
/// As [`emulate`].
#[cfg(windows)]
unsafe fn zero(ctx: &mut CONTEXT, limit: u64, end: u64) -> bool {
    let mut rax = ctx.Rax;
    let mut flags = None;
    let mut zeroed = 0u64;
    let mut done = false;
    while zeroed < ZERO_BUDGET {
        let line = rax & !(LINE - 1);
        let Some(region_end) = writable_end(line) else {
            break;
        };
        let fits = region_end.saturating_sub(line) / LINE;
        let run = zero_loop_run(rax, limit, fits.min((ZERO_BUDGET - zeroed) / LINE));
        let bytes = run.iterations * LINE;
        // SAFETY: `run.iterations` lines from `line`'s, which fit in the
        // writable region that holds it.
        unsafe { std::ptr::write_bytes(line as *mut u8, 0, bytes as usize) };
        zeroed += bytes;
        rax = run.rax;
        flags = Some(run.flags);
        if !run.more {
            done = true;
            break;
        }
    }
    let flags = match flags {
        Some(flags) => flags,
        None => {
            // First line may be committed/reserved behind a pager/write-watch guard:
            // zero one line through a normal write fault so the guard opens the page.
            let line = rax & !(LINE - 1);
            // SAFETY: the title's destination line for the faulting `clzero`.
            if !unsafe { zero_through_fault(line) } {
                return false;
            }
            let run = zero_loop_run(rax, limit, 1);
            zeroed = LINE;
            rax = run.rax;
            done = !run.more;
            run.flags
        }
    };
    ZEROED.fetch_add(zeroed, Relaxed);
    ctx.Rax = rax;
    ctx.EFlags = (ctx.EFlags & !ARITHMETIC) | flags;
    if done {
        ctx.Rip = end;
    }
    true
}

/// The general register of this number in `ctx`.
#[cfg(windows)]
fn gpr(ctx: &mut CONTEXT, number: usize) -> Option<&mut u64> {
    Some(match number {
        0 => &mut ctx.Rax,
        1 => &mut ctx.Rcx,
        2 => &mut ctx.Rdx,
        3 => &mut ctx.Rbx,
        4 => &mut ctx.Rsp,
        5 => &mut ctx.Rbp,
        6 => &mut ctx.Rsi,
        7 => &mut ctx.Rdi,
        8 => &mut ctx.R8,
        9 => &mut ctx.R9,
        10 => &mut ctx.R10,
        11 => &mut ctx.R11,
        12 => &mut ctx.R12,
        13 => &mut ctx.R13,
        14 => &mut ctx.R14,
        15 => &mut ctx.R15,
        _ => return None,
    })
}

/// What Windows says of the region that holds `at`.
#[cfg(windows)]
fn query(at: u64) -> Option<MEMORY_BASIC_INFORMATION> {
    QUERIES.fetch_add(1, Relaxed);
    // SAFETY: the structure is plain data, which VirtualQuery fills.
    let mut info: MEMORY_BASIC_INFORMATION = unsafe { std::mem::zeroed() };
    let size = std::mem::size_of::<MEMORY_BASIC_INFORMATION>();
    // SAFETY: asks about an address, any address, into a local.
    (unsafe { VirtualQuery(at as *const _, &mut info, size) } != 0).then_some(info)
}

/// The end of the writable region that holds `at`, or None if `at` may not
/// be written. Writable: committed, read-write or execute-read-write (a
/// caching modifier aside; a guard page is not). Asks Windows only when the
/// thread remembers no such region.
#[cfg(windows)]
fn writable_end(at: u64) -> Option<u64> {
    let remember = remembers();
    if remember {
        let remembered = REGIONS.try_with(|r| {
            let mut regions = r.get();
            let end = regions.find(at);
            r.set(regions);
            end
        });
        if let Ok(Some(end)) = remembered {
            return Some(end);
        }
    }
    let info = query(at)?;
    let protect = info.Protect & !(PAGE_NOCACHE | PAGE_WRITECOMBINE);
    if info.State != MEM_COMMIT || (protect != PAGE_READWRITE && protect != PAGE_EXECUTE_READWRITE)
    {
        return None;
    }
    let start = info.BaseAddress as u64;
    let end = start.saturating_add(info.RegionSize as u64);
    if remember {
        let _ = REGIONS.try_with(|r| {
            let mut regions = r.get();
            regions.remember(start, end);
            r.set(regions);
        });
    }
    Some(end)
}

/// Whether the page after the one holding `rip` is readable, asked once per
/// address and thread.
#[cfg(windows)]
fn next_page_readable(rip: u64) -> bool {
    if let Ok(Some(readable)) = ANSWERS.try_with(|a| a.get().get(rip)) {
        return readable;
    }
    let page = (rip & !(PAGE - 1)).wrapping_add(PAGE);
    let readable = query(page).is_some_and(|info| {
        let readable = [
            PAGE_READONLY,
            PAGE_READWRITE,
            PAGE_WRITECOPY,
            PAGE_EXECUTE_READ,
            PAGE_EXECUTE_READWRITE,
            PAGE_EXECUTE_WRITECOPY,
        ];
        info.State == MEM_COMMIT
            && info.Protect & PAGE_GUARD == 0
            && readable.contains(&(info.Protect & 0xff))
    });
    let _ = ANSWERS.try_with(|a| {
        let mut answers = a.get();
        answers.put(rip, readable);
        a.set(answers);
    });
    readable
}

/// Puts a short jump to the next instruction over the first two bytes of
/// the `len`-byte instruction at `at`, so that a `clwb` there does not fault
/// again. Another thread may be running the same code, so the two bytes
/// change in one atomic store, which it sees whole or not at all (one that
/// faulted before it finds the jump and resumes: [`Op::Replaced`]); that
/// needs them inside one aligned 8-byte word, as they are at seven addresses
/// of eight. One thread replaces at a time, so that each gives the page back
/// the protection it found. False where any of this cannot be had: the
/// instruction is as it was.
///
/// # Safety
/// `len` bytes at `at` are code of the process.
#[cfg(windows)]
unsafe fn jump_over(at: u64, len: usize) -> bool {
    let word = at & !7;
    let shift = 8 * (at - word);
    // `EB rel8`: the displacement counts from the jump's end.
    let Some(Ok(displacement)) = len.checked_sub(2).map(i8::try_from) else {
        return false;
    };
    if shift > 48 {
        return false;
    }
    if REPLACING.swap(true, std::sync::atomic::Ordering::Acquire) {
        return false;
    }
    let jump = (0xeb | u64::from(displacement as u8) << 8) << shift;
    let mask = 0xffff << shift;
    let mut old = 0;
    // SAFETY: an aligned word of code, made writable while it changes and
    // given its protection back; the store is atomic, so a thread running
    // the code sees the old instruction or the jump.
    let writable = unsafe {
        let writable = VirtualProtect(word as *const _, 8, PAGE_EXECUTE_READWRITE, &mut old) != 0;
        if writable {
            let cell = AtomicU64::from_ptr(word as *mut u64);
            let _ = cell.try_update(Relaxed, Relaxed, |v| Some((v & !mask) | jump));
            let _ = VirtualProtect(word as *const _, 8, old, &mut old);
            let _ = FlushInstructionCache(GetCurrentProcess(), at as *const _, 2);
        }
        writable
    };
    REPLACING.store(false, std::sync::atomic::Ordering::Release);
    writable
}

#[cfg(all(test, windows))]
mod tests {
    use super::*;
    use windows_sys::Win32::Foundation::STATUS_ACCESS_VIOLATION;
    use windows_sys::Win32::System::Diagnostics::Debug::{
        AddVectoredExceptionHandler, EXCEPTION_POINTERS, RemoveVectoredExceptionHandler,
    };
    use windows_sys::Win32::System::Memory::{MEM_RELEASE, VirtualFree};

    #[test]
    fn with_patch_respects_sixteen_byte_boundary() {
        let word = u128::from_le_bytes([
            1, 2, 3, 4, 5, 6, 7, 0x0f, 0x01, 0xfb, 11, 12, 13, 14, 15, 16,
        ]);
        let new = with_patch(word, 0x1007, &[0xf3, 0x90, 0x90]).unwrap();
        assert_eq!(
            new.to_le_bytes(),
            [1, 2, 3, 4, 5, 6, 7, 0xf3, 0x90, 0x90, 11, 12, 13, 14, 15, 16]
        );
        assert!(with_patch(word, 0x100d, &[0; 3]).is_some());
        assert!(with_patch(word, 0x100e, &[0; 3]).is_none());
    }

    #[test]
    fn regions_cache_holds_eight_entries() {
        let mut r = Regions::EMPTY;
        for i in 0..8u64 {
            r.remember(0x10000 * (i + 1), 0x10000 * (i + 1) + 0x2000);
        }
        for i in 0..8u64 {
            assert_eq!(
                r.find(0x10000 * (i + 1) + 0x100),
                Some(0x10000 * (i + 1) + 0x2000)
            );
        }
    }

    #[test]
    fn monitorx_and_mwaitx_patch_and_keep_protection() {
        unsafe {
            let page =
                VirtualAlloc(std::ptr::null(), 4096, MEM_COMMIT | MEM_RESERVE, PAGE_READWRITE)
                    .cast::<u8>();
            assert!(!page.is_null());
            let code = [0x0f, 0x01, 0xfa, 0x0f, 0x01, 0xfb, 0xc3];
            std::ptr::copy_nonoverlapping(code.as_ptr(), page.add(6), code.len());
            std::ptr::copy_nonoverlapping(code.as_ptr(), page.add(46), code.len());
            let mut old = 0;
            assert_ne!(
                VirtualProtect(page.cast(), 4096, PAGE_EXECUTE_READ, &mut old),
                0
            );
            let at = page as usize;
            let mut ctx: CONTEXT = std::mem::zeroed();
            for rip in [at + 6, at + 9, at + 46] {
                ctx.Rip = rip as u64;
                assert_eq!(emulate(&mut ctx), -1);
                assert_eq!(ctx.Rip, rip as u64 + 3);
            }
            if patches_waits() {
                let now = std::slice::from_raw_parts(page.add(6), 7);
                assert_eq!(now, [0x0f, 0x1f, 0x00, 0xf3, 0x90, 0x90, 0xc3]);
                let run: extern "system" fn() = std::mem::transmute(page.add(6));
                run();
                // Racing thread faulting on already-patched bytes resumes cleanly.
                ctx.Rip = (at + 6) as u64;
                assert_eq!(emulate(&mut ctx), -1);
                assert_eq!(ctx.Rip, (at + 6) as u64);
                ctx.Rip = (at + 9) as u64;
                assert_eq!(emulate(&mut ctx), -1);
                assert_eq!(ctx.Rip, (at + 9) as u64);
            }
            assert_eq!(
                std::slice::from_raw_parts(page.add(46), 3),
                [0x0f, 0x01, 0xfa]
            );
            let mut m: MEMORY_BASIC_INFORMATION = std::mem::zeroed();
            VirtualQuery(page.cast(), &mut m, size_of_val(&m));
            assert_eq!(m.Protect, PAGE_EXECUTE_READ);
            VirtualFree(page.cast(), 0, MEM_RELEASE);
        }
    }

    #[test]
    fn timed_mwaitx_becomes_tpause_and_runs() {
        unsafe {
            let page =
                VirtualAlloc(std::ptr::null(), 4096, MEM_COMMIT | MEM_RESERVE, PAGE_READWRITE)
                    .cast::<u8>();
            assert!(!page.is_null());
            let code = [
                0xb9, 2, 0, 0, 0, 0x31, 0xc0, 0x0f, 0x01, 0xfb, 0x89, 0xc8, 0xc3,
            ];
            std::ptr::copy_nonoverlapping(code.as_ptr(), page.add(16), code.len());
            let mut old = 0;
            assert_ne!(
                VirtualProtect(page.cast(), 4096, PAGE_EXECUTE_READ, &mut old),
                0
            );
            let mut ctx: CONTEXT = std::mem::zeroed();
            ctx.Rip = page as u64 + 23;
            assert_eq!(emulate(&mut ctx), -1);
            assert_eq!(ctx.Rip, page as u64 + 26);
            let now = std::slice::from_raw_parts(page.add(16), code.len());
            if tpause_waits() {
                assert_eq!(now[0], 0xe9);
                assert_eq!(now[5..], code[5..]);
            } else if patches_waits() {
                assert_eq!(now[7..10], [0xf3, 0x90, 0x90]);
            }
            if patches_waits() {
                let run: extern "system" fn() -> u32 = std::mem::transmute(page.add(16));
                assert_eq!(run(), 2);
            }
            VirtualFree(page.cast(), 0, MEM_RELEASE);
        }
    }

    #[test]
    fn clzero_loop_becomes_plain_stores_and_runs() {
        for (cmp, by) in [
            ([0x48, 0x39, 0xd0], 2),
            ([0x48, 0x39, 0xc8], 1),
            ([0x4c, 0x39, 0xc0], 8),
            ([0x48, 0x3b, 0xc2], 2),
        ] {
            unsafe {
                let page = VirtualAlloc(
                    std::ptr::null(),
                    4096,
                    MEM_COMMIT | MEM_RESERVE,
                    PAGE_EXECUTE_READWRITE,
                ) as usize;
                assert_ne!(page, 0);
                let mut head = vec![0x48, 0x89, 0xc8]; // mov rax, rcx
                match by {
                    1 => head.extend([0x48, 0x89, 0xd1]), // mov rcx, rdx
                    8 => head.extend([0x49, 0x89, 0xd0]), // mov r8, rdx
                    _ => {}
                }
                head.resize(16, 0x90);
                let mut code = head;
                code.extend([0x0f, 0x01, 0xfc, 0x48, 0x83, 0xc0, 0x40]);
                code.extend(cmp);
                code.extend([0x72, 0xf4, 0xc3]);
                std::ptr::copy_nonoverlapping(code.as_ptr(), page as *mut u8, code.len());
                let mut ctx: CONTEXT = std::mem::zeroed();
                let mut block = vec![0xaau8; 64 * 8 + 64];
                let base = block.as_mut_ptr() as usize;
                let first = base.next_multiple_of(64);
                ctx.Rip = page as u64 + 16;
                ctx.Rax = first as u64;
                ctx.Rdx = first as u64 + 128;
                ctx.Rcx = ctx.Rdx;
                ctx.R8 = ctx.Rdx;
                assert_eq!(emulate(&mut ctx), -1);
                assert_eq!((ctx.Rip, ctx.Rax), (page as u64 + 28, first as u64 + 128));
                if patches_clzero() {
                    assert_eq!(*((page + 16) as *const u8), 0xe9);
                    // Racing thread seeing the patched jump resumes cleanly at same RIP.
                    ctx.Rip = page as u64 + 16;
                    assert_eq!(emulate(&mut ctx), -1);
                    assert_eq!(ctx.Rip, page as u64 + 16);

                    block.fill(0xaa);
                    let run: extern "system" fn(usize, usize) -> usize = std::mem::transmute(page);
                    assert_eq!(run(first + 8, first + 130), first + 8 + 128);
                    let at = first - base;
                    assert!(block[at..at + 128].iter().all(|&b| b == 0));
                    assert!(
                        block[..at]
                            .iter()
                            .chain(&block[at + 128..])
                            .all(|&b| b == 0xaa)
                    );
                }
                VirtualFree(page as *mut _, 0, MEM_RELEASE);
            }
        }
        assert!(clzero_stub(0x1000, 0x2000, [0x48, 0x39, 0xc0]).is_none());
    }

    #[test]
    fn sse4a_immediate_becomes_sse2() {
        let (a, b, c) = (
            [0x0123_4567_89ab_cdefu64, 0x1111_2222_3333_4444],
            [0xfedc_ba98_7654_3210u64, 0x5555_6666_7777_8888],
            [7u64, 9],
        );
        let cases: [([u8; 6], [[u64; 2]; 3]); 4] = [
            (
                [0xf2, 0x0f, 0x78, 0xc1, 16, 16],
                [[insertq(a[0], b[0], 16, 16), 0], b, c],
            ),
            (
                [0xf2, 0x0f, 0x78, 0xc8, 8, 4],
                [a, [insertq(b[0], a[0], 8, 4), 0], c],
            ),
            (
                [0x66, 0x0f, 0x78, 0xc0, 12, 8],
                [[extrq(a[0], 12, 8), 0], b, c],
            ),
            (
                [0x66, 0x0f, 0x78, 0xc1, 0, 3],
                [a, [extrq(b[0], 0, 3), 0], c],
            ),
        ];
        for (insn, want) in cases {
            unsafe {
                let page = VirtualAlloc(
                    std::ptr::null(),
                    4096,
                    MEM_COMMIT | MEM_RESERVE,
                    PAGE_EXECUTE_READWRITE,
                ) as usize;
                assert_ne!(page, 0);
                let mut code = vec![
                    0xf3, 0x0f, 0x6f, 0x01, 0xf3, 0x0f, 0x6f, 0x0a, 0xf3, 0x41, 0x0f, 0x6f, 0x10,
                ];
                code.resize(16, 0x90);
                code.extend(insn);
                code.extend([
                    0xf3, 0x0f, 0x7f, 0x01, 0xf3, 0x0f, 0x7f, 0x0a, 0xf3, 0x41, 0x0f, 0x7f, 0x10,
                    0xc3,
                ]);
                std::ptr::copy_nonoverlapping(code.as_ptr(), page as *mut u8, code.len());
                let mut ctx: CONTEXT = std::mem::zeroed();
                ctx.Rip = page as u64 + 16;
                assert_eq!(emulate(&mut ctx), -1);
                assert_eq!(ctx.Rip, page as u64 + 22);
                if patches_sse4a() {
                    assert_eq!(*((page + 16) as *const u8), 0xe9);
                    let (mut x0, mut x1, mut x2) = (a, b, c);
                    let run: extern "system" fn(*mut [u64; 2], *mut [u64; 2], *mut [u64; 2]) =
                        std::mem::transmute(page);
                    run(&mut x0, &mut x1, &mut x2);
                    assert_eq!([x0, x1, x2], want);
                }
                VirtualFree(page as *mut _, 0, MEM_RELEASE);
            }
        }
    }

    #[test]
    fn clzero_on_guarded_page_faults_through_guard() {
        use std::sync::atomic::AtomicUsize;
        static GUARDED: AtomicUsize = AtomicUsize::new(0);
        static OPENED: AtomicUsize = AtomicUsize::new(0);
        unsafe extern "system" fn guard(info: *mut EXCEPTION_POINTERS) -> i32 {
            let record = unsafe { &*(*info).ExceptionRecord };
            let page = GUARDED.load(Relaxed);
            let at = record.ExceptionInformation[1];
            if record.ExceptionCode == STATUS_ACCESS_VIOLATION
                && page != 0
                && (page..page + 4096).contains(&at)
            {
                let mut old = 0;
                unsafe { VirtualProtect(page as *const _, 4096, PAGE_READWRITE, &mut old) };
                OPENED.fetch_add(1, Relaxed);
                return -1;
            }
            0
        }
        unsafe {
            let code = VirtualAlloc(
                std::ptr::null(),
                4096,
                MEM_COMMIT | MEM_RESERVE,
                PAGE_EXECUTE_READWRITE,
            ) as usize;
            let page = VirtualAlloc(
                std::ptr::null(),
                4096,
                MEM_COMMIT | MEM_RESERVE,
                PAGE_READWRITE,
            ) as usize;
            assert!(code != 0 && page != 0);
            let handler = AddVectoredExceptionHandler(1, Some(guard));
            assert!(!handler.is_null());

            std::ptr::write_bytes(page as *mut u8, 0xaa, 4096);
            let mut old = 0;
            assert_ne!(
                VirtualProtect(page as *const _, 4096, PAGE_READONLY, &mut old),
                0
            );
            GUARDED.store(page, Relaxed);
            std::ptr::copy_nonoverlapping([0x0f, 0x01, 0xfc, 0xc3].as_ptr(), (code + 16) as *mut u8, 4);
            let mut ctx: CONTEXT = std::mem::zeroed();
            ctx.Rip = code as u64 + 16;
            ctx.Rax = page as u64 + 64;
            let before = OPENED.load(Relaxed);
            assert_eq!(emulate(&mut ctx), -1);
            assert!(OPENED.load(Relaxed) > before);
            assert!(
                std::slice::from_raw_parts((page + 64) as *const u8, 64)
                    .iter()
                    .all(|&b| b == 0)
            );

            RemoveVectoredExceptionHandler(handler);
            GUARDED.store(0, Relaxed);
            VirtualFree(page as *mut _, 0, MEM_RELEASE);
            ctx.Rip = code as u64 + 16;
            ctx.Rax = page as u64;
            assert_eq!(emulate(&mut ctx), 0);
            VirtualFree(code as *mut _, 0, MEM_RELEASE);
        }
    }

    #[test]
    fn wait_sites_table_tracks_entries_and_reports_full_at_capacity() {
        let sites = Sites::new();
        assert!(!sites.full());
        for i in 1..=SITES as u64 {
            assert_eq!(sites.find(i * 16), None);
            sites.put(i * 16, i % 2 == 0);
        }
        assert!(sites.full());
        assert_eq!(sites.find(16), Some(false));
        assert_eq!(sites.find(32), Some(true));
        assert_eq!(sites.find((SITES as u64 + 1) * 16), None);
    }
}
