//! Host copies of memory the GPU owns outside the title's alias pool
//! (`crate::shadow`'s owned copies), placed in heaps shared by many.
//!
//! Each such copy was a committed buffer of its own. Making one is a call
//! into the kernel, 1 to 3 ms on an RTX 5060, on the title's render thread
//! that binds the view asking for it. A frame reset made about 210 of them
//! in one frame (190 to 370 ms of the reset's stall), and the world's entry
//! 2,320 (640 ms). Placing a buffer in a heap made already takes
//! microseconds.
//!
//! A copy is placed at the next free offset of the heap made last, and a
//! range is never placed twice: a heap is zeroed when it is made, so a copy
//! starts with zeroed bytes, as a committed buffer did. When a copy does not
//! fit, a new heap is made and the last one is let go here: each placed copy
//! holds its heap (`crate::poolheap::hold`), so a heap goes with the last
//! copy in it, after the card is done with that copy. A copy larger than
//! [`LARGEST`] is committed as before, and so is one whose heap or placement
//! the host refuses.
//!
//! **What heaps keep.** A copy that lives on keeps its whole heap, with the
//! ranges of copies gone before it. So the bytes of the copies alive
//! (`Counts::live`) and of the heaps they keep (`Counts::kept`) are
//! counted, and a heap is made only while the heaps kept, with it, stay
//! within twice the copies alive and [`SLACK`] ([`may_grow`]). Past that a
//! copy is committed on its own until copies are let go. So the heaps
//! kept never pass twice the most bytes of copies alive at once, the slack
//! and the heap being filled; a committed buffer each kept the bytes alive.

use std::sync::atomic::{AtomicU8, AtomicU64, Ordering::Relaxed};
use std::sync::{Arc, Mutex, Weak};

use windows::Win32::Graphics::Direct3D12::{
    D3D12_HEAP_DESC, D3D12_HEAP_FLAG_ALLOW_ONLY_BUFFERS, D3D12_HEAP_PROPERTIES,
    D3D12_HEAP_TYPE_DEFAULT, ID3D12Device, ID3D12Heap,
};

/// The bytes of a heap on >= 10 GiB cards.
const HEAP: u64 = 16 << 20;
/// Heap size on < 10 GiB tuned non-Wine cards (kept at 16 MiB to avoid doubling
/// `CreateHeap` + `SetResidencyPriority` kernel syscalls on `larp-submit`).
const HEAP_SMALL_CARD: u64 = 16 << 20;
/// The largest copy placed: one heap holds 8-16 of them at least.
const LARGEST: u64 = 1 << 20;
/// A buffer's placement alignment.
const ALIGN: u64 = 1 << 16;
/// What the heaps kept may hold past twice the copies alive.
const SLACK: u64 = 64 << 20;
/// Tight-VRAM slack (`cardmem::is_tight()`).
const SLACK_TIGHT: u64 = 16 << 20;

const PRIO_NORMAL: u8 = 0;
const PRIO_LOW: u8 = 1;
const SMALL_CARD_VRAM: u64 = 10 << 30;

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
fn tight_mode_for(tuned: bool, tight: bool, wine: bool, physical_vram: u64) -> bool {
    tuned && tight && !wine && physical_vram > 0 && physical_vram < SMALL_CARD_VRAM
}

#[inline]
fn tight_mode() -> bool {
    tight_mode_for(
        crate::cardmem::opt_vram_tune(),
        crate::cardmem::is_tight(),
        crate::host::on_wine(),
        adapter_vram(),
    )
}

#[inline]
fn slab_size_for(tuned: bool, wine: bool, physical_vram: u64) -> u64 {
    if tuned && !wine && physical_vram > 0 && physical_vram < SMALL_CARD_VRAM {
        HEAP_SMALL_CARD
    } else {
        HEAP
    }
}

#[inline]
fn slab_size() -> u64 {
    slab_size_for(crate::cardmem::opt_vram_tune(), crate::host::on_wine(), adapter_vram())
}

#[inline]
fn slack_for(tight: bool) -> u64 {
    if tight { SLACK_TIGHT } else { SLACK }
}

/// The bytes of copies placed and alive, and of the heaps that hold them
/// (with the one placed in now).
#[derive(Default)]
struct Counts {
    live: AtomicU64,
    kept: AtomicU64,
}

static COUNTS: Counts = Counts {
    live: AtomicU64::new(0),
    kept: AtomicU64::new(0),
};

/// Tracked COM heap handle and its applied WDDM residency priority.
struct Tracked {
    heap: ID3D12Heap,
    priority: AtomicU8,
}

/// A heap's share of `Counts::kept`, given back when the last copy in it
/// and the heap's turn as the one placed in are over.
struct Book {
    counts: &'static Counts,
    size: u64,
    tracked: Option<Tracked>,
}

impl Drop for Book {
    fn drop(&mut self) {
        self.counts.kept.fetch_sub(self.size, Relaxed);
    }
}

/// A copy's place: kept with the copy, it counts the copy's bytes as alive
/// and its heap as kept until the copy is let go.
pub(crate) struct Placed {
    book: Arc<Book>,
    bytes: u64,
}

impl Drop for Placed {
    fn drop(&mut self) {
        self.book.counts.live.fetch_sub(self.bytes, Relaxed);
        if std::ptr::eq(self.book.counts, &COUNTS)
            && tight_mode()
            && Arc::strong_count(&self.book) == 2
        {
            release_empty_now(&self.book);
        }
    }
}

fn release_empty_now(book: &Arc<Book>) {
    let dropped = {
        let mut slabs = SLABS.lock().unwrap_or_else(|e| e.into_inner());
        if let Some(n) = slabs.now.as_ref()
            && Arc::ptr_eq(&n.book, book)
            && Arc::strong_count(&n.book) == 2
        {
            slabs.now.take()
        } else {
            None
        }
    };
    drop(dropped);
}

/// Where in a heap of `cap` bytes whose next free offset is `next` a buffer of
/// `size` bytes goes (the offset, and the next free one after it); `None` if it
/// does not fit.
fn fit_in(next: u64, size: u64, cap: u64) -> Option<(u64, u64)> {
    let at = next.checked_next_multiple_of(ALIGN)?;
    let end = at.checked_add(size.checked_next_multiple_of(ALIGN)?)?;
    (end <= cap).then_some((at, end))
}

#[cfg(test)]
fn fit(next: u64, size: u64) -> Option<(u64, u64)> {
    fit_in(next, size, HEAP)
}

/// Whether one more heap of `slab_bytes` may be made for a copy of `size`
/// bytes, with `live` bytes of copies alive and `kept` bytes of heaps kept.
fn may_grow_cap_with(live: u64, kept: u64, size: u64, slab_bytes: u64, tight: bool) -> bool {
    kept.saturating_add(slab_bytes)
        <= live
            .saturating_add(size)
            .saturating_mul(2)
            .saturating_add(slack_for(tight))
}

#[cfg(test)]
fn may_grow_with(live: u64, kept: u64, size: u64, tight: bool) -> bool {
    may_grow_cap_with(live, kept, size, HEAP, tight)
}

fn may_grow_cap(live: u64, kept: u64, size: u64, slab_bytes: u64) -> bool {
    may_grow_cap_with(live, kept, size, slab_bytes, tight_mode())
}

/// The heap placed in now, its capacity, and its next free offset.
struct Now<H> {
    heap: H,
    size: u64,
    next: u64,
    book: Arc<Book>,
}

/// The heaps copies are placed in, of `H` (a host heap; a stand-in in the
/// tests).
struct Slabs<H> {
    counts: &'static Counts,
    now: Option<Now<H>>,
    tracked: Vec<Weak<Book>>,
}

impl<H: Clone> Slabs<H> {
    fn try_place_in_now(&mut self, bytes: u64) -> Option<(H, u64, Placed)> {
        let counts = self.counts;
        let n = self.now.as_mut()?;
        let (at, end) = fit_in(n.next, bytes, n.size)?;
        n.next = end;
        counts.live.fetch_add(bytes, Relaxed);
        let placed = Placed {
            book: n.book.clone(),
            bytes,
        };
        Some((n.heap.clone(), at, placed))
    }

    fn install_new_slab(
        &mut self,
        heap: H,
        slab_bytes: u64,
        tracked: Option<Tracked>,
        bytes: u64,
    ) -> Option<(H, u64, Placed)> {
        let counts = self.counts;
        let (at, end) = fit_in(0, bytes, slab_bytes)?;
        counts.kept.fetch_add(slab_bytes, Relaxed);
        let book = Arc::new(Book { counts, size: slab_bytes, tracked });
        self.tracked.retain(|w| w.strong_count() > 0);
        self.tracked.push(Arc::downgrade(&book));
        counts.live.fetch_add(bytes, Relaxed);
        let placed = Placed {
            book: book.clone(),
            bytes,
        };
        self.now = Some(Now {
            heap: heap.clone(),
            size: slab_bytes,
            next: end,
            book,
        });
        Some((heap, at, placed))
    }

    /// A heap and an offset in it, never placed before, for a buffer of
    /// `size` bytes, made by `make` if the last does not hold it; `None`
    /// for a copy to commit on its own.
    #[cfg(test)]
    fn place(&mut self, size: u64, make: impl FnOnce() -> Option<(H, Option<Tracked>)>) -> Option<(H, u64, Placed)> {
        if size == 0 || size > LARGEST {
            return None;
        }
        let bytes = size.next_multiple_of(ALIGN);
        if let Some(hit) = self.try_place_in_now(bytes) {
            return Some(hit);
        }
        // The last heap is let go here: the copies in it hold it.
        self.now = None;
        if !may_grow_cap(self.counts.live.load(Relaxed), self.counts.kept.load(Relaxed), bytes, HEAP) {
            return None;
        }
        let (heap, tracked) = make()?;
        self.install_new_slab(heap, HEAP, tracked, bytes)
    }

    /// Drops the currently held `now` slab when `tight` is true and no live
    /// copies remain in it (`Arc::strong_count == 1`), returning it for
    /// out-of-lock release.
    fn drop_empty_if_tight(&mut self, tight: bool) -> Option<Now<H>> {
        if tight
            && let Some(n) = self.now.as_ref()
            && Arc::strong_count(&n.book) == 1
        {
            self.now.take()
        } else {
            None
        }
    }

    /// Collects any empty `now` slab (when `tight`) and upgrades active `tracked`
    /// `Book` handles so both `released_now` and `kept_books` are dropped after
    /// `SLABS` lock release (preventing `Book::drop` / `ID3D12Heap::Release`
    /// inside `SLABS.lock()` if the last `Placed` drops concurrently).
    fn collect_pressure_changes(
        &mut self,
        tight: bool,
        target_prio: u8,
        mut push_retag: impl FnMut(&Tracked),
    ) -> (Option<Now<H>>, Vec<Arc<Book>>) {
        let released_now = self.drop_empty_if_tight(tight);
        let mut kept_books = Vec::new();
        self.tracked.retain(|w| {
            let Some(book) = w.upgrade() else {
                return false;
            };
            if let Some(t) = book.tracked.as_ref()
                && t.priority.load(Relaxed) != target_prio
            {
                push_retag(t);
                t.priority.store(target_prio, Relaxed);
            }
            kept_books.push(book);
            true
        });
        (released_now, kept_books)
    }
}

static SLABS: Mutex<Slabs<ID3D12Heap>> = Mutex::new(Slabs {
    counts: &COUNTS,
    now: None,
    tracked: Vec::new(),
});

/// A heap and an offset in it, never placed before, for a buffer of
/// `size` bytes, and the place to keep with the copy; `None` for a copy to
/// commit on its own. Releases [`SLABS`] across `make()` (`CreateHeap`) so
/// concurrent allocations and pressure trims never stall on kernel heap creation.
pub(crate) fn place(size: u64) -> Option<(ID3D12Heap, u64, Placed)> {
    if size == 0 || size > LARGEST {
        return None;
    }
    let bytes = size.next_multiple_of(ALIGN);
    let slab_bytes = slab_size();
    let retired_now = {
        let mut slabs = SLABS.lock().unwrap_or_else(|e| e.into_inner());
        if let Some(hit) = slabs.try_place_in_now(bytes) {
            return Some(hit);
        }
        let old = slabs.now.take();
        if !may_grow_cap(slabs.counts.live.load(Relaxed), slabs.counts.kept.load(Relaxed), bytes, slab_bytes) {
            drop(slabs);
            drop(old);
            return None;
        }
        old
    };
    drop(retired_now);
    let heap = make(slab_bytes)?;
    let tracked = Some(Tracked {
        heap: heap.clone(),
        priority: AtomicU8::new(PRIO_NORMAL),
    });
    let (res, extra_heap) = {
        let mut slabs = SLABS.lock().unwrap_or_else(|e| e.into_inner());
        // If another thread installed a fresh slab while we were in CreateHeap
        // and our copy fits there, reuse it and drop our extra heap outside the lock.
        if let Some(hit) = slabs.try_place_in_now(bytes) {
            (Some(hit), Some((heap, tracked)))
        } else {
            (slabs.install_new_slab(heap, slab_bytes, tracked, bytes), None)
        }
    };
    drop(extra_heap);
    res
}

/// Releases any `live == 0` kept slab immediately under `is_tight()`, and
/// demotes active `Pool::Copies` slabs to `Priority::Low` when `over_target`
/// (or `critical`), restoring them to `Priority::Normal` once pressure clears.
/// Gated on `< 10 GiB` tuned non-Wine cards; returns the bytes of kept slabs
/// released.
pub(crate) fn trim_for_pressure(device: &ID3D12Device, over_target: bool, critical: bool) -> u64 {
    let vram = adapter_vram();
    if !crate::cardmem::opt_vram_tune()
        || crate::host::on_wine()
        || vram == 0
        || vram >= SMALL_CARD_VRAM
    {
        return 0;
    }
    let tight = crate::cardmem::is_tight();
    let want_low = over_target || critical;
    let target_prio = if want_low { PRIO_LOW } else { PRIO_NORMAL };
    let res_prio = if want_low {
        crate::residency::Priority::Low
    } else {
        crate::residency::Priority::Normal
    };
    let released_now;
    let kept_books;
    let mut to_retag: Vec<ID3D12Heap> = Vec::new();
    {
        let mut slabs = SLABS.lock().unwrap_or_else(|e| e.into_inner());
        (released_now, kept_books) = slabs.collect_pressure_changes(tight, target_prio, |t| {
            to_retag.push(t.heap.clone());
        });
    }
    let freed = released_now.as_ref().map_or(0, |n| n.size);
    drop(released_now);
    drop(kept_books);
    if !to_retag.is_empty() {
        crate::residency::set_heaps_priority(device, &to_retag, res_prio);
    }
    freed
}

fn make(slab_bytes: u64) -> Option<ID3D12Heap> {
    let host = crate::host::host()?;
    let desc = D3D12_HEAP_DESC {
        SizeInBytes: slab_bytes,
        Properties: D3D12_HEAP_PROPERTIES {
            Type: D3D12_HEAP_TYPE_DEFAULT,
            ..Default::default()
        },
        Alignment: 0,
        Flags: D3D12_HEAP_FLAG_ALLOW_ONLY_BUFFERS,
    };
    let mut heap: Option<ID3D12Heap> = None;
    // SAFETY: plain creation.
    let made = unsafe { host.device.CreateHeap(&desc, &mut heap) };
    let Some(heap) = made.as_ref().ok().and(heap) else {
        static SAID: std::sync::Once = std::sync::Once::new();
        SAID.call_once(|| {
            tracing::warn!(error = ?made.err(), "host copies: no heap to place them in: each is made on its own (said once)")
        });
        return None;
    };
    crate::hostmem::heap(crate::hostmem::Pool::Copies, &heap);
    crate::residency::set_heap(&host.device, &heap, crate::residency::Priority::Normal);
    crate::host::name(&heap, || "host copies of memory the GPU owns".to_owned());
    tracing::debug!(
        slab_mb = slab_bytes >> 20,
        live_mb = COUNTS.live.load(Relaxed) >> 20,
        kept_mb = (COUNTS.kept.load(Relaxed) + slab_bytes) >> 20,
        "host copies: a heap made for copies of memory the GPU owns"
    );
    Some(heap)
}

#[cfg(test)]
mod tests {
    use super::*;

    fn counts() -> &'static Counts {
        Box::leak(Box::default())
    }

    #[test]
    fn copies_are_placed_one_after_another_on_64_kib() {
        assert_eq!(fit(0, 1), Some((0, ALIGN)));
        assert_eq!(fit(ALIGN, 3 * ALIGN), Some((ALIGN, 4 * ALIGN)));
        assert_eq!(fit(ALIGN + 1, ALIGN), Some((2 * ALIGN, 3 * ALIGN)));
    }

    #[test]
    fn a_copy_that_does_not_fit_asks_for_a_new_heap() {
        assert_eq!(fit(HEAP - ALIGN, ALIGN), Some((HEAP - ALIGN, HEAP)));
        assert_eq!(fit(HEAP - ALIGN, ALIGN + 1), None);
        assert_eq!(fit(HEAP, 1), None);
        assert_eq!(fit(u64::MAX - 1, ALIGN), None);
    }

    #[test]
    fn the_largest_copy_fits_a_fresh_heap_many_times() {
        const { assert!(LARGEST <= HEAP / 16) };
        assert_eq!(fit(0, LARGEST), Some((0, LARGEST)));
    }

    #[test]
    fn copies_and_heaps_are_counted_until_let_go() {
        let c = counts();
        let mut slabs = Slabs::<u32> {
            counts: c,
            now: None,
            tracked: Vec::new(),
        };
        let a = slabs.place(1, || Some((1, None))).unwrap();
        let b = slabs.place(ALIGN + 1, || unreachable!()).unwrap();
        assert_eq!((a.0, a.1, b.0, b.1), (1, 0, 1, ALIGN));
        assert_eq!(
            (c.live.load(Relaxed), c.kept.load(Relaxed)),
            (3 * ALIGN, HEAP)
        );
        assert!(slabs.place(LARGEST + 1, || unreachable!()).is_none());
        drop((a, b));
        assert_eq!(c.live.load(Relaxed), 0);
        // The heap placed in now is still kept.
        assert_eq!(c.kept.load(Relaxed), HEAP);
        slabs.now = None;
        assert_eq!(c.kept.load(Relaxed), 0);
    }

    /// Places 200,000 copies of 64 KiB, the `n`th let go `life(n)` copies
    /// later (never for `None`), and checks after each that the heaps kept
    /// stay within twice the most copies alive so far, the slack and the
    /// heap being filled. Returns the copies placed, those left to commit,
    /// and the bytes of copies alive and of heaps kept at the end.
    fn churn(life: impl Fn(u32) -> Option<u32>) -> (u32, u32, u64, u64) {
        let c = counts();
        let mut slabs = Slabs::<u32> {
            counts: c,
            now: None,
            tracked: Vec::new(),
        };
        let mut alive: std::collections::BTreeMap<u32, Vec<Placed>> = Default::default();
        let mut forever = Vec::new();
        let (mut placed, mut committed, mut most) = (0, 0, 0);
        for n in 0..200_000u32 {
            alive.remove(&n);
            match slabs.place(ALIGN, || Some((n, None))) {
                Some((_, _, p)) => {
                    placed += 1;
                    match life(n) {
                        Some(l) => alive.entry(n + l.max(1)).or_default().push(p),
                        None => forever.push(p),
                    }
                }
                None => committed += 1,
            }
            let (live, kept) = (c.live.load(Relaxed), c.kept.load(Relaxed));
            most = most.max(live);
            assert!(
                kept <= 2 * most + SLACK + HEAP,
                "kept {kept} most alive {most} at {n}"
            );
        }
        (
            placed,
            committed,
            c.live.load(Relaxed),
            c.kept.load(Relaxed),
        )
    }

    /// Copies let go after a few hundred others, as a frame's are: all are
    /// placed.
    #[test]
    fn short_lived_copies_are_all_placed() {
        let (placed, committed, _, kept) = churn(|n| Some(200 + n % 300));
        assert_eq!((placed, committed), (200_000, 0));
        // The copies of about two heaps alive at the end.
        assert!(kept <= 3 * HEAP, "kept {kept}");
    }

    /// Lifetimes from one copy to about 100,000, spread: the heaps kept stay
    /// within the bound, and every copy is placed or committed.
    #[test]
    fn staggered_lifetimes_stay_within_the_bound() {
        let (placed, committed, _, _) = churn(|n| Some(n.wrapping_mul(2_654_435_761) % 100_000));
        assert_eq!(placed + committed, 200_000);
    }

    /// One copy in seven kept for good pins every heap: past the bound the
    /// rest are committed on their own, and the heaps kept stay within it.
    #[test]
    fn copies_kept_for_good_fall_back_to_their_own_buffers() {
        let (placed, committed, _, _) = churn(|n| (n % 7 != 0).then_some(300));
        assert!(
            placed > 0 && committed > 0,
            "placed {placed} committed {committed}"
        );
    }

    #[test]
    fn tight_mode_shrinks_slack_to_16_mib_and_drops_empty_slabs() {
        const MIB: u64 = 1 << 20;
        const GIB: u64 = 1 << 30;
        let vram_8g = 7895 * MIB;

        // `tight_mode_for` requires tuned + tight + !wine + 0 < vram < 10 GiB.
        assert!(tight_mode_for(true, true, false, vram_8g));
        assert!(!tight_mode_for(false, true, false, vram_8g));
        assert!(!tight_mode_for(true, false, false, vram_8g));
        assert!(!tight_mode_for(true, true, true, vram_8g));
        assert!(!tight_mode_for(true, true, false, 0));
        assert!(!tight_mode_for(true, true, false, 12 * GIB));

        // Under normal mode SLACK is 64 MiB; under tight mode SLACK_TIGHT is 16 MiB.
        assert!(may_grow_with(0, 3 * HEAP, ALIGN, false));
        assert!(!may_grow_with(0, 3 * HEAP, ALIGN, true));
        assert!(may_grow_with(0, 0, ALIGN, true));
        assert!(!may_grow_with(0, HEAP, ALIGN, true));
        assert!(may_grow_with(8 << 20, HEAP, ALIGN, true));

        let c = counts();
        let mut slabs = Slabs::<u32> {
            counts: c,
            now: None,
            tracked: Vec::new(),
        };
        let placed = slabs.place(ALIGN, || Some((7, None))).unwrap();
        assert_eq!(slabs.tracked.len(), 1);
        assert_eq!(c.kept.load(Relaxed), HEAP);
        // While a copy is live, even tight mode must keep `now`.
        assert!(slabs.drop_empty_if_tight(true).is_none());
        drop(placed);
        assert_eq!(c.live.load(Relaxed), 0);
        // Not tight: empty `now` is kept; tight: released immediately.
        assert!(slabs.drop_empty_if_tight(false).is_none());
        assert_eq!(c.kept.load(Relaxed), HEAP);
        let dropped = slabs.drop_empty_if_tight(true);
        assert!(dropped.is_some());
        drop(dropped);
        assert_eq!(c.kept.load(Relaxed), 0);
        slabs.tracked.retain(|w| w.strong_count() > 0);
        assert!(slabs.tracked.is_empty());
    }

    #[test]
    fn ownedslab_trim_drops_upgraded_books_outside_slabs_lock() {
        let c = counts();
        let slabs = Mutex::new(Slabs::<u32> {
            counts: c,
            now: None,
            tracked: Vec::new(),
        });
        let placed = slabs.lock().unwrap().place(ALIGN, || Some((9, None))).unwrap();
        // Retire `now` so `placed` is the sole external reference to `Book`.
        slabs.lock().unwrap().now = None;
        assert_eq!(c.kept.load(Relaxed), HEAP);

        let guard = slabs.lock().unwrap();
        let mut guard = guard;
        let (released_now, kept_books) = guard.collect_pressure_changes(true, PRIO_LOW, |_| {});
        assert!(released_now.is_none());
        assert_eq!(kept_books.len(), 1);

        // Concurrent `Placed::drop` while the lock is held must NOT run `Book::drop` inside the lock.
        drop(placed);
        assert_eq!(c.live.load(Relaxed), 0);
        assert_eq!(c.kept.load(Relaxed), HEAP);

        // Unlock first, then drop `kept_books` outside the lock.
        drop(guard);
        assert_eq!(c.kept.load(Relaxed), HEAP);
        drop(kept_books);
        assert_eq!(c.kept.load(Relaxed), 0);
    }

    #[test]
    fn small_cards_use_16mib_slabs_and_track_per_book_size() {
        const MIB: u64 = 1 << 20;
        const GIB: u64 = 1 << 30;
        assert_eq!(slab_size_for(true, false, 7895 * MIB), HEAP_SMALL_CARD);
        assert_eq!(HEAP_SMALL_CARD, 16 * MIB);
        assert_eq!(slab_size_for(true, false, 12 * GIB), HEAP);
        assert_eq!(slab_size_for(false, false, 7895 * MIB), HEAP);
        assert_eq!(slab_size_for(true, true, 7895 * MIB), HEAP);
        assert_eq!(slab_size_for(true, false, 0), HEAP);

        let c = counts();
        let mut slabs = Slabs::<u32> {
            counts: c,
            now: None,
            tracked: Vec::new(),
        };
        let p = slabs.install_new_slab(1, HEAP_SMALL_CARD, None, ALIGN).unwrap();
        assert_eq!(c.kept.load(Relaxed), HEAP_SMALL_CARD);
        assert_eq!(fit_in(HEAP_SMALL_CARD - ALIGN, ALIGN, HEAP_SMALL_CARD), Some((HEAP_SMALL_CARD - ALIGN, HEAP_SMALL_CARD)));
        assert_eq!(fit_in(HEAP_SMALL_CARD - ALIGN, ALIGN + 1, HEAP_SMALL_CARD), None);
        slabs.now = None;
        drop(p);
        assert_eq!(c.kept.load(Relaxed), 0);
    }
}
