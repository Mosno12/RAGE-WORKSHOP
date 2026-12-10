//! Host textures for the textures the title places, cut from heaps that
//! stay.
//!
//! A committed texture is an allocation of the graphics kernel's on
//! Microsoft's runtime, and the title places textures by the thousand a
//! second while it streams: a capture of a drive had 171,774 of them in
//! 150 s at 0.31 ms each on the title's render thread, 72% of the time of
//! its long frames. A texture placed in a heap that
//! is there already asks the kernel for nothing.
//!
//! The heaps and their pieces are D3D12 Memory Allocator's (`d3d12ma/`,
//! built by `build.rs`), behind the functions here: heaps of [`BLOCK`]
//! bytes in two pools of the layer's, by what they may hold
//! (`d3d12ma/shim.cpp` has why the pools are the layer's and their heaps of
//! one size), and a piece taken back when the host destroys the texture
//! placed in it (the piece is the texture's private data).
//!
//! Whether a heap may be made for a texture is the budget's word
//! (`crate::cardmem::may_grow`): while the card's use with one more heap is
//! at or under the target, it may; from there a texture takes free space of
//! the heaps there are, which `crate::mips` holds free by dropping kept
//! textures. A texture that finds no room there has a heap made all the
//! same, counted: it is one the title shows. A texture larger than a heap
//! has a heap of its own, counted.
//!
//! A texture that takes 128 KiB or less at the default 64 KiB is placed
//! on 4 KiB instead where the host allows it and it then takes less
//! (`d3d12ma/shim.cpp` `on_4k`): the title streams tens of thousands of
//! textures smaller than 64 KiB, and at the default each takes that. They
//! have heaps of their own, so that their coming and going leaves the
//! larger textures' heaps whole spaces.
//! Counted with the budget's line (`crate::cardmem`).
//!
//! The layer lets a texture go only once the submissions that name
//! it have finished, so a piece is not taken again while the card may use
//! it. A piece holds what the texture before it held: the levels a
//! placement shows are uploaded before they are read
//! (`crate::texevents`).

use std::ffi::c_void;
use std::sync::OnceLock;
use std::sync::atomic::{AtomicU8, AtomicU64, Ordering::Relaxed};

use windows::Win32::Graphics::Direct3D12::{D3D12_RESOURCE_DESC, D3D12_RESOURCE_STATES, ID3D12Heap, ID3D12Resource};
use windows::Win32::Graphics::Dxgi::{CreateDXGIFactory2, DXGI_CREATE_FACTORY_FLAGS, IDXGIAdapter, IDXGIFactory4};
use windows::core::{HRESULT, Interface};

unsafe extern "C" {
    fn larp_d3d12ma_create(
        device: *mut c_void,
        adapter: *mut c_void,
        block_main: u64,
        block_target: u64,
        block_small: u64,
        block_compact: u64,
        min_memory_strategy: i32,
        residency_priority: i32,
        reap_heap: Option<unsafe extern "C" fn(*mut c_void)>,
        heaps: *mut *mut c_void,
    ) -> HRESULT;
    fn larp_d3d12ma_set_tight(heaps: *mut c_void, tight: i32);
    fn larp_d3d12ma_set_streamed_priority(heaps: *mut c_void, priority: u32);
    fn larp_d3d12ma_trim_empty(heaps: *mut c_void);
    fn larp_d3d12ma_texture(
        heaps: *mut c_void,
        device: *mut c_void,
        desc: *const D3D12_RESOURCE_DESC,
        state: i32,
        grow: i32,
        texture: *mut *mut c_void,
        bytes: *mut u64,
        how: *mut u32,
        saved: *mut u64,
    ) -> HRESULT;
    fn larp_d3d12ma_bytes(heaps: *mut c_void, all: *mut u64, taken: *mut u64);
    fn larp_d3d12ma_blocks(heaps: *mut c_void, count: *mut u64, bytes: *mut u64);
}

/// Default heap block size on >= 10 GiB cards (or when `LARP_OPT_VRAM_TUNE=0`).
pub(crate) const BLOCK: u64 = 64 << 20;

/// Active main-pool block size chosen at allocator creation.
static ACTIVE_BLOCK: AtomicU64 = AtomicU64::new(BLOCK);

/// Active main-pool heap block size, in bytes.
pub(crate) fn block_size() -> u64 {
    ACTIVE_BLOCK.load(Relaxed)
}

/// Selects `[main, target, small_4k]` heap block sizes: `8/8/4 MiB` blocks
/// on `< 10 GiB` tuned cards (both native Windows and Wine/Proton) keep
/// `2048x2048` BC7/RGBA mip chains (`2.67-5.33 MiB`) inside pooled blocks
/// instead of overflowing into per-texture `OWN_HEAP` (`CreateCommittedResource`
/// / `DestroyHeap` storms), while `>= 10 GiB` or untuned cards preserve `64 MiB`.
fn pool_block_sizes(physical_vram: u64, tuned: bool, _wine: bool, env_mb: Option<u64>) -> [u64; 3] {
    if let Some(mb) = env_mb {
        let main = (mb.clamp(2, 256) & !1).max(2) << 20;
        let aux = (main / 2).clamp(2 << 20, 64 << 20);
        return [main, aux, aux];
    }
    if tuned && physical_vram > 0 && physical_vram < (10 << 30) {
        [8 << 20, 8 << 20, 4 << 20]
    } else {
        [BLOCK, BLOCK, BLOCK]
    }
}

/// Selects the optional 4 MiB compact overflow pool block size used on `< 10 GiB`
/// tuned cards when `!grow` and `pool[0]` is fragmented (0 disables).
///
/// Note on `D3D12MA::Pool::BeginDefragmentation`: live `Hosted` textures are held
/// in immutable `OnceLock<Option<ID3D12Resource>>` slots shared across multiple
/// handles, shader-visible descriptor heap entries, and in-flight graphics/compute
/// command lists without a reverse allocation -> `Hosted` -> descriptor-slot map.
/// Relocating live resources via GPU `CopyResource` without a full synchronized
/// descriptor-rebind barrier would risk D3D12 use-after-free hazards. Instead,
/// this 4 MiB compact overflow pool + empty-block trimming + streamed pool
/// residency demotion (`pool[0]`/`pool[2]`/`pool[3]` -> `Low`, `pool[1]` RT/DS
/// kept `High`) reclaims fragmented VRAM safely with zero GPU hazards.
fn compact_overflow_block_size(main_block: u64, physical_vram: u64, tuned: bool, defrag_enabled: bool) -> u64 {
    const COMPACT: u64 = 4 << 20;
    if defrag_enabled && tuned && physical_vram > 0 && physical_vram < (10 << 30) && main_block > COMPACT {
        COMPACT
    } else {
        0
    }
}

fn env_texheap_defrag_on() -> bool {
    std::env::var("LARP_TEXHEAP_DEFRAG")
        .ok()
        .map(|v| v.trim().to_owned())
        .is_none_or(|v| {
            v != "0"
                && !v.eq_ignore_ascii_case("off")
                && !v.eq_ignore_ascii_case("false")
                && !v.eq_ignore_ascii_case("no")
        })
}

fn env_block_mb() -> Option<u64> {
    std::env::var("LARP_TEXHEAP_BLOCK_MB")
        .ok()
        .and_then(|v| v.trim().parse::<u64>().ok())
        .filter(|&mb| mb > 0)
}

struct ReapHeap(*mut c_void);
// SAFETY: `ID3D12Heap` is free-threaded and D3D12MA hands over exclusive
// ownership of the final COM reference only after every placed resource in the
// block has been destroyed after GPU completion.
unsafe impl Send for ReapHeap {}

fn heap_reaper_tx() -> Option<&'static std::sync::mpsc::Sender<ReapHeap>> {
    static TX: OnceLock<Option<std::sync::mpsc::Sender<ReapHeap>>> = OnceLock::new();
    TX.get_or_init(|| {
        let (tx, rx) = std::sync::mpsc::channel::<ReapHeap>();
        std::thread::Builder::new()
            .name("larp-texheap-reaper".into())
            .spawn(move || {
                larp_core::cpu::pin_background_thread_normal("texheap-reaper");
                while let Ok(ReapHeap(ptr)) = rx.recv() {
                    // SAFETY: final owned `ID3D12Heap` reference from D3D12MA.
                    let _ = unsafe { ID3D12Heap::from_raw(ptr) };
                }
            })
            .ok()
            .map(|_| tx)
    })
    .as_ref()
}

unsafe extern "C" fn reap_heap_cb(heap: *mut c_void) {
    if heap.is_null() {
        return;
    }
    if let Some(tx) = heap_reaper_tx()
        && tx.send(ReapHeap(heap)).is_ok()
    {
        return;
    }
    // SAFETY: fallback inline release of the final owned `ID3D12Heap` reference.
    let _ = unsafe { ID3D12Heap::from_raw(heap) };
}

/// The allocator and its pools (the shim's `Heaps`), kept for the run.
struct Allocator(*mut c_void);
// SAFETY: D3D12 Memory Allocator's allocator is made for use from any
// thread (its own locks).
unsafe impl Send for Allocator {}
// SAFETY: as above.
unsafe impl Sync for Allocator {}

static ALLOCATOR: OnceLock<Option<Allocator>> = OnceLock::new();

fn allocator(host: &crate::host::Host) -> Option<&'static Allocator> {
    ALLOCATOR
        .get_or_init(|| {
            let tuned = crate::cardmem::opt_vram_tune();
            let wine = crate::host::on_wine();
            let vram = host.adapter_memory();
            let blocks = pool_block_sizes(vram, tuned, wine, env_block_mb());
            let compact = compact_overflow_block_size(blocks[0], vram, tuned, env_texheap_defrag_on());
            let res_prio = crate::residency::enabled();
            ACTIVE_BLOCK.store(blocks[0], Relaxed);
            let reaper: Option<unsafe extern "C" fn(*mut c_void)> = tuned.then_some(reap_heap_cb);
            // SAFETY: plain queries and object creation; the allocator
            // holds the device and the adapter it is given.
            let made = unsafe {
                (|| -> windows::core::Result<Allocator> {
                    let adapter: IDXGIAdapter = CreateDXGIFactory2::<IDXGIFactory4>(DXGI_CREATE_FACTORY_FLAGS(0))?
                        .EnumAdapterByLuid(host.device.GetAdapterLuid())?;
                    let mut allocator = std::ptr::null_mut();
                    larp_d3d12ma_create(
                        host.device.as_raw(),
                        adapter.as_raw(),
                        blocks[0],
                        blocks[1],
                        blocks[2],
                        compact,
                        i32::from(tuned),
                        i32::from(res_prio),
                        reaper,
                        &mut allocator,
                    )
                    .ok()?;
                    Ok(Allocator(allocator))
                })()
            };
            match made {
                Ok(allocator) => {
                    tracing::info!(
                        "placed textures: host textures cut from D3D12 Memory Allocator's heaps of {}/{}/{}/{} MB \
                         (main/rt/4k/compact) in the layer's pools (min_mem={tuned}, residency={res_prio}, async_heap_reap={tuned}), \
                         a heap made while the card's budget allows",
                        blocks[0] >> 20,
                        blocks[1] >> 20,
                        blocks[2] >> 20,
                        compact >> 20,
                    );
                    Some(allocator)
                }
                Err(e) => {
                    tracing::error!(error = %e, "placed textures: no allocator for their host textures: none is made");
                    None
                }
            }
        })
        .as_ref()
}

/// Updates D3D12MA's lock-free budget-tight hint so empty heaps are released
/// immediately when card VRAM nears or exceeds target.
pub(crate) fn set_budget_tight(tight: bool) {
    if let Some(Some(allocator)) = ALLOCATOR.get() {
        // SAFETY: the allocator is live for the run; single atomic store.
        unsafe { larp_d3d12ma_set_tight(allocator.0, i32::from(tight)) };
    }
}

const STREAMED_PRIO_NORMAL: u8 = 0;
const STREAMED_PRIO_LOW: u8 = 1;
static STREAMED_PRIO: AtomicU8 = AtomicU8::new(STREAMED_PRIO_NORMAL);

/// Trims any cached empty D3D12MA blocks immediately under VRAM pressure and
/// demotes streamed texture pools (`pool[0]`, `pool[2]`, `pool[3]`) to
/// `Priority::Low` when `critical`, restoring to `Priority::Normal` once
/// critical pressure clears. `pool[1]` (RT/DS targets) always stays `High`.
pub(crate) fn trim_for_pressure(over_target: bool, critical: bool) {
    let Some(Some(allocator)) = ALLOCATOR.get() else {
        return;
    };
    if over_target || critical {
        // SAFETY: the allocator is live for the run.
        unsafe { larp_d3d12ma_trim_empty(allocator.0) };
    }
    if !crate::residency::enabled() {
        return;
    }
    let want = if critical { STREAMED_PRIO_LOW } else { STREAMED_PRIO_NORMAL };
    if STREAMED_PRIO.swap(want, Relaxed) != want {
        let prio = if critical {
            crate::residency::Priority::Low.raw().0 as u32
        } else {
            crate::residency::Priority::Normal.raw().0 as u32
        };
        // SAFETY: the allocator is live for the run.
        unsafe { larp_d3d12ma_set_streamed_priority(allocator.0, prio) };
    }
}

/// A host texture of `desc` (the host's layout) in `state`, placed in a
/// piece of a heap of the allocator's (module comment: whether one may be
/// made for it). `None`, said once, if the allocator or the host refuses
/// it.
#[track_caller]
pub(crate) fn texture(
    host: &crate::host::Host,
    desc: *const D3D12_RESOURCE_DESC,
    state: D3D12_RESOURCE_STATES,
) -> Option<ID3D12Resource> {
    let allocator = allocator(host)?;
    let mut texture = std::ptr::null_mut();
    let (mut bytes, mut how, mut saved) = (0u64, 0u32, 0u64);
    let grow = crate::cardmem::may_grow(block_size());
    // SAFETY: the allocator and the device are live; `desc` is a whole
    // description the caller holds; the out pointers are ours.
    let made = unsafe {
        larp_d3d12ma_texture(
            allocator.0,
            host.device.as_raw(),
            desc,
            state.0,
            grow.into(),
            &mut texture,
            &mut bytes,
            &mut how,
            &mut saved,
        )
    };
    if made.is_err() || texture.is_null() {
        static SAID: std::sync::Once = std::sync::Once::new();
        SAID.call_once(|| {
            tracing::error!(
                error = %windows::core::Error::from(made),
                bytes,
                "placed textures: a host texture could not be placed in a heap: none is made (said once)"
            );
        });
        return None;
    }
    match how & 3 {
        1 => crate::cardmem::add(crate::cardmem::PAST_TARGET, 1),
        2 => crate::cardmem::add(crate::cardmem::OWN_HEAP, 1),
        _ => {}
    }
    crate::cardmem::add(crate::cardmem::PLACED, 1);
    if how & 4 != 0 {
        crate::cardmem::add(crate::cardmem::PLACED_SMALL, 1);
        crate::cardmem::add(crate::cardmem::PLACED_SMALL_SAVED, saved);
    }
    crate::made::at("texture placed in a heap", bytes);
    // SAFETY: a reference the call gave us.
    Some(unsafe { ID3D12Resource::from_raw(texture) })
}

/// The bytes of the heaps on the card and, of them, those in pieces taken
/// (the allocator's own counts); `None` before the first texture. A piece
/// given back is free space of its heap, for the next texture: the heap
/// itself goes back to the system only when it is empty, so letting
/// textures go lowers the second figure and, as a rule, not the card's
/// memory in use.
pub(crate) fn bytes() -> Option<[u64; 2]> {
    let allocator = ALLOCATOR.get()?.as_ref()?;
    let (mut heaps, mut taken) = (0u64, 0u64);
    // SAFETY: the allocator is live for the run; the out pointers are ours.
    unsafe { larp_d3d12ma_bytes(allocator.0, &mut heaps, &mut taken) };
    Some([heaps, taken])
}

/// The pools' heaps, their count and bytes, and the bytes of all the
/// allocator's heaps (the rest are heaps of one texture); `None` before
/// the first texture. A pass over the heaps: for a line, not a frame.
pub(crate) fn blocks() -> Option<[u64; 3]> {
    let allocator = ALLOCATOR.get()?.as_ref()?;
    let (mut count, mut pooled, mut all, mut taken) = (0u64, 0u64, 0u64, 0u64);
    // SAFETY: the allocator is live for the run; the out pointers are ours.
    unsafe {
        larp_d3d12ma_blocks(allocator.0, &mut count, &mut pooled);
        larp_d3d12ma_bytes(allocator.0, &mut all, &mut taken);
    }
    Some([count, pooled, all])
}

/// Snapshot of `[pooled, taken, count, own_heap_bytes]` across D3D12MA pools
/// and single-texture heaps (`[0; 4]` before the first placed texture).
#[allow(dead_code)]
pub(crate) fn stats_snapshot() -> [u64; 4] {
    let Some(Some(allocator)) = ALLOCATOR.get() else {
        return [0; 4];
    };
    let (mut count, mut pooled, mut all, mut taken) = (0u64, 0u64, 0u64, 0u64);
    // SAFETY: the allocator is live for the run; the out pointers are ours.
    unsafe {
        larp_d3d12ma_blocks(allocator.0, &mut count, &mut pooled);
        larp_d3d12ma_bytes(allocator.0, &mut all, &mut taken);
    }
    [pooled, taken, count, all.saturating_sub(pooled)]
}

#[cfg(test)]
mod tests {
    use super::{BLOCK, pool_block_sizes, stats_snapshot};

    #[test]
    fn pool_block_sizes_tune_for_8gb_and_respect_overrides() {
        const GIB: u64 = 1 << 30;
        const MIB: u64 = 1 << 20;
        assert_eq!(pool_block_sizes(7895 * MIB, true, false, None), [8 * MIB, 8 * MIB, 4 * MIB]);
        assert_eq!(pool_block_sizes(7895 * MIB, true, true, None), [8 * MIB, 8 * MIB, 4 * MIB]);
        assert_eq!(pool_block_sizes(7895 * MIB, false, false, None), [BLOCK, BLOCK, BLOCK]);
        assert_eq!(pool_block_sizes(12 * GIB, true, false, None), [BLOCK, BLOCK, BLOCK]);
        assert_eq!(pool_block_sizes(10 * GIB, true, false, None), [BLOCK, BLOCK, BLOCK]);
        assert_eq!(pool_block_sizes(0, true, false, None), [BLOCK, BLOCK, BLOCK]);
        assert_eq!(pool_block_sizes(7895 * MIB, true, false, Some(48)), [48 * MIB, 24 * MIB, 24 * MIB]);
        assert_eq!(pool_block_sizes(7895 * MIB, true, false, Some(8)), [8 * MIB, 4 * MIB, 4 * MIB]);
        assert_eq!(pool_block_sizes(7895 * MIB, true, false, Some(4)), [4 * MIB, 2 * MIB, 2 * MIB]);
        assert_eq!(pool_block_sizes(7895 * MIB, true, false, Some(2)), [2 * MIB, 2 * MIB, 2 * MIB]);
        assert_eq!(pool_block_sizes(7895 * MIB, true, false, Some(1)), [2 * MIB, 2 * MIB, 2 * MIB]);
        assert_eq!(pool_block_sizes(7895 * MIB, true, false, Some(256)), [256 * MIB, 64 * MIB, 64 * MIB]);
    }

    #[test]
    fn stats_snapshot_defaults_to_zeros_before_allocator_init() {
        assert_eq!(stats_snapshot(), [0, 0, 0, 0]);
    }

    #[test]
    fn compact_overflow_pool_enables_4mib_blocks_only_on_small_tuned_cards() {
        use super::compact_overflow_block_size;

        const MIB: u64 = 1 << 20;
        const GIB: u64 = 1 << 30;
        assert_eq!(compact_overflow_block_size(8 * MIB, 7895 * MIB, true, true), 4 * MIB);
        assert_eq!(compact_overflow_block_size(8 * MIB, 7895 * MIB, true, false), 0);
        assert_eq!(compact_overflow_block_size(8 * MIB, 7895 * MIB, false, true), 0);
        assert_eq!(compact_overflow_block_size(4 * MIB, 7895 * MIB, true, true), 0);
        assert_eq!(compact_overflow_block_size(64 * MIB, 12 * GIB, true, true), 0);
    }
}
