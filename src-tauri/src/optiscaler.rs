use std::collections::{BTreeMap, BTreeSet};
use std::fs::{self, File};
use std::io::{self, BufReader, Read, Seek, SeekFrom, Write};
use std::path::{Component, Path, PathBuf};
use std::process::Command;
use std::sync::{Mutex, OnceLock};
use std::time::{Duration, Instant};

use futures_util::StreamExt;
use serde::{Deserialize, Serialize};
use tauri::{AppHandle, Emitter};

use crate::config::resolve_workshop_root;
use crate::models::{
    DetectedDownloadArchive, LaunchOptions, LauncherConfig, TaskProgressEvent, UpscalerStackStatus,
};

const OPTISCALER_REPO: &str = "optiscaler/OptiScaler";
const OPTISCALER_MARKER_FILE: &str = ".rage-workshop-optiscaler.json";
const STREAMLINE_MARKER_FILE: &str = ".rage-workshop-streamline.json";

#[derive(Debug, Clone, Serialize, Deserialize, Default)]
#[serde(rename_all = "camelCase")]
pub struct OptiScalerMarker {
    pub version: String,
    #[serde(default)]
    pub release_tag: String,
    pub proxy_file: String,
    pub mode: String,
    pub shortcut_key: String,
    pub installed_files: Vec<String>,
}

static OPTISCALER_LATEST_CACHE: OnceLock<Mutex<Option<(Instant, String)>>> = OnceLock::new();

fn cached_latest_optiscaler_tag() -> Option<String> {
    let lock = OPTISCALER_LATEST_CACHE.get_or_init(|| Mutex::new(None));
    let guard = lock.lock().ok()?;
    let (at, tag) = guard.as_ref()?;
    if at.elapsed() < Duration::from_secs(600) {
        Some(tag.clone())
    } else {
        None
    }
}

fn set_cached_latest_optiscaler_tag(tag: String) {
    let lock = OPTISCALER_LATEST_CACHE.get_or_init(|| Mutex::new(None));
    if let Ok(mut guard) = lock.lock() {
        *guard = Some((Instant::now(), tag));
    }
}

fn parse_version_triple(s: &str) -> Option<(u32, u32, u32)> {
    let cleaned = s.trim().trim_start_matches(['v', 'V']);
    let mut nums = [0u32; 3];
    let mut idx = 0usize;
    let mut cur = String::new();
    for ch in cleaned.chars() {
        if ch.is_ascii_digit() {
            cur.push(ch);
        } else if !cur.is_empty() {
            if let Ok(v) = cur.parse::<u32>() {
                if idx < 3 {
                    nums[idx] = v;
                    idx += 1;
                }
            }
            cur.clear();
            if ch != '.' || idx >= 3 {
                break;
            }
        } else if ch != '.' {
            break;
        }
    }
    if !cur.is_empty() && idx < 3 {
        if let Ok(v) = cur.parse::<u32>() {
            nums[idx] = v;
            idx += 1;
        }
    }
    if idx == 0 {
        None
    } else {
        Some((nums[0], nums[1], nums[2]))
    }
}

pub fn is_optiscaler_update_available(
    installed_tag: Option<&str>,
    installed_ver: Option<&str>,
    latest_tag: &str,
) -> bool {
    let latest_clean = latest_tag.trim();
    if latest_clean.is_empty() {
        return false;
    }
    if let Some(tag) = installed_tag.map(str::trim).filter(|s| !s.is_empty()) {
        if tag.eq_ignore_ascii_case(latest_clean) {
            return false;
        }
    }
    let Some(lat_num) = parse_version_triple(latest_clean) else {
        return false;
    };
    let inst_num = installed_tag
        .and_then(parse_version_triple)
        .or_else(|| installed_ver.and_then(parse_version_triple));
    match inst_num {
        Some(cur) => lat_num > cur,
        None => false,
    }
}

/// Returns `true` ONLY when an OptiScaler preset (`Opti*`) OR explicit OptiScaler mode in Configs is active.
pub fn should_enable_optiscaler(opts: &LaunchOptions) -> bool {
    let mode = opts.optiscaler_mode.trim();
    if mode.eq_ignore_ascii_case("off") {
        return false;
    }
    if opts.preset_id.starts_with("Opti") {
        return true;
    }
    !mode.is_empty() && !mode.eq_ignore_ascii_case("auto")
}

#[derive(Debug, Clone, Serialize, Deserialize, Default)]
#[serde(rename_all = "camelCase")]
struct StreamlineMarker {
    pub version: String,
    pub source_file: String,
    pub files: Vec<String>,
}

#[derive(Debug, Deserialize)]
struct ApiRelease {
    tag_name: String,
    prerelease: bool,
    draft: bool,
    assets: Vec<ApiAsset>,
}

#[derive(Debug, Deserialize)]
struct ApiAsset {
    name: String,
    browser_download_url: String,
}

fn active_bin_dir(cfg: &LauncherConfig) -> Option<PathBuf> {
    let port = cfg.ports.iter().find(|p| p.id == cfg.active_port_id)?;
    let exe = port.exe_path.trim();
    if exe.is_empty() {
        return None;
    }
    Path::new(exe).parent().map(Path::to_path_buf)
}

fn find_fixed_file_info_in_slice(bytes: &[u8]) -> Option<String> {
    let sig: [u8; 8] = [0xBD, 0x04, 0xEF, 0xFE, 0x00, 0x00, 0x01, 0x00];
    let pos = bytes.windows(sig.len()).position(|w| w == sig)?;
    let ms = u32::from_le_bytes(bytes.get(pos + 8..pos + 12)?.try_into().ok()?);
    let ls = u32::from_le_bytes(bytes.get(pos + 12..pos + 16)?.try_into().ok()?);
    let major = (ms >> 16) as u16;
    let minor = ms as u16;
    let build = (ls >> 16) as u16;
    let rev = ls as u16;
    if major == 0 && minor == 0 && build == 0 && rev == 0 {
        return None;
    }
    Some(if rev == 0 {
        format!("{major}.{minor}.{build}")
    } else {
        format!("{major}.{minor}.{build}.{rev}")
    })
}

/// Fast PE `.rsrc` section reader for `VS_FIXEDFILEINFO` FileVersion (`major.minor.build.rev`).
/// Avoids slurping 60+ MB DLLs into RAM on every status poll.
pub fn read_pe_file_version(path: &Path) -> Option<String> {
    if !path.is_file() {
        return None;
    }
    let mut f = File::open(path).ok()?;
    let file_len = f.metadata().ok()?.len();
    let mut hdr = vec![0u8; 4096.min(file_len as usize)];
    let n = f.read(&mut hdr).ok()?;
    let hdr = &hdr[..n];

    if hdr.len() >= 64 && &hdr[0..2] == b"MZ" {
        let pe_off = u32::from_le_bytes(hdr[60..64].try_into().ok()?) as usize;
        if pe_off + 24 <= hdr.len() && &hdr[pe_off..pe_off + 4] == b"PE\0\0" {
            let num_sections = u16::from_le_bytes(hdr[pe_off + 6..pe_off + 8].try_into().ok()?) as usize;
            let opt_hdr_size = u16::from_le_bytes(hdr[pe_off + 20..pe_off + 22].try_into().ok()?) as usize;
            let sec_start = pe_off + 24 + opt_hdr_size;
            for i in 0..num_sections {
                let off = sec_start + i * 40;
                if off + 40 > hdr.len() {
                    break;
                }
                let sec_name = &hdr[off..off + 8];
                if sec_name.starts_with(b".rsrc") {
                    let raw_size = u32::from_le_bytes(hdr[off + 16..off + 20].try_into().ok()?) as u64;
                    let raw_ptr = u32::from_le_bytes(hdr[off + 20..off + 24].try_into().ok()?) as u64;
                    let read_len = raw_size.min(524_288) as usize;
                    if read_len > 0 && f.seek(SeekFrom::Start(raw_ptr)).is_ok() {
                        let mut rsrc = vec![0u8; read_len];
                        let got = f.read(&mut rsrc).ok()?;
                        if let Some(ver) = find_fixed_file_info_in_slice(&rsrc[..got]) {
                            return Some(ver);
                        }
                    }
                    break;
                }
            }
        }
    }

    // Fallback: small files or non-standard resource placement (read tail up to 512 KiB)
    let tail_len = file_len.min(524_288) as usize;
    if tail_len == 0 {
        return None;
    }
    let start_pos = file_len.saturating_sub(tail_len as u64);
    f.seek(SeekFrom::Start(start_pos)).ok()?;
    let mut tail = vec![0u8; tail_len];
    let got = f.read(&mut tail).ok()?;
    find_fixed_file_info_in_slice(&tail[..got])
}

fn file_contains_optiscaler_marker_bytes(path: &Path) -> bool {
    let Ok(mut f) = File::open(path) else {
        return false;
    };
    let len = f.metadata().map(|m| m.len()).unwrap_or(0);
    if len == 0 {
        return false;
    }
    let read_head = len.min(262_144) as usize;
    let mut buf = vec![0u8; read_head];
    if let Ok(n) = f.read(&mut buf) {
        if buf[..n].windows(b"OptiScaler".len()).any(|w| w == b"OptiScaler") {
            return true;
        }
    }
    if len > 262_144 {
        let tail_start = len.saturating_sub(262_144);
        if f.seek(SeekFrom::Start(tail_start)).is_ok() {
            let mut tail = vec![0u8; 262_144];
            if let Ok(n) = f.read(&mut tail) {
                if tail[..n].windows(b"OptiScaler".len()).any(|w| w == b"OptiScaler") {
                    return true;
                }
            }
        }
    }
    false
}

/// Detects OptiScaler either active (`dxgi.dll`) OR standby (`dxgi.dll.disabled`), returning `(proxy_base, version, is_active)`.
pub fn detect_optiscaler_proxy(bin_dir: &Path) -> Option<(&'static str, Option<String>, bool, OptiScalerMarker)> {
    let marker = fs::read_to_string(bin_dir.join(OPTISCALER_MARKER_FILE))
        .ok()
        .and_then(|raw| serde_json::from_str::<OptiScalerMarker>(&raw).ok());

    for proxy in ["dxgi.dll", "winmm.dll", "version.dll", "dbghelp.dll"] {
        let active_p = bin_dir.join(proxy);
        let disabled_p = bin_dir.join(format!("{proxy}.disabled"));
        let (candidate, is_active) = if active_p.is_file() {
            (active_p, true)
        } else if disabled_p.is_file() {
            (disabled_p, false)
        } else {
            continue;
        };

        if let Some(ref m) = marker {
            if m.proxy_file.eq_ignore_ascii_case(proxy) {
                let ver = read_pe_file_version(&candidate).or_else(|| {
                    (!m.version.is_empty()).then(|| m.version.clone())
                });
                return Some((proxy, ver, is_active, m.clone()));
            }
        }
        if file_contains_optiscaler_marker_bytes(&candidate) {
            let ver = read_pe_file_version(&candidate);
            let synth = OptiScalerMarker {
                version: ver.clone().unwrap_or_default(),
                release_tag: String::new(),
                proxy_file: proxy.to_string(),
                mode: String::new(),
                shortcut_key: String::new(),
                installed_files: Vec::new(),
            };
            return Some((proxy, ver, is_active, synth));
        }
    }
    None
}

/// Returns active OptiScaler proxy (`dxgi.dll`) only when enabled on disk (not `.disabled`).
pub fn is_optiscaler_dxgi_present(bin_dir: &Path) -> Option<(&'static str, Option<String>)> {
    detect_optiscaler_proxy(bin_dir)
        .and_then(|(proxy, ver, active, _)| active.then_some((proxy, ver)))
}

/// Toggles OptiScaler between active (`dxgi.dll`) and parked (`dxgi.dll.disabled`) before launch
/// so non-OptiScaler presets never load OptiScaler inadvertently.
pub fn set_optiscaler_runtime_active(bin_dir: &Path, enabled: bool) {
    let Some((proxy, _, currently_active, _)) = detect_optiscaler_proxy(bin_dir) else {
        return;
    };
    let active_p = bin_dir.join(proxy);
    let disabled_p = bin_dir.join(format!("{proxy}.disabled"));
    if enabled && !currently_active && disabled_p.is_file() {
        let _ = fs::rename(&disabled_p, &active_p);
    } else if !enabled && currently_active && active_p.is_file() {
        if disabled_p.exists() {
            let _ = fs::remove_file(&disabled_p);
        }
        let _ = fs::rename(&active_p, &disabled_p);
    }
}

fn parse_ini_key(content: &str, section: &str, key: &str) -> Option<String> {
    let mut cur_section = String::new();
    for line in content.lines() {
        let trimmed = line.trim();
        if trimmed.is_empty() || trimmed.starts_with(';') || trimmed.starts_with('#') {
            continue;
        }
        if trimmed.starts_with('[') && trimmed.ends_with(']') {
            cur_section = trimmed[1..trimmed.len() - 1].trim().to_string();
            continue;
        }
        if cur_section.eq_ignore_ascii_case(section) {
            if let Some((k, v)) = trimmed.split_once('=') {
                if k.trim().eq_ignore_ascii_case(key) {
                    return Some(v.trim().to_string());
                }
            }
        }
    }
    None
}

/// Applies targeted section/key pairs into an existing `OptiScaler.ini` preserving comments and formatting.
pub fn patch_ini_keys(existing: Option<&str>, updates: &[(&str, &str, &str)]) -> String {
    let mut current_section = String::new();
    let mut applied: BTreeSet<(String, String)> = BTreeSet::new();
    let mut out_lines: Vec<String> = Vec::new();

    if let Some(src) = existing {
        for raw in src.lines() {
            let trimmed = raw.trim();
            if trimmed.starts_with('[') && trimmed.ends_with(']') {
                // Flush any missing keys for the outgoing section before switching sections
                for &(sec, k, v) in updates {
                    if sec.eq_ignore_ascii_case(&current_section)
                        && !applied.contains(&(sec.to_ascii_lowercase(), k.to_ascii_lowercase()))
                    {
                        out_lines.push(format!("{k}={v}"));
                        applied.insert((sec.to_ascii_lowercase(), k.to_ascii_lowercase()));
                    }
                }
                current_section = trimmed[1..trimmed.len() - 1].trim().to_string();
                out_lines.push(raw.to_string());
                continue;
            }
            if !trimmed.is_empty() && !trimmed.starts_with(';') && !trimmed.starts_with('#') {
                if let Some((k, _)) = trimmed.split_once('=') {
                    let k_trim = k.trim();
                    if let Some(&(_, _, new_v)) = updates.iter().find(|&&(sec, key, _)| {
                        sec.eq_ignore_ascii_case(&current_section)
                            && key.eq_ignore_ascii_case(k_trim)
                    }) {
                        out_lines.push(format!("{k_trim}={new_v}"));
                        applied.insert((
                            current_section.to_ascii_lowercase(),
                            k_trim.to_ascii_lowercase(),
                        ));
                        continue;
                    }
                }
            }
            out_lines.push(raw.to_string());
        }
        // Flush any trailing keys for the final section
        for &(sec, k, v) in updates {
            if sec.eq_ignore_ascii_case(&current_section)
                && !applied.contains(&(sec.to_ascii_lowercase(), k.to_ascii_lowercase()))
            {
                out_lines.push(format!("{k}={v}"));
                applied.insert((sec.to_ascii_lowercase(), k.to_ascii_lowercase()));
            }
        }
    }

    // Add missing sections at the end
    let mut missing_sections: Vec<&str> = Vec::new();
    for &(sec, k, _) in updates {
        if !applied.contains(&(sec.to_ascii_lowercase(), k.to_ascii_lowercase()))
            && !missing_sections
                .iter()
                .any(|s| s.eq_ignore_ascii_case(sec))
        {
            missing_sections.push(sec);
        }
    }
    for sec in missing_sections {
        if !out_lines.is_empty() && !out_lines.last().is_some_and(|l| l.trim().is_empty()) {
            out_lines.push(String::new());
        }
        out_lines.push(format!("[{sec}]"));
        for &(s, k, v) in updates {
            if s.eq_ignore_ascii_case(sec)
                && !applied.contains(&(s.to_ascii_lowercase(), k.to_ascii_lowercase()))
            {
                out_lines.push(format!("{k}={v}"));
                applied.insert((s.to_ascii_lowercase(), k.to_ascii_lowercase()));
            }
        }
    }

    let mut result = out_lines.join("\r\n");
    if !result.ends_with("\r\n") {
        result.push_str("\r\n");
    }
    result
}

/// Normalizes raw `OptiScaler.ini` `ShortcutKey` values (`"auto"`, `"0x2d"`, decimal `"45"`, `"-1"`)
/// into canonical uppercase hex (`"0x2D"`, default `"0x24"` Home, or `"-1"` disabled).
pub fn normalize_shortcut_key(raw: &str) -> String {
    let t = raw.trim();
    if t.is_empty() || t.eq_ignore_ascii_case("auto") {
        return "0x24".into(); // VK_HOME (no collision with VISE F4/Insert or FGShortcutKey End)
    }
    if t == "-1" || t.eq_ignore_ascii_case("off") || t.eq_ignore_ascii_case("disabled") {
        return "-1".into();
    }
    if let Some(hex_part) = t.strip_prefix("0x").or_else(|| t.strip_prefix("0X")) {
        if let Ok(val) = u32::from_str_radix(hex_part.trim(), 16) {
            return format!("0x{val:02X}");
        }
    }
    if let Ok(val) = t.parse::<u32>() {
        return format!("0x{val:02X}");
    }
    "0x24".into()
}

pub fn detect_xefg_max_multiplier(xefg_ready: bool, xefg_version: Option<&str>) -> u8 {
    if !xefg_ready {
        return 0;
    }
    if let Some((maj, min, _)) = xefg_version.and_then(parse_version_triple) {
        if maj == 1 && min <= 3 {
            // Intel XeFG 1.3.x caps at 2x on NVIDIA GPUs
            return 2;
        }
        return 4;
    }
    2
}

pub fn optiscaler_updates_for_mode_ext(
    mode: &str,
    shortcut_key: &str,
    manual_input_polling: bool,
) -> Vec<(&'static str, &'static str, String)> {
    let key = normalize_shortcut_key(shortcut_key);
    let polling_val = if manual_input_polling { "true" } else { "false" }.to_string();

    let (enabled, fg_input, fg_output, xefg_interp, dx12_up, hook_orig_nvngx) = match mode {
        "dlss_sl_mfg_3x" => ("false", "nofg", "nofg", "1", "dlss", "true"),
        "dlss_xefg_3x" => ("true", "dlssg", "xefg", "2", "dlss", "false"),
        "dlss_xefg_4x" => ("true", "dlssg", "xefg", "3", "dlss", "false"),
        "dlss_fsrfg" => ("true", "dlssg", "fsrfg", "1", "dlss", "false"),
        "dlss_nukems" => ("true", "nukems", "nukems", "1", "dlss", "false"),
        "upscaler_only" | "off" => ("false", "nofg", "nofg", "1", "dlss", "false"),
        // Default recommended: DLSS via Streamline + Intel XeFG 2x (zero UI/edge artifacts)
        _ => ("true", "dlssg", "xefg", "1", "dlss", "false"),
    };

    let mut updates: Vec<(&'static str, &'static str, String)> = vec![
        ("Upscalers", "Dx12Upscaler", dx12_up.into()),
        ("FrameGen", "Enabled", enabled.into()),
        ("FrameGen", "FGInput", fg_input.into()),
        ("FrameGen", "FGOutput", fg_output.into()),
        ("FrameGen", "DisableHudless", "false".into()),
        ("FrameGen", "PreserveSwapChain", "true".into()),
        ("Hooks", "HookOriginalNvngxOnly", hook_orig_nvngx.into()),
        ("XeFG", "InterpolationCount", xefg_interp.into()),
        ("XeFG", "DepthInverted", "true".into()),
        ("XeFG", "ForceBorderless", "true".into()),
        ("Menu", "OverlayMenu", "true".into()),
        ("Menu", "ShortcutKey", key.clone()),
        ("Menu", "DisableSplash", "false".into()),
        ("Hotfix", "ManualInputPolling", polling_val),
        ("Spoofing", "StreamlineSpoofing", "true".into()),
        ("InitFlags", "AutoExposure", "true".into()),
        ("InitFlags", "HDR", "true".into()),
        ("InitFlags", "DepthInverted", "true".into()),
    ];
    if key == "0x23" {
        // Avoid collision with OptiScaler's default FGShortcutKey=0x23 (End)
        updates.push(("Menu", "FGShortcutKey", "-1".into()));
    }
    updates
}

pub fn optiscaler_shortcut_only_updates(
    shortcut_key: &str,
    manual_input_polling: bool,
) -> Vec<(&'static str, &'static str, String)> {
    let key = normalize_shortcut_key(shortcut_key);
    let mut updates = vec![
        ("Menu", "ShortcutKey", key.clone()),
        (
            "Hotfix",
            "ManualInputPolling",
            if manual_input_polling { "true" } else { "false" }.into(),
        ),
    ];
    if key == "0x23" {
        updates.push(("Menu", "FGShortcutKey", "-1".into()));
    }
    updates
}

fn apply_owned_ini_updates(
    existing: Option<&str>,
    updates: &[(&'static str, &'static str, String)],
) -> String {
    let refs: Vec<(&str, &str, &str)> = updates
        .iter()
        .map(|(s, k, v)| (*s, *k, v.as_str()))
        .collect();
    patch_ini_keys(existing, &refs)
}

pub fn scan_downloads_for_archives() -> Vec<DetectedDownloadArchive> {
    let mut dirs_to_scan = Vec::new();
    if let Some(dl) = dirs::download_dir() {
        dirs_to_scan.push(dl);
    }
    if let Some(desktop) = dirs::desktop_dir() {
        dirs_to_scan.push(desktop);
    }

    // Deduplicate to the newest matching archive per kind (`optiscaler` / `streamline` / `dlss` / `dlssg`)
    // so duplicate browser copies `(1).zip`, `(2).zip` don't clutter the UI.
    let mut best_by_kind: BTreeMap<&'static str, (std::time::SystemTime, DetectedDownloadArchive)> =
        BTreeMap::new();

    for dir in dirs_to_scan {
        let Ok(rd) = fs::read_dir(&dir) else {
            continue;
        };
        for item in rd.flatten() {
            let p = item.path();
            if !p.is_file() {
                continue;
            }
            let name = item.file_name().to_string_lossy().to_string();
            let lower = name.to_ascii_lowercase();
            let is_archive = lower.ends_with(".zip") || lower.ends_with(".7z");
            if !is_archive {
                continue;
            }
            let kind: &'static str = if lower.contains("optiscaler") {
                "optiscaler"
            } else if lower.contains("streamline") {
                "streamline"
            } else if lower.contains("nvngx_dlssg") {
                "dlssg"
            } else if lower.contains("nvngx_dlss") {
                "dlss"
            } else {
                continue;
            };
            let Ok(meta) = fs::metadata(&p) else {
                continue;
            };
            let sz = meta.len();
            if sz == 0 {
                continue;
            }
            let mod_t = meta.modified().unwrap_or(std::time::UNIX_EPOCH);
            let replace = match best_by_kind.get(kind) {
                Some((prev_t, _)) => mod_t > *prev_t,
                None => true,
            };
            if replace {
                best_by_kind.insert(
                    kind,
                    (
                        mod_t,
                        DetectedDownloadArchive {
                            kind: kind.to_string(),
                            file_name: name,
                            path: p.to_string_lossy().to_string(),
                            size_bytes: sz,
                        },
                    ),
                );
            }
        }
    }
    best_by_kind.into_values().map(|(_, a)| a).collect()
}

pub fn get_upscaler_stack_status(cfg: &LauncherConfig) -> UpscalerStackStatus {
    let cached_latest = cached_latest_optiscaler_tag();
    let Some(bin_dir) = active_bin_dir(cfg) else {
        return UpscalerStackStatus {
            bin_dir: String::new(),
            optiscaler_installed: false,
            optiscaler_standby: false,
            optiscaler_proxy_name: None,
            optiscaler_version: None,
            optiscaler_release_tag: None,
            optiscaler_latest_version: cached_latest,
            optiscaler_update_available: false,
            optiscaler_ini_exists: false,
            fg_input: None,
            fg_output: None,
            dx12_upscaler: None,
            xefg_interpolation: None,
            shortcut_key: None,
            manual_input_polling: None,
            xefg_max_multiplier: 0,
            streamline_dir: String::new(),
            streamline_ready: false,
            streamline_dll_count: 0,
            streamline_version: None,
            dlss_version: None,
            dlssg_version: None,
            dlssd_version: None,
            xefg_ready: false,
            xefg_version: None,
            xess_version: None,
            fakenvapi_present: false,
            nukem_present: false,
            detected_archives: scan_downloads_for_archives(),
        };
    };

    let opti_detected = detect_optiscaler_proxy(&bin_dir);
    let ini_path = bin_dir.join("OptiScaler.ini");
    let ini_raw = fs::read_to_string(&ini_path).ok();

    let sl_dir = bin_dir.join("streamline");
    let dlss_dir = bin_dir.join("dlss");
    let sl_check_dir = if sl_dir.is_dir() { &sl_dir } else { &dlss_dir };

    let mut sl_dll_count = 0usize;
    if sl_check_dir.is_dir() {
        if let Ok(rd) = fs::read_dir(sl_check_dir) {
            for e in rd.flatten() {
                if e.path().is_file()
                    && e.file_name()
                        .to_string_lossy()
                        .to_ascii_lowercase()
                        .ends_with(".dll")
                {
                    sl_dll_count += 1;
                }
            }
        }
    }

    let sl_interposer = if sl_dir.join("sl.interposer.dll").is_file() {
        Some(sl_dir.join("sl.interposer.dll"))
    } else if dlss_dir.join("sl.interposer.dll").is_file() {
        Some(dlss_dir.join("sl.interposer.dll"))
    } else {
        None
    };
    let sl_dlss_g = if sl_dir.join("sl.dlss_g.dll").is_file() {
        Some(sl_dir.join("sl.dlss_g.dll"))
    } else if dlss_dir.join("sl.dlss_g.dll").is_file() {
        Some(dlss_dir.join("sl.dlss_g.dll"))
    } else {
        None
    };

    let pick_ver = |name: &str| -> Option<String> {
        let p1 = sl_dir.join(name);
        if p1.is_file() {
            return read_pe_file_version(&p1).or_else(|| Some("present".into()));
        }
        let p2 = dlss_dir.join(name);
        if p2.is_file() {
            return read_pe_file_version(&p2).or_else(|| Some("present".into()));
        }
        None
    };

    let xefg_dll = bin_dir.join("libxess_fg.dll");
    let xell_dll = bin_dir.join("libxell.dll");
    let xess_dll = bin_dir.join("libxess.dll");
    let fakenvapi_dll = bin_dir.join("fakenvapi.dll");
    let nukem_dll = bin_dir.join("dlssg_to_fsr3_amd_is_better.dll");

    let streamline_version = sl_interposer
        .as_deref()
        .and_then(read_pe_file_version)
        .or_else(|| sl_dlss_g.as_deref().and_then(read_pe_file_version));

    let opti_ver = opti_detected.as_ref().and_then(|(_, v, _, _)| v.clone());
    let opti_tag = opti_detected
        .as_ref()
        .and_then(|(_, _, _, m)| (!m.release_tag.is_empty()).then(|| m.release_tag.clone()));
    let opti_update = cached_latest
        .as_deref()
        .is_some_and(|lat| {
            opti_detected.is_some()
                && is_optiscaler_update_available(opti_tag.as_deref(), opti_ver.as_deref(), lat)
        });

    let xefg_ready = xefg_dll.is_file() && xell_dll.is_file();
    let xefg_ver = read_pe_file_version(&xefg_dll)
        .or_else(|| xefg_dll.is_file().then(|| "present".into()));
    let xefg_max_multiplier = detect_xefg_max_multiplier(xefg_ready, xefg_ver.as_deref());

    let manual_input_polling = ini_raw
        .as_deref()
        .and_then(|s| parse_ini_key(s, "Hotfix", "ManualInputPolling"))
        .and_then(|v| {
            let l = v.to_ascii_lowercase();
            if l == "true" || l == "1" {
                Some(true)
            } else if l == "false" || l == "0" {
                Some(false)
            } else {
                None
            }
        });

    UpscalerStackStatus {
        bin_dir: bin_dir.to_string_lossy().to_string(),
        optiscaler_installed: opti_detected.is_some(),
        optiscaler_standby: opti_detected.as_ref().is_some_and(|(_, _, active, _)| !*active),
        optiscaler_proxy_name: opti_detected.as_ref().map(|(n, _, _, _)| (*n).to_string()),
        optiscaler_version: opti_ver,
        optiscaler_release_tag: opti_tag,
        optiscaler_latest_version: cached_latest,
        optiscaler_update_available: opti_update,
        optiscaler_ini_exists: ini_raw.is_some(),
        fg_input: ini_raw
            .as_deref()
            .and_then(|s| parse_ini_key(s, "FrameGen", "FGInput")),
        fg_output: ini_raw
            .as_deref()
            .and_then(|s| parse_ini_key(s, "FrameGen", "FGOutput")),
        dx12_upscaler: ini_raw
            .as_deref()
            .and_then(|s| parse_ini_key(s, "Upscalers", "Dx12Upscaler")),
        xefg_interpolation: ini_raw
            .as_deref()
            .and_then(|s| parse_ini_key(s, "XeFG", "InterpolationCount")),
        shortcut_key: ini_raw
            .as_deref()
            .and_then(|s| parse_ini_key(s, "Menu", "ShortcutKey"))
            .map(|k| normalize_shortcut_key(&k)),
        manual_input_polling,
        xefg_max_multiplier,
        streamline_dir: sl_dir.to_string_lossy().to_string(),
        streamline_ready: sl_interposer.is_some()
            && sl_dlss_g.is_some()
            && sl_check_dir.join("sl.common.dll").is_file(),
        streamline_dll_count: sl_dll_count,
        streamline_version,
        dlss_version: pick_ver("nvngx_dlss.dll"),
        dlssg_version: pick_ver("nvngx_dlssg.dll"),
        dlssd_version: pick_ver("nvngx_dlssd.dll"),
        xefg_ready,
        xefg_version: xefg_ver,
        xess_version: read_pe_file_version(&xess_dll)
            .or_else(|| xess_dll.is_file().then(|| "present".into())),
        fakenvapi_present: fakenvapi_dll.is_file(),
        nukem_present: nukem_dll.is_file(),
        detected_archives: scan_downloads_for_archives(),
    }
}

fn emit_step(
    app: Option<&AppHandle>,
    task_id: &str,
    phase: &str,
    percent: f64,
    message: String,
    speed_mb_s: Option<f64>,
    done: bool,
    error: Option<String>,
) {
    if let Some(a) = app {
        let _ = a.emit(
            "task-progress",
            TaskProgressEvent {
                task_id: task_id.to_string(),
                phase: phase.to_string(),
                percent: percent.clamp(0.0, 100.0),
                message,
                speed_mb_s: speed_mb_s.map(|v| (v * 10.0).round() / 10.0),
                done,
                error,
            },
        );
    }
}

fn sanitize_rel_member(name: &str) -> Option<PathBuf> {
    let mut clean = PathBuf::new();
    for c in Path::new(name).components() {
        match c {
            Component::Normal(seg) => clean.push(seg),
            Component::CurDir => {}
            _ => return None,
        }
    }
    if clean.as_os_str().is_empty() {
        None
    } else {
        Some(clean)
    }
}

fn find_7z_tool() -> Option<PathBuf> {
    for cand in [
        r"C:\Program Files\7-Zip\7z.exe",
        r"C:\Program Files (x86)\7-Zip\7z.exe",
    ] {
        let p = Path::new(cand);
        if p.is_file() {
            return Some(p.to_path_buf());
        }
    }
    None
}

fn extract_archive_generic(archive: &Path, dest: &Path) -> Result<(), String> {
    if dest.exists() {
        let _ = fs::remove_dir_all(dest);
    }
    fs::create_dir_all(dest).map_err(|e| format!("Не удалось создать папку распаковки: {e}"))?;

    let ext = archive
        .extension()
        .and_then(|s| s.to_str())
        .unwrap_or("")
        .to_ascii_lowercase();

    if ext == "zip" {
        let f = File::open(archive).map_err(|e| format!("Открытие ZIP {}: {e}", archive.display()))?;
        let mut za = zip::ZipArchive::new(BufReader::new(f))
            .map_err(|e| format!("Некорректный ZIP {}: {e}", archive.display()))?;
        for i in 0..za.len() {
            let mut entry = za.by_index(i).map_err(|e| format!("ZIP entry #{i}: {e}"))?;
            if entry.is_dir() {
                continue;
            }
            let Some(rel) = sanitize_rel_member(entry.name()) else {
                continue;
            };
            let out = dest.join(rel);
            if let Some(p) = out.parent() {
                fs::create_dir_all(p).map_err(|e| format!("Create dir: {e}"))?;
            }
            let mut f_out = File::create(&out).map_err(|e| format!("Create file: {e}"))?;
            io::copy(&mut entry, &mut f_out).map_err(|e| format!("Extract file: {e}"))?;
        }
        return Ok(());
    }

    // `.7z` / `.tar.*`: try bundled Windows bsdtar first (native on Win10/11), then 7-Zip
    #[cfg(windows)]
    {
        use std::os::windows::process::CommandExt;
        const CREATE_NO_WINDOW: u32 = 0x0800_0000;

        let tar_out = Command::new("tar.exe")
            .args(["-xf", &archive.to_string_lossy(), "-C", &dest.to_string_lossy()])
            .creation_flags(CREATE_NO_WINDOW)
            .output();
        if let Ok(res) = tar_out {
            if res.status.success() {
                return Ok(());
            }
        }
        if let Some(seven_z) = find_7z_tool() {
            let sz_out = Command::new(seven_z)
                .args([
                    "x",
                    "-y",
                    &format!("-o{}", dest.display()),
                    &archive.to_string_lossy(),
                ])
                .creation_flags(CREATE_NO_WINDOW)
                .output()
                .map_err(|e| format!("Ошибка запуска 7z.exe: {e}"))?;
            if sz_out.status.success() {
                return Ok(());
            }
            return Err(format!(
                "7z.exe завершился с ошибкой: {}",
                String::from_utf8_lossy(&sz_out.stderr)
            ));
        }
    }

    Err(format!(
        "Не удалось распаковать {} (убедитесь, что Windows tar.exe или 7-Zip доступны).",
        archive.display()
    ))
}

pub async fn check_optiscaler_update(cfg: &LauncherConfig) -> UpscalerStackStatus {
    if let Ok((tag, _, _)) = fetch_latest_optiscaler_release().await {
        set_cached_latest_optiscaler_tag(tag);
    }
    get_upscaler_stack_status(cfg)
}

async fn fetch_latest_optiscaler_release() -> Result<(String, String, String), String> {
    let client = reqwest::Client::builder()
        .user_agent("RAGE-Workshop/1.3")
        .timeout(Duration::from_secs(20))
        .build()
        .map_err(|e| format!("HTTP client error: {e}"))?;

    if let Ok(resp) = client
        .get(format!("https://api.github.com/repos/{OPTISCALER_REPO}/releases?per_page=8"))
        .header(reqwest::header::ACCEPT, "application/vnd.github+json")
        .send()
        .await
    {
        if resp.status().is_success() {
            if let Ok(rels) = resp.json::<Vec<ApiRelease>>().await {
                let picked = rels
                    .iter()
                    .find(|r| !r.draft && !r.prerelease)
                    .or_else(|| rels.iter().find(|r| !r.draft));
                if let Some(rel) = picked {
                    if let Some(asset) = rel.assets.iter().find(|a| {
                        let l = a.name.to_ascii_lowercase();
                        (l.ends_with(".7z") || l.ends_with(".zip")) && !l.contains("source")
                    }) {
                        return Ok((
                            rel.tag_name.clone(),
                            asset.name.clone(),
                            asset.browser_download_url.clone(),
                        ));
                    }
                }
            }
        }
    }

    // Fallback to `/releases/latest` HTML redirect
    let web = client
        .get(format!("https://github.com/{OPTISCALER_REPO}/releases/latest"))
        .send()
        .await
        .map_err(|e| format!("Сеть недоступна для загрузки OptiScaler: {e}"))?;
    let final_url = web.url().as_str().to_string();
    let tag = final_url
        .rsplit("/tag/")
        .next()
        .unwrap_or("")
        .trim()
        .to_string();
    if tag.is_empty() || tag.contains('/') {
        return Err("Не удалось определить последний релиз OptiScaler на GitHub.".into());
    }
    let html = client
        .get(format!(
            "https://github.com/{OPTISCALER_REPO}/releases/expanded_assets/{tag}"
        ))
        .send()
        .await
        .map_err(|e| format!("Ошибка чтения списка файлов OptiScaler: {e}"))?
        .text()
        .await
        .map_err(|e| format!("Ошибка ответа GitHub: {e}"))?;

    let prefix = format!("/{OPTISCALER_REPO}/releases/download/{tag}/");
    for chunk in html.split(&prefix).skip(1) {
        if let Some(end) = chunk.find('"') {
            let fname = &chunk[..end];
            let lower = fname.to_ascii_lowercase();
            if lower.ends_with(".7z") || lower.ends_with(".zip") {
                return Ok((
                    tag.clone(),
                    fname.to_string(),
                    format!("https://github.com/{OPTISCALER_REPO}/releases/download/{tag}/{fname}"),
                ));
            }
        }
    }
    Err("Не найден архив OptiScaler (.7z/.zip) в последнем релизе.".into())
}

async fn download_to_file(
    app: Option<&AppHandle>,
    task_id: &str,
    url: &str,
    dest: &Path,
    label: &str,
) -> Result<(), String> {
    if let Some(parent) = dest.parent() {
        fs::create_dir_all(parent).map_err(|e| format!("Create dir: {e}"))?;
    }
    let client = reqwest::Client::builder()
        .user_agent("RAGE-Workshop/1.3")
        .timeout(Duration::from_secs(300))
        .build()
        .map_err(|e| format!("HTTP error: {e}"))?;
    let resp = client
        .get(url)
        .send()
        .await
        .map_err(|e| format!("Ошибка загрузки {label}: {e}"))?;
    if !resp.status().is_success() {
        return Err(format!(
            "Ошибка загрузки {label}: HTTP {}",
            resp.status().as_u16()
        ));
    }
    let total = resp.content_length().unwrap_or(0);
    let mut f = File::create(dest).map_err(|e| format!("Create file: {e}"))?;
    let mut stream = resp.bytes_stream();
    let mut got = 0u64;
    let started = Instant::now();
    let mut last_emit = Instant::now();

    while let Some(chunk_res) = stream.next().await {
        let chunk = chunk_res.map_err(|e| format!("Ошибка потока {label}: {e}"))?;
        f.write_all(&chunk).map_err(|e| format!("Ошибка записи: {e}"))?;
        got += chunk.len() as u64;
        if last_emit.elapsed() >= Duration::from_millis(120) {
            let speed = (got as f64 / 1_048_576.0) / started.elapsed().as_secs_f64().max(0.001);
            let pct = if total > 0 {
                (got as f64 / total as f64) * 70.0
            } else {
                35.0
            };
            emit_step(
                app,
                task_id,
                "downloading",
                pct,
                format!(
                    "{label}: {:.1} / {:.1} МБ",
                    got as f64 / 1_048_576.0,
                    total as f64 / 1_048_576.0
                ),
                Some(speed),
                false,
                None,
            );
            last_emit = Instant::now();
        }
    }
    f.flush().ok();
    Ok(())
}

pub fn install_optiscaler_from_extracted(
    extracted_root: &Path,
    bin_dir: &Path,
    version_tag: &str,
    mode: &str,
    shortcut_key: &str,
) -> Result<OptiScalerMarker, String> {
    if !bin_dir.is_dir() {
        fs::create_dir_all(bin_dir).map_err(|e| format!("Create bin dir: {e}"))?;
    }

    // Locate OptiScaler.dll (root or nested single directory)
    let mut base_dir = None;
    for entry in walkdir::WalkDir::new(extracted_root)
        .max_depth(3)
        .into_iter()
        .flatten()
    {
        if entry.file_type().is_file()
            && entry
                .file_name()
                .to_string_lossy()
                .eq_ignore_ascii_case("OptiScaler.dll")
        {
            base_dir = entry.path().parent().map(Path::to_path_buf);
            break;
        }
    }
    let src_dir = base_dir.ok_or_else(|| {
        "В архиве/папке не найден OptiScaler.dll — это не корректный пакет OptiScaler.".to_string()
    })?;

    let mut installed_files = Vec::new();
    let dxgi_dst = bin_dir.join("dxgi.dll");
    let src_dll = src_dir.join("OptiScaler.dll");
    fs::copy(&src_dll, &dxgi_dst)
        .map_err(|e| format!("Не удалось скопировать OptiScaler.dll -> dxgi.dll (закройте игру): {e}"))?;
    installed_files.push("dxgi.dll".to_string());

    let support_files = [
        "libxess_fg.dll",
        "libxell.dll",
        "libxess.dll",
        "libxess_dx11.dll",
        "fakenvapi.dll",
        "fakenvapi.ini",
        "dlssg_to_fsr3_amd_is_better.dll",
        "amd_fidelityfx_dx12.dll",
        "amd_fidelityfx_framegeneration_dx12.dll",
        "amd_fidelityfx_upscaler_dx12.dll",
    ];
    for fname in support_files {
        let s = src_dir.join(fname);
        if s.is_file() {
            let d = bin_dir.join(fname);
            fs::copy(&s, &d).map_err(|e| format!("Копирование {fname}: {e}"))?;
            installed_files.push(fname.to_string());
        }
    }

    let d3d_sub = src_dir.join("D3D12_Optiscaler");
    if d3d_sub.is_dir() {
        let dst_sub = bin_dir.join("D3D12_Optiscaler");
        let _ = fs::create_dir_all(&dst_sub);
        if let Ok(rd) = fs::read_dir(&d3d_sub) {
            for e in rd.flatten() {
                if e.file_type().is_ok_and(|ft| ft.is_file()) {
                    let name = e.file_name().to_string_lossy().to_string();
                    let _ = fs::copy(e.path(), dst_sub.join(&name));
                    installed_files.push(format!("D3D12_Optiscaler/{name}"));
                }
            }
        }
    }

    // Also mirror Intel XeFG / XeSS into bin\streamline\? No, OptiScaler reads libxess_fg.dll beside dxgi.dll.
    let ini_dst = bin_dir.join("OptiScaler.ini");
    let template_ini = if ini_dst.is_file() {
        fs::read_to_string(&ini_dst).ok()
    } else {
        fs::read_to_string(src_dir.join("OptiScaler.ini")).ok()
    };
    let norm_key = normalize_shortcut_key(shortcut_key);
    let updates = optiscaler_updates_for_mode_ext(mode, &norm_key, true);
    let patched_ini = apply_owned_ini_updates(template_ini.as_deref(), &updates);
    fs::write(&ini_dst, patched_ini)
        .map_err(|e| format!("Не удалось записать OptiScaler.ini: {e}"))?;
    installed_files.push("OptiScaler.ini".to_string());

    let real_ver = read_pe_file_version(&dxgi_dst).unwrap_or_else(|| version_tag.to_string());
    let marker = OptiScalerMarker {
        version: real_ver,
        release_tag: version_tag.to_string(),
        proxy_file: "dxgi.dll".to_string(),
        mode: mode.to_string(),
        shortcut_key: norm_key,
        installed_files,
    };
    if let Ok(json) = serde_json::to_string_pretty(&marker) {
        let _ = fs::write(bin_dir.join(OPTISCALER_MARKER_FILE), json);
    }

    Ok(marker)
}

pub async fn install_optiscaler(
    app: Option<&AppHandle>,
    cfg: &LauncherConfig,
    local_source: Option<&str>,
    mode: &str,
    shortcut_key: &str,
    task_id: &str,
) -> Result<UpscalerStackStatus, String> {
    let bin_dir = active_bin_dir(cfg)
        .ok_or_else(|| "Не задан исполняемый файл активного порта.".to_string())?;
    let work_dir = resolve_workshop_root(cfg)
        .join("downloads")
        .join("_optiscaler_work");

    if let Some(src_raw) = local_source.map(str::trim).filter(|s| !s.is_empty()) {
        let src_path = PathBuf::from(src_raw);
        if src_path.is_dir() {
            emit_step(app, task_id, "installing", 40.0, "Копирование файлов OptiScaler...".into(), None, false, None);
            install_optiscaler_from_extracted(&src_path, &bin_dir, "local", mode, shortcut_key)?;
        } else if src_path.is_file() {
            emit_step(app, task_id, "extracting", 35.0, "Распаковка архива OptiScaler...".into(), None, false, None);
            extract_archive_generic(&src_path, &work_dir)?;
            emit_step(app, task_id, "installing", 75.0, "Установка OptiScaler + XeFG и настройка OptiScaler.ini...".into(), None, false, None);
            let res = install_optiscaler_from_extracted(&work_dir, &bin_dir, "local", mode, shortcut_key);
            let _ = fs::remove_dir_all(&work_dir);
            res?;
        } else {
            return Err(format!("Файл или папка не найдена: {}", src_path.display()));
        }
    } else {
        emit_step(app, task_id, "checking", 5.0, "Поиск последнего релиза OptiScaler на GitHub...".into(), None, false, None);
        let (tag, asset_name, url) = fetch_latest_optiscaler_release().await?;
        let dl_path = resolve_workshop_root(cfg).join("downloads").join(&asset_name);
        download_to_file(app, task_id, &url, &dl_path, &format!("OptiScaler {tag}")).await?;
        emit_step(app, task_id, "extracting", 76.0, "Распаковка OptiScaler + Intel XeFG...".into(), None, false, None);
        extract_archive_generic(&dl_path, &work_dir)?;
        emit_step(app, task_id, "installing", 90.0, "Настройка dxgi.dll и OptiScaler.ini...".into(), None, false, None);
        let res = install_optiscaler_from_extracted(&work_dir, &bin_dir, &tag, mode, shortcut_key);
        let _ = fs::remove_dir_all(&work_dir);
        let _ = fs::remove_file(&dl_path);
        res?;
    }

    emit_step(
        app,
        task_id,
        "done",
        100.0,
        "OptiScaler + XeFG установлен и настроен под Streamline.".into(),
        None,
        true,
        None,
    );
    Ok(get_upscaler_stack_status(cfg))
}

pub fn install_streamline_or_dlss_archive_into_bin(
    source_path: &Path,
    bin_dir: &Path,
) -> Result<Vec<String>, String> {
    if !source_path.is_file() {
        return Err(format!("Архив не найден: {}", source_path.display()));
    }
    let sl_dir = bin_dir.join("streamline");
    let dlss_dir = bin_dir.join("dlss");
    fs::create_dir_all(&sl_dir).map_err(|e| format!("Create streamline dir: {e}"))?;
    fs::create_dir_all(&dlss_dir).map_err(|e| format!("Create dlss dir: {e}"))?;

    let tmp = bin_dir.join("_sl_extract_tmp");
    extract_archive_generic(source_path, &tmp)?;

    // Prefer production x64 binaries (`bin/x64/` or root) and strictly ignore `development/`, `x86/`, `arm64/`, `_artifacts/` debug builds.
    let mut candidates: Vec<(String, PathBuf, usize)> = Vec::new();
    for entry in walkdir::WalkDir::new(&tmp).into_iter().flatten() {
        if !entry.file_type().is_file() {
            continue;
        }
        let path = entry.path().to_path_buf();
        let norm = path.to_string_lossy().replace('\\', "/").to_ascii_lowercase();
        if !norm.ends_with(".dll") {
            continue;
        }
        if norm.contains("/development/")
            || norm.contains("/x86/")
            || norm.contains("/arm64/")
            || norm.contains("/_artifacts/")
        {
            continue;
        }
        let fname = entry.file_name().to_string_lossy().to_string();
        let lower_name = fname.to_ascii_lowercase();
        let relevant = lower_name.starts_with("sl.")
            || lower_name.starts_with("nvngx_dlss")
            || lower_name == "nvlowlatencyvk.dll";
        if !relevant {
            continue;
        }
        let prio = if norm.contains("/bin/x64/") {
            0
        } else if norm.contains("/x64/") {
            1
        } else {
            2
        };
        candidates.push((fname, path, prio));
    }

    candidates.sort_by_key(|c| c.2);
    let mut installed = Vec::new();
    let mut seen = BTreeSet::new();
    for (fname, src, _) in candidates {
        let key = fname.to_ascii_lowercase();
        if !seen.insert(key.clone()) {
            continue;
        }
        // Always copy Streamline & NGX DLLs into `<bin>\streamline\` (required by both OptiScaler and larp)
        let dst_sl = sl_dir.join(&fname);
        fs::copy(&src, &dst_sl).map_err(|e| format!("Копирование {fname} в streamline/: {e}"))?;
        // Mirror core NGX / Streamline files into `<bin>\dlss\` so both paths stay synchronized
        if key.starts_with("nvngx_dlss")
            || matches!(
                key.as_str(),
                "sl.interposer.dll"
                    | "sl.common.dll"
                    | "sl.dlss.dll"
                    | "sl.dlss_g.dll"
                    | "sl.dlss_d.dll"
                    | "sl.pcl.dll"
                    | "sl.reflex.dll"
            )
        {
            let _ = fs::copy(&src, dlss_dir.join(&fname));
        }
        installed.push(fname);
    }

    let _ = fs::remove_dir_all(&tmp);
    if installed.is_empty() {
        return Err(
            "В архиве не найдены DLL Streamline / DLSS / DLSS-G (`sl.*.dll`, `nvngx_dlss*.dll`)."
                .into(),
        );
    }

    let ver = read_pe_file_version(&sl_dir.join("sl.interposer.dll"))
        .or_else(|| read_pe_file_version(&sl_dir.join("nvngx_dlssg.dll")))
        .or_else(|| read_pe_file_version(&sl_dir.join("nvngx_dlss.dll")))
        .unwrap_or_else(|| "installed".into());
    let marker = StreamlineMarker {
        version: ver,
        source_file: source_path
            .file_name()
            .and_then(|s| s.to_str())
            .unwrap_or("")
            .to_string(),
        files: installed.clone(),
    };
    if let Ok(json) = serde_json::to_string_pretty(&marker) {
        let _ = fs::write(sl_dir.join(STREAMLINE_MARKER_FILE), json);
    }

    Ok(installed)
}

pub fn install_streamline_archives(
    cfg: &LauncherConfig,
    paths: &[String],
) -> Result<UpscalerStackStatus, String> {
    let bin_dir = active_bin_dir(cfg)
        .ok_or_else(|| "Не задан исполняемый файл активного порта.".to_string())?;
    let mut total_copied = 0usize;
    for p in paths {
        let trimmed = p.trim();
        if trimmed.is_empty() {
            continue;
        }
        let installed = install_streamline_or_dlss_archive_into_bin(Path::new(trimmed), &bin_dir)?;
        total_copied += installed.len();
    }
    if total_copied == 0 {
        return Err("Не выбрано ни одного архива Streamline / DLSS.".into());
    }
    Ok(get_upscaler_stack_status(cfg))
}

pub fn configure_optiscaler(
    cfg: &LauncherConfig,
    mode: &str,
    shortcut_key: &str,
) -> Result<UpscalerStackStatus, String> {
    let bin_dir = active_bin_dir(cfg)
        .ok_or_else(|| "Не задан исполняемый файл активного порта.".to_string())?;
    let ini_path = bin_dir.join("OptiScaler.ini");
    let existing = fs::read_to_string(&ini_path).ok();
    let norm_key = normalize_shortcut_key(shortcut_key);
    let updates = optiscaler_updates_for_mode_ext(
        mode,
        &norm_key,
        cfg.launch_options.optiscaler_manual_input_polling,
    );
    let patched = apply_owned_ini_updates(existing.as_deref(), &updates);
    fs::write(&ini_path, patched)
        .map_err(|e| format!("Не удалось обновить OptiScaler.ini: {e}"))?;

    if let Some((proxy, ver, _, prev_m)) = detect_optiscaler_proxy(&bin_dir) {
        let marker = OptiScalerMarker {
            version: ver.unwrap_or_else(|| "installed".into()),
            release_tag: prev_m.release_tag,
            proxy_file: proxy.to_string(),
            mode: mode.to_string(),
            shortcut_key: norm_key,
            installed_files: prev_m.installed_files,
        };
        if let Ok(json) = serde_json::to_string_pretty(&marker) {
            let _ = fs::write(bin_dir.join(OPTISCALER_MARKER_FILE), json);
        }
    }

    Ok(get_upscaler_stack_status(cfg))
}

/// Patches ONLY `[Menu] ShortcutKey` (plus `FGShortcutKey=-1` if End `0x23` is chosen)
/// and `[Hotfix] ManualInputPolling` in `OptiScaler.ini`, NEVER clobbering `[FrameGen]` or `[XeFG]`.
pub fn set_optiscaler_shortcut_in_dir(
    bin_dir: &Path,
    shortcut_key: &str,
    manual_input_polling: bool,
) -> Result<(), String> {
    let ini_path = bin_dir.join("OptiScaler.ini");
    let existing = fs::read_to_string(&ini_path).ok();
    let norm_key = normalize_shortcut_key(shortcut_key);
    let updates = optiscaler_shortcut_only_updates(&norm_key, manual_input_polling);
    let patched = apply_owned_ini_updates(existing.as_deref(), &updates);
    fs::write(&ini_path, patched)
        .map_err(|e| format!("Не удалось обновить клавишу в OptiScaler.ini: {e}"))?;

    if let Some((proxy, ver, _, prev_m)) = detect_optiscaler_proxy(bin_dir) {
        let marker = OptiScalerMarker {
            version: ver.unwrap_or_else(|| "installed".into()),
            release_tag: prev_m.release_tag,
            proxy_file: proxy.to_string(),
            mode: prev_m.mode,
            shortcut_key: norm_key,
            installed_files: prev_m.installed_files,
        };
        if let Ok(json) = serde_json::to_string_pretty(&marker) {
            let _ = fs::write(bin_dir.join(OPTISCALER_MARKER_FILE), json);
        }
    }
    Ok(())
}

pub fn set_optiscaler_shortcut(
    cfg: &LauncherConfig,
    shortcut_key: &str,
    manual_input_polling: bool,
) -> Result<UpscalerStackStatus, String> {
    if let Some(bin_dir) = active_bin_dir(cfg) {
        if detect_optiscaler_proxy(&bin_dir).is_some() || bin_dir.join("OptiScaler.ini").is_file() {
            set_optiscaler_shortcut_in_dir(&bin_dir, shortcut_key, manual_input_polling)?;
        }
    }
    Ok(get_upscaler_stack_status(cfg))
}

pub fn uninstall_optiscaler(cfg: &LauncherConfig) -> Result<UpscalerStackStatus, String> {
    let bin_dir = active_bin_dir(cfg)
        .ok_or_else(|| "Не задан исполняемый файл активного порта.".to_string())?;
    if let Some((proxy, _, _, _)) = detect_optiscaler_proxy(&bin_dir) {
        let _ = fs::remove_file(bin_dir.join(proxy));
        let _ = fs::remove_file(bin_dir.join(format!("{proxy}.disabled")));
    }
    for f in [
        "dxgi.dll.disabled",
        "winmm.dll.disabled",
        "version.dll.disabled",
        "dbghelp.dll.disabled",
        "OptiScaler.ini",
        "OptiScaler.log",
        "libxess_fg.dll",
        "libxell.dll",
        "libxess.dll",
        "libxess_dx11.dll",
        "fakenvapi.dll",
        "fakenvapi.ini",
        "fakenvapi.log",
        "dlssg_to_fsr3_amd_is_better.dll",
        "amd_fidelityfx_dx12.dll",
        "amd_fidelityfx_framegeneration_dx12.dll",
        "amd_fidelityfx_upscaler_dx12.dll",
        OPTISCALER_MARKER_FILE,
    ] {
        let p = bin_dir.join(f);
        if p.is_file() {
            let _ = fs::remove_file(&p);
        }
    }
    let d3d_sub = bin_dir.join("D3D12_Optiscaler");
    if d3d_sub.is_dir() {
        let _ = fs::remove_dir_all(&d3d_sub);
    }
    Ok(get_upscaler_stack_status(cfg))
}

/// Ensures `OptiScaler.ini` matches `LaunchOptions` right before launch when OptiScaler is present.
/// Always syncs `ShortcutKey` + `ManualInputPolling` (even when `optiscaler_mode == "auto"`).
pub fn sync_optiscaler_before_launch(bin_dir: &Path, opts: &LaunchOptions) {
    if is_optiscaler_dxgi_present(bin_dir).is_none() {
        return;
    }
    let ini_path = bin_dir.join("OptiScaler.ini");
    let existing = fs::read_to_string(&ini_path).ok();
    let norm_key = normalize_shortcut_key(&opts.optiscaler_shortcut_key);
    let mode_trimmed = opts.optiscaler_mode.trim();

    if mode_trimmed.eq_ignore_ascii_case("auto") || mode_trimmed.is_empty() {
        let updates =
            optiscaler_shortcut_only_updates(&norm_key, opts.optiscaler_manual_input_polling);
        let patched = apply_owned_ini_updates(existing.as_deref(), &updates);
        let _ = fs::write(&ini_path, patched);
        return;
    }

    let effective_mode = if mode_trimmed == "dlss_xefg_2x" && opts.frame_gen == "3x" {
        "dlss_xefg_3x"
    } else if mode_trimmed == "dlss_xefg_2x" && opts.frame_gen == "4x" {
        "dlss_xefg_4x"
    } else {
        mode_trimmed
    };
    let updates = optiscaler_updates_for_mode_ext(
        effective_mode,
        &norm_key,
        opts.optiscaler_manual_input_polling,
    );
    let patched = apply_owned_ini_updates(existing.as_deref(), &updates);
    let _ = fs::write(&ini_path, patched);
}

#[cfg(test)]
mod tests {
    use super::*;
    use zip::write::SimpleFileOptions;

    #[test]
    fn patch_ini_updates_existing_and_adds_missing_sections() {
        let sample = "[Upscalers]\r\nDx12Upscaler=auto\r\n\r\n[FrameGen]\r\nEnabled=auto\r\nFGInput=auto\r\n";
        let updates = optiscaler_updates_for_mode_ext("dlss_xefg_2x", "0x2d", true);
        let out = apply_owned_ini_updates(Some(sample), &updates);
        assert_eq!(parse_ini_key(&out, "Upscalers", "Dx12Upscaler").as_deref(), Some("dlss"));
        assert_eq!(parse_ini_key(&out, "FrameGen", "Enabled").as_deref(), Some("true"));
        assert_eq!(parse_ini_key(&out, "FrameGen", "FGInput").as_deref(), Some("dlssg"));
        assert_eq!(parse_ini_key(&out, "FrameGen", "FGOutput").as_deref(), Some("xefg"));
        assert_eq!(parse_ini_key(&out, "XeFG", "InterpolationCount").as_deref(), Some("1"));
        assert_eq!(parse_ini_key(&out, "Menu", "ShortcutKey").as_deref(), Some("0x2D"));
        assert_eq!(parse_ini_key(&out, "Hotfix", "ManualInputPolling").as_deref(), Some("true"));
    }

    #[test]
    fn shortcut_only_patch_preserves_framegen_and_handles_end_key_and_mfg3x() {
        assert_eq!(normalize_shortcut_key("auto"), "0x24");
        assert_eq!(normalize_shortcut_key("0x2d"), "0x2D");
        assert_eq!(normalize_shortcut_key("45"), "0x2D");
        assert_eq!(normalize_shortcut_key("-1"), "-1");
        assert_eq!(detect_xefg_max_multiplier(true, Some("1.3.1")), 2);
        assert_eq!(detect_xefg_max_multiplier(true, Some("2.0.0")), 4);
        assert_eq!(detect_xefg_max_multiplier(false, None), 0);

        let tmp = tempfile::tempdir().unwrap();
        let bin = tmp.path().join("bin");
        fs::create_dir_all(&bin).unwrap();
        fs::write(bin.join("dxgi.dll"), b"MZ...OptiScaler...").unwrap();
        let ini_path = bin.join("OptiScaler.ini");
        fs::write(
            &ini_path,
            "[FrameGen]\r\nEnabled=true\r\nFGInput=dlssg\r\nFGOutput=xefg\r\n[XeFG]\r\nInterpolationCount=2\r\n[Menu]\r\nShortcutKey=auto\r\n",
        )
        .unwrap();

        // Changing shortcut to End (0x23) patches ONLY Menu + Hotfix and sets FGShortcutKey=-1 without touching [FrameGen] / [XeFG]
        set_optiscaler_shortcut_in_dir(&bin, "0x23", true).unwrap();
        let after = fs::read_to_string(&ini_path).unwrap();
        assert_eq!(parse_ini_key(&after, "Menu", "ShortcutKey").as_deref(), Some("0x23"));
        assert_eq!(parse_ini_key(&after, "Menu", "FGShortcutKey").as_deref(), Some("-1"));
        assert_eq!(parse_ini_key(&after, "Hotfix", "ManualInputPolling").as_deref(), Some("true"));
        assert_eq!(parse_ini_key(&after, "FrameGen", "FGOutput").as_deref(), Some("xefg"));
        assert_eq!(parse_ini_key(&after, "XeFG", "InterpolationCount").as_deref(), Some("2"));

        // Mode `dlss_sl_mfg_3x` disables OptiScaler FG and enables HookOriginalNvngxOnly=true
        let mut opts = crate::config::builtin_presets()
            .into_iter()
            .find(|p| p.id == "OptiStreamlineMFG3x")
            .unwrap()
            .options;
        opts.optiscaler_shortcut_key = "0x24".into();
        sync_optiscaler_before_launch(&bin, &opts);
        let mfg_ini = fs::read_to_string(&ini_path).unwrap();
        assert_eq!(parse_ini_key(&mfg_ini, "Upscalers", "Dx12Upscaler").as_deref(), Some("dlss"));
        assert_eq!(parse_ini_key(&mfg_ini, "FrameGen", "Enabled").as_deref(), Some("false"));
        assert_eq!(parse_ini_key(&mfg_ini, "FrameGen", "FGInput").as_deref(), Some("nofg"));
        assert_eq!(parse_ini_key(&mfg_ini, "FrameGen", "FGOutput").as_deref(), Some("nofg"));
        assert_eq!(parse_ini_key(&mfg_ini, "Hooks", "HookOriginalNvngxOnly").as_deref(), Some("true"));
        assert_eq!(parse_ini_key(&mfg_ini, "Menu", "ShortcutKey").as_deref(), Some("0x24"));
        assert_eq!(parse_ini_key(&mfg_ini, "Hotfix", "ManualInputPolling").as_deref(), Some("true"));
    }

    #[test]
    fn streamline_zip_install_puts_production_dlls_into_streamline_and_dlss() {
        let tmp = tempfile::tempdir().unwrap();
        let bin = tmp.path().join("bin");
        fs::create_dir_all(&bin).unwrap();
        let zip_path = tmp.path().join("sl.zip");
        {
            let f = File::create(&zip_path).unwrap();
            let mut zw = zip::ZipWriter::new(f);
            let opts = SimpleFileOptions::default();
            zw.start_file("bin/x64/sl.interposer.dll", opts).unwrap();
            zw.write_all(b"PROD_SL").unwrap();
            zw.start_file("bin/x64/sl.dlss_g.dll", opts).unwrap();
            zw.write_all(b"PROD_SL_G").unwrap();
            zw.start_file("bin/x64/nvngx_dlss.dll", opts).unwrap();
            zw.write_all(b"PROD_DLSS").unwrap();
            zw.start_file("bin/x64/development/sl.interposer.dll", opts).unwrap();
            zw.write_all(b"DEV_SL").unwrap();
            zw.finish().unwrap();
        }
        let installed = install_streamline_or_dlss_archive_into_bin(&zip_path, &bin).unwrap();
        assert_eq!(installed.len(), 3);
        assert_eq!(fs::read(bin.join("streamline/sl.interposer.dll")).unwrap(), b"PROD_SL");
        assert_eq!(fs::read(bin.join("dlss/nvngx_dlss.dll")).unwrap(), b"PROD_DLSS");
    }

    #[test]
    fn should_enable_optiscaler_only_for_opti_preset_or_explicit_mode() {
        let mut opts = crate::config::builtin_presets().remove(0).options;
        opts.preset_id = "DLSS3x".into();
        opts.optiscaler_mode = "auto".into();
        assert!(!should_enable_optiscaler(&opts));

        opts.optiscaler_mode = "off".into();
        assert!(!should_enable_optiscaler(&opts));

        opts.preset_id = "OptiStreamlineXeFG2x".into();
        opts.optiscaler_mode = "dlss_xefg_2x".into();
        assert!(should_enable_optiscaler(&opts));

        opts.optiscaler_mode = "off".into();
        assert!(!should_enable_optiscaler(&opts));

        opts.preset_id = "DLSS3x".into();
        opts.optiscaler_mode = "dlss_xefg_3x".into();
        assert!(should_enable_optiscaler(&opts));
    }

    #[test]
    fn runtime_toggle_parks_and_restores_optiscaler_dxgi() {
        let tmp = tempfile::tempdir().unwrap();
        let bin = tmp.path().join("bin");
        fs::create_dir_all(&bin).unwrap();
        let dxgi = bin.join("dxgi.dll");
        fs::write(&dxgi, b"MZ...OptiScaler...").unwrap();

        set_optiscaler_runtime_active(&bin, false);
        assert!(!dxgi.exists());
        assert!(bin.join("dxgi.dll.disabled").is_file());
        assert!(detect_optiscaler_proxy(&bin).is_some());
        assert!(is_optiscaler_dxgi_present(&bin).is_none());

        set_optiscaler_runtime_active(&bin, true);
        assert!(dxgi.is_file());
        assert!(!bin.join("dxgi.dll.disabled").exists());
        assert!(is_optiscaler_dxgi_present(&bin).is_some());
    }

    #[test]
    fn optiscaler_version_check_handles_v_final_tags() {
        assert!(!is_optiscaler_update_available(
            Some("v0.9.5-final"),
            Some("0.9.5.5"),
            "v0.9.5-final"
        ));
        assert!(!is_optiscaler_update_available(
            None,
            Some("0.9.5.5"),
            "v0.9.5-final"
        ));
        assert!(is_optiscaler_update_available(
            None,
            Some("0.9.5.5"),
            "v0.9.6"
        ));
    }
}
