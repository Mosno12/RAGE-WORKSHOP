use std::collections::{BTreeMap, HashSet};
use std::fs::{self, File, OpenOptions};
use std::io::{BufRead, BufReader, BufWriter, Read, Write};
use std::path::{Component, Path, PathBuf};
use std::process::{Command, Stdio};
use std::sync::atomic::{AtomicBool, Ordering};
use std::sync::{Arc, Mutex};
use std::thread;
use std::time::{Duration, Instant};

use chrono::Utc;
use futures_util::StreamExt;
use reqwest::StatusCode;
use serde::{Deserialize, Serialize};
use sha2::{Digest, Sha256};
use tauri::{AppHandle, Emitter};

use crate::config::resolve_workshop_root;
use crate::models::{LauncherConfig, RuDubStatus, RuDubTargetFileStatus, TaskProgressEvent};
use crate::runner::RunningGame;

pub const RUSSIA_MOD_DOKPUB_URL: &str =
    "https://getfile.dokpub.com/yandex/get/https://disk.yandex.ru/d/5zEgyPHbzqfRoA";
pub const RUSSIA_MOD_MIRROR_URL: &str = "https://files.slasher1337.ru/russiamod.zip";
pub const RUSSIA_MOD_URL: &str = RUSSIA_MOD_DOKPUB_URL;

const BACKUP_MANIFEST_FILE: &str = "backup-manifest.json";
const GAME_INSTALL_MARKER_FILE: &str = ".rage-workshop-ru-dub.json";
const BACKUP_INSTALL_MARKER_FILE: &str = "install-state.json";
const ARCHIVE_FILE_NAME: &str = "russiamod.zip";
const ARCHIVE_PART_NAME: &str = "russiamod.zip.part";

const COPY_BUF_BYTES: usize = 4 * 1024 * 1024;
const ZIP_IO_BUF_BYTES: usize = 2 * 1024 * 1024;
const BACKUP_DISK_MARGIN_BYTES: u64 = 256 * 1024 * 1024;
const GAME_ATOMIC_MARGIN_BYTES: u64 = 512 * 1024 * 1024;
const GAME_INPLACE_MARGIN_BYTES: u64 = 64 * 1024 * 1024;

#[derive(Debug, Clone, Copy, PartialEq, Eq)]
pub struct StageDescriptor {
    pub sub_dir: &'static str,
    pub set_name: &'static str,
    pub rpf_name: &'static str,
}

pub const RU_DUB_STAGES: &[StageDescriptor] = &[
    StageDescriptor {
        sub_dir: "patches/data",
        set_name: "ru_loading",
        rpf_name: "data.rpf",
    },
    StageDescriptor {
        sub_dir: "patches/restofworld",
        set_name: "ru_restofworld",
        rpf_name: "story000_restofworld.rpf",
    },
    StageDescriptor {
        sub_dir: "patches/minigame000",
        set_name: "ru_minigame",
        rpf_name: "shared_minigame000.rpf",
    },
    StageDescriptor {
        sub_dir: "patches/story000",
        set_name: "ru_voice",
        rpf_name: "story000.rpf",
    },
    StageDescriptor {
        sub_dir: "patches/audio",
        set_name: "ru_audio",
        rpf_name: "audio.rpf",
    },
];

#[derive(Default)]
pub struct RuDubControl {
    pub busy: AtomicBool,
    pub cancel: Arc<AtomicBool>,
    pub patcher_pid: Mutex<Option<u32>>,
}

struct OwnedBusyGuard {
    control: Arc<RuDubControl>,
}

impl OwnedBusyGuard {
    fn acquire(control: Arc<RuDubControl>) -> Result<Self, String> {
        if control
            .busy
            .compare_exchange(false, true, Ordering::SeqCst, Ordering::SeqCst)
            .is_err()
        {
            return Err(
                "Операция с русской озвучкой уже выполняется. Дождитесь завершения или отмените её."
                    .into(),
            );
        }
        control.cancel.store(false, Ordering::SeqCst);
        if let Ok(mut guard) = control.patcher_pid.lock() {
            *guard = None;
        }
        Ok(Self { control })
    }
}

impl Drop for OwnedBusyGuard {
    fn drop(&mut self) {
        self.control.cancel.store(false, Ordering::SeqCst);
        if let Ok(mut guard) = self.control.patcher_pid.lock() {
            *guard = None;
        }
        self.control.busy.store(false, Ordering::SeqCst);
    }
}

#[derive(Debug, Clone, Serialize, Deserialize)]
#[serde(rename_all = "camelCase")]
struct BackupFileRecord {
    file_name: String,
    #[serde(default)]
    rel_path: String,
    size_bytes: u64,
    sha256: String,
}

#[derive(Debug, Clone, Serialize, Deserialize)]
#[serde(rename_all = "camelCase")]
struct BackupManifest {
    game_dir: String,
    created_at: String,
    files: Vec<BackupFileRecord>,
}

fn default_true_bool() -> bool {
    true
}

#[derive(Debug, Clone, Serialize, Deserialize)]
#[serde(rename_all = "camelCase")]
struct InstallStateMarker {
    #[serde(default = "default_true_bool")]
    installed: bool,
    installed_at: String,
    #[serde(default)]
    uninstalled_at: Option<String>,
    game_dir: String,
    source_used: String,
    installed_files: Vec<String>,
    #[serde(default)]
    sha256_by_file: BTreeMap<String, String>,
}

fn emit_progress(app: Option<&AppHandle>, ev: TaskProgressEvent) {
    if let Some(a) = app {
        let _ = a.emit("task-progress", ev);
    }
}

fn emit_task_step(
    app: Option<&AppHandle>,
    task_id: &str,
    phase: &str,
    percent: f64,
    message: String,
    speed_mb_s: Option<f64>,
    done: bool,
    error: Option<String>,
) {
    emit_progress(
        app,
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

fn format_gb(bytes: u64) -> f64 {
    bytes as f64 / (1024.0 * 1024.0 * 1024.0)
}

fn normalize_path_key(raw: &str) -> String {
    let trimmed = raw
        .trim()
        .replace('/', "\\")
        .trim_end_matches('\\')
        .to_string();
    #[cfg(windows)]
    {
        trimmed.to_ascii_lowercase()
    }
    #[cfg(not(windows))]
    {
        trimmed
    }
}

fn paths_equal(a: &str, b: &str) -> bool {
    let na = normalize_path_key(a);
    let nb = normalize_path_key(b);
    !na.is_empty() && na == nb
}

#[cfg(windows)]
pub fn free_disk_bytes(path: &Path) -> u64 {
    use std::os::windows::ffi::OsStrExt;
    use windows::core::PCWSTR;
    use windows::Win32::Storage::FileSystem::GetDiskFreeSpaceExW;

    if path.as_os_str().is_empty() {
        return 0;
    }
    let mut cur = if path.is_absolute() {
        path.to_path_buf()
    } else if let Ok(cwd) = std::env::current_dir() {
        cwd.join(path)
    } else {
        path.to_path_buf()
    };

    while !cur.exists() {
        match cur.parent() {
            Some(p) if !p.as_os_str().is_empty() => cur = p.to_path_buf(),
            _ => break,
        }
    }
    if !cur.exists() {
        return 0;
    }

    let mut wide: Vec<u16> = cur.as_os_str().encode_wide().collect();
    wide.push(0);
    let mut free_avail: u64 = 0;
    let ok = unsafe {
        GetDiskFreeSpaceExW(PCWSTR(wide.as_ptr()), Some(&mut free_avail), None, None).is_ok()
    };
    if ok {
        free_avail
    } else {
        0
    }
}

#[cfg(not(windows))]
pub fn free_disk_bytes(_path: &Path) -> u64 {
    0
}

fn kill_pid_exact(pid: u32) {
    #[cfg(windows)]
    {
        use std::os::windows::process::CommandExt;
        const CREATE_NO_WINDOW: u32 = 0x0800_0000;
        let _ = Command::new("taskkill")
            .args(["/PID", &pid.to_string(), "/T", "/F"])
            .creation_flags(CREATE_NO_WINDOW)
            .output();
    }
    #[cfg(not(windows))]
    {
        let _ = pid;
    }
}

pub fn cancel_ru_dub(control: &RuDubControl) {
    control.cancel.store(true, Ordering::SeqCst);
    let pid_opt = control.patcher_pid.lock().ok().and_then(|g| *g);
    if let Some(pid) = pid_opt {
        kill_pid_exact(pid);
    }
}

fn ensure_game_not_running(game: &Arc<Mutex<RunningGame>>) -> Result<(), String> {
    let mut guard = game
        .lock()
        .map_err(|_| "Не удалось проверить состояние процесса игры.".to_string())?;
    if guard.status().running {
        return Err(format!(
            "Закройте игру (PID {}) перед операциями с русской озвучкой.",
            guard.pid.unwrap_or(0)
        ));
    }
    Ok(())
}

pub fn resolve_backup_dir(cfg: &LauncherConfig) -> (PathBuf, bool) {
    let trimmed = cfg.ru_dub_backup_dir.trim();
    if !trimmed.is_empty() {
        (PathBuf::from(trimmed), true)
    } else {
        (
            resolve_workshop_root(cfg)
                .join("backups")
                .join("ru_dub_originals"),
            false,
        )
    }
}

fn resolve_download_dir(backup_dir: &Path) -> PathBuf {
    backup_dir.join("_downloads")
}

fn regular_nonempty_size(path: &Path) -> Option<u64> {
    let meta = fs::metadata(path).ok()?;
    if meta.is_file() && meta.len() > 0 {
        Some(meta.len())
    } else {
        None
    }
}

/// Resolves a game `.rpf` target anywhere inside `game_dir`:
/// 1) Direct root (`<game_dir>/<rpf_name>`),
/// 2) Standard `pack/<stem>/<rpf_name>` subfolder (`pack\story000\story000.rpf`, etc.),
/// 3) Bounded case-insensitive search up to depth 4 (skipping backup/temp folders).
fn resolve_game_rpf_path(game_dir: &Path, rpf_name: &str) -> Option<(PathBuf, String, u64)> {
    if game_dir.as_os_str().is_empty() || !game_dir.is_dir() {
        return None;
    }
    let root_candidate = game_dir.join(rpf_name);
    if let Some(sz) = regular_nonempty_size(&root_candidate) {
        return Some((root_candidate, rpf_name.to_string(), sz));
    }

    let stem = Path::new(rpf_name)
        .file_stem()
        .and_then(|s| s.to_str())
        .unwrap_or("");
    if !stem.is_empty() {
        let pack_candidate = game_dir.join("pack").join(stem).join(rpf_name);
        if let Some(sz) = regular_nonempty_size(&pack_candidate) {
            let rel = format!("pack/{stem}/{rpf_name}");
            return Some((pack_candidate, rel, sz));
        }
    }

    let walker = walkdir::WalkDir::new(game_dir)
        .max_depth(4)
        .follow_links(false)
        .into_iter()
        .filter_entry(|e| {
            if e.depth() == 0 {
                return true;
            }
            if e.file_type().is_dir() {
                let lower = e.file_name().to_string_lossy().to_ascii_lowercase();
                return !matches!(
                    lower.as_str(),
                    "_backup" | "backups" | "_work" | "_stage" | "_downloads" | "mods" | "cache"
                );
            }
            true
        });

    for entry in walker.flatten() {
        if !entry.file_type().is_file() {
            continue;
        }
        if entry.file_name().to_string_lossy().eq_ignore_ascii_case(rpf_name) {
            let p = entry.path().to_path_buf();
            if let Some(sz) = regular_nonempty_size(&p) {
                let rel = p
                    .strip_prefix(game_dir)
                    .map(|r| r.to_string_lossy().replace('\\', "/"))
                    .unwrap_or_else(|_| rpf_name.to_string());
                return Some((p, rel, sz));
            }
        }
    }

    None
}

fn read_verified_backup_manifest(backup_dir: &Path) -> (Option<BackupManifest>, bool) {
    let manifest_path = backup_dir.join(BACKUP_MANIFEST_FILE);
    let Ok(raw) = fs::read_to_string(&manifest_path) else {
        return (None, false);
    };
    let Ok(manifest) = serde_json::from_str::<BackupManifest>(&raw) else {
        return (None, false);
    };
    if manifest.files.is_empty() {
        return (Some(manifest), false);
    }
    let all_valid = manifest.files.iter().all(|rec| {
        if rec.size_bytes == 0 || rec.file_name.trim().is_empty() {
            return false;
        }
        let p = backup_dir.join(&rec.file_name);
        matches!(regular_nonempty_size(&p), Some(sz) if sz == rec.size_bytes)
    });
    (Some(manifest), all_valid)
}

fn read_game_install_marker(game_dir: &Path) -> Option<InstallStateMarker> {
    if game_dir.as_os_str().is_empty() {
        return None;
    }
    let p = game_dir.join(GAME_INSTALL_MARKER_FILE);
    let raw = fs::read_to_string(&p).ok()?;
    let marker = serde_json::from_str::<InstallStateMarker>(&raw).ok()?;
    if marker.installed {
        Some(marker)
    } else {
        None
    }
}

fn find_cached_archive(cfg: &LauncherConfig, backup_dir: &Path) -> (Option<PathBuf>, u64) {
    let dl_primary = resolve_download_dir(backup_dir);
    let dl_fallback = resolve_workshop_root(cfg).join("downloads");

    let cached = [
        dl_primary.join(ARCHIVE_FILE_NAME),
        dl_fallback.join(ARCHIVE_FILE_NAME),
    ]
    .into_iter()
    .find(|p| regular_nonempty_size(p).is_some());

    let partial_bytes = [
        dl_primary.join(ARCHIVE_PART_NAME),
        dl_fallback.join(ARCHIVE_PART_NAME),
    ]
    .into_iter()
    .filter_map(|p| fs::metadata(p).ok().filter(|m| m.is_file()).map(|m| m.len()))
    .find(|&sz| sz > 0)
    .unwrap_or(0);

    (cached, partial_bytes)
}

pub fn get_ru_dub_status(cfg: &LauncherConfig, control: &RuDubControl) -> RuDubStatus {
    let game_dir_str = cfg.game_dir.trim().to_string();
    let game_path = PathBuf::from(&game_dir_str);
    let game_dir_exists = !game_dir_str.is_empty() && game_path.is_dir();

    let (backup_dir, backup_dir_is_custom) = resolve_backup_dir(cfg);
    let (manifest_opt, has_backup) = read_verified_backup_manifest(&backup_dir);
    let install_marker = if game_dir_exists {
        read_game_install_marker(&game_path)
    } else {
        None
    };

    let installed = install_marker.is_some();
    let installed_at = install_marker.as_ref().map(|m| m.installed_at.clone());
    let installed_files = install_marker
        .as_ref()
        .map(|m| m.installed_files.clone())
        .unwrap_or_default();
    let source_used = install_marker.as_ref().map(|m| m.source_used.clone());

    let mut targets = Vec::with_capacity(RU_DUB_STAGES.len());
    let mut existing_in_game_count = 0usize;
    let mut total_backup_required_bytes = 0u64;
    let mut backup_total_bytes = 0u64;

    for stage in RU_DUB_STAGES {
        let found = if game_dir_exists {
            resolve_game_rpf_path(&game_path, stage.rpf_name)
        } else {
            None
        };
        let (rel_path, game_size) = match found {
            Some((_, rel, sz)) => (rel, sz),
            None => (stage.rpf_name.to_string(), 0),
        };
        let exists_in_game = game_size > 0;
        if exists_in_game {
            existing_in_game_count += 1;
            total_backup_required_bytes = total_backup_required_bytes.saturating_add(game_size);
        }

        let manifest_rec = manifest_opt.as_ref().and_then(|m| {
            m.files
                .iter()
                .find(|r| r.file_name.eq_ignore_ascii_case(stage.rpf_name))
        });
        let backup_disk_size = regular_nonempty_size(&backup_dir.join(stage.rpf_name)).unwrap_or(0);
        let backed_up = has_backup
            && manifest_rec.is_some_and(|r| r.size_bytes > 0 && backup_disk_size == r.size_bytes);
        if backed_up {
            backup_total_bytes = backup_total_bytes.saturating_add(backup_disk_size);
        }

        let patched = installed
            && exists_in_game
            && installed_files
                .iter()
                .any(|f| f.eq_ignore_ascii_case(stage.rpf_name));

        targets.push(RuDubTargetFileStatus {
            file_name: stage.rpf_name.to_string(),
            stage_name: stage.set_name.to_string(),
            rel_path,
            exists_in_game,
            game_size_bytes: game_size,
            backed_up,
            backup_size_bytes: backup_disk_size,
            patched,
        });
    }

    let game_dir_valid = game_dir_exists && existing_in_game_count >= 1;
    let game_drive_free_bytes = if !game_dir_str.is_empty() {
        free_disk_bytes(&game_path)
    } else {
        0
    };
    let backup_drive_free_bytes = free_disk_bytes(&backup_dir);

    let backup_matches_game_dir = has_backup
        && game_dir_valid
        && manifest_opt
            .as_ref()
            .is_some_and(|m| paths_equal(&m.game_dir, &game_dir_str));
    let backup_created_at = if has_backup {
        manifest_opt.as_ref().map(|m| m.created_at.clone())
    } else {
        None
    };

    let (cached_archive_path, partial_archive_bytes) = find_cached_archive(cfg, &backup_dir);

    RuDubStatus {
        download_url: RUSSIA_MOD_DOKPUB_URL.to_string(),
        primary_url: RUSSIA_MOD_DOKPUB_URL.to_string(),
        mirror_url: RUSSIA_MOD_MIRROR_URL.to_string(),
        game_dir: game_dir_str,
        game_dir_valid,
        game_drive_free_bytes,
        backup_dir: backup_dir.to_string_lossy().to_string(),
        backup_dir_is_custom,
        backup_drive_free_bytes,
        total_backup_required_bytes,
        has_backup,
        backup_matches_game_dir,
        backup_created_at,
        backup_total_bytes,
        installed,
        installed_at,
        installed_files,
        source_used,
        cached_archive_path: cached_archive_path.map(|p| p.to_string_lossy().to_string()),
        partial_archive_bytes,
        busy: control.busy.load(Ordering::SeqCst),
        targets,
    }
}

fn write_json_atomic<T: Serialize>(path: &Path, value: &T) -> Result<(), String> {
    if let Some(parent) = path.parent() {
        fs::create_dir_all(parent).map_err(|e| format!("Не удалось создать папку {}: {e}", parent.display()))?;
    }
    let json = serde_json::to_string_pretty(value)
        .map_err(|e| format!("Ошибка сериализации JSON: {e}"))?;
    let tmp = path.with_extension("json.tmp");
    fs::write(&tmp, json).map_err(|e| format!("Ошибка записи {}: {e}", tmp.display()))?;
    fs::rename(&tmp, path).map_err(|e| {
        let _ = fs::remove_file(&tmp);
        format!("Ошибка переименования {}: {e}", path.display())
    })
}

struct ResolvedGameTarget {
    stage: StageDescriptor,
    full_path: PathBuf,
    rel_path: String,
    size_bytes: u64,
}

fn validate_game_dir_targets(game_dir: &Path) -> Result<Vec<ResolvedGameTarget>, String> {
    if game_dir.as_os_str().is_empty() || !game_dir.is_dir() {
        return Err("Папка GTA 6 не указана или не существует. Выберите папку игры в настройках.".into());
    }
    let mut found = Vec::new();
    for &stage in RU_DUB_STAGES {
        if let Some((full_path, rel_path, size_bytes)) = resolve_game_rpf_path(game_dir, stage.rpf_name) {
            found.push(ResolvedGameTarget {
                stage,
                full_path,
                rel_path,
                size_bytes,
            });
        }
    }
    if found.is_empty() {
        return Err(format!(
            "В папке {} не найден ни один целевой .rpf файл (data.rpf, audio.rpf, pack/story000/*.rpf и др.).",
            game_dir.display()
        ));
    }
    Ok(found)
}

fn stream_copy_with_sha256(
    src: &Path,
    dst: &Path,
    expected_len: u64,
    cancel: &AtomicBool,
    on_progress: &mut dyn FnMut(u64, f64),
) -> Result<(u64, String), String> {
    let reader_file = File::open(src)
        .map_err(|e| format!("Не удалось открыть исходный файл {}: {e}", src.display()))?;
    let mut reader = BufReader::with_capacity(COPY_BUF_BYTES, reader_file);

    let writer_file = File::create(dst)
        .map_err(|e| format!("Не удалось создать файл {}: {e}", dst.display()))?;
    let mut writer = BufWriter::with_capacity(COPY_BUF_BYTES, writer_file);

    let mut hasher = Sha256::new();
    let mut buf = vec![0u8; COPY_BUF_BYTES];
    let mut copied = 0u64;
    let started = Instant::now();
    let mut last_report = Instant::now();

    loop {
        if cancel.load(Ordering::SeqCst) {
            drop(writer);
            let _ = fs::remove_file(dst);
            return Err("Операция отменена пользователем.".into());
        }
        let n = match reader.read(&mut buf) {
            Ok(n) => n,
            Err(e) => {
                drop(writer);
                let _ = fs::remove_file(dst);
                return Err(format!("Ошибка чтения {}: {e}", src.display()));
            }
        };
        if n == 0 {
            break;
        }
        if let Err(e) = writer.write_all(&buf[..n]) {
            drop(writer);
            let _ = fs::remove_file(dst);
            return Err(format!("Ошибка записи {}: {e}", dst.display()));
        }
        hasher.update(&buf[..n]);
        copied += n as u64;

        if last_report.elapsed() >= Duration::from_millis(120) {
            let elapsed = started.elapsed().as_secs_f64().max(0.001);
            let speed_mb = (copied as f64 / 1_048_576.0) / elapsed;
            on_progress(copied, speed_mb);
            last_report = Instant::now();
        }
    }

    if let Err(e) = writer.flush() {
        drop(writer);
        let _ = fs::remove_file(dst);
        return Err(format!("Ошибка сброса буфера {}: {e}", dst.display()));
    }
    drop(writer);

    if expected_len > 0 && copied != expected_len {
        let _ = fs::remove_file(dst);
        return Err(format!(
            "Размер скопированного файла {} ({copied} Б) не совпадает с ожидаемым ({expected_len} Б).",
            dst.display()
        ));
    }

    let elapsed = started.elapsed().as_secs_f64().max(0.001);
    let speed_mb = (copied as f64 / 1_048_576.0) / elapsed;
    on_progress(copied, speed_mb);

    Ok((copied, hex::encode(hasher.finalize())))
}

fn backup_game_files_inner(
    app: Option<&AppHandle>,
    control: &RuDubControl,
    cfg: &LauncherConfig,
    task_id: &str,
    emit_done: bool,
) -> Result<RuDubStatus, String> {
    let game_dir_str = cfg.game_dir.trim().to_string();
    let game_dir = PathBuf::from(&game_dir_str);
    let targets = validate_game_dir_targets(&game_dir)?;

    let (backup_dir, _) = resolve_backup_dir(cfg);
    let (_, has_backup) = read_verified_backup_manifest(&backup_dir);
    let installed = read_game_install_marker(&game_dir).is_some();

    if installed && !has_backup {
        return Err(
            "Игра уже помечена как пропатченная русской озвучкой, но целая резервная копия отсутствует. Создание бэкапа из модифицированных файлов запрещено."
                .into(),
        );
    }

    fs::create_dir_all(&backup_dir).map_err(|e| {
        format!(
            "Не удалось создать папку резервных копий {}: {e}",
            backup_dir.display()
        )
    })?;

    let total_required: u64 = targets.iter().map(|t| t.size_bytes).sum();
    let already_present_backup_bytes: u64 = targets
        .iter()
        .filter_map(|t| regular_nonempty_size(&backup_dir.join(t.stage.rpf_name)))
        .sum();
    let free_bytes = free_disk_bytes(&backup_dir);
    if free_bytes > 0
        && free_bytes.saturating_add(already_present_backup_bytes)
            < total_required.saturating_add(BACKUP_DISK_MARGIN_BYTES)
    {
        return Err(format!(
            "Недостаточно свободного места в {} для резервной копии: требуется {:.2} ГБ (с запасом 256 МБ), доступно {:.2} ГБ.",
            backup_dir.display(),
            format_gb(total_required.saturating_sub(already_present_backup_bytes).saturating_add(BACKUP_DISK_MARGIN_BYTES)),
            format_gb(free_bytes)
        ));
    }

    emit_task_step(
        app,
        task_id,
        "backing_up",
        0.5,
        format!(
            "Создание резервной копии оригиналов ({:.2} ГБ)...",
            format_gb(total_required)
        ),
        Some(0.0),
        false,
        None,
    );

    let mut records = Vec::with_capacity(targets.len());
    let mut completed_bytes = 0u64;

    for target in &targets {
        if control.cancel.load(Ordering::SeqCst) {
            return Err("Операция отменена пользователем.".into());
        }
        let src = &target.full_path;
        let tmp_dst = backup_dir.join(format!("{}.tmp", target.stage.rpf_name));
        let final_dst = backup_dir.join(target.stage.rpf_name);
        let _ = fs::remove_file(&tmp_dst);

        let file_name = target.stage.rpf_name;
        let res = stream_copy_with_sha256(
            src,
            &tmp_dst,
            target.size_bytes,
            &control.cancel,
            &mut |file_copied, speed_mb| {
                let total_copied = completed_bytes.saturating_add(file_copied);
                let pct = if total_required > 0 {
                    (total_copied as f64 / total_required as f64) * 99.0
                } else {
                    50.0
                };
                emit_task_step(
                    app,
                    task_id,
                    "backing_up",
                    pct,
                    format!(
                        "{:.2} / {:.2} ГБ • {file_name}",
                        format_gb(total_copied),
                        format_gb(total_required)
                    ),
                    Some(speed_mb),
                    false,
                    None,
                );
            },
        );

        let (copied, sha256) = match res {
            Ok(v) => v,
            Err(err) => {
                let _ = fs::remove_file(&tmp_dst);
                return Err(err);
            }
        };

        if let Err(e) = fs::rename(&tmp_dst, &final_dst) {
            let _ = fs::remove_file(&tmp_dst);
            return Err(format!(
                "Не удалось сохранить резервную копию {}: {e}",
                final_dst.display()
            ));
        }

        completed_bytes = completed_bytes.saturating_add(copied);
        records.push(BackupFileRecord {
            file_name: target.stage.rpf_name.to_string(),
            rel_path: target.rel_path.clone(),
            size_bytes: copied,
            sha256,
        });
    }

    let manifest = BackupManifest {
        game_dir: game_dir_str,
        created_at: Utc::now().to_rfc3339(),
        files: records,
    };
    write_json_atomic(&backup_dir.join(BACKUP_MANIFEST_FILE), &manifest)?;

    if emit_done {
        emit_task_step(
            app,
            task_id,
            "backing_up",
            100.0,
            format!(
                "Резервная копия оригиналов готова ({:.2} ГБ).",
                format_gb(completed_bytes)
            ),
            None,
            true,
            None,
        );
    }

    Ok(get_ru_dub_status(cfg, control))
}

pub fn backup_game_files(
    app: Option<&AppHandle>,
    control: Arc<RuDubControl>,
    game: Arc<Mutex<RunningGame>>,
    cfg: &LauncherConfig,
    task_id: &str,
) -> Result<RuDubStatus, String> {
    ensure_game_not_running(&game)?;
    let _guard = OwnedBusyGuard::acquire(Arc::clone(&control))?;
    match backup_game_files_inner(app, &control, cfg, task_id, true) {
        Ok(st) => Ok(st),
        Err(err) => {
            emit_task_step(
                app,
                task_id,
                "error",
                100.0,
                err.clone(),
                None,
                true,
                Some(err.clone()),
            );
            Err(err)
        }
    }
}

fn sanitize_rel_zip_path(raw: &str) -> Option<String> {
    let norm = raw.replace('\\', "/");
    let trimmed = norm.trim_start_matches("./").trim_start_matches('/');
    if trimmed.is_empty() {
        return None;
    }
    let mut parts = Vec::new();
    for comp in Path::new(trimmed).components() {
        match comp {
            Component::Normal(s) => parts.push(s.to_string_lossy().to_string()),
            Component::CurDir => {}
            _ => return None,
        }
    }
    if parts.is_empty() {
        None
    } else {
        Some(parts.join("/"))
    }
}

fn detect_zip_wrapper_prefix<'a>(entry_names: impl Iterator<Item = &'a str>) -> Option<String> {
    let mut root_patcher = false;
    let mut wrapped_prefix: Option<String> = None;

    for raw in entry_names {
        let Some(clean) = sanitize_rel_zip_path(raw) else {
            continue;
        };
        let lower = clean.to_ascii_lowercase();
        if lower == "patcher.exe" {
            root_patcher = true;
            break;
        }
        if let Some((first, rest)) = clean.split_once('/') {
            if rest.eq_ignore_ascii_case("patcher.exe") {
                wrapped_prefix = Some(format!("{first}/"));
            }
        }
    }

    if root_patcher {
        Some(String::new())
    } else {
        wrapped_prefix
    }
}

fn strip_wrapper_prefix(clean_rel: &str, wrapper_prefix: &str) -> Option<String> {
    if wrapper_prefix.is_empty() {
        return Some(clean_rel.to_string());
    }
    if clean_rel.len() <= wrapper_prefix.len() {
        return None;
    }
    let head = &clean_rel[..wrapper_prefix.len()];
    if head.eq_ignore_ascii_case(wrapper_prefix) {
        Some(clean_rel[wrapper_prefix.len()..].to_string())
    } else {
        None
    }
}

fn validate_zip_has_ru_dub_contents(zip_path: &Path, game_dir: &Path) -> Result<(), String> {
    let file = File::open(zip_path)
        .map_err(|e| format!("Не удалось открыть архив {}: {e}", zip_path.display()))?;
    let archive = zip::ZipArchive::new(BufReader::new(file))
        .map_err(|e| format!("Файл {} не является корректным ZIP-архивом: {e}", zip_path.display()))?;

    let mut names = Vec::with_capacity(archive.len());
    for i in 0..archive.len() {
        if let Some(name) = archive.name_for_index(i) {
            names.push(name.to_string());
        }
    }

    let wrapper = detect_zip_wrapper_prefix(names.iter().map(String::as_str)).ok_or_else(|| {
        "Архив не содержит patcher.exe — это не пакет русской озвучки MGV Dub.".to_string()
    })?;

    let mut rel_set: HashSet<String> = HashSet::new();
    for n in &names {
        if let Some(clean) = sanitize_rel_zip_path(n) {
            if let Some(stripped) = strip_wrapper_prefix(&clean, &wrapper) {
                rel_set.insert(stripped.to_ascii_lowercase());
            }
        }
    }

    let has_any_stage = RU_DUB_STAGES.iter().any(|st| {
        let in_game = resolve_game_rpf_path(game_dir, st.rpf_name).is_some();
        if !in_game {
            return false;
        }
        let idx = format!("{}/{}_index.json", st.sub_dir, st.set_name).to_ascii_lowercase();
        let bin = format!("{}/{}_patch.bin", st.sub_dir, st.set_name).to_ascii_lowercase();
        rel_set.contains(&idx) && rel_set.contains(&bin)
    });

    if !has_any_stage {
        return Err(
            "В архиве не найдены подходящие файлы патча (patches/*_index.json и *_patch.bin) для вашей сборки игры."
                .into(),
        );
    }

    Ok(())
}

pub fn extract_ru_dub_zip(
    zip_path: &Path,
    game_dir: &Path,
    dest_dir: &Path,
    cancel: &AtomicBool,
    app: Option<&AppHandle>,
    task_id: &str,
) -> Result<Vec<StageDescriptor>, String> {
    let file = File::open(zip_path)
        .map_err(|e| format!("Не удалось открыть архив {}: {e}", zip_path.display()))?;
    let mut archive = zip::ZipArchive::new(BufReader::new(file))
        .map_err(|e| format!("Некорректный ZIP-архив {}: {e}", zip_path.display()))?;

    let mut raw_names = Vec::with_capacity(archive.len());
    for i in 0..archive.len() {
        let name = archive
            .name_for_index(i)
            .ok_or_else(|| format!("Повреждённая запись #{i} в архиве"))?
            .to_string();
        raw_names.push(name);
    }

    let wrapper = detect_zip_wrapper_prefix(raw_names.iter().map(String::as_str)).ok_or_else(|| {
        "Архив не содержит patcher.exe — выберите корректный пакет русской озвучки.".to_string()
    })?;

    let needed_stages: Vec<StageDescriptor> = RU_DUB_STAGES
        .iter()
        .copied()
        .filter(|st| resolve_game_rpf_path(game_dir, st.rpf_name).is_some())
        .collect();
    if needed_stages.is_empty() {
        return Err("В папке игры не найден ни один целевой .rpf файл.".into());
    }

    let needed_prefixes: Vec<String> = needed_stages
        .iter()
        .map(|st| format!("{}/", st.sub_dir).to_ascii_lowercase())
        .collect();

    struct SelectedEntry {
        index: usize,
        rel_path: String,
        uncompressed_size: u64,
    }

    let mut selected = Vec::new();
    let mut rel_lower_set: HashSet<String> = HashSet::new();
    let mut total_extract_bytes = 0u64;

    for i in 0..archive.len() {
        let entry = archive
            .by_index(i)
            .map_err(|e| format!("Ошибка чтения заголовка ZIP #{i}: {e}"))?;
        if entry.is_dir() {
            continue;
        }
        let Some(clean) = sanitize_rel_zip_path(entry.name()) else {
            continue;
        };
        let Some(rel) = strip_wrapper_prefix(&clean, &wrapper) else {
            continue;
        };
        let rel_lower = rel.to_ascii_lowercase();

        let is_root_helper =
            rel_lower == "patcher.exe" || rel_lower == "readme.txt" || rel_lower == "install_dub.bat";
        let is_needed_stage_file = needed_prefixes
            .iter()
            .any(|pfx| rel_lower.starts_with(pfx));

        if is_root_helper || is_needed_stage_file {
            let sz = entry.size();
            total_extract_bytes = total_extract_bytes.saturating_add(sz);
            rel_lower_set.insert(rel_lower);
            selected.push(SelectedEntry {
                index: i,
                rel_path: rel,
                uncompressed_size: sz,
            });
        }
    }

    if !rel_lower_set.contains("patcher.exe") {
        return Err("В архиве отсутствует patcher.exe.".into());
    }

    let active_stages: Vec<StageDescriptor> = needed_stages
        .into_iter()
        .filter(|st| {
            let idx = format!("{}/{}_index.json", st.sub_dir, st.set_name).to_ascii_lowercase();
            let bin = format!("{}/{}_patch.bin", st.sub_dir, st.set_name).to_ascii_lowercase();
            rel_lower_set.contains(&idx) && rel_lower_set.contains(&bin)
        })
        .collect();

    if active_stages.is_empty() {
        return Err(
            "В архиве отсутствуют патчи (patches/*_index.json и *_patch.bin) для файлов вашей игры."
                .into(),
        );
    }

    if dest_dir.exists() {
        fs::remove_dir_all(dest_dir).map_err(|e| {
            format!(
                "Не удалось очистить временную папку распаковки {}: {e}",
                dest_dir.display()
            )
        })?;
    }
    fs::create_dir_all(dest_dir).map_err(|e| {
        format!(
            "Не удалось создать папку распаковки {}: {e}",
            dest_dir.display()
        )
    })?;

    let free_bytes = free_disk_bytes(dest_dir);
    if free_bytes > 0 && free_bytes < total_extract_bytes.saturating_add(BACKUP_DISK_MARGIN_BYTES) {
        let _ = fs::remove_dir_all(dest_dir);
        return Err(format!(
            "Недостаточно свободного места для распаковки озвучки в {}: требуется {:.2} ГБ (с запасом 256 МБ), доступно {:.2} ГБ.",
            dest_dir.display(),
            format_gb(total_extract_bytes.saturating_add(BACKUP_DISK_MARGIN_BYTES)),
            format_gb(free_bytes)
        ));
    }

    let mut extracted_bytes = 0u64;
    let mut io_buf = vec![0u8; ZIP_IO_BUF_BYTES];
    let started = Instant::now();
    let mut last_emit = Instant::now();

    for sel in &selected {
        if cancel.load(Ordering::SeqCst) {
            let _ = fs::remove_dir_all(dest_dir);
            return Err("Операция отменена пользователем.".into());
        }

        let mut entry = archive
            .by_index(sel.index)
            .map_err(|e| format!("Ошибка чтения {} из архива: {e}", sel.rel_path))?;

        let out_path = dest_dir.join(Path::new(&sel.rel_path));
        if let Some(parent) = out_path.parent() {
            fs::create_dir_all(parent)
                .map_err(|e| format!("Не удалось создать папку {}: {e}", parent.display()))?;
        }

        let out_file = File::create(&out_path)
            .map_err(|e| format!("Не удалось создать {}: {e}", out_path.display()))?;
        let mut writer = BufWriter::with_capacity(ZIP_IO_BUF_BYTES, out_file);
        let short_name = out_path
            .file_name()
            .and_then(|s| s.to_str())
            .unwrap_or(&sel.rel_path);

        loop {
            if cancel.load(Ordering::SeqCst) {
                drop(writer);
                let _ = fs::remove_dir_all(dest_dir);
                return Err("Операция отменена пользователем.".into());
            }
            let n = match entry.read(&mut io_buf) {
                Ok(n) => n,
                Err(e) => {
                    drop(writer);
                    let _ = fs::remove_dir_all(dest_dir);
                    return Err(format!("Ошибка распаковки {}: {e}", sel.rel_path));
                }
            };
            if n == 0 {
                break;
            }
            if let Err(e) = writer.write_all(&io_buf[..n]) {
                drop(writer);
                let _ = fs::remove_dir_all(dest_dir);
                return Err(format!("Ошибка записи {}: {e}", out_path.display()));
            }
            extracted_bytes = extracted_bytes.saturating_add(n as u64);

            if last_emit.elapsed() >= Duration::from_millis(120) {
                let elapsed = started.elapsed().as_secs_f64().max(0.001);
                let speed_mb = (extracted_bytes as f64 / 1_048_576.0) / elapsed;
                let pct = if total_extract_bytes > 0 {
                    (extracted_bytes as f64 / total_extract_bytes as f64) * 100.0
                } else {
                    50.0
                };
                emit_task_step(
                    app,
                    task_id,
                    "extracting",
                    pct,
                    format!(
                        "{:.2} / {:.2} ГБ • {short_name}",
                        format_gb(extracted_bytes),
                        format_gb(total_extract_bytes)
                    ),
                    Some(speed_mb),
                    false,
                    None,
                );
                last_emit = Instant::now();
            }
        }

        if let Err(e) = writer.flush() {
            drop(writer);
            let _ = fs::remove_dir_all(dest_dir);
            return Err(format!("Ошибка записи {}: {e}", out_path.display()));
        }
        let _ = sel.uncompressed_size;
    }

    let elapsed = started.elapsed().as_secs_f64().max(0.001);
    let speed_mb = (extracted_bytes as f64 / 1_048_576.0) / elapsed;
    emit_task_step(
        app,
        task_id,
        "extracting",
        100.0,
        format!(
            "Распаковка завершена ({:.2} ГБ).",
            format_gb(extracted_bytes)
        ),
        Some(speed_mb),
        false,
        None,
    );

    Ok(active_stages)
}

fn validate_local_pack_dir(pack_dir: &Path, game_dir: &Path) -> Result<Vec<StageDescriptor>, String> {
    if !pack_dir.is_dir() {
        return Err(format!(
            "Указанная папка с озвучкой не существует: {}",
            pack_dir.display()
        ));
    }
    if !pack_dir.join("patcher.exe").is_file() {
        return Err(format!(
            "В папке {} не найден patcher.exe.",
            pack_dir.display()
        ));
    }
    if !pack_dir.join("patches").is_dir() {
        return Err(format!(
            "В папке {} не найдена подпапка patches/.",
            pack_dir.display()
        ));
    }
    let active: Vec<StageDescriptor> = RU_DUB_STAGES
        .iter()
        .copied()
        .filter(|st| {
            resolve_game_rpf_path(game_dir, st.rpf_name).is_some()
                && regular_nonempty_size(
                    &pack_dir
                        .join(st.sub_dir)
                        .join(format!("{}_index.json", st.set_name)),
                )
                .is_some()
                && regular_nonempty_size(
                    &pack_dir
                        .join(st.sub_dir)
                        .join(format!("{}_patch.bin", st.set_name)),
                )
                .is_some()
        })
        .collect();
    if active.is_empty() {
        return Err(
            "В выбранной папке не найдены подходящие патчи (*_index.json и *_patch.bin) для файлов вашей игры."
                .into(),
        );
    }
    Ok(active)
}

fn parse_total_from_content_range(val: &str) -> Option<u64> {
    let (_, total_part) = val.rsplit_once('/')?;
    total_part.trim().parse::<u64>().ok()
}

async fn download_russiamod_zip_from_url(
    app: Option<&AppHandle>,
    control: &RuDubControl,
    download_dir: &Path,
    url: &str,
    source_label: &str,
    task_id: &str,
) -> Result<PathBuf, String> {
    fs::create_dir_all(download_dir).map_err(|e| {
        format!(
            "Не удалось создать папку загрузок {}: {e}",
            download_dir.display()
        )
    })?;

    let final_path = download_dir.join(ARCHIVE_FILE_NAME);
    let part_path = download_dir.join(ARCHIVE_PART_NAME);
    let meta_url_path = download_dir.join("russiamod.source_url");

    // Do not mix partial .part bytes from two different mirrors/servers
    let prev_url = fs::read_to_string(&meta_url_path).unwrap_or_default();
    if !prev_url.trim().is_empty() && prev_url.trim() != url {
        let _ = fs::remove_file(&part_path);
    }
    let _ = fs::write(&meta_url_path, url);

    let client = reqwest::Client::builder()
        .user_agent("Mozilla/5.0 (Windows NT 10.0; Win64; x64) RAGE-Workshop/1.3")
        .connect_timeout(Duration::from_secs(30))
        .build()
        .map_err(|e| format!("Ошибка инициализации HTTP-клиента: {e}"))?;

    let mut existing_len = fs::metadata(&part_path)
        .ok()
        .filter(|m| m.is_file())
        .map(|m| m.len())
        .unwrap_or(0);

    let mut resp = {
        let mut req = client.get(url);
        if existing_len > 0 {
            req = req.header(reqwest::header::RANGE, format!("bytes={existing_len}-"));
        }
        req.send()
            .await
            .map_err(|e| format!("Не удалось подключиться к {source_label} ({url}): {e}"))?
    };

    if resp.status() == StatusCode::RANGE_NOT_SATISFIABLE {
        let _ = fs::remove_file(&part_path);
        existing_len = 0;
        resp = client
            .get(url)
            .send()
            .await
            .map_err(|e| format!("Повторный запрос загрузки ({source_label}) не удался: {e}"))?;
    }

    if !resp.status().is_success() {
        let status_code = resp.status().as_u16();
        let snippet = match resp.chunk().await {
            Ok(Some(bytes)) => {
                let slice = &bytes[..bytes.len().min(512)];
                String::from_utf8_lossy(slice).trim().to_string()
            }
            _ => String::new(),
        };
        if status_code == 530 || snippet.to_ascii_lowercase().contains("error code: 1033") {
            return Err(format!(
                "Сервер {source_label} временно недоступен (Cloudflare 530 / 1033)."
            ));
        }
        return Err(if snippet.is_empty() {
            format!("Ошибка загрузки архива ({source_label}): сервер вернул HTTP {status_code}.")
        } else {
            format!("Ошибка загрузки архива ({source_label}): HTTP {status_code} — {snippet}")
        });
    }

    let status = resp.status();
    let (file, mut downloaded, total_bytes) =
        if existing_len > 0 && status == StatusCode::PARTIAL_CONTENT {
            let content_range_total = resp
                .headers()
                .get(reqwest::header::CONTENT_RANGE)
                .and_then(|v| v.to_str().ok())
                .and_then(parse_total_from_content_range);
            let total = content_range_total
                .or_else(|| resp.content_length().map(|cl| existing_len.saturating_add(cl)));
            let f = OpenOptions::new()
                .create(true)
                .append(true)
                .open(&part_path)
                .map_err(|e| format!("Не удалось открыть .part файл для докачки: {e}"))?;
            (f, existing_len, total)
        } else {
            let total = resp.content_length();
            let f = File::create(&part_path)
                .map_err(|e| format!("Не удалось создать файл загрузки {}: {e}", part_path.display()))?;
            (f, 0u64, total)
        };

    if let Some(total) = total_bytes {
        let remaining = total.saturating_sub(downloaded);
        let free_bytes = free_disk_bytes(download_dir);
        if free_bytes > 0 && free_bytes < remaining.saturating_add(BACKUP_DISK_MARGIN_BYTES) {
            return Err(format!(
                "Недостаточно свободного места в {} для загрузки архива: нужно {:.2} ГБ (с запасом 256 МБ), доступно {:.2} ГБ.",
                download_dir.display(),
                format_gb(remaining.saturating_add(BACKUP_DISK_MARGIN_BYTES)),
                format_gb(free_bytes)
            ));
        }
    }

    let mut writer = BufWriter::with_capacity(ZIP_IO_BUF_BYTES, file);
    let mut stream = resp.bytes_stream();
    let started = Instant::now();
    let started_downloaded = downloaded;
    let mut last_emit = Instant::now();

    emit_task_step(
        app,
        task_id,
        "downloading",
        if let Some(t) = total_bytes.filter(|&v| v > 0) {
            (downloaded as f64 / t as f64) * 100.0
        } else {
            1.0
        },
        match total_bytes {
            Some(t) if t > 0 => format!(
                "Загрузка russiamod.zip: {:.2} / {:.2} ГБ...",
                format_gb(downloaded),
                format_gb(t)
            ),
            _ => "Загрузка russiamod.zip...".into(),
        },
        Some(0.0),
        false,
        None,
    );

    while let Some(chunk_res) = stream.next().await {
        if control.cancel.load(Ordering::SeqCst) {
            let _ = writer.flush();
            return Err("Загрузка отменена (частичный файл .part сохранён для докачки).".into());
        }
        let chunk = chunk_res.map_err(|e| {
            let _ = writer.flush();
            format!("Сбой сети при загрузке russiamod.zip (прогресс сохранён в .part): {e}")
        })?;
        writer.write_all(&chunk).map_err(|e| {
            let _ = writer.flush();
            format!("Ошибка записи загруженного фрагмента: {e}")
        })?;
        downloaded = downloaded.saturating_add(chunk.len() as u64);

        if last_emit.elapsed() >= Duration::from_millis(120) {
            let elapsed = started.elapsed().as_secs_f64().max(0.001);
            let session_bytes = downloaded.saturating_sub(started_downloaded);
            let speed_mb = (session_bytes as f64 / 1_048_576.0) / elapsed;
            let (pct, msg) = match total_bytes {
                Some(t) if t > 0 => (
                    (downloaded as f64 / t as f64) * 100.0,
                    format!(
                        "{:.2} / {:.2} ГБ • russiamod.zip",
                        format_gb(downloaded),
                        format_gb(t)
                    ),
                ),
                _ => (
                    50.0,
                    format!("{:.2} ГБ загружено • russiamod.zip", format_gb(downloaded)),
                ),
            };
            emit_task_step(
                app,
                task_id,
                "downloading",
                pct,
                msg,
                Some(speed_mb),
                false,
                None,
            );
            last_emit = Instant::now();
        }
    }

    writer
        .flush()
        .map_err(|e| format!("Ошибка сброса буфера загрузки: {e}"))?;
    drop(writer);

    if final_path.exists() {
        let _ = fs::remove_file(&final_path);
    }
    fs::rename(&part_path, &final_path).map_err(|e| {
        format!(
            "Не удалось завершить переименование {} -> {}: {e}",
            part_path.display(),
            final_path.display()
        )
    })?;

    emit_task_step(
        app,
        task_id,
        "downloading",
        100.0,
        format!("Загрузка завершена ({:.2} ГБ).", format_gb(downloaded)),
        None,
        false,
        None,
    );

    let _ = fs::remove_file(&meta_url_path);
    Ok(final_path)
}

async fn download_russiamod_zip(
    app: Option<&AppHandle>,
    control: &RuDubControl,
    download_dir: &Path,
    preferred_source: &str,
    task_id: &str,
) -> Result<(PathBuf, String), String> {
    let urls: [(&str, &str); 2] =
        if preferred_source == "download_mirror" || preferred_source == "download_server2" {
            [
                (RUSSIA_MOD_MIRROR_URL, "Server 2"),
                (RUSSIA_MOD_DOKPUB_URL, "Server 1"),
            ]
        } else {
            [
                (RUSSIA_MOD_DOKPUB_URL, "Server 1"),
                (RUSSIA_MOD_MIRROR_URL, "Server 2"),
            ]
        };

    let mut last_err = String::new();
    for (idx, (url, label)) in urls.iter().enumerate() {
        match download_russiamod_zip_from_url(app, control, download_dir, url, label, task_id).await {
            Ok(p) => return Ok((p, (*url).to_string())),
            Err(err) => {
                if control.cancel.load(Ordering::SeqCst) {
                    return Err(err);
                }
                last_err = err;
                if idx + 1 < urls.len() {
                    emit_task_step(
                        app,
                        task_id,
                        "downloading",
                        2.0,
                        format!("{label} недоступен — пробуем запасное зеркало {}...", urls[idx + 1].1),
                        None,
                        false,
                        None,
                    );
                }
            }
        }
    }
    Err(format!(
        "{last_err} Попробуйте выбрать локальный архив (.zip) или распакованную папку с озвучкой."
    ))
}

fn spawn_pipe_tail_thread<R: Read + Send + 'static>(pipe: R) -> thread::JoinHandle<Vec<String>> {
    thread::spawn(move || {
        let reader = BufReader::new(pipe);
        let mut lines = Vec::new();
        for line_res in reader.lines() {
            if let Ok(line) = line_res {
                let clean = line.trim().to_string();
                if !clean.is_empty() {
                    lines.push(clean);
                    if lines.len() > 25 {
                        lines.remove(0);
                    }
                }
            }
        }
        lines
    })
}

fn move_or_copy_file_into_game(
    src_file: &Path,
    dst_file: &Path,
    game_dir: &Path,
    has_valid_backup: bool,
    delete_src_after_copy: bool,
    expected_sha256: Option<&str>,
    cancel: &AtomicBool,
    app: Option<&AppHandle>,
    task_id: &str,
    phase: &str,
    pct: f64,
    label: &str,
) -> Result<Option<String>, String> {
    let src_size = regular_nonempty_size(src_file)
        .ok_or_else(|| format!("Исходный файл {} пуст или отсутствует.", src_file.display()))?;

    if delete_src_after_copy {
        // Same-volume fast atomic move when possible
        if fs::rename(src_file, dst_file).is_ok() {
            return Ok(None);
        }
    }

    let game_free = free_disk_bytes(game_dir);
    let existing_dst_size = regular_nonempty_size(dst_file).unwrap_or(0);
    let file_name = dst_file
        .file_name()
        .and_then(|s| s.to_str())
        .unwrap_or("file.rpf");

    if game_free == 0 || game_free >= src_size.saturating_add(GAME_ATOMIC_MARGIN_BYTES) {
        let tmp_dst = game_dir.join(format!("{file_name}.rw_tmp"));
        let _ = fs::remove_file(&tmp_dst);
        let copy_res = stream_copy_with_sha256(
            src_file,
            &tmp_dst,
            src_size,
            cancel,
            &mut |copied, speed_mb| {
                emit_task_step(
                    app,
                    task_id,
                    phase,
                    pct,
                    format!(
                        "{label}: {:.2} / {:.2} ГБ • {file_name}",
                        format_gb(copied),
                        format_gb(src_size)
                    ),
                    Some(speed_mb),
                    false,
                    None,
                );
            },
        );
        let (_, actual_sha) = match copy_res {
            Ok(v) => v,
            Err(e) => {
                let _ = fs::remove_file(&tmp_dst);
                return Err(e);
            }
        };
        if let Some(exp) = expected_sha256.filter(|s| !s.is_empty()) {
            if !actual_sha.eq_ignore_ascii_case(exp) {
                let _ = fs::remove_file(&tmp_dst);
                return Err(format!(
                    "Контрольная сумма {file_name} не совпала с резервной копией (ожидалось {exp}, получено {actual_sha})."
                ));
            }
        }
        if dst_file.exists() {
            fs::remove_file(dst_file).map_err(|e| {
                let _ = fs::remove_file(&tmp_dst);
                format!("Не удалось заменить {}: {e}", dst_file.display())
            })?;
        }
        fs::rename(&tmp_dst, dst_file).map_err(|e| {
            let _ = fs::remove_file(&tmp_dst);
            format!("Не удалось переименовать {} -> {}: {e}", tmp_dst.display(), dst_file.display())
        })?;
        if delete_src_after_copy {
            let _ = fs::remove_file(src_file);
        }
        return Ok(Some(actual_sha));
    }

    if has_valid_backup
        && game_free.saturating_add(existing_dst_size)
            >= src_size.saturating_add(GAME_INPLACE_MARGIN_BYTES)
    {
        // Only remove dst_file when a verified backup copy exists off-site and staged/backup file is non-empty!
        if dst_file.exists() {
            fs::remove_file(dst_file)
                .map_err(|e| format!("Не удалось удалить старый файл {}: {e}", dst_file.display()))?;
        }
        let (_, actual_sha) = stream_copy_with_sha256(
            src_file,
            dst_file,
            src_size,
            cancel,
            &mut |copied, speed_mb| {
                emit_task_step(
                    app,
                    task_id,
                    phase,
                    pct,
                    format!(
                        "{label}: {:.2} / {:.2} ГБ • {file_name}",
                        format_gb(copied),
                        format_gb(src_size)
                    ),
                    Some(speed_mb),
                    false,
                    None,
                );
            },
        )?;
        if let Some(exp) = expected_sha256.filter(|s| !s.is_empty()) {
            if !actual_sha.eq_ignore_ascii_case(exp) {
                return Err(format!(
                    "Контрольная сумма восстановленного {file_name} не совпала с манифестом."
                ));
            }
        }
        if delete_src_after_copy {
            let _ = fs::remove_file(src_file);
        }
        return Ok(Some(actual_sha));
    }

    if delete_src_after_copy {
        let _ = fs::remove_file(src_file);
    }
    Err(format!(
        "Недостаточно места на диске с игрой ({}) для замены {}: доступно {:.2} ГБ, требуется {:.2} ГБ.",
        game_dir.display(),
        file_name,
        format_gb(game_free),
        format_gb(src_size.saturating_add(GAME_ATOMIC_MARGIN_BYTES))
    ))
}

fn run_patch_stages(
    app: Option<&AppHandle>,
    control: &RuDubControl,
    pack_dir: &Path,
    stage_dir: &Path,
    game_dir: &Path,
    active_stages: &[StageDescriptor],
    has_valid_backup: bool,
    task_id: &str,
) -> Result<(Vec<String>, BTreeMap<String, String>), String> {
    if stage_dir.exists() {
        let _ = fs::remove_dir_all(stage_dir);
    }
    fs::create_dir_all(stage_dir).map_err(|e| {
        format!(
            "Не удалось создать папку стейджинга {}: {e}",
            stage_dir.display()
        )
    })?;

    let patcher_exe = pack_dir.join("patcher.exe");
    if !patcher_exe.is_file() {
        return Err(format!("Не найден patcher.exe в {}", pack_dir.display()));
    }

    let total_stages = active_stages.len().max(1);
    let mut installed_files = Vec::new();
    let mut sha_map = BTreeMap::new();

    for (idx, stage) in active_stages.iter().enumerate() {
        if control.cancel.load(Ordering::SeqCst) {
            return Err("Установка озвучки отменена пользователем.".into());
        }
        let (game_rpf, _, orig_size) = resolve_game_rpf_path(game_dir, stage.rpf_name).ok_or_else(|| {
            format!(
                "Целевой файл {} не найден в папке игры {} (и подпапках pack/).",
                stage.rpf_name,
                game_dir.display()
            )
        })?;
        let rpf_parent_dir = game_rpf.parent().unwrap_or(game_dir);
        let data_dir = pack_dir.join(stage.sub_dir);
        let staged_rpf = stage_dir.join(stage.rpf_name);
        let _ = fs::remove_file(&staged_rpf);

        let base_pct = (idx as f64 / total_stages as f64) * 100.0;
        emit_task_step(
            app,
            task_id,
            "patching",
            base_pct,
            format!(
                "Этап [{}/{}]: патч {} ({})...",
                idx + 1,
                total_stages,
                stage.rpf_name,
                stage.set_name
            ),
            None,
            false,
            None,
        );

        let mut cmd = Command::new(&patcher_exe);
        cmd.args([
            "--game",
            &rpf_parent_dir.to_string_lossy(),
            "--output",
            &stage_dir.to_string_lossy(),
            "--data",
            &data_dir.to_string_lossy(),
            "--file",
            stage.rpf_name,
        ]);
        cmd.current_dir(pack_dir);
        cmd.stdout(Stdio::piped());
        cmd.stderr(Stdio::piped());
        #[cfg(windows)]
        {
            use std::os::windows::process::CommandExt;
            const CREATE_NO_WINDOW: u32 = 0x0800_0000;
            cmd.creation_flags(CREATE_NO_WINDOW);
        }

        let mut child = cmd
            .spawn()
            .map_err(|e| format!("Не удалось запустить patcher.exe: {e}"))?;
        let pid = child.id();
        if let Ok(mut g) = control.patcher_pid.lock() {
            *g = Some(pid);
        }

        let stdout_thread = child.stdout.take().map(spawn_pipe_tail_thread);
        let stderr_thread = child.stderr.take().map(spawn_pipe_tail_thread);

        let exit_status = loop {
            if control.cancel.load(Ordering::SeqCst) {
                let _ = child.kill();
                kill_pid_exact(pid);
                let _ = child.wait();
                if let Ok(mut g) = control.patcher_pid.lock() {
                    *g = None;
                }
                if let Some(h) = stdout_thread {
                    let _ = h.join();
                }
                if let Some(h) = stderr_thread {
                    let _ = h.join();
                }
                let _ = fs::remove_file(&staged_rpf);
                return Err("Патчинг отменён пользователем.".into());
            }

            match child.try_wait() {
                Ok(Some(st)) => break st,
                Ok(None) => {
                    let staged_size = fs::metadata(&staged_rpf).map(|m| m.len()).unwrap_or(0);
                    let frac = (staged_size as f64 / orig_size as f64).clamp(0.0, 0.99);
                    let pct = ((idx as f64 + frac) / total_stages as f64) * 100.0;
                    emit_task_step(
                        app,
                        task_id,
                        "patching",
                        pct,
                        format!(
                            "Этап [{}/{}]: {} — {:.2} / {:.2} ГБ",
                            idx + 1,
                            total_stages,
                            stage.rpf_name,
                            format_gb(staged_size),
                            format_gb(orig_size)
                        ),
                        None,
                        false,
                        None,
                    );
                    thread::sleep(Duration::from_millis(200));
                }
                Err(e) => {
                    if let Ok(mut g) = control.patcher_pid.lock() {
                        *g = None;
                    }
                    let _ = fs::remove_file(&staged_rpf);
                    return Err(format!("Ошибка ожидания patcher.exe: {e}"));
                }
            }
        };

        if let Ok(mut g) = control.patcher_pid.lock() {
            *g = None;
        }
        let stdout_tail = stdout_thread
            .and_then(|h| h.join().ok())
            .unwrap_or_default();
        let stderr_tail = stderr_thread
            .and_then(|h| h.join().ok())
            .unwrap_or_default();

        let code = exit_status.code().unwrap_or(-1);
        if code != 0 {
            let _ = fs::remove_file(&staged_rpf);
            let tail = if !stderr_tail.is_empty() {
                stderr_tail.join(" | ")
            } else {
                stdout_tail.join(" | ")
            };
            return Err(match code {
                2 => format!(
                    "Файл {} занят другим модом или процессом (код 2). {}",
                    stage.rpf_name, tail
                ),
                5 => format!(
                    "Неподдерживаемая версия или билд игры для {} (код 5). {}",
                    stage.rpf_name, tail
                ),
                _ => format!(
                    "patcher.exe завершился с кодом {code} на файле {}: {}",
                    stage.rpf_name, tail
                ),
            });
        }

        if regular_nonempty_size(&staged_rpf).is_none() {
            return Err(format!(
                "patcher.exe завершился успешно, но выходной файл {} не создан или пуст.",
                staged_rpf.display()
            ));
        }

        let move_pct = (((idx + 1) as f64) / total_stages as f64) * 100.0;
        let maybe_sha = move_or_copy_file_into_game(
            &staged_rpf,
            &game_rpf,
            rpf_parent_dir,
            has_valid_backup,
            true,
            None,
            &control.cancel,
            app,
            task_id,
            "patching",
            move_pct,
            "Перенос пропатченного файла",
        )?;

        installed_files.push(stage.rpf_name.to_string());
        if let Some(sha) = maybe_sha {
            sha_map.insert(stage.rpf_name.to_string(), sha);
        }
    }

    Ok((installed_files, sha_map))
}

pub async fn install_ru_dub(
    app: Option<&AppHandle>,
    control: Arc<RuDubControl>,
    game: Arc<Mutex<RunningGame>>,
    cfg: &LauncherConfig,
    source_mode: &str,
    local_path: Option<&str>,
    auto_backup: bool,
    cleanup_temp: bool,
    task_id: &str,
) -> Result<RuDubStatus, String> {
    ensure_game_not_running(&game)?;
    let _guard = OwnedBusyGuard::acquire(Arc::clone(&control))?;

    let mode = source_mode.trim().to_ascii_lowercase();
    if mode != "download"
        && mode != "download_server1"
        && mode != "download_server2"
        && mode != "download_mirror"
        && mode != "local_zip"
        && mode != "local_dir"
    {
        return Err(format!("Неизвестный режим источника озвучки: {source_mode}"));
    }

    let game_dir_str = cfg.game_dir.trim().to_string();
    let game_dir = PathBuf::from(&game_dir_str);
    validate_game_dir_targets(&game_dir)?;

    let local_trimmed = local_path.unwrap_or("").trim().to_string();
    if mode == "local_zip" {
        if local_trimmed.is_empty() {
            return Err("Не указан путь к локальному .zip архиву озвучки.".into());
        }
        let lp = PathBuf::from(&local_trimmed);
        if !lp.is_file() {
            return Err(format!("Файл архива не найден: {}", lp.display()));
        }
        validate_zip_has_ru_dub_contents(&lp, &game_dir)?;
    } else if mode == "local_dir" {
        if local_trimmed.is_empty() {
            return Err("Не указан путь к локальной папке с озвучкой.".into());
        }
        let lp = PathBuf::from(&local_trimmed);
        validate_local_pack_dir(&lp, &game_dir)?;
    }

    let (backup_dir, _) = resolve_backup_dir(cfg);
    let (_, initial_has_backup) = read_verified_backup_manifest(&backup_dir);
    let initial_installed = read_game_install_marker(&game_dir).is_some();

    if auto_backup && !initial_has_backup {
        if initial_installed {
            emit_task_step(
                app,
                task_id,
                "backing_up",
                1.0,
                "Игра уже помечена как пропатченная без резервной копии — бэкап не создан.".into(),
                None,
                false,
                None,
            );
        } else {
            let cfg_clone = cfg.clone();
            let ctl_clone = Arc::clone(&control);
            let app_clone = app.cloned();
            let tid = task_id.to_string();
            let res = tauri::async_runtime::spawn_blocking(move || {
                backup_game_files_inner(app_clone.as_ref(), &ctl_clone, &cfg_clone, &tid, false)
            })
            .await
            .map_err(|e| format!("Сбой задачи резервного копирования: {e}"))?;
            if let Err(err) = res {
                emit_task_step(
                    app,
                    task_id,
                    "error",
                    100.0,
                    err.clone(),
                    None,
                    true,
                    Some(err.clone()),
                );
                return Err(err);
            }
        }
    }

    let (_, has_valid_backup) = read_verified_backup_manifest(&backup_dir);

    let mut downloaded_archive_to_clean: Option<PathBuf> = None;
    let mut download_used_url: Option<String> = None;
    let zip_to_extract: Option<PathBuf> = match mode.as_str() {
        "download" | "download_server1" | "download_server2" | "download_mirror" => {
            let (existing_cached, _) = find_cached_archive(cfg, &backup_dir);
            let usable_cached = existing_cached.filter(|p| {
                validate_zip_has_ru_dub_contents(p, &game_dir).is_ok()
            });
            let archive_path = if let Some(cached) = usable_cached {
                emit_task_step(
                    app,
                    task_id,
                    "downloading",
                    100.0,
                    format!("Используется уже загруженный архив {}", cached.display()),
                    None,
                    false,
                    None,
                );
                download_used_url = Some(
                    if mode == "download_mirror" || mode == "download_server2" {
                        RUSSIA_MOD_MIRROR_URL.to_string()
                    } else {
                        RUSSIA_MOD_DOKPUB_URL.to_string()
                    },
                );
                cached
            } else {
                let dl_dir = resolve_download_dir(&backup_dir);
                let stale = dl_dir.join(ARCHIVE_FILE_NAME);
                if stale.exists() {
                    let _ = fs::remove_file(&stale);
                }
                match download_russiamod_zip(app, &control, &dl_dir, &mode, task_id).await {
                    Ok((p, used_url)) => {
                        download_used_url = Some(used_url);
                        p
                    }
                    Err(err) => {
                        emit_task_step(
                            app,
                            task_id,
                            "error",
                            100.0,
                            err.clone(),
                            None,
                            true,
                            Some(err.clone()),
                        );
                        return Err(err);
                    }
                }
            };
            if cleanup_temp {
                downloaded_archive_to_clean = Some(archive_path.clone());
            }
            Some(archive_path)
        }
        "local_zip" => Some(PathBuf::from(&local_trimmed)),
        "local_dir" => None,
        _ => unreachable!(),
    };

    let work_dir = backup_dir.join("_work");
    let stage_dir = backup_dir.join("_stage");
    let cfg_clone = cfg.clone();
    let ctl_clone = Arc::clone(&control);
    let app_clone = app.cloned();
    let tid = task_id.to_string();
    let mode_clone = mode.clone();
    let local_clone = local_trimmed.clone();
    let backup_dir_clone = backup_dir.clone();

    let blocking_res = tauri::async_runtime::spawn_blocking(move || -> Result<(), String> {
        let (pack_dir, active_stages, clean_work_dir) = if let Some(zip_path) = zip_to_extract {
            let stages = extract_ru_dub_zip(
                &zip_path,
                &game_dir,
                &work_dir,
                &ctl_clone.cancel,
                app_clone.as_ref(),
                &tid,
            )?;
            (work_dir.clone(), stages, true)
        } else {
            let dir = PathBuf::from(&local_clone);
            let stages = validate_local_pack_dir(&dir, &game_dir)?;
            (dir, stages, false)
        };

        let patch_res = run_patch_stages(
            app_clone.as_ref(),
            &ctl_clone,
            &pack_dir,
            &stage_dir,
            &game_dir,
            &active_stages,
            has_valid_backup,
            &tid,
        );

        let _ = fs::remove_dir_all(&stage_dir);
        if clean_work_dir {
            let _ = fs::remove_dir_all(&work_dir);
        }

        let (installed_files, sha256_by_file) = patch_res?;

        let source_used = match mode_clone.as_str() {
            "download" | "download_mirror" => download_used_url
                .clone()
                .unwrap_or_else(|| RUSSIA_MOD_DOKPUB_URL.to_string()),
            _ => local_clone,
        };
        let marker = InstallStateMarker {
            installed: true,
            installed_at: Utc::now().to_rfc3339(),
            uninstalled_at: None,
            game_dir: game_dir_str,
            source_used,
            installed_files,
            sha256_by_file,
        };
        write_json_atomic(&game_dir.join(GAME_INSTALL_MARKER_FILE), &marker)?;
        write_json_atomic(&backup_dir_clone.join(BACKUP_INSTALL_MARKER_FILE), &marker)?;

        if let Some(dl_zip) = downloaded_archive_to_clean {
            let _ = fs::remove_file(dl_zip);
            let _ = fs::remove_file(resolve_download_dir(&backup_dir_clone).join(ARCHIVE_PART_NAME));
        }

        Ok(())
    })
    .await
    .map_err(|e| format!("Сбой задачи установки озвучки: {e}"))?;

    if let Err(err) = blocking_res {
        emit_task_step(
            app,
            task_id,
            "error",
            100.0,
            err.clone(),
            None,
            true,
            Some(err.clone()),
        );
        return Err(err);
    }

    emit_task_step(
        app,
        task_id,
        "done",
        100.0,
        "Русская озвучка успешно установлена!".into(),
        None,
        true,
        None,
    );

    Ok(get_ru_dub_status(&cfg_clone, &control))
}

fn uninstall_ru_dub_inner(
    app: Option<&AppHandle>,
    control: &RuDubControl,
    cfg: &LauncherConfig,
    task_id: &str,
) -> Result<RuDubStatus, String> {
    let game_dir_str = cfg.game_dir.trim().to_string();
    let game_dir = PathBuf::from(&game_dir_str);
    if game_dir_str.is_empty() || !game_dir.is_dir() {
        return Err("Папка игры не указана или не существует.".into());
    }

    let (backup_dir, _) = resolve_backup_dir(cfg);
    let (manifest_opt, has_backup) = read_verified_backup_manifest(&backup_dir);
    let manifest = if has_backup {
        manifest_opt.expect("has_backup guarantees manifest exists")
    } else {
        return Err(
            "Удаление невозможно: не найдена целая резервная копия оригинальных файлов игры. Сначала создайте резервную копию (или восстановите файлы вручную)."
                .into(),
        );
    };

    let total_restore_bytes: u64 = manifest.files.iter().map(|r| r.size_bytes).sum();
    emit_task_step(
        app,
        task_id,
        "restoring",
        0.5,
        format!(
            "Восстановление оригинальных файлов игры ({:.2} ГБ)...",
            format_gb(total_restore_bytes)
        ),
        Some(0.0),
        false,
        None,
    );

    let mut restored_bytes = 0u64;
    for rec in &manifest.files {
        if control.cancel.load(Ordering::SeqCst) {
            return Err("Восстановление отменено пользователем.".into());
        }
        let src_backup = backup_dir.join(&rec.file_name);
        let dst_game = if !rec.rel_path.trim().is_empty() {
            game_dir.join(&rec.rel_path)
        } else if let Some((existing_path, _, _)) = resolve_game_rpf_path(&game_dir, &rec.file_name) {
            existing_path
        } else {
            game_dir.join(&rec.file_name)
        };
        if let Some(parent) = dst_game.parent() {
            let _ = fs::create_dir_all(parent);
        }
        let dst_parent = dst_game.parent().unwrap_or(&game_dir);
        let base_pct = if total_restore_bytes > 0 {
            (restored_bytes as f64 / total_restore_bytes as f64) * 98.0
        } else {
            50.0
        };

        move_or_copy_file_into_game(
            &src_backup,
            &dst_game,
            dst_parent,
            true,
            false,
            Some(&rec.sha256),
            &control.cancel,
            app,
            task_id,
            "restoring",
            base_pct,
            "Восстановление оригинала",
        )?;

        restored_bytes = restored_bytes.saturating_add(rec.size_bytes);
    }

    let game_marker = game_dir.join(GAME_INSTALL_MARKER_FILE);
    if game_marker.exists() {
        fs::remove_file(&game_marker).map_err(|e| {
            format!(
                "Не удалось удалить маркер установки {}: {e}",
                game_marker.display()
            )
        })?;
    }

    let backup_marker_path = backup_dir.join(BACKUP_INSTALL_MARKER_FILE);
    let prev = fs::read_to_string(&backup_marker_path)
        .ok()
        .and_then(|s| serde_json::from_str::<InstallStateMarker>(&s).ok());
    let updated_marker = InstallStateMarker {
        installed: false,
        installed_at: prev
            .as_ref()
            .map(|p| p.installed_at.clone())
            .unwrap_or_default(),
        uninstalled_at: Some(Utc::now().to_rfc3339()),
        game_dir: game_dir_str,
        source_used: prev
            .as_ref()
            .map(|p| p.source_used.clone())
            .unwrap_or_default(),
        installed_files: Vec::new(),
        sha256_by_file: BTreeMap::new(),
    };
    let _ = write_json_atomic(&backup_marker_path, &updated_marker);

    emit_task_step(
        app,
        task_id,
        "done",
        100.0,
        "Оригинальные файлы игры восстановлены, озвучка удалена.".into(),
        None,
        true,
        None,
    );

    Ok(get_ru_dub_status(cfg, control))
}

pub fn uninstall_ru_dub(
    app: Option<&AppHandle>,
    control: Arc<RuDubControl>,
    game: Arc<Mutex<RunningGame>>,
    cfg: &LauncherConfig,
    task_id: &str,
) -> Result<RuDubStatus, String> {
    ensure_game_not_running(&game)?;
    let _guard = OwnedBusyGuard::acquire(Arc::clone(&control))?;
    match uninstall_ru_dub_inner(app, &control, cfg, task_id) {
        Ok(st) => Ok(st),
        Err(err) => {
            emit_task_step(
                app,
                task_id,
                "error",
                100.0,
                err.clone(),
                None,
                true,
                Some(err.clone()),
            );
            Err(err)
        }
    }
}

pub fn delete_ru_dub_backup(control: Arc<RuDubControl>, cfg: &LauncherConfig) -> Result<RuDubStatus, String> {
    let _guard = OwnedBusyGuard::acquire(Arc::clone(&control))?;
    let status = get_ru_dub_status(cfg, &control);
    if status.installed {
        return Err(
            "Нельзя удалить резервную копию, пока установлена русская озвучка. Сначала удалите озвучку."
                .into(),
        );
    }

    let (backup_dir, _) = resolve_backup_dir(cfg);
    if let (Some(manifest), _) = read_verified_backup_manifest(&backup_dir) {
        for rec in &manifest.files {
            let p = backup_dir.join(&rec.file_name);
            if p.exists() {
                fs::remove_file(&p)
                    .map_err(|e| format!("Не удалось удалить {}: {e}", p.display()))?;
            }
        }
    }
    for stage in RU_DUB_STAGES {
        for name in [stage.rpf_name.to_string(), format!("{}.tmp", stage.rpf_name)] {
            let p = backup_dir.join(name);
            if p.exists() {
                fs::remove_file(&p)
                    .map_err(|e| format!("Не удалось удалить {}: {e}", p.display()))?;
            }
        }
    }
    let manifest_path = backup_dir.join(BACKUP_MANIFEST_FILE);
    if manifest_path.exists() {
        fs::remove_file(&manifest_path)
            .map_err(|e| format!("Не удалось удалить {}: {e}", manifest_path.display()))?;
    }
    let state_path = backup_dir.join(BACKUP_INSTALL_MARKER_FILE);
    if state_path.exists() {
        let _ = fs::remove_file(&state_path);
    }

    drop(_guard);
    Ok(get_ru_dub_status(cfg, &control))
}

#[cfg(test)]
mod tests {
    use super::*;
    use crate::config::default_config;
    use zip::write::SimpleFileOptions;

    fn make_test_cfg(game_dir: &Path, backup_dir: &Path) -> LauncherConfig {
        let mut cfg = default_config();
        cfg.game_dir = game_dir.to_string_lossy().to_string();
        cfg.ru_dub_backup_dir = backup_dir.to_string_lossy().to_string();
        cfg.storage_dir = backup_dir
            .parent()
            .unwrap_or(backup_dir)
            .to_string_lossy()
            .to_string();
        cfg
    }

    fn sha256_bytes(data: &[u8]) -> String {
        let mut hasher = Sha256::new();
        hasher.update(data);
        hex::encode(hasher.finalize())
    }

    fn write_zip_entries(zip_path: &Path, entries: &[(&str, &[u8])]) {
        let f = File::create(zip_path).unwrap();
        let mut zw = zip::ZipWriter::new(f);
        let opts = SimpleFileOptions::default();
        for (name, bytes) in entries {
            zw.start_file(*name, opts).unwrap();
            zw.write_all(bytes).unwrap();
        }
        zw.finish().unwrap();
    }

    #[test]
    fn uninstall_strict_gate_fails_without_manifest_and_when_backup_corrupt_or_missing() {
        let tmp = tempfile::tempdir().unwrap();
        let game_dir = tmp.path().join("game");
        let backup_dir = tmp.path().join("backup");
        fs::create_dir_all(&game_dir).unwrap();
        fs::create_dir_all(&backup_dir).unwrap();
        fs::write(game_dir.join("data.rpf"), b"ORIG_DATA_BYTES").unwrap();

        let cfg = make_test_cfg(&game_dir, &backup_dir);
        let control = Arc::new(RuDubControl::default());
        let game = Arc::new(Mutex::new(RunningGame::default()));

        // 1. No manifest at all -> must fail
        let err1 = uninstall_ru_dub(None, Arc::clone(&control), Arc::clone(&game), &cfg, "t1")
            .unwrap_err();
        assert!(err1.contains("резервная копия"), "unexpected err: {err1}");

        // 2. Create real backup, then remove backed-up file -> must fail
        backup_game_files(None, Arc::clone(&control), Arc::clone(&game), &cfg, "t2").unwrap();
        assert!(get_ru_dub_status(&cfg, &control).has_backup);

        fs::remove_file(backup_dir.join("data.rpf")).unwrap();
        assert!(!get_ru_dub_status(&cfg, &control).has_backup);
        let err2 = uninstall_ru_dub(None, Arc::clone(&control), Arc::clone(&game), &cfg, "t3")
            .unwrap_err();
        assert!(err2.contains("резервная копия"), "unexpected err: {err2}");

        // 3. Put file back with wrong size -> must fail
        fs::write(backup_dir.join("data.rpf"), b"SHORT").unwrap();
        assert!(!get_ru_dub_status(&cfg, &control).has_backup);
        let err3 = uninstall_ru_dub(None, Arc::clone(&control), Arc::clone(&game), &cfg, "t4")
            .unwrap_err();
        assert!(err3.contains("резервная копия"), "unexpected err: {err3}");
    }

    #[test]
    fn backup_tamper_and_uninstall_restores_exact_bytes_and_sha256() {
        let tmp = tempfile::tempdir().unwrap();
        let game_dir = tmp.path().join("game");
        let backup_dir = tmp.path().join("backup");
        fs::create_dir_all(&game_dir).unwrap();

        let orig_data = b"ORIGINAL_DATA_RPF_PAYLOAD_1234567890".to_vec();
        let orig_audio = b"ORIGINAL_AUDIO_RPF_PAYLOAD_ABCDEFGHIJ".to_vec();
        fs::write(game_dir.join("data.rpf"), &orig_data).unwrap();
        fs::write(game_dir.join("audio.rpf"), &orig_audio).unwrap();

        let cfg = make_test_cfg(&game_dir, &backup_dir);
        let control = Arc::new(RuDubControl::default());
        let game = Arc::new(Mutex::new(RunningGame::default()));

        let backed_status =
            backup_game_files(None, Arc::clone(&control), Arc::clone(&game), &cfg, "b1").unwrap();
        assert!(backed_status.has_backup);
        assert!(backed_status.backup_matches_game_dir);
        assert_eq!(backed_status.backup_total_bytes, (orig_data.len() + orig_audio.len()) as u64);

        // Simulate modded/patched files & install markers
        fs::write(game_dir.join("data.rpf"), b"MODDED_RU_DATA_XXXX").unwrap();
        fs::write(game_dir.join("audio.rpf"), b"MODDED_RU_AUDIO_YYYYYYYYYYYY").unwrap();
        let marker = InstallStateMarker {
            installed: true,
            installed_at: Utc::now().to_rfc3339(),
            uninstalled_at: None,
            game_dir: cfg.game_dir.clone(),
            source_used: "test".into(),
            installed_files: vec!["data.rpf".into(), "audio.rpf".into()],
            sha256_by_file: BTreeMap::new(),
        };
        write_json_atomic(&game_dir.join(GAME_INSTALL_MARKER_FILE), &marker).unwrap();
        write_json_atomic(&backup_dir.join(BACKUP_INSTALL_MARKER_FILE), &marker).unwrap();
        assert!(get_ru_dub_status(&cfg, &control).installed);

        // Uninstall must restore exact original bytes & SHA-256 and remove game marker
        let after =
            uninstall_ru_dub(None, Arc::clone(&control), Arc::clone(&game), &cfg, "u1").unwrap();
        assert!(!after.installed);
        assert!(after.has_backup);
        assert!(!game_dir.join(GAME_INSTALL_MARKER_FILE).exists());

        let restored_data = fs::read(game_dir.join("data.rpf")).unwrap();
        let restored_audio = fs::read(game_dir.join("audio.rpf")).unwrap();
        assert_eq!(sha256_bytes(&restored_data), sha256_bytes(&orig_data));
        assert_eq!(sha256_bytes(&restored_audio), sha256_bytes(&orig_audio));
        assert_eq!(restored_data, orig_data);
        assert_eq!(restored_audio, orig_audio);
    }

    #[test]
    fn backup_refuses_when_already_installed_without_backup() {
        let tmp = tempfile::tempdir().unwrap();
        let game_dir = tmp.path().join("game");
        let backup_dir = tmp.path().join("backup");
        fs::create_dir_all(&game_dir).unwrap();
        fs::write(game_dir.join("data.rpf"), b"MODDED_DATA").unwrap();

        let cfg = make_test_cfg(&game_dir, &backup_dir);
        let control = Arc::new(RuDubControl::default());
        let game = Arc::new(Mutex::new(RunningGame::default()));

        let marker = InstallStateMarker {
            installed: true,
            installed_at: Utc::now().to_rfc3339(),
            uninstalled_at: None,
            game_dir: cfg.game_dir.clone(),
            source_used: "test".into(),
            installed_files: vec!["data.rpf".into()],
            sha256_by_file: BTreeMap::new(),
        };
        write_json_atomic(&game_dir.join(GAME_INSTALL_MARKER_FILE), &marker).unwrap();

        let err = backup_game_files(None, control, game, &cfg, "b-refuse").unwrap_err();
        assert!(err.contains("запрещено") || err.contains("резервная копия"), "err: {err}");
    }

    #[test]
    fn delete_backup_refused_while_installed_and_succeeds_when_uninstalled() {
        let tmp = tempfile::tempdir().unwrap();
        let game_dir = tmp.path().join("game");
        let backup_dir = tmp.path().join("backup");
        fs::create_dir_all(&game_dir).unwrap();
        fs::write(game_dir.join("data.rpf"), b"ORIG_DATA").unwrap();

        let cfg = make_test_cfg(&game_dir, &backup_dir);
        let control = Arc::new(RuDubControl::default());
        let game = Arc::new(Mutex::new(RunningGame::default()));

        backup_game_files(None, Arc::clone(&control), Arc::clone(&game), &cfg, "b1").unwrap();

        let marker = InstallStateMarker {
            installed: true,
            installed_at: Utc::now().to_rfc3339(),
            uninstalled_at: None,
            game_dir: cfg.game_dir.clone(),
            source_used: "test".into(),
            installed_files: vec!["data.rpf".into()],
            sha256_by_file: BTreeMap::new(),
        };
        write_json_atomic(&game_dir.join(GAME_INSTALL_MARKER_FILE), &marker).unwrap();

        // Refused while installed
        let err = delete_ru_dub_backup(Arc::clone(&control), &cfg).unwrap_err();
        assert!(err.contains("установлена"), "err: {err}");
        assert!(backup_dir.join("data.rpf").is_file());

        // Uninstall, then delete backup succeeds
        uninstall_ru_dub(None, Arc::clone(&control), Arc::clone(&game), &cfg, "u1").unwrap();
        let st = delete_ru_dub_backup(Arc::clone(&control), &cfg).unwrap();
        assert!(!st.has_backup);
        assert!(!backup_dir.join("data.rpf").exists());
        assert!(!backup_dir.join(BACKUP_MANIFEST_FILE).exists());
    }

    #[test]
    fn zip_extraction_filters_stages_handles_wrapper_and_rejects_invalid() {
        let tmp = tempfile::tempdir().unwrap();
        let game_dir = tmp.path().join("game");
        fs::create_dir_all(&game_dir).unwrap();
        // Only data.rpf exists in game_dir (story000.rpf is absent -> must be skipped!)
        fs::write(game_dir.join("data.rpf"), b"GAME_DATA").unwrap();

        // 1. Wrapped archive
        let wrapped_zip = tmp.path().join("wrapped.zip");
        write_zip_entries(
            &wrapped_zip,
            &[
                ("DUB_PACK_for_friends/patcher.exe", b"MZ_PATCHER"),
                ("DUB_PACK_for_friends/README.txt", b"readme"),
                ("DUB_PACK_for_friends/patches/data/ru_loading_index.json", b"{}"),
                ("DUB_PACK_for_friends/patches/data/ru_loading_patch.bin", b"BIN_DATA"),
                ("DUB_PACK_for_friends/patches/story000/ru_voice_index.json", b"{}"),
                ("DUB_PACK_for_friends/patches/story000/ru_voice_patch.bin", b"BIG_SKIP"),
            ],
        );

        let work1 = tmp.path().join("work1");
        let cancel = AtomicBool::new(false);
        let stages1 = extract_ru_dub_zip(&wrapped_zip, &game_dir, &work1, &cancel, None, "z1").unwrap();
        assert_eq!(stages1.len(), 1);
        assert_eq!(stages1[0].rpf_name, "data.rpf");
        assert!(work1.join("patcher.exe").is_file());
        assert!(work1.join("patches/data/ru_loading_patch.bin").is_file());
        assert!(!work1.join("patches/story000/ru_voice_patch.bin").exists());

        // 2. Root-level archive (no wrapper)
        let root_zip = tmp.path().join("root.zip");
        write_zip_entries(
            &root_zip,
            &[
                ("patcher.exe", b"MZ_PATCHER"),
                ("patches/data/ru_loading_index.json", b"{}"),
                ("patches/data/ru_loading_patch.bin", b"BIN_DATA"),
            ],
        );
        let work2 = tmp.path().join("work2");
        let stages2 = extract_ru_dub_zip(&root_zip, &game_dir, &work2, &cancel, None, "z2").unwrap();
        assert_eq!(stages2.len(), 1);
        assert!(work2.join("patcher.exe").is_file());

        // 3. Missing patcher.exe -> rejected
        let no_patcher_zip = tmp.path().join("no_patcher.zip");
        write_zip_entries(
            &no_patcher_zip,
            &[
                ("patches/data/ru_loading_index.json", b"{}"),
                ("patches/data/ru_loading_patch.bin", b"BIN_DATA"),
            ],
        );
        let work3 = tmp.path().join("work3");
        assert!(extract_ru_dub_zip(&no_patcher_zip, &game_dir, &work3, &cancel, None, "z3").is_err());

        // 4. Missing patches for game's .rpf -> rejected
        let no_patches_zip = tmp.path().join("no_patches.zip");
        write_zip_entries(
            &no_patches_zip,
            &[
                ("patcher.exe", b"MZ_PATCHER"),
                ("patches/audio/ru_audio_index.json", b"{}"),
                ("patches/audio/ru_audio_patch.bin", b"AUDIO_ONLY"),
            ],
        );
        let work4 = tmp.path().join("work4");
        assert!(extract_ru_dub_zip(&no_patches_zip, &game_dir, &work4, &cancel, None, "z4").is_err());
    }

    #[test]
    fn resolves_backup_and_restores_nested_pack_rpf_files() {
        let tmp = tempfile::tempdir().unwrap();
        let game_dir = tmp.path().join("game");
        let backup_dir = tmp.path().join("backup");
        fs::create_dir_all(game_dir.join("pack").join("story000")).unwrap();
        fs::create_dir_all(game_dir.join("pack").join("story000_restofworld")).unwrap();
        fs::create_dir_all(game_dir.join("pack").join("shared_minigame000")).unwrap();

        let orig_data = b"ROOT_DATA_RPF";
        let orig_story = b"PACK_STORY000_RPF";
        let orig_row = b"PACK_RESTOFWORLD_RPF";
        let orig_mini = b"PACK_MINIGAME000_RPF";
        fs::write(game_dir.join("data.rpf"), orig_data).unwrap();
        fs::write(game_dir.join("pack/story000/story000.rpf"), orig_story).unwrap();
        fs::write(game_dir.join("pack/story000_restofworld/story000_restofworld.rpf"), orig_row).unwrap();
        fs::write(game_dir.join("pack/shared_minigame000/shared_minigame000.rpf"), orig_mini).unwrap();

        let cfg = make_test_cfg(&game_dir, &backup_dir);
        let control = Arc::new(RuDubControl::default());
        let game = Arc::new(Mutex::new(RunningGame::default()));

        let status = get_ru_dub_status(&cfg, &control);
        assert!(status.game_dir_valid);
        let found_count = status.targets.iter().filter(|t| t.exists_in_game).count();
        assert_eq!(found_count, 4);
        let st_story = status.targets.iter().find(|t| t.file_name == "story000.rpf").unwrap();
        assert_eq!(st_story.rel_path, "pack/story000/story000.rpf");

        let backed = backup_game_files(None, Arc::clone(&control), Arc::clone(&game), &cfg, "b_pack").unwrap();
        assert!(backed.has_backup);

        fs::write(game_dir.join("pack/story000/story000.rpf"), b"MODDED").unwrap();
        uninstall_ru_dub(None, Arc::clone(&control), Arc::clone(&game), &cfg, "u_pack").unwrap();
        assert_eq!(fs::read(game_dir.join("pack/story000/story000.rpf")).unwrap(), orig_story);
    }
}
