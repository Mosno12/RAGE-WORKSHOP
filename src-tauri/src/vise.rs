use std::fs::{self, File};
use std::io::{self, Write};
use std::path::{Component, Path, PathBuf};
use std::time::{Duration, Instant};

use futures_util::StreamExt;
use serde::{Deserialize, Serialize};
use sha2::{Digest, Sha256};
use tauri::{AppHandle, Emitter};

use crate::models::{LauncherConfig, TaskProgressEvent, ViseStatus};

const VISE_REPO: &str = "letilav0/VISE";
const VISE_MARKER_FILE: &str = ".rage-workshop-vise.json";
/// Bundled VISE components that conflict with RAGE Workshop / larp's native
/// Mouse & Keyboard engine (`larp_hle::modules::gameinput::mouse`), F5-F10 hotkeys,
/// or add unnecessary background demo scripts/plugins:
/// - `plugins/vise-mnk.asi`: injects a virtual XInput gamepad on top of native MnK,
///   causing doubled/corrupted keybinds.
/// - `plugins/hello.asi`: demo hello-world plugin with no gameplay utility.
/// - `scripts/vise_trainer.luau`: hijacks F5-F10 (F7 1st-person, F8 camera, F9 overlay,
///   F10 settings menu) while `vise-menu.asi` already provides the full trainer UI on F4/Insert.
/// - `scripts/reminder.luau`: demo periodic reminder script running in the background.
const VISE_CONFLICT_FILES: &[&str] = &[
    "plugins/vise-mnk.asi",
    "plugins/hello.asi",
    "scripts/vise_trainer.luau",
    "scripts/reminder.luau",
];

/// Required VISE files that must all exist for a healthy trainer installation.
pub const VISE_REQUIRED_FILES: &[&str] = &[
    "xinput1_4.dll",
    "vise_core.dll",
    "profiles/1.0.2.1.json",
    "profiles/natives.1.0.2.1.json",
    "plugins/vise-menu.asi",
    "vise.ini",
];

/// Verifies VISE installation & integrity inside `runner_dir`.
/// Returns `(installed, integrity_ok, missing_files)`.
pub fn check_vise_integrity(runner_dir: &Path) -> (bool, bool, Vec<String>) {
    let has_core = runner_dir.join("vise_core.dll").is_file();
    let has_menu = runner_dir.join("plugins/vise-menu.asi").is_file();
    let has_marker = runner_dir.join(VISE_MARKER_FILE).is_file();
    let has_xinput_bak = runner_dir.join("xinput1_4.dll").is_file()
        && runner_dir.join("xinput1_4.dll.bak").is_file();
    let installed = has_core || has_menu || has_marker || has_xinput_bak;

    if !installed {
        return (false, false, Vec::new());
    }

    let missing_files: Vec<String> = VISE_REQUIRED_FILES
        .iter()
        .filter(|rel| !runner_dir.join(rel).is_file())
        .map(|s| (*s).to_string())
        .collect();
    let integrity_ok = missing_files.is_empty();
    (true, integrity_ok, missing_files)
}

/// Disables conflicting or demo bundled VISE components inside `runner_dir`
/// by renaming them to `.disabled` (non-destructive and reversible).
/// Keeps `enable_luau_watch = true` and `enable_overlay = true` intact (and restores
/// them if an older launcher version previously forced them to `false`).
pub fn sanitize_vise_conflicts(runner_dir: &Path) -> Vec<String> {
    let mut disabled = Vec::new();
    for rel in VISE_CONFLICT_FILES {
        let active = runner_dir.join(rel);
        if !active.is_file() {
            continue;
        }
        let target_rel = format!("{rel}.disabled");
        let target = runner_dir.join(&target_rel);
        if target.is_file() {
            let _ = fs::remove_file(&target);
        }
        if fs::rename(&active, &target).is_ok() {
            disabled.push(target_rel);
        } else if *rel == "plugins/vise-mnk.asi" {
            // Fallback if DLL handle is busy: disable via vise-mnk.ini
            let ini = runner_dir.join("plugins").join("vise-mnk.ini");
            let _ = fs::write(&ini, "[vise-mnk]\nenabled = 0\n");
            disabled.push("plugins/vise-mnk.ini (enabled=0)".into());
        }
    }

    // Ensure `enable_luau_watch = true` and `enable_overlay = true` in `vise.ini`
    // (heals installs where an older launcher previously set `enable_luau_watch = false`).
    let vise_ini = runner_dir.join("vise.ini");
    if let Ok(content) = fs::read_to_string(&vise_ini) {
        let mut changed = false;
        let mut out_lines = Vec::new();
        for line in content.lines() {
            let trimmed = line.trim();
            if let Some((k, v)) = trimmed.split_once('=') {
                let key = k.trim();
                let val = v.trim();
                if key.eq_ignore_ascii_case("enable_luau_watch")
                    && val.eq_ignore_ascii_case("false")
                {
                    out_lines.push("enable_luau_watch = true".to_string());
                    changed = true;
                    continue;
                }
                if key.eq_ignore_ascii_case("enable_overlay")
                    && val.eq_ignore_ascii_case("false")
                {
                    out_lines.push("enable_overlay = true".to_string());
                    changed = true;
                    continue;
                }
            }
            out_lines.push(line.to_string());
        }
        if changed {
            let newline = if content.contains("\r\n") { "\r\n" } else { "\n" };
            let mut next = out_lines.join(newline);
            if content.ends_with('\n') {
                next.push_str(newline);
            }
            let _ = fs::write(&vise_ini, next);
        }
    }

    disabled
}

#[derive(Debug, Serialize, Deserialize)]
struct ViseInstallMarker {
    version: String,
    files: Vec<String>,
    backed_up_xinput: bool,
}

#[derive(Debug, Deserialize)]
struct ApiRelease {
    tag_name: String,
    assets: Vec<ApiAsset>,
}

#[derive(Debug, Deserialize)]
struct ApiAsset {
    name: String,
    browser_download_url: String,
}

fn active_runner_dir(cfg: &LauncherConfig) -> Option<PathBuf> {
    let port = cfg.ports.iter().find(|p| p.id == cfg.active_port_id)?;
    let exe = Path::new(port.exe_path.trim());
    if !port.exe_path.trim().is_empty() {
        if let Some(parent) = exe.parent() {
            if !parent.as_os_str().is_empty() {
                return Some(parent.to_path_buf());
            }
        }
    }
    None
}

fn sanitize_rel(name: &str) -> Option<PathBuf> {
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

/// Fetches latest VISE release metadata, falling back to GitHub HTML redirect +
/// `expanded_assets/<tag>` if the unauthenticated REST API hits a 403 rate limit.
async fn fetch_latest_vise_release() -> Option<(String, String, String, Option<String>)> {
    let client = reqwest::Client::builder()
        .user_agent("RAGE-Workshop/1.0")
        .timeout(Duration::from_secs(15))
        .build()
        .ok()?;

    // 1. Try official GitHub REST API first
    if let Ok(resp) = client
        .get(format!("https://api.github.com/repos/{VISE_REPO}/releases/latest"))
        .header(reqwest::header::ACCEPT, "application/vnd.github+json")
        .send()
        .await
    {
        if resp.status().is_success() {
            if let Ok(rel) = resp.json::<ApiRelease>().await {
                if let Some(win_asset) = rel.assets.iter().find(|a| {
                    let l = a.name.to_ascii_lowercase();
                    l.contains("runner-bundle") && l.contains("windows") && l.ends_with(".zip")
                }) {
                    let sha_url = rel
                        .assets
                        .iter()
                        .find(|a| a.name.to_ascii_lowercase().contains("sha256"))
                        .map(|a| a.browser_download_url.clone());
                    return Some((
                        rel.tag_name,
                        win_asset.name.clone(),
                        win_asset.browser_download_url.clone(),
                        sha_url,
                    ));
                }
            }
        }
    }

    // 2. Fallback: follow GitHub `/releases/latest` HTML redirect (no API rate limit!)
    let latest_resp = client
        .get(format!("https://github.com/{VISE_REPO}/releases/latest"))
        .send()
        .await
        .ok()?;
    let final_url = latest_resp.url().as_str().to_string();
    let tag = final_url.rsplit("/tag/").next()?.trim().to_string();
    if tag.is_empty() || tag.contains('/') || tag.contains('?') {
        return None;
    }

    let assets_html = client
        .get(format!(
            "https://github.com/{VISE_REPO}/releases/expanded_assets/{tag}"
        ))
        .send()
        .await
        .ok()?
        .text()
        .await
        .ok()?;

    let prefix = format!("/{VISE_REPO}/releases/download/{tag}/");
    let mut win_name: Option<String> = None;
    let mut sha_name: Option<String> = None;
    for chunk in assets_html.split(&prefix).skip(1) {
        if let Some(end) = chunk.find('"') {
            let fname = &chunk[..end];
            let lower = fname.to_ascii_lowercase();
            if lower.contains("runner-bundle") && lower.contains("windows") && lower.ends_with(".zip") {
                win_name = Some(fname.to_string());
            } else if lower.contains("sha256") {
                sha_name = Some(fname.to_string());
            }
        }
    }

    let asset_name = win_name?;
    let asset_url = format!("https://github.com/{VISE_REPO}/releases/download/{tag}/{asset_name}");
    let sha_url =
        sha_name.map(|s| format!("https://github.com/{VISE_REPO}/releases/download/{tag}/{s}"));
    Some((tag, asset_name, asset_url, sha_url))
}

pub async fn get_vise_status(cfg: &LauncherConfig) -> ViseStatus {
    let runner_dir = active_runner_dir(cfg);
    let (
        installed,
        integrity_ok,
        missing_files,
        installed_version,
        has_log,
        has_backup_xinput,
        runner_dir_str,
    ) = if let Some(ref dir) = runner_dir {
        let (inst, ok, missing) = check_vise_integrity(dir);
        let marker = fs::read_to_string(dir.join(VISE_MARKER_FILE))
            .ok()
            .and_then(|s| serde_json::from_str::<ViseInstallMarker>(&s).ok());
        (
            inst,
            ok,
            missing,
            marker.map(|m| m.version),
            dir.join("vise.log").is_file(),
            dir.join("xinput1_4.dll.bak").is_file(),
            dir.to_string_lossy().to_string(),
        )
    } else {
        (false, false, Vec::new(), None, false, false, String::new())
    };

    let latest = fetch_latest_vise_release().await;
    let (latest_version, latest_asset_name, latest_asset_url, latest_sha_url) = match latest {
        Some((tag, name, url, sha)) => (Some(tag), Some(name), Some(url), sha),
        None => (None, None, None, None),
    };

    ViseStatus {
        installed,
        integrity_ok,
        missing_files,
        runner_dir: runner_dir_str,
        installed_version,
        latest_version,
        latest_asset_name,
        latest_asset_url,
        latest_sha_url,
        has_log,
        has_backup_xinput,
    }
}

pub async fn install_vise_with_events(
    app: &AppHandle,
    cfg: &LauncherConfig,
    task_id: &str,
) -> Result<ViseStatus, String> {
    let runner_dir = active_runner_dir(cfg).ok_or_else(|| {
        "Active port executable is not configured. Select rage-workshop-port.exe or larp.exe first."
            .to_string()
    })?;
    if !runner_dir.is_dir() {
        return Err(format!(
            "Runner directory does not exist: {}",
            runner_dir.display()
        ));
    }

    let emit = |phase: &str, pct: f64, msg: String, speed: Option<f64>, done: bool| {
        let _ = app.emit(
            "task-progress",
            TaskProgressEvent {
                task_id: task_id.to_string(),
                phase: phase.into(),
                percent: pct.clamp(0.0, 100.0),
                message: msg,
                speed_mb_s: speed,
                done,
                error: None,
            },
        );
    };

    emit("checking", 5.0, "Fetching latest VISE release from GitHub...".into(), None, false);
    let (tag, asset_name, asset_url, sha_url) = fetch_latest_vise_release()
        .await
        .ok_or_else(|| "Unable to fetch latest VISE release from github.com/letilav0/VISE".to_string())?;

    let client = reqwest::Client::builder()
        .user_agent("RAGE-Workshop/1.0")
        .timeout(Duration::from_secs(180))
        .build()
        .map_err(|e| format!("HTTP client error: {e}"))?;

    // Optional SHA-256 lookup
    let mut expected_sha: Option<String> = None;
    if let Some(ref s_url) = sha_url {
        if let Ok(resp) = client.get(s_url).send().await {
            if resp.status().is_success() {
                if let Ok(txt) = resp.text().await {
                    for line in txt.lines() {
                        let first = line.split_whitespace().next().unwrap_or("").trim();
                        if first.len() == 64 && first.chars().all(|c| c.is_ascii_hexdigit()) && line.contains(&asset_name) {
                            expected_sha = Some(first.to_ascii_lowercase());
                            break;
                        }
                    }
                }
            }
        }
    }

    emit("downloading", 10.0, format!("Downloading {asset_name}..."), Some(0.0), false);
    let tmp_dir = std::env::temp_dir().join("rage-workshop-vise");
    fs::create_dir_all(&tmp_dir).map_err(|e| format!("Create temp dir: {e}"))?;
    let archive_path = tmp_dir.join(&asset_name);

    let resp = client
        .get(&asset_url)
        .send()
        .await
        .map_err(|e| format!("VISE download failed: {e}"))?;
    if !resp.status().is_success() {
        return Err(format!("VISE download HTTP {}", resp.status().as_u16()));
    }
    let total_bytes = resp.content_length().unwrap_or(0);
    let mut out_file = File::create(&archive_path).map_err(|e| format!("Create archive: {e}"))?;
    let mut hasher = Sha256::new();
    let mut stream = resp.bytes_stream();
    let mut downloaded = 0u64;
    let started = Instant::now();
    let mut last_emit = Instant::now();

    while let Some(chunk_res) = stream.next().await {
        let chunk = chunk_res.map_err(|e| format!("Stream error: {e}"))?;
        out_file.write_all(&chunk).map_err(|e| format!("Write chunk: {e}"))?;
        hasher.update(&chunk);
        downloaded += chunk.len() as u64;
        if last_emit.elapsed() >= Duration::from_millis(100) {
            let elapsed = started.elapsed().as_secs_f64().max(0.001);
            let speed = (downloaded as f64 / 1_048_576.0) / elapsed;
            let pct = if total_bytes > 0 {
                10.0 + (downloaded as f64 / total_bytes as f64) * 65.0
            } else {
                45.0
            };
            emit(
                "downloading",
                pct,
                format!(
                    "VISE {tag}: {:.1} / {:.1} MB",
                    downloaded as f64 / 1_048_576.0,
                    total_bytes as f64 / 1_048_576.0
                ),
                Some((speed * 10.0).round() / 10.0),
                false,
            );
            last_emit = Instant::now();
        }
    }
    out_file.flush().ok();
    drop(out_file);

    emit("verifying", 78.0, "Verifying VISE SHA-256...".into(), None, false);
    let actual_sha = hex::encode(hasher.finalize());
    if let Some(exp) = expected_sha {
        if exp != actual_sha {
            let _ = fs::remove_file(&archive_path);
            return Err(format!("VISE SHA-256 mismatch: expected {exp}, got {actual_sha}"));
        }
    }

    emit("extracting", 84.0, "Installing VISE next to port binary...".into(), None, false);
    let installed_files = extract_vise_bundle(&archive_path, &runner_dir, &tag)?;
    let _ = fs::remove_file(&archive_path);

    emit(
        "done",
        100.0,
        format!("VISE {tag} installed ({} files)", installed_files.len()),
        None,
        true,
    );
    Ok(get_vise_status(cfg).await)
}

pub fn extract_vise_bundle(
    archive_path: &Path,
    runner_dir: &Path,
    version: &str,
) -> Result<Vec<String>, String> {
    let f = File::open(archive_path).map_err(|e| format!("Open VISE zip: {e}"))?;
    let mut zip_arch = zip::ZipArchive::new(f).map_err(|e| format!("Invalid VISE zip: {e}"))?;

    // Check if zip has a single top-level directory wrapper (e.g. `VISE-Runner-Bundle-.../`)
    let mut top_prefixes: Vec<String> = Vec::new();
    for i in 0..zip_arch.len() {
        if let Ok(entry) = zip_arch.by_index(i) {
            if !entry.is_dir() {
                if let Some(rel) = sanitize_rel(entry.name()) {
                    if let Some(first) = rel.components().next() {
                        let s = first.as_os_str().to_string_lossy().to_string();
                        if !top_prefixes.contains(&s) {
                            top_prefixes.push(s);
                        }
                    }
                }
            }
        }
    }
    let strip_prefix = if top_prefixes.len() == 1
        && !top_prefixes[0].eq_ignore_ascii_case("plugins")
        && !top_prefixes[0].eq_ignore_ascii_case("profiles")
        && !top_prefixes[0].eq_ignore_ascii_case("scripts")
        && zip_arch.len() > 1
    {
        Some(top_prefixes[0].clone())
    } else {
        None
    };

    // Back up pre-existing non-VISE xinput1_4.dll once
    let existing_xinput = runner_dir.join("xinput1_4.dll");
    let backup_xinput = runner_dir.join("xinput1_4.dll.bak");
    let already_vise = runner_dir.join("vise_core.dll").is_file();
    let mut backed_up_xinput = backup_xinput.is_file();
    if existing_xinput.is_file() && !already_vise && !backup_xinput.is_file() {
        let _ = fs::copy(&existing_xinput, &backup_xinput);
        backed_up_xinput = true;
    }

    let mut installed_files = Vec::new();
    for i in 0..zip_arch.len() {
        let mut entry = zip_arch.by_index(i).map_err(|e| format!("Read zip entry: {e}"))?;
        if entry.is_dir() {
            continue;
        }
        let Some(mut rel) = sanitize_rel(entry.name()) else {
            continue;
        };
        if let Some(ref pref) = strip_prefix {
            if let Ok(stripped) = rel.strip_prefix(pref) {
                rel = stripped.to_path_buf();
            }
        }
        if rel.as_os_str().is_empty() {
            continue;
        }
        let fname = rel
            .file_name()
            .and_then(|s| s.to_str())
            .unwrap_or("")
            .to_ascii_lowercase();
        // Skip installer batch helper / README clutter when installing programmatically
        if fname == "install-vise.cmd" || fname == "sha256sums.txt" {
            continue;
        }
        let dest = runner_dir.join(&rel);
        // Preserve user's existing vise.ini on updates
        if fname == "vise.ini" && dest.is_file() {
            continue;
        }
        if let Some(parent) = dest.parent() {
            fs::create_dir_all(parent).map_err(|e| format!("Create dir: {e}"))?;
        }
        let mut out = File::create(&dest).map_err(|e| format!("Write {}: {e}", dest.display()))?;
        io::copy(&mut entry, &mut out).map_err(|e| format!("Extract {}: {e}", dest.display()))?;
        installed_files.push(rel.to_string_lossy().replace('\\', "/"));
    }

    let disabled_conflicts = sanitize_vise_conflicts(runner_dir);
    for entry in &mut installed_files {
        let disabled_name = format!("{entry}.disabled");
        if disabled_conflicts.iter().any(|d| d == &disabled_name) {
            *entry = disabled_name;
        }
    }

    let marker = ViseInstallMarker {
        version: version.to_string(),
        files: installed_files.clone(),
        backed_up_xinput,
    };
    if let Ok(json) = serde_json::to_string_pretty(&marker) {
        let _ = fs::write(runner_dir.join(VISE_MARKER_FILE), json);
    }

    Ok(installed_files)
}

pub fn uninstall_vise(cfg: &LauncherConfig) -> Result<(), String> {
    let runner_dir = active_runner_dir(cfg)
        .ok_or_else(|| "Active port executable directory is not configured.".to_string())?;

    // Guard against half-deleted DLLs when game/port is still running and locking xinput1_4.dll / vise_core.dll.
    let running = crate::github::find_running_processes_in_dir(&runner_dir);
    if !running.is_empty() {
        return Err(crate::github::format_port_running_error(&runner_dir, &running));
    }

    // Delete core DLLs first and propagate errors so we never delete profiles/ while leaving locked DLLs behind!
    for core_dll in ["xinput1_4.dll", "vise_core.dll", "plugins/vise-menu.asi"] {
        let p = runner_dir.join(core_dll);
        if p.is_file() {
            fs::remove_file(&p).map_err(|e| {
                format!(
                    "Не удалось удалить {} (закройте GTA 6 перед удалением VISE): {e}",
                    p.display()
                )
            })?;
        }
    }

    let marker_path = runner_dir.join(VISE_MARKER_FILE);
    if let Ok(txt) = fs::read_to_string(&marker_path) {
        if let Ok(marker) = serde_json::from_str::<ViseInstallMarker>(&txt) {
            for rel in &marker.files {
                if let Some(clean) = sanitize_rel(rel) {
                    let target = runner_dir.join(&clean);
                    if target.is_file() {
                        fs::remove_file(&target).map_err(|e| {
                            format!("Не удалось удалить {}: {e}", target.display())
                        })?;
                    }
                    let disabled_variant = runner_dir.join(format!("{rel}.disabled"));
                    if disabled_variant.is_file() {
                        fs::remove_file(&disabled_variant).map_err(|e| {
                            format!("Не удалось удалить {}: {e}", disabled_variant.display())
                        })?;
                    }
                }
            }
        }
        if marker_path.is_file() {
            fs::remove_file(&marker_path)
                .map_err(|e| format!("Не удалось удалить маркер VISE: {e}"))?;
        }
    }

    for extra_file in [
        "plugins/vise-mnk.asi.disabled",
        "plugins/vise-mnk.ini",
        "plugins/hello.asi.disabled",
        "scripts/vise_trainer.luau.disabled",
        "scripts/reminder.luau.disabled",
    ] {
        let p = runner_dir.join(extra_file);
        if p.is_file() {
            fs::remove_file(&p).map_err(|e| format!("Не удалось удалить {}: {e}", p.display()))?;
        }
    }
    // Remove empty VISE subdirs if empty
    for sub in ["profiles", "plugins", "scripts", "licenses"] {
        let d = runner_dir.join(sub);
        if d.is_dir() && fs::read_dir(&d).map(|mut r| r.next().is_none()).unwrap_or(false) {
            let _ = fs::remove_dir(d);
        }
    }
    // Restore backed-up xinput1_4.dll if one existed before VISE
    let backup = runner_dir.join("xinput1_4.dll.bak");
    if backup.is_file() {
        fs::rename(&backup, runner_dir.join("xinput1_4.dll"))
            .map_err(|e| format!("Не удалось восстановить xinput1_4.dll.bak: {e}"))?;
    }
    Ok(())
}

#[cfg(test)]
mod tests {
    use super::*;
    use zip::write::SimpleFileOptions;

    #[test]
    fn vise_bundle_install_preserves_ini_and_uninstalls_cleanly() {
        let tmp = tempfile::tempdir().unwrap();
        let runner_dir = tmp.path().join("runner");
        fs::create_dir_all(&runner_dir).unwrap();
        fs::write(runner_dir.join("xinput1_4.dll"), b"ORIG_XINPUT").unwrap();
        fs::write(
            runner_dir.join("vise.ini"),
            b"[vise]\ntick_hz = 120\nenable_luau_watch = true\n",
        )
        .unwrap();

        let zip_path = tmp.path().join("VISE-Runner-Bundle-0.3.1-windows-x64.zip");
        {
            let f = File::create(&zip_path).unwrap();
            let mut zw = zip::ZipWriter::new(f);
            let opts = SimpleFileOptions::default();
            zw.start_file("VISE/xinput1_4.dll", opts).unwrap();
            zw.write_all(b"VISE_PROXY").unwrap();
            zw.start_file("VISE/vise_core.dll", opts).unwrap();
            zw.write_all(b"VISE_CORE").unwrap();
            zw.start_file("VISE/vise.ini", opts).unwrap();
            zw.write_all(b"tick_hz = 60").unwrap();
            zw.start_file("VISE/profiles/1.0.2.1.json", opts).unwrap();
            zw.write_all(b"{}").unwrap();
            zw.start_file("VISE/profiles/natives.1.0.2.1.json", opts).unwrap();
            zw.write_all(b"{}").unwrap();
            zw.start_file("VISE/plugins/vise-menu.asi", opts).unwrap();
            zw.write_all(b"MENU").unwrap();
            zw.start_file("VISE/plugins/vise-mnk.asi", opts).unwrap();
            zw.write_all(b"MNK").unwrap();
            zw.start_file("VISE/plugins/hello.asi", opts).unwrap();
            zw.write_all(b"HELLO").unwrap();
            zw.start_file("VISE/scripts/vise_trainer.luau", opts).unwrap();
            zw.write_all(b"-- trainer").unwrap();
            zw.start_file("VISE/scripts/reminder.luau", opts).unwrap();
            zw.write_all(b"-- reminder").unwrap();
            zw.finish().unwrap();
        }

        let files = extract_vise_bundle(&zip_path, &runner_dir, "v0.3.1").unwrap();
        assert!(files.iter().any(|f| f == "vise_core.dll"));
        assert!(files.iter().any(|f| f == "plugins/vise-mnk.asi.disabled"));
        assert!(files.iter().any(|f| f == "plugins/hello.asi.disabled"));
        assert!(files.iter().any(|f| f == "scripts/vise_trainer.luau.disabled"));
        assert!(files.iter().any(|f| f == "scripts/reminder.luau.disabled"));
        assert_eq!(fs::read(runner_dir.join("xinput1_4.dll")).unwrap(), b"VISE_PROXY");
        assert_eq!(fs::read(runner_dir.join("xinput1_4.dll.bak")).unwrap(), b"ORIG_XINPUT");
        // enable_luau_watch MUST stay true (never rewritten to false!)
        assert_eq!(
            fs::read_to_string(runner_dir.join("vise.ini")).unwrap(),
            "[vise]\ntick_hz = 120\nenable_luau_watch = true\n"
        );
        // Full integrity check passes
        let (inst, ok, missing) = check_vise_integrity(&runner_dir);
        assert!(inst);
        assert!(ok);
        assert!(missing.is_empty());

        // Removing a profile marks VISE as installed but damaged/incomplete
        fs::remove_file(runner_dir.join("profiles/1.0.2.1.json")).unwrap();
        let (inst2, ok2, missing2) = check_vise_integrity(&runner_dir);
        assert!(inst2);
        assert!(!ok2);
        assert_eq!(missing2, vec!["profiles/1.0.2.1.json"]);
        // Restore profile before uninstall test
        fs::write(runner_dir.join("profiles/1.0.2.1.json"), b"{}").unwrap();

        assert!(runner_dir.join("plugins/vise-menu.asi").is_file());
        assert!(!runner_dir.join("plugins/vise-mnk.asi").exists());
        assert!(runner_dir.join("plugins/vise-mnk.asi.disabled").is_file());
        assert!(!runner_dir.join("plugins/hello.asi").exists());
        assert!(runner_dir.join("plugins/hello.asi.disabled").is_file());
        assert!(!runner_dir.join("scripts/vise_trainer.luau").exists());
        assert!(runner_dir.join("scripts/vise_trainer.luau.disabled").is_file());
        assert!(!runner_dir.join("scripts/reminder.luau").exists());
        assert!(runner_dir.join("scripts/reminder.luau.disabled").is_file());

        let mut cfg = crate::config::default_config();
        cfg.ports[0].exe_path = runner_dir.join("rage-workshop-port.exe").to_string_lossy().to_string();
        uninstall_vise(&cfg).unwrap();
        assert!(!runner_dir.join("vise_core.dll").exists());
        assert!(!runner_dir.join("plugins/vise-mnk.asi.disabled").exists());
        assert!(!runner_dir.join("plugins/hello.asi.disabled").exists());
        assert!(!runner_dir.join("scripts/vise_trainer.luau.disabled").exists());
        assert!(!runner_dir.join("scripts/reminder.luau.disabled").exists());
        assert_eq!(fs::read(runner_dir.join("xinput1_4.dll")).unwrap(), b"ORIG_XINPUT");

        // After clean uninstall, non-VISE original xinput1_4.dll alone does NOT count as VISE installed
        let (inst3, ok3, _) = check_vise_integrity(&runner_dir);
        assert!(!inst3);
        assert!(!ok3);
    }
}
