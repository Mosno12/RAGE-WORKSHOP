//! Native mod DLL/ASI loader and MFG Unlocker loader for `larp`.
//!
//! - `LARP_MFG_UNLOCKER=1` (or `true`/`on`) or `LARP_MFG_UNLOCKER_DLL=<path>`: enables the
//!   built-in native MFG unlocker (`2x`–`6x` on RTX 40 Ada / RTX 50 Blackwell) and also loads
//!   an external MFG Unlocker DLL (`winmm.dll` or `MFGUnlocker.dll`) before the D3D12 device or
//!   Streamline initializes when present (picking Streamline automatically if external proxy +
//!   Streamline files exist on RTX 30/20-series GPUs via `fg_choice`).
//! - Built-in `mods\` loader: loads every `.dll` / `.asi` in `<larp-root>\mods`, `<exe-dir>\mods`,
//!   and `%LOCALAPPDATA%\larp\mods` (deduplicated by filename). Set `LARP_NO_MODS=1` to disable.
//!   The `.asi` files beside `ViceHook.dll` are left to ViceHook, which loads them itself,
//!   once it has loaded; if it fails to load, larp loads them as without it.
//! - A `winmm.dll` proxy beside `larp.exe`: `winmm.dll` is delay-loaded (`build.rs`), so it is
//!   loaded here, first, by its full path, instead of while Windows starts the process (the
//!   log and the run summary say which `winmm.dll` was loaded and from where).
//! - `LARP_HOST_NAME=<file name>` (`host_name`): the main module goes by that name while all of
//!   the above load, for mods that only start in a host program they know.

use std::collections::HashSet;
use std::io::Write;
use std::path::{Path, PathBuf};
use std::sync::OnceLock;

/// Non-system `winmm.dll` proxy loaded beside `larp.exe` by [`load_winmm`].
static WINMM_PROXY: OnceLock<PathBuf> = OnceLock::new();

#[cfg(windows)]
fn load_library(path: &Path) -> Result<(), u32> {
    use std::os::windows::ffi::OsStrExt;
    use windows_sys::Win32::Foundation::GetLastError;
    use windows_sys::Win32::System::LibraryLoader::LoadLibraryW;

    let wide: Vec<u16> = path.as_os_str().encode_wide().chain(std::iter::once(0)).collect();
    // SAFETY: NUL-terminated UTF-16 path.
    let handle = unsafe { LoadLibraryW(wide.as_ptr()) };
    if handle.is_null() {
        Err(unsafe { GetLastError() })
    } else {
        Ok(())
    }
}

#[cfg(not(windows))]
fn load_library(_path: &Path) -> Result<(), u32> {
    Err(0)
}

/// Whether an external MFG Unlocker DLL was loaded.
#[allow(dead_code)]
pub fn mfg_loaded() -> bool {
    larp_hle::mfg::external_loaded()
}

/// Whether MFG Unlocker is asked for: `LARP_MFG_UNLOCKER=1`/`true`/`on` (the
/// environment's, or the settings menu's start option) or
/// `LARP_MFG_UNLOCKER_DLL`.
fn mfg_asked() -> bool {
    larp_core::config::env_path("LARP_MFG_UNLOCKER_DLL").is_some() || larp_hle::mfg::enabled()
}

/// Where an external MFG Unlocker DLL (`winmm.dll` or `MFGUnlocker.dll`) is
/// looked for, in order: `LARP_MFG_UNLOCKER_DLL` alone when set, else the
/// `mfg` folders, falling back to a `winmm.dll` proxy beside `larp.exe`.
fn mfg_candidates() -> Vec<PathBuf> {
    if let Some(explicit) = larp_core::config::env_path("LARP_MFG_UNLOCKER_DLL") {
        return vec![explicit];
    }
    let mut dirs = Vec::new();
    let mut bin_winmm = None;
    if let Ok(exe) = std::env::current_exe() {
        if let Some(bin_dir) = exe.parent() {
            dirs.push(bin_dir.join("mfg"));
            if let Some(root) = bin_dir.parent() {
                dirs.push(root.join("mfg"));
            }
            bin_winmm = Some(bin_dir.join("winmm.dll"));
        }
    }
    if let Some(local) = std::env::var_os("LOCALAPPDATA").map(PathBuf::from) {
        dirs.push(local.join("larp").join("mfg"));
        dirs.push(local.join("larp").join("mfg-unlocker"));
        dirs.push(local.join("darner").join("mfg"));
        // Darner's packaged layout uses `mfg-unlocker\` (not only `mfg\`).
        dirs.push(local.join("darner").join("mfg-unlocker"));
    }
    let mut candidates: Vec<PathBuf> = dirs
        .into_iter()
        .flat_map(|dir| [dir.join("winmm.dll"), dir.join("MFGUnlocker.dll")])
        .collect();
    if let Some(beside) = bin_winmm {
        candidates.push(beside);
    }
    candidates
}

/// What MFG Unlocker needs that is not there.
#[derive(Debug, Clone, Copy, PartialEq, Eq)]
enum Missing {
    /// Streamline's files (`larp_hle::slfg::find_runtime`).
    Streamline,
    /// The unlocker's own `winmm.dll`.
    Proxy,
    Both,
}

/// What is done about the frame generation backend at the start.
#[derive(Debug, Clone, Copy, PartialEq, Eq)]
struct FgChoice {
    /// The Streamline backend is picked for the unlocker
    /// (`larp_hle::slfg::prefer`); else the backend is as without it.
    streamline: bool,
    /// What the one warning is of, if there is one.
    warn: Option<Missing>,
}

/// The frame generation backend with MFG Unlocker. The unlocker lets DLSS
/// frame generation through only once Streamline has started; on larp's own
/// NGX path it refuses every creation (`0xBAD00001`). So with the unlocker
/// asked for (`unlocker`), no backend named by the user (`backend_named`:
/// `LARP_FG_BACKEND` is set), Streamline's files found (`streamline`) and
/// the unlocker's `winmm.dll` found (`proxy`), Streamline is picked. A
/// backend the user named stands; without the unlocker nothing is done.
/// Whatever is missing is warned of once and the backend left as it was.
fn fg_choice(unlocker: bool, backend_named: bool, streamline: bool, proxy: bool) -> FgChoice {
    let leave = |warn| FgChoice { streamline: false, warn };
    if !unlocker {
        return leave(None);
    }
    if backend_named {
        // Streamline's own start says what it misses.
        return leave((!proxy).then_some(Missing::Proxy));
    }
    match (streamline, proxy) {
        (true, true) => FgChoice { streamline: true, warn: None },
        (false, true) => leave(Some(Missing::Streamline)),
        (true, false) => leave(Some(Missing::Proxy)),
        (false, false) => leave(Some(Missing::Both)),
    }
}

fn folders(paths: &[PathBuf]) -> String {
    let shown: Vec<String> = paths.iter().map(|p| p.display().to_string()).collect();
    if shown.is_empty() { "no folder".to_owned() } else { shown.join(", ") }
}

/// The one warning of [`fg_choice`]: each file missing, where it was looked
/// for and what follows, then what to do on a line of its own. `streamline` is what
/// `larp_hle::slfg::find_runtime` missed, `proxy` every path tried for the
/// unlocker's `winmm.dll`.
fn fg_warning(missing: Missing, streamline: Option<&larp_hle::slfg::MissingFile>, proxy: &[PathBuf]) -> String {
    let mut lines = Vec::new();
    if matches!(missing, Missing::Proxy | Missing::Both) {
        lines.push(format!(
            "MFG Unlocker: its winmm.dll was not found (looked for: {}), so it is not loaded",
            folders(proxy)
        ));
        lines.push("put it in the mfg folder beside larp.exe, or set LARP_MFG_UNLOCKER_DLL to the file".to_owned());
    }
    if matches!(missing, Missing::Streamline | Missing::Both) {
        let nowhere: &[PathBuf] = &[];
        let (file, searched) = streamline.map_or(("sl.interposer.dll", nowhere), |m| (m.file, m.searched.as_slice()));
        lines.push(format!(
            "MFG Unlocker: Streamline's {file} was not found (looked in: {}), so frame generation stays on the ngx \
             backend, where the unlocker refuses DLSS frame generation",
            folders(searched)
        ));
        lines.push(
            "put sl.interposer.dll, sl.common.dll, sl.dlss_g.dll, sl.reflex.dll and sl.pcl.dll in the streamline \
             folder beside larp.exe, or set LARP_STREAMLINE_DIR to their folder"
                .to_owned(),
        );
    }
    lines.join("\n  ")
}

fn should_use_builtin_unlocker(has_dll: bool, explicit_dll: bool, arch: larp_hle::mfg::Arch) -> bool {
    !has_dll && !explicit_dll && arch != larp_hle::mfg::Arch::AmpereTuring
}

/// Loads MFG Unlocker before D3D12 / Streamline initialization when
/// requested, and picks the frame generation backend it works with
/// ([`fg_choice`]).
pub fn load_mfg() {
    if !mfg_asked() {
        return;
    }
    let explicit_dll = larp_core::config::env_path("LARP_MFG_UNLOCKER_DLL").is_some();
    let searched = mfg_candidates();
    let dll = searched.iter().find(|p| p.is_file()).cloned();
    let beside_proxy = (!explicit_dll).then(|| WINMM_PROXY.get().cloned()).flatten();
    let arch = larp_hle::mfg::arch();
    if should_use_builtin_unlocker(dll.is_some() || beside_proxy.is_some(), explicit_dll, arch) {
        tracing::info!(
            ?arch,
            "LARP_MFG_UNLOCKER=1: built-in native MFG unlocker active (no external mfg\\winmm.dll needed on RTX 40/50)"
        );
        return;
    }
    let backend_named = std::env::var_os("LARP_FG_BACKEND").is_some_and(|v| !v.to_string_lossy().trim().is_empty());
    let streamline = larp_hle::slfg::find_runtime();
    let has_proxy = dll.is_some() || beside_proxy.is_some();
    let choice = fg_choice(true, backend_named, streamline.is_ok(), has_proxy);
    if let Some(missing) = choice.warn {
        tracing::warn!("{}", fg_warning(missing, streamline.as_ref().err(), &searched));
    }
    let already_loaded_beside = beside_proxy.as_ref().is_some_and(|proxy| {
        dll.as_ref().is_none_or(|d| {
            d.to_string_lossy()
                .eq_ignore_ascii_case(&proxy.to_string_lossy())
        })
    });
    if already_loaded_beside
        && let Some(proxy) = beside_proxy
    {
        larp_hle::mfg::set_external_loaded(true);
        if choice.streamline
            && let Ok(dir) = &streamline
        {
            larp_hle::slfg::prefer();
            tracing::info!(
                streamline = %dir.display(),
                "frame generation: Streamline backend picked for MFG Unlocker (LARP_FG_BACKEND is not set)"
            );
        }
        tracing::info!(
            path = %proxy.display(),
            "MFG Unlocker active via winmm.dll proxy already loaded beside larp.exe (Backspace opens its menu)"
        );
        let _ = writeln!(
            std::io::stderr(),
            "MFG Unlocker active ({}). Backspace opens its menu.",
            proxy.display()
        );
        warn_ampere_external_unlocker_dlss();
        return;
    }
    let Some(dll) = dll else { return };
    if streamline.is_err() && !backend_named {
        tracing::warn!(
            path = %dll.display(),
            "MFG Unlocker DLL not loaded because Streamline runtime is missing (avoids 0xBAD00001 on NGX)"
        );
        return;
    }
    match load_library(&dll) {
        Ok(()) => {
            larp_hle::mfg::set_external_loaded(true);
            if choice.streamline
                && let Ok(dir) = &streamline
            {
                larp_hle::slfg::prefer();
                tracing::info!(
                    streamline = %dir.display(),
                    "frame generation: Streamline backend picked for MFG Unlocker (LARP_FG_BACKEND is not set)"
                );
            }
            tracing::info!(path = %dll.display(), "MFG Unlocker loaded (Backspace opens its menu)");
            let _ = writeln!(
                std::io::stderr(),
                "MFG Unlocker loaded ({}). Backspace opens its menu.",
                dll.display()
            );
            warn_ampere_external_unlocker_dlss();
        }
        Err(code) => {
            tracing::warn!(path = %dll.display(), error = code, "MFG Unlocker failed to load");
            let _ = writeln!(
                std::io::stderr(),
                "MFG Unlocker did not load (Windows error {code}): running without it."
            );
        }
    }
}

/// External MFG Unlocker detours NGX; on Ampere/Turing that often breaks larp's
/// direct DLSS SuperSampling init (`0xBAD00004`) while Streamline FG still works
/// (#818, #1080). Ada/Blackwell use the built-in unlocker path above and skip this.
fn warn_ampere_external_unlocker_dlss() {
    if !matches!(larp_hle::mfg::arch(), larp_hle::mfg::Arch::AmpereTuring) {
        return;
    }
    tracing::warn!(
        "MFG Unlocker (external): on RTX 20/30 the unlocker's NGX detours often make larp's DLSS \
         upscaler fail with 0xBAD00004; Streamline frame generation still works. For DLSS \
         SuperSampling without that error, unset LARP_MFG_UNLOCKER or remove the unlocker DLL \
         (see #818 / #1080)."
    );
}

/// Plugin hosts that load every `.asi` in their own folder themselves (lowercase
/// file names). ViceHook's `loadPlugins` loads each `*.asi` beside `ViceHook.dll`
/// from a copy in `%TEMP%`, so that Insert can reload them.
const ASI_HOSTS: &[&str] = &["vicehook.dll"];

/// What happened to one mod file in [`load_folders`].
#[derive(Debug, PartialEq, Eq)]
enum ModEvent {
    /// larp loaded it.
    Loaded(PathBuf),
    /// larp's `LoadLibraryW` failed with this Windows error.
    Failed(PathBuf, u32),
    /// An `.asi` beside a plugin host ([`ASI_HOSTS`]) that larp loaded: the
    /// host loads it. Loaded by larp as well, it would run twice (once from the
    /// mods folder, once from the host's copy), or fail with error 126 when it
    /// sorts before the host DLL it imports.
    LeftToHost { asi: PathBuf, host: PathBuf },
}

fn has_ext(path: &Path, ext: &str) -> bool {
    path.extension().is_some_and(|e| e.eq_ignore_ascii_case(ext))
}

fn file_stem(path: &Path) -> String {
    path.file_stem().map(|n| n.to_string_lossy().into_owned()).unwrap_or_default()
}

/// Loads the mods of `folders` (each one's `.dll` and `.asi` files, the
/// folders in search order) with `load`, by file name within a folder, a file
/// name already seen in an earlier folder skipped, and tells `event` what
/// happened to each. In a folder with a plugin host larp loads (one that is
/// not a duplicate of a host in an earlier folder), the `.asi` files wait for
/// the host's result: left to the host once it has loaded, else loaded by
/// larp after it, as without a host.
fn load_folders(
    folders: Vec<Vec<PathBuf>>,
    mut load: impl FnMut(&Path) -> Result<(), u32>,
    mut event: impl FnMut(ModEvent),
) {
    let lower = |p: &Path| p.file_name().map(|n| n.to_string_lossy().to_ascii_lowercase());
    let mut seen: HashSet<String> = HashSet::new();
    let mut load_one = |path: PathBuf, event: &mut dyn FnMut(ModEvent)| -> bool {
        match load(&path) {
            Ok(()) => {
                event(ModEvent::Loaded(path));
                true
            }
            Err(code) => {
                event(ModEvent::Failed(path, code));
                false
            }
        }
    };
    for mut files in folders {
        files.sort();
        let host = files
            .iter()
            .find(|p| lower(p).is_some_and(|n| ASI_HOSTS.contains(&n.as_str()) && !seen.contains(&n)))
            .cloned();
        let mut waiting: Vec<PathBuf> = Vec::new();
        let mut host_loaded = false;
        for path in files {
            let Some(name) = lower(&path) else { continue };
            if !seen.insert(name) {
                continue;
            }
            if host.is_some() && has_ext(&path, "asi") {
                waiting.push(path);
            } else if host.as_ref() == Some(&path) {
                host_loaded = load_one(path, &mut event);
            } else {
                load_one(path, &mut event);
            }
        }
        for asi in waiting {
            match &host {
                Some(host) if host_loaded => event(ModEvent::LeftToHost { asi, host: host.clone() }),
                _ => {
                    load_one(asi, &mut event);
                }
            }
        }
    }
}

/// Loads `.dll` and `.asi` mods from `<larp-root>\mods`, `<exe-dir>\mods`, and
/// `%LOCALAPPDATA%\larp\mods` ([`load_folders`]).
pub fn load_mods() {
    if std::env::var("LARP_NO_MODS").is_ok_and(|v| v.trim() == "1") {
        return;
    }
    let mut dirs = Vec::new();
    if let Ok(exe) = std::env::current_exe() {
        if let Some(bin_dir) = exe.parent() {
            if let Some(root) = bin_dir.parent() {
                dirs.push(root.join("mods"));
            }
            dirs.push(bin_dir.join("mods"));
        }
    }
    if let Some(local) = std::env::var_os("LOCALAPPDATA").map(PathBuf::from) {
        dirs.push(local.join("larp").join("mods"));
    }

    let folders: Vec<Vec<PathBuf>> = dirs
        .iter()
        .filter_map(|dir| std::fs::read_dir(dir).ok())
        .map(|entries| {
            entries
                .flatten()
                .map(|e| e.path())
                .filter(|p| p.is_file() && (has_ext(p, "dll") || has_ext(p, "asi")))
                .collect()
        })
        .collect();

    load_folders(folders, load_library, |event| match event {
        ModEvent::Loaded(dll) => {
            let name = file_stem(&dll);
            tracing::info!(mod_name = %name, path = %dll.display(), "mod loaded");
            let _ = writeln!(std::io::stderr(), "Mod {name} loaded ({}).", dll.display());
        }
        ModEvent::Failed(dll, code) => {
            let name = file_stem(&dll);
            tracing::warn!(mod_name = %name, path = %dll.display(), error = code, "mod failed to load");
            let _ = writeln!(
                std::io::stderr(),
                "Mod {name} did not load (Windows error {code}): running without it."
            );
        }
        ModEvent::LeftToHost { asi, host } => {
            let name = file_stem(&asi);
            let host_file = host.file_name().unwrap_or_default().to_string_lossy();
            tracing::info!(
                mod_name = %name,
                path = %asi.display(),
                host = %host.display(),
                "mod left to its plugin host"
            );
            let _ = writeln!(
                std::io::stderr(),
                "Mod {name}: left to {host_file}, which loads the .asi files beside it."
            );
        }
    });
}

/// Loads MFG Unlocker, `winmm.dll` (a proxy beside `larp.exe`, else Windows'
/// own), any `xinput1_4.dll` proxy beside `larp.exe` (such as VISE), and `mods\`,
/// in that order. `host` (from `host_name::apply`, called before anything else
/// that can load a mod) is dropped, and the main module's real name back, when
/// they are loaded.
pub fn load_all(host: crate::host_name::Guard) {
    load_mfg();
    load_winmm(host.shown_as());
    load_xinput_proxy(host.shown_as());
    load_mods();
    drop(host);
}

/// Loads an `xinput1_4.dll` proxy sitting beside `larp.exe` (for example VISE's
/// `xinput1_4.dll` -> `vise_core.dll` loader) only during `--execute` runs.
/// Because `larp-hle::gameinput` loads `xinput1_4.dll` dynamically rather than
/// statically importing it, CLI-only commands (`pack-cache`, `zip-logs`, `config`)
/// never trigger `xinput1_4.dll` / `vise_core.dll` or overwrite `vise.log`.
#[cfg(windows)]
fn load_xinput_proxy(host_name: Option<&str>) {
    if std::env::var("LARP_NO_MODS").is_ok_and(|v| v.trim() == "1") {
        return;
    }
    let Some(beside) = std::env::current_exe()
        .ok()
        .and_then(|exe| exe.parent().map(|d| d.join("xinput1_4.dll")))
        .filter(|p| p.is_file())
    else {
        return;
    };
    let host = host_name.map_or("real name".to_owned(), |n| format!("shown as {n}"));
    match load_library(&beside) {
        Ok(()) => {
            tracing::info!(path = %beside.display(), host = %host, "xinput1_4.dll proxy loaded");
            let _ = writeln!(
                std::io::stdout(),
                "mods           xinput1_4.dll: {} (proxy beside larp); program {host} while it loaded",
                beside.display()
            );
        }
        Err(code) => {
            tracing::warn!(
                path = %beside.display(),
                error = code,
                "xinput1_4.dll proxy beside larp.exe failed to load"
            );
        }
    }
}

#[cfg(not(windows))]
fn load_xinput_proxy(_host_name: Option<&str>) {}

/// A `mov r64, gs:[0x58]` site inside `vise_core.dll` that reads `tls_array[0]`
/// for the title's static TLS block (`+0x1454` in `read_title_tls_thunk` or
/// `+0x1478` in `script_handler_probe_thunk`).
#[derive(Debug, Clone, Copy, PartialEq, Eq)]
struct ViseTlsSite {
    /// Offset of the 9-byte `mov r64, gs:[0x58]` inside the section slice.
    offset: usize,
    /// Destination 64-bit register number (`0..16`, never RSP `4`).
    reg: u8,
    /// Title TLS field offset matched (`0x1454` or `0x1478`).
    tls_field: u32,
}

/// Checks whether `slice` starts with a bare `mov dst_r64, [src_reg]`
/// (slot-0 TLS load without any scaled index register like `[rax + rdx*8]`).
fn is_slot0_load_from(slice: &[u8], src_reg: u8) -> bool {
    if slice.len() < 3 {
        return false;
    }
    let rex = slice[0];
    if rex & 0xF8 != 0x48 {
        return false;
    }
    let rex_b = (rex & 1) != 0;
    if rex_b != (src_reg >= 8) {
        return false;
    }
    if slice[1] != 0x8B {
        return false;
    }
    let modrm = slice[2];
    let low = src_reg & 7;
    match low {
        // `[rsp]` / `[r12]` requires SIB byte `0x24` (scale=1, index=none, base=4).
        4 => slice.len() >= 4 && (modrm & 0xC7) == 0x04 && slice[3] == 0x24,
        // `[rbp]` / `[r13]` uses mod=01 + disp8=0 (mod=00 is RIP-relative).
        5 => slice.len() >= 4 && (modrm & 0xC7) == 0x45 && slice[3] == 0x00,
        _ => (modrm & 0xC7) == low,
    }
}

/// Scans an executable section of `vise_core.dll` for `mov r64, gs:[0x58]`
/// instructions that load `tls_array[0]` (bare `[reg]`) and reference the title's
/// TLS thread-id (`+0x1454`) or script-handler (`+0x1478`) offsets nearby.
///
/// VISE's own C++ `thread_local` accesses index `gs:[0x58]` with a SIB scaled
/// register (`[rax + rcx*8]` / `[rax + rdx*8]`) and never dereference bare
/// `[reg]`, so they are never matched.
fn find_vise_tls_sites(code: &[u8]) -> Vec<ViseTlsSite> {
    const LOAD_LEN: usize = 9;
    const SLOT0_WINDOW: usize = 20;
    const FIELD_WINDOW: usize = 128;
    const FIELD_TLS_ID: [u8; 4] = 0x1454u32.to_le_bytes();
    const FIELD_SCRIPT_HANDLER: [u8; 4] = 0x1478u32.to_le_bytes();

    let mut sites = Vec::new();
    let mut i = 0;
    while i + LOAD_LEN <= code.len() {
        let c = &code[i..i + LOAD_LEN];
        let rex = c[1];
        if c[0] == 0x65
            && (rex == 0x48 || rex == 0x4C)
            && c[2] == 0x8B
            && (c[3] & 0xC7) == 0x04
            && c[4..9] == [0x25, 0x58, 0, 0, 0]
        {
            let reg = ((c[3] >> 3) & 7) | if rex & 4 != 0 { 8 } else { 0 };
            if reg != 4 {
                let after = &code[i + LOAD_LEN..code.len().min(i + LOAD_LEN + SLOT0_WINDOW)];
                let has_slot0 = (0..after.len()).any(|off| is_slot0_load_from(&after[off..], reg));
                if has_slot0 {
                    let field_span = &code[i + LOAD_LEN..code.len().min(i + FIELD_WINDOW)];
                    let tls_field = if field_span.windows(4).any(|w| w == FIELD_TLS_ID) {
                        Some(0x1454)
                    } else if field_span.windows(4).any(|w| w == FIELD_SCRIPT_HANDLER) {
                        Some(0x1478)
                    } else {
                        None
                    };
                    if let Some(tls_field) = tls_field {
                        sites.push(ViseTlsSite { offset: i, reg, tls_field });
                        i += LOAD_LEN;
                        continue;
                    }
                }
            }
        }
        i += 1;
    }
    sites
}

/// Emits a null-safe register thunk:
/// `mov r64, gs:[0x58]; test r64, r64; jz +lea_len; lea r64, [r64 + slot*8]; ret`.
fn build_vise_tls_thunk(reg: u8, title_slot: u32) -> Vec<u8> {
    let r = reg >> 3;
    let low = reg & 7;
    let disp = (title_slot * 8).to_le_bytes();
    let lea_len: u8 = if low == 4 { 8 } else { 7 };
    let mut code = Vec::with_capacity(24);
    // mov r64, gs:[0x58]
    code.extend([0x65, 0x48 | (r << 2), 0x8B, (low << 3) | 4, 0x25, 0x58, 0, 0, 0]);
    // test r64, r64
    code.extend([0x48 | (r << 2) | r, 0x85, 0xC0 | (low << 3) | low]);
    // jz +lea_len (preserves null pointer if ThreadLocalStoragePointer is 0)
    code.extend([0x74, lea_len]);
    // lea r64, [r64 + title_slot * 8]
    code.extend([0x48 | (r << 2) | r, 0x8D, 0x80 | (low << 3) | low]);
    if low == 4 {
        code.push(0x24); // SIB for [r12 + disp32]
    }
    code.extend(disp);
    // ret
    code.push(0xC3);
    code
}

/// Patches `vise_core.dll` (whether already loaded via `xinput1_4.dll` or `mods\`,
/// or loaded later asynchronously by `xinput1_4.dll`'s bootstrap thread) so its
/// hardcoded `tls_array[0]` reads in `read_title_tls_thunk` (`+0x1454`) and
/// `script_handler_probe_thunk` (`+0x1478`) read `tls_array[title_slot]` instead.
#[cfg(windows)]
pub fn patch_vise_core_tls(title_slot: u32) {
    use std::sync::atomic::{AtomicU32, Ordering};
    use windows_sys::Win32::System::LibraryLoader::GetModuleHandleW;

    static TITLE_SLOT: AtomicU32 = AtomicU32::new(u32::MAX);
    TITLE_SLOT.store(title_slot, Ordering::Release);

    if title_slot == 0 {
        tracing::debug!("vise: title TLS index is 0; no vise_core.dll TLS patch needed");
        return;
    }

    const VISE_CORE: [u16; 14] = [
        b'v' as u16, b'i' as u16, b's' as u16, b'e' as u16, b'_' as u16, b'c' as u16,
        b'o' as u16, b'r' as u16, b'e' as u16, b'.' as u16, b'd' as u16, b'l' as u16,
        b'l' as u16, 0,
    ];
    // SAFETY: NUL-terminated UTF-16 DLL name.
    let module = unsafe { GetModuleHandleW(VISE_CORE.as_ptr()) };
    if !module.is_null() {
        // SAFETY: `module` is the live mapped base of `vise_core.dll`.
        unsafe { patch_vise_core_module(module as usize, title_slot) };
    }

    // Also register a one-shot ntdll DLL load notification so if `xinput1_4.dll`
    // spawns a background thread that loads `vise_core.dll` after this point,
    // it is patched the moment it maps into the process.
    register_vise_dll_watcher(&TITLE_SLOT);
}

#[cfg(not(windows))]
pub fn patch_vise_core_tls(_title_slot: u32) {}

#[cfg(windows)]
fn register_vise_dll_watcher(title_slot: &'static std::sync::atomic::AtomicU32) {
    use std::ffi::c_void;
    use std::sync::Once;
    use std::sync::atomic::Ordering;
    use windows_sys::Win32::System::LibraryLoader::{GetModuleHandleW, GetProcAddress};

    const LDR_DLL_NOTIFICATION_REASON_LOADED: u32 = 1;

    #[repr(C)]
    struct UnicodeString {
        length: u16,
        max_length: u16,
        buffer: *const u16,
    }

    #[repr(C)]
    struct LdrDllLoadedNotificationData {
        flags: u32,
        full_dll_name: *const UnicodeString,
        base_dll_name: *const UnicodeString,
        dll_base: *mut c_void,
        size_of_image: u32,
    }

    type LdrDllNotificationFn =
        unsafe extern "system" fn(u32, *const LdrDllLoadedNotificationData, *mut c_void);
    type LdrRegisterDllNotificationFn = unsafe extern "system" fn(
        u32,
        LdrDllNotificationFn,
        *mut c_void,
        *mut *mut c_void,
    ) -> i32;

    unsafe extern "system" fn on_dll_event(
        reason: u32,
        data: *const LdrDllLoadedNotificationData,
        context: *mut c_void,
    ) {
        if reason != LDR_DLL_NOTIFICATION_REASON_LOADED || data.is_null() || context.is_null() {
            return;
        }
        // SAFETY: ntdll provides a valid `LdrDllLoadedNotificationData` on load.
        let data = unsafe { &*data };
        if data.base_dll_name.is_null() || data.dll_base.is_null() {
            return;
        }
        // SAFETY: valid `UNICODE_STRING` describing the DLL basename.
        let base_name = unsafe { &*data.base_dll_name };
        if base_name.buffer.is_null() || base_name.length == 0 {
            return;
        }
        let units = usize::from(base_name.length / 2);
        // SAFETY: `buffer` holds `units` UTF-16 code units.
        let slice = unsafe { std::slice::from_raw_parts(base_name.buffer, units) };
        let is_vise_core = slice.len() == 13
            && slice
                .iter()
                .zip(b"vise_core.dll")
                .all(|(&w, &b)| w <= 0x7f && (w as u8).eq_ignore_ascii_case(&b));
        if !is_vise_core {
            return;
        }
        // SAFETY: `context` is `&TITLE_SLOT` with `'static` lifetime.
        let slot = unsafe { &*(context as *const std::sync::atomic::AtomicU32) }.load(Ordering::Acquire);
        if slot != 0 && slot != u32::MAX {
            // SAFETY: `data.dll_base` is the newly mapped `vise_core.dll`.
            unsafe { patch_vise_core_module(data.dll_base as usize, slot) };
        }
    }

    static REGISTERED: Once = Once::new();
    REGISTERED.call_once(|| {
        const NTDLL: [u16; 10] = [
            b'n' as u16, b't' as u16, b'd' as u16, b'l' as u16, b'l' as u16, b'.' as u16,
            b'd' as u16, b'l' as u16, b'l' as u16, 0,
        ];
        // SAFETY: `ntdll.dll` is always mapped in every Win32 process.
        let ntdll = unsafe { GetModuleHandleW(NTDLL.as_ptr()) };
        if ntdll.is_null() {
            return;
        }
        // SAFETY: valid module handle and NUL-terminated ASCII export name.
        let Some(proc) = (unsafe { GetProcAddress(ntdll, c"LdrRegisterDllNotification".as_ptr().cast()) }) else {
            return;
        };
        // SAFETY: matches Windows SDK `LdrRegisterDllNotification` prototype.
        let register: LdrRegisterDllNotificationFn = unsafe {
            std::mem::transmute::<unsafe extern "system" fn() -> isize, LdrRegisterDllNotificationFn>(proc)
        };
        let mut cookie: *mut c_void = std::ptr::null_mut();
        // SAFETY: `on_dll_event` and `title_slot` both live for `'static`.
        let status = unsafe {
            register(
                0,
                on_dll_event,
                (title_slot as *const std::sync::atomic::AtomicU32) as *mut c_void,
                &mut cookie,
            )
        };
        if status == 0 {
            tracing::debug!("vise: registered LdrRegisterDllNotification watcher for late-loaded vise_core.dll");
        }
    });
}

#[cfg(windows)]
unsafe fn patch_vise_core_module(base: usize, title_slot: u32) {
    use std::ffi::c_void;
    use std::sync::Mutex;

    const MEM_COMMIT: u32 = 0x0000_1000;
    const MEM_RESERVE: u32 = 0x0000_2000;
    const PAGE_READWRITE: u32 = 0x04;
    const PAGE_EXECUTE_READ: u32 = 0x20;
    const PAGE_EXECUTE_READWRITE: u32 = 0x40;

    #[link(name = "kernel32")]
    unsafe extern "system" {
        fn GetCurrentProcess() -> *mut c_void;
        fn VirtualAlloc(address: *const c_void, size: usize, alloc_type: u32, protect: u32) -> *mut c_void;
        fn VirtualProtect(address: *const c_void, size: usize, new_protect: u32, old_protect: *mut u32) -> i32;
        fn FlushInstructionCache(process: *mut c_void, base_address: *const c_void, size: usize) -> i32;
    }

    static PATCHED_BASES: Mutex<Vec<usize>> = Mutex::new(Vec::new());
    {
        let mut patched = PATCHED_BASES.lock().unwrap_or_else(|e| e.into_inner());
        if patched.contains(&base) {
            return;
        }
        patched.push(base);
    }

    // Parse PE32+ headers of `vise_core.dll` directly in memory.
    // SAFETY: `base` is a mapped PE image from `GetModuleHandleW` / `LdrRegisterDllNotification`.
    let dos_magic = unsafe { (base as *const u16).read_unaligned() };
    if dos_magic != 0x5A4D {
        return;
    }
    let e_lfanew = unsafe { ((base + 0x3C) as *const u32).read_unaligned() } as usize;
    if e_lfanew > 0x1000 {
        return;
    }
    let nt_sig = unsafe { ((base + e_lfanew) as *const u32).read_unaligned() };
    if nt_sig != 0x0000_4550 {
        return;
    }
    let num_sections = unsafe { ((base + e_lfanew + 6) as *const u16).read_unaligned() } as usize;
    let opt_size = unsafe { ((base + e_lfanew + 20) as *const u16).read_unaligned() } as usize;
    let opt_magic = unsafe { ((base + e_lfanew + 24) as *const u16).read_unaligned() };
    if opt_magic != 0x020B || opt_size < 0x40 {
        return;
    }
    let size_of_image = unsafe { ((base + e_lfanew + 24 + 56) as *const u32).read_unaligned() } as usize;
    let sec_table = base + e_lfanew + 24 + opt_size;

    const SCN_MEM_EXECUTE: u32 = 0x2000_0000;
    const THUNK_STRIDE: usize = 32;

    let mut matches: Vec<(usize, ViseTlsSite)> = Vec::new();
    for s in 0..num_sections {
        let hdr = sec_table + s * 40;
        let vsize = unsafe { ((hdr + 8) as *const u32).read_unaligned() } as usize;
        let vaddr = unsafe { ((hdr + 12) as *const u32).read_unaligned() } as usize;
        let chars = unsafe { ((hdr + 36) as *const u32).read_unaligned() };
        if chars & SCN_MEM_EXECUTE == 0 || vsize == 0 || vaddr + vsize > size_of_image {
            continue;
        }
        // SAFETY: executable section mapped inside `vise_core.dll`.
        let code = unsafe { std::slice::from_raw_parts((base + vaddr) as *const u8, vsize) };
        for site in find_vise_tls_sites(code) {
            matches.push((vaddr, site));
        }
    }

    if matches.is_empty() {
        tracing::warn!(
            base = format_args!("{base:#x}"),
            title_slot,
            "vise: vise_core.dll loaded, but no hardcoded tls_array[0] (+0x1454/+0x1478) sites matched"
        );
        return;
    }

    // Allocate one executable page within rel32 reach of `vise_core.dll` for per-register thunks.
    let granule = 0x1_0000usize;
    let above = (base + size_of_image).next_multiple_of(granule);
    let mut thunk_page: *mut u8 = std::ptr::null_mut();
    for k in 0..(1usize << 14) {
        for hint in [
            base.checked_sub(granule + k * granule),
            Some(above + k * granule),
        ] {
            let Some(hint) = hint else { continue };
            let p = unsafe {
                VirtualAlloc(
                    hint as *const c_void,
                    4096,
                    MEM_COMMIT | MEM_RESERVE,
                    PAGE_READWRITE,
                )
            };
            if !p.is_null() {
                thunk_page = p.cast();
                break;
            }
        }
        if !thunk_page.is_null() {
            break;
        }
    }
    if thunk_page.is_null() {
        tracing::warn!(
            base = format_args!("{base:#x}"),
            title_slot,
            "vise: could not allocate TLS thunk page within rel32 reach of vise_core.dll"
        );
        return;
    }

    for reg in 0..16u8 {
        if reg == 4 {
            continue;
        }
        let code = build_vise_tls_thunk(reg, title_slot);
        debug_assert!(code.len() <= THUNK_STRIDE);
        // SAFETY: `thunk_page` holds 4096 writable bytes (`16 * 32 = 512`).
        unsafe {
            std::ptr::copy_nonoverlapping(
                code.as_ptr(),
                thunk_page.add(usize::from(reg) * THUNK_STRIDE),
                code.len(),
            );
        }
    }
    let mut old = 0u32;
    if unsafe { VirtualProtect(thunk_page.cast(), 4096, PAGE_EXECUTE_READ, &mut old) } == 0 {
        tracing::warn!("vise: VirtualProtect(RX) on TLS thunk page failed");
        return;
    }
    unsafe {
        FlushInstructionCache(GetCurrentProcess(), thunk_page.cast(), 4096);
    }

    let thunk_base = thunk_page as usize;
    let mut patched_rvas = Vec::new();
    for (sec_rva, site) in matches {
        let rva = sec_rva + site.offset;
        let addr = base + rva;
        let target = thunk_base + usize::from(site.reg) * THUNK_STRIDE;
        let Ok(rel) = i32::try_from(target as i64 - (addr as i64 + 5)) else {
            tracing::warn!(rva = format_args!("{rva:#x}"), "vise: TLS thunk out of rel32 reach");
            continue;
        };
        let mut patch = [0u8; 9];
        patch[0] = 0xE8; // call rel32
        patch[1..5].copy_from_slice(&rel.to_le_bytes());
        patch[5..9].copy_from_slice(&[0x0F, 0x1F, 0x40, 0x00]); // 4-byte NOP

        let mut prev = 0u32;
        if unsafe { VirtualProtect(addr as *const c_void, 9, PAGE_EXECUTE_READWRITE, &mut prev) } == 0 {
            tracing::warn!(rva = format_args!("{rva:#x}"), "vise: VirtualProtect(RWX) failed");
            continue;
        }
        // SAFETY: page is RWX and `addr..addr+9` is the matched `mov r64, gs:[0x58]`.
        unsafe {
            std::ptr::copy_nonoverlapping(patch.as_ptr(), addr as *mut u8, 9);
            let _ = VirtualProtect(addr as *const c_void, 9, prev, &mut prev);
            let _ = FlushInstructionCache(GetCurrentProcess(), addr as *const c_void, 9);
        }
        patched_rvas.push(format!("{rva:#x}(r{},+{:#x})", site.reg, site.tls_field));
    }

    if !patched_rvas.is_empty() {
        let summary = patched_rvas.join(", ");
        tracing::info!(
            base = format_args!("{base:#x}"),
            title_slot,
            offset = format_args!("+{:#x}", title_slot * 8),
            sites = %summary,
            "vise: patched vise_core.dll hardcoded tls_array[0] reads to title TLS slot"
        );
        let _ = writeln!(
            std::io::stdout(),
            "mods           vise_core.dll: redirected title TLS slot 0 -> {title_slot} (+{:#x}) at {summary}",
            title_slot * 8
        );
    }
}

/// Loads (or finds) `winmm.dll` and says which one it is: the proxy beside
/// `larp.exe`, loaded by its full path, or Windows' own. Skips loading if
/// an external MFG Unlocker already loaded.
#[cfg(windows)]
fn load_winmm(host_name: Option<&str>) {
    use std::os::windows::ffi::OsStrExt;
    use windows_sys::Win32::System::LibraryLoader::{GetModuleFileNameW, GetModuleHandleW, LoadLibraryW};
    use windows_sys::Win32::System::SystemInformation::GetSystemDirectoryW;

    if larp_hle::mfg::external_loaded() {
        let name: Vec<u16> = "winmm.dll\0".encode_utf16().collect();
        // SAFETY: NUL-terminated name.
        let module = unsafe { GetModuleHandleW(name.as_ptr()) };
        if !module.is_null() {
            let mut path = [0u16; 520];
            // SAFETY: our own buffer and its length.
            let n = unsafe { GetModuleFileNameW(module, path.as_mut_ptr(), path.len() as u32) };
            let path = String::from_utf16_lossy(&path[..n as usize]);
            let host = host_name.map_or("real name".to_owned(), |n| format!("shown as {n}"));
            tracing::info!(path = %path, host = %host, "winmm.dll already loaded by MFG Unlocker");
            let _ = writeln!(
                std::io::stdout(),
                "mods           winmm.dll: {path} (MFG Unlocker, already loaded); program {host} while it loaded"
            );
        } else {
            tracing::debug!("mods: skipping load_winmm (external MFG Unlocker already active)");
        }
        return;
    }

    fn wide(s: &std::ffi::OsStr) -> Vec<u16> {
        s.encode_wide().chain(Some(0)).collect()
    }
    let beside = std::env::current_exe()
        .ok()
        .and_then(|exe| exe.parent().map(|d| d.join("winmm.dll")))
        .filter(|p| p.is_file());
    let name = wide("winmm.dll".as_ref());
    // SAFETY: NUL-terminated name.
    let mut module = unsafe { GetModuleHandleW(name.as_ptr()) };
    let already = !module.is_null();
    if module.is_null() {
        let target = beside.as_ref().map_or(name.clone(), |p| wide(p.as_os_str()));
        // SAFETY: NUL-terminated path or name.
        module = unsafe { LoadLibraryW(target.as_ptr()) };
    }
    if module.is_null() {
        tracing::warn!("winmm.dll did not load");
        let _ = writeln!(std::io::stderr(), "mods: winmm.dll did not load.");
        return;
    }
    let mut path = [0u16; 520];
    // SAFETY: our own buffer and its length.
    let n = unsafe { GetModuleFileNameW(module, path.as_mut_ptr(), path.len() as u32) };
    let path = String::from_utf16_lossy(&path[..n as usize]);
    let mut system = [0u16; 260];
    // SAFETY: our own buffer and its length.
    let n = unsafe { GetSystemDirectoryW(system.as_mut_ptr(), system.len() as u32) };
    let system = String::from_utf16_lossy(&system[..n as usize]).to_ascii_lowercase();
    let is_system = path.to_ascii_lowercase().starts_with(&system);
    if !is_system {
        let _ = WINMM_PROXY.set(PathBuf::from(&path));
    }
    let kind = if is_system { "Windows' own" } else { "proxy beside larp" };
    let when = if already { "already loaded at startup" } else { "loaded now" };
    let host = host_name.map_or("real name".to_owned(), |n| format!("shown as {n}"));
    tracing::info!(path = %path, kind, when, host = %host, "winmm.dll");
    let _ = writeln!(
        std::io::stdout(),
        "mods           winmm.dll: {path} ({kind}, {when}); program {host} while it loaded"
    );
    if !is_system && !mfg_asked() {
        tracing::info!(
            "if this winmm.dll is MFG Unlocker, enable F10 -> Start -> MFG Unlocker (or LARP_MFG_UNLOCKER=1) and place Streamline DLLs in bin\\streamline\\"
        );
    }
    if is_system && beside.is_some() {
        tracing::warn!("a winmm.dll beside larp.exe exists, but Windows' own is the one loaded");
        let _ = writeln!(
            std::io::stdout(),
            "mods           winmm.dll beside larp.exe NOT in use: Windows' own was loaded first"
        );
    }
}

#[cfg(not(windows))]
fn load_winmm(_host_name: Option<&str>) {}

#[cfg(test)]
mod load_folders_tests {
    use super::*;

    fn folder(dir: &str, files: &[&str]) -> Vec<PathBuf> {
        files.iter().map(|f| Path::new(dir).join(f)).collect()
    }

    /// Runs [`load_folders`] with a stand-in loader that fails with error 126
    /// for the file names in `failing`: the paths it was asked to load, in
    /// order, and the events.
    fn run(folders: Vec<Vec<PathBuf>>, failing: &[&str]) -> (Vec<PathBuf>, Vec<ModEvent>) {
        let mut asked = Vec::new();
        let mut events = Vec::new();
        load_folders(
            folders,
            |path| {
                asked.push(path.to_path_buf());
                let name = path.file_name().unwrap_or_default().to_string_lossy();
                if failing.iter().any(|f| f.eq_ignore_ascii_case(&name)) { Err(126) } else { Ok(()) }
            },
            |event| events.push(event),
        );
        (asked, events)
    }

    fn loaded(path: &str) -> ModEvent {
        ModEvent::Loaded(PathBuf::from(path))
    }

    fn left(asi: &str, host: &str) -> ModEvent {
        ModEvent::LeftToHost { asi: PathBuf::from(asi), host: PathBuf::from(host) }
    }

    fn paths(list: &[&str]) -> Vec<PathBuf> {
        list.iter().map(PathBuf::from).collect()
    }

    #[test]
    fn asi_beside_a_loaded_vicehook_are_left_to_it_whatever_their_name_sorts_as() {
        // Kerosene.asi sorts before ViceHook.dll (it failed with 126); ViceMenu.asi,
        // which ships with ViceHook, sorts after it (it was loaded twice).
        let mods = folder(r"C:\Larp\mods", &["ViceMenu.asi", "ViceHook.dll", "Kerosene.asi"]);
        let (asked, events) = run(vec![mods], &[]);
        assert_eq!(asked, paths(&[r"C:\Larp\mods\ViceHook.dll"]));
        assert_eq!(
            events,
            [
                loaded(r"C:\Larp\mods\ViceHook.dll"),
                left(r"C:\Larp\mods\Kerosene.asi", r"C:\Larp\mods\ViceHook.dll"),
                left(r"C:\Larp\mods\ViceMenu.asi", r"C:\Larp\mods\ViceHook.dll"),
            ]
        );
    }

    #[test]
    fn when_vicehook_fails_to_load_larp_loads_the_asi_itself_as_before() {
        // ViceHook.dll missing a dependency (126): nothing will load its folder's
        // .asi, so larp tries each, after the host, as it did without a host.
        let mods = folder(r"C:\Larp\mods", &["ViceMenu.asi", "ViceHook.dll", "Trainer.asi"]);
        let (asked, events) = run(vec![mods], &["ViceHook.dll"]);
        assert_eq!(
            asked,
            paths(&[r"C:\Larp\mods\ViceHook.dll", r"C:\Larp\mods\Trainer.asi", r"C:\Larp\mods\ViceMenu.asi"])
        );
        assert_eq!(
            events,
            [
                ModEvent::Failed(PathBuf::from(r"C:\Larp\mods\ViceHook.dll"), 126),
                loaded(r"C:\Larp\mods\Trainer.asi"),
                loaded(r"C:\Larp\mods\ViceMenu.asi"),
            ]
        );
    }

    #[test]
    fn the_dlls_of_a_host_folder_still_load_in_name_order() {
        let mods = folder(r"C:\Larp\mods", &["zeta.dll", "Kerosene.asi", "ViceHook.dll", "alpha.dll"]);
        let (asked, _) = run(vec![mods], &[]);
        // Byte order, as before: upper case sorts before lower case.
        assert_eq!(
            asked,
            paths(&[r"C:\Larp\mods\ViceHook.dll", r"C:\Larp\mods\alpha.dll", r"C:\Larp\mods\zeta.dll"])
        );
    }

    #[test]
    fn the_host_is_found_whatever_its_case() {
        let mods = folder(r"C:\Larp\mods", &["vicehook.DLL", "Kerosene.ASI"]);
        let (_, events) = run(vec![mods], &[]);
        assert_eq!(
            events,
            [loaded(r"C:\Larp\mods\vicehook.DLL"), left(r"C:\Larp\mods\Kerosene.ASI", r"C:\Larp\mods\vicehook.DLL")]
        );
    }

    #[test]
    fn without_a_host_every_dll_and_asi_is_loaded_as_before() {
        let mods = folder(r"C:\Larp\mods", &["worldsmith.dll", "Trainer.asi"]);
        let (asked, events) = run(vec![mods], &["worldsmith.dll"]);
        assert_eq!(asked, paths(&[r"C:\Larp\mods\Trainer.asi", r"C:\Larp\mods\worldsmith.dll"]));
        assert_eq!(
            events,
            [loaded(r"C:\Larp\mods\Trainer.asi"), ModEvent::Failed(PathBuf::from(r"C:\Larp\mods\worldsmith.dll"), 126)]
        );
    }

    #[test]
    fn a_host_leaves_only_the_asi_of_its_own_folder() {
        // ViceHook loads the .asi beside it, not those of the other mods folders.
        let root = folder(r"C:\Larp\mods", &["ViceHook.dll", "Kerosene.asi", "helper.dll"]);
        let local = folder(r"C:\Users\me\AppData\Local\larp\mods", &["Other.asi"]);
        let (_, events) = run(vec![root, local], &[]);
        assert_eq!(
            events,
            [
                loaded(r"C:\Larp\mods\ViceHook.dll"),
                loaded(r"C:\Larp\mods\helper.dll"),
                left(r"C:\Larp\mods\Kerosene.asi", r"C:\Larp\mods\ViceHook.dll"),
                loaded(r"C:\Users\me\AppData\Local\larp\mods\Other.asi"),
            ]
        );
    }

    #[test]
    fn a_duplicate_host_larp_skips_does_not_leave_its_folders_asi() {
        // The second ViceHook.dll is skipped as a duplicate, so it loads nothing:
        // the .asi beside it is loaded by larp.
        let root = folder(r"C:\Larp\mods", &["ViceHook.dll"]);
        let bin = folder(r"C:\Larp\bin\mods", &["ViceHook.dll", "Plugin.asi"]);
        let (_, events) = run(vec![root, bin], &[]);
        assert_eq!(events, [loaded(r"C:\Larp\mods\ViceHook.dll"), loaded(r"C:\Larp\bin\mods\Plugin.asi")]);
    }

    #[test]
    fn a_file_name_seen_in_an_earlier_folder_is_skipped() {
        let root = folder(r"C:\Larp\mods", &["ViceHook.dll", "Kerosene.asi"]);
        let local = folder(r"C:\Users\me\AppData\Local\larp\mods", &["kerosene.asi", "worldsmith.dll"]);
        let (_, events) = run(vec![root, local], &[]);
        assert_eq!(
            events,
            [
                loaded(r"C:\Larp\mods\ViceHook.dll"),
                left(r"C:\Larp\mods\Kerosene.asi", r"C:\Larp\mods\ViceHook.dll"),
                loaded(r"C:\Users\me\AppData\Local\larp\mods\worldsmith.dll"),
            ]
        );
    }
}

#[cfg(test)]
mod fg_choice_tests {
    use super::*;

    const LEFT: FgChoice = FgChoice { streamline: false, warn: None };

    #[test]
    fn without_the_unlocker_nothing_is_picked_or_warned_of() {
        for backend_named in [false, true] {
            for streamline in [false, true] {
                for proxy in [false, true] {
                    assert_eq!(
                        fg_choice(false, backend_named, streamline, proxy),
                        LEFT,
                        "backend named {backend_named}, Streamline {streamline}, proxy {proxy}"
                    );
                }
            }
        }
    }

    #[test]
    fn a_backend_the_user_named_is_never_replaced() {
        for streamline in [false, true] {
            assert_eq!(fg_choice(true, true, streamline, true), LEFT, "Streamline {streamline}");
            assert_eq!(
                fg_choice(true, true, streamline, false),
                FgChoice { streamline: false, warn: Some(Missing::Proxy) },
                "Streamline {streamline}"
            );
        }
    }

    #[test]
    fn streamline_is_picked_with_the_unlocker_when_both_are_found() {
        assert_eq!(fg_choice(true, false, true, true), FgChoice { streamline: true, warn: None });
    }

    #[test]
    fn what_is_missing_is_warned_of_and_the_backend_left() {
        assert_eq!(fg_choice(true, false, false, true), FgChoice { streamline: false, warn: Some(Missing::Streamline) });
        assert_eq!(fg_choice(true, false, true, false), FgChoice { streamline: false, warn: Some(Missing::Proxy) });
        assert_eq!(fg_choice(true, false, false, false), FgChoice { streamline: false, warn: Some(Missing::Both) });
    }

    #[test]
    fn streamline_is_picked_in_one_combination_of_sixteen() {
        let mut picked = 0;
        for bits in 0..16u32 {
            let on = |bit: u32| bits & (1 << bit) != 0;
            let choice = fg_choice(on(0), on(1), on(2), on(3));
            // Never both a pick and a warning.
            assert!(!(choice.streamline && choice.warn.is_some()), "{bits:04b}");
            picked += u32::from(choice.streamline);
        }
        assert_eq!(picked, 1);
    }

    fn missed(file: &'static str, searched: &[&str]) -> larp_hle::slfg::MissingFile {
        larp_hle::slfg::MissingFile { file, searched: searched.iter().map(PathBuf::from).collect() }
    }

    #[test]
    fn the_warning_names_the_missing_streamline_file_and_its_folders() {
        let streamline = missed("sl.interposer.dll", &[r"C:\larp\bin\streamline", r"C:\larp\bin\dlss"]);
        let text = fg_warning(Missing::Streamline, Some(&streamline), &[]);
        assert!(text.contains("Streamline's sl.interposer.dll was not found"), "{text}");
        assert!(text.contains(r"C:\larp\bin\streamline, C:\larp\bin\dlss"), "{text}");
        assert!(text.contains("LARP_STREAMLINE_DIR"), "{text}");
        assert!(!text.contains("winmm.dll"), "{text}");
        assert_eq!(text.lines().count(), 2, "{text}");
    }

    #[test]
    fn the_warning_names_a_missing_plugin_in_the_folder_found() {
        let streamline = missed("sl.dlss_g.dll", &[r"D:\sl"]);
        let text = fg_warning(Missing::Streamline, Some(&streamline), &[]);
        assert!(text.contains(r"Streamline's sl.dlss_g.dll was not found (looked in: D:\sl)"), "{text}");
    }

    #[test]
    fn the_warning_names_the_missing_proxy_and_where_it_was_looked_for() {
        let proxy = [PathBuf::from(r"C:\larp\bin\mfg\winmm.dll"), PathBuf::from(r"C:\larp\mfg\winmm.dll")];
        let text = fg_warning(Missing::Proxy, None, &proxy);
        assert!(text.contains(r"looked for: C:\larp\bin\mfg\winmm.dll, C:\larp\mfg\winmm.dll"), "{text}");
        assert!(text.contains("LARP_MFG_UNLOCKER_DLL"), "{text}");
        assert!(!text.contains("Streamline"), "{text}");
        assert_eq!(text.lines().count(), 2, "{text}");
    }

    #[test]
    fn the_warning_of_both_says_each_and_what_to_do_on_indented_lines() {
        let streamline = missed("sl.interposer.dll", &[r"C:\larp\bin\streamline"]);
        let proxy = [PathBuf::from(r"C:\larp\bin\mfg\winmm.dll")];
        let text = fg_warning(Missing::Both, Some(&streamline), &proxy);
        let lines: Vec<&str> = text.lines().collect();
        assert_eq!(lines.len(), 4, "{text}");
        assert!(lines[0].contains("winmm.dll") && lines[2].contains("Streamline's sl.interposer.dll"), "{text}");
        assert!(!lines[0].starts_with(' ') && lines[1..].iter().all(|l| l.starts_with("  ")), "{text}");
    }

    #[test]
    fn builtin_short_circuit_respects_explicit_dll_and_ampere_turing() {
        use larp_hle::mfg::Arch;
        assert!(should_use_builtin_unlocker(false, false, Arch::Ada));
        assert!(should_use_builtin_unlocker(false, false, Arch::Blackwell));
        assert!(!should_use_builtin_unlocker(false, false, Arch::AmpereTuring));
        assert!(!should_use_builtin_unlocker(false, true, Arch::Ada));
        assert!(!should_use_builtin_unlocker(false, true, Arch::Blackwell));
        assert!(!should_use_builtin_unlocker(true, false, Arch::Ada));
    }

    #[test]
    fn mfg_candidates_falls_back_to_winmm_beside_exe() {
        if larp_core::config::env_path("LARP_MFG_UNLOCKER_DLL").is_some() {
            return;
        }
        let cands = mfg_candidates();
        if let Ok(exe) = std::env::current_exe()
            && let Some(bin_dir) = exe.parent()
        {
            assert_eq!(cands.last(), Some(&bin_dir.join("winmm.dll")));
        }
    }
}

#[cfg(test)]
mod vise_tls_tests {
    use super::{ViseTlsSite, build_vise_tls_thunk, find_vise_tls_sites, is_slot0_load_from};

    #[test]
    fn matches_both_live_vise_core_thunks_and_skips_vise_own_tls() {
        // Exact bytes from vise_core.dll read_title_tls_thunk (RVA 0x200a0..0x20110)
        let thunk1: &[u8] = &[
            0x48, 0x89, 0x74, 0x24, 0x18, 0x57, 0x48, 0x83, 0xec, 0x20,
            // +0x0a: mov rdi, gs:[0x58] (title TLS slot 0 -> must match!)
            0x65, 0x48, 0x8b, 0x3c, 0x25, 0x58, 0x00, 0x00, 0x00,
            0x48, 0x8b, 0xf1, 0x48, 0x85, 0xff, 0x74, 0x5c, 0x48, 0x8b, 0x3f,
            0x48, 0x85, 0xff, 0x74, 0x54,
            // +0x23: VISE's own _tls_index access (uses [rax + rdx*8] SIB -> must NOT match!)
            0x8b, 0x15, 0x5f, 0x86, 0x11, 0x00,
            0x65, 0x48, 0x8b, 0x04, 0x25, 0x58, 0x00, 0x00, 0x00,
            0x48, 0x89, 0x5c, 0x24, 0x30, 0x4c, 0x89, 0x74, 0x24, 0x38,
            0xb9, 0x08, 0x00, 0x00, 0x00, 0x4c, 0x8b, 0x34, 0xd0,
            0x4c, 0x03, 0xf1, 0x49, 0x3b, 0x3e, 0x74, 0x18,
            0xba, 0x04, 0x00, 0x00, 0x00,
            0x48, 0x8d, 0x8f, 0x54, 0x14, 0x00, 0x00,
            0xe8, 0x22, 0x45, 0xff, 0xff, 0x84, 0xc0, 0x74, 0x0b,
            0x49, 0x89, 0x3e, 0x8b, 0x87, 0x54, 0x14, 0x00, 0x00, 0x89, 0x06,
        ];
        // Exact bytes from vise_core.dll script_handler_probe_thunk (RVA 0x21ff0..0x22030)
        let thunk2: &[u8] = &[
            // +0x00: mov rax, gs:[0x58] (title TLS slot 0 -> must match!)
            0x65, 0x48, 0x8b, 0x04, 0x25, 0x58, 0x00, 0x00, 0x00,
            0x48, 0x85, 0xc0, 0x74, 0x33, 0x48, 0x8b, 0x10,
            0x48, 0x85, 0xd2, 0x74, 0x2b,
            0x48, 0x8b, 0x82, 0x78, 0x14, 0x00, 0x00,
            0x48, 0x85, 0xc0, 0x74, 0x1f, 0x48, 0x8b, 0x40, 0x08,
        ];
        assert_eq!(
            find_vise_tls_sites(thunk1),
            vec![ViseTlsSite { offset: 0x0a, reg: 7, tls_field: 0x1454 }]
        );
        assert_eq!(
            find_vise_tls_sites(thunk2),
            vec![ViseTlsSite { offset: 0x00, reg: 0, tls_field: 0x1478 }]
        );
    }

    #[test]
    fn slot0_detector_rejects_indexed_tls_and_accepts_extended_regs() {
        // `mov r14, [rax + rdx*8]` -> SIB indexed, NOT slot 0
        assert!(!is_slot0_load_from(&[0x4c, 0x8b, 0x34, 0xd0], 0));
        // `mov rdi, [rdi]` -> slot 0 from reg 7
        assert!(is_slot0_load_from(&[0x48, 0x8b, 0x3f], 7));
        // `mov rdx, [rax]` -> slot 0 from reg 0
        assert!(is_slot0_load_from(&[0x48, 0x8b, 0x10], 0));
        // `mov rax, [r12]` -> slot 0 from reg 12 (REX.B=1, SIB=0x24)
        assert!(is_slot0_load_from(&[0x49, 0x8b, 0x04, 0x24], 12));
        // `mov rax, [r13 + 0]` -> slot 0 from reg 13 (REX.B=1, mod=01, disp8=0)
        assert!(is_slot0_load_from(&[0x49, 0x8b, 0x45, 0x00], 13));
    }

    #[test]
    fn thunk_encoding_is_null_safe_and_compact() {
        let rax_thunk = build_vise_tls_thunk(0, 2);
        assert_eq!(
            rax_thunk,
            vec![
                0x65, 0x48, 0x8B, 0x04, 0x25, 0x58, 0, 0, 0, // mov rax, gs:[0x58]
                0x48, 0x85, 0xC0, // test rax, rax
                0x74, 0x07, // jz +7
                0x48, 0x8D, 0x80, 0x10, 0, 0, 0, // lea rax, [rax + 0x10]
                0xC3, // ret
            ]
        );
        let r12_thunk = build_vise_tls_thunk(12, 1);
        assert_eq!(
            r12_thunk,
            vec![
                0x65, 0x4C, 0x8B, 0x24, 0x25, 0x58, 0, 0, 0, // mov r12, gs:[0x58]
                0x4D, 0x85, 0xE4, // test r12, r12
                0x74, 0x08, // jz +8
                0x4D, 0x8D, 0xA4, 0x24, 0x08, 0, 0, 0, // lea r12, [r12 + 0x08]
                0xC3, // ret
            ]
        );
    }
}
