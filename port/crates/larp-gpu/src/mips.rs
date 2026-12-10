//! Streamed mip levels held on the card only, under handles.
//!
//! The title's mip streaming kept the address of a range of its memory in a
//! texture's memory field (+0x18) and in a job entry, read the levels' bytes
//! into that range and made its views at the address. Its functions that did
//! so are replaced whole (`apps/larp` `mips.rs`) and ask this module for a
//! handle where they asked the pager for a range: the levels' bytes pass
//! through a buffer of this module's for the time of their read, are detiled
//! into upload memory and copied into a host texture, and the title's views
//! of the texture are host views of the handle's texture.
//!
//! A mip handle is one range of the title's: a level set the title loads whole
//! into a range of its own ([`Kind::Whole`]: one handle per load), or a
//! texture's in-place memory from its first in-place residency to its
//! release ([`Kind::InPlace`]: the handle stays while the level set changes
//! under it, [`set_levels`]). A piece of a range is named by its offset from
//! the value the title's memory field held for the range; nothing is added
//! to a handle.
//!
//! Every function here may be called on any thread and takes no lock of the
//! title's; none calls into the title. The title's mip functions call them
//! on the stream tick's thread under `g_tex_mip_lock`, the view writers on
//! whatever thread makes or views a texture.
//!
//! **Handles.** Bit 62 ([`HANDLE`]), a generation of 16 bits and an index of
//! 24 bits (bits 24-39 and 0-23); the bits between are 0, as a view's
//! record carries the 40 below them where a placed view has its address
//! (`crate::descriptor` `MIP`). An index goes back to the end of a queue at
//! its handle's release and its generation moves on (never to 0), so a
//! handle used after its release names no record (counted), and generation
//! 0 names none ever: a value of another shape is recorded so.
//!
//! **Changes.** A handle's level set changes only through a change: the
//! hand-out's (the levels from `first`), or one [`set_levels`] opens. Each
//! has a host texture of its own (`crate::texevents::Hosted`, made by the
//! first that needs it) of the levels from its first on, and the new levels
//! (those the handle did not hold before it: all of a hand-out's). A read
//! of the change ([`read_into`]) gets a buffer of the read's size; when all
//! its bytes have landed, the levels of the change whose bytes lie whole in
//! it (by the class layout's offsets, slice after slice) are detiled into
//! upload memory and their uploads into the change's texture queued, on the
//! thread that landed the last bytes. A change is complete when it was
//! [`issued`] and all its buffers are detiled, and the changes of a handle
//! complete in the order they were opened (the first waits for none; a
//! later one for the one before): at completion the levels it keeps are
//! copied on the card from the texture the handle shows (the one before
//! it), its texture becomes the handle's (the registry's entry at the
//! handle, `crate::texevents::handle_shows`), and the slots showing the
//! handle are made again at the next drain, after its copies.
//!
//! A texture per change, where the console mapped pages into one range: a
//! host texture whose levels come and go in place would be a reserved
//! (tiled) one, which Direct3D 12 guarantees at this layer's floor only for
//! a single 2D texture (an array or cube with a full chain needs tier 4, a
//! volume tier 3; vkd3d-proton refuses the same). One path serves every
//! kind. The bytes are detiled on the CPU: detiling on the card would save
//! the CPU's second pass over them, not the buffer.
//!
//! **Completion.** A buffer's bytes land in pieces (a read is cut into
//! requests that finish on several workers in any order): each request
//! that names memory in a buffer says so when it ends ([`landed`], with the
//! bytes of its destination), and the buffer is complete when every byte of
//! it has landed. A byte two requests bring (requests that overlap, or one
//! said twice) counts once, and is said: the sizes said adding up to the
//! buffer's is no completion, as bytes no request has written yet would be
//! detiled. The storage queue writes a request's status entry after that
//! call, so a change is complete, and its copies queued, before the title's
//! poll can see its reads done.
//!
//! **Order.** The uploads, card copies and exchanges are one list in the
//! order they were queued (`Host::texture_send`, ahead of the submission's
//! lists): a change's uploads come before its completion, which comes after
//! the completion of the change before it, so a card copy follows its
//! source's uploads. Until the drain that sends a new texture's copies, a
//! making of a slot showing the handle finds the texture before it
//! (`crate::texevents::handle_shows`), whose copies are ahead of every list
//! sent since; a slot made again is held on its old texture until the
//! new one's copies run before every list that can read it
//! (`crate::texevents::hold`).
//!
//! **Locks.** One lock over the handles and their buffers, taken before the
//! registry's and the upload queue's, never under either. The detiling runs
//! with no lock; what it made is queued under the handles' lock, with the
//! completion that may follow.
//!
//! **Release.** The record goes, and the entry with it
//! (`crate::texevents::handle_released`): the slots showing its texture keep
//! it until their lists have finished (`crate::texevents::linger`), and the
//! texture is retired when no list, slot or queued copy holds it
//! (`crate::host::retire`). Buffers of a released handle are kept until
//! their bytes have landed, and dropped then.
//!
//! A buffer's memory is not dropped with the buffer: what holds it is the
//! buffer (until every byte has landed) and each storage request that names
//! memory in it, from the request's enqueue, where its destination is asked
//! ([`destination`], a [`Hold`]), to its end ([`landed`], or the request
//! dropped unrun). It is freed with the last of them, so a request still to
//! start or still writing never writes memory that is gone, whatever the
//! bytes said landed; and while a request holds it no other buffer is made
//! at its address, so a request's end names its own buffer.
//!
//! **Kept textures.** A mip handle's texture is named by its content
//! ([`Name`]): the hash of its mip file's path (the file record's +36), the
//! texinfo's index in that file, and the first title level it holds; what
//! names the bytes of a level set for the whole run.
//! Not the file's index or the texinfo's address (reused
//! after an unregister), not the texture's key alone (two files may hold
//! it). The name has no kind: a level's texels on the card are the same
//! whichever read brought them, whole or in place, shifted or not (the
//! host texture of a description and first level is one shape,
//! `crate::texevents::handle_shape`; the kind and `shifted` change only
//! where the read's bytes lie, which the detiling undoes). That is a
//! premise, checked by `LARP_KEPT_CHECK` ([`kept_check`]).
//!
//! The store ([`Store`], under the handles' lock) indexes every complete
//! such texture on the card by its name, with its users: the handles that
//! show it and the open changes that took it. A texture enters it when a
//! change that made it completes with every piece of its levels in it (its
//! own reads and the card copies of the levels it keeps, from a texture
//! that was whole too); one of a name whose texture a handle shows already
//! is shown, not indexed, and retired as before. A texture whose users are
//! gone is kept (the kept side): where it was retired before, at its
//! handle's release and when a completed change puts another texture in
//! its place. One the host never made is not kept; one the title's CPU
//! reads (`cpu_read`) is never named. Loaded handles have no name.
//!
//! Where a change is opened ([`hand_out`], [`set_levels`]) the store is
//! asked for the name at the change's first level. Found (shown, or kept:
//! the kept one goes back to the shown side), the change takes that
//! texture as a user: no buffer, no read, no detiling, no upload, no card
//! copy, and it is complete when it is [`issued`] (in its turn among the
//! handle's changes, as a drop in place is). The front end asks
//! ([`wants_reads`]) and makes no storage read for such a change; the
//! job's stamp, lists and the pool's count stay the title's. Not found, the
//! change is as before.
//!
//! The order that makes a found texture safe to show: a texture is in the
//! store only once the change that made it completed, and that change
//! queued every op that writes the texture (its uploads, the card copies
//! into it) before its own exchange, under the queue's lock; nothing writes
//! a texture after that. The found change's exchange is queued after them,
//! so the drain sends the texture's copies (if they are still queued: a
//! texture shown, or kept, before its first drain) ahead of the exchange
//! and of the slots it makes again; the texture's `sent` is its first
//! drain's, kept (`crate::texevents::Hosted::set_sent`), so a slot made
//! to show a texture drained long ago is not held, and one drained in the
//! same submission is held until that submission's lists are behind it, as
//! any new texture. A texture shown by two handles is two registry entries
//! of one `Hosted` (`crate::texevents::handle_shows`): the `Arc` is the
//! card resource and its drain state, shared; what is per entry (its
//! slots, their holds and lingers) is the registry's, by handle.
//!
//! **The limit.** The kept textures are a cache of the card's budget
//! (`crate::cardmem`): they may hold what the target leaves. While the
//! card's use is far under the target nothing is dropped, and the host
//! textures' heaps grow as they fill (`crate::texheap`). Near it they stop
//! growing, and the kept side is dropped least recently kept first until
//! the heaps' free space is the budget's reserve and what the use is past
//! the target less the reserve: `free >= use + reserve - target`, so that
//! what is in use and not free space fits under the target with the
//! reserve, which the next textures take. With the use past the target
//! from other pools that asks for more free space than the reserve, down
//! to nothing kept: a heap all of whose textures went is given back to the
//! system by the allocator. The measure is the heaps' free space and not
//! the system's figure alone, because a dropped texture's piece goes back
//! to its heap and the heap stays while a texture is in it: the memory in
//! use does not fall at once, and dropping while it is above a limit
//! emptied the store (in a driven run with a limit of 15 GB, 3.4 GB of kept
//! textures went in six seconds with the use unchanged, and nothing was
//! kept after). Looked
//! at once a frame, where a texture is kept or a submission is sent
//! ([`submission`]); the bytes dropped count as free until their textures
//! can have gone. Nothing a user holds is dropped. The title's pool count never holds a kept texture: the release
//! counts as before.
//!
//! **Loaded handles.** A third kind beside the two above: a loaded
//! texture's (one whose place constructor is `tex_init_loaded_q`, replaced
//! whole in the front end), from its place to its release. Its bytes come
//! with its resource's physical chunk, read into the arena before the place,
//! so the handle is handed out with them ([`hand_out_loaded`]): they are
//! detiled there, on the placing thread, by the full layout of the
//! description, its upload queued with the handle's exchange, and the handle
//! is complete at once and never changes its level set (the mip handles'
//! calls refuse it, counted). Its views are the handle's as for the other
//! kinds. Its texture rests in the shader-read and copy-source states
//! (`crate::texevents::Hosted::for_loaded`): a view and a copy out of it
//! both read it there with no move.
//!
//! The handle lives while the texture's memory field or a resource object
//! of the layer's names it: the field by the front end's word
//! ([`field_names`]: once `tex_create_d3d_resource` returned, and at the
//! replaced `tex_release`), an object from its making at the handle
//! ([`object_asked`], `crate::resource` `at_handle`: its texture is the
//! handle's, which a list moves for a use its resting state does not hold
//! and back before it closes, `HostList::own_use`) to its last Release
//! ([`object_gone`]). One that nothing names when the field is first said
//! is released there, counted.
//!
//! A CPU reader's image of a level ([`level_image`]) is made when it
//! asks, since which textures are read is known only then: from the
//! upload memory while the upload has not gone to the queue, else by a copy
//! on the card into a read-back buffer that the asking thread waits for. A
//! texture with an object is refused there (said): its state between lists
//! is the title's lists' to change.
//!
//! The arena pages that hold nothing but loaded textures' bytes are given
//! up at the end of the place ([`placed_pages`], `crate::streamed::placed`):
//! the ranges handed out on the placing thread are noted until then.
//!
//! **Premises.** What the design takes from the title and could be wrong is
//! counted and said once per kind in every build, with the counts in the
//! periodic line ([`line`]): a handle not known, or used after its release;
//! a view or object of another description than the handle's; bytes
//! landing past a buffer, at a handle, or twice in a buffer (requests that
//! overlap); a buffer never completed (a view naming levels whose
//! reads have not landed, a release with reads still to land, a read that
//! failed); a level's place in the layout disagreeing with a read's or a
//! loaded texture's bytes or size; a read with no change open; a handle of
//! one kind used as the other; an object at a loaded handle in a layout
//! that writes, or mapped; a texture view or object in a resource's chunk
//! of the streaming arena;
//! a CPU reader's texture with an object; a level not read back; pages the
//! system would not take back; of the kept textures: a mip texture with no
//! name; a name found with another description than the change's (the name
//! does not name one texture); a read made for a change answered from the
//! store; levels detiled again that differ from what filled the found
//! texture (`LARP_KEPT_CHECK`); no budget reported for the card.

use std::collections::{BTreeMap, BTreeSet, VecDeque};
use larp_core::fx::{FxHashMap, FxHashSet};
use std::sync::atomic::{
    AtomicBool, AtomicU64,
    Ordering::{Acquire, Relaxed, Release},
};
use std::sync::{Arc, Mutex};

use windows::Win32::Graphics::Direct3D12::*;

use crate::descriptor::View;
use crate::texevents::{Hosted, Shape};

/// The bit every handle has set and no address has.
pub const HANDLE: u64 = 1 << 62;

/// Whether `value`, read where the title keeps a texture's memory, is a
/// handle (of this module's making or not: [`view`] and the others count one
/// they do not know).
pub const fn is_handle(value: u64) -> bool {
    value & HANDLE != 0
}

/// Bits of a handle's index, and of its generation above it.
const INDEX_BITS: u32 = 24;
const GENERATION_BITS: u32 = 16;
/// The bits of a handle a view's record carries (`crate::descriptor`).
pub(crate) const RECORD_BITS: u32 = INDEX_BITS + GENERATION_BITS;
const RECORD_MASK: u64 = (1 << RECORD_BITS) - 1;

fn handle_of(index: u32, generation: u16) -> u64 {
    HANDLE | u64::from(generation) << INDEX_BITS | u64::from(index)
}

/// The index and generation of `value`, if it has a handle's shape.
fn parts(value: u64) -> Option<(u32, u16)> {
    if !is_handle(value) || value & !(HANDLE | RECORD_MASK) != 0 {
        return None;
    }
    Some(((value & ((1 << INDEX_BITS) - 1)) as u32, (value >> INDEX_BITS) as u16))
}

/// The bits a view's record carries for `value` (a handle where a view's
/// address was): a value of another shape is recorded with generation 0,
/// which no handle has.
pub(crate) fn to_record(value: u64) -> u64 {
    match parts(value) {
        Some(_) => value & RECORD_MASK,
        None => value & ((1 << INDEX_BITS) - 1),
    }
}

/// The handle a view's record names by [`to_record`]'s bits.
pub(crate) fn from_record(bits: u64) -> u64 {
    HANDLE | bits & RECORD_MASK
}

/// What a handle stands for.
#[derive(Clone, Copy, Debug, PartialEq, Eq)]
pub enum Kind {
    /// A level set read whole into a range of its own (the title's fresh
    /// range): the levels from `first` on, laid out from offset 0.
    Whole,
    /// A texture's in-place memory: every level at its place in the full
    /// layout, per slice, of which the levels from `first` on are resident.
    InPlace,
}

/// A range the title asks for.
#[derive(Clone, Copy, Debug)]
pub struct Range {
    pub kind: Kind,
    /// The title's texinfo (its address: a name for the diagnostics).
    pub texinfo: usize,
    /// The class's key (the class table entry's first qword).
    pub class: u64,
    /// The console description of the class's full texture, as the title's
    /// `tex_desc_to_d3d_desc_thunk(class + 8, bind 8, allow_swizzle 1)`
    /// writes it and as the title's views of the texture carry it.
    pub desc: [u32; 14],
    /// The first title level (of `desc`'s levels) the range will hold when
    /// its reads have landed.
    pub first: u32,
    /// The bytes the title asked its allocator for.
    pub size: u64,
    /// The title's CPU reads this texture's finest level
    /// ([`cpu_image`]): a plain image of level 0 is kept when it is detiled.
    pub cpu_read: bool,
    /// A whole range whose bytes are the image of the description shifted
    /// to start at `first` (width and height halved `first` times, `first`
    /// levels fewer), not a prefix of the full description's image: the
    /// title's cube view of a whole range (`desc_rewrite_texture_srv_mip_range`
    /// 0x144ECC6C6), whose faces lie one such image apart.
    pub shifted: bool,
    /// What names its content but the first level ([`Name`]); none where
    /// the front end found no file record for the texinfo.
    pub content: Option<Content>,
}

/// A mip texture's content but its first level: the hash of its mip file's
/// path (the file record's +36) and the texinfo's index in that file.
#[derive(Clone, Copy, Debug, PartialEq, Eq, Hash)]
pub struct Content {
    pub path: u32,
    pub index: u32,
}

/// What names a mip handle's texture: its content and the first title level
/// it holds (module comment, "Kept textures").
#[derive(Clone, Copy, Debug, PartialEq, Eq, Hash)]
struct Name {
    path: u32,
    index: u32,
    first: u32,
}

/// With [`kept_check`]: a hash of the detiled bytes of each (level, slice)
/// piece of a texture, with the kind and `shifted` of the handle whose read
/// brought it.
type Hashes = BTreeMap<(u32, u32), (u64, Kind, bool)>;

/// A change of a handle's level set ([`hand_out`], [`set_levels`]).
struct Change {
    /// Its number in the handle's changes.
    id: u64,
    /// The first title level the handle holds once it is complete.
    first: u32,
    /// The title levels it brings, `[from, to)`: those the handle did not
    /// hold before it (none for a drop).
    new: (u32, u32),
    /// The texture of its levels; none where the layout library does not
    /// know the description, or the host makes no such texture.
    shape: Option<Arc<Shape>>,
    hosted: Option<Arc<Hosted>>,
    /// Its buffers not yet landed and detiled.
    open: u32,
    issued: bool,
    /// The new levels' pieces detiled from its buffers, (level, slice).
    done: FxHashSet<(u32, u32)>,
    /// The name of its texture, if the handle's content has one.
    name: Option<Name>,
    /// Its texture was found in the store ([`Store::find`]): the change is
    /// one of its users and reads nothing (but with [`kept_check`]); with
    /// the texture's hashes.
    found: bool,
    found_hashes: Option<Arc<Hashes>>,
    /// With [`kept_check`]: the hashes of the pieces its reads brought.
    hashes: Hashes,
}

/// A handle's record.
struct Record {
    range: Range,
    /// `range.desc` as the views' descriptions are compared
    /// (`crate::resource::placed_desc_key`).
    key: [u32; 14],
    /// The texture the handle shows (the registry's entry at the handle):
    /// its first title level, shape and texture. None before the first
    /// change is complete.
    shown: Option<(u32, Arc<Shape>, Arc<Hosted>)>,
    /// The name under which the store has the texture shown, if it is the
    /// store's (the handle is one of its users); whether it holds every
    /// piece of its levels; with [`kept_check`], its pieces' hashes.
    shown_name: Option<Name>,
    shown_whole: bool,
    shown_hashes: Option<Arc<Hashes>>,
    /// The first level of the last change opened.
    target: u32,
    /// Changes not complete, oldest first.
    changes: VecDeque<Change>,
    next_change: u64,
    /// With `range.cpu_read`: level 0's slices detiled so far, and the
    /// image once they all are.
    cpu_slices: BTreeMap<u32, Vec<u8>>,
    cpu_image: Option<CpuImage>,
    /// A loaded handle's own ([`hand_out_loaded`]); none for a mip handle.
    /// A loaded handle's `range` is its texture as one load: the texture
    /// object for the texinfo, no class, kind [`Kind::Whole`] from level 0,
    /// its bytes' size; it has no changes, and shows its one texture from
    /// its hand-out on.
    loaded: Option<Box<Loading>>,
}

/// A transient buffer: the destination of one read of a handle.
struct Buffer {
    handle: u64,
    /// The change it was asked for; none: its bytes are dropped (a handle
    /// not known, or with no change open).
    change: Option<u64>,
    /// Its place in the range's image (from the value of the memory field).
    offset: u64,
    /// Its bytes: the map's reference, given up when every byte has landed
    /// (module comment, "Release").
    memory: Arc<Memory>,
    /// The pieces said landed ([`landed`]): disjoint ranges from its start,
    /// start to end, those that meet or touch joined; the bytes they cover;
    /// whether a request into it failed.
    landed: BTreeMap<usize, usize>,
    covered: usize,
    failed: bool,
    /// With [`kept_check`], a read of a change answered from the store:
    /// what its bytes are compared with.
    check: Option<Box<Check>>,
}

/// Bounded pool of reusable initialized transient read buffers so
/// `mips::read_into` avoids repeated multi-MB OS allocations, page faults, and
/// `VirtualFree` calls (and never allocates inside the global `MIPS` lock).
const MEM_POOL_MAX_BYTES: usize = 64 << 20;
const MEM_POOL_MAX_ENTRY: usize = 16 << 20;
const MEM_POOL_MAX_COUNT: usize = 24;

struct MemPool {
    buffers: Vec<Vec<u8>>,
    bytes: usize,
}

static MEM_POOL: Mutex<MemPool> = Mutex::new(MemPool { buffers: Vec::new(), bytes: 0 });

/// A transient buffer's bytes, freed with the last reference to them: the
/// map's, and one per storage request that names memory in them, from the
/// request's enqueue to its end ([`Hold`]).
struct Memory {
    at: *mut u8,
    len: usize,
    cap: usize,
}

// SAFETY: plain heap memory, written by the storage workers through their
// requests' destinations (each request its own bytes) and read by the
// detiling once every byte has landed.
unsafe impl Send for Memory {}
unsafe impl Sync for Memory {}

impl Memory {
    /// `len` initialized bytes, taken from the pool when available (called
    /// outside the global `MIPS` lock).
    fn take(len: usize) -> Arc<Memory> {
        if crate::perf_flags::opt_tex_workers() && len <= MEM_POOL_MAX_ENTRY {
            let max_cap = len.saturating_mul(2).max(256 << 10);
            let reused = {
                let mut pool = MEM_POOL.lock().unwrap_or_else(|e| e.into_inner());
                let idx = pool
                    .buffers
                    .iter()
                    .enumerate()
                    .filter(|(_, b)| b.len() >= len && b.len() <= max_cap)
                    .min_by_key(|(_, b)| b.len())
                    .map(|(i, _)| i);
                idx.map(|i| {
                    let b = pool.buffers.swap_remove(i);
                    pool.bytes = pool.bytes.saturating_sub(b.capacity());
                    b
                })
            };
            if let Some(mut v) = reused {
                let cap = v.capacity();
                debug_assert_eq!(v.len(), cap);
                let at = v.as_mut_ptr();
                std::mem::forget(v);
                return Arc::new(Memory { at, len, cap });
            }
        }
        let mut v = vec![0u8; len];
        let cap = v.capacity();
        if cap > len {
            v.resize(cap, 0);
        }
        let at = v.as_mut_ptr();
        std::mem::forget(v);
        Arc::new(Memory { at, len, cap })
    }

    /// The bytes, to read.
    ///
    /// # Safety
    /// Every byte has landed: no request writes them but one that brings
    /// bytes already landed again (said, [`OUTSIDE`]).
    unsafe fn bytes(&self) -> &[u8] {
        // SAFETY: `take`'s allocation, live while `self` is; the caller's.
        unsafe { std::slice::from_raw_parts(self.at, self.len) }
    }
}

impl Drop for Memory {
    fn drop(&mut self) {
        // SAFETY: every byte in `0..self.cap` was initialized by `take`.
        let v = unsafe { Vec::from_raw_parts(self.at, self.cap, self.cap) };
        if crate::perf_flags::opt_tex_workers() && self.cap > 0 && self.cap <= MEM_POOL_MAX_ENTRY {
            let mut pool = MEM_POOL.lock().unwrap_or_else(|e| e.into_inner());
            if pool.buffers.len() < MEM_POOL_MAX_COUNT && pool.bytes + self.cap <= MEM_POOL_MAX_BYTES {
                pool.bytes += self.cap;
                pool.buffers.push(v);
                return;
            }
        }
        drop(v);
    }
}

/// What a storage request whose destination lies in a transient buffer
/// holds, from its enqueue ([`destination`]) to its end ([`landed`], or the
/// request dropped unrun): the buffer's memory, and the bytes of it the
/// request writes, `[from, from + len)` from its start.
pub struct Hold {
    memory: Arc<Memory>,
    from: usize,
    len: usize,
}

/// A read made only for [`kept_check`]: the found texture and what filled
/// it, and what the read brings had the change not been found.
struct Check {
    name: Name,
    key: [u32; 14],
    kind: Kind,
    shifted: bool,
    first: u32,
    new: (u32, u32),
    shape: Arc<Shape>,
    hosted: Arc<Hosted>,
    expected: Option<Arc<Hashes>>,
}

/// An index of handles: its next handle's generation and its record.
struct Slot {
    generation: u16,
    record: Option<Record>,
}

#[derive(Default)]
struct Mips {
    slots: Vec<Slot>,
    free: VecDeque<u32>,
    /// By the address of their bytes.
    buffers: BTreeMap<usize, Buffer>,
    store: Store,
}

static MIPS: Mutex<Option<Mips>> = Mutex::new(None);

fn with_mips<R>(f: impl FnOnce(&mut Mips) -> R) -> R {
    let mut g = MIPS.lock().unwrap_or_else(|e| e.into_inner());
    f(g.get_or_insert_with(Mips::default))
}

/// Buffers registered and not landed: with none, a request's destination
/// is title memory, with no look at the map ([`destination`]).
static BUFFERS: AtomicU64 = AtomicU64::new(0);

/// What a drain puts on the queue for the handles (`Host::texture_send`),
/// in the order queued.
pub(crate) enum Op {
    /// Detiled levels into a change's texture: per subresource, the
    /// footprint of its bytes in `buffer`, with the RAII staging lease.
    Upload {
        into: Arc<Hosted>,
        buffer: ID3D12Resource,
        copies: Vec<(u32, D3D12_PLACED_SUBRESOURCE_FOOTPRINT)>,
        lease: crate::texevents::UploadLease,
    },
    /// Levels a change keeps, from the texture the handle showed into the
    /// change's: (source subresource, destination subresource).
    Copy { from: Arc<Hosted>, into: Arc<Hosted>, subresources: Vec<(u32, u32)> },
    /// `hosted` is the handle's texture from now on: the copies before
    /// this go ahead of the submission whose drain has it, and the slots
    /// showing the handle are made again after them.
    Shows { handle: u64, hosted: Arc<Hosted> },
}
// SAFETY: D3D12 resources are free-threaded.
unsafe impl Send for Op {}

impl Op {
    /// Returns `(buffer, bytes)` only for an `Op::Upload` backed by a dedicated
    /// one-shot upload buffer; returns `None` for pooled staging arenas or
    /// non-upload ops so `Host::mips_send` skips `GetDesc().Width` + `retire_release`.
    #[allow(dead_code)]
    pub(crate) fn own_upload_buffer(&self) -> Option<(ID3D12Resource, usize)> {
        match self {
            Op::Upload { buffer, lease, .. } if lease.is_own() => {
                Some((buffer.clone(), usize::try_from(lease.bytes()).unwrap_or(usize::MAX)))
            }
            _ => None,
        }
    }
}

static OPS: Mutex<Vec<Op>> = Mutex::new(Vec::new());
static OPS_PENDING: AtomicBool = AtomicBool::new(false);

fn queue_in<T>(pending: &AtomicBool, queue: &Mutex<Vec<T>>, ops: impl IntoIterator<Item = T>) {
    let mut queued = queue.lock().unwrap_or_else(|e| e.into_inner());
    queued.extend(ops);
    if !queued.is_empty() {
        pending.store(true, Release);
    }
}

fn take_in<T>(pending: &AtomicBool, queue: &Mutex<Vec<T>>) -> Vec<T> {
    if !pending.load(Acquire) {
        return Vec::new();
    }
    let mut queued = queue.lock().unwrap_or_else(|e| e.into_inner());
    pending.store(false, Release);
    std::mem::take(&mut *queued)
}

fn queue(ops: impl IntoIterator<Item = Op>) {
    queue_in(&OPS_PENDING, &OPS, ops);
}

/// What waits for the submission about to start, in order.
pub(crate) fn take() -> Vec<Op> {
    let mut ops = take_in(&OPS_PENDING, &OPS);
    if !ops.is_empty() {
        let number = crate::host::started();
        let mut arenas = Vec::new();
        for op in &mut ops {
            if let Op::Upload { lease, .. } = op
                && let Some(arena) = lease.take_arena()
            {
                arenas.push(arena);
            }
        }
        crate::texevents::mark_uploads_taken(&arenas, number);
    }
    ops
}

/// Offloads dropped `Arc<Hosted>` batches to `larp-reaper` in a single
/// `host::retire_release` call instead of dropping each `Hosted` inline on
/// title/worker/submit threads.
fn retire_dropped_hosted(dropped: Vec<Arc<Hosted>>) {
    if dropped.is_empty() {
        return;
    }
    let bytes = dropped
        .iter()
        .filter_map(|h| h.bytes())
        .fold(0usize, |acc, b| acc.saturating_add(usize::try_from(b).unwrap_or(usize::MAX)));
    crate::host::retire_release(bytes, dropped);
}

/// The record of `handle`, or the premise its use breaks: not of a
/// handle's shape or never handed out ([`UNKNOWN`]), released ([`STALE`]).
fn record(m: &mut Mips, handle: u64) -> Result<&mut Record, usize> {
    record_in(&mut m.slots, handle)
}

/// [`record`], in the handles' slots alone (beside the store).
fn record_in(slots: &mut [Slot], handle: u64) -> Result<&mut Record, usize> {
    let (index, generation) = parts(handle).ok_or(UNKNOWN)?;
    let slot = slots.get_mut(index as usize).ok_or(UNKNOWN)?;
    if generation == 0 {
        return Err(UNKNOWN);
    }
    if slot.generation != generation {
        return Err(STALE);
    }
    slot.record.as_mut().ok_or(STALE)
}

/// Opens a change of `r` to the levels from `first` on, bringing `new`:
/// with the store's texture of its name if it has one (no read), else a
/// texture of its own. `precomputed` lets callers compute `handle_shape`
/// outside the global `MIPS` lock.
fn open_change(store: &mut Store, r: &mut Record, first: u32, new: (u32, u32), precomputed: Option<Option<Arc<Shape>>>) {
    let shape = precomputed.unwrap_or_else(|| crate::texevents::handle_shape(&r.key, first));
    let name = r.range.content.filter(|_| !r.range.cpu_read).map(|c| Name { path: c.path, index: c.index, first });
    let found = match (&shape, name) {
        (Some(_), Some(name)) => store.find(name, &r.key, r.range.texinfo),
        _ => None,
    };
    let (hosted, found, found_hashes) = match found {
        Some((hosted, hashes)) => (Some(hosted), true, hashes),
        None => (shape.as_deref().and_then(Hosted::for_handle), false, None),
    };
    if shape.is_none() {
        premise(PLACE, || {
            format!(
                "the layout library knows no console layout of texinfo {:#x}'s description (class {:#x}): its levels \
                 are not uploaded",
                r.range.texinfo, r.range.class
            )
        });
    }
    let id = r.next_change;
    r.next_change += 1;
    r.target = first;
    r.changes.push_back(Change {
        id,
        first,
        new,
        shape,
        hosted,
        open: 0,
        issued: false,
        done: FxHashSet::default(),
        name,
        found,
        found_hashes,
        hashes: Hashes::new(),
    });
}

/// The levels of `r`'s description.
fn levels_of(r: &Record) -> u32 {
    crate::texevents::handle_shape(&r.key, 0).map_or(0, |s| s.layout().desc.mips)
}

/// A handle for `range`, with a host texture of its levels being filled: the
/// change is open until [`issued`]. Never 0.
pub fn hand_out(range: &Range) -> u64 {
    add(if range.kind == Kind::Whole { HANDED_WHOLE } else { HANDED_IN_PLACE }, 1);
    let key = crate::resource::placed_desc_key(&range.desc);
    if range.content.is_none() && !range.cpu_read {
        let texinfo = range.texinfo;
        premise(KEPT_UNNAMED, || format!("texinfo {texinfo:#x} handed out with no name: its textures are not kept"));
    }
    let mut record = Record {
        range: *range,
        key,
        shown: None,
        shown_name: None,
        shown_whole: false,
        shown_hashes: None,
        target: range.first,
        changes: VecDeque::new(),
        next_change: 0,
        cpu_slices: BTreeMap::new(),
        cpu_image: None,
        loaded: None,
    };
    let mips = levels_of(&record);
    let shape = crate::texevents::handle_shape(&record.key, range.first);
    let (handle, overflow, dropped) = with_mips(|m| {
        let mut dropped = Vec::new();
        open_change(&mut m.store, &mut record, range.first, (range.first, mips.max(range.first)), Some(shape));
        let (handle, overflow) = insert(m, record, &mut dropped);
        (handle, overflow, dropped)
    });
    drop(overflow);
    retire_dropped_hosted(dropped);
    handle
}

/// `record` under a handle of its own: [`HANDLE`] (no record's) when every
/// index is in use. Any uninserted record is returned to drop outside `MIPS`.
fn insert(m: &mut Mips, record: Record, dropped: &mut Vec<Arc<Hosted>>) -> (u64, Option<Record>) {
    let index = match m.free.pop_front() {
        Some(i) => i,
        None if m.slots.len() < 1 << INDEX_BITS => {
            m.slots.push(Slot { generation: 1, record: None });
            m.slots.len() as u32 - 1
        }
        None => {
            premise(UNKNOWN, || "every handle index is in use: a handle of no record is handed out".into());
            let_go(&mut m.store, &record, dropped);
            return (HANDLE, Some(record));
        }
    };
    let slot = &mut m.slots[index as usize];
    slot.record = Some(record);
    (handle_of(index, slot.generation), None)
}

/// The record of a mip handle, or the premise its use breaks ([`record`]'s,
/// or [`OTHER_KIND`] for a loaded handle).
fn mip_record(m: &mut Mips, handle: u64) -> Result<&mut Record, usize> {
    record(m, handle).and_then(|r| if r.loaded.is_some() { Err(OTHER_KIND) } else { Ok(r) })
}

/// `handle`'s record goes and its index is free: a handle used from now on
/// names no record. Its registry entry leaves with it
/// (`crate::texevents::handle_released`, under the handles' lock: a change
/// that completes on a worker finds the record gone, and shows nothing at
/// the handle again). The removed record is returned so its `Arc<Hosted>` and
/// upload resources drop outside the `MIPS` lock.
fn free(m: &mut Mips, handle: u64) -> Option<Record> {
    let (index, _) = parts(handle)?;
    let slot = m.slots.get_mut(index as usize)?;
    let old = slot.record.take();
    slot.generation = slot.generation.wrapping_add(1).max(1);
    m.free.push_back(index);
    crate::texevents::handle_released(handle);
    old
}

/// The in-place handle's level set becomes the levels from `first` on
/// (fewer than it holds: a growth, whose new levels' reads follow; more: a
/// drop, with no read). The change is open until [`issued`]; the handle
/// shows its levels as before until the change is complete. A change may be
/// opened while an earlier one of the handle still waits for its reads: they
/// complete in the order they were opened.
pub fn set_levels(handle: u64, first: u32) {
    with_mips(|m| {
        if let Err(kind) = mip_record(m, handle).map(|_| ()) {
            return premise(kind, || format!("set_levels({handle:#x}, {first})"));
        }
        let Ok(r) = record_in(&mut m.slots, handle) else { return };
        let before = r.target;
        add(if first < before { GROWN } else { SHRUNK }, 1);
        open_change(&mut m.store, r, first, (first, before.max(first)), None);
    });
}

/// Whether the front end makes the storage reads of the handle's open
/// change: not for one whose texture was found in the store (but with
/// [`kept_check`], which reads it to compare). A handle not known reads, as
/// before ([`read_into`] counts it).
pub fn wants_reads(handle: u64) -> bool {
    with_mips(|m| match mip_record(m, handle) {
        Ok(r) => kept_check() || !r.changes.back().is_some_and(|c| !c.issued && c.found),
        Err(_) => true,
    })
}

/// The front end made no read of `len` bytes for a change answered from
/// the store (counted).
pub fn not_read(len: u64) {
    REL_READS_SAVED.fetch_add(1, Relaxed);
    REL_READ_BYTES_SAVED.fetch_add(len, Relaxed);
    add(READS_SAVED, 1);
    add(READ_BYTES_SAVED, len);
}

/// The destination of one read of the handle's open change: real memory of
/// `len` bytes, for the bytes the title's memory held from `offset` (from
/// the value of the memory field) on. The title's read is issued with this
/// address; the bytes that land in it are this module's. Never null: for a
/// handle not known, or with no open change, the bytes are dropped when they
/// have landed (counted, said once).
pub fn read_into(handle: u64, offset: u64, len: u64) -> *mut u8 {
    if len == 0 {
        return std::ptr::NonNull::<u8>::dangling().as_ptr();
    }
    add(READS, 1);
    add(READ_BYTES, len);
    // Allocate/reuse transient read memory OUTSIDE the global `MIPS` mutex so
    // dstorage workers calling `destination()`/`landed()` never stall on OS
    // page-faults or heap allocation.
    let memory = Memory::take(len as usize);
    let at = memory.at;
    with_mips(|m| {
        let mut check = None;
        let change = match mip_record(m, handle) {
            Err(kind) => {
                premise(kind, || format!("read_into({handle:#x}, {offset:#x}, {len:#x})"));
                None
            }
            Ok(r) => {
                if offset.saturating_add(len) > r.range.size {
                    let size = r.range.size;
                    premise(PLACE, || {
                        format!("a read {offset:#x}+{len:#x} of handle {handle:#x} runs past its range of {size:#x} bytes")
                    });
                }
                let (key, kind, shifted) = (r.key, r.range.kind, r.range.shifted);
                match r.changes.back_mut().filter(|c| !c.issued) {
                    // A change answered from the store: read only for the
                    // check, which the change does not wait for.
                    Some(c) if c.found => {
                        if let (true, Some(name), Some(shape), Some(hosted)) =
                            (kept_check(), c.name, c.shape.clone(), c.hosted.clone())
                        {
                            check = Some(Box::new(Check {
                                name,
                                key,
                                kind,
                                shifted,
                                first: c.first,
                                new: c.new,
                                shape,
                                hosted,
                                expected: c.found_hashes.clone(),
                            }));
                        } else {
                            premise(KEPT_READ, || {
                                format!("read_into({handle:#x}, {offset:#x}, {len:#x}) of a change answered from the store")
                            });
                        }
                        None
                    }
                    Some(c) => {
                        c.open += 1;
                        Some(c.id)
                    }
                    None => {
                        premise(NO_CHANGE, || format!("read_into({handle:#x}, {offset:#x}, {len:#x}) with no change open"));
                        None
                    }
                }
            }
        };
        m.buffers.insert(
            at as usize,
            Buffer { handle, change, offset, memory, landed: BTreeMap::new(), covered: 0, failed: false, check },
        );
        BUFFERS.fetch_add(1, Relaxed);
        at
    })
}

/// Every read of the handle's open change has been asked for
/// ([`read_into`]): the change is complete when they have all landed, at
/// once if there is none.
pub fn issued(handle: u64) {
    // Mip drops / in-place shrinks have zero reads and never pass through
    // `detile()`. Pre-create their placed host texture outside `MIPS` before
    // queueing `Op::Copy` so `Host::mips_send` on `larp-submit` never stalls
    // inside `CreatePlacedResource` / `D3D12MA::CreateHeap`.
    let precreate = if crate::cardmem::opt_vram_tune() && crate::perf_flags::opt_tex_workers() {
        with_mips(|m| {
            let Ok(r) = mip_record(m, handle) else { return None };
            let c = r.changes.iter().rev().find(|c| !c.issued)?;
            let noop = c.new.0 == c.new.1 && r.shown.as_ref().is_some_and(|(first, ..)| *first == c.first);
            if c.open == 0 && !c.found && !noop {
                c.hosted.as_ref().filter(|h| h.made().is_none()).cloned()
            } else {
                None
            }
        })
    } else {
        None
    };
    if let Some(hosted) = precreate {
        let _ = hosted.texture(crate::texevents::Maker::Thread);
    }
    let dropped = with_mips(|m| {
        let mut dropped = Vec::new();
        if let Err(kind) = mip_record(m, handle).map(|_| ()) {
            premise(kind, || format!("issued({handle:#x})"));
            return dropped;
        }
        let Ok(r) = record_in(&mut m.slots, handle) else { return dropped };
        match r.changes.iter_mut().rev().find(|c| !c.issued) {
            Some(c) => c.issued = true,
            None => {
                premise(NO_CHANGE, || format!("issued({handle:#x}) with no change open"));
                return dropped;
            }
        }
        advance(&mut m.store, handle, r, &mut dropped);
        dropped
    });
    retire_dropped_hosted(dropped);
}

/// Whether a read into the handle is still to land (the title's question
/// before it releases or drops: `tex_mip_release_ready_q`,
/// `tex_mip_drop_ready_q` are true when this is false).
pub fn reads_pending(handle: u64) -> bool {
    with_mips(|m| match mip_record(m, handle) {
        Ok(r) => r.changes.iter().any(|c| c.open > 0),
        Err(kind) => {
            premise(kind, || format!("reads_pending({handle:#x})"));
            false
        }
    })
}

/// The handle is the title's no longer. Its texture is freed when no
/// submission in flight can read it and no slot shows it.
pub fn release(handle: u64) {
    let (old, dropped) = with_mips(|m| {
        let mut dropped = Vec::new();
        let pending = match mip_record(m, handle) {
            Ok(r) => r.changes.iter().any(|c| c.open > 0),
            Err(kind) => {
                premise(kind, || format!("release({handle:#x})"));
                return (None, dropped);
            }
        };
        if pending {
            premise(UNLANDED, || format!("handle {handle:#x} released with reads still to land (dropped as they land)"));
        }
        add(RELEASED, 1);
        if let Ok(r) = record_in(&mut m.slots, handle) {
            let_go(&mut m.store, r, &mut dropped);
        }
        (free(m, handle), dropped)
    });
    drop(old);
    retire_dropped_hosted(dropped);
}

/// The store's textures `r` uses (its found changes', the one it shows) are
/// let go: those no other user holds are kept ([`Store::release`]).
fn let_go(store: &mut Store, r: &Record, dropped: &mut Vec<Arc<Hosted>>) {
    for c in r.changes.iter().filter(|c| c.found) {
        if let (Some(name), Some(hosted)) = (c.name, &c.hosted) {
            store.release(name, hosted, dropped);
        }
    }
    if let (Some(name), Some((_, _, hosted))) = (r.shown_name, &r.shown) {
        store.release(name, hosted, dropped);
    }
}

/// The title's view write for a texture whose memory field is a handle: the
/// arguments of the console's device method 0x230 as the title's view writer
/// built them (`resource` the texture's description, `desc` the view's, with
/// the handle where the address was: words 10 and 11), and the slot. The
/// slot is made at the next submission after the texture's copies; a handle
/// with no texture yet, or not known, gets a null slot.
///
/// # Safety
/// `resource` and `desc` are readable for the call; `slot` is a descriptor
/// slot the title owns, or 0.
pub unsafe extern "system" fn view(resource: *const [u32; 14], desc: *const [u32; 16], slot: u64) {
    if resource.is_null() || desc.is_null() {
        premise(UNKNOWN, || "a view of a handle with no description".into());
        return;
    }
    // SAFETY: the caller's descriptions.
    let (resource, desc) = unsafe { (resource.read_unaligned(), desc.read_unaligned()) };
    view_of(&resource, &desc, slot, false);
}

/// [`view`], also for device method 0x230 called with a handle
/// (`via_device`: a view writer the front end does not replace; counted).
pub(crate) fn view_of(resource: &[u32; 14], desc: &[u32; 16], slot: u64, via_device: bool) {
    let _zone = larp_tracy::zone_fine!("mips: a view of a handle");
    let handle = u64::from(desc[10]) | u64::from(desc[11]) << 32;
    add(if via_device { VIEWS_DEVICE } else { VIEWS }, 1);
    let first = crate::resource::first_mip(desc);
    with_mips(|m| match record(m, handle) {
        Err(kind) => premise(kind, || format!("a view of {handle:#x} at slot {slot:#x}")),
        Ok(r) => {
            if crate::resource::placed_desc_key(resource) != r.key {
                let (texinfo, class) = (r.range.texinfo, r.range.class);
                premise(OTHER_DESC, || {
                    format!(
                        "a view of handle {handle:#x} (texinfo {texinfo:#x}, class {class:#x}) with description \
                         {resource:x?}, not the handle's {:x?}",
                        r.key
                    )
                });
            }
            // Levels below those shown that a change still on its way
            // brings: the title swapped them in before their reads landed.
            if let Some((shown, ..)) = r.shown
                && first < shown
                && r.changes.iter().any(|c| c.first <= first)
            {
                premise(UNLANDED, || {
                    format!("a view of handle {handle:#x} from level {first}, whose reads have not all landed (shown from {shown})")
                });
            }
        }
    });
    if slot != 0 {
        crate::descriptor::write_mip_view(slot, View::Placed(false, *resource, *desc));
    }
}


/// Where a storage request's destination `[at, at + len)` lies.
pub enum Destination {
    /// In title memory (none of this module's).
    Title,
    /// Inside a transient buffer ([`read_into`]): written there, in the
    /// memory the hold keeps until the request has ended ([`landed`]).
    Buffer(Hold),
    /// At a handle, or partly inside a buffer: no memory to write (counted,
    /// said once).
    Refused,
}

/// Where the storage queue writes a request's bytes, asked when the request
/// is enqueued and kept with it to its end (`larp_hle` dstorage
/// `enqueue_request`, `into_destination`, [`landed`]): from then on the
/// request names the memory, so a buffer's memory is held from then on.
pub fn destination(at: usize, len: usize) -> Destination {
    if is_handle(at as u64) {
        premise(OUTSIDE, || format!("a read names {at:#x}+{len:#x}: a handle, as its destination"));
        return Destination::Refused;
    }
    if BUFFERS.load(Relaxed) == 0 {
        return Destination::Title;
    }
    let end = at.saturating_add(len);
    let found = with_mips(|m| {
        let before = m.buffers.range(..=at).next_back().filter(|&(&a, b)| a + b.memory.len > at);
        let after = m.buffers.range(at..end).next().filter(|&(&a, _)| a > at);
        match (before, after) {
            (Some((&a, b)), None) if end <= a + b.memory.len => {
                Some(Destination::Buffer(Hold { memory: b.memory.clone(), from: at - a, len }))
            }
            (None, None) => Some(Destination::Title),
            _ => None,
        }
    });
    found.unwrap_or_else(|| {
        premise(OUTSIDE, || format!("a read into {at:#x}+{len:#x} runs past a mip handle's buffer"));
        Destination::Refused
    })
}

/// Adds `[from, to)` to `landed` (a buffer's pieces landed: disjoint ranges,
/// start to end), joined with those it meets or touches: the bytes it adds
/// to those covered, and whether it meets bytes already landed.
fn cover(landed: &mut BTreeMap<usize, usize>, from: usize, to: usize) -> (usize, bool) {
    let joined: Vec<(usize, usize)> =
        landed.range(..=to).rev().take_while(|&(_, &end)| end >= from).map(|(&s, &e)| (s, e)).collect();
    let (mut start, mut end, mut before, mut twice) = (from, to, 0, false);
    for (s, e) in joined {
        landed.remove(&s);
        twice |= s < to && e > from;
        before += e - s;
        start = start.min(s);
        end = end.max(e);
    }
    landed.insert(start, end);
    (end - start - before, twice)
}

/// A storage request into `into` ended, `ok` or failed (`larp_hle`
/// dstorage, on the worker, before the status entry after it is written).
/// If that lies in a transient buffer, the bytes it names are landed; the
/// buffer whose every byte has then landed is detiled here and its uploads
/// queued, and the changes this completes are completed here. The request's
/// hold on the buffer's memory goes at the end.
pub fn landed(into: Destination, ok: bool) {
    let Destination::Buffer(hold) = into else { return };
    if hold.len == 0 {
        return;
    }
    // The buffer, once all its bytes have landed, with what its change
    // needs for the detiling (or, a read for the check, the found texture).
    enum Work {
        Change { id: u64, shape: Arc<Shape>, hosted: Arc<Hosted>, new: (u32, u32), cpu: bool, image: Image, origin: (Kind, bool) },
        Check(Box<Check>, Image),
    }
    type Image = Option<(Option<larp_formats::texture::Layout>, u32)>;
    let (complete, early_dropped) = with_mips(|m| {
        let mut dropped = Vec::new();
        // The hold keeps the memory, so no other buffer starts at its
        // address: the entry there, if any, is the hold's buffer. None: every
        // byte of it had landed before, all this request's among them.
        let start = hold.memory.at as usize;
        let (from, len) = (hold.from, hold.len);
        let Some(b) = m.buffers.get_mut(&start) else {
            premise(OUTSIDE, || {
                format!("a request of {len:#x} bytes at {from:#x} of a buffer at {start:#x} landed after all its bytes had")
            });
            return (None, dropped);
        };
        let size = b.memory.len;
        if from + len > size {
            // (Not by `destination`, which refuses it: its bytes are not
            // counted.)
            let handle = b.handle;
            premise(OUTSIDE, || {
                format!("a request of {len:#x} bytes at {from:#x} of handle {handle:#x}'s buffer of {size:#x} runs past it")
            });
            return (None, dropped);
        }
        let (added, twice) = cover(&mut b.landed, from, from + len);
        b.covered += added;
        b.failed |= !ok;
        if twice {
            let handle = b.handle;
            premise(OUTSIDE, || {
                format!(
                    "a request of {len:#x} bytes at {from:#x} of handle {handle:#x}'s buffer of {size:#x} brings bytes \
                     that had landed (requests that overlap): counted once"
                )
            });
        }
        if b.covered < size {
            return (None, dropped);
        }
        let Some(mut b) = m.buffers.remove(&start) else {
            return (None, dropped);
        };
        BUFFERS.fetch_sub(1, Relaxed);
        let handle = b.handle;
        if b.failed {
            premise(UNLANDED, || format!("a read into handle {handle:#x}'s buffer failed: its levels are not uploaded"));
        }
        // A read for the check alone: compared whether the handle lives or
        // not, with no change to wait for it.
        if let Some(check) = b.check.take() {
            if b.failed {
                return (None, dropped);
            }
            let image = (check.shifted && check.first > 0).then(|| (shifted_layout(&check.key, check.first), check.first));
            return (Some((b, Work::Check(check, image))), dropped);
        }
        let Ok(r) = record_in(&mut m.slots, handle) else { return (None, dropped) };
        let Some(id) = b.change else { return (None, dropped) };
        let cpu = r.range.cpu_read;
        let origin = (r.range.kind, r.range.shifted);
        let Some(c) = r.changes.iter_mut().find(|c| c.id == id) else { return (None, dropped) };
        if let (Some(shape), Some(hosted), false) = (c.shape.clone(), c.hosted.clone(), b.failed) {
            let image = (r.range.shifted && c.first > 0).then(|| (shifted_layout(&r.key, c.first), c.first));
            return (Some((b, Work::Change { id, shape, hosted, new: c.new, cpu, image, origin })), dropped);
        }
        // (Nothing to detile: the change goes on without it.)
        c.open -= 1;
        advance(&mut m.store, handle, r, &mut dropped);
        (None, dropped)
    });
    retire_dropped_hosted(early_dropped);
    let Some((b, work)) = complete else { return };
    let handle = b.handle;
    let shifted_image = |image: Image| match image {
        Some((Some(layout), first)) => Some((layout, first)),
        Some((None, first)) => {
            premise(PLACE, || {
                format!(
                    "the layout library knows no console layout of handle {handle:#x}'s description shifted to level \
                     {first}: its read is detiled by the full one"
                )
            });
            None
        }
        None => None,
    };
    // SAFETY: every byte of it has landed.
    let bytes = unsafe { b.memory.bytes() };
    let (id, d, shape, new, origin) = match work {
        Work::Check(check, image) => {
            let image = shifted_image(image);
            let d = detile(&check.shape, &check.hosted, check.new, b.offset, bytes, false, image.as_ref(), DETILED_BYTES, true);
            // (Its upload is not queued: the found texture stays as it is.)
            compare(&check, handle, &d.hashes);
            return;
        }
        Work::Change { id, shape, hosted, new, cpu, image, origin } => {
            let image = shifted_image(image);
            let d = detile(&shape, &hosted, new, b.offset, bytes, cpu, image.as_ref(), DETILED_BYTES, kept_check());
            (id, d, shape, new, origin)
        }
    };
    if d.misplaced {
        let (offset, size) = (b.offset, b.memory.len);
        premise(PLACE, || {
            format!(
                "a read {offset:#x}+{size:#x} of handle {handle:#x} does not hold whole the levels {}..{} it brings where \
                 the layout puts them (size {:#x}, slice size {:#x}, {} slices, {:?}, thick {}, {} samples): what it \
                 does not hold whole is not uploaded",
                new.0,
                new.1,
                shape.layout().size,
                shape.layout().slice_size,
                shape.layout().slices,
                shape.layout().desc.dimension,
                shape.layout().thick,
                shape.layout().desc.samples,
            )
        });
    }
    // The buffer goes here, its bytes in upload memory: the map's reference
    // to its memory with it, which the memory outlives while a request still
    // holds it.
    drop(b);
    let dropped = with_mips(|m| {
        let mut dropped = Vec::new();
        let Ok(r) = record_in(&mut m.slots, handle) else { return dropped };
        // Queued under the handles' lock, before a completion it allows.
        if let Some(upload) = d.upload {
            queue([upload]);
        }
        for (slice, image) in d.cpu {
            r.cpu_slices.insert(slice, image);
        }
        if r.range.cpu_read && r.cpu_image.is_none() {
            r.cpu_image = cpu_image_of(r, &shape);
        }
        let Some(c) = r.changes.iter_mut().find(|c| c.id == id) else { return dropped };
        c.done.extend(d.done);
        c.hashes.extend(d.hashes.into_iter().map(|(piece, hash)| (piece, (hash, origin.0, origin.1))));
        c.open -= 1;
        advance(&mut m.store, handle, r, &mut dropped);
        dropped
    });
    retire_dropped_hosted(dropped);
}

/// `D3D12_TEXTURE_DATA_PLACEMENT_ALIGNMENT`.
const PLACEMENT: u64 = 512;

/// What a buffer's detiling made.
struct Detiled {
    upload: Option<Op>,
    /// The upload memory's mapping, from the start of its buffer (the
    /// footprints' offsets are from there): null with no upload.
    base: *const u8,
    /// The pieces detiled, (level, slice).
    done: Vec<(u32, u32)>,
    /// A level the change brings lies partly in the buffer, or none whole.
    misplaced: bool,
    /// Level 0's slices as plain images, for [`cpu_image`].
    cpu: Vec<(u32, Vec<u8>)>,
    /// Asked for ([`kept_check`]): a hash of each piece detiled, (level,
    /// slice).
    hashes: Vec<((u32, u32), u64)>,
}

/// A hash of a piece detiled into upload memory at `data` (its footprint's
/// offset from there): the bytes of its rows, not the rows' padding.
///
/// # Safety
/// `data` holds the footprint.
unsafe fn piece_hash(data: *const u8, f: &D3D12_PLACED_SUBRESOURCE_FOOTPRINT, rows: u32, row_bytes: u64) -> u64 {
    let mut h = blake3::Hasher::new();
    let (rows, pitch) = (rows as usize, f.Footprint.RowPitch as usize);
    for row in 0..f.Footprint.Depth as usize * rows {
        // SAFETY: the caller's.
        h.update(unsafe { std::slice::from_raw_parts(data.add(f.Offset as usize + row * pitch), row_bytes as usize) });
    }
    let bytes = h.finalize();
    u64::from_le_bytes(bytes.as_bytes()[..8].try_into().expect("eight bytes"))
}

/// The console layout of the description `key` shifted to start at level
/// `first`, as the title shifts it (`desc_rewrite_texture_srv_mip_range`
/// 0x144ECC6C6: the width and the height shifted right by `first`, `first`
/// levels fewer).
fn shifted_layout(key: &[u32; 14], first: u32) -> Option<larp_formats::texture::Layout> {
    let mut k = *key;
    let width = ((u64::from(k[5]) << 32) | u64::from(k[4])) >> (first & 0x3F);
    k[4] = width as u32;
    k[5] = (width >> 32) as u32;
    k[6] >>= first & 0x1F;
    let levels = ((k[7] >> 16) as u16).wrapping_sub(first as u16);
    k[7] = (k[7] & 0xFFFF) | (u32::from(levels) << 16);
    crate::resource::placed_layout(&k)
}

/// Where the layout puts level `level` of slice `slice` in the range's
/// image: `[start, end)`.
fn place(layout: &larp_formats::texture::Layout, level: u32, slice: u32) -> (u64, u64) {
    let m = &layout.mips[level as usize];
    let start = u64::from(slice) * layout.slice_size + m.offset;
    let extent = match m.tail {
        Some(_) => layout.alignment,
        None => u64::from(m.pitch) * u64::from(m.rows) * u64::from(layout.desc.element_bytes),
    };
    (start, start + extent)
}

/// The subresource of `hosted` (of `shape`) that holds title level `level`
/// of slice `slice`, if it holds it.
fn subresource(shape: &Shape, hosted: &Hosted, level: u32, slice: u32) -> Option<u32> {
    let (base, held) = shape.levels();
    if level < held.max(base) {
        return None;
    }
    let d = hosted.desc();
    let mips = u32::from(d.MipLevels).max(1);
    let slices = if d.Dimension == D3D12_RESOURCE_DIMENSION_TEXTURE3D { 1 } else { u32::from(d.DepthOrArraySize).max(1) };
    (level - base < mips && slice < slices).then_some(slice * mips + level - base)
}

/// The footprint of subresource `sub` of a texture of description `d`, its
/// rows, the bytes of a row with no padding, and its bytes.
fn footprint(d: &D3D12_RESOURCE_DESC, sub: u32) -> Option<(D3D12_PLACED_SUBRESOURCE_FOOTPRINT, u32, u64, u64)> {
    let host = crate::host::host()?;
    let mut footprint = D3D12_PLACED_SUBRESOURCE_FOOTPRINT::default();
    let (mut rows, mut row_bytes, mut bytes) = (0u32, 0u64, 0u64);
    // SAFETY: outputs for one subresource.
    unsafe {
        host.device.GetCopyableFootprints(
            d,
            sub,
            1,
            0,
            Some(&mut footprint),
            Some(&mut rows),
            Some(&mut row_bytes),
            Some(&mut bytes),
        );
    }
    (bytes != u64::MAX && bytes > 0).then_some((footprint, rows, row_bytes, bytes))
}

/// `layout` with the levels `pieces` names of slice `slice` placed where they
/// lie in a buffer that holds the range's image from `offset`, `len` bytes:
/// one slice of the buffer's size, those levels at their offsets in it (the
/// others at 0, never detiled from it). Its detiling of a level reads the
/// level's bytes where the full layout's would read them in the image.
fn relocated(
    layout: &larp_formats::texture::Layout,
    slice: u32,
    offset: u64,
    len: u64,
    pieces: &[(u32, u32)],
    shift: u32,
) -> larp_formats::texture::Layout {
    let mut r = layout.clone();
    r.slices = 1;
    r.slice_size = len;
    r.size = len;
    for (level, m) in r.mips.iter_mut().enumerate() {
        m.offset = if pieces.contains(&(level as u32 + shift, slice)) { place(layout, level as u32, slice).0 - offset } else { 0 };
    }
    r
}

/// Detiles the levels of `new` whose bytes lie whole in a buffer holding the
/// range's image from `offset` (`bytes`) into upload memory, as uploads into
/// `hosted`, of `shape`. A buffer that holds the whole image is detiled by
/// the layout as it is, whatever its kind (a volume's one level set, read
/// whole). A buffer that holds a part of it is cut by the levels' places,
/// for which the layout's slices must be the title's: one after the other,
/// every level of a slice in it (not 3D, thick or several samples).
///
/// `image`: the layout the range's bytes are in and the title level its
/// level 0 is, where that is not the texture's own ([`Range::shifted`]).
/// The bytes detiled are counted in `count`. With `hashes`, each piece
/// detiled is hashed ([`Detiled::hashes`]).
#[allow(clippy::too_many_arguments)]
fn detile(
    shape: &Shape,
    hosted: &Arc<Hosted>,
    new: (u32, u32),
    offset: u64,
    bytes: &[u8],
    cpu: bool,
    image: Option<&(larp_formats::texture::Layout, u32)>,
    count: usize,
    hashes: bool,
) -> Detiled {
    let _zone = larp_tracy::zone!("mips: detile a read");
    let mut d = Detiled {
        upload: None,
        base: std::ptr::null(),
        done: Vec::new(),
        misplaced: false,
        cpu: Vec::new(),
        hashes: Vec::new(),
    };
    let (layout, shift) = match image {
        Some((layout, shift)) => (layout, *shift),
        None => (shape.layout(), 0),
    };
    let three_d = layout.desc.dimension == larp_formats::texture::Dimension::Tex3d;
    let len = bytes.len() as u64;
    let end = offset + len;
    let whole = offset == 0 && len >= layout.size;
    if !whole && (layout.thick || three_d || layout.desc.samples != 1) {
        d.misplaced = true;
        return d;
    }
    let slices = if three_d { 1 } else { layout.slices };
    let mut pieces = Vec::new();
    for level in new.0.max(shift)..new.1.min(layout.desc.mips + shift) {
        for slice in 0..slices {
            if whole {
                pieces.push((level, slice));
                continue;
            }
            let (a, b) = place(layout, level - shift, slice);
            if a >= offset && b <= end {
                pieces.push((level, slice));
            } else if a < end && b > offset {
                d.misplaced = true;
            }
        }
    }
    if pieces.is_empty() {
        d.misplaced = true;
        return d;
    }
    // Each piece's footprint in the upload memory, from its start.
    let mut parts = Vec::with_capacity(pieces.len());
    let mut total = 0u64;
    for &(level, slice) in &pieces {
        let Some(sub) = subresource(shape, hosted, level, slice) else {
            d.misplaced = true;
            continue;
        };
        let Some((mut f, rows, row_bytes, n)) = footprint(hosted.desc(), sub) else {
            d.misplaced = true;
            continue;
        };
        total = total.next_multiple_of(PLACEMENT);
        f.Offset = total;
        total += n;
        parts.push((level, slice, sub, f, rows, row_bytes));
    }
    if parts.is_empty() {
        return d;
    }
    let Some((buffer, at, data, lease)) = crate::texevents::upload_memory_leased(total) else {
        add(NO_UPLOAD, 1);
        return d;
    };
    let mut copies = Vec::with_capacity(parts.len());
    let slices: BTreeSet<u32> = parts.iter().map(|p| p.1).collect();
    for slice in slices {
        // (The title's slice in the layout as it is; the one slice of a
        // relocated one.)
        // Whole reads already use the full layout. Borrow it instead of
        // cloning its mip metadata once per array/cube slice.
        let relocated_layout;
        let (r, in_layout) = if whole {
            (layout, slice)
        } else {
            relocated_layout = relocated(layout, slice, offset, len, &pieces, shift);
            (&relocated_layout, 0)
        };
        let these: Vec<&(u32, u32, u32, D3D12_PLACED_SUBRESOURCE_FOOTPRINT, u32, u64)> =
            parts.iter().filter(|p| p.1 == slice).collect();
        let detile_parts: Vec<crate::texture::Part> = these
            .iter()
            .map(|&&(mip, _, _, footprint, rows, _)| crate::texture::Part { mip: mip - shift, slice: in_layout, footprint, rows })
            .collect();
        if !crate::texture::detile_into(r, bytes, data, &detile_parts) {
            add(NOT_DETILED, 1);
            continue;
        }
        for &&(level, slice, sub, f, rows, row_bytes) in &these {
            d.done.push((level, slice));
            if hashes {
                // SAFETY: the upload memory holds the footprint, written by
                // the detiling just now.
                d.hashes.push(((level, slice), unsafe { piece_hash(data, &f, rows, row_bytes) }));
            }
            add(count, u64::from(f.Footprint.RowPitch) * u64::from(rows) * u64::from(f.Footprint.Depth));
            let mut f = f;
            f.Offset += at;
            copies.push((sub, f));
        }
        // The title's CPU reads level 0: a plain image of it, tight rows.
        if cpu && these.iter().any(|p| p.0 == 0) {
            let m = &layout.mips[0];
            let row_bytes = m.width as usize * layout.desc.element_bytes as usize;
            let mut image = vec![0u8; row_bytes * m.height as usize];
            let slice_bytes = image.len();
            if r.detile(bytes, 0, in_layout, &mut image, row_bytes, slice_bytes).is_ok() {
                d.cpu.push((slice, image));
            }
        }
    }
    if !copies.is_empty() {
        // Pre-create the D3D12MA placed host texture off the submit thread
        // (we are already lock-free on a background worker / placing thread).
        if crate::perf_flags::opt_tex_workers() {
            let _ = hosted.texture(crate::texevents::Maker::Thread);
        }
        d.upload = Some(Op::Upload { into: hosted.clone(), buffer, copies, lease });
        d.base = data.wrapping_sub(at as usize).cast_const();
    }
    d
}

/// The plain image of level 0 of `r` (of `shape`'s layout), once each of its
/// slices was detiled.
fn cpu_image_of(r: &mut Record, shape: &Shape) -> Option<CpuImage> {
    let layout = shape.layout();
    if (r.cpu_slices.len() as u32) < layout.slices {
        return None;
    }
    let m = layout.mips.first()?;
    let slices = std::mem::take(&mut r.cpu_slices);
    let bytes: Vec<u8> = slices.into_values().flatten().collect();
    Some(CpuImage {
        bytes: bytes.into(),
        width: layout.desc.width,
        height: layout.desc.height,
        depth: layout.slices,
        row_bytes: m.width * layout.desc.element_bytes,
        rows: m.height,
    })
}

/// Completes `r`'s changes that are complete, oldest first: each only once
/// the one before it is.
fn advance(store: &mut Store, handle: u64, r: &mut Record, dropped: &mut Vec<Arc<Hosted>>) {
    while r.changes.front().is_some_and(|c| c.issued && c.open == 0) {
        let Some(c) = r.changes.pop_front() else { break };
        complete(store, handle, r, c, dropped);
    }
}

/// The change `c` of `handle` is complete: the levels it keeps are copied on
/// the card from the texture the handle shows into its own, which the
/// handle shows from now on, and the drain makes the slots showing the
/// handle again after those copies. Its texture enters the store if it
/// holds every piece of its levels; the texture shown before is let go
/// ([`Store::release`]). A change found in the store shows its texture with
/// no copy (module comment, "Kept textures": the order).
fn complete(store: &mut Store, handle: u64, r: &mut Record, c: Change, dropped: &mut Vec<Arc<Hosted>>) {
    let (Some(shape), Some(hosted)) = (c.shape, c.hosted) else { return };
    if c.found {
        let Some(name) = c.name else {
            dropped.push(hosted);
            return;
        };
        // The texture it shows already: the change's hold is let go.
        if r.shown.as_ref().is_some_and(|(_, _, h)| Arc::ptr_eq(h, &hosted)) {
            store.release(name, &hosted, dropped);
            dropped.push(hosted);
            return;
        }
        exchange(handle, r, c.first, shape.clone(), hosted.clone(), Vec::new());
        if let (Some(old_name), Some((_, _, old))) = (r.shown_name, &r.shown) {
            store.release(old_name, old, dropped);
        }
        if let Some((_, _, old)) = r.shown.replace((c.first, shape, hosted)) {
            dropped.push(old);
        }
        (r.shown_name, r.shown_whole, r.shown_hashes) = (Some(name), true, c.found_hashes);
        return;
    }
    let layout = shape.layout();
    let slices = if layout.desc.dimension == larp_formats::texture::Dimension::Tex3d { 1 } else { layout.slices };
    let missing = (c.new.0..c.new.1.min(layout.desc.mips))
        .flat_map(|level| (0..slices).map(move |slice| (level, slice)))
        .filter(|p| !c.done.contains(p))
        .count();
    if missing > 0 {
        premise(PLACE, || {
            format!(
                "handle {handle:#x}: {missing} of the (level, slice) pieces of levels {}..{} it brings were in no read \
                 whole: not uploaded",
                c.new.0, c.new.1
            )
        });
    }
    // The levels it holds already, with nothing brought: no change.
    if c.new.0 == c.new.1 && r.shown.as_ref().is_some_and(|(first, ..)| *first == c.first) {
        dropped.push(hosted);
        return;
    }
    // Whether it will hold every piece of its levels, and their hashes.
    let mut whole = missing == 0;
    let mut hashes = c.hashes;
    let mut ops = Vec::new();
    let kept: Vec<u32> = (c.first..layout.desc.mips).filter(|l| !(c.new.0..c.new.1).contains(l)).collect();
    if !kept.is_empty() {
        match &r.shown {
            Some((_, old_shape, old)) => {
                whole &= r.shown_whole;
                let mut subresources = Vec::new();
                let mut lacking = 0;
                let mut bytes = 0;
                for &level in &kept {
                    let level_bytes = {
                        let (a, b) = place(layout, level, 0);
                        b.saturating_sub(a)
                    };
                    for slice in 0..slices {
                        match (subresource(old_shape, old, level, slice), subresource(&shape, &hosted, level, slice)) {
                            (Some(from), Some(to)) => {
                                subresources.push((from, to));
                                bytes += level_bytes;
                                if let Some(&h) = r.shown_hashes.as_ref().and_then(|h| h.get(&(level, slice))) {
                                    hashes.insert((level, slice), h);
                                }
                            }
                            _ => lacking += 1,
                        }
                    }
                }
                if lacking > 0 {
                    whole = false;
                    premise(PLACE, || format!("handle {handle:#x}: {lacking} pieces of the levels it keeps are not in its texture"));
                }
                add(CARD_COPIES, subresources.len() as u64);
                add(CARD_BYTES, bytes);
                if !subresources.is_empty() {
                    ops.push(Op::Copy { from: old.clone(), into: hosted.clone(), subresources });
                }
            }
            None => {
                whole = false;
                premise(PLACE, || {
                    format!("handle {handle:#x} keeps levels {kept:?} it never held (its first change brought none): not uploaded")
                });
            }
        }
    }
    exchange(handle, r, c.first, shape.clone(), hosted.clone(), ops);
    let hashes = kept_check().then(|| Arc::new(hashes));
    let indexed = match c.name {
        Some(name) if whole => store.enter(name, r.key, &hosted, hashes.clone(), dropped).then_some(name),
        _ => None,
    };
    if let (Some(old_name), Some((_, _, old))) = (r.shown_name, &r.shown) {
        store.release(old_name, old, dropped);
    }
    if let Some((_, _, old)) = r.shown.replace((c.first, shape, hosted)) {
        dropped.push(old);
    }
    (r.shown_name, r.shown_whole, r.shown_hashes) = (indexed, whole, hashes);
}

/// `hosted` (of `shape`, from title level `first`) is `handle`'s texture
/// from now on, after `ops`: the registry's entry and the ops under the
/// queue's lock, so a drain takes both or neither (its making of the
/// handle's slots finds the new entry). A texture no drain has sent waits
/// behind the handle's entry until the drain that takes these ops has
/// sent them (`crate::texevents::handle_shows`, `handle_sent`): that drain
/// finds it waiting, as the registry has it before the ops are queued.
fn exchange(handle: u64, r: &Record, first: u32, shape: Arc<Shape>, hosted: Arc<Hosted>, mut ops: Vec<Op>) {
    ops.push(Op::Shows { handle, hosted: hosted.clone() });
    add(EXCHANGED, 1);
    let mut queued = OPS.lock().unwrap_or_else(|e| e.into_inner());
    crate::texevents::handle_shows(handle, r.key, first, shape, hosted);
    queued.extend(ops);
    OPS_PENDING.store(true, Release);
}

/// A plain image of a texture's level ([`cpu_image`]: level 0;
/// [`level_image`]: the level asked for): tight rows (of blocks for a
/// block-compressed format), slices in order.
#[derive(Clone, Debug)]
pub struct CpuImage {
    pub bytes: std::sync::Arc<[u8]>,
    /// The level's width and height in texels, and its depth (a volume's)
    /// or slices.
    pub width: u32,
    pub height: u32,
    pub depth: u32,
    /// The bytes of one row (of blocks) in `bytes`, and the rows of a slice.
    pub row_bytes: u32,
    pub rows: u32,
}

/// The plain image of level 0 kept for a handle handed out with
/// [`Range::cpu_read`]; none while level 0 has not been detiled for it.
pub fn cpu_image(handle: u64) -> Option<CpuImage> {
    with_mips(|m| match mip_record(m, handle) {
        Ok(r) => r.cpu_image.clone(),
        Err(kind) => {
            premise(kind, || format!("cpu_image({handle:#x})"));
            None
        }
    })
}

// ---------------------------------------------------------------------------
// Kept textures (module comment).

/// Frames after a drop when its bytes are taken to be free space of the
/// heaps by the allocator's own count: the slots that showed the texture keep it for up to
/// `crate::texevents`' two frames of linger, and its memory goes when the
/// submissions running at the drop have finished (`crate::host::retire`).
const GOING_FRAMES: u64 = 3;

/// A texture of the store.
struct Stored {
    hosted: Arc<Hosted>,
    /// The description it is of: a name found with another is not taken.
    key: [u32; 14],
    /// The handles that show it and the open changes that took it; none:
    /// kept, at `since` in [`Store::kept`], of `bytes`.
    users: u32,
    since: u64,
    bytes: u64,
    /// With [`kept_check`]: its pieces' hashes.
    hashes: Option<Arc<Hashes>>,
}

/// Every complete mip texture on the card by its name (module comment,
/// "Kept textures"). Under the handles' lock.
#[derive(Default)]
struct Store {
    by_name: FxHashMap<Name, Stored>,
    /// The kept side, least recently kept first: by when, the name.
    kept: BTreeMap<u64, Name>,
    tick: u64,
    kept_bytes: u64,
    /// Bytes dropped that the system may count still: submissions started
    /// and the frame at the drop, the bytes.
    going: VecDeque<(u64, u64, u64)>,
    /// The frame of the last look at the card's memory ([`Store::trim`]).
    looked: Option<u64>,
    /// The kept-side ceiling at that look (zero without a budget).
    limit: u64,
    /// The frame at which `limit` last changed (cooldown against rapid oscillation).
    limit_changed_frame: Option<u64>,
    /// Whether `limit` was contracted for card-memory pressure at that look.
    pressure_mode: bool,
    /// Whether the card's memory was at/over target (or unreported) at that look.
    over_target: bool,
    /// Whether the card's memory was at/over `hard_ceiling`.
    critical: bool,
    /// Whether `f.used` was within `PAGING_STALL_SYSTEM_FLOOR` (`256 MiB`) of
    /// DXGI `f.system` (or no budget was reported) so evictions are unbounded.
    near_system_wall: bool,
    /// Whether `cardmem::in_paging_stall()` was active at the last frame look.
    in_paging_stall: bool,
    /// Bytes evicted during the current frame (`self.looked`) so large contractions
    /// drain smoothly (`<= 24–32 MiB/frame`) instead of spiking one frame.
    frame_evicted_bytes: u64,
}

/// Lock-free mirrors of `Store`'s kept-side state so `mips::submission()` and
/// `mips::kept_bytes()` skip the global `MIPS` mutex when already trimmed this
/// frame or when no textures are kept.
static KEPT_COUNT: AtomicU64 = AtomicU64::new(0);
static KEPT_BYTES_ATOMIC: AtomicU64 = AtomicU64::new(0);
static STORE_LOOKED_FRAME: AtomicU64 = AtomicU64::new(u64::MAX);
static STORE_LIMIT: AtomicU64 = AtomicU64::new(0);
/// Frame in which `Store::trim` already reached its per-frame eviction byte cap
/// (while neither `near_system_wall` nor `in_paging_stall` was active), letting
/// remaining `mips::submission()` calls in the same frame skip locking `MIPS`.
static STORE_BUDGET_DONE_FRAME: AtomicU64 = AtomicU64::new(u64::MAX);

/// Lightweight always-on kept-mip hit/miss/saved-read counters surfaced in
/// `hostmem::line()` (including release builds).
static REL_FROM_KEPT: AtomicU64 = AtomicU64::new(0);
static REL_FROM_SHOWN: AtomicU64 = AtomicU64::new(0);
static REL_NOT_FOUND: AtomicU64 = AtomicU64::new(0);
static REL_READS_SAVED: AtomicU64 = AtomicU64::new(0);
static REL_READ_BYTES_SAVED: AtomicU64 = AtomicU64::new(0);

/// Live loaded handles whose upload has not yet been marked sent (`mips::sent`).
/// When 0, `mips::sent` returns lock-free without acquiring `MIPS`.
static LOADED_UNSENT: AtomicU64 = AtomicU64::new(0);

impl Store {
    #[inline]
    fn sync_atomics(&self) {
        KEPT_COUNT.store(self.kept.len() as u64, Relaxed);
        KEPT_BYTES_ATOMIC.store(self.kept_bytes, Relaxed);
    }

    #[inline]
    fn sync_budget_done(&self, frame: u64, byte_budget: u64) {
        if !self.near_system_wall
            && !self.in_paging_stall
            && byte_budget < u64::MAX
            && self.frame_evicted_bytes >= byte_budget
        {
            STORE_BUDGET_DONE_FRAME.store(frame, Release);
        } else if STORE_BUDGET_DONE_FRAME.load(Relaxed) == frame {
            STORE_BUDGET_DONE_FRAME.store(u64::MAX, Release);
        }
    }

    /// The texture of `name` for a change of a handle of description `key`
    /// (texinfo `texinfo`, for the premise), now one of its users, with its
    /// hashes; none: not on the card (counted).
    fn find(&mut self, name: Name, key: &[u32; 14], texinfo: usize) -> Option<(Arc<Hosted>, Option<Arc<Hashes>>)> {
        let Some(s) = self.by_name.get_mut(&name) else {
            REL_NOT_FOUND.fetch_add(1, Relaxed);
            add(NOT_FOUND, 1);
            return None;
        };
        if s.key != *key {
            let other = s.key;
            premise(KEPT_OTHER_DESC, || {
                format!("{name:?} (texinfo {texinfo:#x}) asked for with description {key:x?}; the store's is of {other:x?}")
            });
            REL_NOT_FOUND.fetch_add(1, Relaxed);
            add(NOT_FOUND, 1);
            return None;
        }
        if s.hosted.unmade() {
            REL_NOT_FOUND.fetch_add(1, Relaxed);
            add(NOT_FOUND, 1);
            return None;
        }
        let was_kept = s.users == 0;
        if was_kept {
            self.kept.remove(&s.since);
            self.kept_bytes = self.kept_bytes.saturating_sub(s.bytes);
            REL_FROM_KEPT.fetch_add(1, Relaxed);
            add(FROM_KEPT, 1);
        } else {
            REL_FROM_SHOWN.fetch_add(1, Relaxed);
            add(FROM_SHOWN, 1);
        }
        s.users += 1;
        let out = Some((s.hosted.clone(), s.hashes.clone()));
        if was_kept {
            self.sync_atomics();
        }
        out
    }

    /// `hosted`, a complete texture of `name` that a handle shows from now
    /// on, made by a change that was not found: the store's, with that
    /// handle its user, unless a texture of the name has users already (it
    /// was read again while another was on its way: shown, not indexed). A
    /// kept one of the name is dropped for it.
    fn enter(
        &mut self,
        name: Name,
        key: [u32; 14],
        hosted: &Arc<Hosted>,
        hashes: Option<Arc<Hashes>>,
        dropped: &mut Vec<Arc<Hosted>>,
    ) -> bool {
        if let Some(s) = self.by_name.get(&name) {
            if s.users > 0 {
                add(NOT_INDEXED, 1);
                return false;
            }
            self.kept.remove(&s.since);
            self.kept_bytes = self.kept_bytes.saturating_sub(s.bytes);
            add(SUPERSEDED, 1);
        }
        if let Some(old) = self
            .by_name
            .insert(name, Stored { hosted: hosted.clone(), key, users: 1, since: 0, bytes: 0, hashes })
        {
            dropped.push(old.hosted);
        }
        self.sync_atomics();
        true
    }

    /// One user of `name`'s texture `hosted` lets it go (a handle released,
    /// another texture shown in its place, a found change discarded). With
    /// none left it is kept, if the host made it; else it leaves the store.
    fn release(&mut self, name: Name, hosted: &Arc<Hosted>, dropped: &mut Vec<Arc<Hosted>>) {
        let Some(s) = self.by_name.get_mut(&name).filter(|s| Arc::ptr_eq(&s.hosted, hosted)) else { return };
        s.users = s.users.saturating_sub(1);
        if s.users > 0 {
            return;
        }
        let Some(bytes) = s.hosted.bytes() else {
            if let Some(old) = self.by_name.remove(&name) {
                dropped.push(old.hosted);
            }
            return;
        };
        self.tick += 1;
        (s.since, s.bytes) = (self.tick, bytes);
        self.kept.insert(self.tick, name);
        self.kept_bytes += bytes;
        self.sync_atomics();
        add(KEPT_ENTERED, 1);
        self.trim(dropped, SUBMIT_MAX_EVICTS);
    }

    /// Drops kept textures, least recently kept first, until the host
    /// textures' heaps have the free space the card's budget asks for
    /// (module comment, "The limit"; the bytes dropped whose textures may
    /// not have gone yet count as free). With no budget reported, nothing
    /// is kept. The card is queried once a frame. The ceiling is enforced
    /// at every keep because a frame can release tens of textures; while
    /// card usage is under target, evictions per call are capped to
    /// `max_evicts` so neither `larp-submit` nor title threads stall on a
    /// large burst drop.
    fn trim(&mut self, dropped: &mut Vec<Arc<Hosted>>, max_evicts: usize) {
        if self.kept.is_empty() {
            return;
        }
        let frame = crate::frame::current();
        if self.looked == Some(frame) {
            if crate::cardmem::in_paging_stall() {
                self.in_paging_stall = true;
            }
            if crate::cardmem::figures()
                .is_some_and(|f| f.used.saturating_add(PAGING_STALL_SYSTEM_FLOOR) >= f.system)
            {
                self.near_system_wall = true;
            }
            let cap_evicts = if self.near_system_wall {
                usize::MAX
            } else if self.critical || self.in_paging_stall || self.over_target {
                max_evicts.saturating_mul(4)
            } else {
                max_evicts
            };
            let byte_budget = frame_evict_byte_budget(
                self.near_system_wall,
                self.over_target,
                self.critical,
                self.in_paging_stall,
            );
            self.trim_to_limit(frame, dropped, self.pressure_mode, cap_evicts, byte_budget);
            self.sync_budget_done(frame, byte_budget);
            return;
        }
        self.looked = Some(frame);
        self.frame_evicted_bytes = 0;
        let finished = crate::host::finished();
        self.going.retain(|&(started, at, _)| finished < started || frame < at + GOING_FRAMES);
        let Some(f) = crate::cardmem::figures() else {
            premise(KEPT_NO_BUDGET, || {
                "the system reports no budget for the card's memory: nothing is kept, or up to LARP_KEPT_MIPS_MB if set"
                    .into()
            });
            self.limit = kept_limit(None, kept_cap());
            self.limit_changed_frame = Some(frame);
            self.pressure_mode = self.limit == 0;
            self.over_target = self.limit == 0;
            self.critical = self.limit == 0;
            self.near_system_wall = self.limit == 0;
            self.in_paging_stall = false;
            STORE_LIMIT.store(self.limit, Relaxed);
            self.trim_to_limit(frame, dropped, self.pressure_mode, usize::MAX, u64::MAX);
            STORE_BUDGET_DONE_FRAME.store(u64::MAX, Release);
            STORE_LOOKED_FRAME.store(frame, Release);
            return;
        };
        let cap = kept_cap();
        let base = kept_limit(Some(f.target()), cap);
        let tuned = crate::cardmem::opt_vram_tune();
        let max_override = if tuned && cap.is_none() { kept_max_override() } else { None };
        let texheap = crate::texheap::bytes();
        let texheap_free = texheap.map_or(0, |[heaps, taken]| heaps.saturating_sub(taken));
        let going_before: u64 = self.going.iter().map(|g| g.2).sum();
        let eff_reserve = if tuned && cap.is_none() { soft_reserve(f.reserve()) } else { f.reserve() };
        let in_paging_stall = crate::cardmem::in_paging_stall();
        let in_cooldown = self
            .limit_changed_frame
            .is_some_and(|at| frame < at.saturating_add(KEPT_LIMIT_COOLDOWN_FRAMES));
        let new_limit = dynamic_kept_limit_with_cooldown(
            f,
            base,
            self.kept_bytes,
            texheap_free.saturating_add(going_before),
            texheap.is_some(),
            self.limit,
            cap.is_some(),
            tuned,
            max_override,
            in_paging_stall,
            in_cooldown,
        );
        if self.limit_changed_frame.is_none() || new_limit != self.limit {
            self.limit_changed_frame = Some(frame);
        }
        self.limit = new_limit;
        self.over_target = f.used >= f.target();
        self.critical = f.used >= f.hard_ceiling();
        self.near_system_wall = f.used.saturating_add(PAGING_STALL_SYSTEM_FLOOR) >= f.system;
        self.in_paging_stall = in_paging_stall;
        self.pressure_mode = self.over_target || f.target().saturating_sub(f.used) < eff_reserve;
        STORE_LIMIT.store(self.limit, Relaxed);
        let cap_evicts = if self.near_system_wall {
            usize::MAX
        } else if self.critical || self.in_paging_stall || self.over_target {
            max_evicts.saturating_mul(4)
        } else {
            max_evicts
        };
        let byte_budget = frame_evict_byte_budget(
            self.near_system_wall,
            self.over_target,
            self.critical,
            self.in_paging_stall,
        );
        let mut evicted = self.trim_to_limit(frame, dropped, self.pressure_mode, cap_evicts, byte_budget);
        if (!tuned || cap.is_some()) && texheap.is_some() {
            let going: u64 = self.going.iter().map(|g| g.2).sum();
            let asked = f.used.saturating_add(eff_reserve).saturating_sub(f.target());
            if asked > 0 {
                let mut free = texheap_free + going;
                while free < asked && evicted < cap_evicts && self.frame_evicted_bytes < byte_budget {
                    let Some(bytes) = self.drop_oldest(frame, dropped, true) else { break };
                    self.frame_evicted_bytes = self.frame_evicted_bytes.saturating_add(bytes);
                    free += bytes;
                    evicted += 1;
                }
            }
        }
        self.sync_budget_done(frame, byte_budget);
        STORE_LOOKED_FRAME.store(frame, Release);
    }

    fn trim_to_limit(
        &mut self,
        frame: u64,
        dropped: &mut Vec<Arc<Hosted>>,
        for_pressure: bool,
        max_evicts: usize,
        byte_budget: u64,
    ) -> usize {
        let mut evicted = 0usize;
        while evicted < max_evicts
            && self.frame_evicted_bytes < byte_budget
            && (self.limit == 0 || self.kept_bytes > self.limit)
        {
            let Some(bytes) = self.drop_oldest(frame, dropped, for_pressure) else {
                break;
            };
            self.frame_evicted_bytes = self.frame_evicted_bytes.saturating_add(bytes);
            evicted += 1;
        }
        evicted
    }

    /// The least recently kept texture leaves the store (counted): its
    /// bytes, none with nothing kept.
    fn drop_oldest(&mut self, frame: u64, dropped: &mut Vec<Arc<Hosted>>, for_pressure: bool) -> Option<u64> {
        let (_, name) = self.kept.pop_first()?;
        let s = self.by_name.remove(&name)?;
        self.kept_bytes = self.kept_bytes.saturating_sub(s.bytes);
        self.sync_atomics();
        self.going.push_back((crate::host::started(), frame, s.bytes));
        dropped.push(s.hosted);
        add(DROPPED, 1);
        add(DROPPED_BYTES, s.bytes);
        if for_pressure {
            crate::cardmem::add(crate::cardmem::KEPT_DROPPED, 1);
            crate::cardmem::add(crate::cardmem::KEPT_DROPPED_BYTES, s.bytes);
        } else {
            crate::cardmem::add(crate::cardmem::KEPT_DROPPED_CAP, 1);
            crate::cardmem::add(crate::cardmem::KEPT_DROPPED_CAP_BYTES, s.bytes);
        }
        Some(s.bytes)
    }
}

/// Maximum kept textures evicted per `Store::trim` call while card usage is
/// still below target (spreads contractions smoothly across submissions instead
/// of stalling `larp-submit` on a multi-thousand-texture burst drop).
const SUBMIT_MAX_EVICTS: usize = 64;

/// Downward hysteresis band in the comfortable headroom zone so small
/// per-frame DXGI `used` jitter does not trigger micro-evictions.
const KEPT_LIMIT_HYSTERESIS: u64 = 32 << 20;

/// Hysteresis deadband inside the pressure zone (`[target - soft_reserve .. hard_ceiling]`)
/// so small per-frame DXGI `used` / `texheap_free` fluctuations never re-trigger
/// kept-texture eviction storms.
const PRESSURE_HYSTERESIS: u64 = 64 << 20;

/// Minimum frames between non-emergency `dynamic_kept_limit` changes inside
/// `[target - soft_reserve .. hard_ceiling]` while `texheap_free` already exceeds
/// [`ZERO_GROWTH_REAP_RESERVE`] (`64 MiB`).
const KEPT_LIMIT_COOLDOWN_FRAMES: u64 = 90;

/// Hot-mip floor preserved inside already-committed `texheap` holes during a
/// paging stall while `f.used + PAGING_STALL_SYSTEM_FLOOR < f.system`, avoiding
/// a nuclear 0-byte drop (4,800+ textures evicted in 1 frame -> CPU detile spiral).
const PAGING_STALL_HOT_FLOOR: u64 = 80 << 20;
/// Headroom below raw DXGI `f.system` required before preserving
/// [`PAGING_STALL_HOT_FLOOR`] or budgeting per-frame evictions.
const PAGING_STALL_SYSTEM_FLOOR: u64 = 256 << 20;
/// Per-frame eviction byte budgets so contractions drain smoothly without
/// single-frame stalls unless within `256 MiB` of DXGI `f.system`.
const FRAME_EVICT_BUDGET_NORMAL: u64 = 24 << 20;
const FRAME_EVICT_BUDGET_PRESSURE: u64 = 32 << 20;

#[inline]
fn frame_evict_byte_budget(near_system_wall: bool, over_target: bool, critical: bool, in_paging_stall: bool) -> u64 {
    if near_system_wall {
        u64::MAX
    } else if critical || in_paging_stall || over_target {
        FRAME_EVICT_BUDGET_PRESSURE
    } else {
        FRAME_EVICT_BUDGET_NORMAL
    }
}

/// Soft pressure reserve below `target` for `dynamic_kept_limit`: `1/2` of
/// `Figures::reserve()`, clamped to `160..=224 MiB` (`0` if `reserve == 0`).
/// Combined with `budget - target` (`~423 MiB` on an 8 GB card), `kept` stays
/// at its full `512 MiB` cap with `0` budget evictions down to `~633 MiB` below
/// DXGI budget, then tapers monotonically without ratcheting on `async_heap_reap`.
#[inline]
fn soft_reserve(reserve: u64) -> u64 {
    if reserve == 0 {
        0
    } else {
        (reserve / 2).clamp(160 << 20, 224 << 20)
    }
}

/// Default dynamic kept-mip ceiling when `LARP_KEPT_MAX_MB` is unset:
/// `960 MiB` on `>= 9 GiB` cards, `512 MiB` on `6..9 GiB` (8 GB-class) cards
/// so `kept` does not force D3D12MA into excessive 32 MiB heap allocations,
/// else `(target / 10)` clamped to `256..=512 MiB`.
#[inline]
fn default_kept_max(budget: u64, target: u64) -> u64 {
    if budget >= (9 << 30) {
        960 << 20
    } else if budget >= (6 << 30) {
        512 << 20
    } else {
        (target / 10).clamp(256 << 20, 512 << 20)
    }
}

/// Minimum headroom below raw DXGI `f.system` required before zero-growth
/// already-committed hole reuse is allowed past `target` / `hard_ceiling`.
const SYSTEM_HEADROOM_FLOOR: u64 = 192 << 20;
/// Free-hole reserve preserved inside `texheap` for block reaping when reusing
/// already-committed holes past `target`.
const ZERO_GROWTH_REAP_RESERVE: u64 = 64 << 20;
/// Cap on zero-growth hole reuse past `target` (keeps hot mips alive in
/// already-committed holes without stalling `texheap` block reclamation).
const ZERO_GROWTH_HOLES_MAX: u64 = 224 << 20;

/// Headroom-aware kept-mip ceiling (when `LARP_OPT_VRAM_TUNE` is on and no
/// explicit `LARP_KEPT_MIPS_MB` cap is set).
///
/// Uses `non_kept_used = f.used.saturating_sub(kept_bytes).saturating_sub(texheap_free)`
/// and a `7/8` slope against `target - soft_reserve` up to `max_kept`
/// (`LARP_KEPT_MAX_MB`, default `512 MiB` on 8 GB-class cards / `960 MiB` on
/// `>= 9 GiB` cards):
/// - Both `kept_bytes` and `texheap_free` live inside already-committed
///   streamed-texture D3D12MA heaps (counted in `f.used`), so reusing empty
///   heap holes while `texheap::may_grow` is false (`f.used >= target`) adds
///   `0 MB` extra DXGI VRAM.
/// - Immediate emergency full drain (`0`) when `in_paging_stall`, or
///   `f.used + 192 MiB >= f.system`, or `!texheap_active && f.used >= target`.
/// - `f.used >= target` with `texheap_active && !in_paging_stall && f.used + 192 MiB < f.system`:
///   allows zero-heap-growth reuse of already-committed holes minus a `64 MiB`
///   block-reap reserve, capped at `224 MiB`:
///   `linear_limit.max((kept_bytes + texheap_free - 64 MiB).min(224 MiB)).min(max_kept)`
///   (with `linear_limit = 0` once `f.used >= hard_ceiling`).
/// - `target - soft_reserve <= f.used < target`:
///   uses `linear_limit.max(hole_reuse).min(max_kept)` with `32 MiB` hysteresis.
/// - `target - f.used > soft_reserve` -> expands smoothly up to
///   `min(max_kept, (target - soft_reserve - non_kept_used) * 7 / 8)`
///   (floored at `base.min(max_kept)`) with `32 MiB` downward hysteresis.
#[cfg(test)]
#[allow(clippy::too_many_arguments)]
fn dynamic_kept_limit(
    f: crate::cardmem::Figures,
    base: u64,
    kept_bytes: u64,
    texheap_free: u64,
    texheap_active: bool,
    prev_limit: u64,
    explicit_cap: bool,
    tuned: bool,
    max_override: Option<u64>,
    in_paging_stall: bool,
) -> u64 {
    dynamic_kept_limit_with_cooldown(
        f,
        base,
        kept_bytes,
        texheap_free,
        texheap_active,
        prev_limit,
        explicit_cap,
        tuned,
        max_override,
        in_paging_stall,
        false,
    )
}

#[allow(clippy::too_many_arguments)]
fn dynamic_kept_limit_with_cooldown(
    f: crate::cardmem::Figures,
    base: u64,
    kept_bytes: u64,
    texheap_free: u64,
    texheap_active: bool,
    prev_limit: u64,
    explicit_cap: bool,
    tuned: bool,
    max_override: Option<u64>,
    in_paging_stall: bool,
    in_cooldown: bool,
) -> u64 {
    if !tuned || explicit_cap || base == 0 {
        return base;
    }
    let target = f.target();
    let hard = f.hard_ceiling();
    let max_kept = max_override.unwrap_or_else(|| default_kept_max(f.budget, target));
    if f.used.saturating_add(SYSTEM_HEADROOM_FLOOR) >= f.system || (!texheap_active && f.used >= target) {
        return 0;
    }
    if in_paging_stall {
        if !texheap_active || f.used.saturating_add(PAGING_STALL_SYSTEM_FLOOR) >= f.system {
            return 0;
        }
        return kept_bytes
            .saturating_add(texheap_free)
            .saturating_sub(ZERO_GROWTH_REAP_RESERVE)
            .min(PAGING_STALL_HOT_FLOOR)
            .min(max_kept);
    }
    let allow_zero_growth = texheap_active && f.used.saturating_add(SYSTEM_HEADROOM_FLOOR) < f.system;
    if f.used >= hard && !allow_zero_growth {
        return 0;
    }
    let soft = soft_reserve(f.reserve());
    if f.used >= target.saturating_sub(soft) || soft == 0 {
        let asked = f.used.saturating_add(soft).saturating_sub(target);
        if texheap_active {
            let span = hard.saturating_sub(target).saturating_add(soft);
            let linear_limit = if f.used >= hard || span == 0 {
                0
            } else {
                let rem = hard.saturating_sub(f.used);
                ((u128::from(max_kept) * u128::from(rem)) / u128::from(span)) as u64
            };
            let desired = if f.used >= target {
                let zero_growth_holes = if allow_zero_growth {
                    kept_bytes
                        .saturating_add(texheap_free)
                        .saturating_sub(ZERO_GROWTH_REAP_RESERVE)
                        .min(ZERO_GROWTH_HOLES_MAX)
                } else {
                    0
                };
                linear_limit.max(zero_growth_holes).min(max_kept)
            } else {
                // Continuous, conservation-invariant hole reuse with zero cliff at
                // `texheap_free == asked` and zero ratchet when `texheap_free == 0`.
                let hole_reuse = kept_bytes
                    .saturating_add(texheap_free)
                    .saturating_sub(asked)
                    .min(linear_limit.saturating_add(texheap_free));
                linear_limit.max(hole_reuse).min(max_kept)
            };
            if desired == 0 {
                return 0;
            }
            if prev_limit > 0 {
                let is_sharp_contraction = desired.saturating_add(PRESSURE_HYSTERESIS) <= prev_limit;
                if f.used < hard {
                    if !is_sharp_contraction
                        && (prev_limit.abs_diff(desired) < PRESSURE_HYSTERESIS
                            || (in_cooldown && texheap_free > ZERO_GROWTH_REAP_RESERVE))
                    {
                        return prev_limit.min(max_kept);
                    }
                } else if desired >= prev_limit
                    && (desired - prev_limit < PRESSURE_HYSTERESIS
                        || (in_cooldown && texheap_free > ZERO_GROWTH_REAP_RESERVE))
                {
                    return prev_limit.min(max_kept);
                }
            }
            return desired;
        }
        let headroom = target.saturating_sub(f.used);
        return if soft == 0 {
            0
        } else {
            ((u128::from(base.min(max_kept)) * u128::from(headroom)) / u128::from(soft)) as u64
        };
    }
    let non_kept_used = f.used.saturating_sub(kept_bytes).saturating_sub(texheap_free);
    let available = target.saturating_sub(soft).saturating_sub(non_kept_used);
    let raw = ((u128::from(available) * 7) / 8) as u64;
    let desired = raw.clamp(base.min(max_kept), max_kept);
    if prev_limit > desired && prev_limit - desired < KEPT_LIMIT_HYSTERESIS {
        prev_limit.min(max_kept)
    } else {
        desired
    }
}

/// An explicit launch limit takes precedence over the target-based ceiling,
/// with a budget for the card's memory (`target`) or without one (then
/// nothing is kept unless the limit asks for it).
fn kept_limit(target: Option<u64>, cap: Option<u64>) -> u64 {
    match (cap, target) {
        (Some(cap), _) => cap,
        (None, Some(target)) => (target / 24).clamp(128 << 20, 512 << 20),
        (None, None) => 0,
    }
}

/// `LARP_KEPT_MIPS_MB=<n>`: an optional override of [`kept_limit`], in MiB.
fn kept_cap() -> Option<u64> {
    static CAP: std::sync::OnceLock<Option<u64>> = std::sync::OnceLock::new();
    *CAP.get_or_init(|| {
        let cap = parse_kept_cap(std::env::var("LARP_KEPT_MIPS_MB").ok().as_deref());
        if let Some(bytes) = cap {
            tracing::info!(mb = bytes >> 20, "kept mip levels: no more than this kept (LARP_KEPT_MIPS_MB)");
        }
        cap
    })
}

/// `LARP_KEPT_MAX_MB=<n>`: optional override of the dynamic kept-mip ceiling
/// in MiB (default `512` MiB on 8 GB-class cards `< 9 GiB`, `960` MiB on
/// `>= 9 GiB` cards, else `(target / 10)` clamped to `256..=512` MiB).
/// Logged once on first read.
fn kept_max_override() -> Option<u64> {
    static MAX: std::sync::OnceLock<Option<u64>> = std::sync::OnceLock::new();
    *MAX.get_or_init(|| {
        let max = parse_kept_cap(std::env::var("LARP_KEPT_MAX_MB").ok().as_deref());
        match max {
            Some(bytes) => {
                tracing::info!(
                    kept_max = bytes >> 20,
                    "kept mip levels: dynamic ceiling configured (LARP_KEPT_MAX_MB)"
                );
            }
            None => {
                tracing::info!(
                    kept_max = 512u64,
                    "kept mip levels: dynamic ceiling default for 8 GB-class cards (LARP_KEPT_MAX_MB unset)"
                );
            }
        }
        max
    })
}

fn parse_kept_cap(value: Option<&str>) -> Option<u64> {
    let mb: u64 = value?.trim().parse().ok()?;
    Some(mb.min(1 << 20) << 20)
}

#[cfg(test)]
mod kept_cap_tests {
    use super::{KEPT_LIMIT_HYSTERESIS, dynamic_kept_limit, kept_limit, parse_kept_cap, soft_reserve};
    use crate::cardmem::Figures;

    #[test]
    fn the_mip_ceiling_scales_with_the_target_and_honours_explicit_limits() {
        assert_eq!(kept_limit(Some(0), None), 128 << 20);
        assert_eq!(kept_limit(Some(7680 << 20), None), 320 << 20);
        assert_eq!(kept_limit(Some(u64::MAX), None), 512 << 20);
        assert_eq!(kept_limit(Some(7680 << 20), Some(0)), 0);
        assert_eq!(kept_limit(Some(7680 << 20), Some(1024 << 20)), 1024 << 20);
    }

    #[test]
    fn with_no_card_budget_only_an_explicit_limit_keeps_anything() {
        assert_eq!(kept_limit(None, None), 0);
        // LARP_KEPT_MIPS_MB still takes precedence (#2470 item 7).
        assert_eq!(kept_limit(None, Some(256 << 20)), 256 << 20);
        assert_eq!(kept_limit(None, Some(0)), 0);
    }

    #[test]
    fn dynamic_kept_limit_expands_with_headroom_and_is_fixed_point_stable() {
        const MIB: u64 = 1 << 20;
        let budget = 7127 * MIB;
        let f_ample = Figures { budget, system: budget, used: 4992 * MIB };
        let base = kept_limit(Some(f_ample.target()), None); // ~278 MiB
        // Plenty of headroom on 8 GB-class (< 9 GiB) card: expands to 512 MiB default.
        let lim1 = dynamic_kept_limit(f_ample, base, 278 * MIB, 0, true, 0, false, true, None, false);
        assert_eq!(lim1, 512 * MIB);
        // Once kept grows to 512 MiB, non_kept_used is unchanged -> exact fixed point!
        let f_filled = Figures { budget, system: budget, used: (4992 - 278 + 512) * MIB };
        let lim2 = dynamic_kept_limit(f_filled, base, 512 * MIB, 0, true, lim1, false, true, None, false);
        assert_eq!(lim2, 512 * MIB);
        assert!(f_filled.target() - f_filled.used > soft_reserve(f_filled.reserve()) + 512 * MIB);

        // Large (>= 9 GiB) card defaults to 960 MiB.
        let b_large = 11000 * MIB;
        let f_large = Figures { budget: b_large, system: b_large, used: 5000 * MIB };
        let base_large = kept_limit(Some(f_large.target()), None);
        assert_eq!(dynamic_kept_limit(f_large, base_large, 300 * MIB, 0, true, 0, false, true, None, false), 960 * MIB);

        // Smaller (< 6 GiB) card uses (target / 10).clamp(256 MiB, 512 MiB).
        let b_small = 4096 * MIB;
        let f_small = Figures { budget: b_small, system: b_small, used: 2048 * MIB };
        let base_small = kept_limit(Some(f_small.target()), None);
        let lim_small = dynamic_kept_limit(f_small, base_small, 128 * MIB, 0, true, 0, false, true, None, false);
        assert_eq!(lim_small, (f_small.target() / 10).clamp(256 * MIB, 512 * MIB));

        // LARP_KEPT_MAX_MB override bounds the ceiling explicitly (both lower and higher).
        assert_eq!(
            dynamic_kept_limit(f_ample, base, 278 * MIB, 0, true, 0, false, true, Some(384 * MIB), false),
            384 * MIB
        );
        assert_eq!(
            dynamic_kept_limit(f_ample, base, 278 * MIB, 0, true, 0, false, true, Some(960 * MIB), false),
            960 * MIB
        );

        // Explicit LARP_KEPT_MIPS_MB cap or LARP_OPT_VRAM_TUNE=0 reverts cleanly to base.
        assert_eq!(dynamic_kept_limit(f_ample, base, 278 * MIB, 300 * MIB, true, lim1, true, true, None, false), base);
        assert_eq!(dynamic_kept_limit(f_ample, base, 278 * MIB, 300 * MIB, true, lim1, false, false, None, false), base);
    }

    #[test]
    fn dynamic_kept_limit_202013_does_not_ratchet_to_zero_and_is_conservation_fixed_point() {
        const MIB: u64 = 1 << 20;
        let budget = 6737 * MIB;
        let probe = Figures { budget, system: budget, used: 0 };
        let target = probe.target();
        let hard = probe.hard_ceiling();
        let soft = soft_reserve(probe.reserve());
        let base = kept_limit(Some(target), None);
        // Inside soft pressure zone (`asked = 60 MiB`):
        let f = Figures { budget, system: budget, used: target + 60 * MIB - soft };
        assert!(target - f.used < soft);

        // Immediately recovers to 512 MiB when 739 MiB of empty texheap holes exist!
        let lim_from_zero = dynamic_kept_limit(f, base, 0, 739 * MIB, true, 0, false, true, None, false);
        assert_eq!(lim_from_zero, 512 * MIB);

        // Remains exact fixed-point stable at 512 MiB once kept fills into those 739 MiB holes.
        let lim_filled = dynamic_kept_limit(f, base, 512 * MIB, 227 * MIB, true, 512 * MIB, false, true, None, false);
        assert_eq!(lim_filled, 512 * MIB);

        // Critical regression check for 023633.log (`async_heap_reap = true` -> `texheap_free == 0`):
        // Even if `texheap_free` drops to 0 on every subsequent frame after reaping empty blocks,
        // repeated calls at the same `f.used` NEVER ratchet downward to 0!
        let used_tight = target + 140 * MIB - soft;
        let f_tight = Figures { budget, system: budget, used: used_tight };
        let lim1 = dynamic_kept_limit(f_tight, base, 500 * MIB, 0, true, 512 * MIB, false, true, None, false);
        let lim2 = dynamic_kept_limit(f_tight, base, lim1, 0, true, lim1, false, true, None, false);
        let lim3 = dynamic_kept_limit(f_tight, base, lim2, 0, true, lim2, false, true, None, false);
        assert!(lim1 >= 300 * MIB && lim1 < 500 * MIB, "got {} MiB", lim1 >> 20);
        assert_eq!(lim2, lim1, "must hold exact fixed point even when async_heap_reap zeroes texheap_free");
        assert_eq!(lim3, lim1);

        // Without texheap (`texheap_active == false`), never ratchets to 0 when `kept_bytes == 0`.
        let lim_no_texheap = dynamic_kept_limit(f, base, 0, 0, false, 0, false, true, None, false);
        let expected = ((u128::from(base.min(512 * MIB)) * u128::from(target - f.used)) / u128::from(soft)) as u64;
        assert_eq!(lim_no_texheap, expected);
        assert!(lim_no_texheap > 0);

        // `!texheap_active` still returns 0 at `target`.
        let at_target = Figures { budget, system: budget, used: target };
        assert_eq!(dynamic_kept_limit(at_target, base, 512 * MIB, 739 * MIB, false, 512 * MIB, false, true, None, false), 0);
        // At `hard` with `in_paging_stall == false` and >192 MiB below `system`, caps at 224 MiB zero-growth hole reuse.
        let at_hard = Figures { budget, system: budget, used: hard };
        assert_eq!(dynamic_kept_limit(at_hard, base, 512 * MIB, 739 * MIB, true, 512 * MIB, false, true, None, false), 224 * MIB);
        // In paging stall with >256 MiB below DXGI `system`: preserves the 80 MiB hot floor
        // in already-committed holes instead of nuclear 0; within 256 MiB of `system` (or 192 MiB
        // outside stall): drains immediately to 0.
        assert_eq!(
            dynamic_kept_limit(at_hard, base, 512 * MIB, 739 * MIB, true, 512 * MIB, false, true, None, true),
            super::PAGING_STALL_HOT_FLOOR
        );
        let near_wall_stall = Figures { budget, system: budget, used: budget - super::PAGING_STALL_SYSTEM_FLOOR };
        assert_eq!(dynamic_kept_limit(near_wall_stall, base, 512 * MIB, 739 * MIB, true, 512 * MIB, false, true, None, true), 0);
        let near_system = Figures { budget, system: budget, used: budget - 192 * MIB };
        assert_eq!(dynamic_kept_limit(near_system, base, 512 * MIB, 739 * MIB, true, 512 * MIB, false, true, None, false), 0);
    }

    #[test]
    fn dynamic_kept_limit_over_target_and_hard_uses_zero_growth_holes_until_stall_or_system_floor() {
        const MIB: u64 = 1 << 20;
        let budget = 6711 * MIB;
        let system = 6955 * MIB;
        let probe = Figures { budget, system, used: 0 };
        let target = probe.target(); // 6,263 MiB
        let hard = probe.hard_ceiling(); // 6,423 MiB
        let soft = soft_reserve(probe.reserve());
        let base = kept_limit(Some(target), None);

        // Over target (`target + 80 MiB`) with empty texheap holes (`410 MiB`):
        // does NOT pin back up to 512 MiB, instead caps zero-growth hole reuse at 224 MiB
        // (leaving >= 64 MiB free holes for reaping, 0 new heap allocations).
        let f_over = Figures { budget, system, used: target + 80 * MIB };
        assert!(f_over.used > target && f_over.used < hard);
        let lim_over = dynamic_kept_limit(f_over, base, 452 * MIB, 410 * MIB, true, 512 * MIB, false, true, None, false);
        assert_eq!(lim_over, 224 * MIB);
        // With smaller committed hole pool (`kept = 0, texheap_free = 160 MiB`), preserves 64 MiB reap reserve -> max(linear, 96 MiB).
        let span = hard.saturating_sub(target).saturating_add(soft);
        let expected_linear = ((u128::from(512 * MIB) * u128::from(hard - f_over.used)) / u128::from(span)) as u64;
        let lim_small_holes = dynamic_kept_limit(f_over, base, 0, 160 * MIB, true, 512 * MIB, false, true, None, false);
        assert_eq!(lim_small_holes, expected_linear.max(96 * MIB));

        // At/above `hard_ceiling` (`used = 6,450 MiB`, still > 192 MiB below `system = 6,955 MiB`):
        // `linear_limit == 0`, so zero-growth hole reuse keeps hot mips alive in already-committed holes
        // without 0/0 MB CPU detiling thrash, AND is conservation fixed-point stable!
        let f_past_hard = Figures { budget, system, used: hard + 27 * MIB };
        assert!(f_past_hard.used + 192 * MIB < system);
        assert_eq!(
            dynamic_kept_limit(f_past_hard, base, 0, 350 * MIB, true, 0, false, true, None, false),
            224 * MIB
        );
        assert_eq!(
            dynamic_kept_limit(f_past_hard, base, 224 * MIB, 126 * MIB, true, 224 * MIB, false, true, None, false),
            224 * MIB
        );
        assert_eq!(
            dynamic_kept_limit(f_past_hard, base, 0, 150 * MIB, true, 0, false, true, None, false),
            86 * MIB
        );
        assert_eq!(
            dynamic_kept_limit(f_past_hard, base, 0, 64 * MIB, true, 0, false, true, None, false),
            0
        );

        // During a paging stall well below DXGI `system`: contracts to the 80 MiB hot floor
        // instead of nuclear 0; within 256 MiB of `system` during stall or 192 MiB normally: 0.
        assert_eq!(
            dynamic_kept_limit(f_past_hard, base, 224 * MIB, 350 * MIB, true, 224 * MIB, false, true, None, true),
            super::PAGING_STALL_HOT_FLOOR
        );
        let f_near_wall_stall = Figures { budget, system, used: system - super::PAGING_STALL_SYSTEM_FLOOR };
        assert_eq!(
            dynamic_kept_limit(f_near_wall_stall, base, 224 * MIB, 350 * MIB, true, 224 * MIB, false, true, None, true),
            0
        );
        let f_near_sys = Figures { budget, system, used: system - 192 * MIB };
        assert_eq!(
            dynamic_kept_limit(f_near_sys, base, 224 * MIB, 350 * MIB, true, 224 * MIB, false, true, None, false),
            0
        );
    }

    #[test]
    fn dynamic_kept_limit_193750_and_023633_do_not_spiral_evict() {
        const MIB: u64 = 1 << 20;
        // Exact 023633.log dense-city state (23:42:43):
        // budget=6792 MiB (target=6344 MiB with 448 MiB margin), used=6106 MiB:
        // stays out of pressure band -> high kept limit (>= 448 MiB, 0 budget evictions)
        // and reaches full 512 MiB with 146 MiB of already-committed texheap holes!
        let b_023633 = 6792 * MIB;
        let f_023633 = Figures { budget: b_023633, system: b_023633, used: 6106 * MIB };
        let base_023633 = kept_limit(Some(f_023633.target()), None);
        let lim_023633_no_holes =
            dynamic_kept_limit(f_023633, base_023633, 501 * MIB, 0, true, 512 * MIB, false, true, None, false);
        assert!(lim_023633_no_holes >= 448 * MIB && lim_023633_no_holes <= 512 * MIB);
        assert_eq!(
            dynamic_kept_limit(f_023633, base_023633, 501 * MIB, 146 * MIB, true, 512 * MIB, false, true, None, false),
            512 * MIB
        );

        // Inside soft pressure band (`asked = 80 MiB`):
        let budget = 6570 * MIB;
        let probe = Figures { budget, system: budget, used: 0 };
        let target = probe.target();
        let hard = probe.hard_ceiling();
        let soft = soft_reserve(probe.reserve());
        let base = kept_limit(Some(target), None);
        let f = Figures { budget, system: budget, used: target + 80 * MIB - soft };

        // With 560 MiB of already-committed texheap_free: holds full 512 MiB with 0 evictions.
        let kept = 500 * MIB;
        let lim_free = dynamic_kept_limit(f, base, kept, 560 * MIB, true, 512 * MIB, false, true, None, false);
        assert_eq!(lim_free, 512 * MIB);

        // With texheap_free == 0: sheds smoothly once and holds fixed point without ratcheting.
        let lim_no_free = dynamic_kept_limit(f, base, kept, 0, true, 512 * MIB, false, true, None, false);
        assert!(lim_no_free >= 384 * MIB && lim_no_free < 512 * MIB, "got {} MiB", lim_no_free >> 20);
        assert_eq!(
            dynamic_kept_limit(f, base, lim_no_free, 0, true, lim_no_free, false, true, None, false),
            lim_no_free
        );

        // At hard_ceiling during paging stall with >256 MiB below `system`: hot floor (80 MiB);
        // within 192 MiB of `system`: immediately returns 0.
        let at_hard = Figures { budget, system: budget, used: hard };
        assert_eq!(
            dynamic_kept_limit(at_hard, base, kept, 560 * MIB, true, 512 * MIB, false, true, None, true),
            super::PAGING_STALL_HOT_FLOOR
        );
        let over_hard = Figures { budget, system: budget, used: hard + 100 * MIB };
        assert_eq!(dynamic_kept_limit(over_hard, base, kept, 560 * MIB, true, 512 * MIB, false, true, None, false), 0);
    }

    #[test]
    fn dynamic_kept_limit_dense_city_184753_prevents_eviction_storm_and_drains_cleanly() {
        const MIB: u64 = 1 << 20;
        // Exact 184753.log dense-city 9,074-draw state:
        // DXGI budget 6,643 MiB (target=6,195 MiB with 448 MiB margin),
        // VRAM used 5,709 MiB, kept 336 MiB, texheap free holes 246 MiB.
        let budget = 6643 * MIB;
        let f = Figures { budget, system: budget, used: 5709 * MIB };
        let base = kept_limit(Some(f.target()), None);
        let kept_before = 336 * MIB;
        let free_before = 246 * MIB;

        // Default 8 GB cap holds steady at 512 MiB (zero eviction storm, no 76-heap bloat!).
        let lim = dynamic_kept_limit(f, base, kept_before, free_before, true, 0, false, true, None, false);
        assert_eq!(lim, 512 * MIB);
        // With explicit 960 MiB override, expands cleanly above 650 MiB using the 7/8 slope.
        let lim_960 = dynamic_kept_limit(f, base, kept_before, free_before, true, 0, false, true, Some(960 * MIB), false);
        assert!(lim_960 >= 650 * MIB && lim_960 <= 960 * MIB, "got {} MiB", lim_960 >> 20);

        // Fixed-point stability at default 512 MiB: fits completely inside the 246 MiB of
        // already-committed texheap free holes (0 MB extra DXGI VRAM!).
        let delta = lim - kept_before;
        assert!(delta <= free_before);
        assert_eq!(dynamic_kept_limit(f, base, lim, free_before - delta, true, lim, false, true, None, false), lim);

        // Under tight pressure with texheap_free == 0, sheds progressively,
        // and drains immediately to 0 during a paging stall or near `system`.
        let target = f.target();
        let hard = f.hard_ceiling();
        let soft = soft_reserve(f.reserve());
        let p_mid = Figures { budget, system: budget, used: target - soft / 2 };
        let p_low = Figures { budget, system: budget, used: target - soft / 4 };
        let lim_mid = dynamic_kept_limit(p_mid, base, lim, 0, true, lim, false, true, None, false);
        let lim_low = dynamic_kept_limit(p_low, base, lim, 0, true, lim, false, true, None, false);
        assert!(lim_mid < lim && lim_mid > lim_low);
        assert_eq!(
            dynamic_kept_limit(Figures { budget, system: budget, used: hard }, base, lim, 246 * MIB, true, lim, false, true, None, true),
            super::PAGING_STALL_HOT_FLOOR
        );
    }

    #[test]
    fn dynamic_kept_limit_reuses_already_committed_texheap_free_without_budget_breach() {
        const MIB: u64 = 1 << 20;
        // Real 173651.log 14:40:59 state: 5,688 / 6,732 MB VRAM, 277 MB kept, 368 MB free inside texheap.
        let budget = 6732 * MIB;
        let f = Figures { budget, system: budget, used: 5688 * MIB };
        let base = kept_limit(Some(f.target()), None); // ~262 MiB
        let kept_before = 277 * MIB;
        let free_before = 368 * MIB;
        let lim = dynamic_kept_limit(f, base, kept_before, free_before, true, 0, false, true, None, false);
        assert_eq!(lim, 512 * MIB);

        // Moving 200 MiB from already-committed texheap_free into kept keeps f.used and the limit invariant.
        let moved = 200 * MIB;
        assert_eq!(
            dynamic_kept_limit(f, base, kept_before + moved, free_before - moved, true, lim, false, true, None, false),
            lim
        );

        // Even huge texheap_free never exceeds the 512 MiB cap on 8 GB cards.
        assert_eq!(dynamic_kept_limit(f, base, 277 * MIB, 1200 * MIB, true, 0, false, true, None, false), 512 * MIB);

        // During a paging stall with >256 MiB below `system`: preserves 80 MiB hot floor;
        // within 192 MiB of `system`: drains immediately to 0.
        let hard = f.hard_ceiling();
        let at_hard = Figures { budget, system: budget, used: hard };
        assert_eq!(
            dynamic_kept_limit(at_hard, base, 263 * MIB, 389 * MIB, true, lim, false, true, None, true),
            super::PAGING_STALL_HOT_FLOOR
        );
        let near_sys = Figures { budget, system: budget, used: budget - 192 * MIB };
        assert_eq!(dynamic_kept_limit(near_sys, base, 263 * MIB, 389 * MIB, true, lim, false, true, None, false), 0);
    }

    #[test]
    fn dynamic_kept_limit_contracts_under_pressure_drains_at_target_and_applies_hysteresis() {
        const MIB: u64 = 1 << 20;
        let budget = 6774 * MIB;
        let probe = Figures { budget, system: budget, used: 0 };
        let target = probe.target();
        let hard = probe.hard_ceiling();
        let soft = soft_reserve(probe.reserve());
        let base = kept_limit(Some(target), None);

        // Downward hysteresis (< 32 MiB dip in headroom zone holds prev_limit).
        let f_a = Figures { budget, system: budget, used: 6000 * MIB };
        let lim_a = dynamic_kept_limit(f_a, base, 262 * MIB, 0, true, 0, false, true, None, false);
        assert!(lim_a > base && lim_a < 512 * MIB, "got {} MiB", lim_a >> 20);
        let f_jitter = Figures { budget, system: budget, used: 6000 * MIB + 20 * MIB };
        let lim_jitter = dynamic_kept_limit(f_jitter, base, 262 * MIB, 0, true, lim_a, false, true, None, false);
        assert_eq!(lim_jitter, lim_a, "small <32 MiB jitter should hold previous limit");
        // Larger drop (>= 32 MiB) steps down smoothly.
        let f_bigger = Figures { budget, system: budget, used: 6000 * MIB + 100 * MIB };
        let lim_bigger = dynamic_kept_limit(f_bigger, base, 262 * MIB, 0, true, lim_a, false, true, None, false);
        assert!(lim_bigger <= lim_a - KEPT_LIMIT_HYSTERESIS);

        // Inside [target - soft_reserve, target) with texheap_active == true & texheap_free == 0:
        // contracts smoothly and never ratchets across frames.
        let mid_p = Figures { budget, system: budget, used: target - soft / 2 };
        let lim_p = dynamic_kept_limit(mid_p, base, 400 * MIB, 0, true, lim_a, false, true, None, false);
        assert!(lim_p >= 300 * MIB && lim_p < 400 * MIB, "got {} MiB", lim_p >> 20);
        assert_eq!(dynamic_kept_limit(mid_p, base, lim_p, 0, true, lim_p, false, true, None, false), lim_p);

        // At hard_ceiling during paging stall with >256 MiB below `system`: bypasses hysteresis to hot floor (80 MiB);
        // near `system`: drains immediately to 0.
        let at_hard = Figures { budget, system: budget, used: hard };
        assert_eq!(
            dynamic_kept_limit(at_hard, base, 200 * MIB, 0, true, lim_a, false, true, None, true),
            super::PAGING_STALL_HOT_FLOOR
        );
        let over = Figures { budget, system: budget, used: hard + 200 * MIB };
        assert_eq!(dynamic_kept_limit(over, base, 200 * MIB, 0, true, lim_a, false, true, None, false), 0);
    }

    #[test]
    fn the_cap_is_megabytes_and_unset_or_unreadable_is_no_cap() {
        assert_eq!(parse_kept_cap(None), None);
        assert_eq!(parse_kept_cap(Some("")), None);
        assert_eq!(parse_kept_cap(Some("lots")), None);
        assert_eq!(parse_kept_cap(Some("-1")), None);
        assert_eq!(parse_kept_cap(Some(" 512 ")), Some(512 << 20));
        assert_eq!(parse_kept_cap(Some("0")), Some(0));
        // Never overflows.
        assert_eq!(parse_kept_cap(Some("18446744073709551615")), Some(1 << 40));
    }

    #[test]
    fn dynamic_kept_limit_hysteresis_and_cooldown_prevent_oscillation_across_30_plus_frames() {
        use super::{KEPT_LIMIT_COOLDOWN_FRAMES, dynamic_kept_limit_with_cooldown};

        const MIB: u64 = 1 << 20;
        let budget = 6711 * MIB;
        let system = 6955 * MIB;
        let probe = Figures { budget, system, used: 0 };
        let target = probe.target(); // 6,263 MiB
        let hard = probe.hard_ceiling(); // 6,423 MiB
        let soft = soft_reserve(probe.reserve());
        let base = kept_limit(Some(target), None);

        // Enter [target - soft_reserve .. hard_ceiling] with texheap_free > 64 MiB.
        let mut limit = dynamic_kept_limit_with_cooldown(
            Figures { budget, system, used: target + 20 * MIB },
            base,
            224 * MIB,
            300 * MIB,
            true,
            0,
            false,
            true,
            None,
            false,
            false,
        );
        assert_eq!(limit, 224 * MIB);
        let mut last_changed_frame = 100u64;
        let mut drops = 0usize;

        // Across 30 cooldown frames inside [target - soft_reserve .. hard_ceiling]
        // with texheap_free > 64 MiB and jitter around target, cooldown suppresses
        // upward re-expansion so 0 oscillation drops occur.
        for frame in 101..(101 + KEPT_LIMIT_COOLDOWN_FRAMES) {
            let used = if frame % 2 == 0 {
                // Inside cooldown, crossing slightly below target does not bounce up to 512 MiB.
                target - 10 * MIB
            } else {
                target + 15 * MIB
            };
            let free = 260 * MIB + ((frame % 5) * 6) * MIB; // > 64 MiB
            let in_cooldown = frame < last_changed_frame + KEPT_LIMIT_COOLDOWN_FRAMES;
            let next = dynamic_kept_limit_with_cooldown(
                Figures { budget, system, used },
                base,
                limit,
                free,
                true,
                limit,
                false,
                true,
                None,
                false,
                in_cooldown,
            );
            if next < limit {
                drops += 1;
            }
            if next != limit {
                limit = next;
                last_changed_frame = frame;
            }
        }
        assert_eq!(drops, 0, "expected 0 oscillation drops across 30 cooldown frames");

        // Across 40 frames inside the 32 MiB deadband in [target - soft .. hard_ceiling]
        // (without cooldown), hysteresis holds steady with 0 drops.
        let jitter_f = Figures { budget, system, used: target - soft / 2 };
        let settled = dynamic_kept_limit_with_cooldown(
            jitter_f,
            base,
            300 * MIB,
            0,
            true,
            0,
            false,
            true,
            None,
            false,
            false,
        );
        for frame in 0..40u64 {
            let d = (frame % 4) * 7 * MIB; // 0..21 MiB (< 32 MiB)
            let f = Figures { budget, system, used: jitter_f.used + d };
            let next = dynamic_kept_limit_with_cooldown(
                f,
                base,
                settled,
                0,
                true,
                settled,
                false,
                true,
                None,
                false,
                false,
            );
            assert_eq!(next, settled);
        }

        // Emergency in_paging_stall bypasses both deadband and cooldown, contracting to the
        // 80 MiB hot floor when >256 MiB below `system` and to 0 when within 256 MiB of `system`.
        let stall_lim = dynamic_kept_limit_with_cooldown(
            Figures { budget, system, used: hard - 16 * MIB },
            base,
            limit,
            300 * MIB,
            true,
            limit,
            false,
            true,
            None,
            true,
            true,
        );
        assert_eq!(stall_lim, super::PAGING_STALL_HOT_FLOOR);
        let stall_wall = dynamic_kept_limit_with_cooldown(
            Figures { budget, system, used: system - super::PAGING_STALL_SYSTEM_FLOOR },
            base,
            limit,
            300 * MIB,
            true,
            limit,
            false,
            true,
            None,
            true,
            true,
        );
        assert_eq!(stall_wall, 0);
    }

    #[test]
    fn hole_reuse_has_no_cliff_at_asked_and_evict_budget_is_bounded_away_from_dxgi_wall() {
        use super::{
            FRAME_EVICT_BUDGET_NORMAL, FRAME_EVICT_BUDGET_PRESSURE, dynamic_kept_limit, frame_evict_byte_budget,
        };

        const MIB: u64 = 1 << 20;
        let budget = 6737 * MIB;
        let probe = Figures { budget, system: budget, used: 0 };
        let target = probe.target();
        let soft = soft_reserve(probe.reserve());
        let base = kept_limit(Some(target), None);
        // `asked = 140 MiB`: crossing `texheap_free = 141 -> 139 MiB` with constant
        // `kept + texheap_free = 541 MiB` produces the exact same limit (zero cliff!).
        let f = Figures { budget, system: budget, used: target + 140 * MIB - soft };
        let above_asked = dynamic_kept_limit(f, base, 400 * MIB, 141 * MIB, true, 0, false, true, None, false);
        let below_asked = dynamic_kept_limit(f, base, 402 * MIB, 139 * MIB, true, 0, false, true, None, false);
        assert_eq!(above_asked, 401 * MIB);
        assert_eq!(below_asked, 401 * MIB);

        // Per-frame eviction budgets cap contractions cleanly unless near the DXGI system wall.
        assert_eq!(frame_evict_byte_budget(false, false, false, false), FRAME_EVICT_BUDGET_NORMAL);
        assert_eq!(frame_evict_byte_budget(false, true, false, false), FRAME_EVICT_BUDGET_PRESSURE);
        assert_eq!(frame_evict_byte_budget(false, false, true, false), FRAME_EVICT_BUDGET_PRESSURE);
        assert_eq!(frame_evict_byte_budget(false, false, false, true), FRAME_EVICT_BUDGET_PRESSURE);
        assert_eq!(frame_evict_byte_budget(true, true, true, true), u64::MAX);
    }

    #[test]
    fn dynamic_kept_limit_does_not_freeze_high_when_pressure_spikes_inside_cooldown() {
        use super::dynamic_kept_limit_with_cooldown;

        const MIB: u64 = 1 << 20;
        let budget = 6711 * MIB;
        let system = 7000 * MIB;
        let probe = Figures { budget, system, used: 0 };
        let target = probe.target(); // 6,263 MiB
        let hard = probe.hard_ceiling(); // 6,423 MiB
        let base = kept_limit(Some(target), None);

        // Pressure spikes past hard_ceiling inside cooldown with texheap_free = 80 MiB (> 64 MiB):
        // must contract immediately rather than freezing at 512 MiB!
        let next_hard = dynamic_kept_limit_with_cooldown(
            Figures { budget, system, used: hard + 100 * MIB },
            base,
            512 * MIB,
            80 * MIB,
            true,
            512 * MIB,
            false,
            true,
            None,
            false,
            true,
        );
        assert!(next_hard <= 224 * MIB, "expected <= 224 MiB, got {} MiB", next_hard >> 20);

        // Sharp downward contraction (>= 32 MiB) below hard_ceiling inside cooldown also applies immediately.
        let next_over = dynamic_kept_limit_with_cooldown(
            Figures { budget, system, used: target + 20 * MIB },
            base,
            512 * MIB,
            300 * MIB,
            true,
            512 * MIB,
            false,
            true,
            None,
            false,
            true,
        );
        assert!(next_over <= 224 * MIB, "expected <= 224 MiB, got {} MiB", next_over >> 20);
    }

    #[test]
    fn ops_pending_fast_path_skips_empty_and_drains_queued() {
        use std::sync::{Mutex, atomic::{AtomicBool, Ordering::Acquire}};

        let pending = AtomicBool::new(false);
        let q: Mutex<Vec<u32>> = Mutex::new(Vec::new());

        // Empty queue: fast path returns empty without locking or modifying state.
        assert!(super::take_in(&pending, &q).is_empty());
        assert!(!pending.load(Acquire));

        // Empty iterator leaves pending false.
        super::queue_in(&pending, &q, std::iter::empty::<u32>());
        assert!(!pending.load(Acquire));

        // Queued ops set pending=true and drain in order, resetting pending=false.
        super::queue_in(&pending, &q, [10, 20]);
        assert!(pending.load(Acquire));
        assert_eq!(super::take_in(&pending, &q), vec![10, 20]);
        assert!(!pending.load(Acquire));
        assert!(super::take_in(&pending, &q).is_empty());

        // Global mips::take() fast-paths cleanly when nothing is queued.
        assert!(super::take().is_empty());
    }

    #[test]
    fn submission_fast_exit_skips_after_frame_budget_cap_and_bypasses_emergencies() {
        use super::can_skip_submission_trim;

        const MIB: u64 = 1 << 20;
        // New frame never skips.
        assert!(!can_skip_submission_trim(10, 9, 10, 512 * MIB, 100 * MIB, false, false));
        // Within ceiling on current frame skips.
        assert!(can_skip_submission_trim(10, 10, u64::MAX, 512 * MIB, 512 * MIB, false, false));
        // Over ceiling with budget NOT yet exhausted does not skip.
        assert!(!can_skip_submission_trim(10, 10, 9, 512 * MIB, 600 * MIB, false, false));
        // Over ceiling (or limit == 0) with frame eviction cap already exhausted skips lock.
        assert!(can_skip_submission_trim(10, 10, 10, 512 * MIB, 600 * MIB, false, false));
        assert!(can_skip_submission_trim(10, 10, 10, 0, 600 * MIB, false, false));
        // CRITICAL guardrail: ALWAYS bypass fast-exit under near_system_wall or paging stall!
        assert!(!can_skip_submission_trim(10, 10, 10, 512 * MIB, 600 * MIB, true, false));
        assert!(!can_skip_submission_trim(10, 10, 10, 512 * MIB, 600 * MIB, false, true));
        assert!(!can_skip_submission_trim(10, 10, 10, 0, 600 * MIB, true, true));
    }
}
/// The bytes of the kept textures (`crate::hostmem`'s line), lock-free.
pub(crate) fn kept_bytes() -> u64 {
    KEPT_BYTES_ATOMIC.load(Relaxed)
}

/// Kept-mip cache stats since the last `hostmem::line()` call:
/// `(kept_limit_bytes, from_kept, from_shown, not_found, reads_saved, read_bytes_saved)`.
pub(crate) fn kept_stats_take() -> (u64, u64, u64, u64, u64, u64) {
    // Ensure `LARP_KEPT_MAX_MB` / default kept_max is logged once by the first
    // 30s telemetry tick even if the kept cache has not yet been populated.
    if crate::cardmem::opt_vram_tune() && kept_cap().is_none() {
        let _ = kept_max_override();
    }
    (
        STORE_LIMIT.load(Relaxed),
        REL_FROM_KEPT.swap(0, Relaxed),
        REL_FROM_SHOWN.swap(0, Relaxed),
        REL_NOT_FOUND.swap(0, Relaxed),
        REL_READS_SAVED.swap(0, Relaxed),
        REL_READ_BYTES_SAVED.swap(0, Relaxed),
    )
}

/// Pure fast-exit predicate for [`submission`]: skips acquiring `MIPS` when this
/// frame was already trimmed and either `kept_bytes <= limit` or the frame's
/// 24/32 MiB eviction cap was reached, ALWAYS bypassing on `near_system_wall`
/// or `in_paging_stall`.
#[inline]
fn can_skip_submission_trim(
    frame: u64,
    looked_frame: u64,
    budget_done_frame: u64,
    limit: u64,
    kept_bytes: u64,
    near_system_wall: bool,
    in_paging_stall: bool,
) -> bool {
    if looked_frame != frame {
        return false;
    }
    if limit > 0 && kept_bytes <= limit {
        return true;
    }
    budget_done_frame == frame && !near_system_wall && !in_paging_stall
}

/// The store's look at the card's memory once a submission
/// (`Host::mips_send`). Fast-paths lock-free when nothing is kept, when the
/// current frame is within its ceiling, or when this frame's 24/32 MiB eviction
/// cap was already reached (bypassing whenever `near_system_wall` or
/// `cardmem::in_paging_stall()` is active).
pub(crate) fn submission() {
    if KEPT_COUNT.load(Relaxed) == 0 {
        return;
    }
    let frame = crate::frame::current();
    let looked = STORE_LOOKED_FRAME.load(Acquire);
    let limit = STORE_LIMIT.load(Relaxed);
    let kept_bytes = KEPT_BYTES_ATOMIC.load(Relaxed);
    let budget_done = STORE_BUDGET_DONE_FRAME.load(Acquire);
    let (near_system_wall, in_paging_stall) = if budget_done == frame && (limit == 0 || kept_bytes > limit) {
        let stall = crate::cardmem::in_paging_stall();
        let near_wall = crate::cardmem::figures()
            .is_some_and(|f| f.used.saturating_add(PAGING_STALL_SYSTEM_FLOOR) >= f.system);
        (near_wall, stall)
    } else {
        (false, false)
    };
    if can_skip_submission_trim(frame, looked, budget_done, limit, kept_bytes, near_system_wall, in_paging_stall) {
        return;
    }
    let dropped = with_mips(|m| {
        let mut dropped = Vec::new();
        m.store.trim(&mut dropped, SUBMIT_MAX_EVICTS);
        dropped
    });
    retire_dropped_hosted(dropped);
}

/// Diagnostics builds with `LARP_KEPT_CHECK=1` (read once): a change
/// answered from the store is still read and detiled as before, and the
/// hash of each piece it detiles is compared with the hash of what filled
/// the found texture there ([`Stored::hashes`], made at its fill and
/// carried through the card copies of the levels a change keeps). The
/// found texture is the one shown all the same.
fn kept_check() -> bool {
    #[cfg(feature = "diagnostics")]
    {
        static ON: std::sync::OnceLock<bool> = std::sync::OnceLock::new();
        *ON.get_or_init(|| std::env::var_os("LARP_KEPT_CHECK").is_some_and(|v| v == "1"))
    }
    #[cfg(not(feature = "diagnostics"))]
    false
}

/// How many differences [`compare`] says, each with its piece.
const DIFFERENCES_SAID: u64 = 8;
static DIFFERENCES: AtomicU64 = AtomicU64::new(0);

/// The pieces a read for the check detiled (`hashes`) against what filled
/// the found texture: counted compared and different, the first few said.
fn compare(check: &Check, handle: u64, hashes: &[((u32, u32), u64)]) {
    for &((level, slice), hash) in hashes {
        let Some(&(expected, kind, shifted)) = check.expected.as_ref().and_then(|e| e.get(&(level, slice))) else {
            add(CHECK_UNCOMPARED, 1);
            continue;
        };
        add(CHECK_COMPARED, 1);
        if expected == hash {
            continue;
        }
        add(CHECK_DIFFERENT, 1);
        let what = || {
            format!(
                "{:?}: level {level} slice {slice} read by handle {handle:#x} ({:?}, shifted {}) differs from what filled \
                 the found texture there (read by a handle {kind:?}, shifted {shifted})",
                check.name, check.kind, check.shifted
            )
        };
        if DIFFERENCES.fetch_add(1, Relaxed) < DIFFERENCES_SAID {
            tracing::debug!("kept mip textures: the check: {}", what());
        }
        premise(KEPT_DIFFERENT, what);
    }
}

// ---------------------------------------------------------------------------
// Loaded handles.

/// A loaded texture at its place (`tex_init_loaded_q`, replaced whole in
/// the front end): what [`hand_out_loaded`] takes.
#[derive(Clone, Copy, Debug)]
pub struct Loaded {
    /// The title's texture object (its address: a name for the
    /// diagnostics).
    pub texture: usize,
    /// The console description as it stands when the title creates the
    /// texture's resource (the level count cut to what its bytes hold).
    pub desc: [u32; 14],
    /// The texture's bytes in title memory, whole there (a resource's
    /// chunks are read before its place), and their size.
    pub memory: usize,
    pub size: u64,
    /// Maximum prefix the title's CPU row reader can address for this width.
    pub row_prefix_len: usize,
}

/// A loaded handle's own part of its record.
struct Loading {
    /// The texture's memory field names the handle ([`field_names`]), and
    /// whether the front end has said so once (before that the handle lives
    /// whatever names it: the title is creating its resource).
    field: bool,
    told: bool,
    /// The layer's resource objects at the handle that live
    /// (`crate::resource` `at_handle`).
    objects: u32,
    /// Original bytes, including tile padding that no GPU readback can supply.
    /// Discarded when a resource object can start changing the texture.
    row_prefix: Option<Arc<[u8]>>,
    /// Its upload while the drain has not sent it ([`sent`]): where
    /// [`level_image`] reads its levels; and whether the drain has sent its
    /// upload and exchange (its texture is in its resting state from then).
    unsent: Option<Unsent>,
    sent: bool,
}

impl Drop for Loading {
    fn drop(&mut self) {
        if !self.sent {
            LOADED_UNSENT.fetch_sub(1, Relaxed);
        }
    }
}

/// A loaded handle's upload memory, kept until its upload is on the queue.
struct Unsent {
    /// Keeps the memory mapped.
    _buffer: ID3D12Resource,
    /// The mapping's start: the footprints' offsets are from there.
    base: *const u8,
    copies: Vec<(u32, D3D12_PLACED_SUBRESOURCE_FOOTPRINT)>,
}
// SAFETY: the mapping of a live upload buffer the card only reads; it is
// read under the handles' lock.
unsafe impl Send for Unsent {}

thread_local! {
    /// The loaded textures handed out on this thread since its last place
    /// ended ([`placed_pages`]): handle, memory, bytes.
    static NOTES: std::cell::RefCell<Vec<(u64, usize, usize)>> = const { std::cell::RefCell::new(Vec::new()) };
}

/// A handle for loaded texture `l`, its texture complete at once: the bytes
/// at `l.memory` are detiled here, on the calling thread, into upload
/// memory by the full layout of `l.desc` (the levels and places the texture
/// events take for the description, `crate::texevents::handle_shape`), and
/// their upload is queued for the next submission's drain; the handle shows
/// that texture from now on, and its level set never changes. The texture
/// rests in the shader-read and copy-source states
/// (`crate::texevents::Hosted::for_loaded`). Its range is noted for this
/// thread's place ([`placed_pages`]). Never 0.
pub fn hand_out_loaded(l: &Loaded) -> u64 {
    let _zone = larp_tracy::zone!("mips: a loaded texture handed out");
    add(LOADED_HANDED, 1);
    let key = crate::resource::placed_desc_key(&l.desc);
    let shape = crate::texevents::handle_shape(&key, 0);
    let hosted = shape.as_deref().and_then(Hosted::for_loaded);
    if crate::perf_flags::opt_tex_workers()
        && let Some(ref h) = hosted
    {
        let _ = h.texture(crate::texevents::Maker::Thread);
    }
    let texture = l.texture;
    let bytes: &[u8] = if l.memory == 0 || l.size == 0 {
        &[]
    } else {
        // SAFETY: the title's storage read filled this range before placement.
        unsafe { std::slice::from_raw_parts(l.memory as *const u8, l.size as usize) }
    };
    let prefix_len = l.row_prefix_len.min(bytes.len());
    let row_prefix = (prefix_len != 0).then(|| Arc::from(&bytes[..prefix_len]));
    let range = Range {
        kind: Kind::Whole,
        texinfo: l.texture,
        class: 0,
        desc: l.desc,
        first: 0,
        size: l.size,
        cpu_read: false,
        shifted: false,
        content: None,
    };
    LOADED_UNSENT.fetch_add(1, Release);
    let mut record = Record {
        range,
        key,
        shown: None,
        shown_name: None,
        shown_whole: false,
        shown_hashes: None,
        target: 0,
        changes: VecDeque::new(),
        next_change: 0,
        cpu_slices: BTreeMap::new(),
        cpu_image: None,
        loaded: Some(Box::new(Loading { field: false, told: false, objects: 0, row_prefix, unsent: None, sent: false })),
    };
    let mut ops = Vec::new();
    match (&shape, &hosted) {
        (Some(shape), Some(hosted)) if !bytes.is_empty() => {
            let mips = shape.layout().desc.mips;
            let d = detile(shape, hosted, (0, mips), 0, bytes, false, None, LOADED_BYTES, false);
            let layout = shape.layout();
            let slices = if layout.desc.dimension == larp_formats::texture::Dimension::Tex3d { 1 } else { layout.slices };
            let missing = (mips * slices) as usize - d.done.len().min((mips * slices) as usize);
            if d.misplaced || missing > 0 {
                premise(PLACE, || {
                    format!(
                        "loaded texture {texture:#x}: {missing} of its (level, slice) pieces are not in its {:#x} bytes \
                         where the layout puts them (size {:#x}): not uploaded",
                        l.size, layout.size
                    )
                });
            }
            if let Some(Op::Upload { buffer, copies, .. }) = &d.upload
                && let Some(loading) = record.loaded.as_mut()
            {
                loading.unsent = Some(Unsent { _buffer: buffer.clone(), base: d.base, copies: copies.clone() });
            }
            ops.extend(d.upload);
            ops.push(Op::Shows { handle: 0, hosted: hosted.clone() });
            record.shown = Some((0, shape.clone(), hosted.clone()));
        }
        _ => premise(PLACE, || {
            format!(
                "the layout library knows no console layout of loaded texture {texture:#x}'s description, or it has \
                 no bytes: it is not uploaded"
            )
        }),
    }
    let (handle, overflow, dropped) = with_mips(|m| {
        let mut dropped = Vec::new();
        let (handle, overflow) = insert(m, record, &mut dropped);
        if handle == HANDLE {
            return (handle, overflow, dropped);
        }
        // The entry and the ops under the queue's lock, as at a change's
        // completion: a drain takes both or neither.
        if let (Some(shape), Some(hosted)) = (&shape, &hosted)
            && let Some(Op::Shows { handle: h, .. }) = ops.last_mut()
        {
            *h = handle;
            let mut queued = OPS.lock().unwrap_or_else(|e| e.into_inner());
            crate::texevents::handle_shows(handle, key, 0, shape.clone(), hosted.clone());
            queued.extend(ops);
            OPS_PENDING.store(true, Release);
        }
        (handle, overflow, dropped)
    });
    drop(overflow);
    retire_dropped_hosted(dropped);
    if handle != HANDLE {
        NOTES.with(|n| n.borrow_mut().push((handle, l.memory, l.size as usize)));
    }
    handle
}

/// Whether `handle` is a loaded handle that lives.
pub fn is_loaded(handle: u64) -> bool {
    with_mips(|m| record(m, handle).is_ok_and(|r| r.loaded.is_some()))
}

/// Whether the texture's memory field names loaded handle `handle`: true
/// when `tex_create_d3d_resource` has returned and kept it there, false
/// when it has not (it kept 0, or took a committed way) and from the
/// replaced `tex_release`. The handle is released when neither the field
/// nor an object of the layer's names it any more; one that nothing names
/// when the front end first says is counted. Idempotent; a handle of the
/// other kind, or one not known, is left alone.
pub fn field_names(handle: u64, names: bool) {
    let old = with_mips(|m| {
        let Ok(r) = record(m, handle) else { return None };
        let Some(l) = r.loaded.as_mut() else { return None };
        let first = !l.told;
        l.told = true;
        l.field = names;
        if l.field || l.objects > 0 {
            return None;
        }
        if first {
            add(UNNAMED, 1);
        }
        add(LOADED_RELEASED, 1);
        free(m, handle)
    });
    drop(old);
}

/// The answer to an object asked for at a handle (`crate::resource`
/// `create_at_address`, device method 0x428).
pub(crate) enum AtHandle {
    /// A mip handle, or one not known: success with no object, as before.
    Mip,
    /// A loaded handle: an object whose texture is this one, in this
    /// resting state (a host resource state).
    Loaded(ID3D12Resource, u32),
    /// Refused (said).
    Refused,
}

/// An object of description `words` in initial layout `layout` (the title's
/// barrier layout) asked for at `handle`. At a loaded handle the object
/// names the handle from here until [`object_gone`] (also when its texture
/// cannot be made: then it is gone here).
pub(crate) fn object_asked(handle: u64, words: &[u32; 14], layout: u32) -> AtHandle {
    let hosted = with_mips(|m| {
        let r = match record(m, handle) {
            Ok(r) => r,
            Err(kind) => {
                add(OBJECTS_ASKED, 1);
                premise(kind, || format!("a resource object asked for at {handle:#x}"));
                return Err(AtHandle::Mip);
            }
        };
        if r.loaded.is_none() {
            add(OBJECTS_ASKED, 1);
            return Err(AtHandle::Mip);
        }
        let texinfo = r.range.texinfo;
        // The description's layout word (11) names how the memory at the
        // address is tiled. The title leaves it 0 where the place named
        // one, in the place's own tracked path (`tex_create_d3d_resource`,
        // its description made with no swizzle allowed, 0x14193E066) and in
        // the promotion of a placed texture
        // (`tex_ensure_d3d_resource_at_address` 0x1456F7FC0): the object is
        // of the same texels, which the handle's texture holds detiled, so
        // a 0 there is the handle's own.
        let mut asked = crate::resource::placed_desc_key(words);
        if asked[11] == 0 {
            asked[11] = r.key[11];
        }
        if asked != r.key {
            premise(OTHER_DESC, || {
                format!(
                    "a resource object asked for at loaded handle {handle:#x} (texture {texinfo:#x}) with description \
                     {words:x?}, not the handle's {:x?}: refused",
                    r.key
                )
            });
            return Err(AtHandle::Refused);
        }
        // The layouts that write: render target, unordered access, depth
        // write, copy and resolve destination, and the queue-specific
        // unordered access and copy destination ones.
        const WRITES: [u32; 9] = [2, 3, 4, 8, 10, 20, 23, 26, 29];
        if WRITES.contains(&layout) {
            premise(LAYOUT, || {
                format!(
                    "a resource object asked for at loaded handle {handle:#x} (texture {texinfo:#x}) in layout {layout}, \
                     which writes"
                )
            });
        }
        let Some((_, _, hosted)) = r.shown.clone() else {
            premise(PLACE, || format!("a resource object asked for at loaded handle {handle:#x}, which has no texture: refused"));
            return Err(AtHandle::Refused);
        };
        if let Some(l) = r.loaded.as_mut() {
            l.objects += 1;
        }
        Ok(hosted)
    });
    let hosted = match hosted {
        Ok(hosted) => hosted,
        Err(answer) => return answer,
    };
    // Made outside the handles' lock (the object names the handle already,
    // so it lives meanwhile).
    match hosted.texture(crate::texevents::Maker::Slot) {
        Some(texture) => {
            // The reference acquired above pins the record. Invalidate before
            // publishing the object, even if it starts in a read-only layout.
            with_mips(|m| {
                if let Ok(r) = record(m, handle)
                    && let Some(l) = r.loaded.as_mut()
                {
                    l.row_prefix = None;
                }
            });
            add(OBJECTS_MADE, 1);
            AtHandle::Loaded(texture.clone(), hosted.rest().0 as u32)
        }
        None => {
            premise(PLACE, || format!("a resource object asked for at loaded handle {handle:#x}, whose texture the host did not make: refused"));
            object_gone(handle);
            AtHandle::Refused
        }
    }
}

/// The layer's object at loaded handle `handle` is gone (the title's last
/// Release landed, or the object was refused): it names the handle no
/// more.
pub(crate) fn object_gone(handle: u64) {
    let old = with_mips(|m| {
        let Ok(r) = record(m, handle) else { return None };
        let Some(l) = r.loaded.as_mut() else { return None };
        l.objects = l.objects.saturating_sub(1);
        if !l.told || l.field || l.objects > 0 {
            return None;
        }
        add(LOADED_RELEASED, 1);
        free(m, handle)
    });
    drop(old);
}

/// The title mapped the layer's object at loaded handle `handle`: it is
/// given the handle, which faults where it is used as an address.
pub(crate) fn object_mapped(handle: u64) {
    premise(MAPPED, || format!("the resource object at loaded handle {handle:#x} was mapped: given the handle"));
}

/// A texture view (`view`) or object of the title's, of description `desc`,
/// at `address` in the streaming arena. A resource's texture there is a
/// loaded texture, at its handle; the title's kind-3 external allocations
/// are in the arena too and hold textures of their own at their address
/// (the video planes, the composed sets, the render targets made in them),
/// which no place
/// covers. So the premise is broken by a texture in a resource's physical
/// chunk: one already placed (a streamed final range,
/// `crate::streamed::placed`), or one this thread's place is making, which
/// is known only at its end ([`placed_arena_textures`]): the texture is
/// noted for this thread until then.
pub(crate) fn arena_texture(address: u64, view: bool, desc: &[u32; 14]) {
    if crate::finals::in_class(crate::finals::Class::Streamed, address as usize) {
        in_chunk(address, view, desc);
        return;
    }
    ARENA_NOTES.with(|n| {
        let mut n = n.borrow_mut();
        if n.len() == ARENA_NOTED {
            n.pop_front();
        }
        n.push_back((address, view, *desc));
    });
}

/// At the end of a place on this thread (`crate::streamed::placed`, with
/// the place's physical chunks): the arena textures noted on this thread
/// since its last place that lie in one of them break the premise; the
/// notes go, whatever they were.
pub(crate) fn placed_arena_textures(chunks: &[(usize, usize)]) {
    let notes = ARENA_NOTES.with(|n| std::mem::take(&mut *n.borrow_mut()));
    for (address, view, desc) in notes {
        let at = address as usize;
        if chunks.iter().any(|&(c, n)| at >= c && at - c < n) {
            in_chunk(address, view, &desc);
        }
    }
}

/// A texture of the title's in a resource's chunk ([`arena_texture`]).
/// Beside the premise's count, each kind and description is said the first
/// time it is seen, so a run names what the title makes there (the first
/// [`ARENA_SAID`] of them).
fn in_chunk(address: u64, view: bool, desc: &[u32; 14]) {
    let kind = if view { "view" } else { "object" };
    premise(ARENA, || format!("a texture {kind} at {address:#x}, in a resource's chunk, of description {desc:x?}"));
    let mut seen = ARENA_SEEN.lock().unwrap_or_else(|e| e.into_inner());
    if seen.len() < ARENA_SAID && seen.insert((view, *desc)) {
        tracing::debug!(
            "mip handles: a texture {kind} in a resource's chunk of a description not seen there before \
             (number {} of at most {ARENA_SAID} said): at {address:#x}, description {desc:x?}",
            seen.len()
        );
    }
}

/// How many distinct textures in a resource's chunk [`in_chunk`] says.
const ARENA_SAID: usize = 64;
static ARENA_SEEN: Mutex<BTreeSet<(bool, [u32; 14])>> = Mutex::new(BTreeSet::new());

/// The arena textures a thread notes at most until its next place ends:
/// the oldest go first (a thread that never places, a view writer, holds
/// no more).
const ARENA_NOTED: usize = 256;

thread_local! {
    /// The arena textures not in a placed chunk made on this thread since
    /// its last place ended ([`arena_texture`]): address, view, description.
    static ARENA_NOTES: std::cell::RefCell<VecDeque<(u64, bool, [u32; 14])>> =
        const { std::cell::RefCell::new(VecDeque::new()) };
}

/// The drain sent the uploads queued ahead of `handle`'s exchange
/// (`Host::mips_send`, after its list is on the graphics queue): a loaded
/// handle's levels are read on the card from here on ([`level_image`]),
/// and its upload memory goes.
pub(crate) fn sent(handle: u64) {
    if LOADED_UNSENT.load(Acquire) == 0 {
        return;
    }
    let unsent = with_mips(|m| {
        if let Ok(r) = record(m, handle)
            && let Some(l) = r.loaded.as_mut()
        {
            if !l.sent {
                l.sent = true;
                LOADED_UNSENT.fetch_sub(1, Relaxed);
            }
            return l.unsent.take();
        }
        None
    });
    drop(unsent);
}

/// A reader's plain image of title level `level` of loaded handle
/// `handle`'s texture: tight rows (of blocks), slices in order. From its
/// upload memory while the drain has not sent its upload; else copied on
/// the card into a read-back buffer by a list of the layer's own on the
/// graphics queue, behind the upload, with a fence of its own, which this
/// thread waits for (`Host::read_now`). The texture is in its resting
/// state, which a copy reads, as no list moves a texture with no object.
/// None, with the premise said: not a live loaded handle, a texture with a
/// resource object (its state is the title's lists'), a level not held.
pub fn level_image(handle: u64, level: u32) -> Option<CpuImage> {
    let _zone = larp_tracy::zone!("mips: a loaded level's image");
    enum Got {
        Image(CpuImage),
        Card(Arc<Hosted>, Plan),
    }
    let got = with_mips(|m| {
        let r = match record(m, handle) {
            Ok(r) => r,
            Err(kind) => {
                premise(kind, || format!("level_image({handle:#x}, {level})"));
                return None;
            }
        };
        let texinfo = r.range.texinfo;
        let Some(l) = r.loaded.as_ref() else {
            premise(OTHER_KIND, || format!("level_image({handle:#x}, {level}) of a mip handle"));
            return None;
        };
        if l.objects > 0 {
            premise(READ_OBJECT, || {
                format!("level {level} of loaded texture {texinfo:#x} (handle {handle:#x}) asked for: it has a resource object")
            });
            return None;
        }
        let Some((_, shape, hosted)) = r.shown.clone() else {
            premise(NOT_READ, || format!("level {level} of loaded handle {handle:#x} asked for: it has no texture"));
            return None;
        };
        let Some(plan) = plan(&shape, &hosted, level) else {
            premise(NOT_READ, || format!("level {level} of loaded handle {handle:#x} asked for: it does not hold it"));
            return None;
        };
        match &l.unsent {
            Some(u) => {
                // Each piece where the detiling put it.
                let mut at = Vec::with_capacity(plan.parts.len());
                for &(sub, _) in &plan.parts {
                    let Some(&(_, f)) = u.copies.iter().find(|c| c.0 == sub) else {
                        premise(NOT_READ, || {
                            format!("level {level} of loaded handle {handle:#x} asked for: subresource {sub} was not detiled")
                        });
                        return None;
                    };
                    at.push((sub, f));
                }
                // SAFETY: the upload memory's mapping holds each footprint
                // (the buffer is kept under the lock held here).
                let bytes = unsafe { tight(u.base, &at, plan.rows, plan.row_bytes) };
                add(IMAGES_UPLOAD, 1);
                Some(Got::Image(plan.image(bytes)))
            }
            None if l.sent => Some(Got::Card(hosted, plan)),
            None => {
                premise(NOT_READ, || format!("level {level} of loaded handle {handle:#x} asked for: it had no upload memory"));
                None
            }
        }
    })?;
    let (hosted, plan) = match got {
        Got::Image(image) => return Some(image),
        Got::Card(hosted, plan) => (hosted, plan),
    };
    let began = std::time::Instant::now();
    let read = crate::host::host()
        .zip(hosted.made())
        .and_then(|(host, texture)| host.read_now(texture, &plan.parts, plan.total));
    add(WAIT_US, began.elapsed().as_micros() as u64);
    let Some(bytes) = read else {
        premise(NOT_READ, || format!("level {level} of loaded handle {handle:#x} could not be read back from the card"));
        return None;
    };
    add(IMAGES_CARD, 1);
    // SAFETY: the read-back buffer's bytes hold each footprint.
    let bytes = unsafe { tight(bytes.as_ptr(), &plan.parts, plan.rows, plan.row_bytes) };
    Some(plan.image(bytes))
}

/// Share the original row prefix if it covers the request (or the entire
/// placement, for a short texture). A resource object permanently invalidates
/// this snapshot even after its last Release. Readers keep their own reference.
pub fn placed_row_prefix(handle: u64, len: usize) -> Option<Arc<[u8]>> {
    with_mips(|m| {
        let r = record(m, handle).ok()?;
        let bytes = r.loaded.as_ref()?.row_prefix.as_ref()?;
        (bytes.len() >= len.min(r.range.size as usize)).then(|| bytes.clone())
    })
}

/// The first `len` bytes of loaded handle `handle`'s memory as the title
/// placed them (fewer where the texture is smaller), for title code that
/// reads a texture's memory itself, with no layout object (`apps/larp`
/// `mips.rs` `rows_from_memory`): the plain images ([`level_image`]) of the
/// levels that begin there, each put back by the layout the bytes came in
/// (`larp_formats::texture::Layout::tile`). What the layout leaves
/// between levels is zero. None, with the premise said: not a live loaded
/// handle, a level's image not to be had, a layout with no address for an
/// element.
pub fn memory_start(handle: u64, len: usize) -> Option<Vec<u8>> {
    let _zone = larp_tracy::zone!("mips: a loaded texture's memory rebuilt");
    let layout = with_mips(|m| match record(m, handle) {
        Ok(r) if r.loaded.is_some() => r.shown.as_ref().map(|(_, shape, _)| shape.layout().clone()),
        _ => None,
    });
    let Some(layout) = layout else {
        premise(NOT_READ, || format!("the memory of loaded handle {handle:#x} asked for: it has no texture"));
        return None;
    };
    let len = len.min(layout.size as usize);
    let three_d = layout.desc.dimension == larp_formats::texture::Dimension::Tex3d;
    let slices = if three_d { 1 } else { layout.slices };
    let mut tiled = vec![0u8; layout.size as usize];
    for level in 0..layout.desc.mips.min(layout.mips.len() as u32) {
        let mut image = None;
        for slice in 0..slices {
            if place(&layout, level, slice).0 >= len as u64 {
                continue;
            }
            if image.is_none() {
                image = Some(level_image(handle, level)?);
            }
            let i = image.as_ref()?;
            let slice_bytes = i.row_bytes as usize * i.rows as usize;
            let rows = if three_d { i.bytes.get(..) } else { i.bytes.get(slice as usize * slice_bytes..) };
            let put = rows.map(|rows| layout.tile(&mut tiled, level, slice, rows, i.row_bytes as usize, slice_bytes));
            if !matches!(put, Some(Ok(()))) {
                premise(NOT_READ, || {
                    format!("the memory of loaded handle {handle:#x} asked for: level {level} of slice {slice} is not put back by its layout ({put:?})")
                });
                return None;
            }
        }
    }
    tiled.truncate(len);
    Some(tiled)
}

/// A level's subresources, one per slice, and their footprints packed in a
/// read-back buffer of `total` bytes; the rows of each depth slice of a
/// subresource and the bytes of a row with no padding; the level's size.
struct Plan {
    parts: Vec<(u32, D3D12_PLACED_SUBRESOURCE_FOOTPRINT)>,
    total: u64,
    rows: u32,
    row_bytes: u32,
    width: u32,
    height: u32,
    depth: u32,
}

impl Plan {
    fn image(&self, bytes: Vec<u8>) -> CpuImage {
        CpuImage {
            bytes: bytes.into(),
            width: self.width,
            height: self.height,
            depth: self.depth,
            row_bytes: self.row_bytes,
            rows: self.rows,
        }
    }
}

/// The [`Plan`] of title level `level` of `hosted` (of `shape`).
fn plan(shape: &Shape, hosted: &Hosted, level: u32) -> Option<Plan> {
    let host = crate::host::host()?;
    let d = hosted.desc();
    let three_d = d.Dimension == D3D12_RESOURCE_DIMENSION_TEXTURE3D;
    let slices = if three_d { 1 } else { u32::from(d.DepthOrArraySize).max(1) };
    let (base, _) = shape.levels();
    let mut parts = Vec::with_capacity(slices as usize);
    let (mut total, mut rows, mut row_bytes) = (0u64, 0u32, 0u64);
    for slice in 0..slices {
        let sub = subresource(shape, hosted, level, slice)?;
        let mut f = D3D12_PLACED_SUBRESOURCE_FOOTPRINT::default();
        let mut bytes = 0u64;
        total = total.next_multiple_of(PLACEMENT);
        // SAFETY: outputs for one subresource.
        unsafe {
            host.device.GetCopyableFootprints(d, sub, 1, total, Some(&mut f), Some(&mut rows), Some(&mut row_bytes), Some(&mut bytes));
        }
        if bytes == u64::MAX || bytes == 0 {
            return None;
        }
        total += bytes;
        parts.push((sub, f));
    }
    let host_level = level.checked_sub(base)?;
    let depth = if three_d { (u32::from(d.DepthOrArraySize) >> host_level).max(1) } else { slices };
    Some(Plan {
        parts,
        total,
        rows,
        row_bytes: u32::try_from(row_bytes).ok()?,
        width: u32::try_from((d.Width >> host_level).max(1)).ok()?,
        height: (d.Height >> host_level).max(1),
        depth,
    })
}

/// The pieces `parts` (footprints from `base`) as one plain image: per
/// piece, per depth slice, `rows` rows of `row_bytes`.
///
/// # Safety
/// `base` holds every footprint.
unsafe fn tight(base: *const u8, parts: &[(u32, D3D12_PLACED_SUBRESOURCE_FOOTPRINT)], rows: u32, row_bytes: u32) -> Vec<u8> {
    let (rows, row_bytes) = (rows as usize, row_bytes as usize);
    let mut out = Vec::with_capacity(parts.iter().map(|(_, f)| f.Footprint.Depth as usize * rows * row_bytes).sum());
    for (_, f) in parts {
        let pitch = f.Footprint.RowPitch as usize;
        for row in 0..f.Footprint.Depth as usize * rows {
            // SAFETY: the caller's.
            let from = unsafe { std::slice::from_raw_parts(base.add(f.Offset as usize + row * pitch), row_bytes) };
            out.extend_from_slice(from);
        }
    }
    out
}

/// At the end of a place on this thread (`crate::streamed::placed`, with
/// the place's chunks, title addresses and bytes): the 4 KiB pages of the
/// streaming arena that lie wholly inside the ranges of the loaded
/// textures handed out on this thread since its last place, ranges that
/// touch taken as one, sorted and apart. A range is taken only while its
/// handle lives and when it lies inside one of the chunks and the arena;
/// the thread's notes go here whatever they were.
pub(crate) fn placed_pages(chunks: &[(usize, usize)]) -> Vec<(usize, usize)> {
    const SMALL: usize = 4096;
    let notes = NOTES.with(|n| std::mem::take(&mut *n.borrow_mut()));
    if notes.is_empty() {
        return Vec::new();
    }
    let live: Vec<bool> = with_mips(|m| notes.iter().map(|&(h, ..)| record(m, h).is_ok_and(|r| r.loaded.is_some())).collect());
    let mut ranges = Vec::with_capacity(notes.len());
    for (&(_, at, len), live) in notes.iter().zip(live) {
        if !crate::pager::in_arena(at, len.max(1)) {
            add(OUTSIDE_ARENA, 1);
            add(OUTSIDE_BYTES, len as u64);
            continue;
        }
        if !live || !chunks.iter().any(|&(c, n)| at >= c && at + len <= c + n) {
            add(NOTES_UNUSED, 1);
            continue;
        }
        ranges.push((at, at + len));
    }
    ranges.sort_unstable();
    let mut merged: Vec<(usize, usize)> = Vec::with_capacity(ranges.len());
    for (a, b) in ranges {
        match merged.last_mut() {
            Some(last) if a <= last.1 => last.1 = last.1.max(b),
            _ => merged.push((a, b)),
        }
    }
    let noted: usize = merged.iter().map(|&(a, b)| b - a).sum();
    let pages: Vec<(usize, usize)> = merged
        .into_iter()
        .filter_map(|(a, b)| {
            let (a, b) = (a.next_multiple_of(SMALL), b / SMALL * SMALL);
            (a < b).then_some((a, b))
        })
        .collect();
    let given: usize = pages.iter().map(|&(a, b)| b - a).sum();
    add(SHARED_BYTES, (noted - given) as u64);
    pages
}

/// Bytes of loaded textures' pages given up since the start ([`given_up`]),
/// in every build.
static GIVEN_UP: AtomicU64 = AtomicU64::new(0);

/// The pages [`placed_pages`] gave were given up to the system: `discarded`
/// bytes by `DiscardVirtualMemory`, `reset` by `MEM_RESET`, `refused` by
/// neither (said once).
pub(crate) fn given_up(discarded: u64, reset: u64, refused: u64) {
    GIVEN_UP.fetch_add(discarded + reset, Relaxed);
    add(DISCARDED_BYTES, discarded);
    add(RESET_BYTES, reset);
    if refused > 0 {
        premise(NOT_GIVEN, || format!("{refused:#x} bytes of loaded textures' pages the system would not take back"));
    }
}

/// [`GIVEN_UP`].
pub(crate) fn given_up_bytes() -> u64 {
    GIVEN_UP.load(Relaxed)
}

/// The premises ([`premise`]): a handle not known (not of a handle's
/// shape, or never handed out); used after its release; a view or object
/// of another description than the handle's; bytes landing past a
/// buffer, at a handle, or twice in a buffer (requests that overlap); a
/// buffer never completed; a level's place in the layout disagreeing with a read
/// or a loaded texture's bytes; a read or issue with no change open; a
/// handle of one kind used as the other; an object at a loaded handle in a
/// layout that writes; a loaded handle's object mapped; a texture view or
/// object in the streaming arena; a CPU reader's texture with an object; a
/// level not read back; pages the system would not take back; of the kept
/// textures (module comment): a mip texture with no name; a name found
/// with another description; a read of a change answered from the store; a
/// piece detiled again that differs from what filled the found texture; no
/// budget reported for the card.
const UNKNOWN: usize = 0;
const STALE: usize = 1;
const OTHER_DESC: usize = 2;
const OUTSIDE: usize = 3;
const UNLANDED: usize = 4;
const PLACE: usize = 5;
const NO_CHANGE: usize = 6;
const OTHER_KIND: usize = 7;
const LAYOUT: usize = 8;
const MAPPED: usize = 9;
const ARENA: usize = 10;
const READ_OBJECT: usize = 11;
const NOT_READ: usize = 12;
const NOT_GIVEN: usize = 13;
const KEPT_UNNAMED: usize = 14;
const KEPT_OTHER_DESC: usize = 15;
const KEPT_READ: usize = 16;
const KEPT_DIFFERENT: usize = 17;
const KEPT_NO_BUDGET: usize = 18;
const PREMISES: usize = 19;
const PREMISE_NAMES: [&str; PREMISES] = [
    "a handle not known",
    "a handle used after its release",
    "a view or an object of another description than the handle's",
    "bytes landing past a transient buffer, at a handle, or twice in a buffer",
    "a buffer never completed (a view of levels whose reads have not landed, a release with reads to land, a failed read)",
    "a level's place in the layout disagreeing with a read's or a loaded texture's bytes or size",
    "a read or an issue with no change open",
    "a handle of one kind used as the other (a mip handle's call with a loaded handle, or the reverse)",
    "a resource object at a loaded handle asked for in a layout that writes",
    "a loaded handle's resource object mapped",
    "a texture view or object in a resource's chunk of the streaming arena (must be none: loaded textures are at their handles)",
    "a CPU reader's loaded texture with a resource object (its state is the title's lists')",
    "a loaded texture's level not read back",
    "loaded textures' pages the system would not take back",
    "a mip texture with no name (no file record for its texinfo, or the texinfo before its file's table): never kept",
    "a name found in the store with another description than the change's (the name does not name one texture)",
    "a read made for a change answered from the store",
    "a piece of a found texture detiled again differs from what filled it (LARP_KEPT_CHECK; expected 0)",
    "no budget reported for the card's memory (nothing is kept)",
];
/// Since the start, in every build.
static WRONG: [AtomicU64; PREMISES] = [const { AtomicU64::new(0) }; PREMISES];

/// A premise of the design found wrong: counted, said once per kind (with
/// `what`), in every build.
fn premise(kind: usize, what: impl FnOnce() -> String) {
    if WRONG[kind].fetch_add(1, Relaxed) == 0 {
        tracing::warn!(
            "mip handles: a premise is wrong: {}: {} (said once; counted in the line \"mip handles: premises\")",
            PREMISE_NAMES[kind],
            what()
        );
    }
}

// Per-frame counts (diagnostics builds).
const HANDED_WHOLE: usize = 0;
const HANDED_IN_PLACE: usize = 1;
const GROWN: usize = 2;
const SHRUNK: usize = 3;
const RELEASED: usize = 4;
const READS: usize = 5;
const READ_BYTES: usize = 6;
const DETILED_BYTES: usize = 7;
const CARD_COPIES: usize = 8;
const CARD_BYTES: usize = 9;
const VIEWS: usize = 10;
const VIEWS_DEVICE: usize = 11;
const EXCHANGED: usize = 12;
const SLOTS_REMADE: usize = 13;
const OBJECTS_ASKED: usize = 14;
const NO_UPLOAD: usize = 15;
const NOT_DETILED: usize = 16;
const LOADED_HANDED: usize = 17;
const LOADED_RELEASED: usize = 18;
const LOADED_BYTES: usize = 19;
const UNNAMED: usize = 20;
const OBJECTS_MADE: usize = 21;
const IMAGES_UPLOAD: usize = 22;
const IMAGES_CARD: usize = 23;
const WAIT_US: usize = 24;
const DISCARDED_BYTES: usize = 25;
const RESET_BYTES: usize = 26;
const SHARED_BYTES: usize = 27;
const OUTSIDE_ARENA: usize = 28;
const OUTSIDE_BYTES: usize = 29;
const NOTES_UNUSED: usize = 30;
const FROM_SHOWN: usize = 31;
const FROM_KEPT: usize = 32;
const NOT_FOUND: usize = 33;
const READS_SAVED: usize = 34;
const READ_BYTES_SAVED: usize = 35;
const KEPT_ENTERED: usize = 36;
const DROPPED: usize = 37;
const DROPPED_BYTES: usize = 38;
const SUPERSEDED: usize = 39;
const NOT_INDEXED: usize = 40;
const CHECK_COMPARED: usize = 41;
const CHECK_DIFFERENT: usize = 42;
const CHECK_UNCOMPARED: usize = 43;
const COUNTS: usize = 44;

static FRAME: [AtomicU64; COUNTS] = [const { AtomicU64::new(0) }; COUNTS];

#[inline]
fn add(i: usize, n: u64) {
    #[cfg(feature = "diagnostics")]
    FRAME[i].fetch_add(n, Relaxed);
    #[cfg(not(feature = "diagnostics"))]
    let _ = (i, n, &FRAME);
}

/// The drain made `n` slots showing a handle again (`Host::texture_send`).
pub(crate) fn remade(n: u64) {
    add(SLOTS_REMADE, n);
}

/// The periodic line, beside the allocator's (`crate::host`): in a
/// diagnostics build the handles' counts per frame; in every build the
/// premises found wrong since the start, when one of the counts moved since
/// the line last said them.
pub(crate) fn line(frames: f64) {
    #[cfg(feature = "diagnostics")]
    {
        let c: [f64; COUNTS] = std::array::from_fn(|i| FRAME[i].swap(0, Relaxed) as f64 / frames);
        let mb = |i: usize| c[i] / 1e6;
        if c.iter().any(|&n| n > 0.0) {
            let (live, buffers) = with_mips(|m| (m.slots.iter().filter(|s| s.record.is_some()).count(), m.buffers.len()));
            tracing::debug!(
                "mip handles per frame: handed out {:.2} whole, {:.2} in place; level sets grown {:.2}, shrunk {:.2}; \
                 released {:.2}; reads into transient buffers {:.2}, {:.2} MB; detiled {:.2} MB (reads with no upload \
                 memory {:.2}, slices not detiled {:.2}); card copies {:.1} subresources, {:.2} MB; views of handles \
                 {:.1}, through device 0x230 {:.2}; textures exchanged {:.2}, slots made again {:.1}; resource \
                 objects asked for at a handle {:.2}; now {live} handles, {buffers} buffers waiting for bytes",
                c[HANDED_WHOLE],
                c[HANDED_IN_PLACE],
                c[GROWN],
                c[SHRUNK],
                c[RELEASED],
                c[READS],
                mb(READ_BYTES),
                mb(DETILED_BYTES),
                c[NO_UPLOAD],
                c[NOT_DETILED],
                c[CARD_COPIES],
                mb(CARD_BYTES),
                c[VIEWS],
                c[VIEWS_DEVICE],
                c[EXCHANGED],
                c[SLOTS_REMADE],
                c[OBJECTS_ASKED],
            );
            let images = c[IMAGES_CARD].max(f64::MIN_POSITIVE);
            tracing::debug!(
                "loaded handles per frame: handed out {:.2}, released {:.2} ({:.2} named by nothing when made); detiled at the place {:.2} MB; resource objects made at a handle {:.2}; level images from upload memory {:.2}, read back from the card {:.2} (waited {:.3} ms each); pages given up {:.3} MB (discarded {:.3}, reset {:.3}); texture bytes on shared pages {:.3} MB; textures outside the arena {:.2} ({:.3} MB); noted textures not taken (released, or outside the place's chunks) {:.2}",
                c[LOADED_HANDED],
                c[LOADED_RELEASED],
                c[UNNAMED],
                mb(LOADED_BYTES),
                c[OBJECTS_MADE],
                c[IMAGES_UPLOAD],
                c[IMAGES_CARD],
                c[WAIT_US] / 1e3 / images,
                mb(DISCARDED_BYTES) + mb(RESET_BYTES),
                mb(DISCARDED_BYTES),
                mb(RESET_BYTES),
                mb(SHARED_BYTES),
                c[OUTSIDE_ARENA],
                mb(OUTSIDE_BYTES),
                c[NOTES_UNUSED],
            );
        }
        let (kept, kept_bytes, stored) = with_mips(|m| (m.store.kept.len(), m.store.kept_bytes, m.store.by_name.len()));
        let found = [FROM_SHOWN, FROM_KEPT, NOT_FOUND, KEPT_ENTERED, DROPPED, CHECK_COMPARED, CHECK_UNCOMPARED];
        if kept > 0 || found.iter().any(|&i| c[i] > 0.0) {
            let card = crate::cardmem::figures().map_or("not reported".to_owned(), |f| {
                let heaps = crate::texheap::bytes().map_or(String::new(), |[heaps, taken]| {
                    format!(
                        "; the host textures' heaps: {} MB, {} MB of them free ({} MB asked free by the budget now)",
                        heaps >> 20,
                        heaps.saturating_sub(taken) >> 20,
                        (f.used + f.reserve()).saturating_sub(f.target()) >> 20
                    )
                });
                format!(
                    "{} MB in use against a target of {} MB (a budget of {} MB, the reserve {} MB){heaps}",
                    f.used >> 20,
                    f.target() >> 20,
                    f.budget >> 20,
                    f.reserve() >> 20
                )
            });
            tracing::debug!(
                "kept mip textures per frame: changes answered from a shown texture {:.2}, from a kept one {:.2}, not \
                 found {:.2}; reads not made {:.2}, {:.2} MB; textures kept {:.2}, dropped for the limit {:.2} ({:.2} \
                 MB), kept ones replaced by a new texture of their name {:.2}, new textures of a name shown elsewhere \
                 (not indexed) {:.2}; the check: pieces compared {:.1}, different {:.2} (expected 0), with nothing to \
                 compare {:.1}; now {kept} kept textures, {:.1} MB, {} shown; the card: {card}",
                c[FROM_SHOWN],
                c[FROM_KEPT],
                c[NOT_FOUND],
                c[READS_SAVED],
                mb(READ_BYTES_SAVED),
                c[KEPT_ENTERED],
                c[DROPPED],
                mb(DROPPED_BYTES),
                c[SUPERSEDED],
                c[NOT_INDEXED],
                c[CHECK_COMPARED],
                c[CHECK_DIFFERENT],
                c[CHECK_UNCOMPARED],
                kept_bytes as f64 / 1e6,
                stored - kept,
            );
        }
    }
    #[cfg(not(feature = "diagnostics"))]
    let _ = frames;
    // Said when a count moved since the line last said them: the counts
    // only rise, so their sum tells.
    static SAID: AtomicU64 = AtomicU64::new(0);
    let wrong: [u64; PREMISES] = std::array::from_fn(|i| WRONG[i].load(Relaxed));
    let sum: u64 = wrong.iter().sum();
    if sum != SAID.swap(sum, Relaxed) {
        let all: Vec<String> =
            wrong.iter().zip(PREMISE_NAMES).filter(|(n, _)| **n > 0).map(|(n, name)| format!("{name} {n}")).collect();
        tracing::warn!("mip handles: premises found wrong since the start (each said once): {}", all.join("; "));
    }
}
