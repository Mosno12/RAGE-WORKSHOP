//! Host pipelines are made by workers, from the start on: every pipeline
//! the list of an earlier run names ([`listed`], `super::created`) and
//! every one the title creates is queued at once, and the title is kept at
//! its menu until the queue is empty ([`holding_input`]), with the count
//! across the top of the picture ([`progress`]). Translating a shader and
//! the host driver's compile take from milliseconds to seconds each, and
//! the title draws with any of its 84,000 pipelines with no word before:
//! made at the first draw, each held the title's thread for its making
//! (one run: 1,050 first uses in 19 minutes of driving, 809 made by
//! title threads).
//!
//! A draw or dispatch whose pipeline is still not made (a first run has no
//! list, and the title creates its second batch 23 s before its world)
//! asks for it ahead of the queue and waits ([`ready`]).
//!
//! By default, a graphics pipeline made before any draw asked for it is released as
//! soon as it is made ([`Pending::make`]): what its making leaves is its
//! cached blob on disk (`super::blobs`), compiled if the host had none or
//! refused the one it had, and the first draw with it makes it again from
//! that blob, in milliseconds, on the thread that asks ([`claim`]). Kept
//! alive, each of the 95,000 held its own cache of the driver's code and
//! its SPIR-V in the host's memory for the whole run (11.7 GB resident in
//! one run, the size of the blobs on disk), for the few thousand a
//! session draws with. Set `keep_graphics_pipelines = on` or
//! `LARP_KEEP_GRAPHICS_PIPELINES=1` to retain those pipelines through first use.
//!
//! A compute pipeline is kept from its making on, as the title holds its
//! own: it creates each of its few thousand before its world. They are the
//! slowest to make again from a blob, a thread that dispatches with one not
//! made makes it itself, and a dispatch dropped meanwhile loses what later
//! passes and frames read ([`Pending::lasting`]).

use std::collections::{BTreeSet, VecDeque};
use std::sync::atomic::{AtomicBool, AtomicU8, AtomicU32, AtomicU64, AtomicUsize, Ordering};
use std::sync::{Arc, Condvar, Mutex, OnceLock, RwLock};
use std::time::{Duration, Instant};

use larp_core::fx::{FxHashMap, FxHashSet};

use super::Shader;
use super::host::{GraphicsState, HostPipeline};

const MADE_UNMADE: u8 = 0;
const MADE_FAILED: u8 = 1;
const MADE_READY: u8 = 2;

enum MadeState {
    Unmade,
    Failed,
    Ready(Arc<HostPipeline>),
}

/// What a host pipeline is made from, and the host pipeline once made.
pub(crate) struct Pending {
    shaders: Vec<Arc<Shader>>,
    pub(crate) graphics: Option<Arc<GraphicsState>>,
    queue_state: AtomicU8,
    /// The worker making it now, as its index plus one; 0 while no worker
    /// is ([`Queue::pop`] sets it, the worker clears it when done): whose
    /// priority a thread that waits for it raises ([`boost_maker`]).
    maker: AtomicU32,
    /// Fast lock-free mirror of [`Pending::made`] (`MADE_UNMADE`, `MADE_FAILED`, `MADE_READY`).
    made_ready: AtomicU8,
    /// Resident D3D12 PSO wrapped in `Arc` so cold entries with disk blobs can
    /// be safely LRU-evicted and retired via `crate::host::retire` without
    /// releasing any `ID3D12PipelineState` still in flight on the GPU.
    made: RwLock<MadeState>,
    /// Last frame a draw or dispatch used this pipeline (for runtime PSO LRU eviction).
    last_used_frame: AtomicU64,
    /// What identifies it across runs (shader containers and state).
    key: String,
    /// The frame a draw or dispatch first asked for it in ([`first_ask`]).
    asked: AtomicU64,
    /// It was made with nothing asking for it and released
    /// ([`Pending::make`]): the title's creation of it queues it no more
    /// ([`queue`]), the first draw or dispatch with it does.
    warmed: AtomicBool,
    /// Already queued onto [`TRICKLE_COMPUTE`] so duplicate `listed()` +
    /// `created()` registrations never push the same pipeline twice.
    trickle_queued: AtomicBool,
    /// Created by the title during its world's load (after the menu's hold,
    /// before the render phases): made and kept, since the world draws it
    /// within seconds ([`created`]).
    world: AtomicBool,
    /// Draws and dispatches dropped while it was being made: how many, the
    /// first and the last frame ([`note_dropped`]).
    #[cfg(feature = "diagnostics")]
    dropped: Mutex<Option<(u64, u64, u64)>>,
    /// A budgeted wait already dropped a draw or dispatch with this
    /// pipeline. While `queue_state == MAKING`, non-lasting graphics PSOs may
    /// keep dropping cleanly up to [`MAX_MAKING_DROP_FRAMES`] (`60` frames)
    /// from [`Pending::first_drop_frame`] before escalating to `wait_for()`.
    dropped_once: AtomicBool,
    /// First frame on which a budgeted wait dropped a draw with this pipeline
    /// (`u64::MAX` until first drop).
    first_drop_frame: AtomicU64,
    /// The quad mask variant of this one's pipeline ([`Pending::quad_of`]),
    /// made with its graphics state.
    base: Option<Arc<Pending>>,
}

// SAFETY: D3D12 objects are free-threaded; the graphics state (whose input
// elements point into its own names) is only read after creation.
unsafe impl Send for Pending {}
// SAFETY: as above.
unsafe impl Sync for Pending {}

impl Pending {
    pub(crate) fn new(shaders: Vec<Arc<Shader>>, graphics: Option<Arc<GraphicsState>>) -> Pending {
        let described = graphics.as_deref().map(GraphicsState::describe);
        Self::new_described(shaders, graphics, described.as_deref().unwrap_or(""))
    }

    pub(crate) fn new_described(
        shaders: Vec<Arc<Shader>>,
        graphics: Option<Arc<GraphicsState>>,
        described: &str,
    ) -> Pending {
        let key = key_of_described(shaders.iter().map(|s| (s.stage, s.hash.as_str())), described);
        Pending {
            shaders,
            graphics,
            queue_state: AtomicU8::new(NOT_QUEUED),
            maker: AtomicU32::new(0),
            made_ready: AtomicU8::new(MADE_UNMADE),
            made: RwLock::new(MadeState::Unmade),
            last_used_frame: AtomicU64::new(0),
            key,
            asked: AtomicU64::new(u64::MAX),
            warmed: AtomicBool::new(false),
            trickle_queued: AtomicBool::new(false),
            world: AtomicBool::new(false),
            #[cfg(feature = "diagnostics")]
            dropped: Mutex::new(None),
            dropped_once: AtomicBool::new(false),
            first_drop_frame: AtomicU64::new(u64::MAX),
            base: None,
        }
    }

    /// What the quad mask variant of `base`'s host pipeline is made from
    /// (`super::quad_pipeline`): the same shaders and graphics state, and a key
    /// of its own.
    pub(crate) fn quad_of(base: &Arc<Pending>) -> Pending {
        Pending {
            shaders: base.shaders.clone(),
            graphics: None,
            queue_state: AtomicU8::new(NOT_QUEUED),
            maker: AtomicU32::new(0),
            made_ready: AtomicU8::new(MADE_UNMADE),
            made: RwLock::new(MadeState::Unmade),
            last_used_frame: AtomicU64::new(0),
            key: quad_key(&base.key),
            asked: AtomicU64::new(u64::MAX),
            warmed: AtomicBool::new(false),
            trickle_queued: AtomicBool::new(false),
            world: AtomicBool::new(false),
            #[cfg(feature = "diagnostics")]
            dropped: Mutex::new(None),
            dropped_once: AtomicBool::new(false),
            first_drop_frame: AtomicU64::new(u64::MAX),
            base: Some(base.clone()),
        }
    }

    #[inline]
    fn is_made(&self) -> bool {
        self.made_ready.load(Ordering::Acquire) != MADE_UNMADE
    }

    #[inline]
    fn get_ready(&self, frame: u64) -> Option<Arc<HostPipeline>> {
        if self.made_ready.load(Ordering::Acquire) != MADE_READY {
            return None;
        }
        let guard = self.made.read().unwrap_or_else(|e| e.into_inner());
        let MadeState::Ready(hp) = &*guard else {
            return None;
        };
        mark_last_used(&self.last_used_frame, frame);
        Some(Arc::clone(hp))
    }

    /// Transitions `MadeState::Unmade` to `Ready(Arc::new(hp))` or `Failed`
    /// under `QUEUE`, updating `made_ready`, `last_used_frame`, and
    /// `queue_state = MADE`. Returns `true` if a live `HostPipeline` was
    /// newly installed (retiring any duplicate outside locks).
    fn store_made(&self, made: Option<HostPipeline>) -> bool {
        let mut duplicate: Option<HostPipeline> = None;
        let stored_ready = {
            let _queue = QUEUE.lock().unwrap_or_else(|e| e.into_inner());
            let mut guard = self.made.write().unwrap_or_else(|e| e.into_inner());
            match (&*guard, made) {
                (MadeState::Unmade, Some(hp)) => {
                    *guard = MadeState::Ready(Arc::new(hp));
                    let initial_used = if self.asked.load(Ordering::Relaxed) != u64::MAX {
                        crate::frame::current()
                    } else {
                        0
                    };
                    self.last_used_frame.store(initial_used, Ordering::Release);
                    self.made_ready.store(MADE_READY, Ordering::Release);
                    self.queue_state.store(MADE, Ordering::Release);
                    true
                }
                (MadeState::Unmade, None) => {
                    *guard = MadeState::Failed;
                    self.made_ready.store(MADE_FAILED, Ordering::Release);
                    self.queue_state.store(MADE, Ordering::Release);
                    false
                }
                (_, Some(hp)) => {
                    duplicate = Some(hp);
                    false
                }
                (_, None) => false,
            }
        };
        if let Some(hp) = duplicate {
            crate::host::retire(hp);
        }
        stored_ready
    }

    /// What identifies it across runs ([`key_of`]).
    pub(crate) fn key(&self) -> &str {
        &self.key
    }

    /// Makes the host pipeline, and keeps it if it is a compute pipeline,
    /// if a draw has asked for it or if it cannot be made (which is kept
    /// as the answer); a graphics pipeline nothing has asked for is
    /// released, its blob on disk, and stands as not queued again. That
    /// choice is made under the queue's lock, where a first ask queues it
    /// ([`start`]): an ask before the choice is seen by it, and one after
    /// finds the pipeline not queued.
    fn make(&self) {
        if self.is_made() {
            return;
        }
        if let Some(why) = left_out(&self.shaders) {
            tracing::info!(pipeline = %self.key, reason = why, "pipeline: left out");
            let _ = self.store_made(None);
            let (lock, done) = &DONE;
            let _held = lock.lock().unwrap_or_else(|e| e.into_inner());
            done.notify_all();
            return;
        }
        let host = || match &self.base {
            None => HostPipeline::new(&self.shaders, self.graphics.as_deref(), false),
            Some(base) => {
                let made = HostPipeline::new(&self.shaders, base.graphics.as_deref(), true);
                if let Some(p) = &made {
                    tracing::debug!(shaders = ?self.shaders, pixel_stage_added = p.quad_stage, "quad mask variant: made");
                    #[cfg(feature = "diagnostics")]
                    crate::draw::quad_variant_made(p.quad_stage);
                }
                made
            }
        };
        // A graphics pipeline nothing has asked for is made only for its
        // blob (released below), so not at all when its blob is there
        // already (`super::blobs::unless_on_disk`): at a start after the
        // first, the listed ones were all read and created from their blobs
        // and released again, 102,687 in 43 to 47 s of the menu's hold
        // (two runs: 17 GB of blobs read). A draw asking for it
        // since makes it now; one asking later finds it released.
        // In resident mode an existing blob must still become a live D3D12
        // object during warmup, including for a quad-mask variant. Graphics
        // pipelines that draws asked for in earlier runs (`drawn-pipelines.txt`)
        // are also kept resident unless opted out or Windows commit headroom is low.
        let compute = self.computes();
        let commit_low = DRAWN_COMMIT_LOW.load(Ordering::Relaxed);
        let small_vram_tuned = is_small_vram_tuned();
        let vram_tight = crate::cardmem::is_tight();
        let kept = KEPT_FOR_DRAWS.load(Ordering::Relaxed);
        let kept_compute = KEPT_COMPUTE.load(Ordering::Relaxed);
        let lru_limit = keep_lru_limit();
        // On < 10 GiB tuned cards, cap unasked prewarmed graphics PSO residency
        // (`keep_drawn`, `keep_quad`, `world`, and `keep_lru`) at `!is_tight() &&
        // kept < keep_lru_limit()` so excess prewarmed PSOs warm their disk blobs
        // only via `release_if_unasked` without occupying driver VRAM until drawn.
        // Previously-drawn compute PSOs (`drawn_before`) also stay resident during
        // startup prewarm up to the runtime compute LRU cap (`1,536` on < 10 GiB,
        // `4,096` on >= 10 GiB) when `!commit_low && !vram_tight`, eliminating
        // synchronous world-entry `wait_for` stalls while staying bounded by LRU.
        let prewarm_room = prewarm_residency_room(small_vram_tuned, vram_tight, kept, lru_limit);
        let compute_prewarm_room =
            compute_prewarm_residency_room(small_vram_tuned, commit_low, vram_tight, kept_compute);
        let keep_drawn = if compute {
            compute_prewarm_room && keep_drawn_pipeline(&self.key)
        } else {
            prewarm_room && keep_drawn_pipeline(&self.key)
        };
        // A quad mask variant is kept once made, under the same commit
        // guard as the drawn ones: the runs list a few hundred
        // (`super::created::note_quad`) and make them while the title is
        // held; released there, each was made again at its first draw, and
        // drawn whole with its base pipeline until then ([`ready`]), which
        // shows (dithered clouds flickering).
        let keep_quad = !compute && prewarm_room && keeps_quad_variant(self.base.is_some(), commit_low);
        // One the title created during its world's load (`LARP_KEEP_WORLD_LOAD`)
        // is made and kept too, as if a draw had asked for it, under the same
        // commit guard as the drawn ones and the quad mask variants.
        let world = !compute
            && prewarm_room
            && kept_under_commit_guard(self.world.load(Ordering::Relaxed), commit_low);
        let keep_lru = !compute && keep_lru_room_for(lru_limit, commit_low, vram_tight, kept);
        let keep_resident =
            keep_resident_policy(compute, keep_graphics_pipelines(), keep_quad, keep_drawn, world, keep_lru);
        let warming = self.needs_blob_only(keep_resident);
        // A pipeline made only for its blob, whose blob the warm manifest
        // names and is on disk, is passed over without being described
        // (`super::manifest`): no translation, no root signature.
        let expected = if warming { super::manifest::expected(&self.key) } else { None };
        let decision = super::manifest::warm_decision(
            super::manifest::mode(),
            warming,
            expected.is_some(),
            expected.as_deref().is_some_and(super::blobs::on_disk),
        );
        let skip = decision == super::manifest::Warm::Skip;
        let warmed = warm_or_make(
            skip,
            || {
                forget_described();
                let (made, passed) = super::blobs::unless_on_disk(warming, host);
                let name = super::blobs::take_last_name();
                let checked = match (decision, expected.as_deref()) {
                    (super::manifest::Warm::Verify, Some(expected)) => {
                        super::manifest::verified(&self.key, expected, name.as_deref())
                    }
                    _ => true,
                };
                if made.is_some() || passed {
                    super::blobs::note_warmed_key(&self.key);
                    super::manifest::note(&self.key, name, super::samplers::take_run_own());
                } else if !checked {
                    super::manifest::forget(&self.key);
                }
                (made, passed)
            },
            || self.release_if_unasked(keep_resident),
            || {
                forget_described();
                let made = host();
                if made.is_some() {
                    super::blobs::note_warmed_key(&self.key);
                    let name = super::blobs::take_last_name();
                    super::manifest::note(&self.key, name, super::samplers::take_run_own());
                }
                made
            },
        );
        if skip {
            super::blobs::note_warmed_key(&self.key);
        }
        // Passed over and released: only now is it not made.
        let (passed_over, skipped) = passed_over_counted(skip, warmed.is_none());
        if passed_over {
            super::blobs::PASSED_OVER.fetch_add(1, Ordering::Relaxed);
        }
        if skipped {
            super::manifest::SKIPPED.fetch_add(1, Ordering::Relaxed);
        }
        let Some(made) = warmed else {
            let (lock, done) = &DONE;
            let _held = lock.lock().unwrap_or_else(|e| e.into_inner());
            done.notify_all();
            return;
        };
        if made.is_none() || !self.release_if_unasked(keep_resident) {
            let stored_ready = self.store_made(made);
            if stored_ready {
                if world {
                    WORLD_LOAD_KEPT.fetch_add(1, Ordering::Relaxed);
                }
                let kept = if compute { &KEPT_COMPUTE } else { &KEPT_FOR_DRAWS };
                let prev = kept.fetch_add(1, Ordering::Relaxed);
                if (keep_drawn || keep_quad || world || keep_lru)
                    && (prev + 1).is_multiple_of(DRAWN_COMMIT_CHECK_STRIDE)
                {
                    refresh_drawn_commit_guard();
                }
            }
        } else {
            RELEASED.fetch_add(1, Ordering::Relaxed);
            drop(made);
        }
        {
            let (lock, done) = &DONE;
            let _held = lock.lock().unwrap_or_else(|e| e.into_inner());
            done.notify_all();
        }
        #[cfg(feature = "diagnostics")]
        if let Some((count, first, last)) = self.dropped.lock().unwrap_or_else(|e| e.into_inner()).take() {
            tracing::debug!(
                count,
                first,
                last,
                shaders = %self.named(),
                "pipeline: made after draws or dispatches with it were dropped while it was being made"
            );
        }
    }

    /// Leaves a disk-warmed pipeline available to be queued by its first
    /// draw. An ask racing the warmup observes this change under QUEUE.
    pub(super) fn release_if_unasked(&self, keep_resident: bool) -> bool {
        if keep_resident {
            return false;
        }
        let _queue = QUEUE.lock().unwrap_or_else(|e| e.into_inner());
        if self.asked.load(Ordering::Relaxed) != u64::MAX {
            return false;
        }
        self.warmed.store(true, Ordering::Relaxed);
        self.queue_state.store(NOT_QUEUED, Ordering::Relaxed);
        true
    }

    pub(super) fn needs_blob_only(&self, keep_resident: bool) -> bool {
        !keep_resident && self.asked.load(Ordering::Relaxed) == u64::MAX
    }

    /// Whether it is a compute pipeline.
    fn computes(&self) -> bool {
        matches!(self.shaders.as_slice(), [only] if only.stage == "compute")
    }

    /// What the host driver compiles for it, one key per shader ([`Queue::pop`]):
    /// the shared container (never freed), and the low bit for a quad mask
    /// variant's pixel stage, which is a program of its own.
    fn stage_keys(&self) -> impl Iterator<Item = usize> + '_ {
        let quad = self.base.is_some();
        self.shaders
            .iter()
            .map(move |s| Arc::as_ptr(s) as usize | usize::from(quad && s.stage == "pixel"))
    }


    /// Whether what a draw or dispatch with it would have written can be
    /// lost for good when it is dropped ([`wait_lasting`]): a dispatch's
    /// results are read by later passes and frames, and the title's
    /// decoration bake draws its characters' skin once, while it loads.
    fn lasting(&self) -> bool {
        self.computes()
            || self.shaders.iter().any(|s| crate::draw::BAKE_PIXEL_SHADERS.contains(&s.hash.as_str()))
    }

    /// Its shaders with the title's names for them, from their containers
    /// (diagnostics).
    #[cfg(feature = "diagnostics")]
    fn named(&self) -> String {
        let named: Vec<String> = self
            .shaders
            .iter()
            .map(|s| format!("{} {} {}", s.stage, s.hash, entry_name(&s.container).unwrap_or("?")))
            .collect();
        named.join(", ")
    }
}

/// What identifies a title pipeline across runs: its shaders, by stage and
/// container hash, and a preformatted `GraphicsState::describe()` string.
pub(crate) fn key_of_described<'a>(
    shaders: impl Iterator<Item = (&'a str, &'a str)>,
    described: &str,
) -> String {
    let mut key = blake3::Hasher::new();
    for (stage, hash) in shaders {
        key.update(stage.as_bytes());
        key.update(hash.as_bytes());
    }
    key.update(described.as_bytes());
    key.finalize().to_hex()[..32].to_owned()
}

/// What identifies a title pipeline across runs: its shaders, by stage and
/// container hash, and all its graphics state holds.
#[cfg_attr(not(test), allow(dead_code))]
pub(crate) fn key_of<'a>(shaders: impl Iterator<Item = (&'a str, &'a str)>, graphics: Option<&GraphicsState>) -> String {
    let described = graphics.map(GraphicsState::describe);
    key_of_described(shaders, described.as_deref().unwrap_or(""))
}

/// The title's name of a shader (`PS_<name>_<hash>_Wrapped`), as its
/// container holds it (diagnostics).
#[cfg(feature = "diagnostics")]
fn entry_name(container: &[u8]) -> Option<&str> {
    const END: &[u8] = b"_Wrapped";
    let end = container.windows(END.len()).position(|w| w == END)? + END.len();
    let start = container[..end]
        .iter()
        .rposition(|b| !(b.is_ascii_alphanumeric() || *b == b'_'))
        .map_or(0, |i| i + 1);
    std::str::from_utf8(&container[start..end]).ok()
}

/// A draw or dispatch with `p` was dropped while it was being made
/// (diagnostics): its first such drop is said at once, with the shaders'
/// names; how many there were, and in which frames, when it is made. (The
/// frame lines' counts of drops by reason cover one second in five.)
#[cfg(feature = "diagnostics")]
pub(crate) fn note_dropped(p: &Pending) {
    let frame = crate::frame::current();
    let mut dropped = p.dropped.lock().unwrap_or_else(|e| e.into_inner());
    if let Some((count, _, last)) = dropped.as_mut() {
        *count += 1;
        *last = frame;
        return;
    }
    *dropped = Some((1, frame, frame));
    drop(dropped);
    tracing::debug!(
        frame,
        lasting = p.lasting(),
        shaders = %p.named(),
        "pipeline: a draw or dispatch dropped while it is being made (the first with this pipeline)"
    );
}

/// Why a pipeline has no host pipeline (diagnostics): its shaders that do
/// not translate, else "refused" or "being made"; `None` if it has one.
#[cfg(feature = "diagnostics")]
pub(crate) fn missing(p: &Pending) -> Option<String> {
    match p.made_ready.load(Ordering::Acquire) {
        MADE_READY => None,
        MADE_UNMADE => Some("being made".into()),
        _ => {
            let failed: Vec<String> = p
                .shaders
                .iter()
                .filter(|s| matches!(s.translated.get(), Some(None)))
                .map(|s| format!("{} {}", s.stage, s.hash))
                .collect();
            Some(if failed.is_empty() {
                format!("refused {:?}", p.shaders)
            } else {
                failed.join(" + ")
            })
        }
    }
}

static KEEP_GRAPHICS_PIPELINES: OnceLock<bool> = OnceLock::new();

// The resident gameplay run reached about 65 GiB of process private commit.
// Warn about comparable workloads at startup without imposing a hard limit.
const STARTUP_COMMIT_HEADROOM_BYTES: u64 = 64 << 30;
const LOW_COMMIT_HEADROOM_BYTES: u64 = 8 << 30;
/// Stop retaining additional previously-drawn graphics pipelines once Windows
/// commit headroom drops below 4 GiB so 16-32 GiB PCs cannot OOM.
const DRAWN_LOW_COMMIT_HEADROOM_BYTES: u64 = 4 << 30;
/// Pause background E-core compute trickle only while live Windows commit
/// headroom drops below 2 GiB; unlike `DRAWN_COMMIT_LOW`, trickle releases each
/// PSO immediately after writing its disk blob and can resume once headroom recovers.
const TRICKLE_LOW_COMMIT_HEADROOM_BYTES: u64 = 2 << 30;
const TRICKLE_COMMIT_SAMPLE_INTERVAL: Duration = Duration::from_secs(5);
const DRAWN_COMMIT_CHECK_STRIDE: u64 = 64;
const COMMIT_SAMPLE_INTERVAL: Duration = Duration::from_secs(30);

static DRAWN_COMMIT_LOW: AtomicBool = AtomicBool::new(false);
static DRAWN_COMMIT_WARNED: AtomicBool = AtomicBool::new(false);
static STARTER_PIPELINES: OnceLock<&'static str> = OnceLock::new();

/// Sets the starter catalog for the verified title build before it creates pipelines.
pub fn configure_starter_pipelines(keys: &'static str) {
    let _ = STARTER_PIPELINES.set(keys);
}

fn parse_keep_drawn_pipelines(value: Option<&str>) -> bool {
    !value.is_some_and(|v| {
        matches!(v.trim().to_ascii_lowercase().as_str(), "0" | "off" | "false" | "no")
    })
}

fn keep_drawn_pipelines_enabled() -> bool {
    static ENABLED: OnceLock<bool> = OnceLock::new();
    *ENABLED.get_or_init(|| {
        // The same reading as the preload run's own check (`preload_asked`),
        // so `LARP_PRELOAD=0 ` (cmd keeps the space) is a normal run here too.
        let preload = preload_asked(std::env::var("LARP_PRELOAD").ok().as_deref());
        !preload && parse_keep_drawn_pipelines(std::env::var("LARP_KEEP_DRAWN_PIPELINES").ok().as_deref())
    })
}

fn drawn_commit_headroom_low(headroom_bytes: u64) -> bool {
    headroom_bytes < DRAWN_LOW_COMMIT_HEADROOM_BYTES
}

fn trickle_commit_headroom_low(headroom_bytes: u64) -> bool {
    headroom_bytes < TRICKLE_LOW_COMMIT_HEADROOM_BYTES
}

fn refresh_drawn_commit_guard() {
    if DRAWN_COMMIT_LOW.load(Ordering::Relaxed) {
        return;
    }
    if let Some(commit) = SystemCommit::sample()
        && drawn_commit_headroom_low(commit.headroom())
    {
        DRAWN_COMMIT_LOW.store(true, Ordering::Relaxed);
        if !DRAWN_COMMIT_WARNED.swap(true, Ordering::Relaxed) {
            tracing::warn!(
                used_mib = commit.used >> 20,
                limit_mib = commit.limit >> 20,
                headroom_mib = commit.headroom() >> 20,
                floor_mib = DRAWN_LOW_COMMIT_HEADROOM_BYTES >> 20,
                "pipelines: Windows commit headroom fell below 4 GiB; pausing drawn-pipeline and quad mask variant retention to avoid OOM"
            );
        }
    }
}

fn drawn_before(key: &str) -> bool {
    static DRAWN: OnceLock<FxHashSet<String>> = OnceLock::new();
    DRAWN
        .get_or_init(|| {
            refresh_drawn_commit_guard();
            let mut drawn: FxHashSet<String> = super::created::drawn().into_iter().collect();
            if keep_drawn_pipelines_enabled() && let Some(starter) = STARTER_PIPELINES.get() {
                let before = drawn.len();
                merge_starter_pipelines(&mut drawn, starter);
                tracing::info!(
                    extra = drawn.len() - before,
                    "pipelines: added Series X starter keys to the prewarm catalog"
                );
            }
            tracing::info!(
                count = drawn.len(),
                "pipelines: graphics and compute pipelines draws/dispatches asked for in earlier runs are kept resident (LARP_KEEP_DRAWN_PIPELINES=0 to disable)"
            );
            drawn
        })
        .contains(key)
}

fn merge_starter_pipelines(drawn: &mut FxHashSet<String>, starter: &str) {
    drawn.extend(
        starter
            .lines()
            .map(str::trim)
            .filter(|key| key.len() == 32 && key.bytes().all(|b| b.is_ascii_digit() || (b'a'..=b'f').contains(&b)))
            .map(str::to_owned),
    );
}

/// The host pipeline [`Pending::make`] ends with for a pipeline, or `None`
/// if it was passed over for its blob and released ([`Pending::release_if_unasked`]).
///
/// `skip`: the warm manifest passes it over (`super::manifest::Warm::Skip`)
/// without describing it; otherwise `describe` makes it, loads it or passes
/// it over for its blob on disk (`super::blobs::unless_on_disk`), returning
/// what it made and whether it passed it over. Passed over either way, it is
/// released only if nothing asked for it meanwhile: the warming decision was
/// taken before (`Pending::needs_blob_only`), and a draw that asked since
/// then, under the queue's lock, makes `release` refuse, so the pipeline is
/// made here (`host`) rather than left unmade for a draw waiting for it.
fn warm_or_make<T>(
    skip: bool,
    describe: impl FnOnce() -> (Option<T>, bool),
    release: impl FnOnce() -> bool,
    host: impl FnOnce() -> Option<T>,
) -> Option<Option<T>> {
    let (made, passed) = if skip { (None, true) } else { describe() };
    if !passed {
        return Some(made);
    }
    if release() {
        return None;
    }
    Some(host())
}

/// Which counters a pipeline [`warm_or_make`] passed over adds to:
/// `super::blobs::PASSED_OVER`, and `super::manifest::SKIPPED` when the warm
/// manifest passed it over (`skip`). Neither unless it was `released`: one a
/// draw asked for meanwhile is made after all, and is counted as made.
fn passed_over_counted(skip: bool, released: bool) -> (bool, bool) {
    (released, released && skip)
}

/// Forgets what this thread's last description left for the warm manifest
/// (`super::blobs::take_last_name`, `super::samplers::take_run_own`), before
/// [`Pending::make`] describes a pipeline: what it notes is that pipeline's.
fn forget_described() {
    let _ = super::blobs::take_last_name();
    let _ = super::samplers::take_run_own();
}

/// Whether a quad mask variant is kept resident once made: yes, unless the
/// Windows commit headroom fell below the drawn-pipeline floor
/// ([`refresh_drawn_commit_guard`]), which pauses this retention as it does
/// the drawn pipelines'.
fn keeps_quad_variant(is_quad_variant: bool, commit_low: bool) -> bool {
    kept_under_commit_guard(is_quad_variant, commit_low)
}

/// Whether a pipeline `wanted` resident is kept: not while the Windows
/// commit headroom is below the drawn-pipeline floor
/// ([`refresh_drawn_commit_guard`]). The one guard of the quad mask variants
/// ([`keeps_quad_variant`]) and of the world's load (`LARP_KEEP_WORLD_LOAD`,
/// [`world_load_may_mark`]).
fn kept_under_commit_guard(wanted: bool, commit_low: bool) -> bool {
    wanted && !commit_low
}

/// Whether a pipeline should be kept resident even when no draw or dispatch has
/// asked for it yet. Previously-drawn compute pipelines (`keep_drawn`, capped at
/// `runtime_pso_caps_for().1`) stay resident during startup prewarm so world
/// entry avoids synchronous blob loads; cold/unasked compute pipelines warm to
/// disk blobs only (unless `keep_graphics` resident mode is active), freeing
/// `ID3D12PipelineState` immediately after writing the driver blob so background
/// trickle adds zero `nopool` VRAM; on-demand dispatches (`ready` -> `asked != MAX`)
/// bypass `release_if_unasked` and keep their live PSO in `Pending::made`.
fn keep_resident_policy(
    compute: bool,
    keep_graphics: bool,
    keep_quad: bool,
    keep_drawn: bool,
    world: bool,
    keep_lru: bool,
) -> bool {
    (compute && keep_graphics) || keep_quad || keep_graphics || keep_drawn || world || keep_lru
}

/// Default bounded graphics PSO residency cap (`LARP_PIPELINE_KEEP_LRU`, 0 disables).
/// Auto-pauses if Windows commit headroom falls below 4 GiB (`DRAWN_COMMIT_LOW`)
/// or VRAM pressure is tight (`crate::cardmem::is_tight()`).
const DEFAULT_KEEP_LRU: u64 = 12_288;
/// Lower default graphics PSO residency cap on `< 10 GiB` cards when
/// `LARP_OPT_VRAM_TUNE` is enabled so driver shader/PSO `nopool` VRAM stays
/// bounded (~180-220 MiB saved vs 4,096) while covering the active scene's working set.
const DEFAULT_KEEP_LRU_SMALL_VRAM: u64 = 2_048;
/// Adapter VRAM threshold below which [`DEFAULT_KEEP_LRU_SMALL_VRAM`] applies.
const KEEP_LRU_SMALL_VRAM_BYTES: u64 = 10 << 30;

#[derive(Clone, Copy, Debug, PartialEq, Eq)]
enum KeepLruOverride {
    Disabled,
    Explicit(u64),
    Auto,
}

fn parse_keep_lru_override(preload: bool, env: Option<&str>) -> KeepLruOverride {
    if preload {
        return KeepLruOverride::Disabled;
    }
    match env.map(str::trim) {
        Some(v) if v.eq_ignore_ascii_case("off") || v.eq_ignore_ascii_case("no") || v.eq_ignore_ascii_case("false") => {
            KeepLruOverride::Disabled
        }
        Some(v) => match v.parse::<u64>() {
            Ok(0) => KeepLruOverride::Disabled,
            Ok(n) => KeepLruOverride::Explicit(n),
            Err(_) => KeepLruOverride::Auto,
        },
        None => KeepLruOverride::Auto,
    }
}

fn resolve_keep_lru_limit(
    override_cfg: KeepLruOverride,
    vram_tune: bool,
    on_wine: bool,
    adapter_vram: Option<u64>,
) -> u64 {
    match override_cfg {
        KeepLruOverride::Disabled => 0,
        KeepLruOverride::Explicit(n) => n,
        KeepLruOverride::Auto => {
            if is_small_vram_tuned_for(vram_tune, on_wine, adapter_vram) {
                DEFAULT_KEEP_LRU_SMALL_VRAM
            } else {
                DEFAULT_KEEP_LRU
            }
        }
    }
}

fn cached_adapter_vram() -> Option<u64> {
    static ADAPTER_VRAM: OnceLock<u64> = OnceLock::new();
    ADAPTER_VRAM.get().copied().or_else(|| {
        let v = crate::host::host_if_initialized().map(|h| h.adapter_memory()).filter(|&v| v > 0)?;
        Some(*ADAPTER_VRAM.get_or_init(|| v))
    })
}

fn is_small_vram_tuned_for(vram_tune: bool, on_wine: bool, adapter_vram: Option<u64>) -> bool {
    vram_tune && !on_wine && adapter_vram.is_some_and(|v| v > 0 && v < KEEP_LRU_SMALL_VRAM_BYTES)
}

fn is_small_vram_tuned() -> bool {
    is_small_vram_tuned_for(
        crate::cardmem::opt_vram_tune(),
        crate::host::on_wine(),
        cached_adapter_vram(),
    )
}

fn prewarm_residency_room(small_vram_tuned: bool, vram_tight: bool, kept_for_draws: u64, limit: u64) -> bool {
    !small_vram_tuned || (!vram_tight && kept_for_draws < limit)
}

#[inline]
fn compute_prewarm_residency_room(
    small_vram_tuned: bool,
    commit_low: bool,
    vram_tight: bool,
    kept_compute: u64,
) -> bool {
    let (_, cs_cap) = runtime_pso_caps_for(small_vram_tuned);
    !commit_low && !vram_tight && kept_compute < cs_cap
}

fn keep_lru_limit() -> u64 {
    static OVERRIDE: OnceLock<KeepLruOverride> = OnceLock::new();
    let cfg = *OVERRIDE.get_or_init(|| {
        let preload = preload_asked(std::env::var("LARP_PRELOAD").ok().as_deref());
        parse_keep_lru_override(preload, std::env::var("LARP_PIPELINE_KEEP_LRU").ok().as_deref())
    });
    let adapter_vram = if cfg == KeepLruOverride::Auto {
        cached_adapter_vram()
    } else {
        None
    };
    let limit = resolve_keep_lru_limit(
        cfg,
        crate::cardmem::opt_vram_tune(),
        crate::host::on_wine(),
        adapter_vram,
    );
    // Log the resolved cap once (and again if Auto tightens once the adapter becomes known).
    static LOGGED_LIMIT: AtomicU64 = AtomicU64::new(u64::MAX);
    if limit > 0 && LOGGED_LIMIT.swap(limit, Ordering::Relaxed) != limit {
        refresh_drawn_commit_guard();
        tracing::info!(
            limit,
            adapter_vram_mib = adapter_vram.map(|v| v >> 20),
            "pipelines: bounded resident graphics PSO cache active (LARP_PIPELINE_KEEP_LRU=0 to disable)"
        );
    }
    limit
}

fn keep_lru_room_for(limit: u64, commit_low: bool, vram_tight: bool, kept_for_draws: u64) -> bool {
    limit > 0 && !commit_low && !vram_tight && kept_for_draws < limit
}

fn keep_drawn_pipeline(key: &str) -> bool {
    keep_drawn_pipelines_enabled() && !DRAWN_COMMIT_LOW.load(Ordering::Relaxed) && drawn_before(key)
}

/// Sets the startup policy before any host pipelines are created.
pub fn configure_graphics_pipeline_residency(keep: bool) {
    if KEEP_GRAPHICS_PIPELINES.set(keep).is_ok() {
        tracing::info!(keep_graphics_pipelines = keep, "pipelines: graphics pipeline residency");
        if keep {
            if let Some(commit) = SystemCommit::sample() {
                commit.report(STARTUP_COMMIT_HEADROOM_BYTES, "startup");
            } else {
                tracing::warn!("resident graphics pipelines: could not read Windows system commit");
            }
        }
    }
}

fn keep_graphics_pipelines() -> bool {
    KEEP_GRAPHICS_PIPELINES.get().copied().unwrap_or(false)
}

struct SystemCommit {
    used: u64,
    limit: u64,
}

impl SystemCommit {
    fn sample() -> Option<Self> {
        use windows_sys::Win32::System::ProcessStatus::{K32GetPerformanceInfo, PERFORMANCE_INFORMATION};
        let size = size_of::<PERFORMANCE_INFORMATION>() as u32;
        let mut info = PERFORMANCE_INFORMATION {
            cb: size,
            ..Default::default()
        };
        // SAFETY: the buffer and its size describe a writable PERFORMANCE_INFORMATION.
        if unsafe { K32GetPerformanceInfo(&mut info, size) } == 0 || info.PageSize == 0 || info.CommitLimit == 0 {
            return None;
        }
        Some(Self {
            used: (info.CommitTotal as u64).saturating_mul(info.PageSize as u64),
            limit: (info.CommitLimit as u64).saturating_mul(info.PageSize as u64),
        })
    }

    fn headroom(&self) -> u64 {
        self.limit.saturating_sub(self.used)
    }

    fn report(&self, threshold: u64, phase: &str) {
        let used_mib = self.used >> 20;
        let limit_mib = self.limit >> 20;
        let headroom_mib = self.headroom() >> 20;
        if self.headroom() < threshold {
            tracing::warn!(
                phase, used_mib, limit_mib, headroom_mib,
                warning_below_mib = threshold >> 20,
                "resident graphics pipelines: Windows commit headroom is low. Close other apps, check the Windows page file, or disable pipeline retention and restart."
            );
        } else {
            tracing::info!(phase, used_mib, limit_mib, headroom_mib, "resident graphics pipelines: Windows system commit");
        }
    }
}

/// Graphics pipelines kept for draws, including those retained at warmup, compute
/// pipelines (all kept), and the graphics pipelines released as soon as
/// made because nothing had asked ([`Pending::make`]).
static KEPT_FOR_DRAWS: AtomicU64 = AtomicU64::new(0);
static KEPT_COMPUTE: AtomicU64 = AtomicU64::new(0);
static RELEASED: AtomicU64 = AtomicU64::new(0);

/// Signalled whenever a worker has made a pipeline.
static DONE: (Mutex<()>, Condvar) = (Mutex::new(()), Condvar::new());

/// Waiting allowed per title frame, over all threads.
const WAIT_BUDGET: Duration = Duration::from_millis(500);

/// Pipelines queued and not made yet.
static WAITING: AtomicU64 = AtomicU64::new(0);

/// Pipelines queued and not made yet (for the frame line).
pub(crate) fn waiting() -> u64 {
    WAITING.load(Ordering::Relaxed)
}

/// Live resident host PSO counts `(graphics, compute)` for `hostmem` telemetry.
#[inline]
pub(crate) fn resident_counts() -> (u64, u64) {
    (
        KEPT_FOR_DRAWS.load(Ordering::Relaxed),
        KEPT_COMPUTE.load(Ordering::Relaxed),
    )
}

/// Maximum frames a non-lasting graphics pipeline actively compiling
/// (`queue_state == MAKING`) may drop under budget before `dropped_once`
/// escalates into `wait_for()`, avoiding 3–4 s mid-game compile freezes.
const MAX_MAKING_DROP_FRAMES: u64 = 60;

#[inline]
fn should_escalate_dropped_once(
    drop_once_enabled: bool,
    dropped_once: bool,
    queue_state: u8,
    first_drop_frame: u64,
    current_frame: u64,
) -> bool {
    if !drop_once_enabled || !dropped_once {
        return false;
    }
    if queue_state == MAKING
        && first_drop_frame != u64::MAX
        && current_frame.saturating_sub(first_drop_frame) < MAX_MAKING_DROP_FRAMES
    {
        return false;
    }
    true
}

/// Runtime live PSO residency caps `(graphics_cap, compute_cap)` for periodic
/// LRU eviction (`sweep_cold_pipelines`): marathon-session safety net on
/// `< 10 GiB` tuned non-Wine cards (`3,584` gfx / `1,536` cs, `7,200`-frame
/// idle window for drawn/dispatched PSOs and `1,800` frames for never-used
/// prewarmed PSOs) so short/normal play never drops live draws or re-creates
/// evicted PSOs, while preserving wide caps (`8,192` gfx / `4,096` cs) on
/// `>= 10 GiB` GPUs.
const LRU_GFX_CAP_SMALL_VRAM: u64 = 3_584;
const LRU_CS_CAP_SMALL_VRAM: u64 = 1_536;
/// Tightened runtime PSO LRU caps on `< 10 GiB` cards while `cardmem::is_critical()`
/// is active, relieving unpooled driver shader/PSO VRAM without affecting normal play.
const LRU_GFX_CAP_SMALL_VRAM_CRITICAL: u64 = 2_560;
const LRU_CS_CAP_SMALL_VRAM_CRITICAL: u64 = 1_024;
const LRU_GFX_CAP_LARGE_VRAM: u64 = 8_192;
const LRU_CS_CAP_LARGE_VRAM: u64 = 4_096;
const LRU_EVICT_GFX_IDLE_FRAMES: u64 = 7_200;
const LRU_EVICT_CS_ACTIVE_IDLE_FRAMES: u64 = 7_200;
/// Prewarmed PSOs that have never been drawn/dispatched (`last_used == 0`)
/// become eligible after `1,800` frames (~60-90 s) once live counts exceed cap.
const LRU_EVICT_UNASKED_IDLE_FRAMES: u64 = 1_800;
const LRU_EVICT_MAX_PER_SWEEP: usize = 256;

#[inline]
fn min_idle_for_eviction(is_compute: bool, last_used: u64) -> u64 {
    if last_used == 0 {
        LRU_EVICT_UNASKED_IDLE_FRAMES
    } else if is_compute {
        LRU_EVICT_CS_ACTIVE_IDLE_FRAMES
    } else {
        LRU_EVICT_GFX_IDLE_FRAMES
    }
}

#[inline]
fn runtime_pso_caps_for_pressure(small_vram_tuned: bool, vram_critical: bool) -> (u64, u64) {
    if small_vram_tuned {
        if vram_critical {
            (LRU_GFX_CAP_SMALL_VRAM_CRITICAL, LRU_CS_CAP_SMALL_VRAM_CRITICAL)
        } else {
            (LRU_GFX_CAP_SMALL_VRAM, LRU_CS_CAP_SMALL_VRAM)
        }
    } else {
        (LRU_GFX_CAP_LARGE_VRAM, LRU_CS_CAP_LARGE_VRAM)
    }
}

#[inline]
fn runtime_pso_caps_for(small_vram_tuned: bool) -> (u64, u64) {
    runtime_pso_caps_for_pressure(small_vram_tuned, false)
}

/// Pure candidate selection for [`sweep_cold_pipelines`]: given `(index, is_compute,
/// is_lasting_gfx, last_used_frame)` and a lazy `has_blob(index)` check (called ONLY
/// after cheap cap, lasting, and idle-frame filters pass so hot PSOs never touch
/// blob locks or the filesystem on the present thread), returns indices of the coldest
/// evictable entries sorted oldest-first and bounded by `(live - cap).min(max_per_sweep)`.
fn select_cold_evictions(
    frame: u64,
    live_gfx: u64,
    live_cs: u64,
    gfx_cap: u64,
    cs_cap: u64,
    max_per_sweep: usize,
    candidates: impl IntoIterator<Item = (usize, bool, bool, u64)>,
    mut has_blob: impl FnMut(usize) -> bool,
) -> Vec<usize> {
    let want_gfx = usize::try_from(live_gfx.saturating_sub(gfx_cap)).unwrap_or(usize::MAX).min(max_per_sweep);
    let want_cs = usize::try_from(live_cs.saturating_sub(cs_cap)).unwrap_or(usize::MAX).min(max_per_sweep);
    if want_gfx == 0 && want_cs == 0 {
        return Vec::new();
    }
    let mut cold_gfx: Vec<(u64, usize)> = Vec::new();
    let mut cold_cs: Vec<(u64, usize)> = Vec::new();
    for (idx, is_compute, is_lasting_gfx, last_used) in candidates {
        if is_compute {
            if want_cs > 0
                && frame.saturating_sub(last_used) >= min_idle_for_eviction(true, last_used)
                && has_blob(idx)
            {
                cold_cs.push((last_used, idx));
            }
        } else if want_gfx > 0
            && !is_lasting_gfx
            && frame.saturating_sub(last_used) >= min_idle_for_eviction(false, last_used)
            && has_blob(idx)
        {
            cold_gfx.push((last_used, idx));
        }
    }
    cold_gfx.sort_unstable_by_key(|&(last, idx)| (last, idx));
    cold_cs.sort_unstable_by_key(|&(last, idx)| (last, idx));
    let mut out = Vec::with_capacity(want_gfx.min(cold_gfx.len()) + want_cs.min(cold_cs.len()));
    out.extend(cold_gfx.into_iter().take(want_gfx).map(|(_, idx)| idx));
    out.extend(cold_cs.into_iter().take(want_cs).map(|(_, idx)| idx));
    out
}

/// Monotonically advances `last_used_frame` to at least `frame` with `Release`
/// ordering so concurrent readers across a frame boundary or a thread resuming
/// after a compile wait can never regress `last_used_frame` backwards.
#[inline]
fn mark_last_used(last_used_frame: &AtomicU64, frame: u64) {
    if last_used_frame.load(Ordering::Relaxed) < frame {
        last_used_frame.fetch_max(frame, Ordering::Release);
    }
}

/// Acquires `slot.write()` and re-checks `last_used_frame` with `Acquire`
/// ordering against `min_idle_for_eviction(is_compute, last_used)` before
/// running `take`. Because [`Pending::get_ready`] updates `last_used_frame`
/// while holding `made.read()`, any draw on the current frame synchronizes
/// with `slot.write()` and prevents a TOCTOU eviction race.
fn take_if_still_cold<S, R>(
    slot: &RwLock<S>,
    last_used_frame: &AtomicU64,
    frame: u64,
    is_compute: bool,
    take: impl FnOnce(&mut S) -> Option<R>,
) -> Option<R> {
    let mut guard = slot.write().unwrap_or_else(|e| e.into_inner());
    let last_used = last_used_frame.load(Ordering::Acquire);
    if frame.saturating_sub(last_used) < min_idle_for_eviction(is_compute, last_used) {
        return None;
    }
    take(&mut *guard)
}

/// Periodically sweeps cold resident `HostPipeline`s whose compiled blob is
/// safely cached on disk (`blobs::has_blob`), retiring each evicted
/// `Arc<HostPipeline>` via `crate::host::retire` so no `ID3D12PipelineState`
/// is ever released while in flight on the GPU.
pub(crate) fn sweep_cold_pipelines(frame: u64) -> usize {
    if !HOLD_ENDED.load(Ordering::Acquire) || keep_graphics_pipelines() {
        return 0;
    }
    let (gfx_cap, cs_cap) =
        runtime_pso_caps_for_pressure(is_small_vram_tuned(), crate::cardmem::is_critical());
    let live_gfx = KEPT_FOR_DRAWS.load(Ordering::Relaxed);
    let live_cs = KEPT_COMPUTE.load(Ordering::Relaxed);
    if live_gfx <= gfx_cap && live_cs <= cs_cap {
        return 0;
    }
    // Snapshot candidate `Arc<Pending>`s under `SHARED` and drop `SHARED`
    // before touching `QUEUE` so the two locks are never nested.
    let pool: Vec<Arc<Pending>> = {
        let shared = SHARED.lock().unwrap_or_else(|e| e.into_inner());
        let Some(map) = shared.as_ref() else {
            return 0;
        };
        map.values()
            .filter(|p| {
                p.made_ready.load(Ordering::Acquire) == MADE_READY
                    && p.queue_state.load(Ordering::Relaxed) == MADE
                    && p.maker.load(Ordering::Acquire) == 0
            })
            .cloned()
            .collect()
    };
    if pool.is_empty() {
        return 0;
    }
    let chosen = select_cold_evictions(
        frame,
        live_gfx,
        live_cs,
        gfx_cap,
        cs_cap,
        LRU_EVICT_MAX_PER_SWEEP,
        pool.iter().enumerate().map(|(i, p)| {
            let compute = p.computes();
            let lasting_gfx = !compute && p.lasting();
            (i, compute, lasting_gfx, p.last_used_frame.load(Ordering::Relaxed))
        }),
        |i| super::blobs::has_blob(&pool[i].key),
    );
    if chosen.is_empty() {
        return 0;
    }
    let mut to_retire: Vec<Arc<HostPipeline>> = Vec::with_capacity(chosen.len());
    let mut evicted_gfx = 0u64;
    let mut evicted_cs = 0u64;
    {
        let _queue = QUEUE.lock().unwrap_or_else(|e| e.into_inner());
        for idx in chosen {
            let p = &pool[idx];
            if p.queue_state.load(Ordering::Relaxed) != MADE
                || p.maker.load(Ordering::Acquire) != 0
                || p.made_ready.load(Ordering::Acquire) != MADE_READY
            {
                continue;
            }
            let compute = p.computes();
            let last_used = p.last_used_frame.load(Ordering::Acquire);
            if frame.saturating_sub(last_used) < min_idle_for_eviction(compute, last_used) {
                continue;
            }
            if let Some(hp) = take_if_still_cold(
                &p.made,
                &p.last_used_frame,
                frame,
                compute,
                |state| {
                    let prev = std::mem::replace(state, MadeState::Unmade);
                    match prev {
                        MadeState::Ready(hp) => {
                            p.warmed.store(true, Ordering::Relaxed);
                            p.dropped_once.store(false, Ordering::Relaxed);
                            p.first_drop_frame.store(u64::MAX, Ordering::Relaxed);
                            p.queue_state.store(NOT_QUEUED, Ordering::Release);
                            p.made_ready.store(MADE_UNMADE, Ordering::Release);
                            Some(hp)
                        }
                        other => {
                            *state = other;
                            None
                        }
                    }
                },
            ) {
                if compute {
                    evicted_cs += 1;
                } else {
                    evicted_gfx += 1;
                }
                to_retire.push(hp);
            }
        }
    }
    if evicted_gfx > 0 {
        let _ = KEPT_FOR_DRAWS.try_update(Ordering::Relaxed, Ordering::Relaxed, |cur| {
            Some(cur.saturating_sub(evicted_gfx))
        });
    }
    if evicted_cs > 0 {
        let _ = KEPT_COMPUTE.try_update(Ordering::Relaxed, Ordering::Relaxed, |cur| {
            Some(cur.saturating_sub(evicted_cs))
        });
    }
    let count = to_retire.len();
    for hp in to_retire {
        crate::host::retire(hp);
    }
    if count > 0 {
        static SWEEPS: AtomicU64 = AtomicU64::new(0);
        let n = SWEEPS.fetch_add(1, Ordering::Relaxed) + 1;
        if n == 1 || n.is_multiple_of(10) {
            tracing::info!(
                frame,
                evicted_gfx,
                evicted_cs,
                live_gfx = KEPT_FOR_DRAWS.load(Ordering::Relaxed),
                live_cs = KEPT_COMPUTE.load(Ordering::Relaxed),
                gfx_cap,
                cs_cap,
                "pipelines: runtime PSO LRU evicted cold disk-cached pipelines"
            );
        }
    }
    count
}

/// The host pipeline if it is made (or is made within the frame's budget);
/// queues it on first use.
pub(crate) fn ready(p: &Arc<Pending>) -> Option<Arc<HostPipeline>> {
    let frame = crate::frame::current();
    if let Some(hp) = p.get_ready(frame) {
        return Some(hp);
    }
    if p.asked.load(Ordering::Relaxed) == u64::MAX
        && p.asked.compare_exchange(u64::MAX, frame, Ordering::Relaxed, Ordering::Relaxed).is_ok()
    {
        if let Some(base) = &p.base {
            // The next start makes the variant with its pipeline ([`listed`]).
            super::created::note_quad(&base.key);
        }
        // Record every pipeline (graphics and compute) that a draw or dispatch
        // actually asked for so subsequent boots prewarm it eagerly in smart mode
        // and keep drawn graphics pipelines resident (`drawn_before`).
        if super::created::note_drawn(&p.key) && HOLD_ENDED.load(Ordering::Acquire) {
            super::created::schedule_in_play_save();
        }
    }
    if !p.is_made() {
        let budget = HOLD_ENDED.load(Ordering::Acquire).then(pipeline_wait_budget).flatten();
        let dropped_once = should_escalate_dropped_once(
            pipeline_drop_once(),
            p.dropped_once.load(Ordering::Relaxed),
            p.queue_state.load(Ordering::Relaxed),
            p.first_drop_frame.load(Ordering::Relaxed),
            frame,
        );
        match budgeted_wait(p.lasting(), p.base.is_some(), dropped_once, budget, quad_variant_waits()) {
            BudgetedWait::SkipQuadVariant => {
                // `quad_mask` variant: `draw::State::quad_pipeline` seamlessly falls
                // back to the already-compiled `base` pipeline while workers compile
                // this variant in the background. Spend 0 ms of the frame's wait
                // budget so normal pipelines keep the full budget.
                start(p, REQUESTED);
            }
            BudgetedWait::Wait(budget) => {
                start(p, REQUESTED);
                wait_budgeted(p, frame, budget);
                if !p.is_made() && pipeline_drop_once() {
                    let _ = p.first_drop_frame.compare_exchange(
                        u64::MAX,
                        frame,
                        Ordering::Relaxed,
                        Ordering::Relaxed,
                    );
                    p.dropped_once.store(true, Ordering::Relaxed);
                }
            }
            BudgetedWait::DefaultPath => {
                if waits_for_all() {
                    // For synchronous waits (e.g. cold compute or lasting bake PSOs),
                    // let the blocked P-core title thread claim `p` directly before
                    // handing it to an E-core BELOW_NORMAL worker (avoids 8–11 s E-core
                    // stalls on giant compute ubershaders).
                    wait_for(p, frame);
                } else {
                    start(p, REQUESTED);
                    wait(p, frame);
                    if !p.is_made() && p.lasting() && p.asked.load(Ordering::Relaxed) == frame {
                        wait_lasting(p, frame);
                    }
                }
            }
        }
    }
    p.get_ready(crate::frame::current())
}

#[derive(Clone, Copy, Debug, PartialEq, Eq)]
enum BudgetedWait {
    SkipQuadVariant,
    Wait(Duration),
    DefaultPath,
}

/// A quad mask variant that is not lasting is never waited for unless
/// `LARP_QUAD_VARIANT_WAIT=1` ([`quad_variant_waits`]), with or without a
/// wait budget: its draw has the base pipeline meanwhile
/// (`draw::State::quad_pipeline`). A lasting one (its pixel program bakes
/// into a target kept across frames) keeps the default wait: drawn whole
/// there, the pixels the mask leaves out would stay.
fn budgeted_wait(
    lasting: bool,
    is_quad_variant: bool,
    dropped_once: bool,
    budget: Option<Duration>,
    quad_variant_waits: bool,
) -> BudgetedWait {
    if lasting {
        return BudgetedWait::DefaultPath;
    }
    if is_quad_variant && !quad_variant_waits {
        return BudgetedWait::SkipQuadVariant;
    }
    match budget {
        Some(_) if !lasting && is_quad_variant => BudgetedWait::SkipQuadVariant,
        Some(d) if !lasting && !dropped_once => BudgetedWait::Wait(d),
        _ => BudgetedWait::DefaultPath,
    }
}

/// Whether a draw waits for its quad mask variant (`Pending::quad_of`)
/// being made, `LARP_QUAD_VARIANT_WAIT=1` (the earlier behaviour). By
/// default it does not: a variant not made yet is made on the thread that
/// waits for it, the title's, a graphics compile of up to 2.7 s in one run
/// at sea with the whole frame held. Drawn with its base pipeline meanwhile,
/// the draw covers the pixels the mask would leave out, for the frames until
/// the workers have made the variant.
fn quad_variant_waits() -> bool {
    static ON: OnceLock<bool> = OnceLock::new();
    *ON.get_or_init(|| {
        let on = std::env::var("LARP_QUAD_VARIANT_WAIT").as_deref() == Ok("1");
        if on {
            tracing::info!("pipelines: draws wait for their quad mask variant being made (LARP_QUAD_VARIANT_WAIT)");
        }
        on
    })
}

/// Default per-frame wait budget once gameplay starts (`HOLD_ENDED`) for
/// non-lasting graphics pipelines so first-seen world-material PSOs compile
/// asynchronously on E-cores instead of freezing the render thread for 1–2.4 s.
const DEFAULT_PIPELINE_WAIT_MS: u64 = 2;

/// `LARP_PIPELINE_DROP_ONCE=1` restores the legacy "drop only 1 frame, then
/// block the render thread until compile finishes" policy. Off by default
/// because cold mesh+pixel ubershaders take 0.5–2.4 s on E-cores (far longer
/// than 1 frame), causing 1–2.4 s gameplay freezes on Frame 2.
fn pipeline_drop_once() -> bool {
    static ONCE: OnceLock<bool> = OnceLock::new();
    *ONCE.get_or_init(|| {
        std::env::var("LARP_PIPELINE_DROP_ONCE")
            .ok()
            .is_some_and(|v| matches!(v.trim().to_ascii_lowercase().as_str(), "1" | "true" | "on" | "yes"))
    })
}

fn parse_wait_budget(raw: Option<&str>) -> Option<Duration> {
    let ms = raw?.trim().parse::<u64>().ok()?;
    (ms > 0).then(|| Duration::from_millis(ms))
}

fn parse_wait_budget_with_default(raw: Option<&str>) -> Option<Duration> {
    match raw.map(str::trim) {
        None | Some("") => Some(Duration::from_millis(DEFAULT_PIPELINE_WAIT_MS)),
        Some(v) if v.eq_ignore_ascii_case("inf") || v.eq_ignore_ascii_case("off") || v.eq_ignore_ascii_case("none") => None,
        Some(v) => parse_wait_budget(Some(v)),
    }
}

/// Per-frame wait budget (`LARP_PIPELINE_WAIT_MS=<ms>|0|inf`, default 6 ms
/// once `!holding_input()`) for non-lasting graphics pipelines. `0`/`inf`/`off`
/// restores unbounded waits on every first draw.
fn pipeline_wait_budget() -> Option<Duration> {
    static BUDGET: OnceLock<Option<Duration>> = OnceLock::new();
    *BUDGET.get_or_init(|| {
        let budget = parse_wait_budget_with_default(std::env::var("LARP_PIPELINE_WAIT_MS").ok().as_deref());
        if let Some(d) = budget {
            tracing::info!(
                budget_ms = d.as_millis() as u64,
                "pipelines: graphics pipelines use per-frame wait budget after hold (LARP_PIPELINE_WAIT_MS=0 for unbounded)"
            );
        } else {
            tracing::info!("pipelines: graphics pipelines wait unboundedly (LARP_PIPELINE_WAIT_MS=0/inf)");
        }
        budget
    })
}

/// Whether a draw or dispatch whose pipeline is being made waits for it,
/// however long that takes: nothing is dropped for a pipeline that is
/// being made. On where the title's watchdog can be fed
/// ([`feed_watchdog_at`]: this build of the title); otherwise the frame's
/// budget ([`wait`]) and the waits past it ([`wait_lasting`]).
///
/// Two cold runs dropped the first frames of work the title
/// sets up once and then carries from frame to frame (hair strands, the
/// sky's and the lights' caches), and stayed wrong minutes after every
/// pipeline was made (hair broken, the scene darker); a warm run,
/// same build, dropped almost nothing and was right. A warm run's late
/// pipeline is rare (18 first drops in all of it) and costs one load or
/// compile (a tenth of a second mostly; graphics ones are made on the
/// waiting thread), so it is waited for too.
fn waits_for_all() -> bool {
    static ON: OnceLock<bool> = OnceLock::new();
    *ON.get_or_init(|| {
        let on = HEARTBEAT.load(Ordering::Relaxed) != 0;
        tracing::info!(
            on,
            "pipelines: draws and dispatches wait for every pipeline being made, however long (where the title's \
             watchdog is fed)"
        );
        on
    })
}

/// The title's watchdog heartbeat (0: not known for this build).
static HEARTBEAT: AtomicUsize = AtomicUsize::new(0);

/// The title's watchdog heartbeat is at `at` (`larp_loader::watchdog_heartbeat`).
pub(crate) fn feed_watchdog_at(at: usize) {
    HEARTBEAT.store(at, Ordering::Relaxed);
    feeder();
}

/// Whether the watchdog is fed for the whole run and not only while a title
/// thread waits for a pipeline: with GPU-based validation on
/// (`LARP_D3D12_GBV` with the debug layer; [`crate::host::d3d12_gbv_on`]). Validation
/// patches every shader, a pipeline's first use then takes a third of a
/// second to a second with no title thread in [`wait_for`], and the
/// world's first frame outlasts the watchdog's 30 seconds (one run
/// was ended by the watchdog). A frame's time under validation
/// says nothing the watchdog should judge.
fn feeds_always() -> bool {
    crate::host::d3d12_gbv_on()
}

/// Title threads waiting in [`wait_for`] now.
static IN_WAIT: AtomicU64 = AtomicU64::new(0);

/// A stretch of time in which title threads waited for pipelines
/// ([`wait_for`]), from the first wait to the last one's end with less
/// than a second between waits.
struct Episode {
    began: Instant,
    frame: u64,
    /// Library loads and compiles so far when it began, and those made by
    /// title threads ([`MADE_HERE`]).
    made: u64,
    here: u64,
    waits: u64,
    longest: Duration,
    /// When the last wait ended (`None` while one is under way).
    ended: Option<Instant>,
    /// When it was last said while under way ([`tell_episode`]).
    told: Option<Instant>,
}

static EPISODE: Mutex<Option<Episode>> = Mutex::new(None);

/// Library loads and compiles so far.
fn made_so_far() -> u64 {
    super::blobs::MADE.load(Ordering::Relaxed) + super::blobs::LOADED.load(Ordering::Relaxed)
}

/// Episodes under a second, and their milliseconds (said in the
/// "host pipelines: all made" line).
static SHORT: [AtomicU64; 2] = [const { AtomicU64::new(0) }; 2];

/// Every microsecond a title thread spent in a pipeline wait scope, sampled
/// or not, including time in a compile past the frame's budget. Sequential
/// waits for one draw add up; the scopes do not nest.
static BLOCKED_US: AtomicU64 = AtomicU64::new(0);

/// Total time spent in completed pipeline wait scopes, summed across title threads.
pub(crate) fn blocked_us() -> u64 {
    BLOCKED_US.load(Ordering::Relaxed)
}

/// [`BLOCKED_US`] in ms, for the log.
fn blocked_ms() -> f64 {
    blocked_us() as f64 / 1e3
}

/// Waits for `p` until it is made: on this thread if no worker has taken
/// it, else until the worker is done. The watchdog is fed meanwhile
/// ([`feeder`]).
///
/// A compute pipeline is made here too, not put at the front of the queue
/// for a worker: in one cold run a thread that waited hid the title's next
/// dispatch, so one pipeline was made at a time (240 compute
/// pipelines, one or two in flight, 7 of the 8 workers idle). With every
/// pipeline queued at creation ([`created`]) the workers are all busy, and
/// a pipeline put at the front waited for one of them to come free; made
/// here, the title's next need is a compiler of its own beside the
/// workers. (The budgeted waits leave compute to the workers: a compile
/// can take many seconds, and those waits can end.)
fn wait_for(p: &Arc<Pending>, frame: u64) {
    let _zone = larp_tracy::zone!("pipeline: wait until made");
    feeder();
    if IN_WAIT.fetch_add(1, Ordering::AcqRel) == 0 {
        let mut episode = EPISODE.lock().unwrap_or_else(|e| e.into_inner());
        match episode.as_mut() {
            Some(e) => e.ended = None,
            None => {
                *episode = Some(Episode {
                    began: Instant::now(),
                    frame,
                    made: made_so_far(),
                    here: MADE_HERE.load(Ordering::Relaxed),
                    waits: 0,
                    longest: Duration::ZERO,
                    ended: None,
                    told: None,
                })
            }
        }
    }
    let started = Instant::now();
    let here = claim_direct(p);
    if here {
        let _noted = crate::stall::doing(crate::stall::Doing::PipelineMake, frame);
        make_here(p);
    } else {
        if !p.is_made() {
            start(p, REQUESTED);
        }
        let _noted = crate::stall::doing(crate::stall::Doing::PipelineWait, frame);
        // A worker (or `larp-compute-trickle`) is already compiling `p` on
        // E-cores at low priority: urgently un-pin it to P+E cores and raise
        // priority to `THREAD_PRIORITY_ABOVE_NORMAL` so the blocked title
        // thread does not sit for 3–4 seconds behind an E-core compile.
        boost_maker_urgent(p);
        let (lock, done) = &DONE;
        let mut held = lock.lock().unwrap_or_else(|e| e.into_inner());
        let mut said = Duration::from_secs(60);
        while !p.is_made() {
            held = done.wait_timeout(held, Duration::from_secs(1)).unwrap_or_else(|e| e.into_inner()).0;
            if !p.is_made() {
                drop(held);
                boost_maker_urgent(p);
                held = lock.lock().unwrap_or_else(|e| e.into_inner());
            }
            if started.elapsed() >= said {
                said *= 2;
                tracing::warn!(
                    s = started.elapsed().as_secs(),
                    being_made = waiting(),
                    shaders = ?p.shaders,
                    "pipeline: a draw or dispatch is still waiting for it"
                );
            }
        }
    }
    let waited = started.elapsed();
    BLOCKED_US.fetch_add(waited.as_micros() as u64, Ordering::Relaxed);
    if long_in_play(waited, holding_input()) {
        // Said for the first 16 and then at each power of two: which pipeline
        // a frame of the world stood for, and whether this thread made it.
        static SAID: AtomicU64 = AtomicU64::new(0);
        let nth = SAID.fetch_add(1, Ordering::Relaxed) + 1;
        if nth <= 16 || nth.is_power_of_two() {
            let (from_blob, compiled) = super::blobs::in_play_counts();
            tracing::info!(
                ms = waited.as_millis() as u64,
                made_by_this_thread = here,
                compute = p.computes(),
                lasting = p.lasting(),
                shaders = ?p.shaders,
                nth,
                frame,
                pso = %p.key(),
                quad = p.base.is_some(),
                base_pso = p.base.as_ref().map(|base| base.key()),
                created_in_play = from_blob.n + compiled.n,
                created_in_play_from_blob = from_blob.n,
                from_blob_driver_ms = format_args!("{:.1}", from_blob.total_ms),
                from_blob_longest_ms = format_args!("{:.1}", from_blob.longest_ms),
                created_in_play_compiled = compiled.n,
                compiled_driver_ms = format_args!("{:.1}", compiled.total_ms),
                compiled_longest_ms = format_args!("{:.1}", compiled.longest_ms),
                blocked_ms_total = format_args!("{:.3}", blocked_ms()),
                "pipeline: a draw or dispatch waited for its pipeline in play"
            );
        }
    }
    let mut episode = EPISODE.lock().unwrap_or_else(|e| e.into_inner());
    let last_waiter = if let Some(e) = episode.as_mut() {
        e.waits += 1;
        e.longest = e.longest.max(waited);
        let was_last = IN_WAIT.fetch_sub(1, Ordering::AcqRel) == 1;
        if was_last {
            e.ended = Some(Instant::now());
        }
        was_last
    } else {
        IN_WAIT.fetch_sub(1, Ordering::AcqRel) == 1
    };
    drop(episode);
    if last_waiter {
        let _queue = QUEUE.lock().unwrap_or_else(|e| e.into_inner());
        AVAILABLE.notify_all();
    }
}

/// A wait for a pipeline long enough to be seen as a hitch (`> 100 ms`).
const LONG_WAIT: Duration = Duration::from_millis(100);

/// Whether a wait of `waited` is said in the log ([`wait_for`]): a long one
/// once the title has its input (while it is held at its menu every draw
/// waits for the pipelines being made, and the count across the top says so).
fn long_in_play(waited: Duration, holding: bool) -> bool {
    !holding && waited >= LONG_WAIT
}

/// Ends the episode if no wait is under way and the last ended a second
/// ago or more: said in a line if it took a second or more.
fn end_episode() {
    let mut episode = EPISODE.lock().unwrap_or_else(|e| e.into_inner());
    let Some(e) = episode.as_ref() else { return };
    let Some(ended) = e.ended else { return };
    if IN_WAIT.load(Ordering::Relaxed) != 0 || ended.elapsed() < Duration::from_secs(1) {
        return;
    }
    let took = ended.duration_since(e.began);
    if took >= Duration::from_secs(1) {
        let (from_blob, compiled) = super::blobs::in_play_counts();
        tracing::debug!(
            frames_begun_meanwhile = crate::frame::current().saturating_sub(e.frame),
            first_frame = e.frame,
            s = format_args!("{:.1}", took.as_secs_f64()),
            pipelines_made_meanwhile = made_so_far().saturating_sub(e.made),
            made_by_title_threads = MADE_HERE.load(Ordering::Relaxed).saturating_sub(e.here),
            created_in_play = from_blob.n + compiled.n,
            created_in_play_from_blob = from_blob.n,
            from_blob_driver_ms = format_args!("{:.1}", from_blob.total_ms),
            from_blob_longest_ms = format_args!("{:.1}", from_blob.longest_ms),
            created_in_play_compiled = compiled.n,
            compiled_driver_ms = format_args!("{:.1}", compiled.total_ms),
            compiled_longest_ms = format_args!("{:.1}", compiled.longest_ms),
            blocked_ms_total = format_args!("{:.3}", blocked_ms()),
            waits = e.waits,
            longest_s = format_args!("{:.1}", e.longest.as_secs_f64()),
            still_being_made = waiting(),
            "pipelines: title threads waited for pipelines being made"
        );
    } else {
        SHORT[0].fetch_add(1, Ordering::Relaxed);
        SHORT[1].fetch_add(took.as_millis() as u64, Ordering::Relaxed);
    }
    *episode = None;
}

/// Says an episode under way every 30 s (its end is said by
/// [`end_episode`]; in one run it never ended, and no single wait reached
/// the minute that [`wait_for`] warns at): how long so far, the pipelines
/// made meanwhile (by anyone: loaded or compiled), and who is making what.
fn tell_episode() {
    const EVERY: Duration = Duration::from_secs(30);
    let mut episode = EPISODE.lock().unwrap_or_else(|e| e.into_inner());
    let Some(e) = episode.as_mut() else { return };
    if e.told.unwrap_or(e.began).elapsed() < EVERY {
        return;
    }
    e.told = Some(Instant::now());
    let workers = WORKERS.load(Ordering::Relaxed);
    let busy = BUSY.load(Ordering::Relaxed);
    tracing::debug!(
        s = e.began.elapsed().as_secs(),
        first_frame = e.frame,
        frames_begun_meanwhile = crate::frame::current().saturating_sub(e.frame),
        pipelines_made_meanwhile = made_so_far().saturating_sub(e.made),
        made_by_title_threads = MADE_HERE.load(Ordering::Relaxed).saturating_sub(e.here),
        waits_ended = e.waits,
        title_threads_waiting = IN_WAIT.load(Ordering::Relaxed),
        title_threads_making = HERE_NOW.load(Ordering::Relaxed),
        workers_making = busy,
        workers_idle = workers.saturating_sub(busy),
        being_made = waiting(),
        "pipelines: title threads are waiting for pipelines being made (every 30 s while it lasts)"
    );
}

/// Starts, once, the thread that feeds the title's watchdog twice a second
/// while pipelines are queued or being made ([`WAITING`]) or a title thread
/// waits for one, or all the time ([`feeds_always`]) (its heartbeat changes,
/// as when the title advances: the watchdog ends the title after 30 seconds
/// without a change), and ends the wait episodes ([`end_episode`]).
///
/// While the queue is not empty, and not only while a title thread waits
/// in here: at its start the title maps its memory pool for some hundred
/// frames' worth of time without ending a frame, in no call of ours, and
/// that stretch grows with what the workers compile beside it (2.3 s with
/// every pipeline loaded from its blob in one run; with the blobs refused
/// and compiled anew, 88 s in another, and three more were ended by
/// the watchdog 30 s into it with no wait of ours under way).
fn feeder() {
    static STARTED: std::sync::Once = std::sync::Once::new();
    STARTED.call_once(|| {
        let spawned = std::thread::Builder::new().name("larp-watchdog-feed".into()).spawn(|| {
            let mut fed = false;
            loop {
                std::thread::sleep(Duration::from_millis(500));
                let at = HEARTBEAT.load(Ordering::Relaxed);
                if at != 0
                    && (WAITING.load(Ordering::Relaxed) != 0
                        || IN_WAIT.load(Ordering::Relaxed) != 0
                        || AT_PHASES.load(Ordering::Relaxed)
                        || feeds_always())
                {
                    // SAFETY: the heartbeat of this build of the title
                    // (`larp_loader::watchdog_heartbeat`), an aligned
                    // 8-byte value in its mapped data; the title only
                    // stores times there and compares them.
                    unsafe { (*(at as *const AtomicU64)).fetch_add(1, Ordering::Relaxed) };
                    FEEDS.fetch_add(1, Ordering::Relaxed);
                    if !fed {
                        fed = true;
                        if feeds_always() {
                            tracing::info!("title's watchdog: fed for the whole run (GPU-based validation is on)");
                        } else {
                            tracing::info!("title's watchdog: fed while pipelines are being made");
                        }
                    }
                }
                end_episode();
                tell_episode();
            }
        });
        if let Err(e) = spawned {
            tracing::warn!(error = %e, "title's watchdog: no thread to feed it");
        }
    });
}

/// Times the watchdog was fed ([`feeder`]).
static FEEDS: AtomicU64 = AtomicU64::new(0);

/// The waits past the frame's budget ([`wait_lasting`]) go only to work
/// the title asks for once (as first made they did not):
///
/// - Only in the frame a pipeline is first asked for. A program the title
///   runs every frame asks again in the next one and loses one frame's
///   output; one it runs once has no next frame. At world entry in one cold run
///   753 pipelines' lasting work and 562 others
///   were dropped in one frame; "made after drops" showed most of them
///   running every frame (CS_ComputeImposterTransform: 16,294 dispatches
///   dropped over 54 frames), and 15 of the 17 waits were lost, at
///   4 s a frame, until the 60 s the run had were gone.
/// - The pipeline waited for goes to the front of the queue: it waited
///   behind the 1,145 asked for before it, which a 4 s wait cannot outlast.
/// - In place of 60 s per run: waits bank a quarter of the time that
///   passes, up to this, so later once-work (a character baked as it
///   streams in) still finds some, and frames are held for no more than a
///   quarter of any long stretch.
const LASTING_BANK: Duration = Duration::from_secs(8);

/// Puts `p`, asked for and not taken by a worker yet, at the front of the queue.
fn bump(p: &Arc<Pending>) {
    let mut queue = QUEUE.lock().unwrap_or_else(|e| e.into_inner());
    if p.queue_state.load(Ordering::Relaxed) == REQUESTED {
        // The entry further back is passed over once a worker has taken it.
        queue.requested.push_front(p.clone());
    }
}

/// A draw or dispatch keeps what it would write when its pipeline is still
/// being made:
///
/// - A graphics pipeline no worker has taken yet is made by the title's
///   thread that waits for it, within the frame's wait ([`wait`]), not
///   behind the queued ones. In one run the workers were
///   at the compute programs a change had made new (1,757 queued), and the
///   decoration bake's first draw (`PS_BakeDecorations`) waited
///   its 500 ms for one of them to come free and was dropped: its pipeline
///   was made 0.8 s after its first bind, the driver's part in 11 ms.
///   Graphics pipelines took a driver at most 2.1 s in those runs
///   (90% under 0.45 s); compute pipelines up to 14 s (90% under 2.6 s),
///   and are left to the workers.
/// - A draw or dispatch whose loss lasts ([`Pending::lasting`]) waits on
///   past the frame's wait ([`wait_lasting`]).
///
/// Takes `p` from the queue for the calling thread to make, if it is queued
/// and no worker has taken it ([`Queue::pop`] passes it over then); whether
/// it did.
fn claim(p: &Pending) -> bool {
    let _queue = QUEUE.lock().unwrap_or_else(|e| e.into_inner());
    let state = p.queue_state.load(Ordering::Relaxed);
    if state != QUEUED && state != REQUESTED {
        return false;
    }
    p.queue_state.store(MAKING, Ordering::Relaxed);
    true
}

/// Like [`claim`], but also claims a `NOT_QUEUED` pipeline directly for the
/// calling P-core title thread (accounting for it in `WAITING` so [`make_here`]'s
/// `finished()` stays balanced) without waking a slower E-core worker first.
fn claim_direct(p: &Pending) -> bool {
    let _queue = QUEUE.lock().unwrap_or_else(|e| e.into_inner());
    if p.is_made() {
        return false;
    }
    let state = p.queue_state.load(Ordering::Relaxed);
    match state {
        NOT_QUEUED => {
            p.queue_state.store(MAKING, Ordering::Relaxed);
            PEAK.fetch_max(WAITING.fetch_add(1, Ordering::Relaxed) + 1, Ordering::Relaxed);
            true
        }
        QUEUED | REQUESTED => {
            p.queue_state.store(MAKING, Ordering::Relaxed);
            true
        }
        _ => false,
    }
}

/// Makes `p` on this thread ([`claim`]ed): counted as a worker counts it,
/// and the last one made says the queue ran out as a worker would (in one run
/// title threads made the last ones of world entry, and the "all
/// made" line after it never came).
///
/// Its creation is counted towards the in-play split
/// ([`super::blobs::in_play`]).
struct HereNowGuard;

impl HereNowGuard {
    fn enter() -> Self {
        HERE_NOW.fetch_add(1, Ordering::AcqRel);
        Self
    }
}

impl Drop for HereNowGuard {
    fn drop(&mut self) {
        if HERE_NOW.fetch_sub(1, Ordering::AcqRel) == 1 {
            let _queue = QUEUE.lock().unwrap_or_else(|e| e.into_inner());
            AVAILABLE.notify_all();
        }
    }
}

fn make_here(p: &Pending) {
    {
        let _here = HereNowGuard::enter();
        super::blobs::in_play(|| p.make());
    }
    MADE_HERE.fetch_add(1, Ordering::Relaxed);
    finished();
}

/// Pipelines made by the title's threads that waited for them ([`claim`]).
static MADE_HERE: AtomicU64 = AtomicU64::new(0);
/// Title threads making a pipeline now ([`make_here`]), workers making one
/// now, and workers started ([`workers`]).
static HERE_NOW: AtomicU64 = AtomicU64::new(0);
static BUSY: AtomicU64 = AtomicU64::new(0);
static WORKERS: AtomicU64 = AtomicU64::new(0);

/// Pipelines being made now, by workers and by title threads.
pub(crate) fn making_now() -> u64 {
    BUSY.load(Ordering::Relaxed) + HERE_NOW.load(Ordering::Relaxed)
}

/// What all of a frame's waits past its budget may take ([`wait_lasting`]).
const LASTING_FRAME: Duration = Duration::from_secs(4);

/// Waits on for `p` after the frame's budget ([`wait`]) when what its draw
/// or dispatch writes would be lost for good: up to [`LASTING_FRAME`] for
/// all of a frame's such waits together, and what is banked
/// ([`LASTING_BANK`]), so no frame is held anywhere near the title's watchdog (about 30 s
/// without its main thread advancing, `larp-loader` `hooks`). A compute
/// pipeline is waited for, not made here: one can take a driver many
/// seconds, and a wait can end.
fn wait_lasting(p: &Arc<Pending>, frame: u64) {
    let _zone = larp_tracy::zone!("pipeline: wait past the frame's budget");
    /// The frame `frame_spent` is of; what was taken of it; what is
    /// banked ([`LASTING_BANK`]) and when that was last counted.
    struct Spent {
        frame: u64,
        frame_spent: Duration,
        bank: Option<(Duration, Instant)>,
    }
    static SPENT: Mutex<Spent> = Mutex::new(Spent {
        frame: u64::MAX,
        frame_spent: Duration::ZERO,
        bank: None,
    });
    let left = {
        let mut spent = SPENT.lock().unwrap_or_else(|e| e.into_inner());
        if spent.frame != frame {
            (spent.frame, spent.frame_spent) = (frame, Duration::ZERO);
        }
        let now = Instant::now();
        let (banked, at) = spent.bank.unwrap_or((LASTING_BANK, now));
        let room = (banked + now.duration_since(at) / 4).min(LASTING_BANK);
        spent.bank = Some((room, now));
        let left = LASTING_FRAME.saturating_sub(spent.frame_spent).min(room);
        spent.frame_spent += left;
        if let Some((banked, _)) = spent.bank.as_mut() {
            *banked = banked.saturating_sub(left);
        }
        left
    };
    if left.is_zero() {
        return;
    }
    let started = Instant::now();
    if !p.computes() && claim(p) {
        make_here(p);
    } else {
        bump(p);
        until_made(p, left);
    }
    let whole = started.elapsed();
    BLOCKED_US.fetch_add(whole.as_micros() as u64, Ordering::Relaxed);
    let waited = whole.min(left);
    {
        let mut spent = SPENT.lock().unwrap_or_else(|e| e.into_inner());
        if spent.frame == frame {
            spent.frame_spent = spent.frame_spent.saturating_sub(left - waited);
        }
        if let Some((banked, _)) = spent.bank.as_mut() {
            *banked = (*banked + (left - waited)).min(LASTING_BANK);
        }
    }
    let kept = p.is_made();
    static ONCE: std::sync::Once = std::sync::Once::new();
    ONCE.call_once(|| {
        tracing::debug!(
            frame,
            ms = waited.as_millis() as u64,
            kept,
            "pipeline: a draw or dispatch whose loss would last waited for it past the frame's budget (the first)"
        );
    });
    KEPT[usize::from(!kept)].fetch_add(1, Ordering::Relaxed);
    KEPT_MS.fetch_add(waited.as_millis() as u64, Ordering::Relaxed);
}

/// Waits past the frames' budgets ([`wait_lasting`]) that ended with the
/// pipeline made, and those that did not; and their milliseconds.
static KEPT: [AtomicU64; 2] = [const { AtomicU64::new(0) }; 2];
static KEPT_MS: AtomicU64 = AtomicU64::new(0);

/// Waits until `p` is made or `left` has passed. At each wake the worker
/// making it, once one has taken it, is raised to normal priority
/// ([`boost_maker`]), outside `DONE`'s lock; `made` is looked at under the
/// lock before each wait, and set before the lock is taken to notify, so no
/// notification is missed. A pipeline still queued when the wait begins has
/// no maker to raise, and the next wake may be its own completion: the
/// worker that takes it raises itself then, the ask being made before
/// ([`boost_on_pop`]).
fn until_made(p: &Pending, left: Duration) {
    let started = Instant::now();
    let (lock, done) = &DONE;
    loop {
        boost_maker(p);
        let held = lock.lock().unwrap_or_else(|e| e.into_inner());
        if p.is_made() {
            break;
        }
        let rest = left.saturating_sub(started.elapsed());
        if rest.is_zero() {
            break;
        }
        let _ = done.wait_timeout(held, rest).unwrap_or_else(|e| e.into_inner());
    }
}

/// The key of the quad mask variant of the pipeline with `key`.
fn quad_key(key: &str) -> String {
    blake3::hash(format!("{key} quad mask").as_bytes()).to_hex()[..32].to_owned()
}

/// Title pipelines by key: the title's creation of one the list named
/// gets the one queued or made already, and so does a second creation of
/// the same.
static SHARED: Mutex<Option<FxHashMap<String, Arc<Pending>>>> = Mutex::new(None);

/// The one pipeline with `p`'s key.
pub(crate) fn shared(p: Pending) -> Arc<Pending> {
    let mut shared = SHARED.lock().unwrap_or_else(|e| e.into_inner());
    shared.get_or_insert_with(FxHashMap::default).entry(p.key.clone()).or_insert_with(|| Arc::new(p)).clone()
}

/// Hands `p` to the workers unless it is queued or made, or one of its
/// shaders is skipped (`LARP_SKIP_PIPELINES`).
fn queue(p: &Arc<Pending>) {
    // One made and released already has its blob: its first draw makes it,
    // unless the title created it during its world's load: a blob on disk
    // is not a live pipeline, so that one is made and kept now.
    if queue_skips_warmed(p.warmed.load(Ordering::Relaxed), p.world.load(Ordering::Relaxed)) {
        return;
    }
    if super::skipped_shader(&p.shaders).is_none() && !p.shaders.is_empty() {
        start(p, QUEUED);
    }
}

/// Whether [`queue`] leaves a pipeline to its first draw: one warmed from
/// its blob and released, unless it is kept for the world's load.
fn queue_skips_warmed(warmed: bool, world: bool) -> bool {
    warmed && !world
}

/// Cold pipeline prewarm policy (`LARP_PREWARM_COLD=smart|compute|all`,
/// default `smart`; forced `all` when `LARP_PRELOAD` is active).
#[derive(Clone, Copy, Debug, PartialEq, Eq)]
enum PrewarmColdPolicy {
    Smart,
    Compute,
    All,
}

impl PrewarmColdPolicy {
    fn as_str(self) -> &'static str {
        match self {
            Self::Smart => "smart",
            Self::Compute => "compute",
            Self::All => "all",
        }
    }
}

/// Minimum warmed keys on disk before `LARP_PREWARM_COLD=smart` treats the
/// cache as warm and leaves cold compute ubershaders to trickle/lazy compile.
const COLD_START_WARMED_THRESHOLD: usize = 500;

fn parse_prewarm_cold_policy(value: Option<&str>) -> PrewarmColdPolicy {
    match value.map(|v| v.trim().to_ascii_lowercase()).as_deref() {
        Some("all" | "full" | "1" | "true") => PrewarmColdPolicy::All,
        Some("compute" | "cs") => PrewarmColdPolicy::Compute,
        _ => PrewarmColdPolicy::Smart,
    }
}

fn prewarm_cold_policy() -> PrewarmColdPolicy {
    static POLICY: OnceLock<PrewarmColdPolicy> = OnceLock::new();
    *POLICY.get_or_init(|| {
        let preload = preload_asked(std::env::var("LARP_PRELOAD").ok().as_deref());
        let policy = if preload {
            PrewarmColdPolicy::All
        } else {
            parse_prewarm_cold_policy(std::env::var("LARP_PREWARM_COLD").ok().as_deref())
        };
        tracing::info!(
            mode = policy.as_str(),
            "pipelines: cold prewarm policy (LARP_PREWARM_COLD=smart|compute|all)"
        );
        policy
    })
}

fn should_prewarm_with(
    policy: PrewarmColdPolicy,
    world: bool,
    is_graphics: bool,
    lasting: bool,
    drawn: impl FnOnce() -> bool,
    has_blob: impl FnOnce() -> bool,
    warmed_count: impl FnOnce() -> usize,
) -> bool {
    match policy {
        PrewarmColdPolicy::All => true,
        PrewarmColdPolicy::Compute => {
            world || (is_graphics && lasting) || (!is_graphics && lasting) || drawn() || has_blob()
        }
        PrewarmColdPolicy::Smart => {
            world
                || (is_graphics && lasting)
                || (!is_graphics && lasting && warmed_count() < COLD_START_WARMED_THRESHOLD)
                || drawn()
                || has_blob()
        }
    }
}

/// Whether `p` is queued eagerly at startup/creation into the blocking warmup
/// queue. In `smart` mode (default), lasting bake graphics pipelines,
/// previously-used graphics/compute pipelines (`drawn-pipelines.txt` ∪
/// `used-pipelines.txt`), and already-warmed blobs are eagerly prewarmed; on an
/// uninitialized/cold blob store (`warmed_count < 500`), cold lasting compute
/// ubershaders are also prewarmed to avoid multi-second in-play stalls. In
/// `compute` mode all lasting compute pipelines are always prewarmed; in `all`
/// mode (and `LARP_PRELOAD=1`) every pipeline is prewarmed.
fn should_prewarm(p: &Pending) -> bool {
    should_prewarm_with(
        prewarm_cold_policy(),
        p.world.load(Ordering::Relaxed),
        p.graphics.is_some(),
        p.lasting(),
        || drawn_before(&p.key),
        || super::blobs::has_blob(&p.key),
        super::blobs::warmed_count,
    )
}

/// Whether cold compute pipelines skipped by `LARP_PREWARM_COLD=smart` are
/// trickle-compiled on a single low-priority E-core worker after startup hold
/// ends (`LARP_TRICKLE_COMPUTE=0` to disable; default on).
fn parse_trickle_compute(value: Option<&str>) -> bool {
    !value.is_some_and(|v| {
        matches!(v.trim().to_ascii_lowercase().as_str(), "0" | "off" | "false" | "no")
    })
}

fn trickle_compute_allowed(policy: PrewarmColdPolicy, preload: bool, env_val: Option<&str>) -> bool {
    !preload && policy == PrewarmColdPolicy::Smart && parse_trickle_compute(env_val)
}

fn trickle_compute_enabled() -> bool {
    static ON: OnceLock<bool> = OnceLock::new();
    *ON.get_or_init(|| {
        let preload = preload_asked(std::env::var("LARP_PRELOAD").ok().as_deref());
        let on = trickle_compute_allowed(
            prewarm_cold_policy(),
            preload,
            std::env::var("LARP_TRICKLE_COMPUTE").ok().as_deref(),
        );
        tracing::info!(on, "pipelines: background E-core compute trickle prewarm (LARP_TRICKLE_COMPUTE)");
        on
    })
}

static TRICKLE_COMPUTE: (Mutex<VecDeque<Arc<Pending>>>, Condvar) = (Mutex::new(VecDeque::new()), Condvar::new());

fn trickle_already_done(p: &Pending) -> bool {
    p.is_made() || p.warmed.load(Ordering::Relaxed) || super::blobs::has_blob(&p.key)
}

fn enqueue_trickle_compute(p: &Arc<Pending>) {
    if !p.computes() || !trickle_compute_enabled() {
        return;
    }
    if trickle_already_done(p) {
        return;
    }
    if p.shaders.is_empty() || super::skipped_shader(&p.shaders).is_some() {
        return;
    }
    if p.trickle_queued.swap(true, Ordering::Relaxed) {
        return;
    }
    let (lock, cv) = &TRICKLE_COMPUTE;
    let mut q = lock.lock().unwrap_or_else(|e| e.into_inner());
    q.push_back(p.clone());
    cv.notify_one();
}

const TRICKLE_PAUSE_3D_SLEEP: Duration = Duration::from_millis(500);
const TRICKLE_YIELD_SLEEP: Duration = Duration::from_millis(250);
const TRICKLE_COOLDOWN_3D: Duration = Duration::from_millis(750);
const TRICKLE_COOLDOWN_IDLE: Duration = Duration::from_millis(200);
const TRICKLE_3D_ENTRY_COOLDOWN: Duration = Duration::from_secs(15);

#[inline]
fn update_3d_entry_cooldown(
    prev_in_active_3d: &mut bool,
    cooldown_until: &mut Option<Instant>,
    in_active_3d: bool,
    now: Instant,
) -> bool {
    if in_active_3d && !*prev_in_active_3d {
        *cooldown_until = Some(now + TRICKLE_3D_ENTRY_COOLDOWN);
    }
    *prev_in_active_3d = in_active_3d;
    cooldown_until.is_some_and(|until| now < until)
}

#[allow(clippy::too_many_arguments)]
fn trickle_yield_delay(
    pause_in_3d: bool,
    in_active_3d: bool,
    awaiting_phases: bool,
    in_3d_entry_cooldown: bool,
    waiting: u64,
    in_wait: u64,
    commit_low: bool,
    vram_tight: bool,
    vram_critical: bool,
    gpu_busy_high: bool,
) -> Option<Duration> {
    if awaiting_phases || in_3d_entry_cooldown || (pause_in_3d && in_active_3d) {
        return Some(TRICKLE_PAUSE_3D_SLEEP);
    }
    if waiting > 0
        || in_wait > 0
        || commit_low
        || vram_tight
        || vram_critical
        || gpu_busy_high
    {
        return Some(TRICKLE_YIELD_SLEEP);
    }
    None
}

fn trickle_post_compile_delay(pause_in_3d: bool, in_active_3d: bool) -> Duration {
    if !pause_in_3d && in_active_3d {
        TRICKLE_COOLDOWN_3D
    } else {
        TRICKLE_COOLDOWN_IDLE
    }
}

/// Spawns one E-core worker once startup hold ends to trickle-compile cold
/// compute pipelines into disk blobs while genuinely idle (paused between
/// `HOLD_ENDED` and `PHASES_DONE`, plus a 15 s cooldown on `IN_ACTIVE_3D`
/// entry). Runs at `EcoQoS` + `THREAD_PRIORITY_LOWEST` while sleeping and
/// temporarily raises to `HighQoS` + `THREAD_PRIORITY_BELOW_NORMAL (-1)`
/// around `CreateComputePipelineState` to prevent lock inversion inside
/// `nvwgf2umx.dll`.
fn start_compute_trickle() {
    if !trickle_compute_enabled() {
        return;
    }
    static STARTED: std::sync::Once = std::sync::Once::new();
    STARTED.call_once(|| {
        let mut builder = std::thread::Builder::new().name("larp-compute-trickle".into());
        if let Some(stack) = worker_stack() {
            builder = builder.stack_size(stack);
        }
        let spawned = builder.spawn(|| {
            register_worker(TRICKLE_WORKER_IDX);
            restore_trickle_worker_state();
            let trickle_lock = &PRIORITY_LOCKS[TRICKLE_WORKER_IDX];
            let trickle_mark = &BOOSTED[TRICKLE_WORKER_IDX];
            let mut compiled = 0u64;
            let mut skipped = 0u64;
            let mut announced_done = false;
            let mut prev_in_active_3d = false;
            let mut active_3d_cooldown_until: Option<Instant> = None;
            let mut last_commit_sample: Option<(Instant, bool)> = None;
            let pause_in_3d = crate::perf_flags::trickle_pause_3d();
            loop {
                let p = {
                    let (lock, cv) = &TRICKLE_COMPUTE;
                    let mut q = lock.lock().unwrap_or_else(|e| e.into_inner());
                    loop {
                        while let Some(front) = q.front() {
                            if trickle_already_done(front) {
                                q.pop_front();
                                skipped += 1;
                            } else {
                                break;
                            }
                        }
                        if let Some(p) = q.pop_front() {
                            announced_done = false;
                            break p;
                        }
                        if (compiled > 0 || skipped > 0) && !announced_done {
                            announced_done = true;
                            tracing::info!(
                                compiled,
                                skipped,
                                "pipelines: background E-core compute trickle caught up"
                            );
                        }
                        q = cv.wait(q).unwrap_or_else(|e| e.into_inner());
                    }
                };

                // Yield immediately between `HOLD_ENDED` and `PHASES_DONE`,
                // during the 15 s cooldown after `IN_ACTIVE_3D` entry, or to
                // any on-demand pipeline, low-commit state, VRAM pressure,
                // high GPU busy load, or hard 3D pause (`LARP_TRICKLE_PAUSE_3D=1`)
                // so cold compute PSO compiles never contend with world entry.
                loop {
                    let in_active_3d = crate::host::in_active_3d();
                    let awaiting_phases =
                        PHASES_HOOKED.load(Ordering::Acquire) && !PHASES_DONE.load(Ordering::Acquire);
                    let in_3d_entry_cooldown = update_3d_entry_cooldown(
                        &mut prev_in_active_3d,
                        &mut active_3d_cooldown_until,
                        in_active_3d,
                        Instant::now(),
                    );
                    let commit_low = match last_commit_sample {
                        Some((at, low)) if at.elapsed() < TRICKLE_COMMIT_SAMPLE_INTERVAL => low,
                        _ => {
                            let low = SystemCommit::sample()
                                .is_some_and(|commit| trickle_commit_headroom_low(commit.headroom()));
                            last_commit_sample = Some((Instant::now(), low));
                            low
                        }
                    };
                    if let Some(delay) = trickle_yield_delay(
                        pause_in_3d,
                        in_active_3d,
                        awaiting_phases,
                        in_3d_entry_cooldown,
                        WAITING.load(Ordering::Relaxed),
                        IN_WAIT.load(Ordering::Relaxed),
                        commit_low,
                        crate::cardmem::is_tight(),
                        crate::cardmem::is_critical(),
                        crate::host::gpu_busy_high(),
                    ) {
                        std::thread::sleep(delay);
                        if trickle_already_done(&p) {
                            break;
                        }
                        continue;
                    }
                    break;
                }

                // Re-check `blobs::has_blob` / resident state right before claim.
                if trickle_already_done(&p) {
                    skipped += 1;
                    continue;
                }

                // Atomically claim ONLY if still `NOT_QUEUED` and unwarmed so
                // on-demand `start`/`claim_direct` never double-compiles or deadlocks.
                let claimed = {
                    let _queue = QUEUE.lock().unwrap_or_else(|e| e.into_inner());
                    if !p.is_made()
                        && !p.warmed.load(Ordering::Relaxed)
                        && p.queue_state.load(Ordering::Relaxed) == NOT_QUEUED
                    {
                        p.queue_state.store(MAKING, Ordering::Relaxed);
                        p.maker.store(worker_id(TRICKLE_WORKER_IDX), Ordering::Release);
                        true
                    } else {
                        false
                    }
                };
                if !claimed {
                    skipped += 1;
                    continue;
                }

                // Raise from `LOWEST (-2)` + `EcoQoS` to `BELOW_NORMAL (-1)` + `HighQoS`
                // around `CreateComputePipelineState` without downgrading an active
                // waiter's `BOOST_RAISED`/`BOOST_URGENT`.
                {
                    let _held = trickle_lock.lock().unwrap_or_else(|e| e.into_inner());
                    if trickle_mark.load(Ordering::Relaxed) < BOOST_RAISED {
                        set_trickle_compile_priority();
                    }
                }
                {
                    let _making = Making::new(&p.maker, worker_id(TRICKLE_WORKER_IDX));
                    p.make();
                }
                let _ = after_made_level(trickle_lock, trickle_mark);
                restore_trickle_worker_state();
                compiled += 1;
                if compiled.is_multiple_of(8) {
                    refresh_drawn_commit_guard();
                }
                let in_active_3d = crate::host::in_active_3d();
                let _ = update_3d_entry_cooldown(
                    &mut prev_in_active_3d,
                    &mut active_3d_cooldown_until,
                    in_active_3d,
                    Instant::now(),
                );
                std::thread::sleep(trickle_post_compile_delay(pause_in_3d, in_active_3d));
            }
        });
        if let Err(e) = spawned {
            tracing::warn!(error = %e, "pipelines: could not start background compute trickle worker");
        }
    });
}

/// At the title's creation of a pipeline: the one with its key, queued for
/// the workers when [`should_prewarm`] holds. The first creation starts the
/// listed ones ([`listed`]).
pub(crate) fn created(p: Pending) -> Arc<Pending> {
    static LISTED: std::sync::Once = std::sync::Once::new();
    LISTED.call_once(listed);
    CREATED[usize::from(p.computes())].fetch_add(1, Ordering::Relaxed);
    let p = shared(p);
    // The world's load (after the menu's hold, before the render phases):
    // kept once made (`LARP_KEEP_WORLD_LOAD=1`, opt-in). Otherwise these
    // are made and let go with nothing asking, and the world's first frames
    // make them again at their draws (139 in the first second of one run, a
    // 1.6 s frame).
    if keep_world_load()
        && !p.computes()
        && in_world_load(
            PHASES_HOOKED.load(Ordering::Relaxed),
            HOLD.load(Ordering::Relaxed),
            PHASES_DONE.load(Ordering::Relaxed),
            HOLD_ENDED_MS.load(Ordering::Relaxed),
            crate::host::now_ms(),
        )
        && world_load_admits(&p)
    {
        p.world.store(true, Ordering::Relaxed);
    }
    if should_prewarm(&p) {
        queue(&p);
    } else if p.computes() {
        enqueue_trickle_compute(&p);
    }
    // `LARP_QUAD_PREWARM`: a creation before the render phases (the menu's
    // set, the world's load) has its quad mask variant queued with it, so
    // that the hold and the load make both, and keep it (`keeps_quad_variant`,
    // under the commit guard).
    if quad_prewarm()
        && !PHASES_DONE.load(Ordering::Relaxed)
        && let Some(g) = p.graphics.as_deref()
        && g.takes_quad_mask()
    {
        let q = shared(Pending::quad_of(&p));
        if !q.is_made() {
            queue(&q);
            QUAD_AT_CREATION.fetch_add(1, Ordering::Relaxed);
        }
    }
    p
}

/// Pipelines made and kept because the title created them during its
/// world's load ([`Pending::world`]).
static WORLD_LOAD_KEPT: AtomicU64 = AtomicU64::new(0);

/// The most creations the world's load marks to keep: the world's first
/// second made 139 at their draws in one run, so this covers the entry burst
/// while bounding what an 8-12 GB card or a 16-32 GB PC holds extra.
const WORLD_LOAD_MAX: u64 = 256;

/// Creations the world's load has marked ([`world_load_admits`]).
static WORLD_LOAD_MARKED: AtomicU64 = AtomicU64::new(0);

/// Whether one more creation in the world's load may be marked to keep: not
/// past [`WORLD_LOAD_MAX`], and not once Windows commit headroom is low (the
/// same 4 GiB floor that pauses drawn-pipeline retention).
fn world_load_admits(p: &Pending) -> bool {
    if p.world.load(Ordering::Relaxed) {
        return true;
    }
    let marked = WORLD_LOAD_MARKED.load(Ordering::Relaxed);
    if marked.is_multiple_of(DRAWN_COMMIT_CHECK_STRIDE) {
        refresh_drawn_commit_guard();
    }
    if !world_load_may_mark(marked, DRAWN_COMMIT_LOW.load(Ordering::Relaxed)) {
        return false;
    }
    WORLD_LOAD_MARKED.fetch_add(1, Ordering::Relaxed) < WORLD_LOAD_MAX
}

/// [`world_load_admits`] for `marked` creations so far and the commit guard.
fn world_load_may_mark(marked: u64, commit_low: bool) -> bool {
    kept_under_commit_guard(marked < WORLD_LOAD_MAX, commit_low)
}

/// Whether `LARP_KEEP_WORLD_LOAD` keeps the pipelines made for the world's
/// load: opt-in, only when it is `1`.
fn parse_keep_world_load(value: Option<&str>) -> bool {
    value.is_some_and(|v| v.trim() == "1")
}

fn keep_world_load() -> bool {
    static ON: OnceLock<bool> = OnceLock::new();
    *ON.get_or_init(|| parse_keep_world_load(std::env::var("LARP_KEEP_WORLD_LOAD").ok().as_deref()))
}

/// The detour of the title's render-phase build is placed
/// ([`render_phases_hooked`]): only then does [`wait_until_all_made`] run,
/// so only then can [`PHASES_DONE`] close the world-load window.
static PHASES_HOOKED: AtomicBool = AtomicBool::new(false);

/// When (host ms) the menu's hold ended; 0 while it has not.
static HOLD_ENDED_MS: AtomicU64 = AtomicU64::new(0);

/// The longest the world-load window stays open after the hold, in case the
/// render phases are never built (a title left at its menu).
const WORLD_LOAD_WINDOW_MS: u64 = 600_000;

/// The menu's hold ended: opens the world-load window ([`in_world_load`]).
/// The clock is read only with `LARP_KEEP_WORLD_LOAD=1`.
fn note_hold_ended() {
    if keep_world_load() {
        HOLD_ENDED_MS.store(crate::host::now_ms().max(1), Ordering::Relaxed);
    }
}

/// Called when the detour of the title's render-phase build is placed.
pub(crate) fn render_phases_hooked() {
    PHASES_HOOKED.store(true, Ordering::Release);
}

/// Whether a creation now falls in the world's load: the render-phase
/// detour is placed, the hold is over, the phases are not built yet, and
/// the hold ended less than [`WORLD_LOAD_WINDOW_MS`] ago. Without the
/// detour nothing would close the window, so it never opens.
fn in_world_load(hooked: bool, hold: bool, phases_done: bool, hold_ended_ms: u64, now_ms: u64) -> bool {
    hooked && !hold && !phases_done && hold_ended_ms != 0 && now_ms.saturating_sub(hold_ended_ms) < WORLD_LOAD_WINDOW_MS
}

/// Queues every pipeline the list of earlier runs names
/// (`super::created`), on a thread of its own, and starts the progress
/// ([`progress`]). The title creates its first pipelines in its first
/// seconds, before its menu; from then the workers have the whole set, the
/// second batch included, which the title itself creates only when its
/// world loads.
///
/// Prewarm quad mask variants ([`Pending::quad_of`]) only for pipeline
/// keys a previous draw requested. Many pipelines share render targets
/// with fading draws but never use the mask. A first request for a new
/// variant is handled by [`ready`], including its usual cache lookup.
/// `LARP_QUAD_PREWARM=1` ([`quad_prewarm`]) adds the variant of every
/// pipeline that can take the mask.
fn listed() {
    HOLD.store(true, Ordering::Relaxed);
    let spawned = std::thread::Builder::new().name("larp-pipelines-listed".into()).spawn(|| {
        let began = Instant::now();
        // Before any listed pipeline is queued: those it names are then
        // passed over undescribed (`Pending::make`).
        super::manifest::load();
        let with_variant = super::created::quads();
        let [mut queued, mut skipped_cold, mut variants] = [0u64; 3];
        // What is read here is also what the first save of the list needs
        // of the files (`super::created::seed`), so that the blobs' writer
        // does not read and key them again; only when both read whole.
        let read = super::blobs::dir().map(|dir| super::created::read_listed(dir, |pending| {
            let p = shared(pending);
            if should_prewarm(&p) {
                queue(&p);
                queued += 1;
            } else {
                if p.computes() {
                    enqueue_trickle_compute(&p);
                }
                skipped_cold += 1;
            }
            // `LARP_QUAD_PREWARM=1`: also every pipeline that can take the
            // quad sample mask (the title's dithered fade-in), not only those
            // an earlier run's draw asked a variant of. An unseen variant is
            // not ready at its first fade-in draw: since v1.2.1 that draw is
            // drawn whole with the base pipeline until the workers have made
            // it (by default), or waits for it to be compiled on the draw
            // thread, 0.3-1.8 s each (83 of one run's 93 in-play compiles),
            // with `LARP_QUAD_VARIANT_WAIT=1`. Prewarmed, it is made here and
            // kept (`keeps_quad_variant`), so it is ready. Guessing is why it
            // is opt-in: #109 narrowed the startup prewarm to the variants
            // used before, as guessed ones caused real creations on warm
            // starts. `takes_quad_mask` keeps the guess to pipelines that can
            // take the mask at all.
            if let Some(g) = p.graphics.as_deref()
                && (with_variant.contains(p.key()) || (quad_prewarm() && g.takes_quad_mask()))
            {
                queue(&shared(Pending::quad_of(&p)));
                variants += 1;
            }
            p
        }));
        let without_shader = match read {
            Some(Ok(read)) => {
                let n = read.without_shader;
                super::created::seed(read);
                n
            }
            Some(Err(e)) => {
                tracing::warn!(error = %e, "pipelines: the listed creations could not be read");
                0
            }
            None => 0,
        };
        tracing::info!(
            listed = queued + skipped_cold + without_shader,
            queued,
            skipped_cold,
            quad_mask_variants = variants,
            without_a_stored_shader = without_shader,
            ms = began.elapsed().as_millis() as u64,
            "pipelines: those of the title's creations in earlier runs are queued"
        );
        LISTED_COUNT.store(queued + skipped_cold, Ordering::Relaxed);
        LISTED_QUEUED.store(true, Ordering::Release);
    });
    if let Err(e) = spawned {
        tracing::warn!(error = %e, "pipelines: no thread to queue the listed ones");
        LISTED_QUEUED.store(true, Ordering::Release);
    }
    progress();
}

/// `LARP_QUAD_PREWARM=1`: [`listed`] and [`created`] also prewarm the quad
/// mask variant of every pipeline that can take the mask
/// (`GraphicsState::takes_quad_mask`), not only those a draw asked for in an
/// earlier run. Opt-in: upstream's #109 narrowed the startup prewarm to
/// previously used variants because guessing caused real creations on warm
/// starts. Since v1.2.1 every quad mask variant made is kept resident while
/// the commit headroom holds (`keeps_quad_variant`), so the guessed ones cost
/// memory too; the drawn-pipeline commit guard pauses that.
fn quad_prewarm() -> bool {
    static ON: OnceLock<bool> = OnceLock::new();
    *ON.get_or_init(|| {
        let on = parse_quad_prewarm(std::env::var("LARP_QUAD_PREWARM").ok().as_deref());
        if on {
            tracing::info!("pipelines (LARP_QUAD_PREWARM): quad mask variants of every depth-tested triangle pipeline are prewarmed");
        }
        on
    })
}

/// The value of `LARP_QUAD_PREWARM`: on only for `1`.
fn parse_quad_prewarm(value: Option<&str>) -> bool {
    value.is_some_and(|v| v.trim() == "1")
}

/// Quad mask variants queued with their pipeline's creation before the
/// render phases (`LARP_QUAD_PREWARM`).
static QUAD_AT_CREATION: AtomicU64 = AtomicU64::new(0);

/// Whether [`listed`] has queued all it had.
static LISTED_QUEUED: AtomicBool = AtomicBool::new(false);
/// Number of pipelines loaded from earlier runs' list (`queued + skipped_cold`).
static LISTED_COUNT: AtomicU64 = AtomicU64::new(0);

/// Whether the title is kept at its menu ([`holding_input`]).
static HOLD: AtomicBool = AtomicBool::new(false);
/// Set strictly once in [`progress`] when the startup menu hold actually ends.
/// Guards [`workers`] against racing `HOLD.store(true)` at startup so all
/// warmup workers stay unpinned at NORMAL priority until warmup completes.
static HOLD_ENDED: AtomicBool = AtomicBool::new(false);

/// Whether the title gets no input yet: from its first creation of a
/// pipeline until the workers' queue has been empty for [`HOLD_EMPTY`]
/// (or [`HOLD_EMPTY_COLD_START`] / [`HOLD_EMPTY_PRELOAD_COLD_START`] on a clean
/// install before Batch 1 arrives) with the listed pipelines queued.
pub fn holding_input() -> bool {
    HOLD.load(Ordering::Relaxed)
}

const HOLD_EMPTY: Duration = Duration::from_secs(3);
const HOLD_EMPTY_COLD_START: Duration = Duration::from_secs(20);
const HOLD_EMPTY_PRELOAD_COLD_START: Duration = Duration::from_secs(30);
const COLD_START_MIN_MADE: u64 = 500;
const PROGRESS_LOG_INTERVAL: Duration = Duration::from_secs(1);
const PROGRESS_LOG_STEP: u64 = 500;

/// How long the worker queue must stay empty before ending the startup menu hold.
/// On a clean install (`listed_count == 0`) before Batch 1 arrives (`made < 500`),
/// the title creates a single tiny menu PSO and then takes ~4-12 s before submitting
/// Batch 1 (~60,619 PSOs); extending the empty hold prevents releasing the menu or
/// exiting `LARP_PRELOAD=1` prematurely. Once Batch 1 arrives (`made >= 500`) or
/// on warm boots (`listed_count > 0`), normal [`HOLD_EMPTY`] (3 s) applies.
fn hold_empty_timeout(listed_count: u64, made: u64, cold_mode: bool, preload: bool) -> Duration {
    if listed_count == 0 && made < COLD_START_MIN_MADE && (cold_mode || preload) {
        if preload {
            HOLD_EMPTY_PRELOAD_COLD_START
        } else {
            HOLD_EMPTY_COLD_START
        }
    } else {
        HOLD_EMPTY
    }
}

fn should_log_progress(made: u64, total: u64, last_log_made: u64, since_last_log: Duration) -> bool {
    total > 0
        && made > last_log_made
        && (since_last_log >= PROGRESS_LOG_INTERVAL
            || made.saturating_sub(last_log_made) >= PROGRESS_LOG_STEP)
}

/// The title's render phases are built ([`wait_until_all_made`] returned):
/// its creations from then are in play.
static PHASES_DONE: AtomicBool = AtomicBool::new(false);

/// Whether the title stands in [`wait_until_all_made`] (its watchdog is
/// fed meanwhile, [`feeder`]).
static AT_PHASES: AtomicBool = AtomicBool::new(false);

/// Returns when no pipeline is queued or being made: called on the
/// title's thread where the title itself waits for all its pipeline jobs,
/// at the end of the routine that builds its render phases
/// (`frame_render_phases_create`).
/// That routine's constructors create the
/// title's second batch, some 23,500 pipelines, after the start is
/// pressed, and then wait with no limit for the console's compiles; here
/// a creation returns at once, so that wait is over at once and the world
/// started 23 s later with the batch still being made. In a run whose
/// list named the batch ([`listed`]) the queue is empty by then, and this
/// returns at once; in a first run the title stands on its loading screen
/// until the batch is made, the count at the top ([`progress`]).
pub fn wait_until_all_made() {
    let began = Instant::now();
    let waiting = WAITING.load(Ordering::Relaxed);
    feeder();
    AT_PHASES.store(true, Ordering::Relaxed);
    while WAITING.load(Ordering::Relaxed) > 0 {
        std::thread::sleep(Duration::from_millis(50));
    }
    AT_PHASES.store(false, Ordering::Relaxed);
    PHASES_DONE.store(true, Ordering::Release);
    tracing::info!(
        queued_at_its_start = waiting,
        ms = began.elapsed().as_millis() as u64,
        "pipelines: the title's render phases are built, it was held until every queued pipeline was made"
    );
    if keep_world_load() {
        tracing::info!(
            world_load_kept = WORLD_LOAD_KEPT.load(Ordering::Relaxed),
            world_load_marked = WORLD_LOAD_MARKED.load(Ordering::Relaxed),
            "pipelines (LARP_KEEP_WORLD_LOAD): the world's load is over"
        );
    }
}

/// Pipelines made of those ever queued (by workers and by title threads).
static FINISHED: AtomicU64 = AtomicU64::new(0);

/// One left the queue made.
fn finished() {
    FINISHED.fetch_add(1, Ordering::Relaxed);
    if WAITING.fetch_sub(1, Ordering::Relaxed) == 1 {
        say_drained();
    }
}

/// Starts the thread that shows the queue's progress across the top of
/// the picture while pipelines are being made, a bar and "made / of" for
/// the batch since the queue was last empty (while the title is held, and
/// later for a batch of [`SHOWN_FROM`] or more), and that ends the hold.
fn progress() {
    /// A batch smaller than this after the hold is not shown: a handful
    /// made in play would flash the bar.
    const SHOWN_FROM: u64 = 10;
    let spawned = std::thread::Builder::new().name("larp-pipelines-progress".into()).spawn(|| {
        // What was finished when the batch began, and since when the queue is empty.
        let mut batch_from = FINISHED.load(Ordering::Relaxed);
        let mut batch_made_from = super::blobs::MADE.load(Ordering::Relaxed);
        let mut batch_loaded_from = super::blobs::LOADED.load(Ordering::Relaxed);
        let mut empty_since: Option<Instant> = None;
        let mut shown: Option<(u64, u64, bool)> = None;
        let mut last_log_at = Instant::now();
        let mut last_log_made: u64 = 0;
        let mut last_commit_sample = Instant::now();
        let mut commit_warning_active = false;
        let preload = preload_asked(std::env::var("LARP_PRELOAD").ok().as_deref());
        loop {
            std::thread::sleep(Duration::from_millis(250));
            if (keep_graphics_pipelines() || keep_drawn_pipelines_enabled())
                && last_commit_sample.elapsed() >= COMMIT_SAMPLE_INTERVAL
            {
                last_commit_sample = Instant::now();
                if let Some(commit) = SystemCommit::sample() {
                    if keep_graphics_pipelines() {
                        let low = commit.headroom() < LOW_COMMIT_HEADROOM_BYTES;
                        if low && !commit_warning_active {
                            commit.report(LOW_COMMIT_HEADROOM_BYTES, "running");
                        }
                        commit_warning_active = low;
                    }
                    if keep_drawn_pipelines_enabled() && drawn_commit_headroom_low(commit.headroom()) {
                        refresh_drawn_commit_guard();
                    }
                }
            }
            let waiting = WAITING.load(Ordering::Relaxed);
            let made = FINISHED.load(Ordering::Relaxed).saturating_sub(batch_from);
            let of = made + waiting;
            let compiled = super::blobs::MADE.load(Ordering::Relaxed).saturating_sub(batch_made_from);
            let loaded = super::blobs::LOADED.load(Ordering::Relaxed).saturating_sub(batch_loaded_from);
            let loading_cache = loaded > 0 && loaded >= compiled;
            let hold = HOLD.load(Ordering::Relaxed);
            if waiting == 0 {
                let since = *empty_since.get_or_insert_with(Instant::now);
                let listed_queued = LISTED_QUEUED.load(Ordering::Acquire);
                let cold_mode = prewarm_cold_policy() != PrewarmColdPolicy::Smart
                    || super::blobs::warmed_count() < COLD_START_WARMED_THRESHOLD;
                let empty_timeout = hold_empty_timeout(
                    LISTED_COUNT.load(Ordering::Relaxed),
                    made,
                    cold_mode,
                    preload,
                );
                if hold && listed_queued && since.elapsed() >= empty_timeout {
                    note_hold_ended();
                    HOLD.store(false, Ordering::Relaxed);
                    HOLD_ENDED.store(true, Ordering::Release);
                    start_compute_trickle();
                    // Persist `warm-manifest-v1.bin` immediately after startup hold
                    // so `TerminateProcess` exits never discard manifest entries.
                    if let Some(Err(error)) = super::manifest::flush() {
                        tracing::warn!(%error, "pipeline warm manifest: post-hold flush failed");
                    }
                    larp_core::cpu::pin_background_thread_eco("pipelines-progress");
                    let (shader_cache_hits, shader_cache_misses) = crate::shader_cache::counts();
                    // The `_s` times are thread-seconds summed over every
                    // thread since the start, as in the "host pipelines: all
                    // made" line: they run past the wall time with workers
                    // side by side.
                    let secs = |ns: &AtomicU64| ns.load(Ordering::Relaxed) as f64 / 1e9;
                    tracing::info!(
                        made,
                        resident_graphics = KEPT_FOR_DRAWS.load(Ordering::Relaxed),
                        resident_compute = KEPT_COMPUTE.load(Ordering::Relaxed),
                        loaded_with_blob = super::blobs::LOADED.load(Ordering::Relaxed),
                        skipped_with_blob = super::blobs::PASSED_OVER.load(Ordering::Relaxed),
                        created_without_blob = super::blobs::MADE.load(Ordering::Relaxed),
                        manifest_skipped = super::manifest::SKIPPED.load(Ordering::Relaxed),
                        translating_s = format_args!("{:.1}", secs(&super::TRANSLATION_NS[0])),
                        waiting_for_translations_s = format_args!("{:.1}", secs(&super::TRANSLATION_NS[1])),
                        workers_making_s = format_args!("{:.1}", secs(&WORKER_NS[1])),
                        pipeline_queue_peak = HOLD_PEAK.load(Ordering::Relaxed),
                        blob_writer_queue_peak = super::blobs::queue_peak(),
                        shader_cache_hits,
                        shader_cache_misses,
                        worker_priority_boosts = BOOSTS.load(Ordering::Relaxed),
                        "pipelines: every queued one is made, the title gets its input"
                    );
                    if quad_prewarm() {
                        tracing::info!(
                            quad_variants_at_creation = QUAD_AT_CREATION.load(Ordering::Relaxed),
                            "pipelines (LARP_QUAD_PREWARM): quad mask variants queued with their pipeline's creation"
                        );
                    }
                    if preload {
                        preload_done(made);
                    }
                }
                if !HOLD.load(Ordering::Relaxed) {
                    batch_from = FINISHED.load(Ordering::Relaxed);
                    batch_made_from = super::blobs::MADE.load(Ordering::Relaxed);
                    batch_loaded_from = super::blobs::LOADED.load(Ordering::Relaxed);
                    last_log_made = 0;
                    if shown.take().is_some() {
                        crate::overlay::hide_top();
                    }
                    continue;
                }
            } else {
                empty_since = None;
            }
            if hold || of >= SHOWN_FROM {
                if shown != Some((made, of, loading_cache)) {
                    shown = Some((made, of, loading_cache));
                    crate::overlay::show_at_top(progress_panel(made, of, loading_cache));
                }
                if should_log_progress(made, of, last_log_made, last_log_at.elapsed()) {
                    tracing::info!(
                        made,
                        total = of,
                        compiled,
                        loaded,
                        blobs_queued = super::blobs::queued_writes(),
                        "pipelines: progress"
                    );
                    last_log_at = Instant::now();
                    last_log_made = made;
                }
            }
        }
    });
    if let Err(e) = spawned {
        tracing::warn!(error = %e, "pipelines: no thread for their progress, the title is not held at its menu");
        note_hold_ended();
        HOLD.store(false, Ordering::Relaxed);
        HOLD_ENDED.store(true, Ordering::Release);
        let _ = super::manifest::flush();
        start_compute_trickle();
    }
}

/// The progress panel: the count, and a bar under it, the panel widened
/// for a title longer than the English one ([`crate::overlay::Panel::fit`]).
fn progress_panel(made: u64, of: u64, loading_cache: bool) -> crate::overlay::Panel {
    use crate::overlay::{Band, Panel, Row, Span, Tone};
    const COLUMNS: u16 = 40;
    let key = if loading_cache { "overlay.loading_pipelines" } else { "overlay.compiling_pipelines" };
    let title = larp_core::i18n::text(key);
    let count = format!("{made} / {of}");
    let count_w = larp_core::i18n::display_width(&count) as u16;
    let filled = if of == 0 { u16::MAX } else { (made * u64::from(u16::MAX) / of) as u16 };
    Panel {
        columns: COLUMNS,
        rows: vec![
            Row {
                band: Band::Plain,
                spans: vec![
                    Span { column: 0, text: title.into(), tone: Tone::Text },
                    Span { column: COLUMNS.saturating_sub(count_w), text: count, tone: Tone::Value },
                ],
            },
            Row { band: Band::Meter { parts: vec![(filled, [120, 170, 255])], mark: None, thick: 4 }, spans: Vec::new() },
        ],
    }
    .fit(COLUMNS)
}

/// Title pipelines created (with shaders): graphics and mesh, compute.
static CREATED: [AtomicU64; 2] = [const { AtomicU64::new(0) }; 2];

/// Waits for `p` while frame `frame` has budget left ([`WAIT_BUDGET`]).
///
/// The frame's budget is one for all threads together: a thread that
/// waits takes what is left of it and gives back what it did not use.
/// Counted only when a wait had ended, the budget was one per thread: each
/// of the title's five recording threads began its first wait of a frame
/// with nothing counted yet and waited the whole half second, 2.5 s of
/// waiting in every frame in which pipelines were being made (several runs:
/// "2504 ms waiting for pipelines" in each such frame).
fn run_with_frame_budget(
    spent_lock: &Mutex<(u64, Duration)>,
    budget: Duration,
    frame: u64,
    f: impl FnOnce(Duration),
) {
    let left = {
        let mut spent = spent_lock.lock().unwrap_or_else(|e| e.into_inner());
        if spent.0 != frame {
            *spent = (frame, Duration::ZERO);
        }
        let left = budget.saturating_sub(spent.1);
        spent.1 += left;
        left
    };
    if left.is_zero() {
        return;
    }
    let started = Instant::now();
    f(left);
    let whole = started.elapsed();
    BLOCKED_US.fetch_add(whole.as_micros() as u64, Ordering::Relaxed);
    let waited = whole.min(left);
    {
        let mut spent = spent_lock.lock().unwrap_or_else(|e| e.into_inner());
        // A frame that began meanwhile has its own budget.
        if spent.0 == frame {
            spent.1 = spent.1.saturating_sub(left - waited);
        }
    }
    #[cfg(feature = "diagnostics")]
    crate::copystat::add(crate::copystat::C::PipelineWaitUs, whole.as_micros() as u64);
}

fn wait(p: &Pending, frame: u64) {
    let _zone = larp_tracy::zone!("pipeline: wait in the frame's budget");
    // The frame the budget belongs to, and what was waited of it (or is
    // taken by a thread waiting now).
    static SPENT: Mutex<(u64, Duration)> = Mutex::new((u64::MAX, Duration::ZERO));
    run_with_frame_budget(&SPENT, WAIT_BUDGET, frame, |left| {
        // (A graphics pipeline takes a driver well under the budget mostly;
        // one made here can take longer, and the frame's budget is spent then.)
        if !p.computes() && claim(p) {
            make_here(p);
        } else {
            until_made(p, left);
        }
    });
}

/// Waits up to `budget` per title frame (shared across all threads) for a
/// worker to finish `p`, never calling `make_here()` on the title thread.
fn wait_budgeted(p: &Pending, frame: u64, budget: Duration) {
    let _zone = larp_tracy::zone!("pipeline: budgeted worker wait");
    static SPENT: Mutex<(u64, Duration)> = Mutex::new((u64::MAX, Duration::ZERO));
    run_with_frame_budget(&SPENT, budget, frame, |left| {
        until_made(p, left);
    });
}

/// Where a pipeline stands with the makers.
const NOT_QUEUED: u8 = 0;
/// Listed, or created by the title, and asked for by nothing yet.
const QUEUED: u8 = 1;
/// A draw or dispatch asks for it now ([`ready`]): ahead of the queued.
const REQUESTED: u8 = 2;
const MAKING: u8 = 3;
/// Compiled and resident (or permanently failed); `sweep_cold_pipelines` resets
/// evicted entries back to `NOT_QUEUED`.
const MADE: u8 = 4;

/// How far into the graphics lane [`Queue::pop`] looks for a pipeline
/// whose new shaders no other worker is compiling: a material's variants
/// run to more than 64 in the world's load (a model of the queue over its
/// 22,882 pipelines left 441 such starts at 64, 4 at 256).
const GRAPHICS_SCAN: usize = 256;

struct Queue {
    /// Compute pipelines, made ahead of the graphics variants: the slowest
    /// to make start with every worker free, not as the last few. (Each
    /// lane in the order queued: largest shaders first took a quarter
    /// longer, 2,164 s against 1,731 s for the whole set made anew.)
    compute_queued: VecDeque<Arc<Pending>>,
    queued: VecDeque<Arc<Pending>>,
    requested: VecDeque<Arc<Pending>>,
    /// Every shader a popped pipeline had ([`Pending::stage_keys`]): the
    /// first pipeline with one has the driver compile it.
    started: BTreeSet<usize>,
    /// Of those, the ones the first pipeline is still being made with, and
    /// by which worker: until that worker pops again ([`Queue::done`]).
    compiling: Vec<(usize, usize)>,
}

impl Queue {
    const fn new() -> Self {
        Self {
            compute_queued: VecDeque::new(),
            queued: VecDeque::new(),
            requested: VecDeque::new(),
            started: BTreeSet::new(),
            compiling: Vec::new(),
        }
    }

    /// Worker `worker` made what it popped last (or leaves).
    fn done(&mut self, worker: usize) {
        self.compiling.retain(|&(w, _)| w != worker);
    }

    /// Queues a pipeline, or puts a queued one among those asked for.
    /// Returns whether it is new to the queue, or `None` if nothing changed.
    fn push(&mut self, p: &Arc<Pending>, priority: u8) -> Option<bool> {
        let prev = p.queue_state.load(Ordering::Relaxed);
        if prev >= priority {
            return None;
        }
        p.queue_state.store(priority, Ordering::Relaxed);
        if priority == REQUESTED {
            self.requested.push_back(p.clone());
        } else if p.computes() {
            self.compute_queued.push_back(p.clone());
        } else {
            self.queued.push_back(p.clone());
        }
        Some(prev == NOT_QUEUED)
    }

    /// The next pipeline for worker `worker` to make, marked as being made
    /// by it ([`Pending::maker`]) under the queue's lock.
    fn pop(&mut self, worker: usize) -> Option<Arc<Pending>> {
        self.done(worker);
        // A requested entry can have been claimed by a title thread ([`claim`]).
        let requested = std::iter::from_fn(|| self.requested.pop_front())
            .find(|p| p.queue_state.load(Ordering::Relaxed) == REQUESTED);
        // A queued entry can have been asked for since, and claimed.
        let p = requested
            .or_else(|| {
                std::iter::from_fn(|| self.compute_queued.pop_front())
                    .find(|p| p.queue_state.load(Ordering::Relaxed) == QUEUED)
            })
            .or_else(|| self.pop_graphics())?;
        for key in p.stage_keys() {
            if self.started.insert(key) {
                self.compiling.push((worker, key));
            }
        }
        p.queue_state.store(MAKING, Ordering::Relaxed);
        p.maker.store(worker_id(worker), Ordering::Release);
        Some(p)
    }

    /// The first queued graphics pipeline none of whose shaders another
    /// worker is compiling for the first time, within [`GRAPHICS_SCAN`] of
    /// the front; else the front one. The host driver compiles each new
    /// shader at the pipeline it first comes with and reuses it whatever
    /// the partner or state (NVIDIA, cold cache: 5.0 s for a pipeline with
    /// a new mesh and pixel shader, 37 ms with both compiled), and the title
    /// creates a material's variants one after another. Taken in order, 12
    /// workers started 5,943 of the world load's 22,882 pipelines while one
    /// of their shaders was being compiled elsewhere, and the driver compiled
    /// it again: 8,354 s of process time; 7 such starts and 7,164 s (-14 %)
    /// with this (2,000 of them: 1,151-1,177 s against 856-907 s).
    /// Only the order changes, never what is made.
    fn pop_graphics(&mut self) -> Option<Arc<Pending>> {
        // A queued entry can have been asked for since, and claimed.
        while self.queued.front().is_some_and(|p| p.queue_state.load(Ordering::Relaxed) != QUEUED) {
            self.queued.pop_front();
        }
        let compiling = &self.compiling;
        let at = if compiling.is_empty() {
            0
        } else {
            self.queued
                .iter()
                .take(GRAPHICS_SCAN)
                .position(|p| {
                    p.queue_state.load(Ordering::Relaxed) == QUEUED
                        && !p.stage_keys().any(|k| compiling.iter().any(|&(_, c)| c == k))
                })
                .unwrap_or(0)
        };
        self.queued.remove(at)
    }
}
static QUEUE: Mutex<Queue> = Mutex::new(Queue::new());
static AVAILABLE: Condvar = Condvar::new();

/// Queues `p`, or puts it ahead of the queued for a draw that asks. Queue
/// changes and worker claims happen under the same lock.
fn start(p: &Arc<Pending>, priority: u8) {
    // An ask looks under the lock ([`Queue::push`]): a worker may be about
    // to release the pipeline it is making ([`Pending::make`]).
    if priority != REQUESTED && p.queue_state.load(Ordering::Relaxed) >= priority {
        return;
    }
    if !workers() {
        if p.queue_state.swap(MAKING, Ordering::Relaxed) == NOT_QUEUED {
            p.make();
        }
        return;
    }
    let mut queue = QUEUE.lock().unwrap_or_else(|e| e.into_inner());
    if let Some(new) = queue.push(p, priority) {
        if new {
            let waiting = WAITING.fetch_add(1, Ordering::Relaxed) + 1;
            PEAK.fetch_max(waiting, Ordering::Relaxed);
            HOLD_PEAK.fetch_max(waiting, Ordering::Relaxed);
        }
        AVAILABLE.notify_one();
    }
}

fn title_waiting_or_making(here_now: u64, in_wait: u64) -> bool {
    here_now > 0 || in_wait > 0
}

fn next(worker: usize) -> Arc<Pending> {
    let mut queue = QUEUE.lock().unwrap_or_else(|e| e.into_inner());
    loop {
        if !title_waiting_or_making(
            HERE_NOW.load(Ordering::Acquire),
            IN_WAIT.load(Ordering::Acquire),
        ) && let Some(p) = queue.pop(worker)
        {
            return p;
        }
        queue = AVAILABLE.wait(queue).unwrap_or_else(|e| e.into_inner());
    }
}

/// How many workers make pipelines: three quarters of the logical
/// processors, 2 to 24. A worker is busy for the whole of a compile (the
/// driver's compiler runs on the calling thread), and the whole set is
/// made while the title stands at its menu ([`holding_input`]), where it
/// has little to do itself. On a 32-thread PC (16 cores) the
/// driver's compiles run side by side, at a cost each: the 176 compute
/// pipelines over 0.2 s that one run made one or two at a time took 344 s
/// there, 427 s with eight in flight (1.24 times as long each)
/// and 710 s with 24 (an offline warm of that time on an empty cache, our
/// translation on the same threads, 2.06 times): 8 / 1.24 = 6.5 and
/// 24 / 2.06 = 11.7 compiles' worth at once. Offline, 32 threads made the
/// 83,579 listed pipelines anew in 253 s.
///
/// Fewer on a PC with less memory ([`default_workers_for`]), and more
/// while the title is held at its menu ([`hold_workers_for`]): the second
/// count, of which those past the first leave when the hold ends.
/// `LARP_PRELOAD_THREADS` (or `LARP_PRELOAD_CPU`) sets one count for both:
/// `low`, `medium`, `high`, `max` or a number.
fn worker_count() -> (usize, usize) {
    let logical = std::thread::available_parallelism().map_or(4, |n| n.get());
    let ram_gib = total_ram_gib();
    let default = default_workers_for(logical, ram_gib);
    let env_val = std::env::var("LARP_PRELOAD_THREADS")
        .or_else(|_| std::env::var("LARP_PRELOAD_CPU"))
        .ok();
    let asked = match env_val.as_deref().map(|s| s.trim().to_ascii_lowercase()).as_deref() {
        Some("low") => Some((logical / 4).max(1)),
        Some("medium" | "med") => Some((logical / 2).max(2)),
        Some("high") => Some((logical * 3 / 4).clamp(2, 24)),
        Some("max" | "full") => Some(logical.clamp(2, 32)),
        Some(n) => n.parse::<usize>().ok().map(|v| v.clamp(1, 32)),
        None => None,
    };
    let (workers, while_held) = match asked {
        Some(n) => (n, n),
        None => (default, hold_workers_for(logical, ram_gib)),
    };
    tracing::info!(workers, while_held, logical, ram_gib = ?ram_gib, "host pipeline workers: started");
    (workers, while_held)
}

/// Installed physical RAM in GiB (rounded down), or `None` if unavailable.
fn total_ram_gib() -> Option<u64> {
    use windows_sys::Win32::System::SystemInformation::{GlobalMemoryStatusEx, MEMORYSTATUSEX};
    let mut mem = MEMORYSTATUSEX {
        dwLength: size_of::<MEMORYSTATUSEX>() as u32,
        ..unsafe { std::mem::zeroed() }
    };
    // SAFETY: `dwLength` is initialized to the struct's exact size.
    if unsafe { GlobalMemoryStatusEx(&mut mem) } != 0 && mem.ullTotalPhys > 0 {
        Some(mem.ullTotalPhys >> 30)
    } else {
        None
    }
}

/// Default pipeline compiler worker count: scaled to CPU threads AND capped by
/// physical RAM so concurrent D3D12 driver compiles (~400–600 MB working set each)
/// do not exhaust system memory or thrash the pagefile on 16–32 GiB PCs.
///
/// Measured on 12 threads with 32 GiB, the whole set made anew (83,961
/// pipelines, the driver's own cache empty): 8 workers 2,104 s and 9.9 GB
/// private at most, 9 workers 1,854 s and 9.5 GB, 12 workers 1,723 s and
/// 11.5 GB with 13 GB of the PC's memory still free.
fn default_workers_for(logical: usize, ram_gib: Option<u64>) -> usize {
    let cpu_target = (logical * 3 / 4).clamp(2, 24);
    cpu_target.min(memory_cap(ram_gib)).max(2)
}

/// The most workers a PC's memory lets compile at once.
fn memory_cap(ram_gib: Option<u64>) -> usize {
    // (A PC sold with n GiB reports a little under it: 31 for 32.)
    match ram_gib {
        Some(gb) if gb <= 16 => 4,
        Some(gb) if gb <= 24 => 6,
        Some(gb) if gb <= 32 => 12,
        Some(gb) if gb <= 64 => 16,
        Some(_) => 24,
        None => 8,
    }
}

/// How many workers make pipelines while the title is held at its menu
/// ([`holding_input`]): one for each logical processor, up to 24 and to what
/// the memory lets ([`memory_cap`]). The title draws its menu and nothing
/// else then, and the workers stay below its threads' priority.
fn hold_workers_for(logical: usize, ram_gib: Option<u64>) -> usize {
    logical.clamp(2, 24).min(memory_cap(ram_gib)).max(default_workers_for(logical, ram_gib))
}

/// Whether worker `index` leaves: one of those only the hold has
/// ([`hold_workers_for`]), once the hold is over.
fn leaves(index: usize, steady: usize, holding: bool) -> bool {
    index >= steady && !holding
}

/// The pipeline workers' stack size, if not the default (2 MiB).
///
/// The host driver compiles on these threads: under Wine, vkd3d-proton's
/// DXIL to SPIR-V translation recurses deep enough to pass 2 MiB on some of
/// the title's programs (taken from the Darner fork, `0a7cc751e`).
/// `LARP_WORKER_STACK_MB=<n>` sets it (`0`: the default); unset, 64 MiB
/// under Wine, the default elsewhere. Reserved, not committed: it costs
/// address space, not memory.
fn worker_stack() -> Option<usize> {
    let mb = std::env::var("LARP_WORKER_STACK_MB").ok().and_then(|v| v.trim().parse::<usize>().ok());
    match mb {
        Some(0) => None,
        Some(mb) => Some(mb.min(1024) << 20),
        None => crate::host::on_wine().then_some(64 << 20),
    }
}

/// Starts the workers ([`worker_count`]) on first use.
fn workers() -> bool {
    static RUNNING: OnceLock<bool> = OnceLock::new();
    *RUNNING.get_or_init(|| {
        let mut running = false;
        let (steady, while_held) = worker_count();
        let gameplay_steady = larp_core::cpu::ecore_count().unwrap_or(steady).min(steady);
        for i in 0..while_held {
            let mut builder = std::thread::Builder::new().name(format!("larp-pipelines-{i}"));
            if let Some(stack) = worker_stack() {
                builder = builder.stack_size(stack);
            }
            let spawned = builder.spawn(move || {
                    register_worker(i);
                    // Its lock and mark ([`PRIORITY_LOCKS`], [`BOOSTED`]); a
                    // worker past them has its own, which no waiter raises by.
                    let spare = (Mutex::new(()), AtomicU8::new(BOOST_NONE));
                    let (lock, mark) = match (PRIORITY_LOCKS.get(i), BOOSTED.get(i)) {
                        (Some(lock), Some(mark)) => (lock, mark),
                        _ => (&spare.0, &spare.1),
                    };
                    let mut raised: Option<bool> = None;
                    let mut pinned_bg = false;
                    loop {
                        let hold_ended = HOLD_ENDED.load(Ordering::Acquire);
                        if hold_ended && leaves(i, gameplay_steady, false) {
                            QUEUE.lock().unwrap_or_else(|e| e.into_inner()).done(i);
                            WORKERS.fetch_sub(1, Ordering::Relaxed);
                            return;
                        }
                        let asked = Instant::now();
                        let p = next(i);
                        let hold_ended = HOLD_ENDED.load(Ordering::Acquire);
                        // Stay unpinned at NORMAL priority across all CPUs until
                        // `HOLD_ENDED` flips true in `progress()`, then shrink to
                        // E-core count and pin surviving gameplay workers to E-cores.
                        if hold_ended && !pinned_bg {
                            larp_core::cpu::pin_background_thread("pso");
                            pinned_bg = true;
                        }
                        // A draw asked for it before this worker took it: a
                        // title thread may be waiting for it since it was
                        // queued, and found no maker to raise then
                        // ([`until_made`] raises at each wake, and the next
                        // wake may be this pipeline made). Raised from the
                        // start, and set back after it ([`after_made`]).
                        if boost_on_pop(lock, mark, &p, || set_own_thread_priority(true)) {
                            BOOSTS.fetch_add(1, Ordering::Relaxed);
                        }
                        // Below the title's own threads (loading, recording),
                        // but not while it is held at its menu, where it has
                        // little to do ([`raise_in_hold`]); not over a raise
                        // a waiter made meanwhile ([`set_own_priority`]).
                        let want = raised_now(holding_input(), raise_in_hold());
                        raised = set_own_priority(lock, mark, raised, want, |normal| {
                            set_own_thread_priority(normal);
                        });
                        let began = Instant::now();
                        BUSY.fetch_add(1, Ordering::Relaxed);
                        {
                            // Cleared however `make` ends: no stale maker
                            // for a waiter to raise.
                            let _making = Making::new(&p.maker, worker_id(i));
                            p.make();
                        }
                        BUSY.fetch_sub(1, Ordering::Relaxed);
                        // Raised by a waiter: only the worker sets itself
                        // back, at its next pipeline ([`after_made`]). If a
                        // waiter urgently un-pinned us to P+E cores, re-pin to
                        // E-cores immediately once the urgent compile completes.
                        let prev_boost = after_made_level(lock, mark);
                        if prev_boost >= BOOST_RAISED {
                            raised = None;
                            if prev_boost == BOOST_URGENT {
                                if pinned_bg {
                                    larp_core::cpu::pin_background_thread_normal("pso");
                                }
                                set_own_thread_priority(raised_now(holding_input(), raise_in_hold()));
                            }
                        }
                        let ns = |d: Duration| u64::try_from(d.as_nanos()).unwrap_or(u64::MAX);
                        WORKER_NS[0].fetch_add(ns(began - asked), Ordering::Relaxed);
                        WORKER_NS[1].fetch_add(ns(began.elapsed()), Ordering::Relaxed);
                        finished();
                    }
                });
            if let Err(e) = spawned {
                tracing::warn!(error = %e, "host pipeline workers: one not started");
            } else {
                WORKERS.fetch_add(1, Ordering::Relaxed);
                running = true;
            }
        }
        running
    })
}

/// Whether the workers run at normal priority while the title is held at
/// its menu ([`holding_input`]), and below normal only from then on.
/// `LARP_PIPELINE_HOLD_PRIORITY=normal|below`.
fn raise_in_hold() -> bool {
    static RAISE: OnceLock<bool> = OnceLock::new();
    *RAISE.get_or_init(|| parse_raise_in_hold(std::env::var("LARP_PIPELINE_HOLD_PRIORITY").ok().as_deref()))
}

fn parse_raise_in_hold(value: Option<&str>) -> bool {
    match value.map(|v| v.trim().to_ascii_lowercase()).as_deref() {
        Some("normal" | "1") => true,
        Some("below" | "below_normal" | "0") => false,
        _ => RAISE_IN_HOLD_DEFAULT,
    }
}

const RAISE_IN_HOLD_DEFAULT: bool = true;

/// Whether a worker runs at normal priority for the pipeline it makes next.
fn raised_now(holding: bool, raise_in_hold: bool) -> bool {
    holding && raise_in_hold
}

/// Workers a waiting thread can raise ([`boost_maker`]); slot `BOOSTABLE - 1`
/// is reserved for the background `larp-compute-trickle` worker.
const BOOSTABLE: usize = 64;
const TRICKLE_WORKER_IDX: usize = BOOSTABLE - 1;

/// Each worker's thread, duplicated with `THREAD_SET_INFORMATION | THREAD_QUERY_INFORMATION`
/// so a blocked title thread can temporarily raise priority AND un-pin affinity
/// from E-cores to all cores (`SetThreadAffinityMask`). Never closed.
static WORKER_HANDLES: [AtomicUsize; BOOSTABLE] = [const { AtomicUsize::new(0) }; BOOSTABLE];

/// Boost state per worker in [`BOOSTED`]: unboosted, provisionally checking
/// ownership under [`PRIORITY_LOCKS`], raised to normal priority (`BOOST_RAISED`),
/// or urgently un-pinned to P+E cores at `THREAD_PRIORITY_ABOVE_NORMAL`
/// (`BOOST_URGENT`) when a title thread blocks in `wait_for()`.
const BOOST_NONE: u8 = 0;
const BOOST_CHECKING: u8 = 1;
const BOOST_RAISED: u8 = 2;
const BOOST_URGENT: u8 = 3;

/// Workers raised to normal priority by a thread waiting for the pipeline
/// they make ([`boost_maker`]), until they set themselves back
/// ([`after_made`]). Set and cleared only under the worker's lock
/// ([`PRIORITY_LOCKS`]); read without it only to skip taking it.
static BOOSTED: [AtomicU8; BOOSTABLE] = [const { AtomicU8::new(BOOST_NONE) }; BOOSTABLE];

/// Taken around each change of worker `i`'s priority and of its mark in
/// [`BOOSTED`], by the worker and by the threads that raise it: every
/// priority call on one worker is ordered by it, so a worker never sets
/// itself back over a raise it has not seen, and a raise never lands after
/// the worker is done with the pipeline it was for. Not taken by a worker
/// whose priority stays as it knows it, nor by a waiter that finds it marked.
static PRIORITY_LOCKS: [Mutex<()>; BOOSTABLE] = [const { Mutex::new(()) }; BOOSTABLE];

/// Worker `i`'s id in [`Pending::maker`]: its index plus one.
fn worker_id(i: usize) -> u32 {
    u32::try_from(i + 1).unwrap_or(u32::MAX)
}

/// Sets the calling worker's own priority: normal, or below normal.
/// Whether it was set.
fn set_own_thread_priority(normal: bool) -> bool {
    use windows_sys::Win32::System::Threading::{
        GetCurrentThread, SetThreadPriority, THREAD_PRIORITY_BELOW_NORMAL, THREAD_PRIORITY_NORMAL,
    };
    let priority = if normal { THREAD_PRIORITY_NORMAL } else { THREAD_PRIORITY_BELOW_NORMAL };
    // SAFETY: a plain call on our own thread's pseudo handle.
    unsafe { SetThreadPriority(GetCurrentThread(), priority) != 0 }
}

/// Keeps worker `i`'s thread handle for [`boost_maker`] / [`boost_maker_urgent`]
/// (on the worker's own thread). Uses `THREAD_SET_INFORMATION | THREAD_QUERY_INFORMATION`
/// so urgent boosts can call both `SetThreadPriority` and `SetThreadAffinityMask`.
fn register_worker(i: usize) {
    use windows_sys::Win32::Foundation::{DuplicateHandle, HANDLE};
    use windows_sys::Win32::System::Threading::{
        GetCurrentProcess, GetCurrentThread, THREAD_QUERY_INFORMATION, THREAD_SET_INFORMATION,
    };
    let Some(slot) = WORKER_HANDLES.get(i) else { return };
    let mut handle: HANDLE = std::ptr::null_mut();
    // SAFETY: duplicates this thread's pseudo handle into a real one, for
    // this process, with no options.
    let duplicated = unsafe {
        DuplicateHandle(
            GetCurrentProcess(),
            GetCurrentThread(),
            GetCurrentProcess(),
            &mut handle,
            THREAD_SET_INFORMATION | THREAD_QUERY_INFORMATION,
            0,
            0,
        )
    } != 0;
    if duplicated {
        slot.store(handle as usize, Ordering::Release);
    } else {
        tracing::debug!(worker = i, "host pipeline workers: no handle to raise one by, waits on it are not boosted");
    }
}

/// Restores `larp-compute-trickle` back to E-core affinity, `EcoQoS`, and
/// `THREAD_PRIORITY_LOWEST` while idling/sleeping between compiles.
fn restore_trickle_worker_state() {
    larp_core::cpu::pin_background_thread_eco("compute-trickle");
    // SAFETY: lowers only our own trickle worker thread.
    unsafe {
        use windows_sys::Win32::System::Threading::{
            GetCurrentThread, SetThreadPriority, THREAD_PRIORITY_LOWEST,
        };
        let _ = SetThreadPriority(GetCurrentThread(), THREAD_PRIORITY_LOWEST);
    }
}

/// Raises `larp-compute-trickle` to `THREAD_PRIORITY_BELOW_NORMAL (-1)` and
/// clears `EcoQoS` around `CreateComputePipelineState` so it cannot suffer
/// lock inversion inside `nvwgf2umx.dll`.
fn set_trickle_compile_priority() {
    larp_core::cpu::set_thread_high_qos();
    // SAFETY: adjusts only our own trickle worker thread.
    unsafe {
        use windows_sys::Win32::System::Threading::{
            GetCurrentThread, SetThreadPriority, THREAD_PRIORITY_BELOW_NORMAL,
        };
        let _ = SetThreadPriority(GetCurrentThread(), THREAD_PRIORITY_BELOW_NORMAL);
    }
}

/// Combined P-core + E-core affinity mask on hybrid CPUs (`None` on non-hybrid CPUs).
#[inline]
fn all_cores_mask() -> Option<usize> {
    let p = larp_core::cpu::pcore_mask()?;
    let e = larp_core::cpu::ecore_mask()?;
    let all = p | e;
    (all != 0).then_some(all)
}

/// The worker a thread waiting for a pipeline raises: the one making it
/// (`maker`, its index plus one, [`Pending::maker`]), unless it is made or
/// past [`BOOSTABLE`].
fn boost_target(maker: u32, made: bool) -> Option<usize> {
    let i = usize::try_from(maker).ok()?.checked_sub(1)?;
    (!made && i < BOOSTABLE).then_some(i)
}

/// Raises a worker (`raise`) and marks it raised (`mark`), under its lock
/// (`lock`), if it is not marked yet and still makes the pipeline the raise
/// is for (`still_making`): whether it raised it. A `raise` that fails
/// (false) leaves it unmarked. Once at most, never retried: the worker
/// clears the mark and sets itself back only under the same lock
/// ([`after_made`], [`set_own_priority`]), so no raise lands unmarked after
/// it set itself back, and none outlasts the pipeline it was for.
///
/// `BOOST_CHECKING` is stored before `still_making` looks, as the worker
/// gives the pipeline up ([`Making`]) before it looks at the mark
/// ([`after_made`]), all sequentially consistent: either the worker sees
/// `!= BOOST_NONE` and waits for the lock to clear it, or `still_making`
/// sees the pipeline given up and the mark returns to `BOOST_NONE` with no
/// raise. Because the lock-free fast path only skips on `BOOST_RAISED`, a
/// stale waiter checking an already-finished pipeline never causes a
/// concurrent live waiter or `boost_on_pop` to skip raising.
fn raise_marked_to(
    lock: &Mutex<()>,
    mark: &AtomicU8,
    level: u8,
    still_making: impl FnOnce() -> bool,
    raise: impl FnOnce() -> bool,
) -> bool {
    if mark.load(Ordering::Acquire) >= level {
        return false;
    }
    let _held = lock.lock().unwrap_or_else(|e| e.into_inner());
    let prev = mark.load(Ordering::Relaxed);
    if prev >= level {
        return false;
    }
    if prev == BOOST_NONE {
        mark.store(BOOST_CHECKING, Ordering::SeqCst);
    }
    if still_making() && raise() {
        mark.store(level, Ordering::SeqCst);
        return true;
    }
    mark.store(prev, Ordering::SeqCst);
    false
}

fn raise_marked(
    lock: &Mutex<()>,
    mark: &AtomicU8,
    still_making: impl FnOnce() -> bool,
    raise: impl FnOnce() -> bool,
) -> bool {
    raise_marked_to(lock, mark, BOOST_RAISED, still_making, raise)
}

/// Clears `mark` after a worker finishes a pipeline and returns the previous
/// boost level (`BOOST_NONE`, `BOOST_RAISED`, or `BOOST_URGENT`). Lock-free
/// when `mark == BOOST_NONE`.
fn after_made_level(lock: &Mutex<()>, mark: &AtomicU8) -> u8 {
    if mark.load(Ordering::SeqCst) == BOOST_NONE {
        return BOOST_NONE;
    }
    let _held = lock.lock().unwrap_or_else(|e| e.into_inner());
    mark.swap(BOOST_NONE, Ordering::SeqCst)
}

/// A worker's priority as it knows it (`raised`, [`raised_now`]) after a
/// pipeline: forgotten if a waiter raised it meanwhile (`mark`), so the
/// worker sets it again before its next pipeline. Waiters only raise; only
/// the worker lowers itself. Its lock (`lock`) is taken only when
/// `mark != BOOST_NONE`.
#[cfg_attr(not(test), allow(dead_code))]
fn after_made(lock: &Mutex<()>, mark: &AtomicU8, raised: Option<bool>) -> Option<bool> {
    if after_made_level(lock, mark) >= BOOST_RAISED { None } else { raised }
}

/// Sets a worker's own priority (`set`, normal if true) to `want` for its
/// next pipeline, unless it has it already as it knows it (`raised`), or a
/// waiter raised it (`mark`): raised, it stays so until [`after_made`].
/// The priority it knows then. Under its lock (`lock`) only to change it,
/// so no waiter's raise falls between the look at the mark and the change.
fn set_own_priority(
    lock: &Mutex<()>,
    mark: &AtomicU8,
    raised: Option<bool>,
    want: bool,
    set: impl FnOnce(bool),
) -> Option<bool> {
    if raised == Some(want) {
        return raised;
    }
    let _held = lock.lock().unwrap_or_else(|e| e.into_inner());
    if mark.load(Ordering::Relaxed) >= BOOST_RAISED {
        return raised;
    }
    set(want);
    Some(want)
}

/// Raises a worker that just took `p` ([`Queue::pop`]) itself (`raise`), if
/// a draw asked for `p` before ([`ready`] marks the ask before it queues it,
/// under the queue's lock): whether it did ([`raise_marked`]). A thread that
/// waits for `p` and looks at its maker later ([`boost_maker`]) finds it
/// marked and leaves it.
fn boost_on_pop(lock: &Mutex<()>, mark: &AtomicU8, p: &Pending, raise: impl FnOnce() -> bool) -> bool {
    p.asked.load(Ordering::Relaxed) != u64::MAX && raise_marked(lock, mark, || true, raise)
}

/// Raises the worker making `p` to `level` (`raise`, given its index), through
/// its lock and mark in `locks` and `marks` ([`raise_marked_to`]): whether it did.
fn boost_maker_level_in(
    p: &Pending,
    locks: &[Mutex<()>],
    marks: &[AtomicU8],
    level: u8,
    raise: impl FnOnce(usize) -> bool,
) -> bool {
    let target = || boost_target(p.maker.load(Ordering::SeqCst), p.is_made());
    let Some(i) = target() else { return false };
    let (Some(lock), Some(mark)) = (locks.get(i), marks.get(i)) else { return false };
    raise_marked_to(lock, mark, level, || target() == Some(i), || raise(i))
}

/// Raises the worker making `p` (`raise`, given its index), through its
/// lock and mark in `locks` and `marks` ([`raise_marked`]): whether it did.
/// Its maker is looked at again under the lock, so a worker that finished
/// `p` or gave it up to another meanwhile is left as it is.
fn boost_maker_in(p: &Pending, locks: &[Mutex<()>], marks: &[AtomicU8], raise: impl FnOnce(usize) -> bool) -> bool {
    boost_maker_level_in(p, locks, marks, BOOST_RAISED, raise)
}

/// Raises the worker making `p` to normal priority, for a thread that waits
/// for it: a below-normal worker is otherwise preempted by the title's own
/// threads while the title's render thread waits on it (priority
/// inversion). Once per worker until it sets itself back ([`after_made`]);
/// never one that is done with `p` ([`boost_maker_in`]).
fn boost_maker(p: &Pending) {
    let raised = boost_maker_in(p, &PRIORITY_LOCKS, &BOOSTED, |i| {
        let handle = WORKER_HANDLES[i].load(Ordering::Acquire);
        // SAFETY: a handle of ours with the right to set the priority, never closed.
        handle != 0
            && unsafe {
                use windows_sys::Win32::System::Threading::{SetThreadPriority, THREAD_PRIORITY_NORMAL};
                SetThreadPriority(handle as windows_sys::Win32::Foundation::HANDLE, THREAD_PRIORITY_NORMAL) != 0
            }
    });
    if raised {
        BOOSTS.fetch_add(1, Ordering::Relaxed);
    }
}

/// Urgently boosts the worker (or `larp-compute-trickle`) making `p` when a
/// title thread is synchronously blocked in [`wait_for`]: temporarily un-pins
/// its affinity from E-cores to all cores (`pcore_mask | ecore_mask`) AND
/// raises priority to `THREAD_PRIORITY_ABOVE_NORMAL`. Restored in the worker's
/// post-make cleanup via `after_made_level`.
fn boost_maker_urgent(p: &Pending) {
    let raised = boost_maker_level_in(p, &PRIORITY_LOCKS, &BOOSTED, BOOST_URGENT, |i| {
        let handle = WORKER_HANDLES[i].load(Ordering::Acquire);
        if handle == 0 {
            return false;
        }
        let h = handle as windows_sys::Win32::Foundation::HANDLE;
        // SAFETY: handle duplicated with `THREAD_SET_INFORMATION | THREAD_QUERY_INFORMATION`, never closed.
        unsafe {
            use windows_sys::Win32::System::Threading::{
                SetThreadAffinityMask, SetThreadPriority, THREAD_PRIORITY_ABOVE_NORMAL,
            };
            let _ = larp_core::cpu::set_thread_high_qos_handle(h.cast());
            if let Some(mask) = all_cores_mask() {
                let _ = SetThreadAffinityMask(h, mask);
            }
            SetThreadPriority(h, THREAD_PRIORITY_ABOVE_NORMAL) != 0
        }
    });
    if raised {
        BOOSTS.fetch_add(1, Ordering::Relaxed);
    }
}

/// Workers raised by a waiting thread ([`boost_maker`]), since the start.
static BOOSTS: AtomicU64 = AtomicU64::new(0);

/// Gives up a pipeline's maker (`slot`, [`Pending::maker`]) when the worker
/// whose id it holds (`id`, [`worker_id`]) is done with it, however
/// [`Pending::make`] ends. Left to another worker that took it since: one
/// released unasked ([`Pending::release_if_unasked`]) can be asked for,
/// queued and taken again before the worker that released it gets here.
struct Making<'a> {
    slot: &'a AtomicU32,
    id: u32,
}

impl<'a> Making<'a> {
    fn new(slot: &'a AtomicU32, id: u32) -> Self {
        Self { slot, id }
    }
}

impl Drop for Making<'_> {
    fn drop(&mut self) {
        // Sequentially consistent, before the worker looks at its mark
        // ([`raise_marked`]).
        let _ = self.slot.compare_exchange(self.id, 0, Ordering::SeqCst, Ordering::SeqCst);
    }
}

/// The workers' time since the start, in ns: waiting for a pipeline to
/// make, and making them (of which the translations' and the host's are
/// `TRANSLATION_NS` and the blobs' counts). Read by [`say_drained`].
static WORKER_NS: [AtomicU64; 2] = [const { AtomicU64::new(0) }; 2];

/// The most pipelines waiting at once since the workers last ran out.
static PEAK: AtomicU64 = AtomicU64::new(0);

/// The most pipelines waiting at once since the start: never reset, unlike
/// [`PEAK`] ([`say_drained`]); said when the hold ends ([`progress`]).
static HOLD_PEAK: AtomicU64 = AtomicU64::new(0);

/// The workers ran out of work: the "host pipelines: all made" line, after
/// a batch of 10 or more.
fn say_drained() {
    use super::blobs::{LOADED, MADE};
    if PEAK.swap(0, Ordering::Relaxed) >= 10 {
        let (from_blob, compiled) = super::blobs::in_play_counts();
        tracing::debug!(
            made = MADE.load(Ordering::Relaxed),
            loaded = LOADED.load(Ordering::Relaxed),
            made_by_title_threads = MADE_HERE.load(Ordering::Relaxed),
            created_in_play = from_blob.n + compiled.n,
            created_in_play_from_blob = from_blob.n,
            from_blob_driver_ms = format_args!("{:.1}", from_blob.total_ms),
            from_blob_longest_ms = format_args!("{:.1}", from_blob.longest_ms),
            created_in_play_compiled = compiled.n,
            compiled_driver_ms = format_args!("{:.1}", compiled.total_ms),
            compiled_longest_ms = format_args!("{:.1}", compiled.longest_ms),
            blocked_ms_total = format_args!("{:.3}", blocked_ms()),
            kept_for_draws = KEPT_FOR_DRAWS.load(Ordering::Relaxed),
            kept_compute = KEPT_COMPUTE.load(Ordering::Relaxed),
            released_unasked = RELEASED.load(Ordering::Relaxed),
            not_made_blob_on_disk = super::blobs::PASSED_OVER.load(Ordering::Relaxed),
            lasting_waits_kept = KEPT[0].load(Ordering::Relaxed),
            lasting_waits_lost = KEPT[1].load(Ordering::Relaxed),
            lasting_wait_ms = KEPT_MS.load(Ordering::Relaxed),
            created_graphics = CREATED[0].load(Ordering::Relaxed),
            created_compute = CREATED[1].load(Ordering::Relaxed),
            short_wait_episodes = SHORT[0].load(Ordering::Relaxed),
            short_wait_episode_ms = SHORT[1].load(Ordering::Relaxed),
            watchdog_feeds = FEEDS.load(Ordering::Relaxed),
            resident_gb = format_args!("{:.1}", crate::host::private_resident() as f64 / 1e9),
            workers_waiting_s = WORKER_NS[0].load(Ordering::Relaxed) / 1_000_000_000,
            workers_making_s = WORKER_NS[1].load(Ordering::Relaxed) / 1_000_000_000,
            translating_s = super::TRANSLATION_NS[0].load(Ordering::Relaxed) / 1_000_000_000,
            waiting_for_translations_s =
                super::TRANSLATION_NS[1].load(Ordering::Relaxed) / 1_000_000_000,
            "host pipelines: all made"
        );
    }
}

/// Breakable-glass alpha prepass pixel shader that crashes AMD's `amdxc64`
/// shader compiler on RX 9060 XT / 9070 XT (RDNA 3/4). Skipped automatically
/// on AMD GPUs unless `LARP_AMD_GLASS_PREPASS=1`.
const AMD_GLASS_PREPASS: &str = "cad3ecfdcdcf2a7d";

/// Parses `LARP_LEAVE_OUT` hashes (with an optional `0x` prefix) and invalid entries.
fn parse_leave_out(value: Option<&str>) -> (Vec<String>, Vec<String>) {
    let mut hashes = Vec::new();
    let mut invalid = Vec::new();
    for raw in value.unwrap_or_default().split(',') {
        let token = raw.trim();
        if token.is_empty() {
            continue;
        }
        let hash = token
            .strip_prefix("0x")
            .or_else(|| token.strip_prefix("0X"))
            .unwrap_or(token)
            .to_ascii_lowercase();
        if hash.len() == 16 && hash.bytes().all(|b| b.is_ascii_hexdigit()) {
            if !hashes.contains(&hash) {
                hashes.push(hash);
            }
        } else {
            invalid.push(token.to_owned());
        }
    }
    (hashes, invalid)
}

/// Shader hashes whose pipelines are skipped via `LARP_LEAVE_OUT=<hash>[,...]`.
fn leave_out() -> &'static [String] {
    static HASHES: OnceLock<Vec<String>> = OnceLock::new();
    HASHES.get_or_init(|| {
        let value = std::env::var("LARP_LEAVE_OUT").ok();
        let (hashes, invalid) = parse_leave_out(value.as_deref());
        if !invalid.is_empty() {
            tracing::warn!(
                invalid = ?invalid,
                valid = hashes.len(),
                "LARP_LEAVE_OUT ignored invalid shader hash entries"
            );
        }
        hashes
    })
}

fn amd_glass_left_out(shaders: &[Arc<Shader>]) -> bool {
    static KEEP: OnceLock<bool> = OnceLock::new();
    if *KEEP.get_or_init(|| std::env::var_os("LARP_AMD_GLASS_PREPASS").is_some_and(|v| v == "1")) {
        return false;
    }
    static IS_AMD: OnceLock<bool> = OnceLock::new();
    let is_amd = *IS_AMD.get_or_init(|| crate::host::host().is_some_and(|h| h.is_amd()));
    is_amd && shaders.iter().any(|s| s.hash.eq_ignore_ascii_case(AMD_GLASS_PREPASS))
}

fn left_out(shaders: &[Arc<Shader>]) -> Option<&'static str> {
    if !leave_out().is_empty() && shaders.iter().any(|s| leave_out().contains(&s.hash)) {
        return Some("named in LARP_LEAVE_OUT");
    }
    if amd_glass_left_out(shaders) {
        return Some("AMD amdxc64 breakable-glass prepass crash workaround (LARP_AMD_GLASS_PREPASS=1 keeps it)");
    }
    None
}

/// `LARP_PRELOAD=1` (off unless set): the run only makes the pipelines the
/// list of earlier runs names, then leaves before any input, once the
/// list and the blobs are on disk; the next start finds them all and its
/// hold at the menu is short. `LARP_PRELOAD_FLUSH_S` (default 120): how long
/// it waits at most for the blob writer before leaving.
fn preload_done(made: u64) {
    super::blobs::save_created();
    // The blobs are written by their own thread: until it has none left.
    let limit = Duration::from_secs(flush_limit_s(std::env::var("LARP_PRELOAD_FLUSH_S").ok().as_deref()));
    let began = Instant::now();
    while !flushed(super::blobs::queued_writes(), began.elapsed(), limit) {
        std::thread::sleep(Duration::from_millis(100));
    }
    let not_written = super::blobs::queued_writes();
    tracing::info!(made, blobs_not_written = not_written, "pipelines: preload done, leaving");
    std::process::exit(0);
}

const PRELOAD_FLUSH_S: u64 = 120;

/// Whether `LARP_PRELOAD`'s value asks for a preload run, which leaves
/// before any input: only `1` (or `on`, `true`, `yes`), case and
/// surrounding whitespace ignored. Anything else, empty and `0 ` (cmd
/// keeps the space in `set LARP_PRELOAD=0 && ...`) among them, is a
/// normal run.
fn preload_asked(value: Option<&str>) -> bool {
    value.is_some_and(|v| matches!(v.trim().to_ascii_lowercase().as_str(), "1" | "on" | "true" | "yes"))
}

/// `LARP_PRELOAD_FLUSH_S`'s value in seconds, [`PRELOAD_FLUSH_S`] when unset or not a number.
fn flush_limit_s(value: Option<&str>) -> u64 {
    value.and_then(|s| s.trim().parse().ok()).unwrap_or(PRELOAD_FLUSH_S)
}

/// Whether a preload run leaves: the blob writer has none queued (and had
/// a moment to be handed the last), or `limit` has passed. With a fixed
/// wait of 10 s a run of 12 workers left 5,722 of 74,632 blobs unwritten.
fn flushed(queued: u64, waited: Duration, limit: Duration) -> bool {
    waited >= limit || (queued == 0 && waited >= Duration::from_secs(1).min(limit))
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn starter_prewarm_preserves_learned_keys_and_ignores_invalid_lines() {
        let learned = "00000000000000000000000000000000";
        let starter = "0123456789abcdef0123456789abcdef";
        let mut keys = FxHashSet::default();
        keys.insert(learned.to_owned());
        merge_starter_pipelines(&mut keys, &format!("# catalog\n{learned}\n {starter}\r\ntruncated\n"));
        assert_eq!(keys.len(), 2);
        assert!(keys.contains(learned));
        assert!(keys.contains(starter));
    }

    #[test]
    fn the_world_load_marks_at_most_its_cap_and_none_when_commit_is_low() {
        assert!(world_load_may_mark(0, false));
        assert!(world_load_may_mark(WORLD_LOAD_MAX - 1, false));
        assert!(!world_load_may_mark(WORLD_LOAD_MAX, false));
        assert!(!world_load_may_mark(0, true));
    }

    #[test]
    fn a_warmed_pipeline_is_queued_again_only_for_the_world_load() {
        assert!(!queue_skips_warmed(false, false));
        assert!(!queue_skips_warmed(false, true));
        assert!(queue_skips_warmed(true, false));
        assert!(!queue_skips_warmed(true, true));
    }

    #[test]
    fn world_load_window_needs_the_detour_and_closes() {
        let ended = 10_000;
        // Open: detour placed, hold over, phases not built, within the window.
        assert!(in_world_load(true, false, false, ended, ended + 5_000));
        // No detour (no hook for this build, or not placed): never opens.
        assert!(!in_world_load(false, false, false, ended, ended + 5_000));
        // Still at the menu's hold, or the hold never ended.
        assert!(!in_world_load(true, true, false, ended, ended + 5_000));
        assert!(!in_world_load(true, false, false, 0, 5_000));
        // The render phases are built: closed.
        assert!(!in_world_load(true, false, true, ended, ended + 5_000));
        // Past the time limit: closed.
        assert!(in_world_load(true, false, false, ended, ended + WORLD_LOAD_WINDOW_MS - 1));
        assert!(!in_world_load(true, false, false, ended, ended + WORLD_LOAD_WINDOW_MS));
    }

    #[test]
    fn keep_world_load_is_off_unless_one() {
        assert!(!parse_keep_world_load(None));
        assert!(parse_keep_world_load(Some("1")));
        assert!(parse_keep_world_load(Some(" 1 ")));
        assert!(!parse_keep_world_load(Some("")));
        assert!(!parse_keep_world_load(Some("junk")));
        assert!(!parse_keep_world_load(Some("0")));
        assert!(!parse_keep_world_load(Some(" 0 ")));
    }

    #[test]
    fn commit_headroom_saturates_at_zero() {
        let commit = SystemCommit { used: 60 << 30, limit: 64 << 30 };
        assert_eq!(commit.headroom(), 4 << 30);
        let over_limit = SystemCommit { used: 65 << 30, ..commit };
        assert_eq!(over_limit.headroom(), 0);
    }

    #[test]
    fn only_disk_warmed_unasked_pipelines_become_eligible_for_recreation() {
        let base = Arc::new(Pending::new(Vec::new(), None));
        let quad = Pending::quad_of(&base);
        for pipeline in [&*base, &quad] {
            pipeline.queue_state.store(MAKING, Ordering::Relaxed);
            assert!(!pipeline.release_if_unasked(true));
            assert!(!pipeline.warmed.load(Ordering::Relaxed));
            assert_eq!(pipeline.queue_state.load(Ordering::Relaxed), MAKING);

            pipeline.asked.store(0, Ordering::Relaxed);
            assert!(!pipeline.release_if_unasked(false));
            assert_eq!(pipeline.queue_state.load(Ordering::Relaxed), MAKING);

            pipeline.asked.store(u64::MAX, Ordering::Relaxed);
            assert!(pipeline.release_if_unasked(false));
            assert!(pipeline.warmed.load(Ordering::Relaxed));
            assert_eq!(pipeline.queue_state.load(Ordering::Relaxed), NOT_QUEUED);
        }
    }

    #[test]
    fn preload_runs_only_when_asked_for() {
        assert!(!preload_asked(None));
        // `set LARP_PRELOAD=0 && larp ...` in cmd keeps the space before `&&`.
        for off in ["0", "0 ", " 0", "", " ", "off", "OFF", "false", "no"] {
            assert!(!preload_asked(Some(off)), "{off:?}");
        }
        for on in ["1", " 1 ", "on", "True", "yes"] {
            assert!(preload_asked(Some(on)), "{on:?}");
        }
    }

    #[test]
    fn flush_limit_reads_a_padded_number() {
        assert_eq!(flush_limit_s(None), PRELOAD_FLUSH_S);
        assert_eq!(flush_limit_s(Some("30")), 30);
        assert_eq!(flush_limit_s(Some("30 ")), 30);
        assert_eq!(flush_limit_s(Some("soon")), PRELOAD_FLUSH_S);
    }

    #[test]
    fn parse_wait_budget_handles_opt_in_values() {
        assert_eq!(parse_wait_budget(None), None);
        assert_eq!(parse_wait_budget(Some("")), None);
        assert_eq!(parse_wait_budget(Some("0")), None);
        assert_eq!(parse_wait_budget(Some(" 0 ")), None);
        assert_eq!(parse_wait_budget(Some("-5")), None);
        assert_eq!(parse_wait_budget(Some("invalid")), None);
        assert_eq!(parse_wait_budget(Some("8")), Some(Duration::from_millis(8)));
        assert_eq!(parse_wait_budget(Some(" 12 ")), Some(Duration::from_millis(12)));
    }

    #[test]
    fn parse_quad_prewarm_is_on_only_for_one() {
        assert!(!parse_quad_prewarm(None));
        assert!(!parse_quad_prewarm(Some("")));
        assert!(!parse_quad_prewarm(Some("0")));
        assert!(!parse_quad_prewarm(Some("true")));
        assert!(!parse_quad_prewarm(Some("11")));
        assert!(parse_quad_prewarm(Some("1")));
        assert!(parse_quad_prewarm(Some(" 1 ")));
    }

    #[test]
    fn default_workers_are_capped_by_memory_and_never_exceed_the_processors_share() {
        // 12 threads: 9 by the processors, 8 with 32 GiB (reported as 31).
        assert_eq!(default_workers_for(12, Some(31)), 9);
        assert_eq!(default_workers_for(12, Some(32)), 9);
        assert_eq!(default_workers_for(24, Some(31)), 12);
        assert_eq!(default_workers_for(12, Some(15)), 4);
        assert_eq!(default_workers_for(12, Some(23)), 6);
        assert_eq!(default_workers_for(12, Some(63)), 9);
        assert_eq!(default_workers_for(12, None), 8);
        // A large PC keeps what it had without the cap.
        assert_eq!(default_workers_for(32, Some(63)), 16);
        assert_eq!(default_workers_for(32, Some(127)), 24);
        assert_eq!(default_workers_for(64, Some(255)), 24);
        // Never fewer than 2, and memory never raises the count.
        assert_eq!(default_workers_for(1, Some(7)), 2);
        assert_eq!(default_workers_for(4, Some(127)), 3);
    }

    fn pending(stage: &'static str, name: &str) -> Arc<Pending> {
        let shader = Arc::new(Shader {
            stage,
            hash: name.to_owned(),
            container: Default::default(),
            translated: OnceLock::new(),
            quad: OnceLock::new(),
        });
        Arc::new(Pending::new(vec![shader], None))
    }

    fn drained(queue: &mut Queue) -> Vec<String> {
        std::iter::from_fn(|| queue.pop(0)).map(|p| p.shaders[0].hash.clone()).collect()
    }

    #[test]
    fn queue_makes_asked_first_then_compute_then_graphics() {
        let mut queue = Queue::new();
        let [v1, c1, v2, c2] =
            [pending("vertex", "v1"), pending("compute", "c1"), pending("vertex", "v2"), pending("compute", "c2")];
        for p in [&v1, &c1, &v2, &c2] {
            assert_eq!(queue.push(p, QUEUED), Some(true));
        }
        // Queued again changes nothing; asked for, it goes ahead of all.
        assert_eq!(queue.push(&v1, QUEUED), None);
        assert_eq!(queue.push(&v2, REQUESTED), Some(false));
        assert_eq!(drained(&mut queue), ["v2", "c1", "c2", "v1"]);
        assert_eq!(v1.queue_state.load(Ordering::Relaxed), MAKING);
    }

    fn shader(stage: &'static str, name: &str) -> Arc<Shader> {
        Arc::new(Shader {
            stage,
            hash: name.to_owned(),
            container: Default::default(),
            translated: OnceLock::new(),
            quad: OnceLock::new(),
        })
    }

    /// What worker `worker` pops, by its shaders' names.
    fn took(queue: &mut Queue, worker: usize) -> String {
        let p = queue.pop(worker).expect("a pipeline queued");
        p.shaders.iter().map(|s| s.hash.as_str()).collect::<Vec<_>>().join("+")
    }

    #[test]
    fn graphics_lane_passes_over_a_shader_another_worker_compiles_first() {
        let [m1, m2, m3, m4] = ["m1", "m2", "m3", "m4"].map(|n| shader("mesh", n));
        let [pa, pb, pc, pd, pe, pf, pg] = ["pa", "pb", "pc", "pd", "pe", "pf", "pg"].map(|n| shader("pixel", n));
        let of = |m: &Arc<Shader>, p: &Arc<Shader>| Arc::new(Pending::new(vec![m.clone(), p.clone()], None));
        let mut queue = Queue::new();
        let [a1, a2, b1, c1] = [of(&m1, &pa), of(&m1, &pb), of(&m2, &pc), of(&m3, &pd)];
        for p in [&a1, &a2, &b1, &c1] {
            queue.push(p, QUEUED);
        }
        assert_eq!(took(&mut queue, 0), "m1+pa");
        // m1 is being compiled by worker 0: a2 waits, not compiled twice.
        assert_eq!(took(&mut queue, 1), "m2+pc");
        // One asked for by a draw goes first all the same.
        let asked = of(&m1, &pe);
        queue.push(&asked, REQUESTED);
        assert_eq!(took(&mut queue, 2), "m1+pe");
        // Worker 0 made a1: m1 is compiled, a2 is next again, in order.
        assert_eq!(took(&mut queue, 0), "m1+pb");
        assert_eq!(took(&mut queue, 1), "m3+pd");
        // With none to pass to, the front one is made anyway.
        let [e1, e2] = [of(&m4, &pf), of(&m4, &pg)];
        queue.push(&e1, QUEUED);
        queue.push(&e2, QUEUED);
        assert_eq!(took(&mut queue, 0), "m4+pf");
        assert_eq!(took(&mut queue, 1), "m4+pg");
        assert!(queue.pop(2).is_none());
        // A quad mask variant shares its base's mesh program, not its pixel one.
        let quad = Pending::quad_of(&a1);
        let [base, variant] = [a1.stage_keys().collect::<Vec<_>>(), quad.stage_keys().collect::<Vec<_>>()];
        assert_eq!(base[0], variant[0]);
        assert_ne!(base[1], variant[1]);
    }

    #[test]
    fn queue_passes_over_one_a_title_thread_claimed() {
        let mut queue = Queue::new();
        let [a, b] = [pending("compute", "a"), pending("compute", "b")];
        queue.push(&a, QUEUED);
        queue.push(&b, QUEUED);
        a.queue_state.store(MAKING, Ordering::Relaxed);
        assert_eq!(drained(&mut queue), ["b"]);
    }

    #[test]
    fn hold_priority_switch_parses() {
        assert!(parse_raise_in_hold(Some("normal")));
        assert!(parse_raise_in_hold(Some(" 1 ")));
        assert!(!parse_raise_in_hold(Some("Below")));
        assert!(!parse_raise_in_hold(Some(" 0 ")));
        // Wave 3 fork default keeps workers at NORMAL priority during the
        // startup hold (`RAISE_IN_HOLD_DEFAULT = true`), dropping to below
        // normal once the hold ends (`below`/`0` still opts out). Literals,
        // not `RAISE_IN_HOLD_DEFAULT`, so accidental flips fail the test.
        assert!(parse_raise_in_hold(None));
        assert!(parse_raise_in_hold(Some("")));
        assert!(parse_raise_in_hold(Some("other")));
        assert!(raised_now(true, parse_raise_in_hold(None)));
        assert!(!raised_now(false, parse_raise_in_hold(None)));
    }

    #[test]
    fn the_hold_has_a_worker_for_each_processor_within_the_memory_and_the_extra_leave_after() {
        assert_eq!(hold_workers_for(12, Some(31)), 12);
        assert_eq!(hold_workers_for(12, Some(15)), 4);
        assert_eq!(hold_workers_for(12, Some(23)), 6);
        assert_eq!(hold_workers_for(16, Some(31)), 12);
        assert_eq!(hold_workers_for(32, Some(63)), 16);
        assert_eq!(hold_workers_for(64, Some(255)), 24);
        assert_eq!(hold_workers_for(1, None), 2);
        for (logical, ram) in [(1, None), (4, Some(7)), (12, Some(31)), (32, Some(127)), (128, Some(15))] {
            assert!(hold_workers_for(logical, ram) >= default_workers_for(logical, ram), "{logical} {ram:?}");
        }
        // Workers 0..9 stay; 9..12 leave once the hold is over, not before.
        assert!(!leaves(8, 9, false));
        assert!(!leaves(9, 9, true));
        assert!(leaves(9, 9, false));
        assert!(leaves(11, 9, false));
    }

    #[test]
    fn a_preload_run_leaves_when_the_writer_has_none_queued_or_at_its_limit() {
        let s = Duration::from_secs;
        assert!(!flushed(5, s(0), s(120)));
        assert!(!flushed(5, s(119), s(120)));
        assert!(flushed(5, s(120), s(120)));
        // Not in its first second: the last blobs may not be queued yet.
        assert!(!flushed(0, Duration::from_millis(500), s(120)));
        assert!(flushed(0, s(1), s(120)));
        assert!(flushed(0, s(0), s(0)));
    }

    #[test]
    fn a_wait_is_said_only_when_long_and_in_play() {
        assert!(long_in_play(LONG_WAIT, false));
        assert!(long_in_play(Duration::from_secs(5), false));
        assert!(!long_in_play(LONG_WAIT - Duration::from_millis(1), false));
        assert!(!long_in_play(Duration::from_secs(5), true));
    }

    #[test]
    fn workers_are_raised_only_while_the_title_is_held_and_only_if_asked() {
        assert!(raised_now(true, true));
        assert!(!raised_now(false, true));
        assert!(!raised_now(true, false));
        assert!(!raised_now(false, false));
    }

    #[test]
    fn drawn_pipeline_residency_defaults_on_with_opt_out_and_commit_guard() {
        assert!(parse_keep_drawn_pipelines(None));
        assert!(parse_keep_drawn_pipelines(Some("")));
        assert!(parse_keep_drawn_pipelines(Some("1")));
        assert!(parse_keep_drawn_pipelines(Some("on")));
        assert!(!parse_keep_drawn_pipelines(Some("0")));
        assert!(!parse_keep_drawn_pipelines(Some("off")));
        assert!(!parse_keep_drawn_pipelines(Some("FALSE")));
        assert!(!parse_keep_drawn_pipelines(Some(" no ")));

        assert!(drawn_commit_headroom_low(DRAWN_LOW_COMMIT_HEADROOM_BYTES - 1));
        assert!(!drawn_commit_headroom_low(DRAWN_LOW_COMMIT_HEADROOM_BYTES));
        assert!(!drawn_commit_headroom_low(16 << 30));
    }

    #[test]
    fn prewarm_cold_policy_parses_smart_compute_and_all() {
        assert_eq!(parse_prewarm_cold_policy(None), PrewarmColdPolicy::Smart);
        assert_eq!(parse_prewarm_cold_policy(Some("")), PrewarmColdPolicy::Smart);
        assert_eq!(parse_prewarm_cold_policy(Some("smart")), PrewarmColdPolicy::Smart);
        assert_eq!(parse_prewarm_cold_policy(Some("0")), PrewarmColdPolicy::Smart);
        assert_eq!(parse_prewarm_cold_policy(Some("compute")), PrewarmColdPolicy::Compute);
        assert_eq!(parse_prewarm_cold_policy(Some(" CS ")), PrewarmColdPolicy::Compute);
        assert_eq!(parse_prewarm_cold_policy(Some("all")), PrewarmColdPolicy::All);
        assert_eq!(parse_prewarm_cold_policy(Some(" FULL ")), PrewarmColdPolicy::All);
        assert_eq!(parse_prewarm_cold_policy(Some("1")), PrewarmColdPolicy::All);
        assert_eq!(parse_prewarm_cold_policy(Some("True")), PrewarmColdPolicy::All);

        // `All` prewarms every pipeline; `Compute` prewarms lasting compute even when cache is warm;
        // `Smart` prewarms cold lasting compute ONLY when warmed_count < 500 (clean install fallback).
        let check = |policy, world, gfx, lasting, drawn, blob, warmed| {
            should_prewarm_with(policy, world, gfx, lasting, || drawn, || blob, || warmed)
        };
        assert!(check(PrewarmColdPolicy::All, false, true, false, false, false, 10_000));
        assert!(!check(PrewarmColdPolicy::Compute, false, true, false, false, false, 10_000));
        assert!(check(PrewarmColdPolicy::Compute, false, false, true, false, false, 10_000));
        assert!(check(PrewarmColdPolicy::Smart, false, false, true, false, false, 0));
        assert!(check(PrewarmColdPolicy::Smart, false, false, true, false, false, 499));
        assert!(!check(PrewarmColdPolicy::Smart, false, false, true, false, false, 500));
        assert!(check(PrewarmColdPolicy::Smart, false, false, true, true, false, 5_000));
        assert!(check(PrewarmColdPolicy::Smart, false, false, true, false, true, 5_000));
        assert!(check(PrewarmColdPolicy::Smart, false, true, true, false, false, 5_000));

        // Background trickle is disabled for `All`, `Compute`, or `LARP_PRELOAD=1`.
        assert!(trickle_compute_allowed(PrewarmColdPolicy::Smart, false, None));
        assert!(!trickle_compute_allowed(PrewarmColdPolicy::Smart, false, Some("0")));
        assert!(!trickle_compute_allowed(PrewarmColdPolicy::Smart, true, None));
        assert!(!trickle_compute_allowed(PrewarmColdPolicy::Compute, false, None));
        assert!(!trickle_compute_allowed(PrewarmColdPolicy::All, false, None));
    }

    #[test]
    fn hold_empty_timeout_extends_only_on_cold_start_before_batch_one() {
        // Clean install (`listed_count == 0`) with tiny initial menu PSO (`made < 500`):
        assert_eq!(hold_empty_timeout(0, 0, true, false), HOLD_EMPTY_COLD_START);
        assert_eq!(hold_empty_timeout(0, 1, true, false), HOLD_EMPTY_COLD_START);
        assert_eq!(hold_empty_timeout(0, 499, true, false), HOLD_EMPTY_COLD_START);
        // `LARP_PRELOAD=1` on a clean install gets 30 s regardless of cold_mode flag.
        assert_eq!(hold_empty_timeout(0, 1, false, true), HOLD_EMPTY_PRELOAD_COLD_START);
        assert_eq!(hold_empty_timeout(0, 1, true, true), HOLD_EMPTY_PRELOAD_COLD_START);
        // Once Batch 1 arrives (`made >= 500`), fast 3 s hold resumes even on clean install.
        assert_eq!(hold_empty_timeout(0, 500, true, false), HOLD_EMPTY);
        assert_eq!(hold_empty_timeout(0, 60_619, true, true), HOLD_EMPTY);
        // Warm cache (`listed_count > 0`) always uses normal 3 s hold.
        assert_eq!(hold_empty_timeout(1, 0, true, true), HOLD_EMPTY);
        assert_eq!(hold_empty_timeout(80_000, 1, true, false), HOLD_EMPTY);
        // Neither cold_mode nor preload on empty list keeps normal 3 s hold.
        assert_eq!(hold_empty_timeout(0, 1, false, false), HOLD_EMPTY);
    }

    #[test]
    fn progress_log_throttles_by_time_and_step() {
        assert!(!should_log_progress(0, 0, 0, Duration::from_secs(5)));
        assert!(!should_log_progress(10, 100, 10, Duration::from_secs(5)));
        assert!(!should_log_progress(100, 1000, 0, Duration::from_millis(500)));
        assert!(should_log_progress(100, 1000, 0, Duration::from_secs(1)));
        assert!(should_log_progress(500, 1000, 0, Duration::from_millis(10)));
        assert!(!should_log_progress(999, 1000, 500, Duration::from_millis(500)));
        assert!(should_log_progress(1000, 1000, 500, Duration::from_millis(10)));
    }

    #[test]
    fn trickle_compute_defaults_on_and_honors_disable() {
        assert!(parse_trickle_compute(None));
        assert!(parse_trickle_compute(Some("")));
        assert!(parse_trickle_compute(Some("1")));
        assert!(parse_trickle_compute(Some("on")));
        assert!(!parse_trickle_compute(Some("0")));
        assert!(!parse_trickle_compute(Some("off")));
        assert!(!parse_trickle_compute(Some("FALSE")));
        assert!(!parse_trickle_compute(Some(" no ")));
    }

    #[test]
    fn quad_mask_variants_skip_wait_budget_while_normal_pipelines_keep_dropped_once_guard() {
        let b = Some(Duration::from_millis(8));
        // With LARP_QUAD_VARIANT_WAIT=1, an unset budget keeps the default path.
        for lasting in [false, true] {
            for is_quad in [false, true] {
                for dropped_once in [false, true] {
                    assert_eq!(budgeted_wait(lasting, is_quad, dropped_once, None, true), BudgetedWait::DefaultPath);
                }
            }
        }
        // Lasting pipelines keep the default wait path.
        assert_eq!(budgeted_wait(true, false, false, b, true), BudgetedWait::DefaultPath);
        assert_eq!(budgeted_wait(true, true, false, b, true), BudgetedWait::DefaultPath);
        // Non-lasting quad_mask variants skip spending wait budget (base fallback).
        assert_eq!(budgeted_wait(false, true, false, b, true), BudgetedWait::SkipQuadVariant);
        assert_eq!(budgeted_wait(false, true, true, b, true), BudgetedWait::SkipQuadVariant);
        // Normal non-lasting pipelines spend budget once, then fall back to DefaultPath.
        assert_eq!(
            budgeted_wait(false, false, false, b, true),
            BudgetedWait::Wait(Duration::from_millis(8))
        );
        assert_eq!(budgeted_wait(false, false, true, b, true), BudgetedWait::DefaultPath);
    }

    #[test]
    fn quad_mask_variants_stay_resident_only_while_commit_headroom_holds() {
        assert!(keeps_quad_variant(true, false));
        // Low Windows commit headroom pauses their retention, as the drawn pipelines'.
        assert!(!keeps_quad_variant(true, true));
        assert!(!keeps_quad_variant(false, false));
        assert!(!keeps_quad_variant(false, true));
    }

    #[test]
    fn quad_mask_variants_are_not_waited_for_by_default() {
        let b = Some(Duration::from_millis(8));
        for budget in [None, b] {
            for dropped_once in [false, true] {
                assert_eq!(budgeted_wait(false, true, dropped_once, budget, false), BudgetedWait::SkipQuadVariant);
                // A lasting variant (a bake target) keeps the default wait.
                assert_eq!(budgeted_wait(true, true, dropped_once, budget, false), BudgetedWait::DefaultPath);
            }
        }
        // Other pipelines are unchanged by it.
        assert_eq!(budgeted_wait(false, false, false, None, false), BudgetedWait::DefaultPath);
        assert_eq!(budgeted_wait(true, false, false, None, false), BudgetedWait::DefaultPath);
        assert_eq!(
            budgeted_wait(false, false, false, b, false),
            BudgetedWait::Wait(Duration::from_millis(8))
        );
    }

    #[test]
    fn blocked_time_counts_the_whole_wait_past_the_frame_budget() {
        // A title thread making a pipeline itself does not stop at `left`:
        // the counter keeps the compile past the budget, which the clamped
        // value used for the give-back would drop.
        static SPENT: Mutex<(u64, Duration)> = Mutex::new((u64::MAX, Duration::ZERO));
        let before = BLOCKED_US.load(Ordering::Relaxed);
        run_with_frame_budget(&SPENT, Duration::from_millis(2), 42, |left| {
            assert!(left <= Duration::from_millis(2));
            std::thread::sleep(Duration::from_millis(20));
        });
        let added = BLOCKED_US.load(Ordering::Relaxed).saturating_sub(before);
        assert!(added >= 10_000, "only {added} us of a >=20 ms wait counted");
    }

    #[test]
    fn boost_targets_only_a_worker_making_a_pipeline_not_yet_made() {
        // No worker (queued, or a title thread makes it).
        assert_eq!(boost_target(0, false), None);
        assert_eq!(boost_target(1, false), Some(0));
        assert_eq!(boost_target(BOOSTABLE as u32, false), Some(BOOSTABLE - 1));
        // Made already: nothing to wait for.
        assert_eq!(boost_target(3, true), None);
        // Past the handles kept: left at its own priority.
        assert_eq!(boost_target(BOOSTABLE as u32 + 1, false), None);
        assert_eq!(boost_target(u32::MAX, false), None);
    }

    /// One worker's lock and mark ([`PRIORITY_LOCKS`], [`BOOSTED`]).
    fn priority_slot() -> (Mutex<()>, AtomicU8) {
        (Mutex::new(()), AtomicU8::new(BOOST_NONE))
    }

    /// Runs `f` on another thread while `lock` is held here: what it
    /// returned, or `None` if it waited for the lock (5 s).
    fn without_lock<T: Send>(lock: &Mutex<()>, f: impl FnOnce() -> T + Send) -> Option<T> {
        let held = lock.lock().unwrap();
        std::thread::scope(|s| {
            let (sent, got) = std::sync::mpsc::channel();
            s.spawn(move || {
                let _ = sent.send(f());
            });
            let got = got.recv_timeout(Duration::from_secs(5)).ok();
            drop(held);
            got
        })
    }

    #[test]
    fn boost_is_raised_once_and_only_the_worker_sets_itself_back() {
        let (lock, mark) = priority_slot();
        // Not raised, and at the priority it knows: the worker keeps it,
        // without taking its lock.
        assert_eq!(without_lock(&lock, || after_made(&lock, &mark, Some(false))), Some(Some(false)));
        let kept = without_lock(&lock, || set_own_priority(&lock, &mark, Some(false), false, |_| panic!("kept")));
        assert_eq!(kept, Some(Some(false)));
        // The first waiter raises it; later ones find it marked, and leave
        // it without taking the lock.
        let mut raises = 0;
        assert!(raise_marked(&lock, &mark, || true, || {
            raises += 1;
            true
        }));
        assert_eq!(raises, 1);
        let later = without_lock(&lock, || raise_marked(&lock, &mark, || true, || panic!("raised already")));
        assert_eq!(later, Some(false));
        // Raised: the worker does not set itself back over it...
        assert_eq!(set_own_priority(&lock, &mark, None, false, |_| panic!("raised by a waiter")), None);
        // ...until done with the pipeline: forgotten, so set again before
        // the next, and only once.
        assert_eq!(after_made(&lock, &mark, Some(false)), None);
        assert_eq!(mark.load(Ordering::SeqCst), BOOST_NONE);
        assert_eq!(after_made(&lock, &mark, Some(false)), Some(false));
        let mut set = Vec::new();
        assert_eq!(set_own_priority(&lock, &mark, None, false, |normal| set.push(normal)), Some(false));
        assert_eq!(set, [false]);
        // A raise that fails (the thread is gone) leaves it unmarked.
        assert!(!raise_marked(&lock, &mark, || true, || false));
        assert_eq!(mark.load(Ordering::SeqCst), BOOST_NONE);
    }

    /// Each place the worker's finishing can fall around a waiter's raise:
    /// the raise is made at most once (`raise` is `FnOnce`), never retried,
    /// and never left on a worker that no longer knows it is raised.
    #[test]
    fn a_raise_never_retries_or_outlasts_the_pipeline_it_was_for() {
        let id = worker_id(0);
        let still = |maker: &AtomicU32| boost_target(maker.load(Ordering::SeqCst), false) == Some(0);

        // Finished before the waiter took the lock: no raise, no mark.
        let (lock, mark) = priority_slot();
        let maker = AtomicU32::new(id);
        drop(Making::new(&maker, id));
        assert!(!raise_marked(&lock, &mark, || still(&maker), || panic!("no raise for a pipeline given up")));
        assert_eq!(mark.load(Ordering::SeqCst), BOOST_NONE);

        // Finished between the waiter's mark and its look: the worker sees
        // the mark and waits for the lock; the look sees the pipeline given
        // up, so no raise, and the mark is taken back before the worker
        // gets the lock. The worker keeps the priority it knows.
        let (lock, mark) = priority_slot();
        let maker = AtomicU32::new(id);
        let (did, after) = std::thread::scope(|s| {
            let mut worker = None;
            let did = raise_marked(
                &lock,
                &mark,
                || {
                    assert_eq!(mark.load(Ordering::SeqCst), BOOST_CHECKING, "checking before the look");
                    assert!(lock.try_lock().is_err(), "looked at under the lock");
                    drop(Making::new(&maker, id));
                    worker = Some(s.spawn(|| after_made(&lock, &mark, Some(false))));
                    still(&maker)
                },
                || panic!("no raise for a pipeline given up"),
            );
            (did, worker.unwrap().join().unwrap())
        });
        assert_eq!((did, after), (false, Some(false)));
        assert_eq!(mark.load(Ordering::SeqCst), BOOST_NONE);

        // Finished during the raise: the worker waits for the lock, then
        // clears the mark and forgets its priority, so it sets itself back
        // before its next pipeline. Raised once.
        let (lock, mark) = priority_slot();
        let maker = AtomicU32::new(id);
        let mut raises = 0;
        let (did, after) = std::thread::scope(|s| {
            let mut worker = None;
            let did = raise_marked(&lock, &mark, || still(&maker), || {
                raises += 1;
                drop(Making::new(&maker, id));
                worker = Some(s.spawn(|| after_made(&lock, &mark, Some(false))));
                true
            });
            (did, worker.unwrap().join().unwrap())
        });
        assert_eq!((did, after, raises), (true, None, 1));
        assert_eq!(mark.load(Ordering::SeqCst), BOOST_NONE);

        // The worker setting itself below normal for a pipeline while a
        // waiter raises it for that pipeline: whichever takes the lock
        // first, it ends raised and marked.
        for worker_first in [true, false] {
            let (lock, mark) = priority_slot();
            let normal = AtomicBool::new(true);
            let set = |n: bool| normal.store(n, Ordering::SeqCst);
            let raise = || {
                normal.store(true, Ordering::SeqCst);
                true
            };
            let raised = if worker_first {
                let raised = set_own_priority(&lock, &mark, None, false, set);
                assert!(raise_marked(&lock, &mark, || true, raise));
                raised
            } else {
                assert!(raise_marked(&lock, &mark, || true, raise));
                set_own_priority(&lock, &mark, None, false, set)
            };
            assert!(
                normal.load(Ordering::SeqCst) && mark.load(Ordering::SeqCst) == BOOST_RAISED,
                "worker_first={worker_first}"
            );
            // Set back after that pipeline.
            assert_eq!(after_made(&lock, &mark, raised), None);
            assert_eq!(set_own_priority(&lock, &mark, None, false, set), Some(false));
            assert!(!normal.load(Ordering::SeqCst));
        }
    }

    /// A stale waiter provisionally checking a finished pipeline must not make
    /// a concurrent live waiter (or `boost_on_pop`) skip raising the worker for
    /// its new pipeline on the lock-free fast path.
    #[test]
    fn a_stale_waiter_checking_does_not_skip_a_live_waiter() {
        let (lock, mark) = priority_slot();
        let raises = AtomicU64::new(0);
        let (in_check_tx, in_check_rx) = std::sync::mpsc::channel();
        let (live_entered_tx, live_entered_rx) = std::sync::mpsc::channel();
        let (live_done_tx, live_done_rx) = std::sync::mpsc::channel();
        let (release_tx, release_rx) = std::sync::mpsc::channel();
        let (stale_did, live_did) = std::thread::scope(|s| {
            let (lock, mark, raises) = (&lock, &mark, &raises);
            let stale = s.spawn(move || {
                raise_marked(
                    lock,
                    mark,
                    || {
                        in_check_tx.send(()).unwrap();
                        let _ = release_rx.recv_timeout(Duration::from_secs(5));
                        false
                    },
                    || panic!("stale waiter must not raise"),
                )
            });
            in_check_rx.recv_timeout(Duration::from_secs(5)).unwrap();
            assert_eq!(mark.load(Ordering::SeqCst), BOOST_CHECKING);
            let live = s.spawn(move || {
                live_entered_tx.send(()).unwrap();
                let did = raise_marked(
                    lock,
                    mark,
                    || true,
                    || {
                        raises.fetch_add(1, Ordering::SeqCst);
                        true
                    },
                );
                let _ = live_done_tx.send(did);
                did
            });
            live_entered_rx.recv_timeout(Duration::from_secs(5)).unwrap();
            // While `stale` holds `lock` with `mark == BOOST_CHECKING`, `live` must wait on
            // `lock` rather than returning `false` on the lock-free fast path.
            assert_eq!(
                live_done_rx.recv_timeout(Duration::from_millis(30)),
                Err(std::sync::mpsc::RecvTimeoutError::Timeout),
                "live waiter returned early while stale waiter held BOOST_CHECKING"
            );
            release_tx.send(()).unwrap();
            let live_did = live_done_rx.recv_timeout(Duration::from_secs(5)).unwrap();
            assert_eq!(live.join().unwrap(), live_did);
            (stale.join().unwrap(), live_did)
        });
        assert!(!stale_did);
        assert!(live_did, "live waiter must raise once stale waiter rolls back");
        assert_eq!(raises.load(Ordering::SeqCst), 1);
    }

    /// A worker making pipelines one after another against a waiter that
    /// raises it all the time: while it makes one, it is marked or at the
    /// priority it knows (a raise it does not know of would be kept for
    /// good); and once nothing raises it, it is back below normal.
    #[test]
    fn raises_and_set_backs_on_one_worker_never_leave_it_raised() {
        let (lock, mark) = priority_slot();
        let maker = AtomicU32::new(0);
        let normal = AtomicBool::new(false);
        let stop = AtomicBool::new(false);
        let raises = AtomicU64::new(0);
        let started = std::sync::Barrier::new(2);
        let id = worker_id(0);
        let raised = std::thread::scope(|s| {
            let waiter = s.spawn(|| {
                started.wait();
                while !stop.load(Ordering::SeqCst) {
                    let target = || boost_target(maker.load(Ordering::SeqCst), false);
                    if target() == Some(0)
                        && raise_marked(&lock, &mark, || target() == Some(0), || {
                            normal.store(true, Ordering::SeqCst);
                            true
                        })
                    {
                        raises.fetch_add(1, Ordering::Relaxed);
                    }
                }
            });
            started.wait();
            let mut raised = None;
            let deadline = Instant::now() + Duration::from_secs(5);
            let mut iter = 0u32;
            while iter < 20_000 || (raises.load(Ordering::Relaxed) == 0 && Instant::now() < deadline) {
                maker.store(id, Ordering::Release);
                raised = set_own_priority(&lock, &mark, raised, false, |n| normal.store(n, Ordering::SeqCst));
                {
                    let _making = Making::new(&maker, id);
                    if iter >= 20_000 && raises.load(Ordering::Relaxed) == 0 {
                        std::thread::yield_now();
                    }
                    let _held = lock.lock().unwrap();
                    assert!(
                        mark.load(Ordering::SeqCst) == BOOST_RAISED || raised == Some(normal.load(Ordering::SeqCst)),
                        "raised without the worker knowing it"
                    );
                }
                raised = after_made(&lock, &mark, raised);
                iter += 1;
            }
            stop.store(true, Ordering::SeqCst);
            waiter.join().unwrap();
            assert!(raises.load(Ordering::Relaxed) > 0, "the waiter raised it at least once");
            raised
        });
        assert_eq!(mark.load(Ordering::SeqCst), BOOST_NONE, "no mark outlasts the last pipeline");
        set_own_priority(&lock, &mark, raised, false, |n| normal.store(n, Ordering::SeqCst));
        assert!(!normal.load(Ordering::SeqCst), "back below normal");
    }

    /// A waiter that looked at the maker of the pipeline it waits for, but
    /// takes the worker's lock only after that worker finished it or gave
    /// it up to another: it leaves the worker as it is.
    #[test]
    fn a_waiter_leaves_a_worker_that_finished_or_gave_up_its_pipeline() {
        let locks = [const { Mutex::new(()) }; 4];
        let marks = [const { AtomicU8::new(BOOST_NONE) }; 4];
        for switched in [false, true] {
            let p = pending("pixel", "awaited");
            p.maker.store(worker_id(2), Ordering::Release);
            let raised = Mutex::new(Vec::new());
            let did = std::thread::scope(|s| {
                let held = locks[2].lock().unwrap();
                let waiter = s.spawn(|| {
                    boost_maker_in(&p, &locks, &marks, |i| {
                        raised.lock().unwrap().push(i);
                        true
                    })
                });
                // Time for the waiter to look and wait for the lock; one that
                // looks later finds the same and leaves worker 2 as well.
                std::thread::sleep(Duration::from_millis(20));
                if switched {
                    // Released unasked, asked for and taken by worker 3
                    // before worker 2's guard drops.
                    let _making = Making::new(&p.maker, worker_id(2));
                    p.maker.store(worker_id(3), Ordering::Release);
                } else {
                    let _ = p.store_made(None);
                    drop(Making::new(&p.maker, worker_id(2)));
                }
                drop(held);
                waiter.join().unwrap()
            });
            let raised = raised.into_inner().unwrap();
            assert_eq!(marks[2].load(Ordering::SeqCst), BOOST_NONE, "switched={switched}: worker 2 not raised");
            // A waiter that looked after the switch raises worker 3, which makes `p` now.
            assert!(raised.iter().all(|&i| switched && i == 3), "switched={switched}: {raised:?}");
            assert_eq!(did, !raised.is_empty());
            assert_eq!(p.maker.load(Ordering::Acquire), if switched { worker_id(3) } else { 0 });
            marks.iter().for_each(|m| m.store(BOOST_NONE, Ordering::SeqCst));
        }
        // Made before the first look: nothing to raise.
        let p = pending("pixel", "made");
        p.maker.store(worker_id(1), Ordering::Release);
        let _ = p.store_made(None);
        assert!(!boost_maker_in(&p, &locks, &marks, |_| panic!("made already")));
        // Past the slots: never raised.
        let past = pending("pixel", "past the slots");
        past.maker.store(worker_id(9), Ordering::Release);
        assert!(!boost_maker_in(&past, &locks, &marks, |_| panic!("no slot, no raise")));
    }

    #[test]
    fn dropped_once_allows_bounded_drops_while_making_and_urgent_boost_escalates_over_raised() {
        assert!(!should_escalate_dropped_once(true, true, MAKING, 100, 100));
        assert!(!should_escalate_dropped_once(true, true, MAKING, 100, 100 + MAX_MAKING_DROP_FRAMES - 1));
        assert!(should_escalate_dropped_once(true, true, MAKING, 100, 100 + MAX_MAKING_DROP_FRAMES));
        assert!(should_escalate_dropped_once(true, true, QUEUED, 100, 101));
        assert!(!should_escalate_dropped_once(false, true, QUEUED, 100, 500));

        // Urgent boost escalates even if the worker was already boosted to BOOST_RAISED.
        let locks = [const { Mutex::new(()) }; 4];
        let marks = [const { AtomicU8::new(BOOST_NONE) }; 4];
        let p = pending("compute", "urgent_escalation");
        p.maker.store(worker_id(1), Ordering::Release);
        assert!(boost_maker_in(&p, &locks, &marks, |_| true));
        assert_eq!(marks[1].load(Ordering::SeqCst), BOOST_RAISED);
        assert!(boost_maker_level_in(&p, &locks, &marks, BOOST_URGENT, |i| i == 1));
        assert_eq!(marks[1].load(Ordering::SeqCst), BOOST_URGENT);
        assert!(!boost_maker_level_in(&p, &locks, &marks, BOOST_URGENT, |_| panic!("already urgent")));
        assert_eq!(after_made_level(&locks[1], &marks[1]), BOOST_URGENT);
        assert_eq!(marks[1].load(Ordering::SeqCst), BOOST_NONE);
    }

    #[test]
    fn cold_pso_lru_eviction_respects_caps_idle_frames_blobs_and_lasting_bake_shaders() {
        assert_eq!(runtime_pso_caps_for(true), (LRU_GFX_CAP_SMALL_VRAM, LRU_CS_CAP_SMALL_VRAM));
        assert_eq!(runtime_pso_caps_for(false), (LRU_GFX_CAP_LARGE_VRAM, LRU_CS_CAP_LARGE_VRAM));
        assert_eq!(
            runtime_pso_caps_for_pressure(true, true),
            (LRU_GFX_CAP_SMALL_VRAM_CRITICAL, LRU_CS_CAP_SMALL_VRAM_CRITICAL)
        );
        assert_eq!(
            runtime_pso_caps_for_pressure(false, true),
            (LRU_GFX_CAP_LARGE_VRAM, LRU_CS_CAP_LARGE_VRAM)
        );

        let frame = 10_000;
        // (idx, is_compute, is_lasting_gfx, has_blob, last_used_frame)
        let entries = [
            (0, false, false, true, 1_000), // coldest evictable gfx (idle 9000 >= 7200)
            (1, false, true, true, 50),     // lasting gfx bake -> MUST NOT evict (nor query has_blob)
            (2, false, false, false, 80),   // no disk blob -> MUST NOT evict
            (3, false, false, true, 5_000), // warm gfx (idle 5000 < 7200) -> MUST NOT evict (nor query has_blob)
            (4, false, false, true, 2_000), // 2nd coldest evictable gfx (idle 8000 >= 7200)
            (5, true, false, true, 0),      // never-dispatched prewarmed compute (idle >= 1800) -> evictable first!
            (6, true, false, true, 5_000),  // actively-dispatched compute (idle 5000 < 7200) -> MUST NOT evict
            (7, true, false, true, 1_500),  // deeply cold compute (idle 8500 >= 7200) -> evictable after unasked
            (8, true, false, false, 0),     // compute without blob -> MUST NOT evict
        ];
        let mut blob_checks = Vec::new();
        // Excess: 1 gfx (3585 vs 3584), 2 cs (1538 vs 1536) -> picks idx 0 (oldest gfx), then idx 5 (unasked cs) and idx 7 (deeply cold cs).
        let picked = select_cold_evictions(
            frame,
            3_585,
            1_538,
            3_584,
            1_536,
            256,
            entries.iter().map(|&(i, c, l, _, u)| (i, c, l, u)),
            |i| {
                blob_checks.push(i);
                entries[i].3
            },
        );
        assert_eq!(picked, vec![0, 5, 7]);
        // Warm gfx (3), lasting gfx (1), and warm active compute (6) must NEVER invoke has_blob().
        assert!(!blob_checks.contains(&1), "lasting gfx must not query has_blob");
        assert!(!blob_checks.contains(&3), "warm gfx must not query has_blob");
        assert!(!blob_checks.contains(&6), "warm active compute must not query has_blob");

        // Excess: 2 gfx, 0 cs -> picks 0 then 4 in LRU order, and queries zero compute blobs.
        let mut gfx_only_checks = Vec::new();
        let picked_two = select_cold_evictions(
            frame,
            3_586,
            1_536,
            3_584,
            1_536,
            256,
            entries.iter().map(|&(i, c, l, _, u)| (i, c, l, u)),
            |i| {
                gfx_only_checks.push(i);
                entries[i].3
            },
        );
        assert_eq!(picked_two, vec![0, 4]);
        assert!(gfx_only_checks.iter().all(|&i| !entries[i].1));

        // Under cap -> evicts nothing and never invokes has_blob.
        let picked_none = select_cold_evictions(
            frame,
            3_584,
            1_536,
            3_584,
            1_536,
            256,
            entries.iter().map(|&(i, c, l, _, u)| (i, c, l, u)),
            |_| panic!("must not check blobs when under cap"),
        );
        assert!(picked_none.is_empty());
    }

    #[test]
    fn sweep_cold_eviction_rechecks_last_used_under_write_lock_against_same_frame_race() {
        let frame = 10_000u64;

        // Deterministic TOCTOU test: a draw thread holds `slot.read()` while the
        // sweeper waits for `slot.write()`; the draw thread updates `last_used_frame`
        // to `frame` before releasing `slot.read()`. After acquiring `slot.write()`,
        // `take_if_still_cold` must observe the updated `last_used_frame` and skip eviction.
        let slot = Arc::new(RwLock::new(Some("live-pso")));
        let last_used = Arc::new(AtomicU64::new(100));
        let entered_read = Arc::new(std::sync::Barrier::new(2));

        let slot_r = Arc::clone(&slot);
        let last_used_r = Arc::clone(&last_used);
        let barrier_r = Arc::clone(&entered_read);
        let reader = std::thread::spawn(move || {
            let guard = slot_r.read().unwrap();
            assert_eq!(*guard, Some("live-pso"));
            barrier_r.wait();
            // Give the sweeper a chance to block on `slot.write()` before updating last_used.
            std::thread::sleep(Duration::from_millis(10));
            last_used_r.store(frame, Ordering::Release);
            drop(guard);
        });

        entered_read.wait();
        let evicted = take_if_still_cold(&slot, &last_used, frame, false, |s| s.take());
        reader.join().unwrap();
        assert_eq!(evicted, None, "PSO drawn on the same frame must not be evicted");
        assert_eq!(*slot.read().unwrap(), Some("live-pso"));

        // Never-used prewarmed PSO (`last_used == 0`) uses shorter `LRU_EVICT_UNASKED_IDLE_FRAMES` (1,800).
        let unasked_slot = RwLock::new(Some("unasked-gfx"));
        let unasked_last = AtomicU64::new(0);
        assert_eq!(
            take_if_still_cold(&unasked_slot, &unasked_last, LRU_EVICT_UNASKED_IDLE_FRAMES - 1, false, |s| s.take()),
            None
        );
        assert_eq!(
            take_if_still_cold(&unasked_slot, &unasked_last, LRU_EVICT_UNASKED_IDLE_FRAMES, false, |s| s.take()),
            Some("unasked-gfx")
        );

        // Compute boundary: actively dispatched compute (< 7200 idle) is preserved,
        // while a truly cold compute (>= 7200 idle) or cold gfx (>= 7200 idle) is evicted.
        let cs_slot = RwLock::new(Some("live-cs"));
        let cs_last = AtomicU64::new(frame - (LRU_EVICT_CS_ACTIVE_IDLE_FRAMES - 1));
        assert_eq!(take_if_still_cold(&cs_slot, &cs_last, frame, true, |s| s.take()), None);
        assert_eq!(*cs_slot.read().unwrap(), Some("live-cs"));

        cs_last.store(frame - LRU_EVICT_CS_ACTIVE_IDLE_FRAMES, Ordering::Release);
        assert_eq!(
            take_if_still_cold(&cs_slot, &cs_last, frame, true, |s| s.take()),
            Some("live-cs")
        );
        assert_eq!(*cs_slot.read().unwrap(), None);

        // Truly cold gfx at exact idle threshold is evicted.
        let gfx_slot = RwLock::new(Some("cold-gfx"));
        let gfx_last = AtomicU64::new(frame - LRU_EVICT_GFX_IDLE_FRAMES);
        assert_eq!(
            take_if_still_cold(&gfx_slot, &gfx_last, frame, false, |s| s.take()),
            Some("cold-gfx")
        );
        assert_eq!(*gfx_slot.read().unwrap(), None);

        // Monotonicity: a stale thread carrying an older frame number (e.g. after a long wait
        // or across a frame boundary) must never regress `last_used_frame` backwards and expose
        // a hot PSO to eviction.
        let hot_slot = RwLock::new(Some("hot-pso"));
        let hot_last = AtomicU64::new(0);
        mark_last_used(&hot_last, frame);
        mark_last_used(&hot_last, frame - LRU_EVICT_GFX_IDLE_FRAMES - 50);
        assert_eq!(hot_last.load(Ordering::Acquire), frame);
        assert_eq!(take_if_still_cold(&hot_slot, &hot_last, frame, false, |s| s.take()), None);
        assert_eq!(*hot_slot.read().unwrap(), Some("hot-pso"));
    }

    /// A pipeline a draw asked for while it was still queued: a thread that
    /// waited for it from then (`wait_budgeted`, [`until_made`]) found no
    /// maker to raise, and might not wake again before it is made. The
    /// worker that takes it raises itself, once; the waiter then leaves it.
    #[test]
    fn a_worker_raises_itself_for_a_pipeline_asked_for_before_it_took_it() {
        let locks = [const { Mutex::new(()) }; 4];
        let boosted = [const { AtomicU8::new(BOOST_NONE) }; 4];
        let mut queue = Queue::new();
        let [asked, unasked] = [pending("pixel", "asked"), pending("vertex", "unasked")];
        // As `ready` does: the ask is marked, then the pipeline queued.
        asked.asked.store(7, Ordering::Relaxed);
        assert_eq!(queue.push(&unasked, QUEUED), Some(true));
        assert_eq!(queue.push(&asked, REQUESTED), Some(true));
        // A waiter now finds no maker.
        assert_eq!(boost_target(asked.maker.load(Ordering::Acquire), false), None);

        let first = queue.pop(2).unwrap();
        assert!(Arc::ptr_eq(&first, &asked));
        let mut raises = 0;
        assert!(
            boost_on_pop(&locks[2], &boosted[2], &first, || {
                raises += 1;
                true
            }),
            "raised at the pop"
        );
        assert_eq!(raises, 1);
        assert_eq!(boosted[2].load(Ordering::SeqCst), BOOST_RAISED);
        // The waiter's next look finds it raised already, and leaves it.
        assert_eq!(boost_target(first.maker.load(Ordering::Acquire), false), Some(2));
        assert!(!boost_maker_in(&first, &locks, &boosted, |_| panic!("raised already")));
        // Set back after it, as after a waiter's raise.
        assert_eq!(after_made(&locks[2], &boosted[2], Some(false)), None);
        assert_eq!(boosted[2].load(Ordering::SeqCst), BOOST_NONE);

        // One nothing asked for keeps the worker where it is.
        let second = queue.pop(1).unwrap();
        assert!(Arc::ptr_eq(&second, &unasked));
        assert!(!boost_on_pop(&locks[1], &boosted[1], &second, || panic!("not asked for")));
        assert_eq!(boosted[1].load(Ordering::SeqCst), BOOST_NONE);
    }

    /// The warm manifest passes a pipeline over for its blob (`warming`
    /// decided while nothing had asked for it); a draw that asks before it is
    /// released makes the release refuse, and the pipeline is made, not left
    /// unmade for the draw waiting for it.
    #[test]
    fn a_pipeline_the_manifest_passes_over_is_made_if_a_draw_asks_meanwhile() {
        let p = pending("pixel", "warm");
        let warming = p.needs_blob_only(false);
        assert!(warming);
        let skip = super::super::manifest::warm_decision(super::super::manifest::Mode::On, warming, true, true)
            == super::super::manifest::Warm::Skip;
        assert!(skip);
        // A draw asks after the decision ([`ready`]).
        p.asked.store(3, Ordering::Relaxed);
        let made = warm_or_make(
            skip,
            || panic!("passed over undescribed"),
            || p.release_if_unasked(false),
            || Some("host pipeline"),
        );
        assert_eq!(made, Some(Some("host pipeline")));
        assert!(!p.warmed.load(Ordering::Relaxed), "not released");

        // Nothing asked: released, nothing made.
        let q = pending("pixel", "warm unasked");
        let made = warm_or_make(true, || panic!("undescribed"), || q.release_if_unasked(false), || -> Option<&str> {
            panic!("not made")
        });
        assert_eq!(made, None);
        assert!(q.warmed.load(Ordering::Relaxed));
        assert_eq!(q.queue_state.load(Ordering::Relaxed), NOT_QUEUED);

        // Passed over for its blob on disk without the manifest: the same.
        let r = pending("pixel", "on disk");
        let made = warm_or_make(
            false,
            || {
                r.asked.store(4, Ordering::Relaxed);
                (None, true)
            },
            || r.release_if_unasked(false),
            || Some("host pipeline"),
        );
        assert_eq!(made, Some(Some("host pipeline")));
        // Made or refused without being passed over: as described.
        assert_eq!(warm_or_make(false, || (Some(1), false), || panic!("no release"), || panic!("no remake")), Some(Some(1)));
        assert_eq!(warm_or_make(false, || (None::<u8>, false), || panic!("no release"), || panic!("no remake")), Some(None));
    }

    /// A pipeline passed over counts as passed over (and as skipped by the
    /// manifest, if it was) only once released: refused because a draw asked
    /// meanwhile, it is made after all and counted by neither.
    #[test]
    fn a_pipeline_passed_over_is_counted_only_once_released() {
        for (skip, released, expected) in [
            (true, true, (true, true)),
            (false, true, (true, false)),
            (true, false, (false, false)),
            (false, false, (false, false)),
        ] {
            assert_eq!(passed_over_counted(skip, released), expected, "skip={skip} released={released}");
        }
        // Refused, then made: `warm_or_make` returns what it made, so
        // `Pending::make` never reaches the count.
        let p = pending("pixel", "refused then made");
        p.asked.store(1, Ordering::Relaxed);
        assert_eq!(warm_or_make(true, || panic!("undescribed"), || p.release_if_unasked(false), || Some(1)), Some(Some(1)));
    }

    /// One kept resident (the world's load, `LARP_KEEP_WORLD_LOAD`, or any
    /// other reason) is not made only for its blob, so the manifest never
    /// passes it over unless the commit guard clears retention.
    #[test]
    fn a_kept_pipeline_is_never_passed_over_by_the_manifest() {
        use super::super::manifest::{Mode, Warm, warm_decision};
        let p = pending("pixel", "world load");
        p.world.store(true, Ordering::Relaxed);
        let kept = kept_under_commit_guard(p.world.load(Ordering::Relaxed), false);
        assert!(!p.needs_blob_only(kept));
        for mode in [Mode::Off, Mode::On, Mode::Verify] {
            assert_eq!(warm_decision(mode, p.needs_blob_only(kept), true, true), Warm::Normal, "{mode:?}");
        }
        let under_pressure = kept_under_commit_guard(p.world.load(Ordering::Relaxed), true);
        assert!(p.needs_blob_only(under_pressure));
        assert_eq!(warm_decision(Mode::On, p.needs_blob_only(under_pressure), true, true), Warm::Skip);
    }

    #[test]
    fn a_popped_pipeline_names_its_worker_until_it_is_done() {
        let mut queue = Queue::new();
        let [v, c] = [pending("vertex", "v"), pending("compute", "c")];
        for p in [&v, &c] {
            assert_eq!(queue.push(p, QUEUED), Some(true));
        }
        assert_eq!(v.maker.load(Ordering::Acquire), 0);
        let first = queue.pop(3).unwrap();
        assert!(Arc::ptr_eq(&first, &c));
        assert_eq!(c.maker.load(Ordering::Acquire), 4);
        assert_eq!(boost_target(c.maker.load(Ordering::Acquire), false), Some(3));
        {
            let _making = Making::new(&c.maker, worker_id(3));
        }
        assert_eq!(c.maker.load(Ordering::Acquire), 0);
        // Cleared on a panic out of `make` too.
        let second = queue.pop(0).unwrap();
        assert_eq!(second.maker.load(Ordering::Acquire), worker_id(0));
        let unwound = std::panic::catch_unwind(std::panic::AssertUnwindSafe(|| {
            let _making = Making::new(&second.maker, worker_id(0));
            panic!("make failed");
        }));
        assert!(unwound.is_err());
        assert_eq!(v.maker.load(Ordering::Acquire), 0);
    }

    /// A worker that released its pipeline unasked ([`Pending::release_if_unasked`])
    /// can see it asked for, queued and taken by another worker before its
    /// own guard drops: the guard leaves the new worker's id, so a thread
    /// waiting for the pipeline raises the worker that makes it.
    #[test]
    fn a_departing_worker_clears_only_its_own_maker() {
        let mut queue = Queue::new();
        let p = pending("pixel", "released and taken again");
        assert_eq!(queue.push(&p, QUEUED), Some(true));
        let taken = queue.pop(2).unwrap();
        {
            let _making = Making::new(&taken.maker, worker_id(2));
            assert!(taken.release_if_unasked(false));
            taken.asked.store(5, Ordering::Relaxed);
            assert_eq!(queue.push(&taken, REQUESTED), Some(true));
            let again = queue.pop(5).unwrap();
            assert!(Arc::ptr_eq(&again, &taken));
        }
        assert_eq!(taken.maker.load(Ordering::Acquire), worker_id(5), "the successor's id is kept");
        assert_eq!(boost_target(taken.maker.load(Ordering::Acquire), false), Some(5));
        // The successor's own guard clears it.
        drop(Making::new(&taken.maker, worker_id(5)));
        assert_eq!(taken.maker.load(Ordering::Acquire), 0);
    }

    #[test]
    fn compute_background_prewarm_is_blob_only_while_on_demand_dispatch_stays_resident() {
        // Default mode (`keep_graphics = false`): unasked compute PSO is blob-only,
        // writes its blob, and releases ID3D12PipelineState back to NOT_QUEUED + warmed.
        let keep_resident = keep_resident_policy(true, false, false, false, false, false);
        assert!(!keep_resident);
        let unasked = pending("compute", "trickle-cold-compute");
        assert!(unasked.computes());
        assert!(unasked.needs_blob_only(keep_resident));
        unasked.queue_state.store(MAKING, Ordering::Relaxed);
        assert!(unasked.release_if_unasked(keep_resident));
        assert!(unasked.warmed.load(Ordering::Relaxed));
        assert_eq!(unasked.queue_state.load(Ordering::Relaxed), NOT_QUEUED);

        // Once a dispatch asks for that same compute PSO on demand (`asked != u64::MAX`),
        // `claim_direct` claims it and `needs_blob_only`/`release_if_unasked` both keep
        // the live ID3D12PipelineState resident in `self.made`.
        unasked.asked.store(42, Ordering::Relaxed);
        assert!(claim_direct(&unasked));
        // Balance WAITING incremented by claim_direct so global test counters stay clean.
        WAITING.fetch_sub(1, Ordering::Relaxed);
        assert_eq!(unasked.queue_state.load(Ordering::Relaxed), MAKING);
        assert!(!unasked.needs_blob_only(keep_resident));
        assert!(!unasked.release_if_unasked(keep_resident));

        // Mid-compile race: compute PSO started as blob-only (`warming = true`),
        // then a dispatch asked before release -> `release_if_unasked` refuses and
        // `warm_or_make` creates/keeps the live PSO instead of dropping it.
        let raced = pending("compute", "raced-compute");
        assert!(raced.needs_blob_only(keep_resident));
        raced.queue_state.store(MAKING, Ordering::Relaxed);
        let outcome = warm_or_make(
            false,
            || {
                raced.asked.store(99, Ordering::Relaxed);
                (None, true)
            },
            || raced.release_if_unasked(keep_resident),
            || Some("live-compute-pso"),
        );
        assert_eq!(outcome, Some(Some("live-compute-pso")));
        assert!(!raced.warmed.load(Ordering::Relaxed));
        assert_eq!(raced.queue_state.load(Ordering::Relaxed), MAKING);

        // Resident graphics mode (`keep_graphics = true`) still keeps compute resident.
        assert!(keep_resident_policy(true, true, false, false, false, false));
    }

    #[test]
    fn trickle_pacing_respects_active_3d_and_yield_conditions() {
        // Pause between HOLD_ENDED and PHASES_DONE even while outside active 3D.
        assert_eq!(
            trickle_yield_delay(false, false, true, false, 0, 0, false, false, false, false),
            Some(TRICKLE_PAUSE_3D_SLEEP)
        );
        // Pause during 15 s cooldown after entering active 3D even when pause_in_3d is off.
        assert_eq!(
            trickle_yield_delay(false, true, false, true, 0, 0, false, false, false, false),
            Some(TRICKLE_PAUSE_3D_SLEEP)
        );
        assert_eq!(
            trickle_yield_delay(false, false, false, true, 0, 0, false, false, false, false),
            Some(TRICKLE_PAUSE_3D_SLEEP)
        );

        // Hard pause when `LARP_TRICKLE_PAUSE_3D=1` and in active 3D.
        assert_eq!(
            trickle_yield_delay(true, true, false, false, 0, 0, false, false, false, false),
            Some(TRICKLE_PAUSE_3D_SLEEP)
        );
        // Paced active-3D mode (`pause_in_3d = false`): proceeds when phases done, cooldown expired, and idle/cool/low-busy.
        assert_eq!(trickle_yield_delay(false, true, false, false, 0, 0, false, false, false, false), None);
        assert_eq!(trickle_post_compile_delay(false, true), Duration::from_millis(750));
        // Outside active 3D (or when hard-pause is on and outside 3D): sleeps 200 ms post-compile.
        assert_eq!(trickle_post_compile_delay(false, false), Duration::from_millis(200));
        assert_eq!(trickle_post_compile_delay(true, false), Duration::from_millis(200));

        // Yields 250 ms whenever WAITING > 0, IN_WAIT > 0, DRAWN_COMMIT_LOW,
        // VRAM is tight, VRAM is critical, or GPU busy load is high.
        assert_eq!(trickle_yield_delay(false, true, false, false, 1, 0, false, false, false, false), Some(TRICKLE_YIELD_SLEEP));
        assert_eq!(trickle_yield_delay(false, true, false, false, 0, 1, false, false, false, false), Some(TRICKLE_YIELD_SLEEP));
        assert_eq!(trickle_yield_delay(false, true, false, false, 0, 0, true, false, false, false), Some(TRICKLE_YIELD_SLEEP));
        assert_eq!(trickle_yield_delay(false, true, false, false, 0, 0, false, true, false, false), Some(TRICKLE_YIELD_SLEEP));
        assert_eq!(trickle_yield_delay(false, false, false, false, 0, 0, false, true, false, false), Some(TRICKLE_YIELD_SLEEP));
        assert_eq!(trickle_yield_delay(false, true, false, false, 0, 0, false, false, true, false), Some(TRICKLE_YIELD_SLEEP));
        assert_eq!(trickle_yield_delay(false, false, false, false, 0, 0, false, false, true, false), Some(TRICKLE_YIELD_SLEEP));
        assert_eq!(trickle_yield_delay(false, true, false, false, 0, 0, false, false, false, true), Some(TRICKLE_YIELD_SLEEP));
        assert_eq!(trickle_yield_delay(false, false, false, false, 0, 0, false, false, false, true), Some(TRICKLE_YIELD_SLEEP));

        // 15 s cooldown latches on false -> true IN_ACTIVE_3D transition, persists through
        // brief dips until 15 s elapse, expires at +15 s, and re-arms on next entry.
        let t0 = Instant::now();
        let mut prev = false;
        let mut until = None;
        assert!(!update_3d_entry_cooldown(&mut prev, &mut until, false, t0));
        assert!(update_3d_entry_cooldown(&mut prev, &mut until, true, t0 + Duration::from_secs(1)));
        assert!(update_3d_entry_cooldown(&mut prev, &mut until, false, t0 + Duration::from_secs(10)));
        assert!(!update_3d_entry_cooldown(&mut prev, &mut until, false, t0 + Duration::from_secs(16)));
        assert!(update_3d_entry_cooldown(&mut prev, &mut until, true, t0 + Duration::from_secs(20)));
        assert!(!update_3d_entry_cooldown(&mut prev, &mut until, true, t0 + Duration::from_secs(35)));
    }

    #[test]
    fn trickle_commit_guard_uses_two_gib_floor_and_workers_yield_to_stalled_title_threads() {
        assert!(trickle_commit_headroom_low((2 << 30) - 1));
        assert!(!trickle_commit_headroom_low(2 << 30));
        assert!(drawn_commit_headroom_low(3_709 << 20));
        assert!(!trickle_commit_headroom_low(3_709 << 20));

        assert!(!title_waiting_or_making(0, 0));
        assert!(title_waiting_or_making(1, 0));
        assert!(title_waiting_or_making(0, 1));
        assert!(title_waiting_or_making(1, 1));
    }

    #[test]
    fn drawn_compute_prewarm_residency_caps_at_runtime_cs_cap_and_respects_pressure() {
        // < 10 GiB tuned card caps startup prewarm drawn compute PSOs at LRU_CS_CAP_SMALL_VRAM (1,536).
        assert!(compute_prewarm_residency_room(true, false, false, 0));
        assert!(compute_prewarm_residency_room(true, false, false, LRU_CS_CAP_SMALL_VRAM - 1));
        assert!(!compute_prewarm_residency_room(true, false, false, LRU_CS_CAP_SMALL_VRAM));
        assert!(!compute_prewarm_residency_room(true, true, false, 0));
        assert!(!compute_prewarm_residency_room(true, false, true, 0));

        // >= 10 GiB caps at LRU_CS_CAP_LARGE_VRAM (4,096) and still respects commit_low / vram_tight.
        assert!(compute_prewarm_residency_room(false, false, false, LRU_CS_CAP_LARGE_VRAM - 1));
        assert!(!compute_prewarm_residency_room(false, false, false, LRU_CS_CAP_LARGE_VRAM));
        assert!(!compute_prewarm_residency_room(false, true, false, 0));
        assert!(!compute_prewarm_residency_room(false, false, true, 0));

        // Drawn compute (`keep_drawn = true`) stays resident during startup prewarm,
        // while cold unasked compute (`keep_drawn = false`) remains blob-only.
        assert!(keep_resident_policy(true, false, false, true, false, false));
        assert!(!keep_resident_policy(true, false, false, false, false, false));
    }

    #[test]
    fn unasked_prewarm_residency_caps_sub_10gib_tuned_cards_and_keeps_asked_oncelock_intact() {
        let vram_8gb = 7_895u64 << 20;
        let vram_12gb = 12u64 << 30;

        // Platform & VRAM gating: only `< 10 GiB` + `opt_vram_tune` + `!on_wine` applies the cap.
        assert!(is_small_vram_tuned_for(true, false, Some(vram_8gb)));
        assert!(!is_small_vram_tuned_for(false, false, Some(vram_8gb)));
        assert!(!is_small_vram_tuned_for(true, true, Some(vram_8gb)));
        assert!(!is_small_vram_tuned_for(true, false, Some(vram_12gb)));
        assert!(!is_small_vram_tuned_for(true, false, None));

        // On < 10 GiB tuned cards, unasked prewarm (`keep_drawn`, `keep_quad`, `world`) is gated
        // on `!cardmem::is_tight() && kept < keep_lru_limit()`.
        let small = true;
        assert!(prewarm_residency_room(small, false, 4_095, 4_096));
        assert!(!prewarm_residency_room(small, false, 4_096, 4_096));
        assert!(!prewarm_residency_room(small, true, 0, 4_096));
        assert!(!prewarm_residency_room(small, false, 0, 0));

        // Past the cap or when tight, unasked `keep_drawn`, `keep_quad`, and `world` all yield
        // to `release_if_unasked` (blob-only warming) without touching `Pending::made` OnceLock.
        let p = pending("pixel", "unasked-past-cap");
        let room = prewarm_residency_room(small, false, 4_096, 4_096);
        let keep_drawn = room && true;
        let keep_quad = room && keeps_quad_variant(true, false);
        let world = room && kept_under_commit_guard(true, false);
        let keep_lru = keep_lru_room_for(4_096, false, false, 4_096);
        let keep_resident = keep_resident_policy(false, false, keep_quad, keep_drawn, world, keep_lru);
        assert!(!keep_resident);
        assert!(p.needs_blob_only(keep_resident));
        p.queue_state.store(MAKING, Ordering::Relaxed);
        assert!(p.release_if_unasked(keep_resident));
        assert!(p.warmed.load(Ordering::Relaxed));
        assert_eq!(p.queue_state.load(Ordering::Relaxed), NOT_QUEUED);

        // An already-asked gameplay PSO (`asked != u64::MAX`) is never released by `release_if_unasked`
        // even when `prewarm_residency_room` is false (OnceLock contract stays intact).
        let asked = pending("pixel", "active-gameplay");
        asked.queue_state.store(MAKING, Ordering::Relaxed);
        asked.asked.store(123, Ordering::Relaxed);
        assert!(!asked.needs_blob_only(false));
        assert!(!asked.release_if_unasked(false));
        assert!(!asked.warmed.load(Ordering::Relaxed));
        assert_eq!(asked.queue_state.load(Ordering::Relaxed), MAKING);

        // >= 10 GiB or Wine or untuned cards ignore the small-VRAM prewarm cap.
        assert!(prewarm_residency_room(false, true, 100_000, 4_096));
    }

    #[test]
    fn keep_lru_limit_scales_down_on_sub_10gib_tuned_cards_and_pauses_when_vram_tight() {
        let vram_8gb = 7_895u64 << 20;
        let vram_12gb = 12u64 << 30;

        assert_eq!(parse_keep_lru_override(true, None), KeepLruOverride::Disabled);
        assert_eq!(parse_keep_lru_override(false, Some("off")), KeepLruOverride::Disabled);
        assert_eq!(parse_keep_lru_override(false, Some("0")), KeepLruOverride::Disabled);
        assert_eq!(parse_keep_lru_override(false, Some("6000")), KeepLruOverride::Explicit(6000));
        assert_eq!(parse_keep_lru_override(false, None), KeepLruOverride::Auto);
        assert_eq!(parse_keep_lru_override(false, Some("bogus")), KeepLruOverride::Auto);

        // < 10 GiB + opt_vram_tune + !on_wine -> 2,048 default cap.
        assert_eq!(resolve_keep_lru_limit(KeepLruOverride::Auto, true, false, Some(vram_8gb)), 2_048);
        // Wine/Proton, >= 10 GiB, untuned, or unknown adapter VRAM -> 12,288 default cap.
        assert_eq!(resolve_keep_lru_limit(KeepLruOverride::Auto, true, true, Some(vram_8gb)), DEFAULT_KEEP_LRU);
        assert_eq!(resolve_keep_lru_limit(KeepLruOverride::Auto, true, false, Some(vram_12gb)), 12_288);
        assert_eq!(resolve_keep_lru_limit(KeepLruOverride::Auto, false, false, Some(vram_8gb)), 12_288);
        assert_eq!(resolve_keep_lru_limit(KeepLruOverride::Auto, true, false, None), 12_288);
        // Explicit override wins regardless of VRAM size or Wine.
        assert_eq!(resolve_keep_lru_limit(KeepLruOverride::Explicit(8_192), true, false, Some(vram_8gb)), 8_192);
        assert_eq!(resolve_keep_lru_limit(KeepLruOverride::Disabled, true, false, Some(vram_8gb)), 0);

        // Room check respects limit, commit_low, and cardmem::is_tight().
        assert!(keep_lru_room_for(4_096, false, false, 4_095));
        assert!(!keep_lru_room_for(4_096, false, false, 4_096));
        assert!(!keep_lru_room_for(4_096, true, false, 0));
        assert!(!keep_lru_room_for(4_096, false, true, 0));
        assert!(!keep_lru_room_for(0, false, false, 0));
    }
}

#[cfg(test)]
mod leave_out_tests {
    use super::parse_leave_out;

    #[test]
    fn parses_prefixed_and_unprefixed_hashes_case_insensitively() {
        let (hashes, invalid) = parse_leave_out(Some(
            " 0xC10E7D95D8266D2A, 0X43FC2AF1F70920F1, c10e7d95d8266d2a, ",
        ));
        assert_eq!(hashes, [
            "c10e7d95d8266d2a",
            "43fc2af1f70920f1",
        ]);
        assert!(invalid.is_empty());
    }

    #[test]
    fn reports_non_hash_tokens_and_ignores_empty_entries() {
        let (hashes, invalid) = parse_leave_out(Some(" , all,not-a-hash,0x,1234, "));
        assert!(hashes.is_empty());
        assert_eq!(invalid, ["all", "not-a-hash", "0x", "1234"]);
        assert_eq!(parse_leave_out(None), (Vec::new(), Vec::new()));
        assert_eq!(parse_leave_out(Some(" , ")), (Vec::new(), Vec::new()));
    }
}
