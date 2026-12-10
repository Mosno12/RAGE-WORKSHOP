//! Compiled host pipelines kept on disk, one cached blob each.
//!
//! Each host pipeline's own cache, `GetCachedBlob`, is kept in a file of
//! its own, named by a hash of all that its host description holds
//! ([`name`]: kind, root signature, the translated shaders' code, which
//! changes when a translation does, and the graphics state), and handed
//! back at creation as `D3D12_CACHED_PIPELINE_STATE`. A pipeline is
//! written once, when it is made, and nothing written is written again.
//!
//! The host's pipeline library, which this replaced, is written whole at
//! every save: 5.35 GB with the pipelines of earlier translations in it,
//! over 79 s under Proton, and a run that ended before a save did lost all
//! it had compiled (two runs compiled the same 2,500 one after
//! the other).
//!
//! - An entry's name is split into its first two hex digits and the rest.
//!   Native Windows uses a directory for the adapter, driver and PIX mode,
//!   or keeps blobs in process if that identity is unavailable.
//!   Each file has a header of ours (a tag, the blob's length and a hash
//!   of it), then the host's blob. A file that is short, of another tag or
//!   whose hash does not match is counted as damaged and taken as absent.
//! - Entries are written once, by one writer thread below normal priority
//!   fed by a channel, to a temporary name and renamed when complete: a
//!   file under an entry's name is always whole. The one lock shared with
//!   creation is the map of blobs still queued, held for a lookup, an
//!   insert or a removal and never over a disk call. What the queue holds
//!   when the process is killed is lost and compiled again by the next run.
//! - The host refuses a blob of another adapter, driver or vkd3d-proton
//!   build (`D3D12_ERROR_ADAPTER_NOT_FOUND`, `D3D12_ERROR_DRIVER_VERSION_MISMATCH`,
//!   also for a blob it finds damaged) or of another description
//!   (`E_INVALIDARG`): vkd3d-proton's `d3d12_cached_pipeline_state_validate`.
//!   The pipeline is then created without it, the code counted, and the
//!   entry replaced.
//!   Under vkd3d-proton each such host has a folder of its own
//!   ([`vkd3d_host`]), so only a blob it finds damaged is refused there.
//! - Under vkd3d-proton a pipeline made without a library has a
//!   `VkPipelineCache` of its own, and its blob holds that cache's data and
//!   the pipeline's SPIR-V, while vkd3d-proton keeps no cache of its own
//!   ([`prepare_host`]); with its own cache a blob holds no driver data.
//! - The list of the title's creations (`created`) is appended to by the
//!   writer (at most every 20 s, from the sweep), and at the end.

use std::collections::{BTreeMap, HashMap, HashSet, VecDeque};
use std::path::{Path, PathBuf};
use std::sync::atomic::{AtomicBool, AtomicU64, Ordering::Relaxed};
use std::sync::mpsc::{Sender, channel};
use std::sync::{Arc, Mutex, OnceLock, RwLock};
use std::time::{Duration, Instant};

use windows::Win32::Graphics::Direct3D12::*;

#[cfg(test)]
#[path = "blobs/hardware_test.rs"]
mod hardware_test;
#[cfg(test)]
#[path = "blobs/tests.rs"]
mod tests;

/// The cache's folder for pipelines: driver blob directories under it, the
/// lists of the title's creations (`super::created`) beside them.
static DIR: OnceLock<PathBuf> = OnceLock::new();

/// Keeps compiled pipelines and the lists of the title's creations in
/// `dir` from now on.
pub fn use_pipeline_cache(dir: PathBuf) {
    let _ = DIR.set(dir);
}

/// The folder they are kept in, if any.
pub(crate) fn dir() -> Option<&'static PathBuf> {
    DIR.get()
}

/// The persistent properties of the device used to create native blobs.
#[derive(Clone, Copy)]
pub(crate) struct WindowsIdentity {
    pub(crate) adapter: [u8; 32],
    pub(crate) driver: u64,
    pub(crate) pix: bool,
    pub(crate) agility_sdk: u32,
}

static WINDOWS_IDENTITY: OnceLock<Option<WindowsIdentity>> = OnceLock::new();

/// Called once the native device and its capture mode have been selected.
pub(crate) fn set_windows_identity(identity: Option<WindowsIdentity>) {
    let _ = WINDOWS_IDENTITY.set(identity);
}

enum Scope<'a> {
    NativeWindows(Option<WindowsIdentity>),
    Wine { pix: bool, vkd3d: Option<&'a str> },
}

type Pending = Mutex<HashMap<String, Arc<[u8]>>>;

/// Packed PSO blob index header magic (`LPBPIDX1`) + 48-byte fixed record layout:
/// `[key: [u8; 16], offset: u64 LE, len: u32 LE, flags: u32 LE, blake3_16: [u8; 16]]`.
const PACK_IDX_MAGIC: &[u8; 8] = b"LPBPIDX1";
const PACK_IDX_HEADER: usize = 16;
const PACK_IDX_RECORD: usize = 48;
const PACK_DATA_FILE: &str = "blobs.pak";
const PACK_INDEX_FILE: &str = "blobs.idx";

#[derive(Clone, Copy)]
struct PackEntry {
    offset: u64,
    len: u32,
    hash: [u8; 16],
}

/// Read-only memory-mapped view of `blobs.pak` (zero-syscall concurrent reads)
/// with `seek_read` fallback when `MapViewOfFile` is unavailable.
pub(crate) struct MappedPack {
    _file: std::fs::File,
    mapping: windows_sys::Win32::Foundation::HANDLE,
    view: *const u8,
    len: usize,
}

// SAFETY: read-only memory mapping over an immutable packed blob file; all
// concurrent threads only read `&[u8]` slices within `0..self.len`.
unsafe impl Send for MappedPack {}
unsafe impl Sync for MappedPack {}

impl Drop for MappedPack {
    fn drop(&mut self) {
        use windows_sys::Win32::Foundation::CloseHandle;
        use windows_sys::Win32::System::Memory::{MEMORY_MAPPED_VIEW_ADDRESS, UnmapViewOfFile};
        if !self.view.is_null() {
            // SAFETY: `self.view` was returned by `MapViewOfFile`.
            unsafe {
                UnmapViewOfFile(MEMORY_MAPPED_VIEW_ADDRESS { Value: self.view.cast_mut().cast() });
            }
        }
        if !self.mapping.is_null() {
            // SAFETY: `self.mapping` was returned by `CreateFileMappingW`.
            unsafe {
                CloseHandle(self.mapping);
            }
        }
    }
}

impl MappedPack {
    fn open(path: &Path) -> Option<Self> {
        use std::os::windows::io::AsRawHandle;
        use windows_sys::Win32::Foundation::CloseHandle;
        use windows_sys::Win32::System::Memory::{
            CreateFileMappingW, FILE_MAP_READ, MapViewOfFile, PAGE_READONLY,
        };
        let file = std::fs::File::open(path).ok()?;
        let file_len = usize::try_from(file.metadata().ok()?.len()).ok()?;
        if file_len == 0 {
            return None;
        }
        // SAFETY: `file` is a valid open handle; read-only section mapping.
        let mapping = unsafe {
            CreateFileMappingW(file.as_raw_handle(), std::ptr::null(), PAGE_READONLY, 0, 0, std::ptr::null())
        };
        if mapping.is_null() {
            return None;
        }
        // SAFETY: `mapping` is a valid read-only file mapping handle.
        let addr = unsafe { MapViewOfFile(mapping, FILE_MAP_READ, 0, 0, 0) };
        if addr.Value.is_null() {
            // SAFETY: release handle on failure.
            unsafe { CloseHandle(mapping) };
            return None;
        }
        Some(Self {
            _file: file,
            mapping,
            view: addr.Value.cast::<u8>(),
            len: file_len,
        })
    }

    #[inline]
    fn slice_bounds(&self, offset: u64, len: u32) -> Option<(usize, usize)> {
        let start = usize::try_from(offset).ok()?;
        let len = len as usize;
        let end = start.checked_add(len)?;
        if end > self.len {
            return None;
        }
        Some((start, len))
    }

    #[inline]
    fn slice_at(&self, offset: usize, len: usize) -> &[u8] {
        debug_assert!(offset.checked_add(len).is_some_and(|end| end <= self.len));
        // SAFETY: `offset..offset + len` was validated against `0..self.len` via `slice_bounds`.
        unsafe { std::slice::from_raw_parts(self.view.add(offset), len) }
    }

    #[inline]
    fn slice(&self, offset: u64, len: u32) -> Option<&[u8]> {
        let (start, len) = self.slice_bounds(offset, len)?;
        Some(self.slice_at(start, len))
    }
}

/// Advisory OS hint to fault a mapped PSO blob's pages into the working set in one
/// batched I/O before handing the slice to `Create*PipelineState`.
#[inline]
fn prefetch_virtual_memory(bytes: &[u8]) {
    if bytes.is_empty() {
        return;
    }
    use windows_sys::Win32::System::Memory::{PrefetchVirtualMemory, WIN32_MEMORY_RANGE_ENTRY};
    use windows_sys::Win32::System::Threading::GetCurrentProcess;
    let entry = WIN32_MEMORY_RANGE_ENTRY {
        VirtualAddress: bytes.as_ptr().cast_mut().cast(),
        NumberOfBytes: bytes.len(),
    };
    // SAFETY: `bytes` is a live mapped slice for the duration of this advisory OS hint.
    unsafe {
        PrefetchVirtualMemory(GetCurrentProcess(), 1, &entry, 0);
    }
}

struct PackArchive {
    entries: HashMap<[u8; 16], PackEntry>,
    mapped: Option<Arc<MappedPack>>,
    data_path: PathBuf,
    data_len: u64,
}

impl PackArchive {
    fn open(dir: &Path) -> Option<Self> {
        let idx_path = dir.join(PACK_INDEX_FILE);
        let data_path = dir.join(PACK_DATA_FILE);
        let data_len = std::fs::metadata(&data_path).ok()?.len();
        if data_len == 0 {
            return None;
        }
        let idx_bytes = std::fs::read(&idx_path).ok()?;
        if idx_bytes.len() < PACK_IDX_HEADER || &idx_bytes[..8] != PACK_IDX_MAGIC {
            return None;
        }
        let count = u64::from_le_bytes(idx_bytes[8..16].try_into().ok()?) as usize;
        let expected = PACK_IDX_HEADER.checked_add(count.checked_mul(PACK_IDX_RECORD)?)?;
        if idx_bytes.len() < expected {
            return None;
        }
        let mut entries = HashMap::with_capacity(count);
        for i in 0..count {
            let rec = &idx_bytes[PACK_IDX_HEADER + i * PACK_IDX_RECORD..PACK_IDX_HEADER + (i + 1) * PACK_IDX_RECORD];
            let key: [u8; 16] = rec[0..16].try_into().ok()?;
            let offset = u64::from_le_bytes(rec[16..24].try_into().ok()?);
            let len = u32::from_le_bytes(rec[24..28].try_into().ok()?);
            let hash: [u8; 16] = rec[32..48].try_into().ok()?;
            if offset.checked_add(u64::from(len)).is_some_and(|end| end <= data_len) && len > 0 {
                entries.insert(key, PackEntry { offset, len, hash });
            }
        }
        if entries.is_empty() {
            return None;
        }
        let mapped = MappedPack::open(&data_path).map(Arc::new);
        tracing::info!(
            folder = %dir.display(),
            entries = entries.len(),
            pack_mib = format_args!("{:.1}", data_len as f64 / (1024.0 * 1024.0)),
            mmap = mapped.is_some(),
            "pipeline blobs: opened packed archive blobs.pak"
        );
        Some(Self { entries, mapped, data_path, data_len })
    }

    fn contains(&self, name: &str) -> bool {
        parse_key16(name).is_some_and(|k| self.entries.contains_key(&k))
    }

    fn read(&self, name: &str, verify_hash: bool) -> Option<Found> {
        let key = parse_key16(name)?;
        let entry = *self.entries.get(&key)?;
        if entry.offset.saturating_add(u64::from(entry.len)) > self.data_len {
            return Some(Found::Damaged);
        }
        if let Some(mapped) = &self.mapped {
            let Some((offset, len)) = mapped.slice_bounds(entry.offset, entry.len) else {
                return Some(Found::Damaged);
            };
            if verify_hash {
                let bytes = mapped.slice_at(offset, len);
                if blake3::hash(bytes).as_bytes()[..16] != entry.hash {
                    return Some(Found::Damaged);
                }
            }
            return Some(Found::Mapped { pack: Arc::clone(mapped), offset, len });
        }
        use std::os::windows::fs::FileExt;
        let file = std::fs::File::open(&self.data_path).ok()?;
        let mut buf = vec![0u8; entry.len as usize];
        let mut read = 0usize;
        while read < buf.len() {
            let n = file.seek_read(&mut buf[read..], entry.offset + read as u64).ok()?;
            if n == 0 {
                return Some(Found::Damaged);
            }
            read += n;
        }
        if verify_hash && blake3::hash(&buf).as_bytes()[..16] != entry.hash {
            return Some(Found::Damaged);
        }
        Some(Found::Blob(Arc::from(buf)))
    }
}

fn parse_key16(hex: &str) -> Option<[u8; 16]> {
    let b = hex.as_bytes();
    if b.len() != 32 {
        return None;
    }
    let mut out = [0u8; 16];
    let nibble = |c: u8| match c {
        b'0'..=b'9' => Some(c - b'0'),
        b'a'..=b'f' => Some(c - b'a' + 10),
        b'A'..=b'F' => Some(c - b'A' + 10),
        _ => None,
    };
    for i in 0..16 {
        out[i] = (nibble(b[i * 2])? << 4) | nibble(b[i * 2 + 1])?;
    }
    Some(out)
}

#[derive(Clone, Copy, PartialEq, Eq)]
enum VerifyMode {
    /// Default: size/bounds check on trusted packed `blobs.pak`, full blake3 on loose files.
    PackFast,
    /// `LARP_BLOB_VERIFY=size`: skip blake3 re-hashing on both pack and loose files.
    SizeOnly,
    /// `LARP_BLOB_VERIFY=full`: blake3 check on every blob read (pack and loose).
    Full,
}

fn verify_mode() -> VerifyMode {
    static MODE: OnceLock<VerifyMode> = OnceLock::new();
    *MODE.get_or_init(|| match std::env::var("LARP_BLOB_VERIFY").ok().as_deref().map(str::trim) {
        Some(v) if v.eq_ignore_ascii_case("size") || v.eq_ignore_ascii_case("fast") => VerifyMode::SizeOnly,
        Some(v) if v.eq_ignore_ascii_case("full") || v.eq_ignore_ascii_case("blake3") => VerifyMode::Full,
        _ => VerifyMode::PackFast,
    })
}

/// Optional D3D12 Agility SDK `ID3D12ShaderCacheSession` (`ID3D12Device9`,
/// `D3D12_SHADER_CACHE_FLAG_DRIVER_VERSIONED`) backing in-memory + single-file
/// driver-versioned PSO blob caching on native Windows (`LARP_D3D12_SHADER_CACHE=0` disables).
static SHADER_CACHE_SESSION: OnceLock<Option<ID3D12ShaderCacheSession>> = OnceLock::new();

#[allow(dead_code)]
pub(crate) fn attach_shader_cache(device: &ID3D12Device) {
    let _ = SHADER_CACHE_SESSION.get_or_init(|| {
        if crate::host::on_wine() || !blobs_on() {
            return None;
        }
        if std::env::var("LARP_D3D12_SHADER_CACHE")
            .ok()
            .as_deref()
            .map(str::trim)
            .is_some_and(|v| v == "0" || v.eq_ignore_ascii_case("off") || v.eq_ignore_ascii_case("false"))
        {
            return None;
        }
        use windows::core::Interface;
        let device9: ID3D12Device9 = device.cast().ok()?;
        let desc = D3D12_SHADER_CACHE_SESSION_DESC {
            Identifier: windows::core::GUID::from_u128(0x6c61_7270_5053_4f43_a1b2_c3d4_e5f6_0001),
            Mode: D3D12_SHADER_CACHE_MODE_DISK,
            Flags: D3D12_SHADER_CACHE_FLAG_DRIVER_VERSIONED,
            MaximumInMemoryCacheSizeBytes: 128 << 20,
            MaximumInMemoryCacheEntries: 16_384,
            MaximumValueFileSizeBytes: 1 << 30,
            Version: 1,
        };
        let mut session: Option<ID3D12ShaderCacheSession> = None;
        // SAFETY: valid `ID3D12Device9` and stack-resident descriptor.
        match unsafe { device9.CreateShaderCacheSession(&desc, &mut session) } {
            Ok(()) if session.is_some() => {
                tracing::info!(
                    in_mem_mib = 128,
                    disk_mib = 1024,
                    "pipeline blobs: ID3D12Device9 ShaderCacheSession active (driver-versioned)"
                );
                session
            }
            Ok(()) => None,
            Err(e) => {
                tracing::debug!(error = %e, "pipeline blobs: ID3D12Device9 ShaderCacheSession unavailable");
                None
            }
        }
    });
}

fn shader_cache_find(name: &str) -> Option<Arc<[u8]>> {
    let session = SHADER_CACHE_SESSION.get()?.as_ref()?;
    let key = parse_key16(name)?;
    let mut size = 0u32;
    // SAFETY: query required value size with null output buffer.
    unsafe {
        session
            .FindValue(key.as_ptr().cast(), key.len() as u32, std::ptr::null_mut(), &mut size)
            .ok()?;
    }
    if size == 0 || size > (64 << 20) {
        return None;
    }
    let mut buf = vec![0u8; size as usize];
    let mut got = size;
    // SAFETY: `buf` holds `size` writable bytes.
    unsafe {
        session
            .FindValue(key.as_ptr().cast(), key.len() as u32, buf.as_mut_ptr().cast(), &mut got)
            .ok()?;
    }
    buf.truncate(got as usize);
    (!buf.is_empty()).then(|| Arc::from(buf))
}

fn shader_cache_store(name: &str, blob: &[u8]) {
    let Some(session) = SHADER_CACHE_SESSION.get().and_then(|s| s.as_ref()) else {
        return;
    };
    let Some(key) = parse_key16(name) else {
        return;
    };
    let Ok(len) = u32::try_from(blob.len()) else {
        return;
    };
    if len == 0 {
        return;
    }
    // SAFETY: live session, valid key and blob slices; duplicate/capacity errors ignored.
    let _ = unsafe { session.StoreValue(key.as_ptr().cast(), key.len() as u32, blob.as_ptr().cast(), len) };
}

/// Per-`(larp-shader build + switches)` filename inside each scoped blob dir
/// recording `Pending::key`s already warmed into cached blobs for this build.
fn warmed_keys_filename() -> &'static str {
    static NAME: OnceLock<String> = OnceLock::new();
    NAME.get_or_init(|| {
        let mut h = blake3::Hasher::new();
        for src in larp_shader::sources() {
            h.update(&(src.len() as u64).to_le_bytes());
            h.update(src.as_bytes());
        }
        for &sw in larp_shader::SWITCHES {
            h.update(sw.as_bytes());
            h.update(b"=");
            if let Ok(v) = std::env::var(sw) {
                h.update(v.as_bytes());
            }
            h.update(b"\n");
        }
        format!("warmed-keys-{}.txt", &h.finalize().to_hex()[..16])
    })
}

fn load_warmed_keys(dir: &Path) -> HashSet<[u8; 16]> {
    let Ok(text) = std::fs::read_to_string(dir.join(warmed_keys_filename())) else {
        return HashSet::new();
    };
    text.lines().filter_map(|l| parse_key16(l.trim())).collect()
}

struct Store {
    entries: Option<PathBuf>,
    /// Packed `blobs.pak` + `blobs.idx` reader when present inside `entries`.
    pack: Option<PackArchive>,
    /// `Pending::key`s already known to have a valid blob on disk for this
    /// `(adapter, driver, mode, larp-shader build)` (`LARP_PREWARM_COLD=smart`).
    warmed_keys: RwLock<HashSet<[u8; 16]>>,
    /// Entries awaiting the writer, or retained for this process when the
    /// native device's identity could not be established.
    pending: Arc<Pending>,
    /// What `pending` retains for this process, with no `entries`
    /// ([`retain`]): untouched while there is a writer. Always locked after
    /// `pending`.
    retained: Mutex<Retained>,
    /// The most bytes `retained` holds ([`retain`]): [`retained_cap_now`]
    /// for the run's store, given outright by tests so that none of them
    /// depends on `LARP_PIPELINE_BLOBS_MEMORY_MB` in the environment.
    retained_cap: u64,
}

/// The blobs retained in process with no folder for them ([`retain`]):
/// their names oldest first with their sizes, and the sum of those.
#[derive(Default)]
struct Retained {
    order: VecDeque<(String, usize)>,
    bytes: u64,
}

/// What [`retain`] holds at most when `LARP_PIPELINE_BLOBS_MEMORY_MB` is not set.
const RETAINED_MB_DEFAULT: u64 = 1024;

/// What the blobs retained in process may take, in bytes
/// (`LARP_PIPELINE_BLOBS_MEMORY_MB`, [`RETAINED_MB_DEFAULT`] if unset or
/// not a number; 0 retains none). Unbounded, a run of 94,000 pipelines
/// kept 4.9 GB of blobs it would mostly never read again.
fn retained_cap(value: Option<&str>) -> u64 {
    value
        .and_then(|v| v.trim().parse::<u64>().ok())
        .unwrap_or(RETAINED_MB_DEFAULT)
        .saturating_mul(1 << 20)
}

fn retained_cap_now() -> u64 {
    static CAP: OnceLock<u64> = OnceLock::new();
    *CAP.get_or_init(|| retained_cap(std::env::var("LARP_PIPELINE_BLOBS_MEMORY_MB").ok().as_deref()))
}

/// Retains `blob` under `name` in `map` for this process, the oldest
/// evicted first to keep at most `cap` bytes of blobs; one already under
/// `name` (a refused blob replaced) leaves first, so each name is counted
/// once. A blob larger than `cap` is not retained (and with `cap` 0 none
/// is): it is made again when asked for.
fn retain(map: &mut HashMap<String, Arc<[u8]>>, retained: &mut Retained, name: &str, blob: Arc<[u8]>, cap: u64) {
    if map.remove(name).is_some()
        && let Some(at) = retained.order.iter().position(|(n, _)| n == name)
        && let Some((_, len)) = retained.order.remove(at)
    {
        retained.bytes -= len as u64;
    }
    let len = blob.len();
    if cap == 0 || len as u64 > cap {
        return;
    }
    map.insert(name.to_owned(), blob);
    retained.order.push_back((name.to_owned(), len));
    retained.bytes += len as u64;
    while retained.bytes > cap {
        let Some((oldest, len)) = retained.order.pop_front() else { break };
        map.remove(&oldest);
        retained.bytes -= len as u64;
    }
}

impl Store {
    fn new(root: &Path, scope: Scope<'_>, retained_cap: u64) -> Self {
        let entries = match scope {
            Scope::NativeWindows(Some(identity)) => {
                let adapter = blake3::Hash::from_bytes(identity.adapter);
                let mode = if identity.pix { "pix" } else { "plain" };
                let folder = if identity.agility_sdk > 0 {
                    format!(
                        "blobs-windows-v1-{adapter}-{:016x}-sdk{}-{mode}",
                        identity.driver, identity.agility_sdk
                    )
                } else {
                    format!("blobs-windows-v1-{adapter}-{:016x}-{mode}", identity.driver)
                };
                Some(root.join(folder))
            }
            Scope::NativeWindows(None) => None,
            Scope::Wine { pix: true, .. } => Some(root.join("blobs-pix")),
            Scope::Wine { pix: false, vkd3d: Some(host) } => Some(root.join(format!("blobs-{host}"))),
            Scope::Wine { pix: false, vkd3d: None } => Some(root.join("blobs")),
        };
        let pack = entries.as_deref().and_then(PackArchive::open);
        let warmed_keys = RwLock::new(entries.as_deref().map_or_else(HashSet::new, load_warmed_keys));
        Self {
            entries,
            pack,
            warmed_keys,
            pending: Arc::default(),
            retained: Mutex::default(),
            retained_cap,
        }
    }

    fn has_warmed_key(&self, key: &str) -> bool {
        let Some(k) = parse_key16(key) else {
            return false;
        };
        self.warmed_keys.read().unwrap_or_else(|e| e.into_inner()).contains(&k)
    }

    fn warmed_count(&self) -> usize {
        self.warmed_keys.read().unwrap_or_else(|e| e.into_inner()).len()
    }

    fn on_disk(&self, name: &str) -> bool {
        if self.pending.lock().unwrap_or_else(|e| e.into_inner()).contains_key(name) {
            return true;
        }
        if self.pack.as_ref().is_some_and(|p| p.contains(name)) {
            return true;
        }
        self.entries.as_ref().is_some_and(|dir| {
            std::fs::metadata(path_of(dir, name)).is_ok_and(|m| m.is_file() && m.len() > HEADER as u64)
        })
    }
}

/// Fast O(1) check whether `key` (either a `Pending::key` already warmed for
/// this `(adapter, driver, larp-shader build)` or a direct blob name in RAM /
/// `blobs.pak` / loose file) already has a cached blob on disk.
pub(crate) fn has_blob(key: &str) -> bool {
    store().is_some_and(|s| s.has_warmed_key(key) || s.on_disk(key))
}

/// Number of `Pending::key`s currently in `store.warmed_keys` (`0` if uninitialized).
pub(crate) fn warmed_count() -> usize {
    store().map_or(0, Store::warmed_count)
}

/// Records that `Pending::key` now has a valid blob for this build & driver,
/// appending asynchronously on the background E-core blob writer thread.
pub(crate) fn note_warmed_key(key: &str) {
    let Some(s) = store() else { return };
    let Some(k) = parse_key16(key) else { return };
    if s.warmed_keys.read().unwrap_or_else(|e| e.into_inner()).contains(&k) {
        return;
    }
    let inserted = s.warmed_keys.write().unwrap_or_else(|e| e.into_inner()).insert(k);
    if inserted && let Some(dir) = &s.entries {
        let _ = send(Job::WarmedKey { dir: dir.clone(), key: key.to_owned() });
    }
}

fn store() -> Option<&'static Store> {
    static STORE: OnceLock<Store> = OnceLock::new();
    let dir = DIR.get()?;
    if !blobs_on() {
        return None;
    }
    let native = if crate::host::on_wine() { None } else { Some(WINDOWS_IDENTITY.get()?) };
    Some(STORE.get_or_init(|| {
        let scope = match native {
            Some(identity) => Scope::NativeWindows(*identity),
            None => {
                let pix = crate::pix::capturing();
                let vkd3d = if pix { None } else { vkd3d_host() };
                Scope::Wine { pix, vkd3d }
            }
        };
        let store = Store::new(dir, scope, retained_cap_now());
        if let Some(entries) = &store.entries {
            tracing::debug!(folder = %entries.display(), "pipeline blobs: scoped entries");
        } else {
            tracing::warn!("pipeline blobs: the native adapter or driver identity is unavailable, blobs are kept in this process");
        }
        store
    }))
}

/// Whether compiled pipelines are kept on disk and loaded from there
/// (`LARP_PIPELINE_BLOBS=0` turns that off). Off, every pipeline is made
/// without a blob and none is kept, while the lists of the title's
/// creations are still read and written. Under Wine with Mesa RADV on
/// RDNA2, pipelines made from their blobs drew corrupted geometry and hung
/// the GPU where the same pipelines made anew did not (#732).
fn blobs_on() -> bool {
    static ON: OnceLock<bool> = OnceLock::new();
    *ON.get_or_init(|| {
        let on = blobs_switch(std::env::var("LARP_PIPELINE_BLOBS").ok().as_deref());
        if !on {
            tracing::info!("pipeline blobs: off (LARP_PIPELINE_BLOBS=0), every pipeline is made anew");
        }
        on
    })
}

/// `LARP_PIPELINE_BLOBS`: `0` or `off` turns the blobs off; unset or any
/// other value keeps them.
fn blobs_switch(value: Option<&str>) -> bool {
    !value.map(str::trim).is_some_and(|v| v == "0" || v.eq_ignore_ascii_case("off"))
}

/// Under vkd3d-proton, what it takes a cached blob by, as 16 hex digits:
/// a hash of the blob header's version, vendor and device, its build, its
/// shader interface key and the driver's cache UUID
/// (`struct vkd3d_pipeline_blob`, `d3d12_cached_pipeline_state_validate`:
/// a blob that differs in one of them is refused), read from the blob of
/// a pipeline of our own (`crate::indirect::own_pipeline`). `None` on
/// Windows, where a blob's layout is the driver's own, and if that
/// pipeline or its blob is not to be had.
///
/// The entries of each such host are in a folder of their own, so a run
/// of one neither is refused the other's nor writes its own over them:
/// the interface key differs by `VKD3D_CONFIG` (`fault`,
/// `descriptor_qa_checks`) and by the extensions left to vkd3d-proton
/// (`VKD3D_DISABLE_EXTENSIONS`), the UUID by driver version. In one folder,
/// 818 compute pipelines of one run were refused the blobs an earlier run
/// of another interface key had written under their names, and compiled
/// for 5 s each at the load.
fn vkd3d_host() -> Option<&'static str> {
    static HOST: OnceLock<Option<String>> = OnceLock::new();
    HOST.get_or_init(|| {
        if !crate::host::on_wine() {
            return None;
        }
        let Some(pso) = crate::indirect::own_pipeline() else {
            tracing::warn!("pipeline blobs: no pipeline of ours to read the host from, the entries are in `blobs`");
            return None;
        };
        // SAFETY: a live pipeline; the header is copied out before the blob is let go.
        let header = unsafe { pso.GetCachedBlob() }.ok().and_then(|blob| {
            // SAFETY: the blob's own bytes, alive until it is released.
            let bytes =
                unsafe { std::slice::from_raw_parts(blob.GetBufferPointer().cast::<u8>(), blob.GetBufferSize()) };
            // Version, vendor, device (12 bytes), a checksum of the
            // contents (4), then build, interface key and UUID (32).
            (bytes.len() >= 48).then(|| [&bytes[..12], &bytes[16..48]].concat())
        });
        let Some(header) = header else {
            tracing::warn!("pipeline blobs: no cached blob of our own pipeline to read the host from, the entries are in `blobs`");
            return None;
        };
        // FNV-1a, 64 bits.
        let hash = header.iter().fold(0xcbf2_9ce4_8422_2325_u64, |h, &b| (h ^ u64::from(b)).wrapping_mul(0x0100_0000_01b3));
        let word = |at: usize| u64::from_le_bytes(header[at..at + 8].try_into().unwrap_or_default());
        let host = format!("{hash:016x}");
        tracing::info!(
            folder = %format!("blobs-{host}"),
            build = %format!("{:x}", word(12)),
            interface_key = %format!("{:x}", word(20)),
            cache_uuid = %header[28..44].iter().map(|b| format!("{b:02x}")).collect::<String>(),
            "pipeline blobs: this host's entries (vkd3d-proton's build, its shader interface key and the driver's cache UUID)"
        );
        Some(host)
    })
    .as_deref()
}

/// Appends the title's creations the list on disk lacks
/// (`super::created::save`), and says so.
pub(crate) fn save_created() {
    match super::created::save() {
        Some(Ok((new, listed))) if new > 0 => {
            tracing::debug!(new, listed, "pipeline creations: listed for the next start")
        }
        Some(Err(e)) => tracing::warn!(error = %e, "pipeline creations: the list for the next start is not saved"),
        _ => {}
    }
    match super::manifest::flush() {
        Some(Ok(entries)) => tracing::debug!(entries, "pipeline warm manifest: saved for the next start"),
        Some(Err(e)) => tracing::warn!(error = %e, "pipeline warm manifest: not saved"),
        None => {}
    }
}

/// The option of vkd3d-proton's `VKD3D_CONFIG` that has it keep compiled
/// pipelines in the application's library.
const APP_CACHE: &str = "pipeline_library_app_cache";

/// Called before the host device is made: under Wine (vkd3d-proton), with
/// pipelines kept on disk, asks vkd3d-proton to keep no cache of its own,
/// so that a pipeline's cached blob holds what it is made from.
///
/// vkd3d-proton keeps a shader cache of its own (`vkd3d-proton.cache` in
/// the working folder) and then gives the application a library of names
/// only: it enforces `global_pipeline_cache` (`device_workarounds.c`,
/// "shader_cache is used, global_pipeline_cache is enforced"), with which
/// `CreatePipelineLibrary` stores neither the SPIR-V nor the driver's
/// compiled pipeline (`d3d12_device_CreatePipelineLibrary`). Its own cache
/// on an NVIDIA card holds shader module identifiers only (2,407 entries of
/// 200 bytes in one), which answer only while the driver's cache
/// still has the pipeline; else the DXIL is converted and compiled again.
/// Measured offline under Proton on the RTX 5090 with the driver's cache
/// off, 11 compute pipelines, made by one process and loaded by the next:
/// as before, a library of 1,816 bytes and every load as slow as a compile
/// (1.7-2.6 s for the 300 KB programs); with this option, 4.2 MB and each
/// load 1-23 ms. A pipeline made without a library then has a
/// `VkPipelineCache` of its own, and its cached blob holds that cache's
/// data and the pipeline's SPIR-V (`vkd3d_serialize_pipeline_state`).
/// vkd3d-proton reads `VKD3D_CONFIG` once, when the first
/// device is made, from this process's environment.
pub(crate) fn prepare_host() {
    if DIR.get().is_none() || !crate::host::on_wine() {
        return;
    }
    let config = std::env::var("VKD3D_CONFIG").unwrap_or_default();
    if config.split([',', ';']).any(|o| o.trim() == APP_CACHE) {
        return;
    }
    let config = if config.trim().is_empty() { APP_CACHE.to_owned() } else { format!("{config},{APP_CACHE}") };
    // SAFETY: on Windows the standard library sets the variable under its
    // own lock with SetEnvironmentVariableW, which is safe to call while
    // other threads run; nothing holds a pointer into the environment.
    unsafe { std::env::set_var("VKD3D_CONFIG", &config) };
    tracing::info!(
        config,
        "vkd3d-proton: keeps compiled pipelines in their cached blobs, not in a cache of its own"
    );
}

/// Host pipelines made, and created from their blobs, since the start.
pub(crate) static MADE: AtomicU64 = AtomicU64::new(0);
pub(crate) static LOADED: AtomicU64 = AtomicU64::new(0);

/// The pipeline creations running now: thread, what (load, make), the
/// pipeline, and since when (`crate::host::now_us`).
static CALLS: Mutex<Vec<(u32, &'static str, String, u64)>> = Mutex::new(Vec::new());

thread_local! {
    /// The pipeline this thread is making (its shaders), for [`CALLS`].
    static LABEL: std::cell::RefCell<String> = const { std::cell::RefCell::new(String::new()) };
}

/// Names the pipeline this thread makes next: its shaders.
pub(crate) fn label(text: String) {
    LABEL.with(|l| *l.borrow_mut() = text);
}

/// The pipeline this thread is making ([`label`]).
fn label_now() -> String {
    LABEL.with(|l| l.borrow().clone())
}

/// A creation of this thread, listed in [`CALLS`] until dropped.
struct Call(u32, u64, #[allow(dead_code)] larp_tracy::Zone);

fn call(what: &'static str, name: &str) -> Call {
    let (thread, since) = (crate::host::thread_id(), crate::host::now_us());
    let label = LABEL.with(|l| l.borrow().clone());
    let zone = larp_tracy::Zone::at(match what {
        "load" => larp_tracy::location!("pipeline: load"),
        _ => larp_tracy::location!("pipeline: create"),
    });
    zone.text(format_args!("{label}"));
    CALLS
        .lock()
        .unwrap_or_else(|e| e.into_inner())
        .push((thread, what, format!("{name} {label}"), since));
    Call(thread, since, zone)
}

impl Drop for Call {
    fn drop(&mut self) {
        CALLS
            .lock()
            .unwrap_or_else(|e| e.into_inner())
            .retain(|c| (c.0, c.3) != (self.0, self.1));
    }
}

/// For the report when the host device is removed: the pipeline creations
/// running at that moment.
pub(crate) fn removal_note() -> String {
    use std::fmt::Write;
    let now = crate::host::now_us();
    let mut text = String::from("pipelines: ");
    let calls = CALLS.lock().unwrap_or_else(|e| e.into_inner());
    if calls.is_empty() {
        text.push_str("no creation running");
    }
    for (i, (thread, what, name, since)) in calls.iter().enumerate() {
        let _ = write!(
            text,
            "{}{what} of {name} running for {:.1} ms on thread {thread}",
            if i == 0 { "" } else { ", " },
            now.saturating_sub(*since) as f64 / 1000.0
        );
    }
    text
}

/// A pipeline's name on disk: the hash of what its host
/// description holds.
pub(crate) fn name(kind: &str, root: &[u8], code: &[&[u8]], state: &str) -> String {
    let mut h = blake3::Hasher::new();
    for part in [kind.as_bytes(), root].into_iter().chain(code.iter().copied()).chain([state.as_bytes()]) {
        h.update(&(part.len() as u64).to_le_bytes());
        h.update(part);
    }
    h.finalize().to_hex()[..32].to_owned()
}

/// The entry's file for the pipeline named `name` ([`name`], 32 hex
/// digits).
fn path_of(dir: &Path, name: &str) -> PathBuf {
    let split = name.len().min(2);
    dir.join(&name[..split]).join(&name[split..])
}

/// An entry's header: [`TAG`], the blob's length (u64, little-endian) and
/// the first 16 bytes of its blake3 hash; the blob follows.
const TAG: &[u8; 8] = b"VICBLOB1";
const HEADER: usize = 8 + 8 + 16;

fn header(blob: &[u8]) -> [u8; HEADER] {
    let mut header = [0u8; HEADER];
    header[..8].copy_from_slice(TAG);
    header[8..16].copy_from_slice(&(blob.len() as u64).to_le_bytes());
    header[16..].copy_from_slice(&blake3::hash(blob).as_bytes()[..16]);
    header
}

thread_local! {
    /// This thread makes a pipeline only for its blob ([`unless_on_disk`]),
    /// and whether [`pipeline`] passed one over because it had one.
    static WARMING: std::cell::Cell<(bool, bool)> = const { std::cell::Cell::new((false, false)) };
    /// This thread is making a pipeline a title thread waited for
    /// ([`in_play`]).
    static IN_PLAY_NOW: std::cell::Cell<bool> = const { std::cell::Cell::new(false) };
    /// The name of the pipeline [`pipeline`] was last asked for on this
    /// thread ([`take_last_name`]).
    static LAST_NAME: std::cell::RefCell<Option<String>> = const { std::cell::RefCell::new(None) };
}

/// The name on disk of the pipeline [`pipeline`] was last asked for on this
/// thread, made, loaded or passed over, taken (so `None` until it is asked
/// for another): what `super::manifest` keeps against a title pipeline's key.
pub(crate) fn take_last_name() -> Option<String> {
    LAST_NAME.with(|name| name.borrow_mut().take())
}

/// The folder this run's blobs are kept in: `None` with the blobs off
/// ([`blobs_on`]), without a cache folder, or with blobs kept in process.
pub(crate) fn entries_dir() -> Option<&'static Path> {
    store()?.entries.as_deref()
}

/// Whether the blob named `name` is queued for the writer or on disk
/// ([`Store::on_disk`]): what [`unless_on_disk`] passes a pipeline over for.
pub(crate) fn on_disk(name: &str) -> bool {
    store().is_some_and(|store| store.on_disk(name))
}

/// `make`'s result and whether it was passed over: with `warming`, any
/// graphics, mesh or compute pipeline [`pipeline`] is asked for on this thread
/// meanwhile is not created if its entry is on disk or queued for the
/// writer ([`Store::on_disk`]); `make` then sees the creation fail, and says
/// nothing of it ([`passed_over`]). For a pipeline made at the menu for
/// its blob alone (`super::make`): at a start after the first, every one.
pub(crate) fn unless_on_disk<T>(warming: bool, make: impl FnOnce() -> T) -> (T, bool) {
    WARMING.set((warming, false));
    let made = make();
    let (_, passed) = WARMING.replace((false, false));
    (made, passed)
}

/// Whether [`pipeline`] passed over the creation it was last asked for on
/// this thread ([`unless_on_disk`]): not a failure, and not to be tried
/// another way.
pub(crate) fn passed_over() -> bool {
    WARMING.get().1
}

/// Runs `f` counting the pipelines it creates as in play: made by a title
/// thread that waited for them ([`super::make::wait_for`]).
pub(crate) fn in_play<R>(f: impl FnOnce() -> R) -> R {
    /// Puts the thread's earlier state back, also if `f` unwinds.
    struct Restore(bool);
    impl Drop for Restore {
        fn drop(&mut self) {
            IN_PLAY_NOW.with(|now| now.set(self.0));
        }
    }
    let _restore = Restore(IN_PLAY_NOW.with(|now| now.replace(true)));
    f()
}

/// Counts a creation towards the in-play split when this thread is in
/// [`in_play`]: with its blob or compiled without one, and the time in the
/// driver's creation call.
fn note_in_play(from_blob: bool, driver: Duration) {
    if !IN_PLAY_NOW.with(std::cell::Cell::get) {
        return;
    }
    let counts = if from_blob {
        &COUNTS.in_play_from_blob
    } else {
        &COUNTS.in_play_compiled
    };
    counts.add(driver);
}

/// What [`read`] found for a pipeline.
pub(crate) enum Found {
    /// An owned host blob (from `pending`, loose file, or `seek_read` fallback).
    Blob(Arc<[u8]>),
    /// Zero-copy slice directly into a memory-mapped `blobs.pak` archive.
    Mapped { pack: Arc<MappedPack>, offset: usize, len: usize },
    /// No entry.
    Absent,
    /// An entry that is short, of another tag or whose hash does not match.
    Damaged,
}

impl Found {
    /// The cached blob bytes when present (`Blob` or zero-copy `Mapped`), else `None`.
    #[inline]
    pub(crate) fn as_bytes(&self) -> Option<&[u8]> {
        match self {
            Found::Blob(blob) => Some(blob),
            Found::Mapped { pack, offset, len } => Some(pack.slice_at(*offset, *len)),
            Found::Absent | Found::Damaged => None,
        }
    }
}

impl AsRef<[u8]> for Found {
    #[inline]
    fn as_ref(&self) -> &[u8] {
        self.as_bytes().unwrap_or(&[])
    }
}

impl std::ops::Deref for Found {
    type Target = [u8];

    #[inline]
    fn deref(&self) -> &[u8] {
        self.as_bytes().unwrap_or(&[])
    }
}

/// The entry named `name`: in the writer's queue, in packed `blobs.pak`, in
/// the D3D12 shader-cache session, or in a loose `xx/yyyy` file on disk.
fn read(store: &Store, name: &str) -> Found {
    if let Some(blob) = store.pending.lock().unwrap_or_else(|e| e.into_inner()).get(name) {
        return Found::Blob(blob.clone());
    }
    let mode = verify_mode();
    if let Some(pack) = &store.pack {
        let began = Instant::now();
        if let Some(found) = pack.read(name, mode == VerifyMode::Full) {
            COUNTS.read.add(began.elapsed());
            if !matches!(found, Found::Damaged) {
                return found;
            }
        }
    }
    if let Some(blob) = shader_cache_find(name) {
        return Found::Blob(blob);
    }
    let Some(dir) = &store.entries else { return Found::Absent };
    let _zone = larp_tracy::zone!("pipeline blob: read");
    let began = Instant::now();
    let bytes = std::fs::read(path_of(dir, name));
    let found = match bytes {
        Err(e) if e.kind() == std::io::ErrorKind::NotFound => Found::Absent,
        Err(_) => Found::Damaged,
        Ok(bytes) => {
            let size_ok = bytes.len() > HEADER
                && &bytes[..8] == TAG
                && u64::from_le_bytes(bytes[8..16].try_into().unwrap_or_default()) == (bytes.len() - HEADER) as u64;
            let whole = size_ok
                && (mode == VerifyMode::SizeOnly
                    || bytes[16..HEADER] == blake3::hash(&bytes[HEADER..]).as_bytes()[..16]);
            if whole { Found::Blob(Arc::from(&bytes[HEADER..])) } else { Found::Damaged }
        }
    };
    COUNTS.read.add(began.elapsed());
    found
}

/// A time measured many times: how many, the total and the longest, in
/// microseconds.
struct Timed([AtomicU64; 3]);

impl Timed {
    const fn new() -> Timed {
        Timed([const { AtomicU64::new(0) }; 3])
    }

    fn add(&self, took: Duration) {
        let us = took.as_micros() as u64;
        self.0[0].fetch_add(1, Relaxed);
        self.0[1].fetch_add(us, Relaxed);
        self.0[2].fetch_max(us, Relaxed);
    }

    fn n(&self) -> u64 {
        self.0[0].load(Relaxed)
    }

    /// "<n> in <total> ms, longest <longest> ms".
    fn text(&self) -> String {
        let ms = |i: usize| self.0[i].load(Relaxed) as f64 / 1e3;
        format!("{} in {:.1} ms, longest {:.1} ms", self.n(), ms(1), ms(2))
    }
}

/// The kinds of pipeline [`pipeline`] is given.
const KINDS: [&str; 3] = ["compute", "graphics", "mesh"];

struct Counts {
    /// Pipelines whose entry was not on disk, was damaged, or was refused
    /// by the host (and created without it).
    absent: AtomicU64,
    damaged: AtomicU64,
    /// Entries written, and their bytes (header included); writes that
    /// failed; `GetCachedBlob` calls that failed.
    written: AtomicU64,
    written_bytes: AtomicU64,
    write_failed: AtomicU64,
    blob_failed: AtomicU64,
    /// Entries in the writer's queue now, and the most at once.
    queue: AtomicU64,
    queue_peak: AtomicU64,
    write: Timed,
    get_blob: Timed,
    read: Timed,
    /// Creation by kind ([`KINDS`]): with a blob (accepted), and without.
    with_blob: [Timed; 3],
    without: [Timed; 3],
    /// Creation by a title thread that waited for it ([`in_play`]): with its
    /// blob, and compiled without one.
    in_play_from_blob: Timed,
    in_play_compiled: Timed,
    /// The bytes of the blobs pipelines were created with, by kind: what a
    /// pipeline kept alive holds on the host's side is about its blob.
    blob_bytes: [AtomicU64; 3],
}

static COUNTS: Counts = Counts {
    absent: AtomicU64::new(0),
    damaged: AtomicU64::new(0),
    written: AtomicU64::new(0),
    written_bytes: AtomicU64::new(0),
    write_failed: AtomicU64::new(0),
    blob_failed: AtomicU64::new(0),
    queue: AtomicU64::new(0),
    queue_peak: AtomicU64::new(0),
    write: Timed::new(),
    get_blob: Timed::new(),
    read: Timed::new(),
    with_blob: [const { Timed::new() }; 3],
    without: [const { Timed::new() }; 3],
    in_play_from_blob: Timed::new(),
    in_play_compiled: Timed::new(),
    blob_bytes: [const { AtomicU64::new(0) }; 3],
};

/// In-play creations of one kind (with a blob or compiled without one), with
/// the time in the driver's creation call.
#[derive(Clone, Copy, Debug, PartialEq)]
pub(crate) struct InPlay {
    pub(crate) n: u64,
    pub(crate) total_ms: f64,
    pub(crate) longest_ms: f64,
}

/// In-play creations from their blob and compiled without one ([`in_play`]).
pub(crate) fn in_play_counts() -> (InPlay, InPlay) {
    let one = |timed: &Timed| InPlay {
        n: timed.n(),
        total_ms: timed.0[1].load(Relaxed) as f64 / 1e3,
        longest_ms: timed.0[2].load(Relaxed) as f64 / 1e3,
    };
    (one(&COUNTS.in_play_from_blob), one(&COUNTS.in_play_compiled))
}

/// Blobs the host refused at creation, by result code.
static REFUSED: Mutex<BTreeMap<i32, u64>> = Mutex::new(BTreeMap::new());

/// Pipelines not created because their entry was there ([`unless_on_disk`])
/// and nothing asked for them: counted by `super::make` once released, so one
/// a draw asked for meanwhile, and that is made after all, is not counted.
pub(crate) static PASSED_OVER: AtomicU64 = AtomicU64::new(0);

/// The pipeline named `name`, of `kind`: by `create` with its cached blob
/// if there is one, else (or if the host refuses it) by `create(None)`,
/// its blob then queued for the writer. Returned at once in every case.
pub(crate) fn pipeline(
    name: &str,
    kind: &str,
    create: impl Fn(Option<&[u8]>) -> windows::core::Result<ID3D12PipelineState>,
) -> windows::core::Result<ID3D12PipelineState> {
    pipeline_in(store(), name, kind, create, cached_blob)
}

fn pipeline_in<T>(
    store: Option<&Store>,
    name: &str,
    kind: &str,
    create: impl Fn(Option<&[u8]>) -> windows::core::Result<T>,
    cached_blob: impl FnOnce(&T) -> windows::core::Result<Arc<[u8]>>,
) -> windows::core::Result<T> {
    LAST_NAME.with(|last| *last.borrow_mut() = Some(name.to_owned()));
    if WARMING.get().0 && store.is_some_and(|store| store.on_disk(name)) {
        WARMING.set((true, true));
        return Err(windows::core::Error::from(windows::Win32::Foundation::E_ABORT));
    }
    let kind = KINDS.iter().position(|&k| k == kind).unwrap_or(KINDS.len() - 1);
    let began = Instant::now();
    let (found, replace) = match store.map_or(Found::Absent, |store| read(store, name)) {
        found @ (Found::Blob(_) | Found::Mapped { .. }) => {
            let blob: &[u8] = &found;
            if matches!(found, Found::Mapped { .. }) {
                prefetch_virtual_memory(blob);
            }
            let created = Instant::now();
            let made = {
                let _call = call("load", name);
                create(Some(blob))
            };
            match made {
                Ok(pso) => {
                    let driver = created.elapsed();
                    COUNTS.with_blob[kind].add(driver);
                    note_in_play(true, driver);
                    COUNTS.blob_bytes[kind].fetch_add(blob.len() as u64, Relaxed);
                    LOADED.fetch_add(1, Relaxed);
                    crate::host::trail(|| {
                        format!(
                            "pipeline blobs: created {} from its blob in {:.1} ms",
                            label_now(),
                            began.elapsed().as_secs_f64() * 1e3
                        )
                    });
                    return Ok(pso);
                }
                Err(e) => {
                    {
                        let mut refused = REFUSED.lock().unwrap_or_else(|e| e.into_inner());
                        *refused.entry(e.code().0).or_default() += 1;
                    }
                    static WARNED_REFUSAL: AtomicBool = AtomicBool::new(false);
                    if !WARNED_REFUSAL.swap(true, Relaxed) {
                        tracing::warn!(
                            error = %e,
                            "pipeline blobs: the host refused a cached blob (another driver, Agility SDK, adapter or \
                             vkd3d-proton build, or a damaged blob), the pipeline is made without it and its entry \
                             replaced; the counts line has them by code"
                        );
                    } else {
                        tracing::debug!(
                            error = %e,
                            "pipeline blobs: the host refused a cached blob, rebuilding without it"
                        );
                    }
                    (format!("its blob refused: {e}"), true)
                }
            }
        }
        Found::Absent => {
            COUNTS.absent.fetch_add(1, Relaxed);
            ("no blob".to_owned(), false)
        }
        Found::Damaged => {
            COUNTS.damaged.fetch_add(1, Relaxed);
            ("its blob damaged".to_owned(), true)
        }
    };
    let created = Instant::now();
    let pso = {
        let _call = call("make", name);
        create(None)?
    };
    let driver = created.elapsed();
    COUNTS.without[kind].add(driver);
    note_in_play(false, driver);
    MADE.fetch_add(1, Relaxed);
    crate::host::trail(|| {
        format!(
            "pipeline blobs: made {} in {:.1} ms ({found})",
            label_now(),
            began.elapsed().as_secs_f64() * 1e3
        )
    });
    let Some(store) = store else { return Ok(pso) };
    let asked = Instant::now();
    let getting = larp_tracy::zone!("pipeline blob: get from the host");
    let blob = cached_blob(&pso);
    drop(getting);
    COUNTS.get_blob.add(asked.elapsed());
    match blob {
        Ok(blob) if !blob.is_empty() => keep(store, name, blob, replace),
        Ok(_) => {
            COUNTS.blob_failed.fetch_add(1, Relaxed);
        }
        Err(e) => {
            if COUNTS.blob_failed.fetch_add(1, Relaxed) == 0 {
                tracing::warn!(error = %e, "pipeline blobs: the host gave none for a pipeline, it is compiled again by the next run");
            }
        }
    }
    Ok(pso)
}

fn cached_blob(pso: &ID3D12PipelineState) -> windows::core::Result<Arc<[u8]>> {
    // SAFETY: a live pipeline; the blob is copied out before it is released.
    let blob = unsafe { pso.GetCachedBlob()? };
    let size = unsafe { blob.GetBufferSize() };
    if size == 0 {
        return Ok(Arc::from([]));
    }
    // SAFETY: the nonempty blob owns these bytes until it is released.
    let bytes = unsafe { std::slice::from_raw_parts(blob.GetBufferPointer().cast::<u8>(), size) };
    Ok(Arc::from(bytes))
}

/// What the writer is given.
enum Job {
    /// An entry: written unless one is there already, or over it
    /// (`replace`: the one there was refused or damaged).
    Entry { dir: PathBuf, pending: Arc<Pending>, name: String, blob: Arc<[u8]>, replace: bool },
    /// A `Pending::key` warmed for this `(adapter, driver, larp-shader build)`.
    WarmedKey { dir: PathBuf, key: String },
    /// The list of the title's creations, and the counts' line after it.
    Created,
}

/// Publishes the blob for this process and, when scoped, for later runs;
/// with no folder for them, retained in process within a cap ([`retain`]).
fn keep(store: &Store, name: &str, blob: Arc<[u8]>, replace: bool) {
    shader_cache_store(name, &blob);
    let mut pending = store.pending.lock().unwrap_or_else(|e| e.into_inner());
    let Some(dir) = &store.entries else {
        let mut retained = store.retained.lock().unwrap_or_else(|e| e.into_inner());
        retain(&mut pending, &mut retained, name, blob, store.retained_cap);
        return;
    };
    pending.insert(name.to_owned(), blob.clone());
    COUNTS.queue_peak.fetch_max(COUNTS.queue.fetch_add(1, Relaxed) + 1, Relaxed);
    if !send(Job::Entry {
        dir: dir.clone(),
        pending: store.pending.clone(),
        name: name.to_owned(),
        blob,
        replace,
    }) {
        pending.remove(name);
        COUNTS.queue.fetch_sub(1, Relaxed);
    }
}

/// The entries given to the writer and not written yet.
pub(crate) fn queued_writes() -> u64 {
    COUNTS.queue.load(Relaxed)
}

/// The most entries given to the writer and not written yet at once, since
/// the start.
pub(crate) fn queue_peak() -> u64 {
    COUNTS.queue_peak.load(Relaxed)
}

/// Removes a completed job's blob if a later job has not replaced it.
fn forget(pending: &Pending, name: &str, blob: &Arc<[u8]>) {
    let mut pending = pending.lock().unwrap_or_else(|e| e.into_inner());
    if pending.get(name).is_some_and(|entry| Arc::ptr_eq(entry, blob)) {
        pending.remove(name);
    }
    COUNTS.queue.fetch_sub(1, Relaxed);
}

/// Sends `job` to the writer, started on first use; whether it went.
fn send(job: Job) -> bool {
    static WRITER: OnceLock<Option<Mutex<Sender<Job>>>> = OnceLock::new();
    let writer = WRITER.get_or_init(|| {
        let (sender, jobs) = channel::<Job>();
        let spawned = std::thread::Builder::new().name("larp-pipeline-blobs".into()).spawn(move || {
            // Below the title's threads and pinned to hybrid E-cores.
            larp_core::cpu::pin_background_thread("pipeline-blobs");
            for job in jobs {
                match job {
                    Job::Entry { dir, pending, name, blob, replace } => {
                        write(&dir, &name, &blob, replace);
                        forget(&pending, &name, &blob);
                    }
                    Job::WarmedKey { dir, key } => {
                        use std::io::Write;
                        let _ = std::fs::create_dir_all(&dir);
                        if let Ok(mut f) = std::fs::OpenOptions::new()
                            .create(true)
                            .append(true)
                            .open(dir.join(warmed_keys_filename()))
                        {
                            let _ = writeln!(f, "{key}");
                        }
                    }
                    Job::Created => {
                        save_created();
                        say("a save of the list");
                    }
                }
            }
        });
        match spawned {
            Ok(_) => Some(Mutex::new(sender)),
            Err(e) => {
                tracing::warn!(error = %e, "pipeline blobs: no thread to write them, pipelines are not kept");
                None
            }
        }
    });
    writer
        .as_ref()
        .is_some_and(|sender| sender.lock().unwrap_or_else(|e| e.into_inner()).send(job).is_ok())
}

/// Writes the entry named `name` (the writer's thread): to a temporary
/// name beside it, renamed over it when whole.
fn write(dir: &Path, name: &str, blob: &[u8], replace: bool) {
    let _zone = larp_tracy::zone!("pipeline blob: write");
    let path = path_of(dir, name);
    if !replace && path.is_file() {
        return;
    }
    let began = Instant::now();
    let tmp = path.with_extension(format!("{}.tmp", std::process::id()));
    let written = path
        .parent()
        .map_or(Ok(()), std::fs::create_dir_all)
        .and_then(|()| {
            use std::io::Write;
            let mut file = std::fs::File::create(&tmp)?;
            file.write_all(&header(blob))?;
            file.write_all(blob)
        })
        .and_then(|()| std::fs::rename(&tmp, &path));
    COUNTS.write.add(began.elapsed());
    match written {
        Ok(()) => {
            COUNTS.written.fetch_add(1, Relaxed);
            COUNTS.written_bytes.fetch_add((HEADER + blob.len()) as u64, Relaxed);
        }
        Err(e) => {
            let _ = std::fs::remove_file(&tmp);
            if COUNTS.write_failed.fetch_add(1, Relaxed) == 0 {
                tracing::warn!(error = %e, path = %path.display(), "pipeline blobs: an entry was not written");
            }
        }
    }
}

/// Called once a second by the host's sweep: at most
/// every 20 s, when the title created pipelines the list lacks or
/// entries were written since the last time, the writer appends to the
/// list and says the counts.
pub(crate) fn save_soon() {
    static LAST: AtomicU64 = AtomicU64::new(0);
    static WRITTEN: AtomicU64 = AtomicU64::new(0);
    let now = crate::host::now_ms();
    if now < LAST.load(Relaxed) + 20_000 {
        return;
    }
    let written = COUNTS.written.load(Relaxed);
    if !super::created::waiting() && WRITTEN.load(Relaxed) == written {
        return;
    }
    LAST.store(now, Relaxed);
    WRITTEN.store(written, Relaxed);
    send(Job::Created);
}

/// At the end (`end_title`): waits up to 2 s for the
/// writer's queue to be written, then says the counts.
pub(crate) fn end() {
    let began = Instant::now();
    while COUNTS.queue.load(Relaxed) > 0 && began.elapsed() < Duration::from_secs(2) {
        std::thread::sleep(Duration::from_millis(10));
    }
    say("the end");
}

/// The counts' line, said `at` a save of the list, the end, or the
/// diagnostics report.
fn say(at: &str) {
    let refused = {
        let refused = REFUSED.lock().unwrap_or_else(|e| e.into_inner());
        let n: u64 = refused.values().sum();
        let codes: Vec<String> = refused.iter().map(|(code, n)| format!("{n} with {:#x}", *code as u32)).collect();
        if codes.is_empty() { "0".to_owned() } else { format!("{n} ({})", codes.join(", ")) }
    };
    let by_kind = |timed: &[Timed; 3]| {
        KINDS.iter().zip(timed).map(|(kind, t)| format!("{kind} {}", t.text())).collect::<Vec<_>>().join("; ")
    };
    let blob_mb = KINDS
        .iter()
        .zip(&COUNTS.blob_bytes)
        .map(|(kind, b)| format!("{kind} {:.0}", b.load(Relaxed) as f64 / 1e6))
        .collect::<Vec<_>>()
        .join("; ");
    let loaded: u64 = COUNTS.with_blob.iter().map(Timed::n).sum();
    let made: u64 = COUNTS.without.iter().map(Timed::n).sum();
    tracing::debug!(
        at,
        loaded_with_blob = loaded,
        made_without = made,
        no_entry = COUNTS.absent.load(Relaxed),
        damaged = COUNTS.damaged.load(Relaxed),
        refused = %refused,
        written = COUNTS.written.load(Relaxed),
        written_mb = format_args!("{:.1}", COUNTS.written_bytes.load(Relaxed) as f64 / 1e6),
        write_failed = COUNTS.write_failed.load(Relaxed),
        no_blob_from_host = COUNTS.blob_failed.load(Relaxed),
        queue_now = COUNTS.queue.load(Relaxed),
        queue_peak = COUNTS.queue_peak.load(Relaxed),
        writes = %COUNTS.write.text(),
        get_cached_blob = %COUNTS.get_blob.text(),
        reads = %COUNTS.read.text(),
        create_with_blob = %by_kind(&COUNTS.with_blob),
        create_without = %by_kind(&COUNTS.without),
        blob_mb = %blob_mb,
        "pipeline blobs since the start: pipelines created with their blob and made without one (no entry \
         on disk, a damaged entry, or a blob the host refused, by result code), entries written by the writer \
         thread and their MB, its queue now and at most, and the times: writes, GetCachedBlob, reads, creation \
         with a blob and without by kind, and the MB of the blobs created with by kind"
    );
}

/// The diagnostics report's line (`copystat`).
#[cfg(feature = "diagnostics")]
pub(crate) fn report() {
    say("the diagnostics report");
}

fn is_hex_subdir(name: &std::ffi::OsStr) -> bool {
    let Some(s) = name.to_str() else { return false };
    s.len() == 2 && s.bytes().all(|b| b.is_ascii_hexdigit())
}

fn keep_loose_cache_files() -> bool {
    std::env::var("LARP_KEEP_LOOSE_CACHE")
        .ok()
        .is_some_and(|v| matches!(v.trim().to_ascii_lowercase().as_str(), "1" | "true" | "yes" | "on"))
}

fn pack_worker_count() -> usize {
    std::thread::available_parallelism()
        .map(|n| n.get())
        .unwrap_or(4)
        .clamp(4, 12)
}

fn parallel_remove_files(paths: &[PathBuf]) {
    if paths.is_empty() {
        return;
    }
    let workers = pack_worker_count().min(paths.len().max(1));
    if workers <= 1 || paths.len() < 32 {
        for p in paths {
            let _ = std::fs::remove_file(p);
        }
        return;
    }
    let chunk_size = paths.len().div_ceil(workers);
    std::thread::scope(|s| {
        for chunk in paths.chunks(chunk_size) {
            s.spawn(move || {
                for p in chunk {
                    let _ = std::fs::remove_file(p);
                }
            });
        }
    });
}

fn validate_loose_blob(path: &Path) -> Option<(Vec<u8>, [u8; 16])> {
    let bytes = std::fs::read(path).ok()?;
    let valid = bytes.len() > HEADER
        && &bytes[..8] == TAG
        && u64::from_le_bytes(bytes[8..16].try_into().unwrap_or_default()) == (bytes.len() - HEADER) as u64;
    if !valid {
        return None;
    }
    let payload = &bytes[HEADER..];
    let hash: [u8; 16] = blake3::hash(payload).as_bytes()[..16].try_into().unwrap_or_default();
    if hash != bytes[16..HEADER] {
        return None;
    }
    u32::try_from(payload.len()).ok()?;
    Some((payload.to_vec(), hash))
}

fn write_blob_index_atomic(
    dir: &Path,
    records: &mut [([u8; 16], u64, u32, [u8; 16])],
) -> anyhow::Result<()> {
    use std::io::{BufWriter, Write};
    records.sort_unstable_by_key(|r| r.0);
    let pid = std::process::id();
    let idx_tmp = dir.join(format!("{PACK_INDEX_FILE}.{pid}.tmp"));
    let idx_final = dir.join(PACK_INDEX_FILE);
    let mut idx_out = BufWriter::with_capacity(512 << 10, std::fs::File::create(&idx_tmp)?);
    idx_out.write_all(PACK_IDX_MAGIC)?;
    idx_out.write_all(&(records.len() as u64).to_le_bytes())?;
    for &(key, off, len, hash) in records.iter() {
        idx_out.write_all(&key)?;
        idx_out.write_all(&off.to_le_bytes())?;
        idx_out.write_all(&len.to_le_bytes())?;
        idx_out.write_all(&0u32.to_le_bytes())?;
        idx_out.write_all(&hash)?;
    }
    idx_out.flush()?;
    drop(idx_out);
    let _ = std::fs::remove_file(&idx_final);
    std::fs::rename(&idx_tmp, &idx_final)?;
    Ok(())
}

/// Validates and streams `keys` in bounded parallel chunks (keeping peak RAM small while saturating
/// NVMe random IOPS + CPU cores), returning `(written_bytes, skipped, successfully_packed_paths)`.
fn append_loose_blobs_parallel<W: std::io::Write>(
    keys: &[([u8; 16], PathBuf)],
    pak_out: &mut W,
    offset: &mut u64,
    records: &mut Vec<([u8; 16], u64, u32, [u8; 16])>,
) -> anyhow::Result<(u64, Vec<PathBuf>)> {
    const BATCH_SIZE: usize = 512;
    let workers = pack_worker_count();
    let mut skipped = 0u64;
    let mut packed_paths = Vec::with_capacity(keys.len());

    for batch in keys.chunks(BATCH_SIZE) {
        let validated: Vec<Option<([u8; 16], Vec<u8>, [u8; 16], PathBuf)>> = if batch.len() < 16 {
            batch
                .iter()
                .map(|(k, p)| validate_loose_blob(p).map(|(payload, hash)| (*k, payload, hash, p.clone())))
                .collect()
        } else {
            let chunk_len = batch.len().div_ceil(workers);
            std::thread::scope(|s| {
                let mut handles = Vec::new();
                for sub in batch.chunks(chunk_len) {
                    handles.push(s.spawn(move || {
                        sub.iter()
                            .map(|(k, p)| {
                                validate_loose_blob(p)
                                    .map(|(payload, hash)| (*k, payload, hash, p.clone()))
                            })
                            .collect::<Vec<_>>()
                    }));
                }
                let mut merged = Vec::with_capacity(batch.len());
                for h in handles {
                    if let Ok(part) = h.join() {
                        merged.extend(part);
                    }
                }
                merged
            })
        };

        for item in validated {
            let Some((key, payload, hash, path)) = item else {
                skipped += 1;
                continue;
            };
            let len = payload.len() as u32;
            pak_out.write_all(&payload)?;
            records.push((key, *offset, len, hash));
            *offset += u64::from(len);
            packed_paths.push(path);
        }
    }
    Ok((skipped, packed_paths))
}

fn pack_one_blob_dir(dir: &Path) -> anyhow::Result<(u64, u64, u64)> {
    use std::io::{BufWriter, Write};

    let existing = PackArchive::open(dir);
    let idx_mtime = std::fs::metadata(dir.join(PACK_INDEX_FILE))
        .and_then(|m| m.modified())
        .ok();

    // Scan 00..ff hex subdirectories in parallel so 60k+ loose entries are enumerated rapidly.
    let mut hex_dirs: Vec<(String, PathBuf)> = Vec::new();
    if let Ok(read_dir) = std::fs::read_dir(dir) {
        for sub in read_dir.flatten() {
            let sub_path = sub.path();
            if sub_path.is_dir() && is_hex_subdir(&sub.file_name()) {
                hex_dirs.push((sub.file_name().to_string_lossy().into_owned(), sub_path));
            }
        }
    }

    let workers = pack_worker_count();
    let scanned: Vec<([u8; 16], PathBuf, Option<std::time::SystemTime>)> = if hex_dirs.len() >= 16 {
        let chunk_len = hex_dirs.len().div_ceil(workers);
        std::thread::scope(|s| {
            let mut handles = Vec::new();
            for chunk in hex_dirs.chunks(chunk_len) {
                handles.push(s.spawn(move || {
                    let mut local = Vec::new();
                    for (prefix, sub_path) in chunk {
                        if let Ok(files) = std::fs::read_dir(sub_path) {
                            for entry in files.flatten() {
                                let Ok(ft) = entry.file_type() else { continue };
                                if !ft.is_file() {
                                    continue;
                                }
                                let rest = entry.file_name().to_string_lossy().into_owned();
                                let full_hex = format!("{prefix}{rest}");
                                if let Some(key) = parse_key16(&full_hex) {
                                    let mtime = if idx_mtime.is_some() {
                                        entry.metadata().and_then(|m| m.modified()).ok()
                                    } else {
                                        None
                                    };
                                    local.push((key, entry.path(), mtime));
                                }
                            }
                        }
                    }
                    local
                }));
            }
            let mut all = Vec::new();
            for h in handles {
                if let Ok(part) = h.join() {
                    all.extend(part);
                }
            }
            all
        })
    } else {
        let mut all = Vec::new();
        for (prefix, sub_path) in &hex_dirs {
            if let Ok(files) = std::fs::read_dir(sub_path) {
                for entry in files.flatten() {
                    let Ok(ft) = entry.file_type() else { continue };
                    if !ft.is_file() {
                        continue;
                    }
                    let rest = entry.file_name().to_string_lossy().into_owned();
                    let full_hex = format!("{prefix}{rest}");
                    if let Some(key) = parse_key16(&full_hex) {
                        let mtime = if idx_mtime.is_some() {
                            entry.metadata().and_then(|m| m.modified()).ok()
                        } else {
                            None
                        };
                        all.push((key, entry.path(), mtime));
                    }
                }
            }
        }
        all
    };

    if scanned.is_empty() && existing.is_none() {
        return Ok((0, 0, 0));
    }

    let mut already_packed_paths: Vec<PathBuf> = Vec::new();
    let mut to_pack: HashMap<[u8; 16], PathBuf> = HashMap::new();
    let mut has_overwrite = false;

    for (key, path, mtime) in scanned {
        if let Some(old) = &existing {
            if old.entries.contains_key(&key) {
                let is_newer = match (mtime, idx_mtime) {
                    (Some(fm), Some(im)) => fm > im,
                    _ => false,
                };
                if !is_newer {
                    already_packed_paths.push(path);
                    continue;
                }
                has_overwrite = true;
            }
        }
        to_pack.insert(key, path);
    }

    let keep_loose = keep_loose_cache_files();

    // Fast-path 1: Everything is already safely inside `blobs.pak` + `blobs.idx` -> 0 bytes rewritten!
    if to_pack.is_empty() {
        if let Some(old) = existing {
            let count = old.entries.len() as u64;
            let total_bytes = old.data_len;
            drop(old);
            if !keep_loose && !already_packed_paths.is_empty() {
                parallel_remove_files(&already_packed_paths);
            }
            return Ok((count, total_bytes, 0));
        }
        return Ok((0, 0, 0));
    }

    let mut keys: Vec<([u8; 16], PathBuf)> = to_pack.into_iter().collect();
    keys.sort_unstable_by_key(|(k, _)| *k);

    let pak_final = dir.join(PACK_DATA_FILE);

    // Fast-path 2: O(delta) incremental append! Only new blobs are read, validated, and appended to
    // the end of `blobs.pak`, then only the compact `blobs.idx` is atomically replaced.
    if !has_overwrite
        && let Some(old) = existing
        && std::fs::metadata(&pak_final).is_ok_and(|m| m.len() == old.data_len)
    {
        let mut offset = old.data_len;
        let mut records: Vec<([u8; 16], u64, u32, [u8; 16])> = old
            .entries
            .iter()
            .map(|(&k, e)| (k, e.offset, e.len, e.hash))
            .collect();
        records.reserve(keys.len());
        // Release the read-only mmap before opening `blobs.pak` for append on Windows.
        drop(old);

        let pak_file = std::fs::OpenOptions::new().append(true).open(&pak_final)?;
        let mut pak_out = BufWriter::with_capacity(4 << 20, pak_file);
        let (skipped, packed_paths) =
            append_loose_blobs_parallel(&keys, &mut pak_out, &mut offset, &mut records)?;
        pak_out.flush()?;
        drop(pak_out);

        write_blob_index_atomic(dir, &mut records)?;
        if !keep_loose {
            parallel_remove_files(&packed_paths);
            parallel_remove_files(&already_packed_paths);
        }
        return Ok((records.len() as u64, offset, skipped));
    }

    // Full rebuild path (initial pack or overwritten/repaired loose entries): parallel read + 4 MiB write buffer.
    let existing = PackArchive::open(dir);
    let pid = std::process::id();
    let pak_tmp = dir.join(format!("{PACK_DATA_FILE}.{pid}.tmp"));
    let mut pak_out = BufWriter::with_capacity(4 << 20, std::fs::File::create(&pak_tmp)?);
    let mut records: Vec<([u8; 16], u64, u32, [u8; 16])> =
        Vec::with_capacity(keys.len() + existing.as_ref().map_or(0, |e| e.entries.len()));
    let mut offset = 0u64;
    let mut skipped = 0u64;

    if let Some(old) = &existing {
        let overwrite_set: std::collections::HashSet<[u8; 16]> = keys.iter().map(|(k, _)| *k).collect();
        let mut old_keys: Vec<[u8; 16]> = old
            .entries
            .keys()
            .copied()
            .filter(|k| !overwrite_set.contains(k))
            .collect();
        old_keys.sort_unstable();
        for key in old_keys {
            let entry = old.entries[&key];
            let slice_opt = old.mapped.as_ref().and_then(|m| m.slice(entry.offset, entry.len));
            if let Some(bytes) = slice_opt {
                if blake3::hash(bytes).as_bytes()[..16] != entry.hash {
                    skipped += 1;
                    continue;
                }
                pak_out.write_all(bytes)?;
                records.push((key, offset, entry.len, entry.hash));
                offset += u64::from(entry.len);
            } else {
                use std::os::windows::fs::FileExt;
                let bytes = std::fs::File::open(&old.data_path).ok().and_then(|f| {
                    let mut buf = vec![0u8; entry.len as usize];
                    let mut got = 0usize;
                    while got < buf.len() {
                        let n = f.seek_read(&mut buf[got..], entry.offset + got as u64).ok()?;
                        if n == 0 {
                            return None;
                        }
                        got += n;
                    }
                    Some(buf)
                });
                let Some(bytes) = bytes else {
                    skipped += 1;
                    continue;
                };
                if blake3::hash(&bytes).as_bytes()[..16] != entry.hash {
                    skipped += 1;
                    continue;
                }
                pak_out.write_all(&bytes)?;
                records.push((key, offset, entry.len, entry.hash));
                offset += u64::from(entry.len);
            }
        }
    }

    let (loose_skipped, packed_paths) =
        append_loose_blobs_parallel(&keys, &mut pak_out, &mut offset, &mut records)?;
    skipped += loose_skipped;
    pak_out.flush()?;
    drop(pak_out);
    // Drop prior mmap before replacing `blobs.pak` on Windows.
    drop(existing);

    let _ = std::fs::remove_file(&pak_final);
    std::fs::rename(&pak_tmp, &pak_final)?;
    write_blob_index_atomic(dir, &mut records)?;

    if !keep_loose {
        parallel_remove_files(&packed_paths);
        parallel_remove_files(&already_packed_paths);
    }

    Ok((records.len() as u64, offset, skipped))
}

/// Packs loose `VICBLOB1` pipeline blob files under `dir` (either a `pipelines/`
/// root containing `blobs*` subdirectories, or a single `blobs*` directory) into
/// single-file `blobs.pak` + `blobs.idx` archives atomically without deleting
/// existing loose files.
pub fn pack_cache_dir(dir: &Path) -> anyhow::Result<String> {
    if !dir.is_dir() {
        return Ok(format!("pipelines: {} not found (nothing to pack)", dir.display()));
    }
    let mut targets: Vec<PathBuf> = Vec::new();
    let has_direct_hex = std::fs::read_dir(dir)
        .ok()
        .is_some_and(|rd| rd.flatten().any(|e| e.path().is_dir() && is_hex_subdir(&e.file_name())));
    if has_direct_hex {
        targets.push(dir.to_path_buf());
    } else if let Ok(rd) = std::fs::read_dir(dir) {
        for entry in rd.flatten() {
            let p = entry.path();
            if p.is_dir() && entry.file_name().to_string_lossy().starts_with("blobs") {
                targets.push(p);
            }
        }
    }
    targets.sort();
    let (mut total_blobs, mut total_bytes, mut total_skipped, mut packed_dirs) = (0u64, 0u64, 0u64, 0usize);
    for target in &targets {
        let (n, bytes, skipped) = pack_one_blob_dir(target)?;
        if n > 0 {
            packed_dirs += 1;
            total_blobs += n;
            total_bytes += bytes;
            total_skipped += skipped;
        }
    }
    Ok(format!(
        "pipelines: packed {total_blobs} blobs ({:.1} MiB, {total_skipped} skipped) across {packed_dirs} dir(s) into blobs.pak",
        total_bytes as f64 / (1024.0 * 1024.0)
    ))
}

#[cfg(test)]
mod zero_copy_tests {
    use super::*;
    use std::time::{SystemTime, UNIX_EPOCH};
    use windows::Win32::Foundation::E_ABORT;

    fn temp_dir(tag: &str) -> PathBuf {
        let nanos = SystemTime::now().duration_since(UNIX_EPOCH).unwrap_or_default().as_nanos();
        let dir = std::env::temp_dir().join(format!("larp_blobs_{tag}_{}_{nanos}", std::process::id()));
        std::fs::create_dir_all(&dir).expect("create temp dir");
        dir
    }

    #[test]
    fn warming_skips_compute_pipeline_already_on_disk() {
        let root = temp_dir("warm_compute");
        let id = WindowsIdentity { adapter: [7u8; 32], driver: 42, pix: false, agility_sdk: 0 };
        let store = Store::new(&root, Scope::NativeWindows(Some(id)), RETAINED_MB_DEFAULT << 20);
        let key = "0123456789abcdef0123456789abcdef";
        let payload = b"compute-pso-blob-bytes";

        // Cold creation caches the compute blob in `pending` / on disk.
        let cold = pipeline_in(
            Some(&store),
            key,
            "compute",
            |_| Ok(Arc::<[u8]>::from(&payload[..])),
            |pso| Ok(pso.clone()),
        );
        assert!(cold.is_ok());
        assert!(store.on_disk(key));

        // Warming with `unless_on_disk(true, ...)` must skip compute PSOs in O(1) without calling `create`.
        let (res, skipped) = unless_on_disk(true, || {
            pipeline_in::<Arc<[u8]>>(
                Some(&store),
                key,
                "compute",
                |_| panic!("compute PSO already on disk must be skipped during WARMING"),
                |pso| Ok(pso.clone()),
            )
        });
        assert!(skipped);
        assert_eq!(res.unwrap_err().code(), E_ABORT);

        drop(store);
        let _ = std::fs::remove_dir_all(&root);
    }

    #[test]
    fn pack_archive_reads_zero_copy_mapped_slice() {
        let dir = temp_dir("mmap_zero_copy");
        let key = "fedcba9876543210fedcba9876543210";
        let payload = b"zero-copy-mapped-pipeline-blob-payload-0123456789";

        // Write a valid loose `VICBLOB1` entry and pack into `blobs.pak` + `blobs.idx`.
        let loose = path_of(&dir, key);
        std::fs::create_dir_all(loose.parent().unwrap()).unwrap();
        let mut raw = header(payload).to_vec();
        raw.extend_from_slice(payload);
        std::fs::write(&loose, &raw).unwrap();

        let (count, bytes, skipped) = pack_one_blob_dir(&dir).expect("pack");
        assert_eq!((count, bytes, skipped), (1, payload.len() as u64, 0));

        let pack = PackArchive::open(&dir).expect("open pack");
        let found = pack.read(key, true).expect("read mapped entry");
        match &found {
            Found::Mapped { pack: mapped, offset, len } => {
                assert_eq!(*len, payload.len());
                let slice: &[u8] = &found;
                assert_eq!(slice, payload);
                assert_eq!(found.as_bytes(), Some(&payload[..]));
                assert_eq!(found.as_ref(), payload);
                // Verify pointer points directly into `MappedPack::view` (zero heap copy).
                let expected_ptr = unsafe { mapped.view.add(*offset) };
                assert_eq!(slice.as_ptr(), expected_ptr);
                prefetch_virtual_memory(slice);
            }
            _ => panic!("expected Found::Mapped zero-copy slice from mmap blobs.pak"),
        }

        drop(found);
        drop(pack);
        let _ = std::fs::remove_dir_all(&dir);
    }

    #[test]
    fn pack_one_blob_dir_incremental_append_noop_and_cleanup() {
        let dir = temp_dir("incremental_append");
        let k1 = "00112233445566778899aabbccddeeff";
        let k2 = "ffeeddccbbaa99887766554433221100";
        let p1 = b"initial-packed-pipeline-blob-payload-1";
        let p2 = b"appended-incremental-pipeline-blob-payload-2";

        let l1 = path_of(&dir, k1);
        std::fs::create_dir_all(l1.parent().unwrap()).unwrap();
        let mut r1 = header(p1).to_vec();
        r1.extend_from_slice(p1);
        std::fs::write(&l1, &r1).unwrap();

        // 1. Initial full pack creates blobs.pak/blobs.idx and cleans up packed loose file.
        let (c1, b1, s1) = pack_one_blob_dir(&dir).expect("initial pack");
        assert_eq!((c1, b1, s1), (1, p1.len() as u64, 0));
        assert!(!l1.exists(), "packed loose blob should be removed after atomic commit");

        // 2. Immediate second pack is a no-op with identical count/size.
        let (c_noop, b_noop, s_noop) = pack_one_blob_dir(&dir).expect("noop pack");
        assert_eq!((c_noop, b_noop, s_noop), (1, p1.len() as u64, 0));

        // 3. Add one new loose blob -> O(delta) append preserves k1 and appends k2.
        let l2 = path_of(&dir, k2);
        std::fs::create_dir_all(l2.parent().unwrap()).unwrap();
        let mut r2 = header(p2).to_vec();
        r2.extend_from_slice(p2);
        std::fs::write(&l2, &r2).unwrap();

        let (c2, b2, s2) = pack_one_blob_dir(&dir).expect("incremental append");
        assert_eq!((c2, b2, s2), (2, (p1.len() + p2.len()) as u64, 0));
        assert!(!l2.exists(), "newly appended loose blob should be removed");

        let pack = PackArchive::open(&dir).expect("open appended pack");
        assert_eq!(pack.read(k1, true).unwrap().as_bytes(), Some(&p1[..]));
        assert_eq!(pack.read(k2, true).unwrap().as_bytes(), Some(&p2[..]));

        drop(pack);
        let _ = std::fs::remove_dir_all(&dir);
    }
}
