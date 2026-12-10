//! Buffers whose card memory follows their use: ray tracing's structure memory and positions'
//! pool (`crate::rt`) and the buffers of streamed geometry's pieces (`crate::pieces`), named by
//! addresses that must not change but used in a part of their size.
//!
//! A [`Sparse`] is a D3D12 reserved buffer (`CreateReservedResource`): its address range is its
//! whole size, and card memory is mapped into it chunk by chunk, a chunk a whole number of
//! 64 KiB tiles (`ID3D12CommandQueue::UpdateTileMappings`, whose ranges count "in tiles (not
//! bytes)"; a reserved resource may "have tiles from multiple heaps"). The memory of a chunk is
//! a piece of a heap of `crate::heaps` (kind `Card`, [`crate::heaps::Tiles`]), counted in the
//! memory account (`crate::hostmem`, the pool of the buffer's [`Class`]) while the chunk holds
//! it and back in the heaps when it does not. A buffer's layout is row-major, reserved or not, so its bytes
//! are where a whole buffer's are.
//!
//! Reserved resources need tiled resources tier 1 (`D3D12_FEATURE_D3D12_OPTIONS`); below it
//! they "cannot be used, not even for buffers". There, or where the creation fails,
//! [`Sparse::new`] makes nothing and the caller makes the buffer whole.
//!
//! "Mappings start off all NULL when a resource is initially created", and on tier 1 "GPU
//! reads or writes to NULL mappings are undefined": nothing may touch a chunk that is not
//! mapped. So what uses bytes of a buffer holds a [`Span`] of them ([`Sparse::span`]): each
//! chunk it touches counts one more user, and a chunk with no memory takes its piece then, at
//! the call, so that a want of heap memory is known where the work can still be refused. The
//! span's drop counts the users down. A chunk is unmapped (no memory), taken (its piece, the
//! mapping not yet on a queue) or mapped. A taken chunk whose users go to none gives its piece
//! back at once: nothing on a queue maps it. A mapped chunk with no user for [`IDLE_US`] is
//! unmapped: a structure freed and another built in its place a frame later costs no queue
//! operation.
//!
//! Acceleration structures (the ray-tracing specification, "Acceleration structure memory
//! restrictions"): "if a tile is ever mapped into an ASB and a non-ASB simultaneously ... this
//! is an error", so a piece is in one buffer at a time: it goes back to the heaps only after
//! its mapping to NULL has run ([`send`]), and a buffer that ends maps its chunks to NULL
//! before its pieces go. "Mapping a tile into or out of an acceleration structure invalidates
//! that tile's contents": a chunk is mapped before the first build into it, and unmapped only
//! with no user, so with no structure that lies in it.
//!
//! The queue operations ([`send`], from `Host::submit` beside the layer's other sends, ahead of
//! the submission's lists and under the submission lock): every taken chunk is mapped, on the
//! graphics queue, the send marked so that every compute submission from here on goes behind
//! it; every chunk to be unmapped is mapped to NULL there, behind every compute flight in the
//! air, and its piece goes back once the submission has finished (`crate::host::retire`). All
//! of a buffer's mappings go to the one queue, so they run in the order they were decided. A
//! span taken while a list is recorded has its chunks mapped at the start of the next
//! submission, whichever it is, ahead of that submission's lists; the list is submitted then or
//! later, behind the mapping in the graphics queue's order or by the compute queue's wait for
//! the sends.
//!
//! The pieces' buffers ([`Class::Geometry`]) are written from the copy queue (a piece's bytes
//! going up, `Host::pieces_send`), which nothing above orders against the graphics queue. So
//! every send that maps a chunk of theirs is followed by a signal of a fence of its own on the
//! graphics queue (`Host::geometry_tiles_sent`), and the copy queue waits for it before the
//! copies of that submission or any later one (`Host::copies_behind_tiles`): a copy into a
//! piece runs with the piece's chunks mapped. An unmapping needs no such wait: a chunk is
//! unmapped only when no piece holds it, and one a piece takes after that is mapped anew, behind
//! the unmapping on the same queue. A copy queued for a piece released since
//! may run with its chunk unmapped, and is dropped there: such a buffer is reserved only from
//! tier 2, where "writes to NULL mappings are discarded" and reads of them give zeros (a read
//! rounded up past a piece's end may reach a chunk with no memory).
//!
//! Lock order: [`SPARSE`] is taken under any of `crate::rt`'s locks (a span dropped with a
//! structure's record, a range of the positions' pool, what a top level holds or what a heap
//! slot shows, under the lock of what held it) and under `crate::pieces`' state (a piece's
//! span taken and dropped), never before one; under it only the heaps'
//! lock is taken (a chunk's piece taken or given back), and under that the list of what was
//! made (`crate::made`, a new heap). The submission lock is held around
//! [`send`] and never taken under [`SPARSE`]; nothing is retired under it.

use std::collections::{BTreeMap, BTreeSet, VecDeque};
use std::sync::atomic::{AtomicBool, AtomicI32, AtomicU64, Ordering};
use std::sync::{Arc, Mutex};

use windows::Win32::Graphics::Direct3D12::*;
use windows::Win32::Graphics::Dxgi::Common::DXGI_SAMPLE_DESC;
use windows::core::Interface;

/// D3D12's tile.
const TILE: u64 = D3D12_TILED_RESOURCE_TILE_SIZE_IN_BYTES as u64;

/// How long a mapped chunk stands with no user before it is unmapped, in microseconds.
const IDLE_US: u64 = 2_000_000;

/// Extended idle grace period under `LARP_OPT_SPARSE_UNLOCK` when VRAM tuning is
/// off, to avoid unmap/remap `UpdateTileMappings` churn when streaming chunks are
/// briefly freed and re-acquired.
const IDLE_US_OPT: u64 = 10_000_000;

/// Tuned normal-play idle grace period (`2.5s`): absorbs brief streaming
/// reuse while cutting stale driving accumulation 4x vs `10.0s`.
const IDLE_US_TUNED: u64 = 2_500_000;
/// Tight-VRAM (`target - 256 MiB .. target`) idle grace period (`1.0s`).
const IDLE_US_TIGHT: u64 = 1_000_000;
/// Over-target (`target .. hard_ceiling`) idle grace period (`0.75s`, ~20 frames).
const IDLE_US_OVER: u64 = 750_000;
/// Emergency idle grace period (`0.50s`, ~13 frames) at/above `hard_ceiling`:
/// prevents same-second synchronous `UpdateTileMappings` ping-pong (`+1.4 ms/frame`
/// in `small` prep) while still reclaiming idle chunks in half a second.
const IDLE_US_CRITICAL: u64 = 500_000;

#[inline]
fn idle_us_for(vram_tune: bool, critical: bool, over_target: bool, tight: bool, sparse_unlock: bool) -> u64 {
    if vram_tune {
        if critical {
            return IDLE_US_CRITICAL;
        }
        if over_target {
            return IDLE_US_OVER;
        }
        if tight {
            return IDLE_US_TIGHT;
        }
        return if sparse_unlock { IDLE_US_TUNED } else { IDLE_US };
    }
    if sparse_unlock { IDLE_US_OPT } else { IDLE_US }
}

#[inline]
fn idle_us() -> u64 {
    idle_us_for(
        crate::cardmem::opt_vram_tune() && !crate::host::on_wine(),
        crate::cardmem::is_critical(),
        crate::cardmem::is_over_target(),
        crate::cardmem::is_tight(),
        crate::perf_flags::opt_sparse_unlock(),
    )
}

/// What a buffer is for, for the counts.
#[derive(Clone, Copy, PartialEq, Eq)]
#[repr(usize)]
pub(crate) enum Class {
    /// The positions' pool.
    Positions = 0,
    /// The title's structure memory.
    Structures = 1,
    /// The buffers of streamed geometry's pieces.
    Geometry = 2,
}

/// How many [`Class`]es there are.
const CLASSES: usize = 3;

impl Class {
    /// The pool of the memory account its chunks' memory is counted in.
    fn pool(self) -> crate::hostmem::Pool {
        match self {
            Class::Positions | Class::Structures => crate::hostmem::Pool::RayTracing,
            Class::Geometry => crate::hostmem::Pool::Geometry,
        }
    }

    /// The least tiled resources tier a buffer of it is reserved at: where nothing touches a
    /// chunk that is not mapped, the first; where a read or a late write may (module comment,
    /// the pieces' buffers), the second.
    fn tier(self) -> i32 {
        match self {
            Class::Positions | Class::Structures => D3D12_TILED_RESOURCES_TIER_1.0,
            Class::Geometry => D3D12_TILED_RESOURCES_TIER_2.0,
        }
    }
}

/// A reserved buffer, mapped where it is used. Its memory is let go when the last holder drops
/// it: the owner and every [`Span`] of it.
pub(crate) struct Sparse {
    id: u64,
    resource: ID3D12Resource,
    width: u64,
    /// A chunk's bytes: whole tiles.
    chunk: u64,
    class: Class,
}

// SAFETY: D3D12 objects are free-threaded.
unsafe impl Send for Sparse {}
// SAFETY: as above.
unsafe impl Sync for Sparse {}

/// Chunks `first` to `last` of a [`Sparse`] in use: mapped from the next submission on, and not
/// unmapped while the span is held.
pub(crate) struct Span {
    sparse: Arc<Sparse>,
    first: u32,
    last: u32,
}

/// A chunk with memory: its users, its piece, whether its mapping was sent, and since when it
/// has had no user (the time its last user went, in [`crate::host::now_us`]'s microseconds).
struct Chunk {
    users: u32,
    tiles: crate::heaps::Tiles,
    mapped: bool,
    idle_at: Option<u64>,
}

/// A buffer alive, by its id: its chunks with memory, by index. `dead`: its owner and spans are
/// gone; its mapped chunks are mapped to NULL at the next [`send`], then it goes.
struct Entry {
    resource: ID3D12Resource,
    chunk: u64,
    width: u64,
    class: Class,
    chunks: BTreeMap<u32, Chunk>,
    dead: bool,
}

/// The buffers alive and the work for the next [`send`]: chunks taken (to be mapped), chunks
/// whose last user went (by that time, oldest first; one used again since is passed over), and
/// buffers ended with chunks mapped.
struct Registry {
    buffers: BTreeMap<u64, Entry>,
    next: u64,
    to_map: BTreeSet<(u64, u32)>,
    idle: VecDeque<(u64, u64, u32)>,
    dead: Vec<u64>,
}

// SAFETY: D3D12 objects are free-threaded.
unsafe impl Send for Registry {}

static SPARSE: Mutex<Registry> =
    Mutex::new(Registry { buffers: BTreeMap::new(), next: 0, to_map: BTreeSet::new(), idle: VecDeque::new(), dead: Vec::new() });

fn registry() -> std::sync::MutexGuard<'static, Registry> {
    SPARSE.lock().unwrap_or_else(|e| e.into_inner())
}

/// Whether [`send`] has work: set under [`SPARSE`]'s lock, read without it
/// (legacy path when `LARP_OPT_SPARSE_FAST_PENDING=0`).
static PENDING: AtomicBool = AtomicBool::new(false);

/// Whether [`send`] has immediate work (`to_map` or `dead` non-empty):
/// set under [`SPARSE`]'s lock by [`sync_pending_flags`], read without it.
static PENDING_IMMEDIATE: AtomicBool = AtomicBool::new(false);
static PENDING_MAPS: AtomicBool = AtomicBool::new(false);
static PENDING_DEAD: AtomicBool = AtomicBool::new(false);

/// Raw timestamp `at` of `idle.front()`, or `u64::MAX` when `idle` is empty.
/// Read dynamically with [`idle_us`] inside [`fast_should_enter`] so a sudden
/// switch to tight (`0.25s`) or over-target (`0`) wakes [`send`] on the very
/// next submission instead of waiting out an older `10s` deadline.
static NEXT_IDLE_AT_US: AtomicU64 = AtomicU64::new(u64::MAX);

/// Earliest expiration timestamp (`at + idle_us()`) at `idle.front()`, or
/// `u64::MAX` when `idle` is empty: set under [`SPARSE`]'s lock by
/// [`sync_pending_flags`].
static NEXT_IDLE_DUE_US: AtomicU64 = AtomicU64::new(u64::MAX);

#[inline]
fn sync_pending_flags(r: &Registry) {
    let has_maps = !r.to_map.is_empty();
    let has_dead = !r.dead.is_empty();
    let imm = has_maps || has_dead;
    let front_at = r.idle.front().map_or(u64::MAX, |&(at, ..)| at);
    let due = if front_at == u64::MAX { u64::MAX } else { front_at.saturating_add(idle_us()) };
    NEXT_IDLE_AT_US.store(front_at, Ordering::Release);
    NEXT_IDLE_DUE_US.store(due, Ordering::Release);
    PENDING_MAPS.store(has_maps, Ordering::Release);
    PENDING_DEAD.store(has_dead, Ordering::Release);
    PENDING_IMMEDIATE.store(imm, Ordering::Release);
    PENDING.store(imm || front_at != u64::MAX, Ordering::Release);
}

#[inline]
fn fast_should_enter(now_fn: impl FnOnce() -> u64) -> bool {
    if PENDING_IMMEDIATE.load(Ordering::Acquire) {
        return true;
    }
    let front_at = NEXT_IDLE_AT_US.load(Ordering::Acquire);
    if front_at == u64::MAX {
        return false;
    }
    let due = front_at.saturating_add(idle_us());
    now_fn() >= due
}

/// Lock-free check whether any idle or dead sparse tile unmaps are due
/// (called at the `present()` frame boundary so mid-frame submits never stall
/// async compute on `SEND_TILES` unmaps).
#[inline]
pub(crate) fn has_unmaps_due() -> bool {
    if PENDING_DEAD.load(Ordering::Acquire) {
        return true;
    }
    let front_at = NEXT_IDLE_AT_US.load(Ordering::Acquire);
    front_at != u64::MAX && crate::host::now_us() >= front_at.saturating_add(idle_us())
}

/// The device's tiled resources tier, asked once (-1: not yet).
static TIER: AtomicI32 = AtomicI32::new(-1);

/// Per [`Class`]: reserved buffers alive, their bytes, bytes of chunks with memory, chunks
/// mapped; buffers made whole in place of reserved ones and spans refused for want of heap
/// memory, since the start; chunks mapped and unmapped since the last report.
static BUFFERS: [AtomicU64; CLASSES] = [const { AtomicU64::new(0) }; CLASSES];
static RESERVED: [AtomicU64; CLASSES] = [const { AtomicU64::new(0) }; CLASSES];
static HELD: [AtomicU64; CLASSES] = [const { AtomicU64::new(0) }; CLASSES];
static MAPPED: [AtomicU64; CLASSES] = [const { AtomicU64::new(0) }; CLASSES];
static WHOLE: [AtomicU64; CLASSES] = [const { AtomicU64::new(0) }; CLASSES];
static REFUSED: [AtomicU64; CLASSES] = [const { AtomicU64::new(0) }; CLASSES];
static MAPS: [AtomicU64; CLASSES] = [const { AtomicU64::new(0) }; CLASSES];
static UNMAPS: [AtomicU64; CLASSES] = [const { AtomicU64::new(0) }; CLASSES];

/// The device's tiled resources tier (0 where it is not known).
fn tier(device: &ID3D12Device) -> i32 {
    let known = TIER.load(Ordering::Relaxed);
    if known >= 0 {
        return known;
    }
    let mut options = D3D12_FEATURE_DATA_D3D12_OPTIONS::default();
    // SAFETY: a plain query into a struct of its size.
    let asked = unsafe {
        device.CheckFeatureSupport(D3D12_FEATURE_D3D12_OPTIONS, (&raw mut options).cast(), size_of_val(&options) as u32)
    };
    let mut tier = if asked.is_ok() { options.TiledResourcesTier.0 } else { 0 };
    // `LARP_RT_WHOLE`: the buffers are made whole whatever the device has, for a frame
    // capture: a replay builds the structures again in buffers it maps itself, and one of a
    // capture with reserved buffers stopped the card in a structure build (NVIDIA Nsight
    // Graphics 2026.4 under Proton; whether the mappings are why is not shown).
    // `LARP_WINE_NO_SPARSE` (on by default under Wine; `=0` turns it off): no reserved
    // buffers. A session on an RTX 5070 Ti (driver 620.73, Proton + vkd3d) ended with the
    // whole PC down, the kernel saying `intermapRegisterDmaMapping: Failed to insert new
    // mapping node` and `gpu_vaspace.c:1846/4155` asserts: the GPU virtual address space
    // map/unmap paths that vkd3d's sparse binding (UpdateTileMappings -> vkQueueBindSparse)
    // drives at every chunk map/unmap. Whole buffers take no such path.
    let no_sparse = match std::env::var("LARP_WINE_NO_SPARSE") {
        Ok(v) => v != "0",
        Err(_) => crate::host::on_wine(),
    };
    if tier >= D3D12_TILED_RESOURCES_TIER_1.0 && no_sparse {
        tracing::warn!(
            tier,
            "LARP_WINE_NO_SPARSE: no reserved buffers (NVIDIA GPU VA mapping crash under Wine); ray tracing's \
             structure memory, positions' pool and streamed geometry's buffers are made whole (LARP_WINE_NO_SPARSE=0 to undo)"
        );
        tier = 0;
        TIER.store(tier, Ordering::Relaxed);
        return tier;
    }
    if tier >= D3D12_TILED_RESOURCES_TIER_1.0 && larp_core::switch::on("LARP_RT_WHOLE") {
        tracing::info!(
            tier,
            "LARP_RT_WHOLE: ray tracing's structure memory and positions' pool are made whole although the host \
             device has tiled resources"
        );
        tier = 0;
        TIER.store(tier, Ordering::Relaxed);
        return tier;
    }
    TIER.store(tier, Ordering::Relaxed);
    if tier < D3D12_TILED_RESOURCES_TIER_1.0 {
        tracing::warn!(
            tier,
            "no tiled resources on the host device: ray tracing's structure memory and positions' pool and the buffers of \
             streamed geometry are made whole"
        );
    } else {
        tracing::info!(
            tier,
            "tiled resources on the host device: ray tracing's structure memory and positions' pool are reserved buffers, \
             mapped where they are used; the buffers of streamed geometry too from tier 2"
        );
    }
    tier
}

/// A buffer of `class` was made whole where a reserved one was asked for (counted).
pub(crate) fn whole(class: Class) {
    WHOLE[class as usize].fetch_add(1, Ordering::Relaxed);
}

/// Round a non-empty byte width up to whole chunks without overflowing.
fn round_up_to_chunk(size: u64, chunk: u64) -> Option<u64> {
    if chunk == 0 {
        return None;
    }
    let size = size.max(1);
    let remainder = size % chunk;
    if remainder == 0 {
        Some(size)
    } else {
        size.checked_add(chunk - remainder)
    }
}

/// The inclusive chunk range touched by a byte span, clamped to the buffer.
fn span_chunks(width: u64, chunk: u64, at: u64, len: u64) -> Option<(u32, u32)> {
    if chunk == 0 || at >= width {
        return None;
    }
    // A zero-length use still holds the byte at `at`. Saturation makes an
    // oversized range cover the remaining buffer instead of wrapping back
    // to an earlier chunk.
    let end = at.saturating_add(len.max(1)).min(width);
    Some(((at / chunk) as u32, ((end - 1) / chunk) as u32))
}

impl Sparse {
    /// A reserved buffer of `size` bytes (on `chunk`, whole tiles) starting in `state`, with
    /// unordered access, nothing mapped. `None` below the tiled resources tier its class needs
    /// ([`Class::tier`]) or where it cannot be made (said once): the caller makes the buffer
    /// whole.
    pub(crate) fn new(size: u64, chunk: u64, state: D3D12_RESOURCE_STATES, class: Class) -> Option<Arc<Sparse>> {
        let host = crate::host::host()?;
        if tier(&host.device) < class.tier() || chunk == 0 || !chunk.is_multiple_of(TILE) {
            return None;
        }
        let width = round_up_to_chunk(size, chunk)?;
        if width / chunk > u64::from(u32::MAX) {
            return None;
        }
        let desc = D3D12_RESOURCE_DESC {
            Dimension: D3D12_RESOURCE_DIMENSION_BUFFER,
            Width: width,
            Height: 1,
            DepthOrArraySize: 1,
            MipLevels: 1,
            SampleDesc: DXGI_SAMPLE_DESC { Count: 1, Quality: 0 },
            Layout: D3D12_TEXTURE_LAYOUT_ROW_MAJOR,
            Flags: D3D12_RESOURCE_FLAG_ALLOW_UNORDERED_ACCESS,
            ..Default::default()
        };
        let mut made: Option<ID3D12Resource> = None;
        // SAFETY: plain creation of a buffer.
        let r = unsafe { host.device.CreateReservedResource(&desc, state, None, &mut made) };
        let Some(resource) = r.as_ref().ok().and(made) else {
            static SAID: std::sync::Once = std::sync::Once::new();
            SAID.call_once(|| {
                tracing::warn!(error = ?r.err(), size, "a reserved buffer could not be made: made whole instead (said once)");
            });
            return None;
        };
        let id = {
            let mut r = registry();
            let id = r.next;
            r.next += 1;
            r.buffers.insert(
                id,
                Entry { resource: resource.clone(), chunk, width, class, chunks: BTreeMap::new(), dead: false },
            );
            id
        };
        BUFFERS[class as usize].fetch_add(1, Ordering::Relaxed);
        RESERVED[class as usize].fetch_add(width, Ordering::Relaxed);
        Some(Arc::new(Sparse { id, resource, width, chunk, class }))
    }

    /// The buffer (its width the size asked for, on its chunk).
    pub(crate) fn resource(&self) -> &ID3D12Resource {
        &self.resource
    }

    /// A span of the `len` bytes at `at` (from its start): every chunk they touch counts a user
    /// more, and one with no memory takes a piece of a heap now. `None` (counted, said once)
    /// where a piece cannot be had: nothing is taken. `None` too for bytes past its end (not
    /// reached: its users' ranges lie in it).
    pub(crate) fn span(self: &Arc<Self>, at: u64, len: u64) -> Option<Span> {
        let (first, last) = span_chunks(self.width, self.chunk, at, len)?;
        let host = crate::host::host()?;
        if crate::perf_flags::opt_sparse_unlock() {
            return self.span_unlocked(host, first, last);
        }
        let mut r = registry();
        let Registry { buffers, to_map, .. } = &mut *r;
        let entry = buffers.get_mut(&self.id)?;
        for c in first..=last {
            if let Some(k) = entry.chunks.get_mut(&c) {
                k.users += 1;
                k.idle_at = None;
                continue;
            }
            match crate::heaps::tiles(&host.device, crate::heaps::Kind::Card, self.class.pool(), self.chunk) {
                Some(tiles) => {
                    entry.chunks.insert(c, Chunk { users: 1, tiles, mapped: false, idle_at: None });
                    to_map.insert((self.id, c));
                    HELD[self.class as usize].fetch_add(self.chunk, Ordering::Relaxed);
                }
                None => {
                    if c > first {
                        release(&mut r, self.id, first, c - 1);
                    }
                    self.note_refused();
                    return None;
                }
            }
        }
        sync_pending_flags(&r);
        Some(Span { sparse: self.clone(), first, last })
    }

    /// Unlocked allocation path for [`Self::span`]: holds [`SPARSE`] only while inspecting and
    /// updating chunk metadata, releasing it across `crate::heaps::tiles` (which may run a
    /// 128 MiB `CreateHeap` driver call) so `Host::submit` (`sparse::send`) and `Span::drop`
    /// never stall behind heap allocation.
    fn span_unlocked(self: &Arc<Self>, host: &crate::host::Host, first: u32, last: u32) -> Option<Span> {
        // Phase 1: bump already-present chunks under lock so they cannot be evicted while we
        // allocate any missing chunks unlocked. Fast path (all chunks present) allocates nothing.
        let mut missing: Vec<u32> = Vec::new();
        {
            let mut r = registry();
            let entry = r.buffers.get_mut(&self.id)?;
            for c in first..=last {
                if let Some(k) = entry.chunks.get_mut(&c) {
                    k.users += 1;
                    k.idle_at = None;
                } else {
                    missing.push(c);
                }
            }
        }
        if missing.is_empty() {
            return Some(Span { sparse: self.clone(), first, last });
        }

        // Phase 2: allocate missing chunks outside `SPARSE` lock.
        let mut allocated: Vec<(u32, crate::heaps::Tiles)> = Vec::with_capacity(missing.len());
        for &c in &missing {
            match crate::heaps::tiles(&host.device, crate::heaps::Kind::Card, self.class.pool(), self.chunk) {
                Some(tiles) => allocated.push((c, tiles)),
                None => {
                    // Return any partial allocations before re-acquiring `SPARSE`.
                    drop(allocated);
                    let total = (last - first) as usize + 1;
                    if missing.len() < total {
                        let mut r = registry();
                        for b in first..=last {
                            if missing.binary_search(&b).is_err() {
                                release(&mut r, self.id, b, b);
                            }
                        }
                    }
                    self.note_refused();
                    return None;
                }
            }
        }

        // Phase 3: install newly allocated chunks under lock; any chunk raced in by another
        // thread keeps its existing tiles and our redundant tiles are dropped unlocked.
        let mut extras: Vec<crate::heaps::Tiles> = Vec::new();
        {
            let mut r = registry();
            let Registry { buffers, to_map, .. } = &mut *r;
            let Some(entry) = buffers.get_mut(&self.id) else {
                drop(r);
                drop(allocated);
                return None;
            };
            for (c, tiles) in allocated {
                if let Some(k) = entry.chunks.get_mut(&c) {
                    k.users += 1;
                    k.idle_at = None;
                    extras.push(tiles);
                } else {
                    entry.chunks.insert(c, Chunk { users: 1, tiles, mapped: false, idle_at: None });
                    to_map.insert((self.id, c));
                    HELD[self.class as usize].fetch_add(self.chunk, Ordering::Relaxed);
                }
            }
            sync_pending_flags(&r);
        }
        drop(extras);
        Some(Span { sparse: self.clone(), first, last })
    }

    fn note_refused(&self) {
        REFUSED[self.class as usize].fetch_add(1, Ordering::Relaxed);
        static SAID: std::sync::Once = std::sync::Once::new();
        SAID.call_once(|| {
            tracing::warn!(
                bytes = self.chunk,
                "no heap memory for a chunk of a reserved buffer: what would use it is refused (said once, \
                 counted)"
            );
        });
    }
}

impl Drop for Sparse {
    /// Its chunks that are not mapped give their pieces back now; those mapped are mapped to
    /// NULL at the next [`send`], and the buffer goes then. (No span of it is left: each holds
    /// it.)
    fn drop(&mut self) {
        let ended = {
            let mut r = registry();
            let Some(entry) = r.buffers.get_mut(&self.id) else { return };
            let before = entry.chunks.len() as u64;
            entry.chunks.retain(|_, k| k.mapped);
            let freed = before - entry.chunks.len() as u64;
            HELD[self.class as usize].fetch_sub(freed * self.chunk, Ordering::Relaxed);
            if entry.chunks.is_empty() {
                RESERVED[self.class as usize].fetch_sub(self.width, Ordering::Relaxed);
                BUFFERS[self.class as usize].fetch_sub(1, Ordering::Relaxed);
                let gone = r.buffers.remove(&self.id).map(|e| e.resource);
                sync_pending_flags(&r);
                gone
            } else {
                entry.dead = true;
                r.dead.push(self.id);
                sync_pending_flags(&r);
                None
            }
        };
        // (a submission running now may have used it)
        if let Some(resource) = ended {
            crate::host::retire(resource);
        }
    }
}

impl Span {
    /// Its chunks: the buffer's id, the first and the last.
    pub(crate) fn chunks(&self) -> (u64, u32, u32) {
        (self.sparse.id, self.first, self.last)
    }
}

impl Drop for Span {
    fn drop(&mut self) {
        release(&mut registry(), self.sparse.id, self.first, self.last);
    }
}

/// Chunks `first` to `last` of buffer `id` count a user less (under [`SPARSE`]'s lock). One
/// left with none gives its piece back if it is not mapped (nothing on a queue maps it), else
/// stands idle from now.
fn release(r: &mut Registry, id: u64, first: u32, last: u32) {
    let Registry { buffers, to_map, idle, .. } = r;
    let Some(entry) = buffers.get_mut(&id) else { return };
    let now = crate::host::now_us();
    for c in first..=last {
        let Some(k) = entry.chunks.get_mut(&c) else { continue };
        k.users = k.users.saturating_sub(1);
        if k.users > 0 {
            continue;
        }
        if k.mapped {
            k.idle_at = Some(now);
            idle.push_back((now, id, c));
        } else {
            entry.chunks.remove(&c);
            to_map.remove(&(id, c));
            HELD[entry.class as usize].fetch_sub(entry.chunk, Ordering::Relaxed);
        }
    }
    sync_pending_flags(r);
}

/// A mapping to send: tiles of `resource` from `tile`, `tiles` of them, to a heap's tiles from
/// the second of `heap`, or to NULL.
struct Op {
    resource: ID3D12Resource,
    tile: u32,
    tiles: u32,
    heap: Option<(ID3D12Heap, u32)>,
}

/// Sends only immediate new tile mappings (`to_map`), skipping idle/dead unmaps
/// so mid-frame submissions on `larp-submit` never trigger cross-queue
/// `SEND_TILES` compute waits. Idle/dead unmaps run at frame boundary via
/// [`send_unmaps`].
pub(crate) fn send_maps(host: &crate::host::Host) {
    if !PENDING_MAPS.load(Ordering::Acquire) {
        return;
    }
    send_inner(host, true, false);
}

/// Sends due idle and dead tile unmaps (called at the `present()` frame boundary
/// under `Host::submitted.lock()`).
pub(crate) fn send_unmaps(host: &crate::host::Host) {
    if !has_unmaps_due() {
        return;
    }
    send_inner(host, false, true);
}

/// The buffers' queue operations, ahead of the lists of the submission being prepared
/// (`Host::submit`, under the submission lock): every taken chunk mapped; every chunk idle for
/// [`IDLE_US`], and every mapped chunk of a buffer that ended, mapped to NULL, its piece going
/// back once this submission has finished (and an ended buffer with it).
#[allow(dead_code)]
pub(crate) fn send(host: &crate::host::Host) {
    if crate::perf_flags::opt_sparse_fast_pending() {
        if !fast_should_enter(crate::host::now_us) {
            return;
        }
    } else if !PENDING.load(Ordering::Acquire) {
        return;
    }
    send_inner(host, true, true);
}

fn send_inner(host: &crate::host::Host, do_maps: bool, do_unmaps: bool) {
    let now = crate::host::now_us();
    let (mut maps, mut unmaps) = (Vec::new(), Vec::new());
    // Whether a chunk of the pieces' buffers is among those mapped (module comment).
    let mut geometry = false;
    let mut back: Vec<crate::heaps::Tiles> = Vec::new();
    let mut ended: Vec<ID3D12Resource> = Vec::new();
    {
        let mut r = registry();
        let Registry { buffers, to_map, idle, dead, .. } = &mut *r;
        if do_maps {
            for (id, c) in std::mem::take(to_map) {
                let Some(e) = buffers.get_mut(&id) else { continue };
                let Some(k) = e.chunks.get_mut(&c) else { continue };
                if k.mapped {
                    continue;
                }
                k.mapped = true;
                geometry |= e.class == Class::Geometry;
                let tiles = (e.chunk / TILE) as u32;
                maps.push(Op {
                    resource: e.resource.clone(),
                    tile: c * tiles,
                    tiles,
                    heap: Some((k.tiles.heap().clone(), (k.tiles.at() / TILE) as u32)),
                });
                MAPPED[e.class as usize].fetch_add(1, Ordering::Relaxed);
                MAPS[e.class as usize].fetch_add(1, Ordering::Relaxed);
            }
        }
        if do_unmaps {
            let idle_limit = idle_us();
            while let Some(&(at, id, c)) = idle.front() {
                if at + idle_limit > now {
                    break;
                }
                idle.pop_front();
                let Some(e) = buffers.get_mut(&id).filter(|e| !e.dead) else { continue };
                if !e.chunks.get(&c).is_some_and(|k| k.mapped && k.users == 0 && k.idle_at == Some(at)) {
                    continue;
                }
                let Some(k) = e.chunks.remove(&c) else { continue };
                let tiles = (e.chunk / TILE) as u32;
                unmaps.push(Op { resource: e.resource.clone(), tile: c * tiles, tiles, heap: None });
                back.push(k.tiles);
                let class = e.class as usize;
                MAPPED[class].fetch_sub(1, Ordering::Relaxed);
                UNMAPS[class].fetch_add(1, Ordering::Relaxed);
                HELD[class].fetch_sub(e.chunk, Ordering::Relaxed);
            }
            for id in std::mem::take(dead) {
                let Some(e) = buffers.remove(&id) else { continue };
                let (tiles, class) = ((e.chunk / TILE) as u32, e.class as usize);
                for (c, k) in e.chunks {
                    unmaps.push(Op { resource: e.resource.clone(), tile: c * tiles, tiles, heap: None });
                    back.push(k.tiles);
                    MAPPED[class].fetch_sub(1, Ordering::Relaxed);
                    UNMAPS[class].fetch_add(1, Ordering::Relaxed);
                    HELD[class].fetch_sub(e.chunk, Ordering::Relaxed);
                }
                RESERVED[class].fetch_sub(e.width, Ordering::Relaxed);
                BUFFERS[class].fetch_sub(1, Ordering::Relaxed);
                ended.push(e.resource);
            }
        }
        sync_pending_flags(&r);
    }
    if !unmaps.is_empty() {
        host.tiles_send(true, |queue| update(queue, &mut unmaps));
    }
    if !maps.is_empty() {
        host.tiles_send(false, |queue| update(queue, &mut maps));
    }
    if geometry {
        host.geometry_tiles_sent();
    }
    // The buffers before their pieces: no buffer left maps a piece given back.
    if !back.is_empty() || !ended.is_empty() {
        crate::host::retire((ended, back));
    }
}

#[derive(Default)]
struct UpdateScratch {
    coords: Vec<D3D12_TILED_RESOURCE_COORDINATE>,
    sizes: Vec<D3D12_TILE_REGION_SIZE>,
    flags: Vec<D3D12_TILE_RANGE_FLAGS>,
    offsets: Vec<u32>,
    counts: Vec<u32>,
}

impl UpdateScratch {
    fn clear(&mut self) {
        const MAX_CAP: usize = 4096;
        if self.coords.capacity() > MAX_CAP {
            *self = Self::default();
        } else {
            self.coords.clear();
            self.sizes.clear();
            self.flags.clear();
            self.offsets.clear();
            self.counts.clear();
        }
    }
}

thread_local! {
    static UPDATE_SCRATCH: std::cell::RefCell<UpdateScratch> = std::cell::RefCell::new(UpdateScratch::default());
}

#[derive(Clone, Copy, Debug)]
struct TileOp {
    coord: D3D12_TILED_RESOURCE_COORDINATE,
    tiles: u32,
    heap_tile: Option<u32>,
}

/// Appends `ops` (assumed sorted by virtual `coord.X` within one `(resource, heap)` group)
/// into `s`, coalescing contiguous 1D virtual regions (`Y == 0 && Z == 0 && Subresource == 0`
/// guard) and contiguous heap tile ranges (both NULL, or same heap with contiguous tile offsets).
fn coalesce_tile_ops(ops: impl IntoIterator<Item = TileOp>, s: &mut UpdateScratch) {
    for op in ops {
        if op.tiles == 0 {
            continue;
        }
        let is_1d = op.coord.Y == 0 && op.coord.Z == 0 && op.coord.Subresource == 0;
        let merged_region = if is_1d {
            if let (Some(prev_c), Some(prev_s)) = (s.coords.last(), s.sizes.last_mut()) {
                let prev_1d = prev_c.Y == 0 && prev_c.Z == 0 && prev_c.Subresource == 0;
                if prev_1d && prev_c.X.checked_add(prev_s.NumTiles) == Some(op.coord.X) {
                    if let Some(new_tiles) = prev_s.NumTiles.checked_add(op.tiles) {
                        prev_s.NumTiles = new_tiles;
                        true
                    } else {
                        false
                    }
                } else {
                    false
                }
            } else {
                false
            }
        } else {
            false
        };
        if !merged_region {
            s.coords.push(op.coord);
            s.sizes.push(D3D12_TILE_REGION_SIZE {
                NumTiles: op.tiles,
                UseBox: false.into(),
                ..Default::default()
            });
        }

        let flag = if op.heap_tile.is_some() {
            D3D12_TILE_RANGE_FLAG_NONE
        } else {
            D3D12_TILE_RANGE_FLAG_NULL
        };
        let offset = op.heap_tile.unwrap_or(0);
        let merged_range = if let (Some(&prev_flag), Some(&prev_off), Some(prev_cnt)) =
            (s.flags.last(), s.offsets.last(), s.counts.last_mut())
        {
            let contiguous = if prev_flag == D3D12_TILE_RANGE_FLAG_NULL && flag == D3D12_TILE_RANGE_FLAG_NULL {
                true
            } else if prev_flag == D3D12_TILE_RANGE_FLAG_NONE && flag == D3D12_TILE_RANGE_FLAG_NONE {
                prev_off.checked_add(*prev_cnt) == Some(offset)
            } else {
                false
            };
            if contiguous {
                if let Some(new_cnt) = prev_cnt.checked_add(op.tiles) {
                    *prev_cnt = new_cnt;
                    true
                } else {
                    false
                }
            } else {
                false
            }
        } else {
            false
        };
        if !merged_range {
            s.flags.push(flag);
            s.offsets.push(offset);
            s.counts.push(op.tiles);
        }
    }
}

/// `ops` on `queue`: one `UpdateTileMappings` a buffer and heap (to NULL: a buffer),
/// coalescing contiguous 1D virtual regions and heap tile ranges.
fn update(queue: &ID3D12CommandQueue, ops: &mut [Op]) {
    let key = |o: &Op| (o.resource.as_raw() as usize, o.heap.as_ref().map_or(0, |h| h.0.as_raw() as usize));
    ops.sort_by_key(|o| (key(o), o.tile));
    UPDATE_SCRATCH.with(|cell| {
        let mut s = cell.borrow_mut();
        for group in ops.chunk_by(|a, b| key(a) == key(b)) {
            s.clear();
            coalesce_tile_ops(
                group.iter().map(|o| TileOp {
                    coord: D3D12_TILED_RESOURCE_COORDINATE { X: o.tile, Y: 0, Z: 0, Subresource: 0 },
                    tiles: o.tiles,
                    heap_tile: o.heap.as_ref().map(|h| h.1),
                }),
                &mut s,
            );
            if s.coords.is_empty() {
                continue;
            }
            let num_regions = s.coords.len() as u32;
            let num_ranges = s.flags.len() as u32;
            // SAFETY: our queue, a live reserved buffer and heap; region and range arrays
            // sum to identical tile counts; regions lie in the buffer and heap ranges in the heap.
            unsafe {
                queue.UpdateTileMappings(
                    &group[0].resource,
                    num_regions,
                    Some(s.coords.as_ptr()),
                    Some(s.sizes.as_ptr()),
                    group[0].heap.as_ref().map(|h| &h.0),
                    num_ranges,
                    Some(s.flags.as_ptr()),
                    Some(s.offsets.as_ptr()),
                    Some(s.counts.as_ptr()),
                    D3D12_TILE_MAPPING_FLAG_NONE,
                );
            }
        }
        s.clear();
    });
}

/// A class's counts for the ray-tracing report.
#[cfg(feature = "diagnostics")]
pub(crate) struct Counts {
    /// The device's tiled resources tier (0: none, or not asked yet).
    pub(crate) tier: i32,
    /// Reserved buffers alive, their bytes, bytes with memory (chunks taken or mapped), chunks
    /// mapped.
    pub(crate) buffers: u64,
    pub(crate) reserved: u64,
    pub(crate) held: u64,
    pub(crate) mapped: u64,
    /// Since the start: buffers made whole in place of reserved ones, spans refused for want
    /// of heap memory.
    pub(crate) whole: u64,
    pub(crate) refused: u64,
    /// Since the last report: chunks mapped, unmapped.
    pub(crate) maps: u64,
    pub(crate) unmaps: u64,
}

/// [`Counts`] of `class` (the report takes those since the last).
#[cfg(feature = "diagnostics")]
pub(crate) fn counts(class: Class) -> Counts {
    let i = class as usize;
    let get = |a: &[AtomicU64; CLASSES]| a[i].load(Ordering::Relaxed);
    Counts {
        tier: TIER.load(Ordering::Relaxed).max(0),
        buffers: get(&BUFFERS),
        reserved: get(&RESERVED),
        held: get(&HELD),
        mapped: get(&MAPPED),
        whole: get(&WHOLE),
        refused: get(&REFUSED),
        maps: MAPS[i].swap(0, Ordering::Relaxed),
        unmaps: UNMAPS[i].swap(0, Ordering::Relaxed),
    }
}

#[cfg(test)]
mod span_tests {
    use super::{round_up_to_chunk, span_chunks};

    #[test]
    fn rounds_nonempty_width_without_overflow() {
        assert_eq!(round_up_to_chunk(0, 4), Some(4));
        assert_eq!(round_up_to_chunk(4, 4), Some(4));
        assert_eq!(round_up_to_chunk(5, 4), Some(8));
        assert_eq!(round_up_to_chunk(u64::MAX, 4), None);
        assert_eq!(round_up_to_chunk(1, 0), None);
    }

    #[test]
    fn span_uses_one_byte_for_zero_length_and_clamps_to_width() {
        assert_eq!(span_chunks(16, 4, 3, 0), Some((0, 0)));
        assert_eq!(span_chunks(16, 4, 3, 2), Some((0, 1)));
        assert_eq!(span_chunks(16, 4, 12, 100), Some((3, 3)));
        assert_eq!(span_chunks(16, 4, 16, 1), None);
    }

    #[test]
    fn overflowing_span_end_saturates_at_buffer_end() {
        assert_eq!(span_chunks(16, 4, 15, u64::MAX), Some((3, 3)));
        assert_eq!(span_chunks(16, 4, 8, u64::MAX), Some((2, 3)));
    }

    #[test]
    fn sync_pending_flags_tracks_immediate_and_idle_due_transitions() {
        use super::{
            NEXT_IDLE_DUE_US, PENDING, PENDING_IMMEDIATE, Registry, fast_should_enter, idle_us,
            registry, sync_pending_flags,
        };
        use std::collections::{BTreeMap, BTreeSet, VecDeque};
        use std::sync::atomic::Ordering;

        // Serialize against any concurrent test touching the global pending flags.
        let _guard = registry();
        let mut r = Registry {
            buffers: BTreeMap::new(),
            next: 0,
            to_map: BTreeSet::new(),
            idle: VecDeque::new(),
            dead: Vec::new(),
        };

        // 1. Empty registry: imm == false, due == u64::MAX, now_fn must not even be called.
        sync_pending_flags(&r);
        assert!(!PENDING_IMMEDIATE.load(Ordering::Acquire));
        assert_eq!(NEXT_IDLE_DUE_US.load(Ordering::Acquire), u64::MAX);
        assert!(!PENDING.load(Ordering::Acquire));
        assert!(!fast_should_enter(|| panic!("now_fn must not run when empty")));

        // 2. Non-empty `to_map`: imm == true, fast_should_enter enters immediately.
        r.to_map.insert((1, 0));
        sync_pending_flags(&r);
        assert!(PENDING_IMMEDIATE.load(Ordering::Acquire));
        assert_eq!(NEXT_IDLE_DUE_US.load(Ordering::Acquire), u64::MAX);
        assert!(PENDING.load(Ordering::Acquire));
        assert!(fast_should_enter(|| panic!("now_fn must not run when imm is true")));

        // 3. Only `idle` non-empty: imm == false, due == front_at + idle_us().
        r.to_map.clear();
        let front_at = 500_000u64;
        r.idle.push_back((front_at, 1, 0));
        r.idle.push_back((front_at + 123_456, 1, 1));
        sync_pending_flags(&r);
        let expected_due = front_at.saturating_add(idle_us());
        assert!(!PENDING_IMMEDIATE.load(Ordering::Acquire));
        assert_eq!(NEXT_IDLE_DUE_US.load(Ordering::Acquire), expected_due);
        assert!(PENDING.load(Ordering::Acquire));
        assert!(!fast_should_enter(|| expected_due - 1));
        assert!(fast_should_enter(|| expected_due));
        assert!(fast_should_enter(|| expected_due + 1));

        // 4. Non-empty `dead`: imm == true even while idle has not expired yet.
        r.dead.push(1);
        sync_pending_flags(&r);
        assert!(PENDING_IMMEDIATE.load(Ordering::Acquire));
        assert_eq!(NEXT_IDLE_DUE_US.load(Ordering::Acquire), expected_due);
        assert!(fast_should_enter(|| panic!("now_fn must not run when dead is non-empty")));

        // Restore global flags cleanly to actual registry state before dropping lock.
        sync_pending_flags(&_guard);
    }

    #[test]
    fn idle_us_accelerates_unmap_under_vram_pressure() {
        use super::{
            IDLE_US, IDLE_US_CRITICAL, IDLE_US_OPT, IDLE_US_OVER, IDLE_US_TIGHT, IDLE_US_TUNED,
            idle_us_for,
        };

        assert_eq!(IDLE_US_CRITICAL, 500_000);
        assert_eq!(IDLE_US_TUNED, 2_500_000);
        assert!(IDLE_US_TUNED > IDLE_US_TIGHT && IDLE_US_TIGHT > IDLE_US_OVER && IDLE_US_OVER > IDLE_US_CRITICAL);
        assert_eq!(idle_us_for(true, true, true, true, true), IDLE_US_CRITICAL);
        assert_eq!(idle_us_for(true, true, false, false, true), IDLE_US_CRITICAL);
        assert_eq!(idle_us_for(true, false, true, true, true), IDLE_US_OVER);
        assert_eq!(idle_us_for(true, false, true, false, true), IDLE_US_OVER);
        assert_eq!(idle_us_for(true, false, false, true, true), IDLE_US_TIGHT);
        assert_eq!(idle_us_for(true, false, false, false, true), IDLE_US_TUNED);
        assert_eq!(idle_us_for(true, false, false, false, false), IDLE_US);
        assert_eq!(idle_us_for(false, true, true, true, true), IDLE_US_OPT);
        assert_eq!(idle_us_for(false, true, true, true, false), IDLE_US);
    }

    #[test]
    fn coalesce_tile_ops_merges_contiguous_null_and_mapped_and_guards_2d() {
        use super::{TileOp, UpdateScratch, coalesce_tile_ops};
        use windows::Win32::Graphics::Direct3D12::{
            D3D12_TILE_RANGE_FLAG_NONE, D3D12_TILE_RANGE_FLAG_NULL, D3D12_TILED_RESOURCE_COORDINATE,
        };

        let op_1d = |x: u32, tiles: u32, heap_tile: Option<u32>| TileOp {
            coord: D3D12_TILED_RESOURCE_COORDINATE { X: x, Y: 0, Z: 0, Subresource: 0 },
            tiles,
            heap_tile,
        };

        // 1. Contiguous NULL unmaps collapse to 1 virtual region + 1 NULL range.
        let mut s = UpdateScratch::default();
        coalesce_tile_ops([op_1d(0, 32, None), op_1d(32, 32, None), op_1d(64, 16, None)], &mut s);
        assert_eq!(s.coords.len(), 1);
        assert_eq!(s.coords[0].X, 0);
        assert_eq!(s.sizes[0].NumTiles, 80);
        assert_eq!(s.flags, vec![D3D12_TILE_RANGE_FLAG_NULL]);
        assert_eq!(s.counts, vec![80]);

        // 2. Non-contiguous NULL unmaps keep 2 virtual regions but still coalesce to 1 NULL range.
        s.clear();
        coalesce_tile_ops([op_1d(0, 32, None), op_1d(64, 32, None)], &mut s);
        assert_eq!(s.coords.len(), 2);
        assert_eq!((s.coords[0].X, s.sizes[0].NumTiles), (0, 32));
        assert_eq!((s.coords[1].X, s.sizes[1].NumTiles), (64, 32));
        assert_eq!(s.flags, vec![D3D12_TILE_RANGE_FLAG_NULL]);
        assert_eq!(s.counts, vec![64]);

        // 3. Contiguous mapped virtual + contiguous heap collapse to 1 region + 1 range.
        s.clear();
        coalesce_tile_ops([op_1d(10, 32, Some(100)), op_1d(42, 32, Some(132))], &mut s);
        assert_eq!(s.coords.len(), 1);
        assert_eq!((s.coords[0].X, s.sizes[0].NumTiles), (10, 64));
        assert_eq!(s.flags, vec![D3D12_TILE_RANGE_FLAG_NONE]);
        assert_eq!(s.offsets, vec![100]);
        assert_eq!(s.counts, vec![64]);

        // 4. Contiguous virtual with non-contiguous heap: 1 virtual region, 2 heap ranges;
        //    non-contiguous virtual with contiguous heap: 2 virtual regions, 1 heap range.
        s.clear();
        coalesce_tile_ops([op_1d(0, 32, Some(100)), op_1d(32, 32, Some(200))], &mut s);
        assert_eq!(s.coords.len(), 1);
        assert_eq!(s.sizes[0].NumTiles, 64);
        assert_eq!(s.offsets, vec![100, 200]);
        assert_eq!(s.counts, vec![32, 32]);

        s.clear();
        coalesce_tile_ops([op_1d(0, 32, Some(100)), op_1d(96, 32, Some(132))], &mut s);
        assert_eq!(s.coords.len(), 2);
        assert_eq!(s.offsets, vec![100]);
        assert_eq!(s.counts, vec![64]);

        // 5. 2D/3D/subresource guard: Y != 0, Z != 0, or Subresource != 0 MUST NOT merge regions.
        s.clear();
        coalesce_tile_ops(
            [
                TileOp {
                    coord: D3D12_TILED_RESOURCE_COORDINATE { X: 0, Y: 1, Z: 0, Subresource: 0 },
                    tiles: 32,
                    heap_tile: Some(100),
                },
                TileOp {
                    coord: D3D12_TILED_RESOURCE_COORDINATE { X: 32, Y: 1, Z: 0, Subresource: 0 },
                    tiles: 32,
                    heap_tile: Some(132),
                },
                TileOp {
                    coord: D3D12_TILED_RESOURCE_COORDINATE { X: 64, Y: 0, Z: 1, Subresource: 0 },
                    tiles: 32,
                    heap_tile: Some(164),
                },
                TileOp {
                    coord: D3D12_TILED_RESOURCE_COORDINATE { X: 96, Y: 0, Z: 0, Subresource: 1 },
                    tiles: 32,
                    heap_tile: Some(196),
                },
            ],
            &mut s,
        );
        assert_eq!(s.coords.len(), 4, "non-1D regions must never be coalesced");
        assert_eq!(s.sizes.iter().map(|sz| sz.NumTiles).sum::<u32>(), 128);
        assert_eq!(s.counts.iter().sum::<u32>(), 128);
    }
}
