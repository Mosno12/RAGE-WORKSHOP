//! Translated shaders kept on disk (decision 0003): under the configured
//! cache folder, keyed by the container's content, by the translator
//! that translated it (the BLAKE3 of its sources and settings, [`build`]),
//! and by the rules by hash that apply to the container's program
//! (`larp_shader::emit::rules_for`), so a changed translator never serves
//! an old translation, one that did not change keeps its translations
//! through a rebuild, and a rule by hash edited, added or removed translates
//! again only the programs it applies to.
//!
//! Lookup hierarchy:
//! 1. Bounded O(1) decoded-shader RAM LRU (`LARP_SHADER_RAM_CACHE_MB`, default
//!    256 MiB; `0` disables).
//! 2. Single-flight in-flight deduplication so concurrent pipeline workers
//!    never translate the same missing shader twice.
//! 3. Memory-mapped single-file `shaders.pak` (`SHPK` v1, O(log N) sorted TOC
//!    lookup, zero syscalls; opt-out `LARP_SHADER_PACK=0`).
//! 4. Transparent fallback to loose `00..ff` content-addressed cache files.
//! 5. Translate on miss, return directly without read-after-write disk I/O,
//!    and persist loose entries asynchronously on an E-core background writer
//!    thread (`LARP_SHADER_CACHE_SYNC=1` forces synchronous writes).
//!
//! The entry is our own encoding of [`HostShader`]: a field added to it
//! must be added to `encode` and `decode` too (entries of older builds
//! are ignored anyway).

use std::cmp::Ordering as CmpOrdering;
use std::collections::{BTreeMap, HashMap, VecDeque};
use std::fs::File;
use std::io::{BufWriter, Write};
use std::path::{Path, PathBuf};
use std::sync::atomic::{AtomicU64, Ordering};
use std::sync::{Arc, Condvar, Mutex, OnceLock};

use anyhow::{Context, bail, ensure};
use larp_pipeline::{Cache, CacheKey};
use larp_shader::emit::{HostShader, StaticSampler, UserData};
use larp_shader::resource::RootIndexedView;
use larp_shader::{HwStage, RootType};

/// Converter version for shader disk cache keys.
/// Version 1 did not distinguish translations made for 32-lane hosts.
const SHADER_CACHE_VERSION: u32 = 2;

/// Default RAM LRU cap for decoded [`HostShader`] entries (256 MiB).
/// Override with `LARP_SHADER_RAM_CACHE_MB` (`0` disables the RAM tier).
const DEFAULT_RAM_CACHE_MB: usize = 256;

const PACK_FILE: &str = "shaders.pak";
const PACK_NEXT_FILE: &str = "shaders.pak.next";
const SHPK_MAGIC: &[u8; 4] = b"SHPK";
const SHPK_VERSION: u32 = 1;
const SHPK_HEADER_LEN: usize = 32;
const SHPK_TOC_STRIDE: usize = 44;

const MAX_ASYNC_JOBS: usize = 256;
const MAX_ASYNC_BYTES: usize = 64 << 20;

static CACHE: OnceLock<Cache> = OnceLock::new();
static PACK: OnceLock<Option<MappedPack>> = OnceLock::new();
static HITS: AtomicU64 = AtomicU64::new(0);
static MISSES: AtomicU64 = AtomicU64::new(0);
static RAM_HITS: AtomicU64 = AtomicU64::new(0);
static PACK_HITS: AtomicU64 = AtomicU64::new(0);
static DISK_WRITE_ERRORS: AtomicU64 = AtomicU64::new(0);

// ---------------------------------------------------------------------------
// Bounded O(1) RAM LRU tier
// ---------------------------------------------------------------------------

fn parse_ram_cache_mb(value: Option<&str>) -> usize {
    match value.and_then(|v| v.trim().parse::<usize>().ok()) {
        Some(mb) => mb.saturating_mul(1 << 20),
        None => DEFAULT_RAM_CACHE_MB << 20,
    }
}

fn ram_cache_cap_bytes() -> usize {
    static CAP: OnceLock<usize> = OnceLock::new();
    *CAP.get_or_init(|| {
        let cap = parse_ram_cache_mb(std::env::var("LARP_SHADER_RAM_CACHE_MB").ok().as_deref());
        tracing::info!(
            mb = cap >> 20,
            "shader RAM LRU cache cap (LARP_SHADER_RAM_CACHE_MB)"
        );
        cap
    })
}

fn approx_shader_bytes(s: &HostShader) -> usize {
    256usize
        .saturating_add(s.dxil.len())
        .saturating_add(s.user_data.len().saturating_mul(16))
        .saturating_add(s.samplers.len().saturating_mul(16))
        .saturating_add(s.static_samplers.len().saturating_mul(40))
        .saturating_add(s.root_cbvs.len())
        .saturating_add(s.root_srvs.len())
        .saturating_add(s.root_uavs.len())
        .saturating_add(s.root_indexed_views.len().saturating_mul(20))
        .saturating_add(s.half_views.len().saturating_mul(8))
        .saturating_add(s.constant_reads.len().saturating_mul(16))
        .saturating_add(s.slot_views.len().saturating_mul(8))
}

struct RamNode {
    key: [u8; 32],
    shader: Arc<HostShader>,
    bytes: usize,
    prev: Option<usize>,
    next: Option<usize>,
}

/// O(1) byte-bounded intrusive LRU cache for decoded [`HostShader`]s.
struct RamCache {
    cap: usize,
    bytes: usize,
    head: Option<usize>,
    tail: Option<usize>,
    nodes: Vec<Option<RamNode>>,
    free: Vec<usize>,
    index: HashMap<[u8; 32], usize>,
}

impl RamCache {
    fn new(cap: usize) -> Self {
        Self {
            cap,
            bytes: 0,
            head: None,
            tail: None,
            nodes: Vec::new(),
            free: Vec::new(),
            index: HashMap::new(),
        }
    }

    fn detach(&mut self, idx: usize) {
        let (prev, next) = {
            let node = self.nodes[idx].as_ref().expect("live LRU node");
            (node.prev, node.next)
        };
        if let Some(p) = prev {
            self.nodes[p].as_mut().expect("prev LRU node").next = next;
        } else {
            self.head = next;
        }
        if let Some(n) = next {
            self.nodes[n].as_mut().expect("next LRU node").prev = prev;
        } else {
            self.tail = prev;
        }
        let node = self.nodes[idx].as_mut().expect("live LRU node");
        node.prev = None;
        node.next = None;
    }

    fn push_front(&mut self, idx: usize) {
        let old_head = self.head;
        {
            let node = self.nodes[idx].as_mut().expect("live LRU node");
            node.prev = None;
            node.next = old_head;
        }
        if let Some(h) = old_head {
            self.nodes[h].as_mut().expect("head LRU node").prev = Some(idx);
        } else {
            self.tail = Some(idx);
        }
        self.head = Some(idx);
    }

    fn remove(&mut self, idx: usize) -> Option<RamNode> {
        self.detach(idx);
        let node = self.nodes[idx].take()?;
        self.index.remove(&node.key);
        self.bytes = self.bytes.saturating_sub(node.bytes);
        self.free.push(idx);
        Some(node)
    }

    fn get(&mut self, key: &[u8; 32]) -> Option<Arc<HostShader>> {
        if self.cap == 0 {
            return None;
        }
        let &idx = self.index.get(key)?;
        if self.head != Some(idx) {
            self.detach(idx);
            self.push_front(idx);
        }
        self.nodes[idx].as_ref().map(|n| Arc::clone(&n.shader))
    }

    fn insert(&mut self, key: [u8; 32], shader: Arc<HostShader>) -> (usize, bool) {
        if self.cap == 0 {
            return (0, false);
        }
        let size = approx_shader_bytes(&shader);
        if size > self.cap {
            if let Some(&old) = self.index.get(&key) {
                self.remove(old);
            }
            return (0, true);
        }
        if let Some(&existing) = self.index.get(&key) {
            self.remove(existing);
        }
        let mut evicted = 0usize;
        while self.bytes.saturating_add(size) > self.cap {
            let Some(victim) = self.tail else { break };
            self.remove(victim);
            evicted += 1;
        }
        let idx = if let Some(slot) = self.free.pop() {
            self.nodes[slot] = Some(RamNode {
                key,
                shader,
                bytes: size,
                prev: None,
                next: None,
            });
            slot
        } else {
            let slot = self.nodes.len();
            self.nodes.push(Some(RamNode {
                key,
                shader,
                bytes: size,
                prev: None,
                next: None,
            }));
            slot
        };
        self.index.insert(key, idx);
        self.bytes = self.bytes.saturating_add(size);
        self.push_front(idx);
        (evicted, false)
    }
}

fn ram_cache() -> &'static Mutex<RamCache> {
    static RAM: OnceLock<Mutex<RamCache>> = OnceLock::new();
    RAM.get_or_init(|| Mutex::new(RamCache::new(ram_cache_cap_bytes())))
}

fn ram_get(key: &[u8; 32]) -> Option<Arc<HostShader>> {
    let hit = ram_cache().lock().unwrap_or_else(|e| e.into_inner()).get(key);
    if hit.is_some() {
        RAM_HITS.fetch_add(1, Ordering::Relaxed);
    }
    hit
}

fn ram_insert(key: [u8; 32], shader: Arc<HostShader>) {
    let mut cache = ram_cache().lock().unwrap_or_else(|e| e.into_inner());
    let _ = cache.insert(key, shader);
}

// ---------------------------------------------------------------------------
// Single-flight translation deduplication
// ---------------------------------------------------------------------------

struct InFlight {
    done: Mutex<Option<Result<Arc<HostShader>, String>>>,
    ready: Condvar,
}

fn in_flight_map() -> &'static Mutex<HashMap<[u8; 32], Arc<InFlight>>> {
    static IN_FLIGHT: OnceLock<Mutex<HashMap<[u8; 32], Arc<InFlight>>>> = OnceLock::new();
    IN_FLIGHT.get_or_init(|| Mutex::new(HashMap::new()))
}

struct FlightOwner {
    key: [u8; 32],
    slot: Arc<InFlight>,
    finished: bool,
}

impl FlightOwner {
    fn finish(mut self, result: Result<Arc<HostShader>, String>) -> Result<Arc<HostShader>, String> {
        self.finished = true;
        in_flight_map()
            .lock()
            .unwrap_or_else(|e| e.into_inner())
            .remove(&self.key);
        *self.slot.done.lock().unwrap_or_else(|e| e.into_inner()) = Some(result.clone());
        self.slot.ready.notify_all();
        result
    }
}

impl Drop for FlightOwner {
    fn drop(&mut self) {
        if !self.finished {
            in_flight_map()
                .lock()
                .unwrap_or_else(|e| e.into_inner())
                .remove(&self.key);
            *self.slot.done.lock().unwrap_or_else(|e| e.into_inner()) =
                Some(Err("shader translation aborted".to_owned()));
            self.slot.ready.notify_all();
        }
    }
}

enum Flight {
    Lead(FlightOwner),
    Wait(Arc<InFlight>),
}

fn enter_flight(key: [u8; 32]) -> Flight {
    let mut map = in_flight_map().lock().unwrap_or_else(|e| e.into_inner());
    if let Some(slot) = map.get(&key) {
        return Flight::Wait(Arc::clone(slot));
    }
    let slot = Arc::new(InFlight {
        done: Mutex::new(None),
        ready: Condvar::new(),
    });
    map.insert(key, Arc::clone(&slot));
    Flight::Lead(FlightOwner {
        key,
        slot,
        finished: false,
    })
}

fn wait_flight(slot: &InFlight) -> Result<Arc<HostShader>, String> {
    let mut guard = slot.done.lock().unwrap_or_else(|e| e.into_inner());
    loop {
        if let Some(res) = guard.as_ref() {
            return res.clone();
        }
        guard = slot.ready.wait(guard).unwrap_or_else(|e| e.into_inner());
    }
}

// ---------------------------------------------------------------------------
// Async E-core background disk writer
// ---------------------------------------------------------------------------

struct WriteJob {
    cache: Cache,
    key: CacheKey,
    bytes: Vec<u8>,
}

struct WriterQueue {
    jobs: VecDeque<WriteJob>,
    queued_bytes: usize,
    in_flight: usize,
    alive: bool,
}

struct AsyncWriter {
    state: Mutex<WriterQueue>,
    work_cv: Condvar,
    idle_cv: Condvar,
}

fn sync_writes_forced() -> bool {
    static SYNC: OnceLock<bool> = OnceLock::new();
    *SYNC.get_or_init(|| std::env::var_os("LARP_SHADER_CACHE_SYNC").is_some_and(|v| v == "1"))
}

fn write_atomic(cache: &Cache, key: &CacheKey, bytes: &[u8]) -> std::io::Result<()> {
    use std::io::Write;
    static TMP_SEQ: AtomicU64 = AtomicU64::new(0);
    let path = cache.path_for(key);
    let dir = path.parent().expect("hashed cache path has a parent");
    std::fs::create_dir_all(dir)?;
    let seq = TMP_SEQ.fetch_add(1, Ordering::Relaxed);
    let tmp = dir.join(format!(".tmp-{}-{seq}", std::process::id()));
    let mut file = std::fs::OpenOptions::new()
        .write(true)
        .create_new(true)
        .open(&tmp)?;
    let written = file.write_all(bytes);
    drop(file);
    let published = written.and_then(|()| std::fs::rename(&tmp, &path));
    if published.is_err() {
        let _ = std::fs::remove_file(&tmp);
    }
    published
}

struct PartsConverter {
    id: &'static str,
    version: u32,
}

impl larp_pipeline::Converter for PartsConverter {
    fn id(&self) -> &'static str {
        self.id
    }

    fn version(&self) -> u32 {
        self.version
    }

    fn convert(&self, _input: &[u8]) -> anyhow::Result<Vec<u8>> {
        unreachable!("key-only converter")
    }
}

fn make_key(id: &'static str, version: u32, parts: &[&[u8]]) -> (CacheKey, [u8; 32]) {
    let total: usize = parts.iter().map(|p| p.len()).sum();
    let mut joined = Vec::with_capacity(total);
    let mut h = blake3::Hasher::new();
    h.update(id.as_bytes());
    h.update(&[0]);
    h.update(&version.to_le_bytes());
    for part in parts {
        joined.extend_from_slice(part);
        h.update(part);
    }
    let key = CacheKey::new(&PartsConverter { id, version }, &joined);
    (key, *h.finalize().as_bytes())
}

fn async_writer() -> Option<&'static Arc<AsyncWriter>> {
    static WRITER: OnceLock<Option<Arc<AsyncWriter>>> = OnceLock::new();
    WRITER
        .get_or_init(|| {
            let writer = Arc::new(AsyncWriter {
                state: Mutex::new(WriterQueue {
                    jobs: VecDeque::new(),
                    queued_bytes: 0,
                    in_flight: 0,
                    alive: true,
                }),
                work_cv: Condvar::new(),
                idle_cv: Condvar::new(),
            });
            let bg = Arc::clone(&writer);
            match std::thread::Builder::new()
                .name("larp-shader-writer".into())
                .spawn(move || {
                    larp_core::cpu::pin_background_thread("shader-cache");
                    loop {
                        let job = {
                            let mut q = bg.state.lock().unwrap_or_else(|e| e.into_inner());
                            while q.jobs.is_empty() && q.alive {
                                q = bg.work_cv.wait(q).unwrap_or_else(|e| e.into_inner());
                            }
                            let Some(job) = q.jobs.pop_front() else {
                                break;
                            };
                            q.queued_bytes = q.queued_bytes.saturating_sub(job.bytes.len());
                            q.in_flight += 1;
                            job
                        };
                        if let Err(error) = write_atomic(&job.cache, &job.key, &job.bytes) {
                            DISK_WRITE_ERRORS.fetch_add(1, Ordering::Relaxed);
                            tracing::debug!(
                                key = %job.key.to_hex(),
                                %error,
                                "shader cache: async disk write failed"
                            );
                        }
                        let mut q = bg.state.lock().unwrap_or_else(|e| e.into_inner());
                        q.in_flight = q.in_flight.saturating_sub(1);
                        if q.jobs.is_empty() && q.in_flight == 0 {
                            bg.idle_cv.notify_all();
                        }
                    }
                }) {
                Ok(_) => Some(writer),
                Err(error) => {
                    tracing::warn!(%error, "shader cache: async writer spawn failed, falling back to sync writes");
                    None
                }
            }
        })
        .as_ref()
}

fn persist_entry(cache: &Cache, key: CacheKey, bytes: Vec<u8>, allow_async: bool) {
    if allow_async
        && !sync_writes_forced()
        && let Some(writer) = async_writer()
    {
        let mut q = writer.state.lock().unwrap_or_else(|e| e.into_inner());
        if q.alive
            && q.jobs.len() < MAX_ASYNC_JOBS
            && q.queued_bytes.saturating_add(bytes.len()) <= MAX_ASYNC_BYTES
        {
            q.queued_bytes = q.queued_bytes.saturating_add(bytes.len());
            q.jobs.push_back(WriteJob {
                cache: cache.clone(),
                key,
                bytes,
            });
            drop(q);
            writer.work_cv.notify_one();
            return;
        }
    }
    if let Err(error) = write_atomic(cache, &key, &bytes) {
        DISK_WRITE_ERRORS.fetch_add(1, Ordering::Relaxed);
        tracing::debug!(
            key = %key.to_hex(),
            %error,
            "shader cache: disk write failed"
        );
    }
}

fn flush_async_writes() {
    let Some(writer) = async_writer() else {
        return;
    };
    let mut q = writer.state.lock().unwrap_or_else(|e| e.into_inner());
    while !q.jobs.is_empty() || q.in_flight > 0 {
        q = writer.idle_cv.wait(q).unwrap_or_else(|e| e.into_inner());
    }
}

// ---------------------------------------------------------------------------
// SHPK v1 single-file mmap packfile (`shaders.pak`)
// ---------------------------------------------------------------------------

struct PackView<'a> {
    bytes: &'a [u8],
    toc: &'a [u8],
    entry_count: usize,
}

impl<'a> PackView<'a> {
    fn parse(bytes: &'a [u8]) -> anyhow::Result<Self> {
        ensure!(bytes.len() >= SHPK_HEADER_LEN, "shader pack shorter than 32-byte header");
        ensure!(&bytes[0..4] == SHPK_MAGIC, "invalid shader pack magic");
        let version = u32::from_le_bytes(bytes[4..8].try_into().unwrap());
        ensure!(version == SHPK_VERSION, "unsupported shader pack version {version}");
        let entry_count = u32::from_le_bytes(bytes[8..12].try_into().unwrap()) as usize;
        let flags = u32::from_le_bytes(bytes[12..16].try_into().unwrap());
        ensure!(flags == 0, "unsupported shader pack flags {flags:#x}");
        let toc_offset_u64 = u64::from_le_bytes(bytes[16..24].try_into().unwrap());
        let toc_offset =
            usize::try_from(toc_offset_u64).context("shader pack toc_offset overflow")?;
        ensure!(toc_offset >= SHPK_HEADER_LEN, "shader pack toc_offset overlaps header");
        let toc_bytes = entry_count
            .checked_mul(SHPK_TOC_STRIDE)
            .context("shader pack TOC size overflow")?;
        let toc_end = toc_offset
            .checked_add(toc_bytes)
            .context("shader pack TOC end overflow")?;
        ensure!(toc_end <= bytes.len(), "shader pack TOC truncated");
        let toc = &bytes[toc_offset..toc_end];

        let expected_hash8: [u8; 8] = bytes[24..32].try_into().unwrap();
        let actual_hash = blake3::hash(toc);
        ensure!(
            actual_hash.as_bytes()[..8] == expected_hash8,
            "shader pack TOC checksum mismatch"
        );

        let mut prev_key: Option<&[u8; 32]> = None;
        for rec in toc.chunks_exact(SHPK_TOC_STRIDE) {
            let key: &[u8; 32] = rec[0..32].try_into().unwrap();
            if let Some(prev) = prev_key {
                ensure!(key > prev, "shader pack TOC keys are not strictly ascending");
            }
            prev_key = Some(key);
            let offset_u64 = u64::from_le_bytes(rec[32..40].try_into().unwrap());
            let len_u32 = u32::from_le_bytes(rec[40..44].try_into().unwrap());
            let offset =
                usize::try_from(offset_u64).context("shader pack entry offset overflow")?;
            let len = len_u32 as usize;
            ensure!(offset >= toc_end, "shader pack entry overlaps TOC");
            let end = offset
                .checked_add(len)
                .context("shader pack entry end overflow")?;
            ensure!(end <= bytes.len(), "shader pack entry past EOF");
        }

        Ok(Self {
            bytes,
            toc,
            entry_count,
        })
    }

    fn iter(&self) -> impl Iterator<Item = ([u8; 32], &'a [u8])> + '_ {
        self.toc.chunks_exact(SHPK_TOC_STRIDE).map(|rec| {
            let key: [u8; 32] = rec[0..32].try_into().unwrap();
            let offset = u64::from_le_bytes(rec[32..40].try_into().unwrap()) as usize;
            let len = u32::from_le_bytes(rec[40..44].try_into().unwrap()) as usize;
            (key, &self.bytes[offset..offset + len])
        })
    }
}

struct MappedPack {
    #[cfg(windows)]
    _file: File,
    #[cfg(windows)]
    at: windows_sys::Win32::System::Memory::MEMORY_MAPPED_VIEW_ADDRESS,
    #[cfg(windows)]
    len: usize,
    #[cfg(not(windows))]
    data: Vec<u8>,
    toc_offset: usize,
    entry_count: usize,
}

#[cfg(windows)]
// SAFETY: read-only memory-mapped view stays valid for the lifetime of `MappedPack`.
unsafe impl Send for MappedPack {}
#[cfg(windows)]
// SAFETY: read-only memory-mapped view is shared immutably across worker threads.
unsafe impl Sync for MappedPack {}

#[cfg(windows)]
impl Drop for MappedPack {
    fn drop(&mut self) {
        // SAFETY: view was created by `MapViewOfFile` in `MappedPack::open`.
        unsafe { windows_sys::Win32::System::Memory::UnmapViewOfFile(self.at) };
    }
}

impl MappedPack {
    fn open(path: &Path) -> Option<Self> {
        #[cfg(windows)]
        let mapped = {
            use std::os::windows::io::AsRawHandle;
            use windows_sys::Win32::Foundation::CloseHandle;
            use windows_sys::Win32::System::Memory::{
                CreateFileMappingW, FILE_MAP_READ, MapViewOfFile, PAGE_READONLY, UnmapViewOfFile,
            };
            let file = File::open(path).ok()?;
            let len = usize::try_from(file.metadata().ok()?.len()).ok()?;
            if len < SHPK_HEADER_LEN {
                return None;
            }
            // SAFETY: file handle stays open in `_file`; mapping handle is closed after `MapViewOfFile`.
            let at = unsafe {
                let mapping = CreateFileMappingW(
                    file.as_raw_handle(),
                    std::ptr::null(),
                    PAGE_READONLY,
                    0,
                    0,
                    std::ptr::null(),
                );
                if mapping.is_null() {
                    return None;
                }
                let at = MapViewOfFile(mapping, FILE_MAP_READ, 0, 0, 0);
                CloseHandle(mapping);
                at
            };
            if at.Value.is_null() {
                return None;
            }
            // SAFETY: `at.Value` maps `len` readable bytes from `MapViewOfFile`.
            let bytes = unsafe { std::slice::from_raw_parts(at.Value.cast::<u8>(), len) };
            let view = match PackView::parse(bytes) {
                Ok(v) => v,
                Err(error) => {
                    tracing::warn!(path = %path.display(), %error, "ignoring invalid shader packfile");
                    // SAFETY: releasing view mapped above before returning `None`.
                    unsafe { UnmapViewOfFile(at) };
                    return None;
                }
            };
            let toc_offset = u64::from_le_bytes(bytes[16..24].try_into().ok()?) as usize;
            let entry_count = view.entry_count;
            MappedPack {
                _file: file,
                at,
                len,
                toc_offset,
                entry_count,
            }
        };
        #[cfg(not(windows))]
        let mapped = {
            let data = std::fs::read(path).ok()?;
            if data.len() < SHPK_HEADER_LEN {
                return None;
            }
            let view = PackView::parse(&data).ok()?;
            let toc_offset = u64::from_le_bytes(data[16..24].try_into().ok()?) as usize;
            let entry_count = view.entry_count;
            MappedPack {
                data,
                toc_offset,
                entry_count,
            }
        };
        tracing::info!(
            path = %path.display(),
            entries = mapped.entry_count,
            file_bytes = mapped.bytes().len(),
            "mapped shader packfile"
        );
        Some(mapped)
    }

    #[inline]
    fn bytes(&self) -> &[u8] {
        #[cfg(windows)]
        // SAFETY: read-only mapping of `self.len` bytes alive for `&self`.
        unsafe {
            std::slice::from_raw_parts(self.at.Value.cast::<u8>(), self.len)
        }
        #[cfg(not(windows))]
        {
            &self.data
        }
    }

    /// O(log N) binary search over the pre-validated sorted TOC with zero allocations.
    fn get(&self, key: &[u8; 32]) -> Option<&[u8]> {
        let bytes = self.bytes();
        let toc_end = self.toc_offset.checked_add(self.entry_count * SHPK_TOC_STRIDE)?;
        let toc = bytes.get(self.toc_offset..toc_end)?;
        let mut lo = 0usize;
        let mut hi = self.entry_count;
        while lo < hi {
            let mid = lo + (hi - lo) / 2;
            let rec = &toc[mid * SHPK_TOC_STRIDE..(mid + 1) * SHPK_TOC_STRIDE];
            match rec[0..32].cmp(key.as_slice()) {
                CmpOrdering::Less => lo = mid + 1,
                CmpOrdering::Greater => hi = mid,
                CmpOrdering::Equal => {
                    let offset = u64::from_le_bytes(rec[32..40].try_into().ok()?) as usize;
                    let len = u32::from_le_bytes(rec[40..44].try_into().ok()?) as usize;
                    return bytes.get(offset..offset + len);
                }
            }
        }
        None
    }
}

fn pack_enabled() -> bool {
    static ON: OnceLock<bool> = OnceLock::new();
    *ON.get_or_init(|| std::env::var_os("LARP_SHADER_PACK").is_none_or(|v| v != "0"))
}

fn global_pack() -> Option<&'static MappedPack> {
    if !pack_enabled() {
        return None;
    }
    PACK.get().and_then(|opt| opt.as_ref())
}

fn open_pack_path(dir: &Path) -> Option<PathBuf> {
    let pack = dir.join(PACK_FILE);
    let next = dir.join(PACK_NEXT_FILE);
    if next.is_file() {
        let _ = std::fs::rename(&next, &pack);
    }
    let meta = std::fs::metadata(&pack).ok()?;
    (meta.is_file() && meta.len() > 0).then_some(pack)
}

fn write_pack(path: &Path, map: &BTreeMap<[u8; 32], Vec<u8>>) -> anyhow::Result<(u64, PathBuf)> {
    larp_core::ensure_outside_repo(path)?;
    let entry_count = u32::try_from(map.len()).context("too many entries for SHPK packfile")?;
    let toc_offset = SHPK_HEADER_LEN as u64;
    let toc_len = usize::try_from(u64::from(entry_count) * SHPK_TOC_STRIDE as u64)
        .context("TOC size overflow")?;
    let data_start = (toc_offset + toc_len as u64).next_multiple_of(8);

    let mut toc = Vec::with_capacity(toc_len);
    let mut cursor = data_start;
    for (key, payload) in map {
        let len = u32::try_from(payload.len()).context("shader pack entry exceeds 4 GiB")?;
        cursor = cursor.next_multiple_of(8);
        toc.extend_from_slice(key);
        toc.extend_from_slice(&cursor.to_le_bytes());
        toc.extend_from_slice(&len.to_le_bytes());
        cursor = cursor
            .checked_add(u64::from(len))
            .context("shader pack total size overflow")?;
    }
    let file_bytes = cursor;
    let toc_hash = blake3::hash(&toc);

    let parent = path
        .parent()
        .filter(|p| !p.as_os_str().is_empty())
        .unwrap_or_else(|| Path::new("."));
    std::fs::create_dir_all(parent).with_context(|| format!("creating {}", parent.display()))?;
    let file_name = path
        .file_name()
        .and_then(|n| n.to_str())
        .unwrap_or(PACK_FILE);
    let tmp = parent.join(format!("{file_name}.tmp.{}", std::process::id()));

    let write_res = (|| -> anyhow::Result<()> {
        let file = File::create(&tmp).with_context(|| format!("creating {}", tmp.display()))?;
        let mut w = BufWriter::with_capacity(4 << 20, file);
        w.write_all(SHPK_MAGIC)?;
        w.write_all(&SHPK_VERSION.to_le_bytes())?;
        w.write_all(&entry_count.to_le_bytes())?;
        w.write_all(&0u32.to_le_bytes())?;
        w.write_all(&toc_offset.to_le_bytes())?;
        w.write_all(&toc_hash.as_bytes()[..8])?;
        w.write_all(&toc)?;

        const ZEROS: [u8; 8] = [0u8; 8];
        let mut written = toc_offset + toc_len as u64;
        for payload in map.values() {
            let aligned = written.next_multiple_of(8);
            if aligned > written {
                w.write_all(&ZEROS[..(aligned - written) as usize])?;
                written = aligned;
            }
            w.write_all(payload)?;
            written += payload.len() as u64;
        }
        w.flush()?;
        Ok(())
    })();

    if let Err(err) = write_res {
        let _ = std::fs::remove_file(&tmp);
        return Err(err);
    }

    if let Err(rename_err) = std::fs::rename(&tmp, path) {
        let next = path.with_file_name(PACK_NEXT_FILE);
        if std::fs::rename(&tmp, &next).is_err() {
            let _ = std::fs::remove_file(&tmp);
            bail!(
                "publishing shader pack to {} (and fallback {}): {rename_err}",
                path.display(),
                next.display()
            );
        }
        return Ok((file_bytes, next));
    }
    Ok((file_bytes, path.to_path_buf()))
}

fn parse_hex_key(bucket: &str, name: &str) -> Option<[u8; 32]> {
    if bucket.len() != 2 || name.len() != 62 {
        return None;
    }
    let hex_val = |b: u8| -> Option<u8> {
        match b {
            b'0'..=b'9' => Some(b - b'0'),
            b'a'..=b'f' => Some(b - b'a' + 10),
            b'A'..=b'F' => Some(b - b'A' + 10),
            _ => None,
        }
    };
    let mut out = [0u8; 32];
    let bb = bucket.as_bytes();
    out[0] = (hex_val(bb[0])? << 4) | hex_val(bb[1])?;
    let nb = name.as_bytes();
    for (dst, pair) in out[1..].iter_mut().zip(nb.chunks_exact(2)) {
        *dst = (hex_val(pair[0])? << 4) | hex_val(pair[1])?;
    }
    Some(out)
}

fn keep_loose_shader_files() -> bool {
    std::env::var("LARP_KEEP_LOOSE_CACHE")
        .ok()
        .is_some_and(|v| matches!(v.trim().to_ascii_lowercase().as_str(), "1" | "true" | "yes" | "on"))
}

fn remove_shader_files_parallel(paths: &[PathBuf]) {
    if paths.is_empty() {
        return;
    }
    let workers = std::thread::available_parallelism()
        .map(|n| n.get())
        .unwrap_or(4)
        .clamp(2, 8)
        .min(paths.len());
    if workers <= 1 || paths.len() < 32 {
        for p in paths {
            let _ = std::fs::remove_file(p);
        }
        return;
    }
    let chunk = paths.len().div_ceil(workers);
    std::thread::scope(|s| {
        for slice in paths.chunks(chunk) {
            s.spawn(move || {
                for p in slice {
                    let _ = std::fs::remove_file(p);
                }
            });
        }
    });
}

/// Packs loose `00..ff` shader cache files (and any existing `shaders.pak`
/// entries) under `dir` into a single sorted-TOC `shaders.pak` (`SHPK` v1)
/// archive, skipping already-packed entries, reading/decoding new files in
/// parallel, and removing loose copies once atomically committed (unless
/// `LARP_KEEP_LOOSE_CACHE=1`).
pub fn pack_cache_dir(dir: &Path) -> anyhow::Result<String> {
    flush_async_writes();
    larp_core::ensure_outside_repo(dir)?;
    if !dir.exists() {
        return Ok(format!("0 entries ({} does not exist yet)", dir.display()));
    }

    let pack_path = dir.join(PACK_FILE);
    let pack_next_path = dir.join(PACK_NEXT_FILE);
    let had_existing_pack = pack_path.is_file() && !pack_next_path.is_file();
    let existing_pack_bytes = std::fs::metadata(&pack_path).map(|m| m.len()).unwrap_or(0);

    let mut entries: BTreeMap<[u8; 32], Vec<u8>> = BTreeMap::new();
    // Preserve any existing valid entries from `shaders.pak` and `shaders.pak.next`.
    for existing in [&pack_path, &pack_next_path] {
        if existing.is_file()
            && let Ok(raw) = std::fs::read(existing)
            && let Ok(view) = PackView::parse(&raw)
        {
            for (k, payload) in view.iter() {
                entries.insert(k, payload.to_vec());
            }
        }
    }

    let mut already_packed_paths: Vec<PathBuf> = Vec::new();
    let mut new_files: Vec<([u8; 32], PathBuf)> = Vec::new();

    for bucket_ent in std::fs::read_dir(dir).with_context(|| format!("reading {}", dir.display()))?
    {
        let Ok(bucket_ent) = bucket_ent else { continue };
        let Ok(ft) = bucket_ent.file_type() else { continue };
        if !ft.is_dir() {
            continue;
        }
        let bucket_os = bucket_ent.file_name();
        let Some(bucket_str) = bucket_os.to_str() else {
            continue;
        };
        if bucket_str.len() != 2 || !bucket_str.bytes().all(|b| b.is_ascii_hexdigit()) {
            continue;
        }
        let Ok(files) = std::fs::read_dir(bucket_ent.path()) else {
            continue;
        };
        for file_ent in files {
            let Ok(file_ent) = file_ent else { continue };
            let Ok(fft) = file_ent.file_type() else { continue };
            if !fft.is_file() {
                continue;
            }
            let name_os = file_ent.file_name();
            let Some(name_str) = name_os.to_str() else {
                continue;
            };
            let Some(key) = parse_hex_key(bucket_str, name_str) else {
                continue;
            };
            if entries.contains_key(&key) {
                already_packed_paths.push(file_ent.path());
            } else {
                new_files.push((key, file_ent.path()));
            }
        }
    }

    let keep_loose = keep_loose_shader_files();

    // Fast-path: no newly compiled loose shaders -> skip rewriting `shaders.pak` completely!
    if new_files.is_empty() && had_existing_pack && !entries.is_empty() {
        if !keep_loose && !already_packed_paths.is_empty() {
            remove_shader_files_parallel(&already_packed_paths);
        }
        let mib = existing_pack_bytes as f64 / (1024.0 * 1024.0);
        return Ok(format!(
            "packed {} entries (0 new, up to date, {mib:.1} MiB) -> {}",
            entries.len(),
            pack_path.display()
        ));
    }

    // Parallel read & decode validation for all new loose shader files.
    let workers = std::thread::available_parallelism()
        .map(|n| n.get())
        .unwrap_or(4)
        .clamp(4, 12);
    let mut loose_added = 0usize;
    let mut skipped_corrupt = 0usize;
    let mut newly_packed_paths: Vec<PathBuf> = Vec::with_capacity(new_files.len());

    let decoded_batches: Vec<Option<([u8; 32], Vec<u8>, PathBuf)>> = if new_files.len() < 16 {
        new_files
            .into_iter()
            .map(|(key, path)| {
                let bytes = std::fs::read(&path).ok()?;
                decode(&bytes)?;
                Some((key, bytes, path))
            })
            .collect()
    } else {
        let chunk_len = new_files.len().div_ceil(workers);
        std::thread::scope(|s| {
            let mut handles = Vec::new();
            for chunk in new_files.chunks(chunk_len) {
                handles.push(s.spawn(move || {
                    chunk
                        .iter()
                        .map(|(key, path)| {
                            let bytes = std::fs::read(path).ok()?;
                            decode(&bytes)?;
                            Some((*key, bytes, path.clone()))
                        })
                        .collect::<Vec<_>>()
                }));
            }
            let mut merged = Vec::with_capacity(new_files.len());
            for h in handles {
                if let Ok(part) = h.join() {
                    merged.extend(part);
                }
            }
            merged
        })
    };

    for item in decoded_batches {
        if let Some((key, bytes, path)) = item {
            entries.insert(key, bytes);
            newly_packed_paths.push(path);
            loose_added += 1;
        } else {
            skipped_corrupt += 1;
        }
    }

    let (file_bytes, published) = write_pack(&pack_path, &entries)?;
    if !keep_loose && published == pack_path {
        remove_shader_files_parallel(&newly_packed_paths);
        remove_shader_files_parallel(&already_packed_paths);
    }

    let mib = file_bytes as f64 / (1024.0 * 1024.0);
    if skipped_corrupt > 0 {
        Ok(format!(
            "packed {} entries ({loose_added} loose, {skipped_corrupt} corrupt skipped, {mib:.1} MiB) -> {}",
            entries.len(),
            published.display()
        ))
    } else {
        Ok(format!(
            "packed {} entries ({loose_added} loose, {mib:.1} MiB) -> {}",
            entries.len(),
            published.display()
        ))
    }
}

// ---------------------------------------------------------------------------
// Public entry points
// ---------------------------------------------------------------------------

/// Keeps translated shaders in `dir` from now on.
pub fn use_shader_cache(dir: PathBuf) {
    if pack_enabled()
        && let Some(pak_path) = open_pack_path(&dir)
    {
        let _ = PACK.get_or_init(|| MappedPack::open(&pak_path));
    }
    match Cache::open(dir) {
        Ok(cache) => {
            let _ = CACHE.set(cache);
        }
        Err(e) => tracing::warn!(
            error = %e,
            "shader cache: cannot be opened, every shader is translated afresh"
        ),
    }
}

/// Shaders found in the cache and translated since the start.
pub(crate) fn counts() -> (u64, u64) {
    (HITS.load(Ordering::Relaxed), MISSES.load(Ordering::Relaxed))
}

/// What identifies this translator: the BLAKE3 of its sources
/// (`larp_shader::sources`: the rules by hash are not among them, each
/// program's key takes its own, [`cached`]), of this file (the entries' encoding),
/// and of the translation settings it runs with (the loop limit,
/// the view heap's null slot and the end of the title's slots there, the clean-up
/// passes, and every `LARP_` switch a translation reads, `larp_shader::SWITCHES`).
fn build() -> &'static [u8; 32] {
    static BUILD: OnceLock<[u8; 32]> = OnceLock::new();
    BUILD.get_or_init(|| {
        let limit = larp_shader::emit::loop_limit();
        if limit != larp_shader::emit::DEFAULT_LOOP_LIMIT {
            tracing::info!(
                limit,
                "LARP_SHADER_LOOP_LIMIT: translated loops stop sooner"
            );
        }
        let mut hash = blake3::Hasher::new();
        for source in larp_shader::sources()
            .iter()
            .copied()
            .chain([include_str!("shader_cache.rs")])
        {
            hash.update(&(source.len() as u64).to_le_bytes());
            hash.update(source.as_bytes());
        }
        hash.update(&limit.to_le_bytes());
        crate::descriptor::host::probe_view_limit();
        hash.update(&larp_shader::emit::view_heap_limit().to_le_bytes());
        hash.update(&larp_shader::emit::view_title_limit().to_le_bytes());
        hash.update(&[
            u8::from(larp_shader::emit::host_uses_wave32()),
            u8::from(larp_shader::emit::host_native16()),
            larp_shader::emit::mesh_ls32() as u8,
            u8::from(larp_shader::emit::w32_barrier_opt()),
        ]);
        // And whether the host is NVIDIA's, whose graphics stages read user
        // data at rows the driver cannot know (`larp_shader::emit::USER_ZERO`).
        hash.update(&[u8::from(larp_shader::emit::host_nvidia())]);
        hash.update(&larp_shader::emit::host_float_bits().to_le_bytes());
        for name in larp_shader::SWITCHES {
            hash.update(name.as_bytes());
            hash.update(b"=");
            if let Some(value) = std::env::var_os(name) {
                hash.update(value.as_encoded_bytes());
            }
            hash.update(&[0]);
        }
        hash.update(&larp_shader::emit::shader_opt().to_le_bytes());
        *hash.finalize().as_bytes()
    })
}

/// The translation of a console shader container, from the cache when
/// there is one.
pub(crate) fn host_shader(container: &[u8]) -> Result<HostShader, String> {
    let translate = |c: &[u8]| larp_shader::emit::translate(c).map_err(|e| e.to_string());
    translation(container, "shader.dxil", translate)
}

/// The quad mask variant of a pixel program's translation
/// (`larp_shader::emit::translate_quad_masked`), from the cache when there
/// is one: an entry of its own, beside the program's translation.
pub(crate) fn host_shader_quad_masked(container: &[u8]) -> Result<HostShader, String> {
    let translate =
        |c: &[u8]| larp_shader::emit::translate_quad_masked(c).map_err(|e| e.to_string());
    translation(container, "shader-quad-mask.dxil", translate)
}

fn cache_key_for(
    id: &'static str,
    build: &[u8; 32],
    wave32: bool,
    diagnostics: bool,
    rules: &[u8; 32],
    container: &[u8],
) -> (CacheKey, [u8; 32]) {
    let wave_b = [u8::from(wave32)];
    let diag_b = [u8::from(diagnostics)];
    make_key(
        id,
        SHADER_CACHE_VERSION,
        &[build, &wave_b, &diag_b, rules, container],
    )
}

fn lookup_pack(pack: Option<&MappedPack>, key: &[u8; 32]) -> Option<HostShader> {
    let bytes = pack?.get(key)?;
    let shader = decode(bytes)?;
    PACK_HITS.fetch_add(1, Ordering::Relaxed);
    HITS.fetch_add(1, Ordering::Relaxed);
    Some(shader)
}

fn lookup_loose(cache: &Cache, key: &CacheKey) -> Option<HostShader> {
    let _zone = larp_tracy::zone!("shader cache: read");
    let path = cache.path_for(key);
    let bytes = std::fs::read(&path).ok()?;
    if let Some(shader) = decode(&bytes) {
        HITS.fetch_add(1, Ordering::Relaxed);
        tracing::trace!(path = %path.display(), "shader cache: from the cache");
        Some(shader)
    } else {
        tracing::debug!(
            path = %path.display(),
            "shader cache: entry unreadable, translated again"
        );
        let _ = std::fs::remove_file(&path);
        None
    }
}

fn translation(
    container: &[u8],
    id: &'static str,
    translate: impl Fn(&[u8]) -> Result<HostShader, String> + Send + Sync,
) -> Result<HostShader, String> {
    let (key, raw_key) = cache_key_for(
        id,
        build(),
        larp_shader::emit::host_uses_wave32(),
        larp_shader::emit::differs_by_diagnostics(container),
        &larp_shader::emit::rules_for(container),
        container,
    );
    lookup_with_tiers(CACHE.get(), global_pack(), key, raw_key, container, translate, true, true)
        .map(Arc::unwrap_or_clone)
}

fn lookup_with_tiers(
    cache: Option<&Cache>,
    pack: Option<&MappedPack>,
    key: CacheKey,
    raw_key: [u8; 32],
    container: &[u8],
    translate: impl Fn(&[u8]) -> Result<HostShader, String> + Send + Sync,
    use_ram: bool,
    allow_async_write: bool,
) -> Result<Arc<HostShader>, String> {
    if use_ram && let Some(hit) = ram_get(&raw_key) {
        HITS.fetch_add(1, Ordering::Relaxed);
        return Ok(hit);
    }

    let owner = match enter_flight(raw_key) {
        Flight::Wait(slot) => {
            let shader = wait_flight(&slot)?;
            HITS.fetch_add(1, Ordering::Relaxed);
            return Ok(shader);
        }
        Flight::Lead(owner) => owner,
    };

    // Re-check RAM after acquiring flight leadership in case another thread
    // just completed the translation.
    if use_ram && let Some(hit) = ram_get(&raw_key) {
        HITS.fetch_add(1, Ordering::Relaxed);
        return owner.finish(Ok(hit));
    }

    if let Some(hit) = lookup_pack(pack, &raw_key)
        .or_else(|| cache.and_then(|c| lookup_loose(c, &key)))
    {
        let shader = Arc::new(hit);
        if use_ram {
            ram_insert(raw_key, Arc::clone(&shader));
        }
        return owner.finish(Ok(shader));
    }

    let produced = translate(container).map(|shader| {
        MISSES.fetch_add(1, Ordering::Relaxed);
        if let Some(cache) = cache {
            let encoded = {
                let _zone = larp_tracy::zone!("shader cache: encode");
                encode(&shader)
            };
            persist_entry(cache, key, encoded, allow_async_write);
        }
        let arc = Arc::new(shader);
        if use_ram {
            ram_insert(raw_key, Arc::clone(&arc));
        }
        arc
    });
    owner.finish(produced)
}

#[cfg(test)]
fn cached(
    cache: &Cache,
    id: &'static str,
    build: &[u8; 32],
    wave32: bool,
    diagnostics: bool,
    rules: &[u8; 32],
    container: &[u8],
    translate: impl Fn(&[u8]) -> Result<HostShader, String> + Send + Sync,
) -> Result<HostShader, String> {
    let (key, raw_key) = cache_key_for(id, build, wave32, diagnostics, rules, container);
    lookup_with_tiers(Some(cache), None, key, raw_key, container, translate, false, false)
        .map(Arc::unwrap_or_clone)
}

// ---------------------------------------------------------------------------
// VSH1 binary codec
// ---------------------------------------------------------------------------

const MAGIC: &[u8; 4] = b"VSH1";
const STAGES: [HwStage; 8] = [
    HwStage::Ls,
    HwStage::Hs,
    HwStage::Es,
    HwStage::Gs,
    HwStage::Vs,
    HwStage::Ps,
    HwStage::Ms,
    HwStage::Cs,
];

fn root_code(r: RootType) -> u32 {
    match r {
        RootType::Constants => 0,
        RootType::Descriptor => 1,
        RootType::Table => 2,
        RootType::ImmediateSampler => 3,
        RootType::ResourceHeap => 4,
        RootType::SamplerHeap => 5,
        RootType::Other(x) => 6 + x,
    }
}

fn root_type(code: u32) -> RootType {
    match code {
        0 => RootType::Constants,
        1 => RootType::Descriptor,
        2 => RootType::Table,
        3 => RootType::ImmediateSampler,
        4 => RootType::ResourceHeap,
        5 => RootType::SamplerHeap,
        x => RootType::Other(x - 6),
    }
}

/// Exact serialized size of a `VSH1` shader cache entry (single allocation).
fn encoded_len(s: &HostShader) -> usize {
    64 + s.dxil.len()
        + 16 * s.user_data.len()
        + 16 * s.samplers.len()
        + 40 * s.static_samplers.len()
        + s.root_cbvs.len()
        + s.root_srvs.len()
        + s.root_uavs.len()
        + 20 * s.root_indexed_views.len()
        + 8 * s.half_views.len()
        + 16 * s.constant_reads.len()
        + 8 * s.slot_views.len()
}

/// Little-endian words and length-prefixed lists.
fn encode(s: &HostShader) -> Vec<u8> {
    let mut out = Vec::with_capacity(encoded_len(s));
    out.extend_from_slice(MAGIC);
    let word = |out: &mut Vec<u8>, v: u32| out.extend(v.to_le_bytes());
    let stage = STAGES.iter().position(|&x| x == s.stage).unwrap_or(0) as u32;
    word(&mut out, stage);
    word(&mut out, s.dxil.len() as u32);
    out.extend(&s.dxil);
    word(&mut out, s.user_data.len() as u32);
    for u in &s.user_data {
        for v in [u.index, u32::from(u.slot), root_code(u.root), u.dword] {
            word(&mut out, v);
        }
    }
    word(&mut out, s.samplers.len() as u32);
    for sampler in &s.samplers {
        for &v in sampler {
            word(&mut out, v);
        }
    }
    word(&mut out, s.static_samplers.len() as u32);
    for t in &s.static_samplers {
        let [u, v, w] = t.address;
        let words = [
            t.filter,
            u,
            v,
            w,
            t.mip_lod_bias.to_bits(),
            t.max_anisotropy,
            t.comparison,
            t.border,
            t.min_lod.to_bits(),
            t.max_lod.to_bits(),
        ];
        for v in words {
            word(&mut out, v);
        }
    }
    for slots in [&s.root_cbvs, &s.root_srvs, &s.root_uavs] {
        word(&mut out, slots.len() as u32);
        out.extend(slots);
    }
    word(&mut out, s.root_indexed_views.len() as u32);
    for view in &s.root_indexed_views {
        for value in [
            u32::from(view.table_slot),
            u32::from(view.constant_slot),
            view.constant_dword,
            view.byte_offset,
            u32::from(view.shift),
        ] {
            word(&mut out, value);
        }
    }
    word(&mut out, s.half_views.len() as u32);
    for &(slot, dword) in &s.half_views {
        word(&mut out, u32::from(slot));
        word(&mut out, dword);
    }
    word(&mut out, s.half_accesses);
    for n in s.lds_meetings {
        word(&mut out, n);
    }
    word(&mut out, s.constant_reads.len() as u32);
    for &(slot, dword, end, computed) in &s.constant_reads {
        for value in [u32::from(slot), dword, end, computed] {
            word(&mut out, value);
        }
    }
    word(&mut out, s.slot_views.len() as u32);
    for &(slot, entry) in &s.slot_views {
        word(&mut out, u32::from(slot));
        word(&mut out, entry);
    }
    out
}

fn decode(bytes: &[u8]) -> Option<HostShader> {
    struct Reader<'a>(&'a [u8]);
    impl<'a> Reader<'a> {
        fn take(&mut self, n: usize) -> Option<&'a [u8]> {
            let (head, rest) = self.0.split_at_checked(n)?;
            self.0 = rest;
            Some(head)
        }
        fn word(&mut self) -> Option<u32> {
            Some(u32::from_le_bytes(self.take(4)?.try_into().ok()?))
        }
        fn list(&mut self) -> Option<Vec<u8>> {
            let n = self.word()? as usize;
            Some(self.take(n)?.to_vec())
        }
    }
    let mut r = Reader(bytes);
    if r.take(4)? != MAGIC {
        return None;
    }
    let stage = *STAGES.get(r.word()? as usize)?;
    let dxil = r.list()?;
    let n = r.word()? as usize;
    let mut user_data = Vec::with_capacity(n.min(256));
    for _ in 0..n {
        user_data.push(UserData {
            index: r.word()?,
            slot: u8::try_from(r.word()?).ok()?,
            root: root_type(r.word()?),
            dword: r.word()?,
        });
    }
    let n = r.word()? as usize;
    let mut samplers = Vec::with_capacity(n.min(256));
    for _ in 0..n {
        samplers.push([r.word()?, r.word()?, r.word()?, r.word()?]);
    }
    let n = r.word()? as usize;
    let mut static_samplers = Vec::with_capacity(n.min(256));
    for _ in 0..n {
        static_samplers.push(StaticSampler {
            filter: r.word()?,
            address: [r.word()?, r.word()?, r.word()?],
            mip_lod_bias: f32::from_bits(r.word()?),
            max_anisotropy: r.word()?,
            comparison: r.word()?,
            border: r.word()?,
            min_lod: f32::from_bits(r.word()?),
            max_lod: f32::from_bits(r.word()?),
        });
    }
    let root_cbvs = r.list()?;
    let root_srvs = r.list()?;
    let root_uavs = r.list()?;
    let n = r.word()? as usize;
    let mut root_indexed_views = Vec::with_capacity(n.min(256));
    for _ in 0..n {
        root_indexed_views.push(RootIndexedView {
            table_slot: u8::try_from(r.word()?).ok()?,
            constant_slot: u8::try_from(r.word()?).ok()?,
            constant_dword: r.word()?,
            byte_offset: r.word()?,
            shift: u8::try_from(r.word()?).ok().filter(|&s| s < 32)?,
        });
    }
    let n = r.word()? as usize;
    let mut half_views = Vec::with_capacity(n.min(256));
    for _ in 0..n {
        half_views.push((u8::try_from(r.word()?).ok()?, r.word()?));
    }
    let half_accesses = r.word()?;
    let lds_meetings = [r.word()?, r.word()?];
    let n = r.word()? as usize;
    let mut constant_reads = Vec::with_capacity(n.min(256));
    for _ in 0..n {
        constant_reads.push((u8::try_from(r.word()?).ok()?, r.word()?, r.word()?, r.word()?));
    }
    let n = r.word()? as usize;
    let mut slot_views = Vec::with_capacity(n.min(256));
    for _ in 0..n {
        slot_views.push((u8::try_from(r.word()?).ok()?, r.word()?));
    }
    r.0.is_empty().then_some(HostShader {
        stage,
        dxil,
        user_data,
        samplers,
        static_samplers,
        root_cbvs,
        root_srvs,
        root_uavs,
        root_indexed_views,
        half_views,
        half_accesses,
        lds_meetings,
        constant_reads,
        slot_views,
    })
}

#[cfg(test)]
#[path = "../../larp-shader/tests/page_boundaries/dispatch.rs"]
mod page_boundary;

#[cfg(test)]
mod unit_tests {
    use super::*;

    fn dummy_shader(dxil_len: usize, tag: u8) -> HostShader {
        HostShader {
            stage: HwStage::Cs,
            dxil: vec![tag; dxil_len],
            user_data: Vec::new(),
            samplers: Vec::new(),
            static_samplers: Vec::new(),
            root_cbvs: Vec::new(),
            root_srvs: Vec::new(),
            root_uavs: Vec::new(),
            root_indexed_views: Vec::new(),
            half_views: Vec::new(),
            half_accesses: 0,
            lds_meetings: [0, 0],
            constant_reads: Vec::new(),
            slot_views: Vec::new(),
        }
    }

    #[test]
    fn ram_cache_evicts_lru_and_skips_oversized() {
        let s1 = Arc::new(dummy_shader(256, 1)); // ~512 B
        let s2 = Arc::new(dummy_shader(256, 2));
        let s3 = Arc::new(dummy_shader(256, 3));
        let huge = Arc::new(dummy_shader(4096, 9));
        let k1 = [1u8; 32];
        let k2 = [2u8; 32];
        let k3 = [3u8; 32];
        let kh = [9u8; 32];

        let mut lru = RamCache::new(1100);
        assert_eq!(lru.insert(k1, Arc::clone(&s1)), (0, false));
        assert_eq!(lru.insert(k2, Arc::clone(&s2)), (0, false));
        // Touch k1 so k2 becomes the LRU victim.
        assert!(lru.get(&k1).is_some());
        assert_eq!(lru.insert(k3, Arc::clone(&s3)), (1, false));
        assert!(lru.get(&k1).is_some());
        assert!(lru.get(&k2).is_none());
        assert!(lru.get(&k3).is_some());
        // Oversized entry is skipped without evicting k1 or k3.
        assert_eq!(lru.insert(kh, huge), (0, true));
        assert!(lru.get(&k1).is_some());
        assert!(lru.get(&k3).is_some());
    }

    #[test]
    fn pack_cache_dir_builds_mmap_pack_and_preserves_entries() {
        let unique = std::time::SystemTime::now()
            .duration_since(std::time::UNIX_EPOCH)
            .unwrap()
            .as_nanos();
        let dir = std::env::temp_dir().join(format!(
            "larp-shader-pack-test-{}-{unique}",
            std::process::id()
        ));
        let cache = Cache::open(&dir).unwrap();

        let (k1, rk1) = make_key("shader.dxil", SHADER_CACHE_VERSION, &[b"one"]);
        let (k2, rk2) = make_key("shader-quad-mask.dxil", SHADER_CACHE_VERSION, &[b"two"]);
        let s1 = dummy_shader(64, 0xAA);
        let s2 = dummy_shader(96, 0xBB);
        write_atomic(&cache, &k1, &encode(&s1)).unwrap();
        write_atomic(&cache, &k2, &encode(&s2)).unwrap();

        let msg = pack_cache_dir(&dir).unwrap();
        assert!(msg.contains("packed 2 entries"), "unexpected summary: {msg}");

        // Second pack with no new loose files is an instant no-op.
        let msg_noop = pack_cache_dir(&dir).unwrap();
        assert!(
            msg_noop.contains("0 new, up to date"),
            "expected no-op summary: {msg_noop}"
        );

        // Adding a 3rd loose shader merges cleanly with existing shaders.pak entries.
        let (k3, rk3) = make_key("shader-extra.dxil", SHADER_CACHE_VERSION, &[b"three"]);
        let s3 = dummy_shader(48, 0xCC);
        write_atomic(&cache, &k3, &encode(&s3)).unwrap();
        let msg3 = pack_cache_dir(&dir).unwrap();
        assert!(msg3.contains("packed 3 entries"), "unexpected merge summary: {msg3}");

        let pak_path = open_pack_path(&dir).expect("shaders.pak present");
        let mapped = MappedPack::open(&pak_path).expect("mmap shaders.pak");
        let got1 = decode(mapped.get(&rk1).expect("k1 in pack")).unwrap();
        let got2 = decode(mapped.get(&rk2).expect("k2 in pack")).unwrap();
        let got3 = decode(mapped.get(&rk3).expect("k3 in pack")).unwrap();
        assert_eq!(got1.dxil, s1.dxil);
        assert_eq!(got2.dxil, s2.dxil);
        assert_eq!(got3.dxil, s3.dxil);
        assert!(mapped.get(&[0xEE; 32]).is_none());
        drop(mapped);

        std::fs::remove_dir_all(dir).unwrap();
    }

    #[test]
    fn single_flight_deduplicates_concurrent_miss() {
        use std::sync::Barrier;

        let (key, raw_key) = make_key(
            "shader.dxil",
            SHADER_CACHE_VERSION,
            &[b"single-flight-dedup-test"],
        );
        let calls = Arc::new(AtomicU64::new(0));
        let barrier = Arc::new(Barrier::new(4));
        let mut handles = Vec::new();
        for _ in 0..4 {
            let calls = Arc::clone(&calls);
            let barrier = Arc::clone(&barrier);
            handles.push(std::thread::spawn(move || {
                barrier.wait();
                lookup_with_tiers(
                    None,
                    None,
                    key,
                    raw_key,
                    b"payload",
                    |_| {
                        calls.fetch_add(1, Ordering::SeqCst);
                        std::thread::sleep(std::time::Duration::from_millis(25));
                        Ok(dummy_shader(32, 7))
                    },
                    false,
                    false,
                )
                .unwrap()
            }));
        }
        for h in handles {
            assert_eq!(h.join().unwrap().dxil, vec![7; 32]);
        }
        assert_eq!(
            calls.load(Ordering::SeqCst),
            1,
            "concurrent misses on the same key must translate only once"
        );
    }
}

#[cfg(test)]
#[test]
#[ignore = "requires D3D12 with shader model 6.6"]
fn page_boundary_shader_cache_replays_dispatch() {
    use larp_shader::emit::{self, host::Host};

    let host = Host::new().expect("D3D12 host");
    let unique = std::time::SystemTime::now()
        .duration_since(std::time::UNIX_EPOCH)
        .unwrap()
        .as_nanos();
    let dir = std::env::temp_dir().join(format!(
        "larp-shader-boundary-{}-{unique}",
        std::process::id()
    ));
    let cache = Cache::open(&dir).expect("create empty shader cache");
    let lookup = |cache: &Cache,
                  container: &[u8],
                  translate: fn(&[u8]) -> Result<HostShader, String>| {
        let build = build();
        cached(
            cache,
            "shader.dxil",
            build,
            emit::host_uses_wave32(),
            emit::differs_by_diagnostics(container),
            &emit::rules_for(container),
            container,
            translate,
        )
        .expect("load shader translation")
    };

    let before = counts();
    page_boundary::resident_boundary_load(&host, |container| {
        lookup(&cache, container, |bytes| {
            emit::translate(bytes).map_err(|e| e.to_string())
        })
    });
    assert_eq!(
        counts(),
        (before.0, before.1 + 1),
        "cold dispatch must translate"
    );

    let cache = Cache::open(&dir).expect("reopen populated shader cache");
    page_boundary::resident_boundary_load(&host, |container| {
        lookup(&cache, container, |_| {
            panic!("disk cache did not serve the translation")
        })
    });
    assert_eq!(
        counts(),
        (before.0 + 1, before.1 + 1),
        "warm dispatch must load from disk"
    );
    std::fs::remove_dir_all(dir).expect("remove test shader cache");
}

#[cfg(test)]
#[test]
fn scoped_rules_invalidation_preserves_unaffected_cache_entries() {
    use std::sync::atomic::AtomicUsize;

    let unique = std::time::SystemTime::now()
        .duration_since(std::time::UNIX_EPOCH)
        .unwrap()
        .as_nanos();
    let dir = std::env::temp_dir().join(format!("larp-shader-scoped-{}-{unique}", std::process::id()));
    let cache = Cache::open(&dir).expect("open scoped cache");

    let stub = |tag: u8| -> HostShader {
        HostShader {
            stage: HwStage::Cs,
            dxil: vec![0x44, 0x58, 0x42, 0x43, tag],
            user_data: Vec::new(),
            samplers: Vec::new(),
            static_samplers: Vec::new(),
            root_cbvs: Vec::new(),
            root_srvs: Vec::new(),
            root_uavs: Vec::new(),
            root_indexed_views: Vec::new(),
            half_views: Vec::new(),
            half_accesses: 0,
            lds_meetings: [0, 0],
            constant_reads: Vec::new(),
            slot_views: Vec::new(),
        }
    };

    let build_digest = [0xAAu8; 32];
    let containers: [&[u8]; 4] = [
        b"bucket-rayquery",
        b"bucket-alike",
        b"bucket-own-bits",
        b"bucket-plain",
    ];
    let base_rules: [[u8; 32]; 4] = [[1u8; 32], [2u8; 32], [3u8; 32], [0u8; 32]];

    let run_pass = |rules: &[[u8; 32]; 4]| -> usize {
        let misses = AtomicUsize::new(0);
        for (i, &c) in containers.iter().enumerate() {
            let tag = i as u8;
            let got = cached(&cache, "shader.dxil", &build_digest, true, false, &rules[i], c, |_| {
                misses.fetch_add(1, Ordering::Relaxed);
                Ok(stub(tag))
            })
            .expect("cached lookup");
            assert_eq!(got.dxil, vec![0x44, 0x58, 0x42, 0x43, tag]);
        }
        misses.load(Ordering::Relaxed)
    };

    // Cold pass: all 4 entries miss.
    assert_eq!(run_pass(&base_rules), 4);
    // Warm pass: all 4 hit on disk.
    assert_eq!(run_pass(&base_rules), 0);

    // Independent change in each scoped bucket invalidates only that 1 entry; 3 remain warm.
    for bucket in 0..3 {
        let mut mutated = base_rules;
        mutated[bucket][0] ^= 0xFF;
        assert_eq!(run_pass(&mutated), 1, "bucket {bucket} flip must miss exactly 1 entry");
        // Immediate replay with the mutated rules is 100% warm again.
        assert_eq!(run_pass(&mutated), 0);
    }

    // Aux-only edit leaves both `build_digest` and `rules` unchanged: 0 misses.
    assert_eq!(run_pass(&base_rules), 0);
    std::fs::remove_dir_all(dir).expect("remove test scoped cache");
}
