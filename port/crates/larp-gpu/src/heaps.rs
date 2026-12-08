//! Host buffers cut from heaps of ours, for the buffers a frame makes and
//! lets go.
//!
//! A committed buffer is an allocation of the graphics kernel's on
//! Microsoft's runtime (`crate::made`): made and freed every frame by the
//! hundred, they keep the card at paging work. A placed buffer is a piece of
//! a heap that stays: making one maps nothing, and letting it go gives its
//! piece back for the next. vkd3d-proton cuts its buffers so by itself.
//!
//! A piece is whole multiples of 64 KiB, the alignment D3D12 places a
//! buffer on; it is given back when the host destroys the buffer, by a
//! private-data object of the buffer's that the host releases then (as
//! `crate::host`'s `Gone`). The layer lets a buffer go only once the
//! submissions that name it have finished (`crate::host::retire`, a list's
//! reset), so a piece is never taken again while the card may use it.
//!
//! What a piece holds when it is taken again is what the buffer before it
//! held: a committed buffer starts zeroed, a placed one does not. So only
//! buffers whose taker writes every byte it reads later are cut here: upload
//! memory the CPU fills, read-back buffers a copy fills, ray tracing's
//! structures, scratch, decoded inputs, instance arrays and compacted sizes
//! (zeroed by their maker), and a list's indirect arguments. Host copies of
//! title memory, which are read where nothing was written, stay committed
//! (the fed graphics heap's is placed over a heap of its own, new and
//! zeroed: `Host::uav_buffer_in_heap`).
//!
//! A piece may also be taken with no buffer in it ([`Tiles`]): the memory
//! that tiles of a reserved buffer are mapped to, ray tracing's structure
//! memory and positions' pool (`crate::sparse`), whose takers write every
//! byte before it is read too.
//!
//! **Heaps go back.** A piece is taken from the fullest heap that has room
//! for it, so that pieces gather in few heaps and the others empty. A heap
//! with every piece free is released, but for one spare of each kind kept
//! empty for the next buffers: made and let go every frame, they would
//! otherwise make and release a heap at the boundary, also while the card's
//! use is past the layer's target, where it stays on a small card. So
//! memory the reserved buffers give back is the card's again, but for one
//! heap. A heap's number stays its own while it lives (pieces name it); a released
//! one's number is taken by the next heap made. Releasing is safe once every
//! piece is free: a buffer's piece is given back when the host destroys the
//! buffer, and a [`Tiles`] only once no tile is mapped to it and no
//! submission may use it.
//!
//! **The lock.** `POOLS` protects the table of heaps and their free pieces.
//! The driver call that makes a heap is made with no lock held; the heap is
//! installed under the lock afterwards, its number looked for again there
//! ([`take`]). A heap is released after the lock is let go ([`put_back`]).

use std::collections::BTreeMap;
use std::ffi::c_void;
use std::sync::Mutex;
use std::sync::atomic::{AtomicU32, AtomicU64, Ordering};

use windows::Win32::Graphics::Direct3D12::*;
use windows::Win32::Graphics::Dxgi::Common::DXGI_SAMPLE_DESC;
use windows::core::{GUID, HRESULT, IUnknown, Interface};

/// Default heap size and largest placed buffer (larger ones are committed, as before).
const HEAP: u64 = 128 << 20;
const MOST: u64 = 32 << 20;
/// Split `Kind::Card` heap sizes on `< 10 GiB` tuned cards:
/// - `CardSmall` (`len <= 1 MiB`: `64 KiB` RT BLAS, `1 MiB` RT positions, small buffers)
///   uses `16 MiB` heaps so a long-lived `64 KiB` BLAS chunk can never pin a `32 MiB`
///   geometry heap.
/// - `CardLarge` (`len > 1 MiB`: `4 MiB` geometry chunks + buffers up to `32 MiB`)
///   uses `32 MiB` heaps (`8 x 4 MiB` exact fit, `0` extra `CreateCommittedResource`
///   fallbacks for `<= 32 MiB` buffers).
/// - `CardPlaceable` (`Pool::Copies`, `Pool::Bind`): `16 MiB` heaps at
///   `Priority::Normal`, isolated from `Geometry`/`RayTracing` (`Priority::Critical`).
const SMALL_CARD_SMALL_HEAP: u64 = 16 << 20;
const SMALL_CARD_LARGE_HEAP: u64 = 32 << 20;
const SMALL_CARD_MOST: u64 = 32 << 20;
const SMALL_CARD_PLACEABLE_HEAP: u64 = 16 << 20;
const SMALL_CARD_PLACEABLE_MOST: u64 = 16 << 20;
const CARD_SMALL_MAX: u64 = 1 << 20;
const SMALL_CARD_VRAM: u64 = 10 << 30;
/// Internal `POOLS` bucket index for `< 10 GiB` small `CardRequired` pieces (`<= 1 MiB`).
const CARD_SMALL_BUCKET: usize = 4;
/// Internal `POOLS` bucket indices for `< 10 GiB` `CardPlaceable` (`Pool::Copies` / `Pool::Bind`).
const CARD_PLACEABLE_SMALL_BUCKET: usize = 5;
const CARD_PLACEABLE_LARGE_BUCKET: usize = 6;
const POOL_BUCKETS: usize = 7;
/// What a buffer is placed on (`D3D12_DEFAULT_RESOURCE_PLACEMENT_ALIGNMENT`).
const STEP: u64 = 64 << 10;

/// Optional override of `Kind::Card` buffer heap size in MiB (`LARP_CARD_BUFHEAP_MB`,
/// clamped to `16..=128`).
fn env_card_bufheap_mb() -> Option<u64> {
    static MB: std::sync::OnceLock<Option<u64>> = std::sync::OnceLock::new();
    *MB.get_or_init(|| {
        std::env::var("LARP_CARD_BUFHEAP_MB")
            .ok()
            .and_then(|v| v.trim().parse::<u64>().ok())
            .filter(|&mb| mb > 0)
    })
}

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

#[inline]
fn is_placeable_pool(pool: crate::hostmem::Pool) -> bool {
    matches!(pool, crate::hostmem::Pool::Copies | crate::hostmem::Pool::Bind)
}

/// Returns `(pool_bucket, heap_bytes, most_piece_bytes)` for an allocation of
/// `len` bytes of `kind` and `pool`.
fn bucket_and_sizes_for_pool(
    kind: Kind,
    pool: crate::hostmem::Pool,
    len: u64,
    tuned: bool,
    wine: bool,
    physical_vram: u64,
    env_mb: Option<u64>,
) -> (usize, u64, u64) {
    if kind == Kind::Card && tuned {
        if let Some(mb) = env_mb {
            let heap = (mb.clamp(16, 128) & !3).max(16) << 20;
            let most = heap.min(MOST);
            return (Kind::Card as usize, heap, most);
        }
        if !wine && physical_vram > 0 && physical_vram < SMALL_CARD_VRAM {
            if is_placeable_pool(pool) {
                let bucket = if len <= CARD_SMALL_MAX {
                    CARD_PLACEABLE_SMALL_BUCKET
                } else {
                    CARD_PLACEABLE_LARGE_BUCKET
                };
                return (bucket, SMALL_CARD_PLACEABLE_HEAP, SMALL_CARD_PLACEABLE_MOST);
            }
            if len <= CARD_SMALL_MAX {
                return (CARD_SMALL_BUCKET, SMALL_CARD_SMALL_HEAP, SMALL_CARD_MOST);
            }
            return (Kind::Card as usize, SMALL_CARD_LARGE_HEAP, SMALL_CARD_MOST);
        }
    }
    (kind as usize, HEAP, MOST)
}

#[cfg(test)]
fn bucket_and_sizes_for(
    kind: Kind,
    len: u64,
    tuned: bool,
    physical_vram: u64,
    env_mb: Option<u64>,
) -> (usize, u64, u64) {
    bucket_and_sizes_for_pool(
        kind,
        crate::hostmem::Pool::Geometry,
        len,
        tuned,
        false,
        physical_vram,
        env_mb,
    )
}

fn bucket_and_sizes(kind: Kind, pool: crate::hostmem::Pool, len: u64) -> (usize, u64, u64) {
    bucket_and_sizes_for_pool(
        kind,
        pool,
        len,
        crate::cardmem::opt_vram_tune(),
        crate::host::on_wine(),
        adapter_vram(),
        env_card_bufheap_mb(),
    )
}

#[inline]
fn is_card_bucket(bucket: usize) -> bool {
    bucket == Kind::Card as usize
        || bucket == CARD_SMALL_BUCKET
        || bucket == CARD_PLACEABLE_SMALL_BUCKET
        || bucket == CARD_PLACEABLE_LARGE_BUCKET
}

#[inline]
fn is_card_placeable_bucket(bucket: usize) -> bool {
    bucket == CARD_PLACEABLE_SMALL_BUCKET || bucket == CARD_PLACEABLE_LARGE_BUCKET
}

/// Where a buffer's memory is and how it is reached.
#[derive(Clone, Copy, PartialEq, Eq)]
#[repr(usize)]
pub(crate) enum Kind {
    /// The card's memory; shaders may write it.
    Card = 0,
    /// Upload memory, mapped for writing.
    Upload = 1,
    /// Read-back memory.
    ReadBack = 2,
    /// System memory the CPU maps (write-back) and shaders read and write
    /// (`Host::shared_buffer`'s).
    Shared = 3,
}

impl Kind {
    /// Where its heaps lie, for `crate::hostmem`.
    fn place(self) -> crate::hostmem::Place {
        if self == Kind::Card { crate::hostmem::Place::Card } else { crate::hostmem::Place::Pc }
    }
}

struct Heap<H = ID3D12Heap> {
    heap: H,
    /// Total capacity of this heap in bytes (`D3D12_HEAP_DESC::SizeInBytes`).
    size: u64,
    /// Free pieces: offset to length, none touching another.
    free: BTreeMap<u64, u64>,
    /// Their bytes.
    free_bytes: u64,
    /// High-water mark of offsets ever handed out from this heap; bytes at
    /// `offset >= virgin_from` are untouched since `CreateHeap` (OS-zeroed).
    virgin_from: u64,
    /// Current WDDM residency priority applied to this heap.
    priority: crate::residency::Priority,
}

impl<H> Heap<H> {
    fn empty(&self) -> bool {
        self.free_bytes == self.size
    }
}

struct Pool<H = ID3D12Heap> {
    /// By number; `None`: released, the number free for the next heap made.
    heaps: Vec<Option<Heap<H>>>,
    /// Said once: no more heaps of this kind can be made.
    refused: bool,
}

impl<H> Default for Pool<H> {
    fn default() -> Self {
        Self { heaps: Vec::new(), refused: false }
    }
}

impl<H> Pool<H> {
    fn put_back(&mut self, heap: usize, mut at: u64, mut len: u64, drop_spare: bool) -> Option<Heap<H>> {
        let Some(Some(h)) = self.heaps.get_mut(heap) else { return None };
        h.free_bytes += len;
        if let Some((&before, &n)) = h.free.range(..at).next_back()
            && before + n == at
        {
            h.free.remove(&before);
            at = before;
            len += n;
        }
        if let Some(&n) = h.free.get(&(at + len)) {
            h.free.remove(&(at + len));
            len += n;
        }
        h.free.insert(at, len);
        let other_empty = || self.heaps.iter().enumerate().any(|(i, h)| i != heap && h.as_ref().is_some_and(Heap::empty));
        if self.heaps[heap].as_ref().is_some_and(Heap::empty) && (drop_spare || other_empty()) {
            self.heaps[heap].take()
        } else {
            None
        }
    }
}

// SAFETY: D3D12 heaps are free-threaded.
unsafe impl<H: Send> Send for Pool<H> {}

static POOLS: Mutex<[Pool<ID3D12Heap>; POOL_BUCKETS]> = Mutex::new([const {
    Pool { heaps: Vec::new(), refused: false }
}; POOL_BUCKETS]);

/// Buffers placed, buffers given back, pieces lost (a buffer that took no
/// private data), heaps released.
static COUNT: [AtomicU64; 4] = [const { AtomicU64::new(0) }; 4];

fn pools() -> std::sync::MutexGuard<'static, [Pool<ID3D12Heap>; POOL_BUCKETS]> {
    POOLS.lock().unwrap_or_else(|e| e.into_inner())
}

/// A piece of `len` bytes of a heap of `kind` (in `bucket`, newly created
/// heaps sized `heap_bytes`): the heap, its number and the offset. Taken from
/// the fullest heap with a free piece that long (module comment, "Heaps go
/// back"), first fit within it; a heap is made when none has room.
///
/// `POOLS` protects the table only: the heap is made with no lock held, so
/// that a creation (a driver call of up to 128 MiB) never holds up the buffers
/// the host gives back ([`put_back`]) or another take that finds room. The made
/// heap is then installed under the lock, in a free number looked for again
/// (one may have been released meanwhile), with its first piece cut from it.
/// A heap is in `POOLS` only once installed, so nothing cuts from it or
/// releases it before. Two takes short of room at once make a heap each; one
/// that empties goes by the rule for empty heaps, as any other.
#[track_caller]
fn take(device: &ID3D12Device, kind: Kind, bucket: usize, heap_bytes: u64, len: u64) -> Option<(ID3D12Heap, usize, u64, bool)> {
    {
        let mut pools = pools();
        let pool = &mut pools[bucket];
        let fullest = pool
            .heaps
            .iter()
            .enumerate()
            .filter_map(|(i, h)| {
                let h = h.as_ref()?;
                let (&at, &n) = h.free.iter().find(|&(_, &n)| n >= len)?;
                Some((h.free_bytes, i, at, n))
            })
            .min_by_key(|&(free, ..)| free);
        if let Some((_, i, at, n)) = fullest
            && let Some(h) = pool.heaps[i].as_mut()
        {
            h.free.remove(&at);
            if n > len {
                h.free.insert(at + len, n - len);
            }
            h.free_bytes -= len;
            let zeroed = at >= h.virgin_from;
            if at + len > h.virgin_from {
                h.virgin_from = at + len;
            }
            return Some((h.heap.clone(), i, at, zeroed));
        }
        if pool.refused {
            return None;
        }
    }
    let desc = D3D12_HEAP_DESC {
        SizeInBytes: heap_bytes,
        Properties: match kind {
            Kind::Card => D3D12_HEAP_PROPERTIES { Type: D3D12_HEAP_TYPE_DEFAULT, ..Default::default() },
            Kind::Upload => D3D12_HEAP_PROPERTIES { Type: D3D12_HEAP_TYPE_UPLOAD, ..Default::default() },
            Kind::ReadBack => D3D12_HEAP_PROPERTIES { Type: D3D12_HEAP_TYPE_READBACK, ..Default::default() },
            Kind::Shared => D3D12_HEAP_PROPERTIES {
                Type: D3D12_HEAP_TYPE_CUSTOM,
                CPUPageProperty: D3D12_CPU_PAGE_PROPERTY_WRITE_BACK,
                MemoryPoolPreference: D3D12_MEMORY_POOL_L0,
                ..Default::default()
            },
        },
        Alignment: 0,
        Flags: D3D12_HEAP_FLAG_ALLOW_ONLY_BUFFERS,
    };
    let mut heap: Option<ID3D12Heap> = None;
    // SAFETY: plain creation.
    let made = unsafe { device.CreateHeap(&desc, &mut heap) };
    let Some(heap) = made.ok().and(heap) else {
        let mut pools = pools();
        let pool = &mut pools[bucket];
        if !pool.refused {
            pool.refused = true;
            tracing::warn!(kind = kind as usize, bucket, "no heap for placed buffers: buffers of this kind are committed from now on");
        }
        return None;
    };
    crate::made::at("heap of placed buffers", heap_bytes);
    crate::hostmem::heap_of_pieces(kind.place(), heap_bytes);
    let priority = if kind != Kind::Card {
        crate::residency::Priority::Low
    } else if is_card_placeable_bucket(bucket) {
        crate::residency::Priority::Normal
    } else {
        crate::residency::Priority::Critical
    };
    crate::residency::set_heap(device, &heap, priority);
    crate::host::name(&heap, || "a heap of placed buffers".into());
    let mut free = BTreeMap::new();
    if heap_bytes > len {
        free.insert(len, heap_bytes - len);
    }
    let made = Heap {
        heap: heap.clone(),
        size: heap_bytes,
        free,
        free_bytes: heap_bytes - len,
        virgin_from: len,
        priority,
    };
    let mut pools = pools();
    let pool = &mut pools[bucket];
    let number = match pool.heaps.iter().position(Option::is_none) {
        Some(i) => {
            pool.heaps[i] = Some(made);
            i
        }
        None => {
            pool.heaps.push(Some(made));
            pool.heaps.len() - 1
        }
    };
    Some((heap, number, 0, true))
}

/// Gives a placed buffer's piece back ([`put_back`]), counted.
fn give(bucket: usize, heap: usize, at: u64, len: u64) {
    put_back(bucket, heap, at, len);
    COUNT[1].fetch_add(1, Ordering::Relaxed);
}

#[inline]
fn should_drop_spare(
    is_card: bool,
    tuned: bool,
    wine: bool,
    physical_vram: u64,
    tight: bool,
    over_target: bool,
) -> bool {
    is_card
        && tuned
        && !wine
        && physical_vram > 0
        && physical_vram < SMALL_CARD_VRAM
        && (tight || over_target)
}

/// A piece free again: joined with the free pieces beside it. A heap it
/// leaves empty is released unless it is its bucket's spare (module comment,
/// "Heaps go back"), or immediately when `Kind::Card` VRAM use is tight or
/// over target (`cardmem::is_tight` / `cardmem::is_over_target`) on `< 10 GiB`
/// tuned non-Wine cards.
fn put_back(bucket: usize, heap: usize, at: u64, len: u64) {
    let is_card = is_card_bucket(bucket);
    let drop_spare = should_drop_spare(
        is_card,
        crate::cardmem::opt_vram_tune(),
        crate::host::on_wine(),
        adapter_vram(),
        crate::cardmem::is_tight(),
        crate::cardmem::is_over_target(),
    );
    let released = pools()[bucket].put_back(heap, at, len, drop_spare);
    // Dropped outside the lock: the host's release of the heap.
    if let Some(h) = released {
        let place = if is_card { crate::hostmem::Place::Card } else { crate::hostmem::Place::Pc };
        crate::hostmem::heap_of_pieces_gone(place, h.size);
        COUNT[3].fetch_add(1, Ordering::Relaxed);
        drop(h);
    }
}

/// Releases all empty/spare `Kind::Card` heaps immediately and demotes
/// `CardPlaceable` (`Pool::Copies` / `Pool::Bind`) heaps from `Normal` to
/// `Priority::Low` when `over_target` (or `critical`), restoring them to
/// `Priority::Normal` once `!over_target && !critical`. Gated on `< 10 GiB`
/// tuned non-Wine cards; returns the bytes of empty heaps released.
pub(crate) fn trim_for_pressure(device: &ID3D12Device, over_target: bool, critical: bool) -> u64 {
    let vram = adapter_vram();
    if !crate::cardmem::opt_vram_tune()
        || crate::host::on_wine()
        || vram == 0
        || vram >= SMALL_CARD_VRAM
    {
        return 0;
    }
    let target_priority = if over_target || critical {
        crate::residency::Priority::Low
    } else {
        crate::residency::Priority::Normal
    };
    let mut released: Vec<Heap<ID3D12Heap>> = Vec::new();
    let mut retag: Vec<ID3D12Heap> = Vec::new();
    {
        let mut pools = pools();
        for bucket in [
            Kind::Card as usize,
            CARD_SMALL_BUCKET,
            CARD_PLACEABLE_SMALL_BUCKET,
            CARD_PLACEABLE_LARGE_BUCKET,
        ] {
            let pool = &mut pools[bucket];
            let placeable = is_card_placeable_bucket(bucket);
            for slot in &mut pool.heaps {
                if slot.as_ref().is_some_and(Heap::empty) {
                    if let Some(h) = slot.take() {
                        released.push(h);
                    }
                } else if placeable
                    && let Some(h) = slot.as_mut()
                    && h.priority != target_priority
                {
                    retag.push(h.heap.clone());
                    h.priority = target_priority;
                }
            }
        }
    }
    let mut freed = 0u64;
    for h in released {
        freed = freed.saturating_add(h.size);
        crate::hostmem::heap_of_pieces_gone(crate::hostmem::Place::Card, h.size);
        COUNT[3].fetch_add(1, Ordering::Relaxed);
        drop(h);
    }
    if !retag.is_empty() {
        crate::residency::set_heaps_priority(device, &retag, target_priority);
    }
    freed
}

/// The piece a placed buffer lies in, given back when the host destroys the
/// buffer: private data of the buffer, a minimal COM object (its first
/// field the table of `IUnknown`'s three methods). Its bytes are counted in
/// `pool` (`crate::hostmem`) while it is taken.
#[repr(C)]
struct Piece {
    methods: &'static Methods,
    refs: AtomicU32,
    pool: crate::hostmem::Pool,
    kind: Kind,
    bucket: usize,
    heap: usize,
    at: u64,
    len: u64,
}

#[repr(C)]
struct Methods {
    query: unsafe extern "system" fn(*mut c_void, *const GUID, *mut *mut c_void) -> HRESULT,
    add_ref: unsafe extern "system" fn(*mut c_void) -> u32,
    release: unsafe extern "system" fn(*mut c_void) -> u32,
}

static METHODS: Methods = Methods { query: Piece::query, add_ref: Piece::add_ref, release: Piece::release };

/// The key of a [`Piece`] in a buffer's private data.
const KEY: GUID = GUID::from_u128(0x8f3a_2c51_6d0b_4e7a_9c14_5b2e_71d8_a6f3);

impl Piece {
    unsafe extern "system" fn query(this: *mut c_void, iid: *const GUID, out: *mut *mut c_void) -> HRESULT {
        if out.is_null() {
            return windows::Win32::Foundation::E_POINTER;
        }
        // SAFETY: the caller's pointers; `this` is a live `Piece`.
        unsafe {
            if !iid.is_null() && *iid == IUnknown::IID {
                Piece::add_ref(this);
                *out = this;
                return windows::Win32::Foundation::S_OK;
            }
            *out = std::ptr::null_mut();
        }
        windows::Win32::Foundation::E_NOINTERFACE
    }

    unsafe extern "system" fn add_ref(this: *mut c_void) -> u32 {
        // SAFETY: a live `Piece`.
        unsafe { &*this.cast::<Piece>() }.refs.fetch_add(1, Ordering::Relaxed) + 1
    }

    unsafe extern "system" fn release(this: *mut c_void) -> u32 {
        // SAFETY: a live `Piece`.
        let left = unsafe { &*this.cast::<Piece>() }.refs.fetch_sub(1, Ordering::AcqRel) - 1;
        if left == 0 {
            // SAFETY: the last reference: made by `Box::into_raw` in `buffer`.
            let piece = unsafe { Box::from_raw(this.cast::<Piece>()) };
            crate::hostmem::piece_back(piece.pool, piece.kind.place(), piece.len);
            give(piece.bucket, piece.heap, piece.at, piece.len);
        }
        left
    }
}

/// A buffer of `size` bytes of `kind` for `pool`, placed in a heap of ours,
/// starting in `state` with `flags`; `None` where it is too large for one
/// or no heap can be made (the caller makes a committed one, as before).
/// Its bytes are not zeroed.
#[track_caller]
pub(crate) fn buffer(
    device: &ID3D12Device,
    kind: Kind,
    pool: crate::hostmem::Pool,
    size: u64,
    state: D3D12_RESOURCE_STATES,
    flags: D3D12_RESOURCE_FLAGS,
) -> Option<ID3D12Resource> {
    buffer_marked(device, kind, pool, size, state, flags).map(|(b, _)| b)
}

/// Like [`buffer`], also returning whether the backing range is virgin zeroed
/// memory directly from `CreateHeap` (`true`) or recycled from a prior buffer
/// (`false`, caller must overwrite/clear before reading).
#[track_caller]
pub(crate) fn buffer_marked(
    device: &ID3D12Device,
    kind: Kind,
    pool: crate::hostmem::Pool,
    size: u64,
    state: D3D12_RESOURCE_STATES,
    flags: D3D12_RESOURCE_FLAGS,
) -> Option<(ID3D12Resource, bool)> {
    let len = size.max(1).next_multiple_of(STEP);
    let (bucket, heap_bytes, most_bytes) = bucket_and_sizes(kind, pool, len);
    if len > most_bytes {
        return None;
    }
    let (heap, number, at, zeroed) = take(device, kind, bucket, heap_bytes, len)?;
    let desc = D3D12_RESOURCE_DESC {
        Dimension: D3D12_RESOURCE_DIMENSION_BUFFER,
        Width: size.max(1),
        Height: 1,
        DepthOrArraySize: 1,
        MipLevels: 1,
        SampleDesc: DXGI_SAMPLE_DESC { Count: 1, Quality: 0 },
        Layout: D3D12_TEXTURE_LAYOUT_ROW_MAJOR,
        Flags: flags,
        ..Default::default()
    };
    let mut made: Option<ID3D12Resource> = None;
    // SAFETY: a heap of ours and a piece of it nothing else lies in.
    let placed = unsafe { device.CreatePlacedResource(&heap, at, &desc, state, None, &mut made) };
    let Some(buffer) = placed.as_ref().ok().and(made) else {
        give(bucket, number, at, len);
        static SAID: std::sync::Once = std::sync::Once::new();
        SAID.call_once(|| {
            tracing::warn!(
                error = ?placed.err(),
                size,
                kind = kind as usize,
                "a buffer could not be placed in a heap of ours: committed instead (said once)"
            );
        });
        return None;
    };
    let piece = Box::into_raw(Box::new(Piece {
        methods: &METHODS,
        refs: AtomicU32::new(1),
        pool,
        kind,
        bucket,
        heap: number,
        at,
        len,
    }));
    // SAFETY: a COM object of ours, its first field its method table; the
    // `IUnknown` made here owns the reference it was made with.
    let unknown = unsafe { IUnknown::from_raw(piece.cast()) };
    // SAFETY: a plain call on a live buffer; the host takes a reference of
    // its own, and releases it when it destroys the buffer.
    if unsafe { buffer.SetPrivateDataInterface(&KEY, &unknown) }.is_err() {
        // The piece is given back when `unknown` goes, right here: keep it
        // out of the heap instead, so that nothing else is placed in it
        // while this buffer lives.
        std::mem::forget(unknown);
        COUNT[2].fetch_add(1, Ordering::Relaxed);
    }
    // Counted while taken; a lost piece stays counted, as it stays taken.
    crate::hostmem::piece(pool, kind.place(), len);
    COUNT[0].fetch_add(1, Ordering::Relaxed);
    Some((buffer, zeroed))
}

/// A piece of a heap of ours with no buffer placed in it: memory that tiles of a reserved
/// resource are mapped to (`crate::sparse`). Counted in its pool (`crate::hostmem`) while it is
/// held, and given back when it is dropped: its holder drops it only once no tile is mapped to
/// it and no submission that may use it is running, so a piece is never another buffer's while
/// the card may reach it through a mapping.
/// A piece that was one buffer's is another's only in a later submission: D3D12 needs no
/// aliasing barrier there ("the synchronization definition of ExecuteCommandLists is equivalent
/// to an aliasing barrier", `CreatePlacedResource`), and a buffer needs no initialization.
pub(crate) struct Tiles {
    heap: ID3D12Heap,
    number: usize,
    at: u64,
    len: u64,
    kind: Kind,
    bucket: usize,
    pool: crate::hostmem::Pool,
}

// SAFETY: D3D12 heaps are free-threaded.
unsafe impl Send for Tiles {}
// SAFETY: as above.
unsafe impl Sync for Tiles {}

impl Tiles {
    /// The heap it lies in.
    pub(crate) fn heap(&self) -> &ID3D12Heap {
        &self.heap
    }

    /// Its offset in the heap, in bytes (on 64 KiB, a tile's size).
    pub(crate) fn at(&self) -> u64 {
        self.at
    }
}

impl Drop for Tiles {
    fn drop(&mut self) {
        crate::hostmem::piece_back(self.pool, self.kind.place(), self.len);
        put_back(self.bucket, self.number, self.at, self.len);
    }
}

/// A piece of `len` bytes (whole 64 KiB tiles, at most the largest piece a buffer is cut from)
/// of a heap of `kind` for `pool`, with no buffer in it; `None` where it is larger or no heap
/// has room and none can be made.
pub(crate) fn tiles(device: &ID3D12Device, kind: Kind, pool: crate::hostmem::Pool, len: u64) -> Option<Tiles> {
    if len == 0 || !len.is_multiple_of(STEP) {
        return None;
    }
    let (bucket, heap_bytes, most_bytes) = bucket_and_sizes(kind, pool, len);
    if len > most_bytes {
        return None;
    }
    let (heap, number, at, _) = take(device, kind, bucket, heap_bytes, len)?;
    crate::hostmem::piece(pool, kind.place(), len);
    Some(Tiles { heap, number, at, len, kind, bucket, pool })
}

/// For the line of `crate::made`: buffers placed and given back since the
/// start, pieces lost, heaps held, heaps released since the start.
pub(crate) fn counts() -> [u64; 5] {
    let heaps = pools().iter().map(|p| p.heaps.iter().flatten().count() as u64).sum();
    [
        COUNT[0].load(Ordering::Relaxed),
        COUNT[1].load(Ordering::Relaxed),
        COUNT[2].load(Ordering::Relaxed),
        heaps,
        COUNT[3].load(Ordering::Relaxed),
    ]
}

#[cfg(test)]
mod tests {
    use std::collections::BTreeMap;

    use super::{
        CARD_PLACEABLE_LARGE_BUCKET, CARD_PLACEABLE_SMALL_BUCKET, CARD_SMALL_BUCKET, HEAP, Heap, Kind, MOST,
        Pool, SMALL_CARD_LARGE_HEAP, SMALL_CARD_MOST, SMALL_CARD_PLACEABLE_HEAP, SMALL_CARD_PLACEABLE_MOST,
        SMALL_CARD_SMALL_HEAP, bucket_and_sizes_for, bucket_and_sizes_for_pool, is_card_bucket,
        is_card_placeable_bucket, should_drop_spare,
    };
    use crate::hostmem::Pool as MemPool;

    #[test]
    fn card_heap_sizes_split_small_and_large_on_8gb_and_preserve_pc_and_large_cards() {
        const KIB: u64 = 1 << 10;
        const MIB: u64 = 1 << 20;
        const GIB: u64 = 1 << 30;
        // 8 GB-class tuned card splits CardSmall (<= 1 MiB -> 16 MiB heaps) from
        // CardLarge (> 1 MiB -> 32 MiB heaps, up to 32 MiB pieces).
        assert_eq!(
            bucket_and_sizes_for(Kind::Card, 64 * KIB, true, 7895 * MIB, None),
            (CARD_SMALL_BUCKET, SMALL_CARD_SMALL_HEAP, SMALL_CARD_MOST)
        );
        assert_eq!(
            bucket_and_sizes_for(Kind::Card, 1 * MIB, true, 7895 * MIB, None),
            (CARD_SMALL_BUCKET, 16 * MIB, 32 * MIB)
        );
        assert_eq!(
            bucket_and_sizes_for(Kind::Card, 4 * MIB, true, 7895 * MIB, None),
            (Kind::Card as usize, SMALL_CARD_LARGE_HEAP, SMALL_CARD_MOST)
        );
        assert_eq!(
            bucket_and_sizes_for(Kind::Card, 32 * MIB, true, 7895 * MIB, None),
            (Kind::Card as usize, 32 * MIB, 32 * MIB)
        );
        assert!(is_card_bucket(Kind::Card as usize));
        assert!(is_card_bucket(CARD_SMALL_BUCKET));
        assert!(!is_card_bucket(Kind::Upload as usize));

        // PC RAM heaps stay 128 / 32 MiB in their own buckets even on 8 GB cards.
        assert_eq!(bucket_and_sizes_for(Kind::Upload, 64 * KIB, true, 7895 * MIB, None), (Kind::Upload as usize, HEAP, MOST));
        assert_eq!(bucket_and_sizes_for(Kind::ReadBack, 64 * KIB, true, 7895 * MIB, None), (Kind::ReadBack as usize, HEAP, MOST));
        assert_eq!(bucket_and_sizes_for(Kind::Shared, 4 * MIB, true, 7895 * MIB, None), (Kind::Shared as usize, HEAP, MOST));

        // >= 10 GiB or untuned or unknown VRAM stays unified 128 / 32 MiB.
        assert_eq!(bucket_and_sizes_for(Kind::Card, 64 * KIB, true, 12 * GIB, None), (Kind::Card as usize, HEAP, MOST));
        assert_eq!(bucket_and_sizes_for(Kind::Card, 64 * KIB, false, 7895 * MIB, None), (Kind::Card as usize, HEAP, MOST));
        assert_eq!(bucket_and_sizes_for(Kind::Card, 64 * KIB, true, 0, None), (Kind::Card as usize, HEAP, MOST));

        // Explicit `LARP_CARD_BUFHEAP_MB` override uses unified Card bucket clamped to 16..=128 MiB.
        assert_eq!(bucket_and_sizes_for(Kind::Card, 64 * KIB, true, 7895 * MIB, Some(64)), (Kind::Card as usize, 64 * MIB, 32 * MIB));
        assert_eq!(bucket_and_sizes_for(Kind::Card, 4 * MIB, true, 7895 * MIB, Some(128)), (Kind::Card as usize, 128 * MIB, 32 * MIB));
        assert_eq!(bucket_and_sizes_for(Kind::Card, 64 * KIB, true, 7895 * MIB, Some(8)), (Kind::Card as usize, 16 * MIB, 16 * MIB));
        assert_eq!(bucket_and_sizes_for(Kind::Card, 4 * MIB, true, 7895 * MIB, Some(256)), (Kind::Card as usize, 128 * MIB, 32 * MIB));
    }

    #[test]
    fn card_placeable_buckets_isolate_copies_and_bind_from_geometry_and_rt() {
        const KIB: u64 = 1 << 10;
        const MIB: u64 = 1 << 20;
        const GIB: u64 = 1 << 30;
        let vram_8g = 7895 * MIB;

        // Placeable pools (`Copies` / `Bind`) use 16 MiB blocks in their own
        // isolated buckets, never sharing a heap with `Geometry` / `RayTracing`.
        for pool in [MemPool::Copies, MemPool::Bind] {
            let small = bucket_and_sizes_for_pool(Kind::Card, pool, 64 * KIB, true, false, vram_8g, None);
            assert_eq!(small, (CARD_PLACEABLE_SMALL_BUCKET, SMALL_CARD_PLACEABLE_HEAP, SMALL_CARD_PLACEABLE_MOST));
            assert!(is_card_bucket(small.0));
            assert!(is_card_placeable_bucket(small.0));

            let large = bucket_and_sizes_for_pool(Kind::Card, pool, 4 * MIB, true, false, vram_8g, None);
            assert_eq!(large, (CARD_PLACEABLE_LARGE_BUCKET, SMALL_CARD_PLACEABLE_HEAP, SMALL_CARD_PLACEABLE_MOST));
            assert!(is_card_bucket(large.0));
            assert!(is_card_placeable_bucket(large.0));
        }

        // Required pools (`Geometry` / `RayTracing`) stay in Critical buckets.
        for pool in [MemPool::Geometry, MemPool::RayTracing] {
            let small = bucket_and_sizes_for_pool(Kind::Card, pool, 64 * KIB, true, false, vram_8g, None);
            assert_eq!(small, (CARD_SMALL_BUCKET, SMALL_CARD_SMALL_HEAP, SMALL_CARD_MOST));
            assert!(!is_card_placeable_bucket(small.0));

            let large = bucket_and_sizes_for_pool(Kind::Card, pool, 4 * MIB, true, false, vram_8g, None);
            assert_eq!(large, (Kind::Card as usize, SMALL_CARD_LARGE_HEAP, SMALL_CARD_MOST));
            assert!(!is_card_placeable_bucket(large.0));
        }

        // Wine, >= 10 GiB, or untuned cards keep unified 128 MiB Card bucket.
        for (tuned, wine, vram) in [
            (true, true, vram_8g),
            (true, false, 12 * GIB),
            (false, false, vram_8g),
        ] {
            assert_eq!(
                bucket_and_sizes_for_pool(Kind::Card, MemPool::Copies, 64 * KIB, tuned, wine, vram, None),
                (Kind::Card as usize, HEAP, MOST)
            );
        }
    }

    #[test]
    fn put_back_drops_spare_card_heap_when_tight() {
        const MIB: u64 = 1 << 20;
        const GIB: u64 = 1 << 30;
        let vram_8g = 7895 * MIB;

        assert!(!should_drop_spare(true, true, false, vram_8g, false, false));
        assert!(should_drop_spare(true, true, false, vram_8g, true, false));
        assert!(should_drop_spare(true, true, false, vram_8g, false, true));
        assert!(!should_drop_spare(false, true, false, vram_8g, true, true));
        assert!(!should_drop_spare(true, false, false, vram_8g, true, true));
        // >= 10 GiB, unknown VRAM, and Wine/Proton never drop the spare heap.
        assert!(!should_drop_spare(true, true, false, 12 * GIB, true, true));
        assert!(!should_drop_spare(true, true, false, 0, true, true));
        assert!(!should_drop_spare(true, true, true, vram_8g, true, true));

        let size = 16 << 20;
        let make_heap = |id: u32| Heap {
            heap: id,
            size,
            free: BTreeMap::new(),
            free_bytes: 0,
            virgin_from: size,
            priority: crate::residency::Priority::Normal,
        };

        // Not tight and not over target: single empty heap is retained as spare.
        let mut pool = Pool { heaps: vec![Some(make_heap(1))], refused: false };
        let drop_spare = should_drop_spare(true, true, false, vram_8g, false, false);
        assert!(pool.put_back(0, 0, size, drop_spare).is_none());
        assert!(pool.heaps[0].as_ref().is_some_and(Heap::empty));

        // Tight mode (`over_target=false`, `tight=true`) on 8 GB tuned non-Wine: released immediately.
        let mut pool_tight = Pool { heaps: vec![Some(make_heap(2))], refused: false };
        let drop_spare_tight = should_drop_spare(true, true, false, vram_8g, true, false);
        let released = pool_tight.put_back(0, 0, size, drop_spare_tight);
        assert_eq!(released.map(|h| h.heap), Some(2));
        assert!(pool_tight.heaps[0].is_none());

        // >= 10 GiB and Wine preserve the spare heap even when tight and over_target.
        for (wine, vram) in [(false, 12 * GIB), (true, vram_8g)] {
            let mut pool_preserved = Pool { heaps: vec![Some(make_heap(3))], refused: false };
            let drop_preserved = should_drop_spare(true, true, wine, vram, true, true);
            assert!(pool_preserved.put_back(0, 0, size, drop_preserved).is_none());
            assert!(pool_preserved.heaps[0].as_ref().is_some_and(Heap::empty));
        }
    }
}
