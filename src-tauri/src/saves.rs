use std::fs::{self, File};
use std::io::{self, Write};
use std::path::{Component, Path, PathBuf};
use std::time::{Duration, Instant};

use chrono::{DateTime, Local, Utc};
use futures_util::StreamExt;
use tauri::{AppHandle, Emitter};
use walkdir::WalkDir;
use zip::write::SimpleFileOptions;

use crate::config::resolve_larp_title_data_dir;
use crate::models::{LauncherConfig, SaveBackupEntry, SavesOverview, TaskProgressEvent};

const SAVE_100_GITHUB_URL: &str =
    "https://raw.githubusercontent.com/Mosno12/RAGE-WORKSHOP/main/assets/GTA6_saves_100.zip";
const SAVE_PROLOGUE_GITHUB_URL: &str =
    "https://raw.githubusercontent.com/Mosno12/RAGE-WORKSHOP/main/assets/GTA6_saves_prologue.zip";
const EMBEDDED_PROLOGUE_SAVE: &[u8] = include_bytes!("../../assets/GTA6_saves_prologue.zip");

fn dir_stats(dir: &Path) -> (u64, u64, Option<String>) {
    if !dir.is_dir() {
        return (0, 0, None);
    }
    let mut total_bytes = 0u64;
    let mut file_count = 0u64;
    let mut latest = None;
    for entry in WalkDir::new(dir).into_iter().flatten() {
        if entry.file_type().is_file() {
            file_count += 1;
            if let Ok(meta) = entry.metadata() {
                total_bytes += meta.len();
                if let Ok(mod_t) = meta.modified() {
                    if latest.is_none_or(|prev| mod_t > prev) {
                        latest = Some(mod_t);
                    }
                }
            }
        }
    }
    let modified_at = latest.map(|t| DateTime::<Utc>::from(t).to_rfc3339());
    (total_bytes, file_count, modified_at)
}

fn count_top_containers(saves_dir: &Path) -> u64 {
    let mut count = 0u64;
    for entry in WalkDir::new(saves_dir).min_depth(1).max_depth(3).into_iter().flatten() {
        if entry.file_type().is_dir() {
            let name = entry.file_name().to_string_lossy();
            if name.contains('~') {
                count += 1;
            }
        }
    }
    count
}

pub fn get_saves_overview_for_dir(title_id: String, title_dir: &Path) -> SavesOverview {
    let saves_dir = title_dir.join("saves");
    let backups_dir = title_dir.join("saves_backups");
    let exists = saves_dir.is_dir();
    let (total_size_bytes, file_count, modified_at) = dir_stats(&saves_dir);
    let container_count = if exists { count_top_containers(&saves_dir) } else { 0 };

    let mut backups = Vec::new();

    // 1. Existing zip backups in `<TitleId>\saves_backups\`
    if let Ok(rd) = fs::read_dir(&backups_dir) {
        for entry in rd.flatten() {
            let path = entry.path();
            if path.is_file()
                && path
                    .extension()
                    .and_then(|s| s.to_str())
                    .is_some_and(|e| e.eq_ignore_ascii_case("zip"))
            {
                let meta = fs::metadata(&path).ok();
                let size_bytes = meta.as_ref().map(|m| m.len()).unwrap_or(0);
                let modified_at = meta
                    .and_then(|m| m.modified().ok())
                    .map(|t| DateTime::<Utc>::from(t).to_rfc3339())
                    .unwrap_or_default();
                let zip_count = File::open(&path)
                    .ok()
                    .and_then(|f| zip::ZipArchive::new(f).ok())
                    .map(|z| z.len() as u64)
                    .unwrap_or(0);
                let full_str = path.to_string_lossy().to_string();
                backups.push(SaveBackupEntry {
                    id: full_str.clone(),
                    name: entry.file_name().to_string_lossy().to_string(),
                    path: full_str,
                    kind: "zip".into(),
                    size_bytes,
                    file_count: zip_count,
                    modified_at,
                });
            }
        }
    }

    // 2. Existing timestamped folder backups in `<TitleId>\saves_backup_*`
    if let Ok(rd) = fs::read_dir(title_dir) {
        for entry in rd.flatten() {
            let path = entry.path();
            let name = entry.file_name().to_string_lossy().to_string();
            if path.is_dir() && name.to_ascii_lowercase().starts_with("saves_backup") {
                let (sz, cnt, mod_at) = dir_stats(&path);
                let full_str = path.to_string_lossy().to_string();
                backups.push(SaveBackupEntry {
                    id: full_str.clone(),
                    name,
                    path: full_str,
                    kind: "folder".into(),
                    size_bytes: sz,
                    file_count: cnt,
                    modified_at: mod_at.unwrap_or_default(),
                });
            }
        }
    }

    backups.sort_by(|a, b| b.modified_at.cmp(&a.modified_at));

    SavesOverview {
        title_id,
        saves_dir: saves_dir.to_string_lossy().to_string(),
        exists,
        total_size_bytes,
        file_count,
        container_count,
        modified_at,
        backups_dir: backups_dir.to_string_lossy().to_string(),
        backups,
    }
}

pub fn get_saves_overview(cfg: &LauncherConfig) -> SavesOverview {
    let data_override = cfg
        .ports
        .iter()
        .find(|p| p.id == cfg.active_port_id)
        .map(|p| p.data_dir.as_str())
        .unwrap_or("");
    let (tid, title_dir) = resolve_larp_title_data_dir(cfg, data_override);
    get_saves_overview_for_dir(tid, &title_dir)
}

pub fn zip_directory(
    source_dir: &Path,
    dest_zip: &Path,
    mut on_progress: impl FnMut(f64, &str),
) -> Result<u64, String> {
    if !source_dir.is_dir() {
        return Err(format!("Saves folder not found: {}", source_dir.display()));
    }
    if let Some(parent) = dest_zip.parent() {
        fs::create_dir_all(parent).map_err(|e| format!("Create backups dir: {e}"))?;
    }

    let files: Vec<PathBuf> = WalkDir::new(source_dir)
        .into_iter()
        .flatten()
        .filter(|e| e.file_type().is_file())
        .map(|e| e.into_path())
        .collect();

    if files.is_empty() {
        return Err("Saves folder is empty; nothing to back up.".into());
    }

    let tmp_zip = dest_zip.with_extension("zip.tmp");
    let f = File::create(&tmp_zip).map_err(|e| format!("Create zip failed: {e}"))?;
    let mut zw = zip::ZipWriter::new(f);
    let opts = SimpleFileOptions::default().compression_method(zip::CompressionMethod::Deflated);

    let total = files.len();
    for (idx, file_path) in files.iter().enumerate() {
        let rel = file_path
            .strip_prefix(source_dir)
            .map_err(|e| format!("Strip prefix: {e}"))?;
        let name = rel.to_string_lossy().replace('\\', "/");
        zw.start_file(name, opts)
            .map_err(|e| format!("Zip start_file: {e}"))?;
        let mut src = File::open(file_path).map_err(|e| format!("Open save file: {e}"))?;
        io::copy(&mut src, &mut zw).map_err(|e| format!("Write zip entry: {e}"))?;
        let pct = ((idx + 1) as f64 / total as f64) * 95.0;
        on_progress(pct, "Archiving saves folder...");
    }

    zw.finish().map_err(|e| format!("Finalize zip: {e}"))?;
    fs::rename(&tmp_zip, dest_zip).map_err(|e| format!("Rename zip: {e}"))?;
    on_progress(100.0, "Backup created");
    Ok(total as u64)
}

fn sanitize_rel(name: &str) -> Option<PathBuf> {
    let norm = name.replace('\\', "/");
    let file_lower = norm
        .rsplit('/')
        .next()
        .unwrap_or("")
        .to_ascii_lowercase();
    if file_lower == "readme.txt" {
        return None;
    }
    // Strip leading wrappers like "saves/" or "victory/data/7952987A/saves/" from external archives
    let stripped = if let Some(idx) = norm.to_ascii_lowercase().find("/saves/") {
        &norm[idx + "/saves/".len()..]
    } else if let Some(rest) = norm.strip_prefix("saves/").or_else(|| norm.strip_prefix("SAVES/")) {
        rest
    } else {
        &norm
    };
    let mut clean = PathBuf::new();
    for c in Path::new(stripped).components() {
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

fn copy_dir_recursive(src: &Path, dst: &Path) -> Result<u64, String> {
    fs::create_dir_all(dst).map_err(|e| format!("Create dir: {e}"))?;
    let mut copied = 0u64;
    for entry in WalkDir::new(src).into_iter().flatten() {
        let rel = entry
            .path()
            .strip_prefix(src)
            .map_err(|e| format!("Strip prefix: {e}"))?;
        if rel.as_os_str().is_empty() {
            continue;
        }
        let target = dst.join(rel);
        if entry.file_type().is_dir() {
            fs::create_dir_all(&target).map_err(|e| format!("Create subdir: {e}"))?;
        } else if entry.file_type().is_file() {
            if let Some(p) = target.parent() {
                fs::create_dir_all(p).map_err(|e| format!("Create parent: {e}"))?;
            }
            fs::copy(entry.path(), &target).map_err(|e| format!("Copy file: {e}"))?;
            copied += 1;
        }
    }
    Ok(copied)
}

pub fn restore_or_import_into_saves(
    title_dir: &Path,
    source_path: &Path,
    label_prefix: &str,
    mut on_progress: impl FnMut(f64, &str),
) -> Result<u64, String> {
    let saves_dir = title_dir.join("saves");
    let backups_dir = title_dir.join("saves_backups");

    // Always create a safety backup of current saves before overwriting!
    if saves_dir.is_dir() {
        let (_, cnt, _) = dir_stats(&saves_dir);
        if cnt > 0 {
            on_progress(15.0, "Creating automatic pre-restore safety backup...");
            let stamp = Local::now().format("%Y%m%d-%H%M%S");
            let safety = backups_dir.join(format!("saves-{label_prefix}-{stamp}.zip"));
            let _ = zip_directory(&saves_dir, &safety, |_, _| {});
        }
    }

    // Extract/copy into staging dir first so a broken archive never wipes existing saves!
    let staging = title_dir.join(format!("saves_staging_{}", Local::now().timestamp_millis()));
    fs::create_dir_all(&staging).map_err(|e| format!("Create staging dir: {e}"))?;

    let staged_count = if source_path.is_dir() {
        on_progress(50.0, "Copying save folder...");
        copy_dir_recursive(source_path, &staging)?
    } else if source_path.is_file()
        && source_path
            .extension()
            .and_then(|s| s.to_str())
            .is_some_and(|e| e.eq_ignore_ascii_case("zip"))
    {
        on_progress(35.0, "Extracting save archive...");
        let f = File::open(source_path).map_err(|e| format!("Open archive: {e}"))?;
        let mut archive =
            zip::ZipArchive::new(f).map_err(|e| format!("Invalid save zip archive: {e}"))?;
        let total = archive.len().max(1);
        let mut count = 0u64;
        for i in 0..archive.len() {
            let mut entry = archive
                .by_index(i)
                .map_err(|e| format!("Read zip entry: {e}"))?;
            if entry.is_dir() {
                continue;
            }
            let Some(rel) = sanitize_rel(entry.name()) else {
                continue;
            };
            let dest = staging.join(&rel);
            if let Some(p) = dest.parent() {
                fs::create_dir_all(p).map_err(|e| format!("Create extract dir: {e}"))?;
            }
            let mut out = File::create(&dest).map_err(|e| format!("Create save file: {e}"))?;
            io::copy(&mut entry, &mut out).map_err(|e| format!("Extract save file: {e}"))?;
            out.flush().ok();
            count += 1;
            let pct = 35.0 + ((i + 1) as f64 / total as f64) * 50.0;
            on_progress(pct, "Extracting save files...");
        }
        count
    } else {
        let _ = fs::remove_dir_all(&staging);
        return Err("Select a .zip save archive or a saves backup folder.".into());
    };

    if staged_count == 0 {
        let _ = fs::remove_dir_all(&staging);
        return Err("Archive or folder contained no valid save files.".into());
    }

    on_progress(92.0, "Swapping saves directory...");
    if saves_dir.is_dir() {
        fs::remove_dir_all(&saves_dir).map_err(|e| format!("Clear saves dir: {e}"))?;
    }
    fs::rename(&staging, &saves_dir).map_err(|e| format!("Activate restored saves: {e}"))?;
    on_progress(100.0, "Saves restored");
    Ok(staged_count)
}

pub fn create_save_backup_with_events(
    app: &AppHandle,
    cfg: &LauncherConfig,
    label: Option<&str>,
    task_id: &str,
) -> Result<SavesOverview, String> {
    let data_override = cfg
        .ports
        .iter()
        .find(|p| p.id == cfg.active_port_id)
        .map(|p| p.data_dir.as_str())
        .unwrap_or("");
    let (tid, title_dir) = resolve_larp_title_data_dir(cfg, data_override);
    let saves_dir = title_dir.join("saves");
    let backups_dir = title_dir.join("saves_backups");
    let stamp = Local::now().format("%Y%m%d-%H%M%S");
    let clean_label: String = label
        .unwrap_or("")
        .chars()
        .filter(|c| c.is_ascii_alphanumeric() || *c == '-' || *c == '_')
        .take(24)
        .collect();
    let filename = if clean_label.is_empty() {
        format!("saves-backup-{stamp}.zip")
    } else {
        format!("saves-{clean_label}-{stamp}.zip")
    };
    let dest = backups_dir.join(filename);

    zip_directory(&saves_dir, &dest, |pct, msg| {
        let _ = app.emit(
            "task-progress",
            TaskProgressEvent {
                task_id: task_id.to_string(),
                phase: "saves-backup".into(),
                percent: pct,
                message: msg.to_string(),
                speed_mb_s: None,
                done: pct >= 100.0,
                error: None,
            },
        );
    })?;

    Ok(get_saves_overview_for_dir(tid, &title_dir))
}

pub fn restore_save_with_events(
    app: &AppHandle,
    cfg: &LauncherConfig,
    source_path: &str,
    label_prefix: &str,
    task_id: &str,
) -> Result<SavesOverview, String> {
    let data_override = cfg
        .ports
        .iter()
        .find(|p| p.id == cfg.active_port_id)
        .map(|p| p.data_dir.as_str())
        .unwrap_or("");
    let (tid, title_dir) = resolve_larp_title_data_dir(cfg, data_override);

    restore_or_import_into_saves(
        &title_dir,
        Path::new(source_path),
        label_prefix,
        |pct, msg| {
            let _ = app.emit(
                "task-progress",
                TaskProgressEvent {
                    task_id: task_id.to_string(),
                    phase: "saves-restore".into(),
                    percent: pct,
                    message: msg.to_string(),
                    speed_mb_s: None,
                    done: pct >= 100.0,
                    error: None,
                },
            );
        },
    )?;

    Ok(get_saves_overview_for_dir(tid, &title_dir))
}

fn find_local_save_asset(file_name: &str) -> Option<PathBuf> {
    let mut candidates = Vec::new();
    if let Ok(exe) = std::env::current_exe() {
        if let Some(dir) = exe.parent() {
            candidates.push(dir.join("assets").join(file_name));
            if let Some(p1) = dir.parent() {
                candidates.push(p1.join("assets").join(file_name));
                if let Some(p2) = p1.parent() {
                    candidates.push(p2.join("assets").join(file_name));
                    if let Some(p3) = p2.parent() {
                        candidates.push(p3.join("assets").join(file_name));
                    }
                }
            }
        }
    }
    candidates.into_iter().find(|p| p.is_file())
}

async fn install_packaged_save_with_events(
    app: &AppHandle,
    cfg: &LauncherConfig,
    asset_file_name: &str,
    github_url: &str,
    backup_label: &str,
    embedded_bytes: Option<&[u8]>,
    task_id: &str,
) -> Result<SavesOverview, String> {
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

    let tmp_dir = std::env::temp_dir().join("rage-workshop-savepack");
    fs::create_dir_all(&tmp_dir).map_err(|e| format!("Create temp dir: {e}"))?;
    let archive_path = tmp_dir.join(asset_file_name);

    let source_zip = if let Some(local) = find_local_save_asset(asset_file_name) {
        emit("downloading", 50.0, format!("Подготовка локального сохранения ({asset_file_name})..."), None, false);
        local
    } else if let Some(raw) = embedded_bytes {
        emit("downloading", 50.0, format!("Распаковка встроенного сохранения ({asset_file_name})..."), None, false);
        fs::write(&archive_path, raw).map_err(|e| format!("Write embedded save: {e}"))?;
        archive_path.clone()
    } else {
        emit("downloading", 5.0, format!("Загрузка сохранения {asset_file_name}..."), Some(0.0), false);
        let mut downloaded_ok = false;
        if let Ok(client) = reqwest::Client::builder()
            .user_agent("RAGE-Workshop/1.3")
            .timeout(Duration::from_secs(60))
            .build()
        {
            if let Ok(resp) = client.get(github_url).send().await {
                if resp.status().is_success() {
                    let total = resp.content_length().unwrap_or(0);
                    let mut f = File::create(&archive_path).map_err(|e| format!("Create zip: {e}"))?;
                    let mut stream = resp.bytes_stream();
                    let mut got = 0u64;
                    let started = Instant::now();
                    let mut last_emit = Instant::now();
                    while let Some(chunk_res) = stream.next().await {
                        let chunk = chunk_res.map_err(|e| format!("Stream error: {e}"))?;
                        f.write_all(&chunk).map_err(|e| format!("Write chunk: {e}"))?;
                        got += chunk.len() as u64;
                        if last_emit.elapsed() >= Duration::from_millis(80) {
                            let speed = (got as f64 / 1_048_576.0) / started.elapsed().as_secs_f64().max(0.001);
                            let pct = if total > 0 { 5.0 + (got as f64 / total as f64) * 50.0 } else { 30.0 };
                            emit("downloading", pct, format!("Загрузка {asset_file_name}..."), Some((speed * 10.0).round() / 10.0), false);
                            last_emit = Instant::now();
                        }
                    }
                    f.flush().ok();
                    downloaded_ok = true;
                }
            }
        }
        if !downloaded_ok {
            return Err(format!("Архив сохранения {asset_file_name} недоступен онлайн и не найден локально."));
        }
        archive_path.clone()
    };

    let data_override = cfg
        .ports
        .iter()
        .find(|p| p.id == cfg.active_port_id)
        .map(|p| p.data_dir.as_str())
        .unwrap_or("");
    let (tid, title_dir) = resolve_larp_title_data_dir(cfg, data_override);

    restore_or_import_into_saves(&title_dir, &source_zip, backup_label, |pct, msg| {
        let mapped = 55.0 + (pct / 100.0) * 45.0;
        emit("installing", mapped, msg.to_string(), None, mapped >= 100.0);
    })?;

    if archive_path.is_file() {
        let _ = fs::remove_file(&archive_path);
    }

    Ok(get_saves_overview_for_dir(tid, &title_dir))
}

pub async fn install_100_percent_save_with_events(
    app: &AppHandle,
    cfg: &LauncherConfig,
    task_id: &str,
) -> Result<SavesOverview, String> {
    install_packaged_save_with_events(
        app,
        cfg,
        "GTA6_saves_100.zip",
        SAVE_100_GITHUB_URL,
        "pre-100pct",
        None,
        task_id,
    )
    .await
}

pub async fn install_prologue_save_with_events(
    app: &AppHandle,
    cfg: &LauncherConfig,
    task_id: &str,
) -> Result<SavesOverview, String> {
    install_packaged_save_with_events(
        app,
        cfg,
        "GTA6_saves_prologue.zip",
        SAVE_PROLOGUE_GITHUB_URL,
        "pre-prologue",
        Some(EMBEDDED_PROLOGUE_SAVE),
        task_id,
    )
    .await
}

#[derive(serde::Serialize, serde::Deserialize)]
#[serde(rename_all = "camelCase")]
struct AutoBackupState {
    file_count: u64,
    total_size_bytes: u64,
    modified_at: Option<String>,
    backup_zip: String,
    backed_up_at: String,
}

/// Automatically snapshots `saves/` into `saves_backups/saves-auto-<stamp>.zip`
/// if saves exist and changed since the previous auto-snapshot (keeping at most 3 auto snapshots),
/// and writes `.bak` safety copies of `settings.xml` and `menu_style.ini` when present.
pub fn create_session_auto_backup_if_changed(cfg: &LauncherConfig) -> Result<Option<String>, String> {
    let data_override = cfg
        .ports
        .iter()
        .find(|p| p.id == cfg.active_port_id)
        .map(|p| p.data_dir.as_str())
        .unwrap_or("");
    let (_, title_dir) = resolve_larp_title_data_dir(cfg, data_override);
    let saves_dir = title_dir.join("saves");
    let backups_dir = title_dir.join("saves_backups");

    // Also keep `.bak` copies of port/game config files up to date.
    if let Some(port) = cfg.ports.iter().find(|p| p.id == cfg.active_port_id) {
        if let Some(bin_dir) = Path::new(port.exe_path.trim()).parent() {
            for cfg_name in ["settings.xml", "menu_style.ini", "OptiScaler.ini"] {
                let src = bin_dir.join(cfg_name);
                if src.is_file() {
                    let bak = bin_dir.join(format!("{cfg_name}.bak"));
                    let _ = fs::copy(&src, &bak);
                }
            }
        }
    }
    let title_xml = title_dir.join("settings.xml");
    if title_xml.is_file() {
        let _ = fs::copy(&title_xml, title_dir.join("settings.xml.bak"));
    }

    if !saves_dir.is_dir() {
        return Ok(None);
    }
    let (total_size_bytes, file_count, modified_at) = dir_stats(&saves_dir);
    if file_count == 0 {
        return Ok(None);
    }

    let state_path = backups_dir.join(".rage-workshop-save-state.json");
    if let Ok(raw) = fs::read_to_string(&state_path) {
        if let Ok(prev) = serde_json::from_str::<AutoBackupState>(&raw) {
            if prev.file_count == file_count
                && prev.total_size_bytes == total_size_bytes
                && prev.modified_at == modified_at
                && Path::new(&prev.backup_zip).is_file()
            {
                return Ok(None);
            }
        }
    }

    fs::create_dir_all(&backups_dir).map_err(|e| format!("Create backups dir: {e}"))?;
    let stamp = Local::now().format("%Y%m%d-%H%M%S");
    let dest = backups_dir.join(format!("saves-auto-{stamp}.zip"));
    zip_directory(&saves_dir, &dest, |_, _| {})?;

    // Prune older `saves-auto-*.zip` archives, keeping newest 3.
    if let Ok(rd) = fs::read_dir(&backups_dir) {
        let mut auto_zips: Vec<(std::time::SystemTime, PathBuf)> = rd
            .flatten()
            .filter_map(|e| {
                let p = e.path();
                let name = e.file_name().to_string_lossy().to_ascii_lowercase();
                if p.is_file() && name.starts_with("saves-auto-") && name.ends_with(".zip") {
                    let mod_t = e
                        .metadata()
                        .ok()
                        .and_then(|m| m.modified().ok())
                        .unwrap_or(std::time::UNIX_EPOCH);
                    Some((mod_t, p))
                } else {
                    None
                }
            })
            .collect();
        auto_zips.sort_by(|a, b| b.0.cmp(&a.0));
        for (_, old_path) in auto_zips.into_iter().skip(3) {
            let _ = fs::remove_file(old_path);
        }
    }

    let state = AutoBackupState {
        file_count,
        total_size_bytes,
        modified_at,
        backup_zip: dest.to_string_lossy().to_string(),
        backed_up_at: Utc::now().to_rfc3339(),
    };
    if let Ok(json) = serde_json::to_string_pretty(&state) {
        let _ = fs::write(&state_path, json);
    }

    Ok(Some(dest.to_string_lossy().to_string()))
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn saves_zip_backup_and_restore_round_trip() {
        let dir = tempfile::tempdir().unwrap();
        let title_dir = dir.path().join("7952987A");
        let slot_dir = title_dir
            .join("saves")
            .join("0009000000000001")
            .join("SARC0001~abc")
            .join("v1");
        fs::create_dir_all(&slot_dir).unwrap();
        fs::write(slot_dir.join("0"), b"original-save-payload").unwrap();

        let backup_zip = title_dir.join("saves_backups").join("test.zip");
        let archived = zip_directory(&title_dir.join("saves"), &backup_zip, |_, _| {}).unwrap();
        assert_eq!(archived, 1);

        // Mutate live save, then restore from backup zip
        fs::write(slot_dir.join("0"), b"mutated").unwrap();
        let restored =
            restore_or_import_into_saves(&title_dir, &backup_zip, "pre-restore", |_, _| {})
                .unwrap();
        assert_eq!(restored, 1);
        assert_eq!(
            fs::read(slot_dir.join("0")).unwrap(),
            b"original-save-payload"
        );
        // Verify automatic safety backup was created
        let overview = get_saves_overview_for_dir("7952987A".into(), &title_dir);
        assert!(overview.backups.len() >= 2);
    }
}
