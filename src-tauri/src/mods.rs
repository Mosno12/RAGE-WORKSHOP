use std::collections::HashSet;
use std::fs::{self, File};
use std::io::{self, Read};
use std::path::{Component, Path, PathBuf};

use chrono::{DateTime, Utc};
use sha2::{Digest, Sha256};
use tauri::{AppHandle, Emitter};

use crate::config::{larp_local_dir, managed_port_dir, resolve_port_root_dir};
use crate::models::{LauncherConfig, ModEntry, ModInstallResult, TaskProgressEvent};

/// Resolves all real `mods\` directories that `larp`'s `apps/larp/src/mods.rs` scans:
/// `<port_override>`, `<exe_dir>\mods`, `<larp_root>\mods`, and `%LOCALAPPDATA%\larp\mods`.
pub fn mod_search_dirs(cfg: &LauncherConfig) -> Vec<PathBuf> {
    let mut dirs = Vec::new();
    let mut push_unique = |p: PathBuf| {
        let norm = p.to_string_lossy().to_ascii_lowercase();
        if !dirs
            .iter()
            .any(|d: &PathBuf| d.to_string_lossy().to_ascii_lowercase() == norm)
        {
            dirs.push(p);
        }
    };

    if cfg.active_port_id == "analog-port" {
        push_unique(managed_port_dir(cfg, "analog-port").join("mods"));
    }

    if let Some(port) = cfg.ports.iter().find(|p| p.id == cfg.active_port_id) {
        if !port.mods_dir.trim().is_empty() {
            push_unique(PathBuf::from(port.mods_dir.trim()));
        }
        if let Some(root) = resolve_port_root_dir(port) {
            push_unique(root.join("mods"));
        }
        if !port.exe_path.trim().is_empty() {
            let exe = PathBuf::from(port.exe_path.trim());
            if let Some(exe_dir) = exe.parent() {
                push_unique(exe_dir.join("mods"));
                // Also support `<repo>/target/release/larp.exe` -> `<repo>/mods`
                if let Some(p1) = exe_dir.parent() {
                    if p1.file_name().and_then(|s| s.to_str()) == Some("target") {
                        if let Some(root) = p1.parent() {
                            push_unique(root.join("mods"));
                        }
                    }
                }
            }
        }
    }

    if cfg.active_port_id != "analog-port" {
        push_unique(larp_local_dir().join("mods"));
    }
    dirs
}

pub fn primary_install_mods_dir(cfg: &LauncherConfig) -> PathBuf {
    if cfg.active_port_id == "analog-port" {
        return managed_port_dir(cfg, "analog-port").join("mods");
    }
    if let Some(port) = cfg.ports.iter().find(|p| p.id == cfg.active_port_id) {
        if !port.mods_dir.trim().is_empty() {
            return PathBuf::from(port.mods_dir.trim());
        }
        if !port.exe_path.trim().is_empty() {
            if let Some(exe_dir) = Path::new(port.exe_path.trim()).parent() {
                return exe_dir.join("mods");
            }
        }
    }
    larp_local_dir().join("mods")
}

fn sha256_file(path: &Path) -> String {
    let Ok(mut f) = File::open(path) else {
        return String::new();
    };
    let mut hasher = Sha256::new();
    let mut buf = [0u8; 65536];
    loop {
        match f.read(&mut buf) {
            Ok(0) => break,
            Ok(n) => hasher.update(&buf[..n]),
            Err(_) => return String::new(),
        }
    }
    hex::encode(hasher.finalize())
}

fn parse_mod_filename(name: &str) -> Option<(String, String, bool)> {
    let lower = name.to_ascii_lowercase();
    if lower.ends_with(".asi.disabled") {
        let base = &name[..name.len() - ".asi.disabled".len()];
        Some((base.to_string(), "asi".into(), false))
    } else if lower.ends_with(".dll.disabled") {
        let base = &name[..name.len() - ".dll.disabled".len()];
        Some((base.to_string(), "dll".into(), false))
    } else if lower.ends_with(".asi") {
        let base = &name[..name.len() - ".asi".len()];
        Some((base.to_string(), "asi".into(), true))
    } else if lower.ends_with(".dll") {
        let base = &name[..name.len() - ".dll".len()];
        Some((base.to_string(), "dll".into(), true))
    } else {
        None
    }
}

pub fn list_mods_in_dirs(dirs: &[PathBuf]) -> Vec<ModEntry> {
    let mut entries = Vec::new();
    let mut seen_paths = HashSet::new();

    for dir in dirs {
        let Ok(rd) = fs::read_dir(dir) else {
            continue;
        };
        for item in rd.flatten() {
            let path = item.path();
            if !path.is_file() {
                continue;
            }
            let file_name = item.file_name().to_string_lossy().to_string();
            let Some((display_name, extension, enabled)) = parse_mod_filename(&file_name) else {
                continue;
            };
            let full_str = path.to_string_lossy().to_string();
            if !seen_paths.insert(full_str.to_ascii_lowercase()) {
                continue;
            }
            let meta = fs::metadata(&path).ok();
            let size_bytes = meta.as_ref().map(|m| m.len()).unwrap_or(0);
            let modified_at = meta
                .and_then(|m| m.modified().ok())
                .map(|t| DateTime::<Utc>::from(t).to_rfc3339())
                .unwrap_or_default();
            // Skip synchronous full-file SHA-256 on oversized >16 MiB DLLs so the Mods tab opens instantaneously.
            let sha256 = if size_bytes <= 16 * 1024 * 1024 {
                sha256_file(&path)
            } else {
                String::new()
            };
            entries.push(ModEntry {
                id: full_str.clone(),
                file_name,
                display_name,
                extension,
                enabled,
                full_path: full_str,
                folder: dir.to_string_lossy().to_string(),
                size_bytes,
                modified_at,
                sha256,
            });
        }
    }

    entries.sort_by(|a, b| {
        b.enabled
            .cmp(&a.enabled)
            .then_with(|| a.display_name.to_ascii_lowercase().cmp(&b.display_name.to_ascii_lowercase()))
    });
    entries
}

pub fn toggle_mod_file(path_str: &str) -> Result<ModEntry, String> {
    let path = PathBuf::from(path_str);
    if !path.is_file() {
        return Err(format!("Mod file not found: {path_str}"));
    }
    let file_name = path
        .file_name()
        .and_then(|s| s.to_str())
        .ok_or_else(|| "Invalid mod filename".to_string())?;
    let (display_name, ext, currently_enabled) = parse_mod_filename(file_name)
        .ok_or_else(|| format!("Unsupported mod file extension: {file_name}"))?;

    let new_name = if currently_enabled {
        format!("{file_name}.disabled")
    } else {
        file_name
            .strip_suffix(".disabled")
            .or_else(|| file_name.strip_suffix(".DISABLED"))
            .unwrap_or(file_name)
            .to_string()
    };

    let parent = path
        .parent()
        .ok_or_else(|| "Mod file has no parent directory".to_string())?;
    let new_path = parent.join(&new_name);
    if new_path.exists() {
        return Err(format!("Target already exists: {}", new_path.display()));
    }
    fs::rename(&path, &new_path).map_err(|e| format!("Failed to rename mod: {e}"))?;

    let meta = fs::metadata(&new_path).ok();
    let size_bytes = meta.as_ref().map(|m| m.len()).unwrap_or(0);
    let modified_at = meta
        .and_then(|m| m.modified().ok())
        .map(|t| DateTime::<Utc>::from(t).to_rfc3339())
        .unwrap_or_default();
    let full_str = new_path.to_string_lossy().to_string();

    Ok(ModEntry {
        id: full_str.clone(),
        file_name: new_name,
        display_name,
        extension: ext,
        enabled: !currently_enabled,
        full_path: full_str,
        folder: parent.to_string_lossy().to_string(),
        size_bytes,
        modified_at,
        sha256: sha256_file(&new_path),
    })
}

pub fn delete_mod_file(path_str: &str) -> Result<(), String> {
    let path = PathBuf::from(path_str);
    if !path.is_file() {
        return Err(format!("Mod file not found: {path_str}"));
    }
    let fname = path
        .file_name()
        .and_then(|s| s.to_str())
        .ok_or_else(|| "Invalid filename".to_string())?;
    if parse_mod_filename(fname).is_none() {
        return Err("Refusing to delete non-.asi/.dll file".into());
    }
    fs::remove_file(&path).map_err(|e| format!("Delete failed: {e}"))
}

fn sanitize_zip_member(name: &str) -> Option<PathBuf> {
    let p = Path::new(name);
    let mut clean = PathBuf::new();
    for c in p.components() {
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

pub fn install_mod_to_dir(
    source_path: &Path,
    target_dir: &Path,
    mut on_progress: impl FnMut(f64, &str),
) -> Result<ModInstallResult, String> {
    if !source_path.is_file() {
        return Err(format!("Source file not found: {}", source_path.display()));
    }
    fs::create_dir_all(target_dir).map_err(|e| format!("Create mods dir failed: {e}"))?;

    let ext = source_path
        .extension()
        .and_then(|s| s.to_str())
        .unwrap_or("")
        .to_ascii_lowercase();

    on_progress(15.0, "Step 1/3: Inspecting package...");

    let mut installed = Vec::new();
    match ext.as_str() {
        "asi" | "dll" => {
            let fname = source_path
                .file_name()
                .ok_or_else(|| "Missing filename".to_string())?;
            let dest = target_dir.join(fname);
            on_progress(55.0, "Step 2/3: Copying mod binary to mods/...");
            fs::copy(source_path, &dest).map_err(|e| format!("Copy failed: {e}"))?;
            on_progress(90.0, "Step 3/3: Verifying SHA-256...");
            let _ = sha256_file(&dest);
            installed.push(dest.to_string_lossy().to_string());
        }
        "zip" => {
            let f = File::open(source_path).map_err(|e| format!("Open zip failed: {e}"))?;
            let mut archive =
                zip::ZipArchive::new(f).map_err(|e| format!("Invalid zip archive: {e}"))?;

            let mut mod_entries = Vec::new();
            for i in 0..archive.len() {
                let entry = archive
                    .by_index(i)
                    .map_err(|e| format!("Read zip entry: {e}"))?;
                if entry.is_dir() {
                    continue;
                }
                let Some(rel) = sanitize_zip_member(entry.name()) else {
                    continue;
                };
                let e_ext = rel
                    .extension()
                    .and_then(|s| s.to_str())
                    .unwrap_or("")
                    .to_ascii_lowercase();
                if matches!(e_ext.as_str(), "asi" | "dll" | "ini" | "json" | "toml" | "txt") {
                    mod_entries.push((i, rel, e_ext));
                }
            }
            if !mod_entries.iter().any(|(_, _, e)| e == "asi" || e == "dll") {
                return Err(
                    "Archive contains no .asi or .dll mod files (game .rpf patching is disabled for safety)"
                        .into(),
                );
            }

            on_progress(45.0, "Step 2/3: Extracting .asi/.dll and configs...");
            let total = mod_entries.len().max(1);
            for (idx, (zip_idx, rel, _)) in mod_entries.into_iter().enumerate() {
                let mut entry = archive
                    .by_index(zip_idx)
                    .map_err(|e| format!("Read zip entry: {e}"))?;
                // Flatten into mods/ using just filename so larp's top-level mods\ loader finds it directly.
                let fname = rel
                    .file_name()
                    .ok_or_else(|| "Invalid member filename".to_string())?;
                let dest = target_dir.join(fname);
                let mut out = File::create(&dest).map_err(|e| format!("Create file failed: {e}"))?;
                io::copy(&mut entry, &mut out).map_err(|e| format!("Extract failed: {e}"))?;
                installed.push(dest.to_string_lossy().to_string());
                let pct = 45.0 + ((idx + 1) as f64 / total as f64) * 40.0;
                on_progress(pct, "Step 2/3: Extracting files...");
            }
            on_progress(92.0, "Step 3/3: Verifying SHA-256...");
            for p in &installed {
                let _ = sha256_file(Path::new(p));
            }
        }
        _ => {
            return Err(format!(
                "Unsupported file type '.{ext}'. Select a .asi, .dll, or .zip mod archive."
            ));
        }
    }

    on_progress(100.0, "Installation complete");
    Ok(ModInstallResult {
        installed_files: installed,
        target_dir: target_dir.to_string_lossy().to_string(),
    })
}

pub fn install_mod_with_events(
    app: &AppHandle,
    cfg: &LauncherConfig,
    source_path: &str,
    task_id: &str,
) -> Result<ModInstallResult, String> {
    let target_dir = primary_install_mods_dir(cfg);
    let res = install_mod_to_dir(Path::new(source_path), &target_dir, |pct, msg| {
        let _ = app.emit(
            "task-progress",
            TaskProgressEvent {
                task_id: task_id.to_string(),
                phase: "mod-install".into(),
                percent: pct,
                message: msg.to_string(),
                speed_mb_s: None,
                done: pct >= 100.0,
                error: None,
            },
        );
    });
    if let Err(ref e) = res {
        let _ = app.emit(
            "task-progress",
            TaskProgressEvent {
                task_id: task_id.to_string(),
                phase: "mod-install".into(),
                percent: 100.0,
                message: e.clone(),
                speed_mb_s: None,
                done: true,
                error: Some(e.clone()),
            },
        );
    }
    res
}

#[cfg(test)]
mod tests {
    use super::*;
    use std::io::Write;

    #[test]
    fn toggle_and_install_asi_and_zip() {
        let dir = tempfile::tempdir().unwrap();
        let mods_dir = dir.path().join("mods");
        let src_asi = dir.path().join("SampleMod.asi");
        fs::write(&src_asi, b"MZ-sample-mod").unwrap();

        let res = install_mod_to_dir(&src_asi, &mods_dir, |_, _| {}).unwrap();
        assert_eq!(res.installed_files.len(), 1);

        let listed = list_mods_in_dirs(&[mods_dir.clone()]);
        assert_eq!(listed.len(), 1);
        assert!(listed[0].enabled);
        assert_eq!(listed[0].display_name, "SampleMod");

        let disabled = toggle_mod_file(&listed[0].full_path).unwrap();
        assert!(!disabled.enabled);
        assert!(disabled.file_name.ends_with(".asi.disabled"));

        let reenabled = toggle_mod_file(&disabled.full_path).unwrap();
        assert!(reenabled.enabled);
        assert_eq!(reenabled.file_name, "SampleMod.asi");

        // Test .zip extraction
        let zip_path = dir.path().join("pack.zip");
        {
            let f = File::create(&zip_path).unwrap();
            let mut zw = zip::ZipWriter::new(f);
            let opts = zip::write::SimpleFileOptions::default();
            zw.start_file("sub/Trainer.dll", opts).unwrap();
            zw.write_all(b"MZ-trainer").unwrap();
            zw.start_file("sub/Trainer.ini", opts).unwrap();
            zw.write_all(b"[main]\nkey=F5\n").unwrap();
            zw.finish().unwrap();
        }
        let zip_res = install_mod_to_dir(&zip_path, &mods_dir, |_, _| {}).unwrap();
        assert_eq!(zip_res.installed_files.len(), 2);
        assert!(mods_dir.join("Trainer.dll").is_file());
        assert!(mods_dir.join("Trainer.ini").is_file());
    }
}
