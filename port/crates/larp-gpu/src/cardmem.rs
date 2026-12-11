//! The card's memory as one budget for the whole layer: what the system
//! allows, what the layer aims to stay under, and what each pool may be
//! asked to give up for it.
//!
//! The system accounts a budget of the card's own memory to the process and
//! does not refuse what goes past it: it moves the excess to the PC's
//! memory, the card then reads it from there, and frames take seconds until
//! the device is removed (two release runs on a card with a budget of
//! 7.1 GB, as a Series S: 11.8 and 13.6 GB in use at the removal). Nothing
//! of the title's sizes itself by the host's card (its budgets are constants
//! by console), so the bound is the layer's to keep. `crate::hostmem` is
//! the account of what each pool holds; this module is what is done with it.
//!
//! **The figures.** The system's budget and use ([`figures`]) are asked once
//! a frame and held: every reader in a frame goes by the same figures, and
//! a copy made on a title thread costs no call into the system. The launch
//! may name a lower budget (`larp run --card-budget`, [`ask`]): for a
//! card other programs share, and for a run on a large card that is to
//! behave as a small one.
//!
//! **The target** is the budget less a margin ([`Figures::target`]): the
//! system's budget moves by hundreds of MB while a title runs, and what no
//! pool names (the runtime's and the driver's own) grows with it. The layer
//! aims to keep the use at or under the target.
//!
//! **The classes.** A pool is of one class ([`Class`]), which says what is
//! done with it when the use nears the target, in this order:
//! - a cache is dropped (the kept mip textures, `crate::mips` `Store::trim`;
//!   free space of the layer's heaps);
//! - what can be placed in the PC's memory instead is placed there
//!   ([`may_place`], asked when a copy is made);
//! - the title's own demand is left to the title, which bounds it by its
//!   stream budget: that budget stepped down while the world ran had the
//!   title retry refused loads tens of thousands of times a frame and shed
//!   slowly, so nothing here moves it; the player can ask for coarser
//!   streamed textures (the texture detail, [`ask_texture_drop`]), which the
//!   title then streams by its own level choice;
//! - the rest is required and is never refused.
//!
//! What was given up is counted in every build and said with the account's
//! line ([`line`]).

use std::sync::Mutex;
use std::sync::atomic::{
    AtomicU64,
    Ordering::{Acquire, Relaxed, Release},
    fence,
};
use std::time::{Duration, Instant};

use crate::hostmem::Pool;

/// Master toggle for VRAM, heap, and streaming optimizations
/// (`LARP_OPT_VRAM_TUNE`, default ON; set `0`/`off`/`false`/`no` to disable).
#[inline]
pub(crate) fn opt_vram_tune() -> bool {
    static ON: std::sync::OnceLock<bool> = std::sync::OnceLock::new();
    *ON.get_or_init(|| {
        let on = std::env::var_os("LARP_OPT_VRAM_TUNE")
            .and_then(|v| v.into_string().ok())
            .map(|v| v.trim().to_owned())
            .is_none_or(|v| {
                v != "0"
                    && !v.eq_ignore_ascii_case("off")
                    && !v.eq_ignore_ascii_case("false")
                    && !v.eq_ignore_ascii_case("no")
            });
        tracing::info!(on, "perf: VRAM/heap/streaming optimizations (LARP_OPT_VRAM_TUNE)");
        on
    })
}

/// What may be done with a pool's memory when the use nears the target
/// (module comment), in the order it is done.
#[derive(Debug, Clone, Copy, PartialEq, Eq)]
#[repr(usize)]
pub(crate) enum Class {
    /// Held to save work, made again from what the title or the layer still
    /// has: dropped first.
    Cache = 0,
    /// On the card for speed, with a variant in the PC's memory.
    Placeable,
    /// What the title streams, bounded by its own stream budget.
    TitleDemand,
    /// What the title's frame cannot do without.
    Required,
}

/// Every class, in [`Class`]'s order, with its name in the line.
pub(crate) const CLASSES: [(Class, &str); 4] = [
    (Class::Cache, "cache"),
    (Class::Placeable, "placeable"),
    (Class::TitleDemand, "the title's streaming"),
    (Class::Required, "required"),
];

/// The class of `pool`'s memory on the card. The streamed textures are two
/// classes in one pool: the kept ones are a cache, counted apart by the
/// caller (`crate::mips::kept_bytes`).
pub(crate) fn class(pool: Pool) -> Class {
    match pool {
        Pool::Streamed | Pool::Geometry => Class::TitleDemand,
        Pool::Copies | Pool::Bind => Class::Placeable,
        Pool::Textures
        | Pool::FedHeap
        | Pool::RayTracing
        | Pool::FrameGen
        | Pool::Sharpen
        | Pool::Upload
        | Pool::ReadBack
        | Pool::Diagnostics
        | Pool::AliasPool => Class::Required,
    }
}

/// The budget the launch asked for, in bytes; 0: the system's.
static ASKED: AtomicU64 = AtomicU64::new(0);

/// The launch names a budget of the card's memory (`larp run
/// --card-budget`), in bytes: it takes the place of the system's where it
/// is lower. Call before the title runs.
pub fn ask(budget: Option<u64>) {
    ASKED.store(budget.unwrap_or(0), Relaxed);
    if let Some(b) = budget {
        tracing::info!("card memory: budget {} MB (--card-budget); the lower of it and the system's holds", b >> 20);
    }
}

/// The card's memory as the layer goes by it, in bytes.
#[derive(Debug, Clone, Copy)]
pub(crate) struct Figures {
    /// The budget: the system's, or the launch's where that is lower.
    pub(crate) budget: u64,
    /// The system's own budget.
    pub(crate) system: u64,
    /// The card's own memory in use, by the system's count.
    pub(crate) used: u64,
}

impl Figures {
    /// What the layer aims to stay under: on `< 10 GiB` cards with
    /// `LARP_OPT_VRAM_TUNE` enabled, the effective budget (clamped against
    /// physical VRAM minus [`SMALL_CARD_PHYS_RESERVE`] = `1,184 MiB`) less a
    /// sixteenth of it (at least [`SMALL_CARD_MARGIN_LEAST`] = `448 MiB`,
    /// overridable via `LARP_CARD_MARGIN_MB`); otherwise the budget less a
    /// sixteenth of it (at least [`MARGIN_LEAST`]).
    pub(crate) fn target(&self) -> u64 {
        target_for(self.budget, opt_vram_tune(), env_card_margin())
    }

    /// Emergency VRAM drain ceiling: on `< 10 GiB` tuned cards, `288 MiB` below
    /// effective budget (at least [`Self::target`], i.e. `target + 160 MiB` on
    /// an 8 GB card, `<= 6,423 MiB` on a `7,895 MiB` RTX 5060); otherwise equal
    /// to [`Self::target`]. Below this ceiling, `mips` tapers smoothly without
    /// thrashing; at or above it, `mips` restricts to zero-growth hole reuse
    /// (or drains to `0` during a paging stall / near raw DXGI `system`) and
    /// `sparse` accelerates tile unmaps to `0.50s`.
    pub(crate) fn hard_ceiling(&self) -> u64 {
        hard_ceiling_for(self.budget, opt_vram_tune(), env_card_margin())
    }

    /// The free space the streamed textures' heaps are held at while the
    /// use is near the target (`crate::mips` `Store::trim`): what the
    /// textures of the next frames take with no heap made. A sixteenth of
    /// the budget, between [`RESERVE_LEAST`] and [`RESERVE_MOST`].
    pub(crate) fn reserve(&self) -> u64 {
        (self.budget / 16).clamp(RESERVE_LEAST, RESERVE_MOST)
    }
}

/// Budget / physical-VRAM threshold below which 8 GB-class VRAM safety margins apply.
const SMALL_CARD_BUDGET: u64 = 10 << 30;
/// The least margin between the budget and the target on >= 10 GiB cards (or untuned).
const MARGIN_LEAST: u64 = 256 << 20;
/// Physical VRAM reserve for OS, DWM, WDDM page tables, and global NVIDIA driver
/// heaps on `< 10 GiB` tuned cards (`1,184 MiB`, overridable via
/// `LARP_CARD_PHYS_RESERVE_MB`). On a `7,895 MiB` RTX 5060 this caps effective
/// budget at `6,711 MiB` (`target <= 6,263 MiB`, `hard_ceiling <= 6,423 MiB`,
/// `place_limit <= 5,879 MiB`) regardless of DXGI budget inflation to `6,955–7,127 MiB`.
const SMALL_CARD_PHYS_RESERVE: u64 = 1184 << 20;
/// Extra temporary budget reduction during a WDDM GPU paging stall (`note_gpu_paging_stall`).
const STALL_TRIM_EXTRA: u64 = 384 << 20;
/// Minimum duration of a WDDM paging stall emergency trim window, in microseconds (10 seconds).
const STALL_TRIM_US: u64 = 10_000_000;
/// Headroom below `Figures::budget` required before clearing a latched paging stall.
const STALL_CLEAR_HEADROOM: u64 = 256 << 20;
/// Recent frame card wait threshold (in microseconds, 10 ms) below which a paging stall may clear.
const STALL_CLEAR_WAIT_US: u64 = 10_000;
/// Proactive `Critical` headroom below raw DXGI `system` budget on `< 10 GiB` tuned non-Wine cards.
const SYSTEM_CRITICAL_HEADROOM: u64 = 256 << 20;
/// The least margin between the effective budget and the target on < 10 GiB cards when tuned.
const SMALL_CARD_MARGIN_LEAST: u64 = 448 << 20;
/// Emergency drain margin below effective budget on < 10 GiB cards when tuned.
const SMALL_CARD_HARD_MARGIN: u64 = 288 << 20;
/// The bounds of [`Figures::reserve`].
const RESERVE_LEAST: u64 = 256 << 20;
const RESERVE_MOST: u64 = 1 << 30;

/// Cached physical dedicated video memory of the active adapter, in bytes (0 until known).
fn adapter_vram() -> u64 {
    static VRAM: std::sync::OnceLock<u64> = std::sync::OnceLock::new();
    if let Some(&m) = VRAM.get() {
        return m;
    }
    if let Some(h) = crate::host::host_if_initialized() {
        let m = h.adapter_memory();
        if m > 0 {
            return *VRAM.get_or_init(|| m);
        }
    }
    0
}

/// Optional override of [`SMALL_CARD_PHYS_RESERVE`] (`LARP_CARD_PHYS_RESERVE_MB`).
fn env_phys_reserve() -> Option<u64> {
    static BYTES: std::sync::OnceLock<Option<u64>> = std::sync::OnceLock::new();
    *BYTES.get_or_init(|| {
        std::env::var("LARP_CARD_PHYS_RESERVE_MB")
            .ok()
            .and_then(|v| v.trim().parse::<u64>().ok())
            .map(|mb| mb.min(1 << 20) << 20)
    })
}

/// Monotonic deadline (`crate::host::now_us()` microseconds) until which
/// [`note_gpu_paging_stall`] holds its minimum 10 s latch before hysteresis can clear it.
static STALL_TRIM_UNTIL_US: AtomicU64 = AtomicU64::new(0);
/// Latched state of the [`note_gpu_paging_stall`] emergency VRAM trim window.
static PAGING_STALL_ACTIVE: std::sync::atomic::AtomicBool = std::sync::atomic::AtomicBool::new(false);
/// Most recent frame card wait (`us`), or `u64::MAX` when a stall was just latched.
static RECENT_CARD_WAIT_US: AtomicU64 = AtomicU64::new(0);
/// Monotonic counter incremented on every [`note_gpu_paging_stall`] latch/re-latch so
/// `look()` cannot race with a concurrent stall and clear it prematurely.
static STALL_EPOCH: AtomicU64 = AtomicU64::new(0);
/// Serializes stall latch/clear state transitions without acquiring `LOOK`.
static STALL_LOCK: Mutex<()> = Mutex::new(());

#[cfg(test)]
#[inline]
fn stall_trim_active_at(now_us: u64) -> bool {
    if !PAGING_STALL_ACTIVE.load(Acquire) {
        return false;
    }
    let until = STALL_TRIM_UNTIL_US.load(Acquire);
    until != 0 || now_us == 0
}

#[inline]
fn stall_trim_active() -> bool {
    PAGING_STALL_ACTIVE.load(Acquire)
}

#[inline]
fn stall_clear_limit(budget: u64) -> u64 {
    if budget > STALL_CLEAR_HEADROOM {
        budget - STALL_CLEAR_HEADROOM
    } else {
        budget / 2
    }
}

#[inline]
fn should_clear_paging_stall(
    now_us: u64,
    until_us: u64,
    f: Figures,
    normal_budget: u64,
    recent_wait_us: u64,
) -> bool {
    // Compare against the un-trimmed `normal_budget` (not `f.budget`, which
    // already had `STALL_TRIM_EXTRA = 384 MiB` subtracted — subtracting another
    // `STALL_CLEAR_HEADROOM = 256 MiB` pushed the clear floor to 6,071 MiB on an
    // 8 GB RTX 5060 and deadlocked `PAGING_STALL_ACTIVE` forever).
    if now_us < until_us || f.used > stall_clear_limit(normal_budget) {
        return false;
    }
    if normal_budget < SMALL_CARD_BUDGET
        && f.system > SYSTEM_CRITICAL_HEADROOM
        && f.used >= f.system - SYSTEM_CRITICAL_HEADROOM
    {
        return false;
    }
    if recent_wait_us == u64::MAX {
        now_us >= until_us.saturating_add(STALL_TRIM_US)
    } else {
        recent_wait_us < STALL_CLEAR_WAIT_US
    }
}

fn try_clear_paging_stall_if_unchanged(
    observed_epoch: u64,
    now_us: u64,
    f: Figures,
    normal_budget: u64,
) -> bool {
    let _guard = STALL_LOCK.lock().unwrap_or_else(std::sync::PoisonError::into_inner);
    if STALL_EPOCH.load(Acquire) != observed_epoch || !PAGING_STALL_ACTIVE.load(Acquire) {
        return false;
    }
    let until_us = STALL_TRIM_UNTIL_US.load(Acquire);
    let recent_wait_us = RECENT_CARD_WAIT_US.load(Acquire);
    if !should_clear_paging_stall(now_us, until_us, f, normal_budget, recent_wait_us) {
        return false;
    }
    PAGING_STALL_ACTIVE.store(false, Release);
    STALL_TRIM_UNTIL_US.store(0, Release);
    true
}

/// Reports the most recent presented frame's accumulated card wait in microseconds
/// so [`note_gpu_paging_stall`] hysteresis clears only once wait drops `< 10 ms`.
#[inline]
pub(crate) fn note_frame_card_wait(wait_us: u64) {
    RECENT_CARD_WAIT_US.store(wait_us, Release);
}

/// Records an intra-frame card wait spike (`>= 10 ms`) so hysteresis does not
/// clear mid-frame before the next frame boundary.
#[inline]
pub(crate) fn note_card_wait_spike(wait_us: u64) {
    if wait_us >= STALL_CLEAR_WAIT_US {
        RECENT_CARD_WAIT_US.fetch_max(wait_us, Release);
    }
}

/// Whether the temporary [`note_gpu_paging_stall`] emergency VRAM trim window
/// is currently active. Lock-free, safe from any lock context.
#[inline]
pub(crate) fn in_paging_stall() -> bool {
    stall_trim_active()
}

/// Record a sustained WDDM GPU paging stall (`relay_wait > 50 ms` on a `< 10 GiB`
/// tuned non-Wine card): latches `PagingStall` active for at least `10 s` AND
/// until `f.used <= f.budget - 256 MiB` and recent frame card wait `< 10 ms`,
/// reducing effective budget by an extra `384 MiB` so `mips`, `sparse`, `heaps`,
/// `ownedslab`, and `Pool::Bind` shed `L1` VRAM for WDDM heap re-promotion.
/// Safe to call from any thread; rate-limits log output to once per stall latch.
pub fn note_gpu_paging_stall() {
    if !opt_vram_tune() || crate::host::on_wine() {
        return;
    }
    let phys = adapter_vram();
    if phys == 0 || phys >= SMALL_CARD_BUDGET {
        return;
    }
    let (now, prev, was_active) = {
        let _guard = STALL_LOCK.lock().unwrap_or_else(std::sync::PoisonError::into_inner);
        STALL_EPOCH.fetch_add(1, std::sync::atomic::Ordering::AcqRel);
        let now = crate::host::now_us();
        let until = now.saturating_add(STALL_TRIM_US);
        let prev = STALL_TRIM_UNTIL_US.fetch_max(until, Release);
        RECENT_CARD_WAIT_US.store(u64::MAX, Release);
        let was_active = PAGING_STALL_ACTIVE.swap(true, Release);
        BUDGET_TIGHT.store(true, Relaxed);
        BUDGET_OVER.store(true, Relaxed);
        BUDGET_CRITICAL.store(true, Relaxed);
        crate::texheap::set_budget_tight(true);
        if auto_mip_drop_enabled(phys) {
            update_auto_texture_drop(true, true, true, u64::MAX, 0, now);
        }
        (now, prev, was_active)
    };
    if !was_active || now >= prev {
        tracing::warn!(
            phys_mb = phys >> 20,
            extra_trim_mb = STALL_TRIM_EXTRA >> 20,
            min_duration_s = STALL_TRIM_US / 1_000_000,
            "card memory: GPU paging stall detected; latching emergency VRAM trim window"
        );
    }
}

/// Optional override of the `budget - target` safety margin (`LARP_CARD_MARGIN_MB`).
fn env_card_margin() -> Option<u64> {
    static BYTES: std::sync::OnceLock<Option<u64>> = std::sync::OnceLock::new();
    *BYTES.get_or_init(|| {
        std::env::var("LARP_CARD_MARGIN_MB")
            .ok()
            .and_then(|v| v.trim().parse::<u64>().ok())
            .map(|mb| mb.min(1 << 20) << 20)
    })
}

/// Computes the effective card-memory budget from DXGI `system_budget`,
/// optional launch `--card-budget` (`asked_budget`), adapter `physical_vram`,
/// tuning state, optional `LARP_CARD_PHYS_RESERVE_MB`, and whether a temporary
/// [`note_gpu_paging_stall`] trim window is active.
fn effective_budget_for(
    system_budget: u64,
    asked_budget: u64,
    physical_vram: u64,
    tuned: bool,
    env_phys: Option<u64>,
    stall_trim: bool,
) -> u64 {
    let mut budget = if asked_budget == 0 { system_budget } else { system_budget.min(asked_budget) };
    if tuned && physical_vram > 0 && physical_vram < SMALL_CARD_BUDGET {
        let reserve = env_phys.unwrap_or(SMALL_CARD_PHYS_RESERVE);
        let phys_cap = physical_vram.saturating_sub(reserve);
        budget = budget.min(phys_cap);
        if stall_trim {
            budget = budget.saturating_sub(STALL_TRIM_EXTRA);
        }
    }
    budget
}

fn target_for(budget: u64, tuned: bool, env_margin: Option<u64>) -> u64 {
    let margin = if let Some(m) = env_margin {
        m
    } else if tuned && budget > 0 && budget < SMALL_CARD_BUDGET {
        (budget / 16).max(SMALL_CARD_MARGIN_LEAST)
    } else {
        (budget / 16).max(MARGIN_LEAST)
    };
    budget.saturating_sub(margin)
}

fn hard_ceiling_for(budget: u64, tuned: bool, env_margin: Option<u64>) -> u64 {
    let target = target_for(budget, tuned, env_margin);
    if tuned && budget > 0 && budget < SMALL_CARD_BUDGET {
        budget.saturating_sub(SMALL_CARD_HARD_MARGIN).max(target)
    } else {
        target
    }
}

fn critical_for(f: Figures, phys: u64, tuned: bool, wine: bool, env_margin: Option<u64>) -> bool {
    let small_card = tuned
        && !wine
        && ((phys > 0 && phys < SMALL_CARD_BUDGET)
            || (phys == 0 && f.budget > 0 && f.budget < SMALL_CARD_BUDGET));
    f.used >= hard_ceiling_for(f.budget, tuned, env_margin)
        || (small_card && f.system > 0 && f.used >= f.system.saturating_sub(SYSTEM_CRITICAL_HEADROOM))
}

/// Lock-free pressure flags updated by [`look`] and [`may_grow`] so hot paths
/// (`host::give_chunks`, `sparse::idle_us`) can react immediately with 0 locks
/// and 0 DXGI syscalls.
static BUDGET_TIGHT: std::sync::atomic::AtomicBool = std::sync::atomic::AtomicBool::new(false);
static BUDGET_OVER: std::sync::atomic::AtomicBool = std::sync::atomic::AtomicBool::new(false);
static BUDGET_CRITICAL: std::sync::atomic::AtomicBool = std::sync::atomic::AtomicBool::new(false);

/// Whether card VRAM use is within 256 MiB of [`Figures::target`] (or `may_grow`
/// recently denied heap growth). Lock-free, safe from any lock context.
#[inline]
pub(crate) fn is_tight() -> bool {
    BUDGET_TIGHT.load(Relaxed)
}

/// Whether card VRAM use is at or above [`Figures::target`]. Lock-free, safe
/// from any lock context.
#[inline]
pub(crate) fn is_over_target() -> bool {
    BUDGET_OVER.load(Relaxed)
}

/// Whether card VRAM use is at or above [`Figures::hard_ceiling`]. Lock-free,
/// safe from any lock context.
#[inline]
pub(crate) fn is_critical() -> bool {
    BUDGET_CRITICAL.load(Relaxed)
}

/// How long figures are held when no frame begins (a load).
const HELD: Duration = Duration::from_millis(50);
const HELD_MS: u64 = 50;

/// Monotonic milliseconds since the first `look()`, for the lock-free fast path.
fn elapsed_ms() -> u64 {
    static EPOCH: std::sync::OnceLock<Instant> = std::sync::OnceLock::new();
    EPOCH.get_or_init(Instant::now).elapsed().as_millis() as u64
}

/// Lock-free seqlock cache of the last `look()` result so `may_grow` and
/// `may_place` across worker/title threads never contend on `LOOK` mutex
/// within the same frame.
struct FastLook {
    seq: AtomicU64,
    frame: AtomicU64,
    at_ms: AtomicU64,
    stall: AtomicU64,
    has: AtomicU64,
    budget: AtomicU64,
    system: AtomicU64,
    used: AtomicU64,
    heaps: AtomicU64,
}

static FAST_LOOK: FastLook = FastLook {
    seq: AtomicU64::new(0),
    frame: AtomicU64::new(0),
    at_ms: AtomicU64::new(0),
    stall: AtomicU64::new(0),
    has: AtomicU64::new(0),
    budget: AtomicU64::new(0),
    system: AtomicU64::new(0),
    used: AtomicU64::new(0),
    heaps: AtomicU64::new(0),
};

fn read_fast_look() -> Option<(u64, u64, bool, Option<Figures>, u64)> {
    let s1 = FAST_LOOK.seq.load(Acquire);
    if s1 == 0 || (s1 & 1) != 0 {
        return None;
    }
    let frame = FAST_LOOK.frame.load(Relaxed);
    let at_ms = FAST_LOOK.at_ms.load(Relaxed);
    let stall = FAST_LOOK.stall.load(Relaxed) != 0;
    let has = FAST_LOOK.has.load(Relaxed);
    let budget = FAST_LOOK.budget.load(Relaxed);
    let system = FAST_LOOK.system.load(Relaxed);
    let used = FAST_LOOK.used.load(Relaxed);
    let heaps = FAST_LOOK.heaps.load(Relaxed);
    fence(Acquire);
    let s2 = FAST_LOOK.seq.load(Relaxed);
    if s1 != s2 {
        return None;
    }
    let figs = (has != 0).then_some(Figures { budget, system, used });
    Some((frame, at_ms, stall, figs, heaps))
}

fn write_fast_look(frame: u64, at_ms: u64, stall: bool, figures: Option<Figures>, heaps: u64) {
    let s = FAST_LOOK.seq.load(Relaxed);
    FAST_LOOK.seq.store(s.wrapping_add(1), Release);
    fence(Release);
    FAST_LOOK.frame.store(frame, Relaxed);
    FAST_LOOK.at_ms.store(at_ms, Relaxed);
    FAST_LOOK.stall.store(u64::from(stall), Relaxed);
    match figures {
        Some(f) => {
            FAST_LOOK.has.store(1, Relaxed);
            FAST_LOOK.budget.store(f.budget, Relaxed);
            FAST_LOOK.system.store(f.system, Relaxed);
            FAST_LOOK.used.store(f.used, Relaxed);
        }
        None => {
            FAST_LOOK.has.store(0, Relaxed);
        }
    }
    FAST_LOOK.heaps.store(heaps, Relaxed);
    fence(Release);
    FAST_LOOK.seq.store(s.wrapping_add(2), Release);
}

/// The last look at the system: the frame and the time of it, what it
/// gave, and the bytes of the streamed textures' heaps then.
struct Look {
    frame: u64,
    at: Option<Instant>,
    stall: bool,
    figures: Option<Figures>,
    heaps: u64,
}

static LOOK: Mutex<Look> = Mutex::new(Look { frame: 0, at: None, stall: false, figures: None, heaps: 0 });

/// The figures of this frame and the streamed textures' heaps' bytes at the
/// look that gave them; the system is asked at the first call of a frame
/// (and after [`HELD`] where none begins). `None`: the system reports none,
/// or no host is made yet (the frame line's telemetry asks too, and must
/// not make one).
fn look() -> (Option<Figures>, u64) {
    // Before the look is kept: a later caller with a host gets its own.
    let Some(host) = crate::host::host_if_initialized() else {
        return (None, 0);
    };
    let frame = crate::frame::current();
    let now_ms = elapsed_ms();
    let stall = stall_trim_active();
    if let Some((snap_frame, snap_ms, snap_stall, figs, heaps)) = read_fast_look()
        && snap_frame == frame
        && snap_stall == stall
        && now_ms.saturating_sub(snap_ms) < HELD_MS
    {
        return (figs, heaps);
    }
    let mut l = LOOK.lock().unwrap_or_else(std::sync::PoisonError::into_inner);
    if l.at.is_some_and(|at| l.frame == frame && l.stall == stall && at.elapsed() < HELD) {
        return (l.figures, l.heaps);
    }
    let asked = ASKED.load(Relaxed);
    let phys = adapter_vram();
    let tuned = opt_vram_tune();
    let wine = crate::host::on_wine();
    let env_phys = env_phys_reserve();
    let env_margin = env_card_margin();
    let stall_epoch = STALL_EPOCH.load(Acquire);
    let mut stall = PAGING_STALL_ACTIVE.load(Acquire);
    let raw = host.video_memory();
    let normal_budget_opt = raw.map(|[system, _, ..]| effective_budget_for(system, asked, phys, tuned, env_phys, false));
    l.figures = raw.map(|[system, used, ..]| Figures {
        budget: effective_budget_for(system, asked, phys, tuned, env_phys, stall),
        system,
        used,
    });
    if stall
        && let (Some(f), Some(normal_budget)) = (l.figures, normal_budget_opt)
        && try_clear_paging_stall_if_unchanged(stall_epoch, crate::host::now_us(), f, normal_budget)
    {
        stall = false;
        l.figures = raw.map(|[system, used, ..]| Figures {
            budget: normal_budget,
            system,
            used,
        });
        tracing::info!(
            used_mb = f.used >> 20,
            budget_mb = normal_budget >> 20,
            "card memory: GPU paging stall cleared; restoring normal VRAM budget"
        );
    }
    let stall_relatched = PAGING_STALL_ACTIVE.load(Acquire);
    if stall_relatched && !stall {
        stall = true;
        l.figures = raw.map(|[system, used, ..]| Figures {
            budget: effective_budget_for(system, asked, phys, tuned, env_phys, true),
            system,
            used,
        });
    }
    l.heaps = crate::texheap::bytes().map_or(0, |[heaps, _]| heaps);
    PLACED_SINCE.store(0, Relaxed);
    (l.frame, l.at, l.stall) = (frame, Some(Instant::now()), stall);
    write_fast_look(frame, elapsed_ms(), stall, l.figures, l.heaps);
    let tight_256 = stall_relatched
        || l.figures.is_some_and(|f| f.used.saturating_add(256 << 20) >= f.target());
    let over = stall_relatched || l.figures.is_some_and(|f| f.used >= f.target());
    let critical = stall_relatched || l.figures.is_some_and(|f| critical_for(f, phys, tuned, wine, env_margin));
    BUDGET_TIGHT.store(tight_256, Relaxed);
    BUDGET_OVER.store(over, Relaxed);
    BUDGET_CRITICAL.store(critical, Relaxed);
    if let Some(f) = l.figures {
        let normal_target = normal_budget_opt.map_or_else(|| f.target(), |nb| target_for(nb, tuned, env_margin));
        update_auto_texture_drop(
            auto_mip_drop_enabled(phys),
            critical,
            stall_relatched,
            f.used,
            normal_target,
            crate::host::now_us(),
        );
    }
    if tuned {
        let tight = tight_256
            || l.figures.is_some_and(|f| f.used.saturating_add(crate::texheap::block_size()) >= f.target());
        crate::texheap::set_budget_tight(tight);
    }
    add(LOOKS, 1);
    if l.figures.is_some_and(|f| f.used > f.target()) {
        add(LOOKS_OVER, 1);
    }
    (l.figures, l.heaps)
}

/// The card's memory as the layer goes by it this frame; `None`: the
/// system reports no figures.
pub(crate) fn figures() -> Option<Figures> {
    look().0
}

/// Last available sample for logging. Calling look here could refresh the
/// budget and reset the allocation counters just to produce a report.
pub(crate) fn last_figures() -> Option<Figures> {
    LOOK.try_lock().ok()?.figures
}

/// The un-trimmed target VRAM threshold for `f.system` (ignoring any active
/// `STALL_TRIM_EXTRA` subtraction) so paging-stall streak detection compares
/// `f.used` against the real target rather than the already-trimmed stall target.
pub(crate) fn normal_target_for(f: Figures) -> u64 {
    let tuned = opt_vram_tune();
    let normal_budget = effective_budget_for(
        f.system,
        ASKED.load(Relaxed),
        adapter_vram(),
        tuned,
        env_phys_reserve(),
        false,
    );
    target_for(normal_budget, tuned, env_card_margin())
}

/// The texture detail the player asked for (`larp_game` `settings.rs`
/// `Target::TextureDetail`): how many levels below the title's choice every
/// streamed texture is asked for, 0 to 2. The title's own band choice is
/// replaced whole by one that takes this many bands off its answer
/// (`apps/larp` `hooks.rs` `stream_band`); the title then drops the
/// levels through its own jobs and sets its own views. Textures loaded
/// whole with their resource have no bands and keep every level.
static TEXTURE_DROP: AtomicU64 = AtomicU64::new(0);

/// Whether the title's band choice is the layer's (`stream_band` placed).
static TEXTURE_DROP_PLACED: std::sync::atomic::AtomicBool = std::sync::atomic::AtomicBool::new(false);

/// The player's texture detail: `levels` below the title's choice.
pub fn ask_texture_drop(levels: u32) {
    let levels = levels.min(MOST_TEXTURE_DROP);
    if TEXTURE_DROP.swap(u64::from(levels), Relaxed) != u64::from(levels) {
        tracing::info!("card memory: streamed textures {levels} levels below the title's choice");
    }
}

/// The most levels [`ask_texture_drop`] takes: the bands are four, and the
/// coarsest stays.
const MOST_TEXTURE_DROP: u32 = 2;

/// The levels below the title's choice; read at every band the title
/// chooses.
pub fn texture_drop() -> u32 {
    TEXTURE_DROP.load(Relaxed) as u32
}

/// Headroom below normal `target` required to begin clearing [`auto_texture_drop`] (512 MiB).
const AUTO_DROP_CLEAR_HEADROOM: u64 = 512 << 20;
/// Continuous duration VRAM must stay `>= 512 MiB` below normal `target` before clearing (10 s).
const AUTO_DROP_CLEAR_US: u64 = 10_000_000;

/// Automatic pressure-driven mip-band drop (`0` normal, `1` under critical / paging-stall pressure).
static AUTO_TEXTURE_DROP: AtomicU64 = AtomicU64::new(0);

#[derive(Default)]
struct AutoDropState {
    drop_levels: u32,
    clear_since_us: u64,
}

static AUTO_DROP_STATE: Mutex<AutoDropState> = Mutex::new(AutoDropState {
    drop_levels: 0,
    clear_since_us: 0,
});

fn parse_auto_mip_drop_env(value: Option<&str>) -> Option<bool> {
    let v = value?.trim();
    if v == "0"
        || v.eq_ignore_ascii_case("off")
        || v.eq_ignore_ascii_case("false")
        || v.eq_ignore_ascii_case("no")
    {
        Some(false)
    } else if v == "1"
        || v.eq_ignore_ascii_case("on")
        || v.eq_ignore_ascii_case("true")
        || v.eq_ignore_ascii_case("yes")
    {
        Some(true)
    } else {
        None
    }
}

fn auto_mip_drop_enabled_for(tuned: bool, wine: bool, physical_vram: u64, env_override: Option<bool>) -> bool {
    match env_override {
        Some(explicit) => explicit,
        None => tuned && !wine && physical_vram > 0 && physical_vram < SMALL_CARD_BUDGET,
    }
}

fn auto_mip_drop_enabled(physical_vram: u64) -> bool {
    static ENV: std::sync::OnceLock<Option<bool>> = std::sync::OnceLock::new();
    let env = *ENV.get_or_init(|| parse_auto_mip_drop_env(std::env::var("LARP_AUTO_MIP_DROP").ok().as_deref()));
    auto_mip_drop_enabled_for(opt_vram_tune(), crate::host::on_wine(), physical_vram, env)
}

/// Pure hysteresis state step for [`auto_texture_drop`].
///
/// - When `enabled` and (`critical` or `paging_stall`): latches `drop_levels = 1`
///   and resets the recovery timer.
/// - While latched at `1`: clears back to `0` only after `!critical && !paging_stall`
///   AND `used + 512 MiB <= target` continuously for `>= 10 s`.
/// - When `!enabled`: stays `0`.
fn step_auto_texture_drop(
    state: &mut AutoDropState,
    enabled: bool,
    critical: bool,
    paging_stall: bool,
    used: u64,
    target: u64,
    now_us: u64,
) -> u32 {
    if !enabled {
        state.drop_levels = 0;
        state.clear_since_us = 0;
        return 0;
    }
    if critical || paging_stall {
        state.drop_levels = 1;
        state.clear_since_us = 0;
        return 1;
    }
    if state.drop_levels > 0 {
        let clear_floor = target.saturating_sub(AUTO_DROP_CLEAR_HEADROOM);
        if used <= clear_floor && target > AUTO_DROP_CLEAR_HEADROOM {
            let now = now_us.max(1);
            if state.clear_since_us == 0 {
                state.clear_since_us = now;
            } else if now.saturating_sub(state.clear_since_us) >= AUTO_DROP_CLEAR_US {
                state.drop_levels = 0;
                state.clear_since_us = 0;
            }
        } else {
            state.clear_since_us = 0;
        }
    }
    state.drop_levels
}

fn update_auto_texture_drop(
    enabled: bool,
    critical: bool,
    paging_stall: bool,
    used: u64,
    target: u64,
    now_us: u64,
) {
    let (prev, next) = {
        let mut s = AUTO_DROP_STATE.lock().unwrap_or_else(std::sync::PoisonError::into_inner);
        let prev = s.drop_levels;
        let next = step_auto_texture_drop(&mut s, enabled, critical, paging_stall, used, target, now_us);
        AUTO_TEXTURE_DROP.store(u64::from(next), Relaxed);
        (prev, next)
    };
    if prev != next {
        if next > 0 {
            tracing::info!(
                auto_drop = next,
                used_mb = used >> 20,
                target_mb = target >> 20,
                critical,
                paging_stall,
                "card memory: VRAM pressure critical; temporarily dropping streamed texture detail by 1 band (LARP_AUTO_MIP_DROP=0 to disable)"
            );
        } else {
            tracing::info!(
                used_mb = used >> 20,
                target_mb = target >> 20,
                "card memory: VRAM recovered >= 512 MiB below target for 10 s; restoring full streamed texture detail"
            );
        }
    }
}

/// Lock-free automatic mip-band drop (`0` normal, `1` under critical / paging-stall
/// VRAM pressure on `< 10 GiB` GPUs). Combined with the user's explicit
/// `texture_drop()` in `stream_band`.
#[inline]
pub fn auto_texture_drop() -> u32 {
    AUTO_TEXTURE_DROP.load(Relaxed) as u32
}

/// The title's band choice is the layer's: [`ask_texture_drop`] reaches it.
pub fn texture_drop_placed() {
    TEXTURE_DROP_PLACED.store(true, Relaxed);
}

/// The texture detail's line for the menu: empty when it takes effect.
pub fn texture_drop_status() -> String {
    if TEXTURE_DROP_PLACED.load(Relaxed) {
        String::new()
    } else {
        larp_core::i18n::text("status.texture_drop_inactive").to_owned()
    }
}

/// Whether the streamed textures' heaps may grow by `bytes`: the use, with
/// what those heaps grew by since the frame's look, stays at or under the
/// target. With no figures, they may.
pub(crate) fn may_grow(bytes: u64) -> bool {
    let (Some(f), at_look) = look() else { return true };
    let grown = crate::texheap::bytes().map_or(0, |[heaps, _]| heaps.saturating_sub(at_look));
    let may = f.used + grown + bytes <= f.target();
    if !may && opt_vram_tune() {
        BUDGET_TIGHT.store(true, Relaxed);
        crate::texheap::set_budget_tight(true);
    }
    may
}

/// Optional env override of the headroom kept below [`Figures::target`] when
/// placing optional host copies on the card (`LARP_CARD_PLACE_HEADROOM_MB`).
fn env_place_headroom() -> Option<u64> {
    static BYTES: std::sync::OnceLock<Option<u64>> = std::sync::OnceLock::new();
    *BYTES.get_or_init(|| {
        std::env::var("LARP_CARD_PLACE_HEADROOM_MB")
            .ok()
            .and_then(|v| v.trim().parse::<u64>().ok())
            .map(|mb| mb.saturating_mul(1 << 20))
    })
}

/// Maximum card-memory use allowed by [`may_place`]:
/// - On `< 10 GiB` cards with `LARP_OPT_VRAM_TUNE` enabled: `target - 384 MiB`
///   (without `.max(80%)`, i.e. `<= 5,783 MiB` on a `7,895 MiB` RTX 5060) so
///   load-time and normal-play vertex/index windows stay in fast GDDR7 VRAM
///   while late-session optional `Copies` spill to PC L0 RAM before `target`.
/// - On `>= 10 GiB` cards or untuned: `(target - 128 MiB).max(80% of budget).min(target)`.
fn place_limit_for(f: Figures, tuned: bool, env_headroom: Option<u64>, env_margin: Option<u64>) -> u64 {
    let target = target_for(f.budget, tuned, env_margin);
    let small_card = tuned && f.budget > 0 && f.budget < SMALL_CARD_BUDGET;
    if small_card {
        let headroom = env_headroom.unwrap_or(384 << 20);
        target.saturating_sub(headroom).min(target)
    } else {
        let headroom = env_headroom.unwrap_or(128 << 20);
        let eighty = f.budget / 10 * 8;
        target.saturating_sub(headroom).max(eighty).min(target)
    }
}

fn place_limit(f: Figures) -> u64 {
    place_limit_for(f, opt_vram_tune(), env_place_headroom(), env_card_margin())
}

/// Whether a copy of title memory of `bytes` may be made in the card's
/// memory instead of the PC's (`crate::shadow`): with it the use stays
/// under [`place_limit`]. What was allowed since the frame's look is
/// counted with the use: a load makes many copies between two looks.
pub(crate) fn may_place(bytes: u64) -> bool {
    let Some(f) = figures() else { return true };
    let may = f.used + PLACED_SINCE.load(Relaxed) + bytes <= place_limit(f);
    if may {
        PLACED_SINCE.fetch_add(bytes, Relaxed);
    }
    may
}

/// Whether the host copies of the title's alias pool share memory as the
/// title's resources share pages (`crate::poolheap`): on a card whose
/// budget is under [`SHARE_UNDER`]. Sharing saves memory and nothing else,
/// so a card with room keeps a host copy of its own for each resource.
/// `LARP_ALIAS_SHARE=1` or `0` says it for the run, whatever the card.
pub(crate) fn share_pool() -> bool {
    static ASKED: std::sync::LazyLock<Option<bool>> =
        std::sync::LazyLock::new(|| match std::env::var("LARP_ALIAS_SHARE").as_deref() {
            Ok("1") => Some(true),
            Ok("0") => Some(false),
            _ => None,
        });
    // By the first figures there are, and then for the run: the budget
    // moves while the title runs, and a pool laid out is not taken apart.
    static BY_BUDGET: std::sync::OnceLock<bool> = std::sync::OnceLock::new();
    ASKED.unwrap_or_else(|| match BY_BUDGET.get() {
        Some(&share) => share,
        None => figures().is_some_and(|f| *BY_BUDGET.get_or_init(|| f.budget < SHARE_UNDER)),
    })
}

/// Whether the small host copies are packed into shared 256 KiB heaps
/// (`crate::copyheaps`): off by default when `opt_vram_tune()` is active
/// (because `ownedslab` + `heaps::Kind::Copies` already suballocate copies into
/// reusable slabs without hundreds of 256 KiB `CreateHeap` + `SetResidencyPriority`
/// syscalls on `larp-submit`). Enabled by default only on untuned `< 10 GiB`
/// native Windows cards; `LARP_PACK_COPIES=1` or `0` overrides for the run.
pub(crate) fn pack_copies() -> bool {
    static ASKED: std::sync::LazyLock<Option<bool>> =
        std::sync::LazyLock::new(|| match std::env::var("LARP_PACK_COPIES").as_deref() {
            Ok("1") => Some(true),
            Ok("0") => Some(false),
            _ => None,
        });
    static BY_CARD: std::sync::OnceLock<bool> = std::sync::OnceLock::new();
    ASKED.unwrap_or_else(|| match BY_CARD.get() {
        Some(&pack) => pack,
        None => figures().is_some_and(|f| {
            *BY_CARD.get_or_init(|| packs_on(crate::host::on_wine(), opt_vram_tune(), f.budget))
        }),
    })
}

/// [`pack_copies`]' rule by the card: untuned `< 10 GiB` cards on native Windows.
/// Under Wine (`vkd3d-proton`) or `opt_vram_tune()` (which uses reusable `ownedslab`
/// and `Kind::Copies` slabs), packing into 256 KiB heaps stays off unless `LARP_PACK_COPIES=1`.
fn packs_on(wine: bool, tuned: bool, budget: u64) -> bool {
    !wine && !tuned && budget > 0 && budget < SHARE_UNDER
}

/// The budget under which the alias pool's host copies share memory
/// ([`share_pool`]): as a Series S, with a host copy each, the layer held
/// 9.4 to 9.7 GB on the card. (The system's budget is under the card's
/// size: a card of 10 GB has about 9.)
const SHARE_UNDER: u64 = 10 << 30;

/// The bytes [`may_place`] allowed since the last look at the system.
static PLACED_SINCE: AtomicU64 = AtomicU64::new(0);

// What was given up and what went past the target, since the last line.
const LOOKS: usize = 0;
const LOOKS_OVER: usize = 1;
/// Kept textures dropped for budget pressure, and their bytes.
pub(crate) const KEPT_DROPPED: usize = 2;
pub(crate) const KEPT_DROPPED_BYTES: usize = 3;
/// Textures placed in a heap made past the target (no room in the heaps
/// there were), and textures larger than a heap, given one of their own.
pub(crate) const PAST_TARGET: usize = 4;
pub(crate) const OWN_HEAP: usize = 5;
/// Streamed textures placed; those of them placed on 4 KiB, and the bytes
/// that took less than the default alignment would have
/// (`crate::texheap`).
pub(crate) const PLACED: usize = 6;
pub(crate) const PLACED_SMALL: usize = 7;
pub(crate) const PLACED_SMALL_SAVED: usize = 8;
/// Kept textures dropped for the kept-mip cache ceiling (not budget pressure),
/// and their bytes.
pub(crate) const KEPT_DROPPED_CAP: usize = 9;
pub(crate) const KEPT_DROPPED_CAP_BYTES: usize = 10;
const COUNTS: usize = 11;

static COUNT: [AtomicU64; COUNTS] = [const { AtomicU64::new(0) }; COUNTS];
/// Monotonic cumulative counters for Spike Flight Recorder deltas (never swapped to zero).
static KEPT_DROPPED_TOTAL: AtomicU64 = AtomicU64::new(0);
static KEPT_DROPPED_BYTES_TOTAL: AtomicU64 = AtomicU64::new(0);

/// Counts `n` of `what` (one of the constants above).
pub(crate) fn add(what: usize, n: u64) {
    COUNT[what].fetch_add(n, Relaxed);
    if what == KEPT_DROPPED {
        KEPT_DROPPED_TOTAL.fetch_add(n, Relaxed);
    } else if what == KEPT_DROPPED_BYTES {
        KEPT_DROPPED_BYTES_TOTAL.fetch_add(n, Relaxed);
    }
}

/// Monotonic totals of kept mip textures dropped for budget pressure `(count, bytes)`.
#[inline]
pub(crate) fn kept_dropped_totals() -> (u64, u64) {
    (
        KEPT_DROPPED_TOTAL.load(Relaxed),
        KEPT_DROPPED_BYTES_TOTAL.load(Relaxed),
    )
}

/// Lock-free snapshot `(used_mb, target_mb, system_mb, in_paging_stall)` from `FAST_LOOK`
/// for opt-in Spike Flight Recorder logging (0 locks, 0 DXGI syscalls).
#[inline]
pub(crate) fn fast_snapshot_mb() -> Option<(u64, u64, u64, bool)> {
    let (_, _, stall, figs, _) = read_fast_look()?;
    let f = figs?;
    Some((f.used >> 20, f.target() >> 20, f.system >> 20, stall))
}

/// The budget's part of the account's line (`crate::hostmem` `line`), with
/// `kept` bytes of kept textures and the account `a`; the counts are since
/// the last call.
pub(crate) fn line(a: &crate::hostmem::Account, kept: u64) -> String {
    let c: [u64; COUNTS] = std::array::from_fn(|i| COUNT[i].swap(0, Relaxed));
    let mb = |b: u64| b >> 20;
    let Some(f) = figures() else {
        return "; the card's budget: the system reports no figures, so nothing is bounded".to_owned();
    };
    let mut by = [0u64; CLASSES.len()];
    for (pool, bytes) in a.largest(crate::hostmem::Place::Card) {
        by[class(pool) as usize] += bytes;
    }
    // The kept textures are the streamed pool's cache; the heaps' free
    // space is nobody's.
    let kept = kept.min(by[Class::TitleDemand as usize]);
    by[Class::TitleDemand as usize] -= kept;
    by[Class::Cache as usize] += kept + a.free[crate::hostmem::Place::Card as usize];
    let named: u64 = by.iter().sum();
    by[Class::Required as usize] += f.used.saturating_sub(named);
    let classes = CLASSES.iter().map(|&(class, name)| format!("{name} {}", mb(by[class as usize]))).collect::<Vec<_>>().join(", ");
    let heaps = crate::texheap::blocks().map_or(String::new(), |[blocks, pooled, all]| {
        format!(
            "; the streamed textures' heaps: {blocks} ({} MB pooled, {} MB block), {} MB in heaps of one texture",
            mb(pooled),
            mb(crate::texheap::block_size()),
            mb(all.saturating_sub(pooled))
        )
    });
    format!(
        "; the card's budget: target {} of a budget of {}{}, the use {} it by {}; by class: {classes} (what no pool names \
         is with the required){heaps}; since the last line: {} of {} looks over the target, {} kept textures dropped for \
         budget ({} MB) / {} for cache cap ({} MB), {} textures placed in a heap made past it, {} given a heap of their \
         own; of {} streamed textures placed {} on 4 KiB, {} MB less than at 64 KiB",
        mb(f.target()),
        mb(f.budget),
        if f.budget < f.system {
            let asked = ASKED.load(Relaxed);
            if asked != 0 && f.budget == asked.min(f.system) {
                " (--card-budget)"
            } else {
                " (phys-cap)"
            }
        } else {
            ""
        },
        if f.used > f.target() { "over" } else { "under" },
        mb(f.used.abs_diff(f.target())),
        c[LOOKS_OVER],
        c[LOOKS],
        c[KEPT_DROPPED],
        mb(c[KEPT_DROPPED_BYTES]),
        c[KEPT_DROPPED_CAP],
        mb(c[KEPT_DROPPED_CAP_BYTES]),
        c[PAST_TARGET],
        c[OWN_HEAP],
        c[PLACED],
        c[PLACED_SMALL],
        mb(c[PLACED_SMALL_SAVED]),
    )
}

#[cfg(test)]
mod tests {
    use super::{
        Figures, PAGING_STALL_ACTIVE, RECENT_CARD_WAIT_US, STALL_CLEAR_HEADROOM,
        STALL_CLEAR_WAIT_US, STALL_EPOCH, STALL_LOCK, STALL_TRIM_UNTIL_US, STALL_TRIM_US,
        SYSTEM_CRITICAL_HEADROOM, critical_for, effective_budget_for, hard_ceiling_for,
        place_limit_for, read_fast_look, should_clear_paging_stall, stall_clear_limit,
        stall_trim_active_at, target_for, try_clear_paging_stall_if_unchanged, write_fast_look,
    };
    use std::sync::atomic::Ordering::Relaxed;

    /// Serializes `cardmem::tests` that mutate process-global paging-stall state
    /// (`PAGING_STALL_ACTIVE`, `STALL_TRIM_UNTIL_US`, `STALL_EPOCH`, `RECENT_CARD_WAIT_US`)
    /// without touching production `STALL_LOCK`.
    static TEST_STALL_GUARD: std::sync::Mutex<()> = std::sync::Mutex::new(());

    struct ResetStallOnDrop;
    impl Drop for ResetStallOnDrop {
        fn drop(&mut self) {
            PAGING_STALL_ACTIVE.store(false, Relaxed);
            STALL_TRIM_UNTIL_US.store(0, Relaxed);
            RECENT_CARD_WAIT_US.store(0, Relaxed);
        }
    }

    #[test]
    fn fast_look_seqlock_round_trips_figures_and_none() {
        let mib = 1u64 << 20;
        let f = Figures { budget: 6615 * mib, system: 7127 * mib, used: 6100 * mib };
        write_fast_look(42, 1234, false, Some(f), 2048 * mib);
        let (frame, at_ms, stall, got, heaps) = read_fast_look().expect("snapshot readable");
        assert_eq!((frame, at_ms, stall, heaps), (42, 1234, false, 2048 * mib));
        let got = got.expect("figures present");
        assert_eq!((got.budget, got.system, got.used), (f.budget, f.system, f.used));

        write_fast_look(43, 1250, true, None, 0);
        let (frame, at_ms, stall, got, heaps) = read_fast_look().expect("none snapshot readable");
        assert_eq!((frame, at_ms, stall, heaps), (43, 1250, true, 0));
        assert!(got.is_none());
    }

    #[test]
    fn physical_vram_clamp_and_stall_trim_protect_8gb_rtx5060() {
        let _test_guard = TEST_STALL_GUARD.lock().unwrap_or_else(std::sync::PoisonError::into_inner);
        let _reset = ResetStallOnDrop;
        let mib = 1u64 << 20;
        let gib = 1u64 << 30;
        let phys_5060 = 7895 * mib;

        // Inflated DXGI budget (6,955 MiB on 7,895 MiB RTX 5060) is clamped to
        // physical_vram - 1,184 MiB = 6,711 MiB -> target = 6,263 MiB,
        // hard_ceiling = 6,423 MiB, place_limit = 5,879 MiB.
        let eff = effective_budget_for(6955 * mib, 0, phys_5060, true, None, false);
        assert_eq!(eff, 6711 * mib);
        let t = target_for(eff, true, None);
        assert_eq!(t, 6263 * mib);
        let hc = hard_ceiling_for(eff, true, None);
        assert_eq!(hc, 6423 * mib);
        let f = Figures { budget: eff, system: 6955 * mib, used: 5900 * mib };
        assert_eq!(place_limit_for(f, true, None, None), 5879 * mib);

        // Lower DXGI budget (6,443 MiB) or lower --card-budget (6,000 MiB) still wins.
        assert_eq!(effective_budget_for(6443 * mib, 0, phys_5060, true, None, false), 6443 * mib);
        assert_eq!(effective_budget_for(6955 * mib, 6000 * mib, phys_5060, true, None, false), 6000 * mib);

        // WDDM GPU paging stall window reduces effective budget by an extra 384 MiB (6,711 -> 6,327 MiB).
        let eff_stall = effective_budget_for(6955 * mib, 0, phys_5060, true, None, true);
        assert_eq!(eff_stall, 6327 * mib);
        assert_eq!(target_for(eff_stall, true, None), 5879 * mib);
        assert_eq!(hard_ceiling_for(eff_stall, true, None), 6039 * mib);

        // Env override `LARP_CARD_PHYS_RESERVE_MB` honored.
        assert_eq!(effective_budget_for(6955 * mib, 0, phys_5060, true, Some(1400 * mib), false), 6495 * mib);

        // >= 10 GiB cards and untuned (`LARP_OPT_VRAM_TUNE=0`) are completely untouched.
        assert_eq!(effective_budget_for(11200 * mib, 0, 12 * gib, true, None, true), 11200 * mib);
        assert_eq!(effective_budget_for(6955 * mib, 0, phys_5060, false, None, true), 6955 * mib);

        // Stall latch active/clear helper respects 10 s minimum + headroom + wait clearance.
        assert_eq!(STALL_TRIM_US, 10_000_000);
        let t0 = 10_000_000u64;
        let until = t0 + STALL_TRIM_US;
        PAGING_STALL_ACTIVE.store(true, Relaxed);
        STALL_TRIM_UNTIL_US.store(until, Relaxed);
        assert!(stall_trim_active_at(t0));
        assert!(stall_trim_active_at(t0 + 5_000_000));
        PAGING_STALL_ACTIVE.store(false, Relaxed);
        STALL_TRIM_UNTIL_US.store(0, Relaxed);
        assert!(!stall_trim_active_at(t0));

        // Hysteresis holds past 5 s and even past 10 s while used > normal_budget - 256 MiB or wait >= 10 ms.
        let stall_fig_high = Figures { budget: eff_stall, system: 6955 * mib, used: eff - STALL_CLEAR_HEADROOM + 1 };
        let stall_fig_ok = Figures { budget: eff_stall, system: 6955 * mib, used: eff - STALL_CLEAR_HEADROOM };
        assert!(!should_clear_paging_stall(t0 + 5_000_000, until, stall_fig_ok, eff, 0));
        assert!(!should_clear_paging_stall(until - 1, until, stall_fig_ok, eff, 0));
        assert!(!should_clear_paging_stall(until, until, stall_fig_high, eff, 0));
        assert!(!should_clear_paging_stall(until + 5_000_000, until, stall_fig_high, eff, 0));
        assert!(!should_clear_paging_stall(until, until, stall_fig_ok, eff, STALL_CLEAR_WAIT_US));
        assert!(should_clear_paging_stall(until, until, stall_fig_ok, eff, STALL_CLEAR_WAIT_US - 1));

        // Regression test: on 8 GB RTX 5060 (normal_budget = 6,711 MiB, eff_stall = 6,327 MiB,
        // system = 6,843 MiB), used = 6,230 MiB is > 6,071 MiB (old deadlocked eff_stall - 256)
        // yet well below normal_budget - 256 = 6,455 MiB and > 256 MiB below system -> clears cleanly!
        let rtx5060_mid = Figures { budget: eff_stall, system: 6843 * mib, used: 6230 * mib };
        assert!(should_clear_paging_stall(until, until, rtx5060_mid, eff, 1_500));
        // But if raw DXGI system headroom is < 256 MiB (used = 6,600 of 6,843), keep holding!
        let rtx5060_near_sys = Figures { budget: eff_stall, system: 6843 * mib, used: 6600 * mib };
        assert!(!should_clear_paging_stall(until, until, rtx5060_near_sys, eff, 0));
    }

    #[test]
    fn proactive_critical_triggers_before_dxgi_saturation_on_small_tuned_cards() {
        let mib = 1u64 << 20;
        let gib = 1u64 << 30;
        let phys_5060 = 7895 * mib;

        // With LARP_CARD_PHYS_RESERVE_MB=0 / LARP_CARD_MARGIN_MB=0, hard_ceiling == 6955 MiB,
        // yet proactive Critical triggers at system - 256 MiB (6699 MiB) on < 10 GiB tuned non-Wine.
        let f_below = Figures {
            budget: 6955 * mib,
            system: 6955 * mib,
            used: 6955 * mib - SYSTEM_CRITICAL_HEADROOM - 1,
        };
        let f_at = Figures {
            budget: 6955 * mib,
            system: 6955 * mib,
            used: 6955 * mib - SYSTEM_CRITICAL_HEADROOM,
        };
        assert!(!critical_for(f_below, phys_5060, true, false, Some(0)));
        assert!(critical_for(f_at, phys_5060, true, false, Some(0)));

        // Untuned, Wine, and >= 10 GiB cards do not trigger proactive system-headroom Critical.
        assert!(!critical_for(f_at, phys_5060, false, false, Some(0)));
        assert!(!critical_for(f_at, phys_5060, true, true, Some(0)));
        let f12 = Figures {
            budget: 12 * gib,
            system: 12 * gib,
            used: 12 * gib - SYSTEM_CRITICAL_HEADROOM,
        };
        assert!(!critical_for(f12, 12 * gib, true, false, Some(0)));
    }

    #[test]
    fn paging_stall_does_not_clear_on_concurrent_relatch_and_handles_low_budget_and_no_present() {
        let _test_guard = TEST_STALL_GUARD.lock().unwrap_or_else(std::sync::PoisonError::into_inner);
        let _reset = ResetStallOnDrop;
        let mib = 1u64 << 20;
        let t0 = 50_000_000u64;
        let until = t0 + STALL_TRIM_US;
        let ok_fig = Figures { budget: 6000 * mib, system: 6955 * mib, used: 5000 * mib };

        // 1. Concurrent relatch bumps STALL_EPOCH and prevents stale look() clear.
        {
            let _guard = STALL_LOCK.lock().unwrap_or_else(std::sync::PoisonError::into_inner);
            STALL_EPOCH.fetch_add(1, std::sync::atomic::Ordering::AcqRel);
            PAGING_STALL_ACTIVE.store(true, Relaxed);
            STALL_TRIM_UNTIL_US.store(until, Relaxed);
            RECENT_CARD_WAIT_US.store(0, Relaxed);
        }
        let observed_epoch = STALL_EPOCH.load(std::sync::atomic::Ordering::Acquire);
        {
            let _guard = STALL_LOCK.lock().unwrap_or_else(std::sync::PoisonError::into_inner);
            STALL_EPOCH.fetch_add(1, std::sync::atomic::Ordering::AcqRel);
            STALL_TRIM_UNTIL_US.store(until + 5_000_000, Relaxed);
            RECENT_CARD_WAIT_US.store(u64::MAX, Relaxed);
        }
        assert!(!try_clear_paging_stall_if_unchanged(observed_epoch, until, ok_fig, ok_fig.budget));
        assert!(PAGING_STALL_ACTIVE.load(Relaxed));

        // 2. Low-budget (<= 256 MiB) uses budget / 2 instead of saturating to 0.
        for low_budget in [256 * mib, 128 * mib] {
            assert_eq!(stall_clear_limit(low_budget), low_budget / 2);
            let fig_above = Figures { budget: low_budget, system: low_budget, used: low_budget / 2 + 1 };
            let fig_at = Figures { budget: low_budget, system: low_budget, used: low_budget / 2 };
            assert!(!should_clear_paging_stall(until, until, fig_above, low_budget, 0));
            assert!(should_clear_paging_stall(until, until, fig_at, low_budget, 0));
        }

        // 3. Missing Present (RECENT_CARD_WAIT_US == u64::MAX) holds past 10 s and clears at 20 s.
        assert!(!should_clear_paging_stall(until, until, ok_fig, ok_fig.budget, u64::MAX));
        assert!(!should_clear_paging_stall(until + STALL_TRIM_US - 1, until, ok_fig, ok_fig.budget, u64::MAX));
        assert!(should_clear_paging_stall(until + STALL_TRIM_US, until, ok_fig, ok_fig.budget, u64::MAX));

        // 4. Unchanged epoch clears cleanly once >= 10 s, headroom restored, and wait < 10 ms.
        {
            let _guard = STALL_LOCK.lock().unwrap_or_else(std::sync::PoisonError::into_inner);
            STALL_TRIM_UNTIL_US.store(until, Relaxed);
            RECENT_CARD_WAIT_US.store(STALL_CLEAR_WAIT_US - 1, Relaxed);
        }
        let fresh_epoch = STALL_EPOCH.load(std::sync::atomic::Ordering::Acquire);
        assert!(try_clear_paging_stall_if_unchanged(fresh_epoch, until, ok_fig, ok_fig.budget));
        assert!(!PAGING_STALL_ACTIVE.load(Relaxed));
        assert_eq!(STALL_TRIM_UNTIL_US.load(Relaxed), 0);
        RECENT_CARD_WAIT_US.store(0, Relaxed);
    }

    #[test]
    fn target_and_place_limit_protect_8gb_cards_and_preserve_large_cards() {
        let mib = 1u64 << 20;
        let gib = 1u64 << 30;

        // 8 GB-class RTX 5060 (6,711 MiB effective budget):
        // target margin = max(budget/16, 448 MiB) = 448 MiB -> target = 6,263 MiB,
        // hard_ceiling = budget - 288 MiB = 6,423 MiB,
        // place_limit = target - 384 MiB = 5,879 MiB (without `.max(80%)`).
        let f8 = Figures { budget: 6711 * mib, system: 6955 * mib, used: 5900 * mib };
        let t8 = target_for(f8.budget, true, None);
        assert_eq!(f8.budget - t8, (f8.budget / 16).max(448 * mib));
        let hc8 = hard_ceiling_for(f8.budget, true, None);
        assert_eq!(hc8, f8.budget - 288 * mib);
        assert!(hc8 > t8);
        let lim8 = place_limit_for(f8, true, None, None);
        assert_eq!(lim8, t8 - 384 * mib);

        // Smaller <10 GiB budget hits the 448 MiB margin floor cleanly.
        let f6 = Figures { budget: 6000 * mib, system: 6000 * mib, used: 4500 * mib };
        assert_eq!(f6.budget - target_for(f6.budget, true, None), 448 * mib);

        // Untuned (`LARP_OPT_VRAM_TUNE=0`) reverts cleanly to stock 1/16 margin + 128 MiB headroom + 80% floor
        // and hard_ceiling == target.
        let t8_stock = target_for(7127 * mib, false, None);
        assert_eq!(7127 * mib - t8_stock, (7127 * mib) / 16);
        assert_eq!(hard_ceiling_for(7127 * mib, false, None), t8_stock);
        let f8_stock = Figures { budget: 7127 * mib, system: 7127 * mib, used: 5977 * mib };
        let lim8_stock = place_limit_for(f8_stock, false, None, None);
        assert!(lim8_stock > f8_stock.budget / 10 * 8 && lim8_stock <= t8_stock);
        assert_eq!(lim8_stock, t8_stock - 128 * mib);

        // >= 10 GiB card keeps stock 1/16 margin, hard_ceiling == target, and 128 MiB headroom + 80% floor.
        let f12 = Figures { budget: 12 * gib, system: 12 * gib, used: 6 * gib };
        let t12 = target_for(f12.budget, true, None);
        assert_eq!(f12.budget - t12, (12 * gib) / 16);
        assert_eq!(hard_ceiling_for(f12.budget, true, None), t12);
        assert_eq!(place_limit_for(f12, true, None, None), t12 - 128 * mib);

        // Env overrides (`LARP_CARD_MARGIN_MB`, `LARP_CARD_PLACE_HEADROOM_MB`) are honored.
        assert_eq!(target_for(f8.budget, true, Some(400 * mib)), f8.budget - 400 * mib);
        assert_eq!(
            place_limit_for(f8, true, Some(256 * mib), Some(400 * mib)),
            f8.budget - 400 * mib - 256 * mib
        );

        let f4 = Figures { budget: 3500 * mib, system: 3500 * mib, used: 2000 * mib };
        assert!(place_limit_for(f4, true, None, None) <= target_for(f4.budget, true, None));
    }

    #[test]
    fn pack_copies_applies_to_untuned_under_10gb_windows_cards_and_skips_tuned_and_wine() {
        use super::packs_on;

        let gb = |n: u64| n << 30;
        // Untuned < 10 GiB native Windows cards: packed into 256 KiB heaps.
        assert!(packs_on(false, false, gb(6) + (512 << 20)));
        assert!(packs_on(false, false, gb(10) - 1));
        // Tuned cards (ownedslab + Kind::Copies), >= 10 GiB cards, and Wine stay off by default.
        assert!(!packs_on(false, true, gb(6) + (512 << 20)));
        assert!(!packs_on(false, true, gb(10) - 1));
        assert!(!packs_on(false, false, gb(10)));
        assert!(!packs_on(false, false, gb(15)));
        assert!(!packs_on(false, false, 0));
        assert!(!packs_on(true, false, gb(6) + (512 << 20)));
        assert!(!packs_on(true, false, gb(10) - 1));
    }

    #[test]
    fn auto_texture_drop_latches_on_critical_and_clears_after_10s_with_512mib_headroom() {
        use super::{
            AUTO_DROP_CLEAR_HEADROOM, AUTO_DROP_CLEAR_US, AutoDropState,
            auto_mip_drop_enabled_for, parse_auto_mip_drop_env, step_auto_texture_drop,
        };

        const MIB: u64 = 1 << 20;
        const GIB: u64 = 1 << 30;
        let target = 6263 * MIB;
        let clear_floor = target - AUTO_DROP_CLEAR_HEADROOM;

        // Default enablement: < 10 GiB tuned non-Wine only; explicit env always wins.
        assert!(auto_mip_drop_enabled_for(true, false, 7895 * MIB, None));
        assert!(!auto_mip_drop_enabled_for(true, false, 12 * GIB, None));
        assert!(!auto_mip_drop_enabled_for(false, false, 7895 * MIB, None));
        assert!(!auto_mip_drop_enabled_for(true, true, 7895 * MIB, None));
        assert!(!auto_mip_drop_enabled_for(true, false, 7895 * MIB, parse_auto_mip_drop_env(Some("0"))));
        assert!(auto_mip_drop_enabled_for(false, false, 12 * GIB, parse_auto_mip_drop_env(Some("1"))));

        let mut s = AutoDropState::default();
        // Normal play: stays 0.
        assert_eq!(step_auto_texture_drop(&mut s, true, false, false, 6000 * MIB, target, 1_000_000), 0);
        // Critical triggers latch -> 1.
        assert_eq!(step_auto_texture_drop(&mut s, true, true, false, 6450 * MIB, target, 2_000_000), 1);
        // Dropping below target but < 512 MiB headroom does NOT start timer.
        assert_eq!(step_auto_texture_drop(&mut s, true, false, false, clear_floor + 1, target, 3_000_000), 1);
        assert_eq!(s.clear_since_us, 0);
        // Reaching >= 512 MiB below target starts timer at t = 4s.
        assert_eq!(step_auto_texture_drop(&mut s, true, false, false, clear_floor, target, 4_000_000), 1);
        assert_eq!(s.clear_since_us, 4_000_000);
        // Still latched at 9.999 s after start.
        assert_eq!(
            step_auto_texture_drop(&mut s, true, false, false, clear_floor, target, 4_000_000 + AUTO_DROP_CLEAR_US - 1),
            1
        );
        // A brief excursion above clear_floor resets the 10 s recovery window.
        assert_eq!(step_auto_texture_drop(&mut s, true, false, false, clear_floor + 16 * MIB, target, 15_000_000), 1);
        assert_eq!(s.clear_since_us, 0);
        // Restart recovery at t = 20 s; clears cleanly at t = 30 s.
        assert_eq!(step_auto_texture_drop(&mut s, true, false, false, clear_floor - 64 * MIB, target, 20_000_000), 1);
        assert_eq!(
            step_auto_texture_drop(&mut s, true, false, false, clear_floor - 64 * MIB, target, 20_000_000 + AUTO_DROP_CLEAR_US - 1),
            1
        );
        assert_eq!(
            step_auto_texture_drop(&mut s, true, false, false, clear_floor - 64 * MIB, target, 20_000_000 + AUTO_DROP_CLEAR_US),
            0
        );
        // Paging stall also latches -> 1, and disabling resets to 0.
        assert_eq!(step_auto_texture_drop(&mut s, true, false, true, 5000 * MIB, target, 40_000_000), 1);
        assert_eq!(step_auto_texture_drop(&mut s, false, true, true, 6800 * MIB, target, 41_000_000), 0);
    }
}
