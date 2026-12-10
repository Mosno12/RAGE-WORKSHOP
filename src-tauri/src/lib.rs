mod config;
mod configs;
mod diagnostics;
mod github;
mod models;
mod mods;
mod optiscaler;
mod ru_dub;
mod runner;
mod saves;
mod vise;

use std::path::Path;
use std::sync::atomic::{AtomicBool, Ordering};
use std::sync::{Arc, Mutex};

use tauri::{AppHandle, Manager, State};

use crate::models::{
    CacheStatus, GithubCheckResponse, GithubInstallResult, IniEntry, IntegrityReport,
    LaunchPresetInfo, LauncherConfig, LogFileInfo, ModEntry, ModInstallResult, NvProfileStatus,
    PortDiskStatus, PortProfile, ProcessStatus, RuDubStatus, SavesOverview, ScanResult,
    SettingsIniDoc, SettingsXmlDoc, SystemDiagnostics, UnifiedGraphicsDoc, UpscalerStackStatus,
    ViseStatus, WorkshopHealthSummary, XmlParam,
};
use crate::runner::RunningGame;

pub struct AppState {
    pub config: Mutex<LauncherConfig>,
    pub game: Arc<Mutex<RunningGame>>,
    pub ru_dub: Arc<ru_dub::RuDubControl>,
    pub bg_finalize_active: Arc<AtomicBool>,
    pub pending_close_exit: Arc<AtomicBool>,
}

#[tauri::command]
fn get_config(state: State<'_, AppState>) -> Result<LauncherConfig, String> {
    let guard = state.config.lock().map_err(|_| "Config lock error".to_string())?;
    Ok(guard.clone())
}

#[tauri::command]
fn save_config_cmd(
    state: State<'_, AppState>,
    mut new_config: LauncherConfig,
) -> Result<LauncherConfig, String> {
    config::normalize_ports(&mut new_config);
    config::save_config(&new_config)?;
    config::sync_port_config_files(&new_config, "my-port");
    config::sync_port_config_files(&new_config, "analog-port");
    let mut guard = state.config.lock().map_err(|_| "Config lock error".to_string())?;
    *guard = new_config.clone();
    Ok(new_config)
}

fn presets_for_active_port(state: &State<'_, AppState>) -> Result<Vec<LaunchPresetInfo>, String> {
    let has_dittosr = {
        let guard = state.config.lock().map_err(|_| "Config lock error".to_string())?;
        guard
            .ports
            .iter()
            .find(|p| p.id == guard.active_port_id)
            .is_some_and(config::port_has_dittosr)
    };
    Ok(config::builtin_launch_presets_for_port(has_dittosr))
}

#[tauri::command]
fn get_presets(state: State<'_, AppState>) -> Result<Vec<LaunchPresetInfo>, String> {
    presets_for_active_port(&state)
}

#[tauri::command]
fn get_launch_presets_cmd(state: State<'_, AppState>) -> Result<Vec<LaunchPresetInfo>, String> {
    presets_for_active_port(&state)
}

#[tauri::command]
fn get_default_storage_dir_cmd() -> String {
    config::larp_local_dir().to_string_lossy().to_string()
}

#[tauri::command]
async fn run_diagnostics_cmd(state: State<'_, AppState>) -> Result<SystemDiagnostics, String> {
    let cfg = {
        let guard = state.config.lock().map_err(|_| "Config lock error".to_string())?;
        guard.clone()
    };
    Ok(diagnostics::run_diagnostics(&cfg).await)
}

#[tauri::command]
async fn scan_for_game_cmd(app: AppHandle, task_id: String) -> Result<ScanResult, String> {
    tauri::async_runtime::spawn_blocking(move || diagnostics::scan_drives_for_game(&app, &task_id))
        .await
        .map_err(|e| format!("Scan task failed: {e}"))
}

#[tauri::command]
async fn check_integrity_cmd(state: State<'_, AppState>) -> Result<IntegrityReport, String> {
    let cfg = {
        let guard = state.config.lock().map_err(|_| "Config lock error".to_string())?;
        guard.clone()
    };
    tauri::async_runtime::spawn_blocking(move || diagnostics::check_integrity(&cfg))
        .await
        .map_err(|e| format!("Integrity check task failed: {e}"))
}

#[tauri::command]
async fn list_mods_cmd(state: State<'_, AppState>) -> Result<Vec<ModEntry>, String> {
    let cfg = {
        let guard = state.config.lock().map_err(|_| "Config lock error".to_string())?;
        guard.clone()
    };
    tauri::async_runtime::spawn_blocking(move || {
        let dirs = mods::mod_search_dirs(&cfg);
        mods::list_mods_in_dirs(&dirs)
    })
    .await
    .map_err(|e| format!("List mods task failed: {e}"))
}

#[tauri::command]
fn get_mods_dir_cmd(state: State<'_, AppState>) -> Result<String, String> {
    let cfg = {
        let guard = state.config.lock().map_err(|_| "Config lock error".to_string())?;
        guard.clone()
    };
    let dir = mods::primary_install_mods_dir(&cfg);
    let _ = std::fs::create_dir_all(&dir);
    Ok(dir.to_string_lossy().to_string())
}

#[tauri::command]
fn toggle_mod_cmd(path: String) -> Result<ModEntry, String> {
    mods::toggle_mod_file(&path)
}

#[tauri::command]
fn delete_mod_cmd(path: String) -> Result<(), String> {
    mods::delete_mod_file(&path)
}

#[tauri::command]
async fn install_mod_cmd(
    app: AppHandle,
    state: State<'_, AppState>,
    source_path: String,
    task_id: String,
) -> Result<ModInstallResult, String> {
    let cfg = {
        let guard = state.config.lock().map_err(|_| "Config lock error".to_string())?;
        guard.clone()
    };
    tauri::async_runtime::spawn_blocking(move || {
        mods::install_mod_with_events(&app, &cfg, &source_path, &task_id)
    })
    .await
    .map_err(|e| format!("Mod install failed: {e}"))?
}

#[tauri::command]
fn upsert_port_cmd(
    state: State<'_, AppState>,
    mut port: PortProfile,
    set_active: bool,
) -> Result<LauncherConfig, String> {
    if port.id != "my-port" && port.id != "analog-port" {
        return Err("Only the two official ports (RAGE Workshop & LarpCity) are supported.".into());
    }
    if port.shader_replace_dir.trim().is_empty() && !port.exe_path.trim().is_empty() {
        port.shader_replace_dir = config::infer_shader_replace_dir(Path::new(port.exe_path.trim()));
    }
    let mut guard = state.config.lock().map_err(|_| "Config lock error".to_string())?;
    if let Some(existing) = guard.ports.iter_mut().find(|p| p.id == port.id) {
        *existing = port.clone();
    }
    if set_active {
        guard.active_port_id = port.id.clone();
    }
    config::normalize_ports(&mut guard);
    config::save_config(&guard)?;
    config::sync_port_config_files(&guard, &port.id);
    Ok(guard.clone())
}

#[tauri::command]
async fn get_ports_disk_status_cmd(state: State<'_, AppState>) -> Result<Vec<PortDiskStatus>, String> {
    let cfg = {
        let guard = state.config.lock().map_err(|_| "Config lock error".to_string())?;
        guard.clone()
    };
    tauri::async_runtime::spawn_blocking(move || {
        cfg.ports
            .iter()
            .map(|p| config::port_disk_status(&cfg, p))
            .collect()
    })
    .await
    .map_err(|e| format!("Port status task failed: {e}"))
}

#[tauri::command]
async fn install_or_update_port_cmd(
    app: AppHandle,
    state: State<'_, AppState>,
    port_id: String,
    task_id: String,
    target_tag: Option<String>,
    stop_running: Option<bool>,
) -> Result<LauncherConfig, String> {
    if port_id != "my-port" && port_id != "analog-port" {
        return Err("Unsupported port id".into());
    }
    let force_stop = stop_running.unwrap_or(false);
    if force_stop {
        let _ = runner::stop_game(Arc::clone(&state.game));
    }
    let cfg = {
        let guard = state.config.lock().map_err(|_| "Config lock error".to_string())?;
        guard.clone()
    };
    let port = cfg
        .ports
        .iter()
        .find(|p| p.id == port_id)
        .ok_or_else(|| "Port profile not found".to_string())?
        .clone();

    let disk = config::port_disk_status(&cfg, &port);
    let target_tag_clean = target_tag
        .map(|s| s.trim().to_string())
        .filter(|s| !s.is_empty());
    let include_prereleases = target_tag_clean.is_some()
        || port.channel.eq_ignore_ascii_case("release-candidate")
        || port.channel.eq_ignore_ascii_case("nightly");

    let check = github::check_github_updates(
        &port.github_repo,
        &port.channel,
        include_prereleases,
        &port.installed_version,
        port.pinned_version.as_deref(),
        disk.installed && disk.managed,
        env!("CARGO_PKG_VERSION"),
        &cfg.github_token,
    )
    .await;

    let latest_tag_for_pin = check.latest_release.as_ref().map(|r| r.tag_name.clone());

    let (rel, asset_mode, asset) = if let Some(ref wanted_tag) = target_tag_clean {
        let found = match check
            .releases
            .iter()
            .find(|r| github::is_same_release_tag(&r.tag_name, wanted_tag))
            .cloned()
        {
            Some(r) => r,
            None => github::fetch_release_by_tag(&port.github_repo, wanted_tag, &cfg.github_token)
                .await?,
        };
        let (mode, picked_asset) =
            github::pick_release_asset(&found.assets, disk.installed && disk.managed);
        let asset = picked_asset.ok_or_else(|| {
            format!(
                "No downloadable Windows .zip asset in release {} of {}.",
                found.tag_name, port.github_repo
            )
        })?;
        (found, mode, asset)
    } else {
        let rel = check.latest_release.ok_or_else(|| {
            format!(
                "No published release found on {} yet.",
                port.github_repo
            )
        })?;
        let asset = check.recommended_asset.ok_or_else(|| {
            format!(
                "No downloadable Windows .zip asset in release {} of {}.",
                rel.tag_name, port.github_repo
            )
        })?;
        (rel, check.recommended_asset_mode, asset)
    };

    let is_update = asset_mode == "update" && disk.installed && disk.managed;
    let install_dir = config::managed_port_dir(&cfg, &port_id);
    let downloads_dir = config::resolve_workshop_root(&cfg).join("downloads");

    let res = github::download_and_install_release(
        &app,
        &install_dir,
        &downloads_dir,
        &rel.tag_name,
        &asset.download_url,
        &asset.name,
        rel.sha256_asset_url.as_deref(),
        is_update,
        force_stop,
        &cfg.github_token,
        &task_id,
    )
    .await?;

    let updated_cfg = {
        let mut guard = state.config.lock().map_err(|_| "Config lock error".to_string())?;
        if let Some(p) = guard.ports.iter_mut().find(|p| p.id == port_id) {
            let installed_tag = rel.tag_name.clone();
            // Pin version if the user explicitly picked a tag older than the latest available release,
            // and clear the pin when updating to latest (or newer).
            if target_tag_clean.is_some()
                && latest_tag_for_pin
                    .as_deref()
                    .is_some_and(|lat| github::is_version_newer(&installed_tag, lat))
            {
                p.pinned_version = Some(installed_tag.clone());
            } else {
                p.pinned_version = None;
            }
            p.installed_version = installed_tag;
            p.install_dir = install_dir.to_string_lossy().to_string();
            if let Some(ref exe) = res.exe_path {
                p.exe_path = exe.clone();
                let sr = config::infer_shader_replace_dir(Path::new(exe));
                if !sr.is_empty() {
                    p.shader_replace_dir = sr;
                }
            }
        }
        config::normalize_ports(&mut guard);
        config::save_config(&guard)?;
        config::sync_port_config_files(&guard, &port_id);
        guard.clone()
    };

    Ok(updated_cfg)
}

#[tauri::command]
async fn uninstall_port_cmd(
    state: State<'_, AppState>,
    port_id: String,
    stop_running: Option<bool>,
) -> Result<LauncherConfig, String> {
    if port_id != "my-port" && port_id != "analog-port" {
        return Err("Unsupported port id".into());
    }
    let force_stop = stop_running.unwrap_or(false);
    let managed_dir = {
        let guard = state.config.lock().map_err(|_| "Config lock error".to_string())?;
        config::managed_port_dir(&guard, &port_id)
    };
    if force_stop {
        let _ = runner::stop_game(Arc::clone(&state.game));
    }
    // Safety guard: ONLY delete inside `<workshop_root>\ports\<slug>`
    let dir_for_task = managed_dir.clone();
    tauri::async_runtime::spawn_blocking(move || -> Result<(), String> {
        if !dir_for_task.is_dir() {
            return Ok(());
        }
        let running = github::find_running_processes_in_dir(&dir_for_task);
        if !running.is_empty() {
            if force_stop {
                github::stop_processes_in_dir(&dir_for_task);
            } else {
                return Err(github::format_port_running_error(&dir_for_task, &running));
            }
        }
        std::fs::remove_dir_all(&dir_for_task)
            .map_err(|e| format!("Failed to remove {}: {e}", dir_for_task.display()))
    })
    .await
    .map_err(|e| format!("Uninstall task failed: {e}"))??;

    let mut guard = state.config.lock().map_err(|_| "Config lock error".to_string())?;
    if let Some(p) = guard.ports.iter_mut().find(|p| p.id == port_id) {
        p.exe_path = String::new();
        p.install_dir = String::new();
        p.shader_replace_dir = String::new();
        p.installed_version = "not-installed".into();
        p.pinned_version = None;
    }
    config::save_config(&guard)?;
    Ok(guard.clone())
}

#[tauri::command]
async fn self_update_launcher_cmd(
    app: AppHandle,
    state: State<'_, AppState>,
    asset_url: String,
    asset_name: String,
    sha256_asset_url: Option<String>,
    task_id: String,
) -> Result<(), String> {
    let token = {
        let guard = state.config.lock().map_err(|_| "Config lock error".to_string())?;
        guard.github_token.clone()
    };
    github::self_update_launcher(
        &app,
        &asset_url,
        &asset_name,
        sha256_asset_url.as_deref(),
        &token,
        &task_id,
    )
    .await
}

#[tauri::command]
fn remove_port_cmd(state: State<'_, AppState>, port_id: String) -> Result<LauncherConfig, String> {
    let mut guard = state.config.lock().map_err(|_| "Config lock error".to_string())?;
    if guard.ports.iter().any(|p| p.id == port_id && p.is_builtin) {
        return Err("Built-in port profiles cannot be deleted (you can edit their paths).".into());
    }
    guard.ports.retain(|p| p.id != port_id);
    if guard.active_port_id == port_id {
        if let Some(first) = guard.ports.first() {
            guard.active_port_id = first.id.clone();
        }
    }
    config::save_config(&guard)?;
    Ok(guard.clone())
}

#[tauri::command]
async fn load_settings_xml_cmd(state: State<'_, AppState>) -> Result<SettingsXmlDoc, String> {
    let cfg = {
        let guard = state.config.lock().map_err(|_| "Config lock error".to_string())?;
        guard.clone()
    };
    tauri::async_runtime::spawn_blocking(move || {
        let path = configs::resolve_settings_xml_path(&cfg);
        configs::load_settings_xml(&path)
    })
    .await
    .map_err(|e| format!("Load XML failed: {e}"))?
}

#[tauri::command]
fn save_settings_xml_params_cmd(
    state: State<'_, AppState>,
    params: Vec<XmlParam>,
) -> Result<SettingsXmlDoc, String> {
    let cfg = {
        let guard = state.config.lock().map_err(|_| "Config lock error".to_string())?;
        guard.clone()
    };
    let path = configs::resolve_settings_xml_path(&cfg);
    configs::save_settings_xml_params(&path, &params, cfg.auto_backup)
}

#[tauri::command]
fn save_settings_xml_raw_cmd(
    state: State<'_, AppState>,
    raw_xml: String,
) -> Result<SettingsXmlDoc, String> {
    let cfg = {
        let guard = state.config.lock().map_err(|_| "Config lock error".to_string())?;
        guard.clone()
    };
    let path = configs::resolve_settings_xml_path(&cfg);
    configs::save_settings_xml_raw(&path, &raw_xml, cfg.auto_backup)
}

#[tauri::command]
fn restore_settings_xml_backup_cmd(state: State<'_, AppState>) -> Result<SettingsXmlDoc, String> {
    let cfg = {
        let guard = state.config.lock().map_err(|_| "Config lock error".to_string())?;
        guard.clone()
    };
    let path = configs::resolve_settings_xml_path(&cfg);
    configs::restore_settings_xml_backup(&path)
}

#[tauri::command]
fn apply_xml_graphics_profile_cmd(
    state: State<'_, AppState>,
    profile: String,
) -> Result<SettingsXmlDoc, String> {
    let cfg = {
        let guard = state.config.lock().map_err(|_| "Config lock error".to_string())?;
        guard.clone()
    };
    configs::apply_xml_graphics_profile(&cfg, &profile)
}

#[tauri::command]
fn restore_settings_xml_original_cmd(
    state: State<'_, AppState>,
) -> Result<SettingsXmlDoc, String> {
    let cfg = {
        let guard = state.config.lock().map_err(|_| "Config lock error".to_string())?;
        guard.clone()
    };
    configs::restore_settings_xml_original(&cfg)
}

#[tauri::command]
async fn load_settings_ini_cmd(state: State<'_, AppState>) -> Result<SettingsIniDoc, String> {
    let cfg = {
        let guard = state.config.lock().map_err(|_| "Config lock error".to_string())?;
        guard.clone()
    };
    tauri::async_runtime::spawn_blocking(move || {
        let path = configs::resolve_settings_ini_path(&cfg);
        configs::load_settings_ini(&path)
    })
    .await
    .map_err(|e| format!("Load INI failed: {e}"))?
}

#[tauri::command]
fn save_settings_ini_cmd(
    state: State<'_, AppState>,
    entries: Vec<IniEntry>,
) -> Result<SettingsIniDoc, String> {
    let cfg = {
        let guard = state.config.lock().map_err(|_| "Config lock error".to_string())?;
        guard.clone()
    };
    let path = configs::resolve_settings_ini_path(&cfg);
    configs::save_settings_ini(&path, &entries, cfg.auto_backup)
}

#[tauri::command]
async fn load_unified_graphics_cmd(
    state: State<'_, AppState>,
) -> Result<UnifiedGraphicsDoc, String> {
    let cfg = {
        let guard = state.config.lock().map_err(|_| "Config lock error".to_string())?;
        guard.clone()
    };
    tauri::async_runtime::spawn_blocking(move || configs::load_unified_graphics(&cfg))
        .await
        .map_err(|e| format!("Load unified graphics failed: {e}"))?
}

#[tauri::command]
fn save_unified_graphics_cmd(
    state: State<'_, AppState>,
    xml_params: Vec<XmlParam>,
    ini_entries: Vec<IniEntry>,
) -> Result<UnifiedGraphicsDoc, String> {
    let cfg = {
        let guard = state.config.lock().map_err(|_| "Config lock error".to_string())?;
        guard.clone()
    };
    configs::save_unified_graphics(&cfg, &xml_params, &ini_entries)
}

#[tauri::command]
fn apply_unified_graphics_profile_cmd(
    state: State<'_, AppState>,
    profile: String,
) -> Result<UnifiedGraphicsDoc, String> {
    let cfg = {
        let guard = state.config.lock().map_err(|_| "Config lock error".to_string())?;
        guard.clone()
    };
    configs::apply_unified_graphics_profile(&cfg, &profile)
}

#[tauri::command]
fn restore_unified_graphics_original_cmd(
    state: State<'_, AppState>,
) -> Result<UnifiedGraphicsDoc, String> {
    let cfg = {
        let guard = state.config.lock().map_err(|_| "Config lock error".to_string())?;
        guard.clone()
    };
    configs::restore_unified_graphics_original(&cfg)
}

#[tauri::command]
async fn get_saves_overview_cmd(state: State<'_, AppState>) -> Result<SavesOverview, String> {
    let cfg = {
        let guard = state.config.lock().map_err(|_| "Config lock error".to_string())?;
        guard.clone()
    };
    tauri::async_runtime::spawn_blocking(move || saves::get_saves_overview(&cfg))
        .await
        .map_err(|e| format!("Saves overview failed: {e}"))
}

#[tauri::command]
async fn install_prologue_save_cmd(
    app: AppHandle,
    state: State<'_, AppState>,
    task_id: String,
) -> Result<SavesOverview, String> {
    let cfg = {
        let guard = state.config.lock().map_err(|_| "Config lock error".to_string())?;
        guard.clone()
    };
    saves::install_prologue_save_with_events(&app, &cfg, &task_id).await
}

#[tauri::command]
async fn create_save_backup_cmd(
    app: AppHandle,
    state: State<'_, AppState>,
    label: Option<String>,
    task_id: String,
) -> Result<SavesOverview, String> {
    let cfg = {
        let guard = state.config.lock().map_err(|_| "Config lock error".to_string())?;
        guard.clone()
    };
    tauri::async_runtime::spawn_blocking(move || {
        saves::create_save_backup_with_events(&app, &cfg, label.as_deref(), &task_id)
    })
    .await
    .map_err(|e| format!("Backup failed: {e}"))?
}

#[tauri::command]
async fn restore_save_backup_cmd(
    app: AppHandle,
    state: State<'_, AppState>,
    source_path: String,
    is_import: bool,
    task_id: String,
) -> Result<SavesOverview, String> {
    let cfg = {
        let guard = state.config.lock().map_err(|_| "Config lock error".to_string())?;
        guard.clone()
    };
    let prefix = if is_import { "pre-import" } else { "pre-restore" };
    tauri::async_runtime::spawn_blocking(move || {
        saves::restore_save_with_events(&app, &cfg, &source_path, prefix, &task_id)
    })
    .await
    .map_err(|e| format!("Restore failed: {e}"))?
}

#[tauri::command]
async fn check_github_updates_cmd(
    state: State<'_, AppState>,
    repo: Option<String>,
    channel: Option<String>,
    include_prereleases: Option<bool>,
) -> Result<GithubCheckResponse, String> {
    let cfg = {
        let guard = state.config.lock().map_err(|_| "Config lock error".to_string())?;
        guard.clone()
    };
    let repo_clean = repo.filter(|s| !s.trim().is_empty());
    let matched_port = repo_clean
        .as_ref()
        .and_then(|r| {
            cfg.ports
                .iter()
                .find(|p| p.github_repo.eq_ignore_ascii_case(r.trim()))
        })
        .or_else(|| cfg.ports.iter().find(|p| p.id == cfg.active_port_id));

    let eff_repo = repo_clean
        .or_else(|| matched_port.map(|p| p.github_repo.clone()))
        .unwrap_or_else(|| "Mosno12/RAGE-WORKSHOP".into());
    let eff_channel = channel
        .filter(|s| !s.trim().is_empty())
        .or_else(|| matched_port.map(|p| p.channel.clone()))
        .unwrap_or_else(|| "main".into());
    let eff_include_pre = include_prereleases.unwrap_or_else(|| {
        eff_channel.eq_ignore_ascii_case("release-candidate")
            || eff_channel.eq_ignore_ascii_case("nightly")
    });
    let installed_ver = matched_port
        .map(|p| p.installed_version.clone())
        .unwrap_or_default();
    let pinned_ver = matched_port.and_then(|p| p.pinned_version.clone());
    let installed_on_disk = matched_port
        .map(|p| config::port_disk_status(&cfg, p).installed)
        .unwrap_or(false);

    Ok(github::check_github_updates(
        &eff_repo,
        &eff_channel,
        eff_include_pre,
        &installed_ver,
        pinned_ver.as_deref(),
        installed_on_disk,
        env!("CARGO_PKG_VERSION"),
        &cfg.github_token,
    )
    .await)
}

#[tauri::command]
async fn install_github_release_cmd(
    app: AppHandle,
    state: State<'_, AppState>,
    port_id: String,
    tag_name: String,
    asset_url: String,
    asset_name: String,
    sha256_asset_url: Option<String>,
    task_id: String,
    stop_running: Option<bool>,
) -> Result<GithubInstallResult, String> {
    let force_stop = stop_running.unwrap_or(false);
    if force_stop {
        let _ = runner::stop_game(Arc::clone(&state.game));
    }
    let (token, install_dir, downloads_dir, is_update) = {
        let guard = state.config.lock().map_err(|_| "Config lock error".to_string())?;
        let is_upd = asset_name.to_ascii_lowercase().contains("-update");
        (
            guard.github_token.clone(),
            config::managed_port_dir(&guard, &port_id),
            config::resolve_workshop_root(&guard).join("downloads"),
            is_upd,
        )
    };
    let res = github::download_and_install_release(
        &app,
        &install_dir,
        &downloads_dir,
        &tag_name,
        &asset_url,
        &asset_name,
        sha256_asset_url.as_deref(),
        is_update,
        force_stop,
        &token,
        &task_id,
    )
    .await?;

    if let Ok(mut guard) = state.config.lock() {
        if let Some(port) = guard.ports.iter_mut().find(|p| p.id == port_id) {
            port.installed_version = tag_name;
            port.pinned_version = None;
            port.install_dir = install_dir.to_string_lossy().to_string();
            if let Some(ref exe) = res.exe_path {
                port.exe_path = exe.clone();
                let sr = config::infer_shader_replace_dir(Path::new(exe));
                if !sr.is_empty() {
                    port.shader_replace_dir = sr;
                }
            }
        }
        config::normalize_ports(&mut guard);
        let _ = config::save_config(&guard);
        config::sync_port_config_files(&guard, &port_id);
    }

    Ok(res)
}

#[tauri::command]
async fn launch_game_cmd(
    app: AppHandle,
    state: State<'_, AppState>,
) -> Result<ProcessStatus, String> {
    let cfg = {
        let guard = state.config.lock().map_err(|_| "Config lock error".to_string())?;
        guard.clone()
    };
    let game = Arc::clone(&state.game);
    let bg = Arc::clone(&state.bg_finalize_active);
    let pending = Arc::clone(&state.pending_close_exit);
    tauri::async_runtime::spawn_blocking(move || {
        runner::launch_game_with_bg(app, game, &cfg, bg, pending)
    })
    .await
    .map_err(|e| format!("Launch task failed: {e}"))?
}

#[tauri::command]
async fn compile_all_shaders_cmd(
    app: AppHandle,
    state: State<'_, AppState>,
) -> Result<ProcessStatus, String> {
    let cfg = {
        let guard = state.config.lock().map_err(|_| "Config lock error".to_string())?;
        guard.clone()
    };
    let game = Arc::clone(&state.game);
    let bg = Arc::clone(&state.bg_finalize_active);
    let pending = Arc::clone(&state.pending_close_exit);
    tauri::async_runtime::spawn_blocking(move || {
        runner::launch_shader_compile_with_bg(app, game, &cfg, bg, pending)
    })
    .await
    .map_err(|e| format!("Compile task failed: {e}"))?
}

#[tauri::command]
fn cancel_shader_compile_cmd(state: State<'_, AppState>) -> Result<ProcessStatus, String> {
    runner::cancel_shader_compile(state.game.clone())
}

#[tauri::command]
fn stop_game_cmd(state: State<'_, AppState>) -> Result<(), String> {
    runner::stop_game(state.game.clone())
}

#[tauri::command]
fn get_process_status_cmd(state: State<'_, AppState>) -> Result<ProcessStatus, String> {
    let mut guard = state.game.lock().map_err(|_| "Game state lock error".to_string())?;
    Ok(guard.status())
}

#[tauri::command]
async fn get_cache_status_cmd(state: State<'_, AppState>) -> Result<CacheStatus, String> {
    let cfg = {
        let guard = state.config.lock().map_err(|_| "Config lock error".to_string())?;
        guard.clone()
    };
    tauri::async_runtime::spawn_blocking(move || runner::get_cache_status(&cfg))
        .await
        .map_err(|e| format!("Cache status failed: {e}"))
}

#[tauri::command]
async fn run_pack_cache_cmd(state: State<'_, AppState>) -> Result<String, String> {
    let (exe, extra_env) = {
        let guard = state.config.lock().map_err(|_| "Config lock error".to_string())?;
        let exe = guard
            .ports
            .iter()
            .find(|p| p.id == guard.active_port_id)
            .map(|p| p.exe_path.clone())
            .unwrap_or_default();
        (exe, config::storage_env_pairs(&guard))
    };
    tauri::async_runtime::spawn_blocking(move || {
        runner::run_larp_subcommand(Path::new(&exe), &["pack-cache"], &extra_env)
    })
    .await
    .map_err(|e| format!("pack-cache task failed: {e}"))?
}

#[tauri::command]
async fn run_zip_logs_cmd(state: State<'_, AppState>) -> Result<String, String> {
    let (exe, extra_env) = {
        let guard = state.config.lock().map_err(|_| "Config lock error".to_string())?;
        let exe = guard
            .ports
            .iter()
            .find(|p| p.id == guard.active_port_id)
            .map(|p| p.exe_path.clone())
            .unwrap_or_default();
        (exe, config::storage_env_pairs(&guard))
    };
    tauri::async_runtime::spawn_blocking(move || {
        runner::run_larp_subcommand(Path::new(&exe), &["zip-logs"], &extra_env)
    })
    .await
    .map_err(|e| format!("zip-logs task failed: {e}"))?
}

#[tauri::command]
async fn check_nv_profile_cmd(state: State<'_, AppState>) -> Result<NvProfileStatus, String> {
    let exe = {
        let guard = state.config.lock().map_err(|_| "Config lock error".to_string())?;
        guard
            .ports
            .iter()
            .find(|p| p.id == guard.active_port_id)
            .map(|p| p.exe_path.clone())
            .unwrap_or_default()
    };
    tauri::async_runtime::spawn_blocking(move || {
        let gpus = diagnostics::query_gpus();
        let primary = gpus.first();
        let is_nvidia = primary.is_some_and(|g| g.vendor_id == 0x10DE);
        let vram_mib = primary.map(|g| g.vram_mib).unwrap_or(0);
        runner::check_nv_profile_sync(&exe, is_nvidia, vram_mib)
    })
    .await
    .map_err(|e| format!("NV profile check failed: {e}"))
}

#[tauri::command]
fn apply_nv_profile_uac_cmd(
    state: State<'_, AppState>,
    target_mb: Option<u32>,
) -> Result<String, String> {
    let exe = {
        let guard = state.config.lock().map_err(|_| "Config lock error".to_string())?;
        guard
            .ports
            .iter()
            .find(|p| p.id == guard.active_port_id)
            .map(|p| p.exe_path.clone())
            .unwrap_or_default()
    };
    let mb = match target_mb {
        Some(v) => v,
        None => {
            let vram_mib = diagnostics::query_gpus()
                .first()
                .map(|g| g.vram_mib)
                .unwrap_or(0);
            runner::recommended_nv_heap_mb(vram_mib)
        }
    };
    runner::apply_nv_profile_uac(&exe, mb)
}

#[tauri::command]
fn list_recent_logs_cmd(state: State<'_, AppState>) -> Result<Vec<LogFileInfo>, String> {
    let cfg = {
        let guard = state.config.lock().map_err(|_| "Config lock error".to_string())?;
        guard.clone()
    };
    Ok(runner::list_recent_logs(&cfg))
}

#[tauri::command]
async fn get_vise_status_cmd(state: State<'_, AppState>) -> Result<ViseStatus, String> {
    let cfg = {
        let guard = state.config.lock().map_err(|_| "Config lock error".to_string())?;
        guard.clone()
    };
    Ok(vise::get_vise_status(&cfg).await)
}

#[tauri::command]
async fn install_vise_cmd(
    app: AppHandle,
    state: State<'_, AppState>,
    task_id: String,
) -> Result<ViseStatus, String> {
    let cfg = {
        let guard = state.config.lock().map_err(|_| "Config lock error".to_string())?;
        guard.clone()
    };
    vise::install_vise_with_events(&app, &cfg, &task_id).await
}

#[tauri::command]
fn uninstall_vise_cmd(state: State<'_, AppState>) -> Result<(), String> {
    let cfg = {
        let guard = state.config.lock().map_err(|_| "Config lock error".to_string())?;
        guard.clone()
    };
    vise::uninstall_vise(&cfg)
}

#[tauri::command]
async fn install_100_save_cmd(
    app: AppHandle,
    state: State<'_, AppState>,
    task_id: String,
) -> Result<SavesOverview, String> {
    let cfg = {
        let guard = state.config.lock().map_err(|_| "Config lock error".to_string())?;
        guard.clone()
    };
    saves::install_100_percent_save_with_events(&app, &cfg, &task_id).await
}

#[tauri::command]
fn read_log_tail_cmd(path: String, max_lines: Option<usize>) -> Result<String, String> {
    runner::read_log_tail(&path, max_lines.unwrap_or(200))
}

#[tauri::command]
async fn get_ru_dub_status_cmd(state: State<'_, AppState>) -> Result<RuDubStatus, String> {
    let cfg = {
        let guard = state.config.lock().map_err(|_| "Config lock error".to_string())?;
        guard.clone()
    };
    let control = Arc::clone(&state.ru_dub);
    tauri::async_runtime::spawn_blocking(move || ru_dub::get_ru_dub_status(&cfg, &control))
        .await
        .map_err(|e| format!("RU dub status failed: {e}"))
}

#[tauri::command]
async fn backup_ru_dub_game_files_cmd(
    app: AppHandle,
    state: State<'_, AppState>,
    task_id: String,
) -> Result<RuDubStatus, String> {
    let cfg = {
        let guard = state.config.lock().map_err(|_| "Config lock error".to_string())?;
        guard.clone()
    };
    let control = Arc::clone(&state.ru_dub);
    let game = Arc::clone(&state.game);
    tauri::async_runtime::spawn_blocking(move || {
        ru_dub::backup_game_files(Some(&app), control, game, &cfg, &task_id)
    })
    .await
    .map_err(|e| format!("RU dub backup task failed: {e}"))?
}

#[tauri::command]
async fn install_ru_dub_cmd(
    app: AppHandle,
    state: State<'_, AppState>,
    source_mode: String,
    local_path: Option<String>,
    auto_backup: bool,
    cleanup_temp: bool,
    task_id: String,
) -> Result<RuDubStatus, String> {
    let cfg = {
        let guard = state.config.lock().map_err(|_| "Config lock error".to_string())?;
        guard.clone()
    };
    let control = Arc::clone(&state.ru_dub);
    let game = Arc::clone(&state.game);
    ru_dub::install_ru_dub(
        Some(&app),
        control,
        game,
        &cfg,
        &source_mode,
        local_path.as_deref(),
        auto_backup,
        cleanup_temp,
        &task_id,
    )
    .await
}

#[tauri::command]
async fn uninstall_ru_dub_cmd(
    app: AppHandle,
    state: State<'_, AppState>,
    task_id: String,
) -> Result<RuDubStatus, String> {
    let cfg = {
        let guard = state.config.lock().map_err(|_| "Config lock error".to_string())?;
        guard.clone()
    };
    let control = Arc::clone(&state.ru_dub);
    let game = Arc::clone(&state.game);
    tauri::async_runtime::spawn_blocking(move || {
        ru_dub::uninstall_ru_dub(Some(&app), control, game, &cfg, &task_id)
    })
    .await
    .map_err(|e| format!("RU dub uninstall task failed: {e}"))?
}

#[tauri::command]
fn cancel_ru_dub_cmd(state: State<'_, AppState>) -> Result<(), String> {
    ru_dub::cancel_ru_dub(&state.ru_dub);
    Ok(())
}

#[tauri::command]
async fn delete_ru_dub_backup_cmd(state: State<'_, AppState>) -> Result<RuDubStatus, String> {
    let cfg = {
        let guard = state.config.lock().map_err(|_| "Config lock error".to_string())?;
        guard.clone()
    };
    let control = Arc::clone(&state.ru_dub);
    tauri::async_runtime::spawn_blocking(move || ru_dub::delete_ru_dub_backup(control, &cfg))
        .await
        .map_err(|e| format!("RU dub delete backup task failed: {e}"))?
}

#[tauri::command]
fn open_folder_cmd(path: String) -> Result<(), String> {
    let trimmed = path.trim();
    if trimmed.is_empty() {
        return Err("Путь не задан".into());
    }
    let p = Path::new(trimmed);
    let target = if p.exists() {
        p.to_path_buf()
    } else if p.extension().is_none() {
        let _ = std::fs::create_dir_all(p);
        p.to_path_buf()
    } else if let Some(parent) = p.parent() {
        parent.to_path_buf()
    } else {
        return Err(format!("Путь не найден: {trimmed}"));
    };
    #[cfg(windows)]
    {
        let mut cmd = std::process::Command::new("explorer.exe");
        if target.is_file() {
            cmd.arg(format!("/select,{}", target.display()));
        } else {
            cmd.arg(&target);
        }
        cmd.spawn()
            .map_err(|e| format!("Не удалось открыть проводник: {e}"))?;
        return Ok(());
    }
    #[allow(unreachable_code)]
    Ok(())
}

#[tauri::command]
async fn get_upscaler_stack_status_cmd(state: State<'_, AppState>) -> Result<UpscalerStackStatus, String> {
    let cfg = {
        let guard = state.config.lock().map_err(|_| "Config lock error".to_string())?;
        guard.clone()
    };
    tauri::async_runtime::spawn_blocking(move || optiscaler::get_upscaler_stack_status(&cfg))
        .await
        .map_err(|e| format!("Upscaler status failed: {e}"))
}

#[tauri::command]
async fn check_optiscaler_update_cmd(state: State<'_, AppState>) -> Result<UpscalerStackStatus, String> {
    let cfg = {
        let guard = state.config.lock().map_err(|_| "Config lock error".to_string())?;
        guard.clone()
    };
    Ok(optiscaler::check_optiscaler_update(&cfg).await)
}

#[tauri::command]
async fn install_optiscaler_cmd(
    app: AppHandle,
    state: State<'_, AppState>,
    local_source: Option<String>,
    mode: String,
    shortcut_key: String,
    task_id: String,
) -> Result<UpscalerStackStatus, String> {
    let cfg = {
        let guard = state.config.lock().map_err(|_| "Config lock error".to_string())?;
        guard.clone()
    };
    optiscaler::install_optiscaler(
        Some(&app),
        &cfg,
        local_source.as_deref(),
        &mode,
        &shortcut_key,
        &task_id,
    )
    .await
}

#[tauri::command]
async fn install_streamline_archives_cmd(
    state: State<'_, AppState>,
    paths: Vec<String>,
) -> Result<UpscalerStackStatus, String> {
    let cfg = {
        let guard = state.config.lock().map_err(|_| "Config lock error".to_string())?;
        guard.clone()
    };
    tauri::async_runtime::spawn_blocking(move || optiscaler::install_streamline_archives(&cfg, &paths))
        .await
        .map_err(|e| format!("Streamline install task failed: {e}"))?
}

#[tauri::command]
async fn configure_optiscaler_cmd(
    state: State<'_, AppState>,
    mode: String,
    shortcut_key: String,
) -> Result<UpscalerStackStatus, String> {
    let norm_key = optiscaler::normalize_shortcut_key(&shortcut_key);
    let cfg = {
        let mut guard = state.config.lock().map_err(|_| "Config lock error".to_string())?;
        guard.launch_options.optiscaler_shortcut_key = norm_key.clone();
        let _ = config::save_config(&guard);
        guard.clone()
    };
    tauri::async_runtime::spawn_blocking(move || optiscaler::configure_optiscaler(&cfg, &mode, &norm_key))
        .await
        .map_err(|e| format!("OptiScaler config task failed: {e}"))?
}

#[tauri::command]
async fn set_optiscaler_shortcut_cmd(
    state: State<'_, AppState>,
    shortcut_key: String,
    manual_input_polling: bool,
) -> Result<UpscalerStackStatus, String> {
    let norm_key = optiscaler::normalize_shortcut_key(&shortcut_key);
    let cfg = {
        let mut guard = state.config.lock().map_err(|_| "Config lock error".to_string())?;
        guard.launch_options.optiscaler_shortcut_key = norm_key.clone();
        guard.launch_options.optiscaler_manual_input_polling = manual_input_polling;
        let _ = config::save_config(&guard);
        guard.clone()
    };
    tauri::async_runtime::spawn_blocking(move || {
        optiscaler::set_optiscaler_shortcut(&cfg, &norm_key, manual_input_polling)
    })
    .await
    .map_err(|e| format!("OptiScaler shortcut task failed: {e}"))?
}

#[tauri::command]
async fn uninstall_optiscaler_cmd(state: State<'_, AppState>) -> Result<UpscalerStackStatus, String> {
    let cfg = {
        let guard = state.config.lock().map_err(|_| "Config lock error".to_string())?;
        guard.clone()
    };
    tauri::async_runtime::spawn_blocking(move || optiscaler::uninstall_optiscaler(&cfg))
        .await
        .map_err(|e| format!("OptiScaler uninstall task failed: {e}"))?
}

#[tauri::command]
async fn get_workshop_health_cmd(
    state: State<'_, AppState>,
    launcher_up_to_date: Option<bool>,
    latest_launcher_tag: Option<String>,
    port_up_to_date: Option<bool>,
    latest_port_tag: Option<String>,
    vise_up_to_date: Option<bool>,
) -> Result<WorkshopHealthSummary, String> {
    let cfg = {
        let guard = state.config.lock().map_err(|_| "Config lock error".to_string())?;
        guard.clone()
    };
    tauri::async_runtime::spawn_blocking(move || {
        diagnostics::build_and_persist_health_summary(
            &cfg,
            launcher_up_to_date,
            latest_launcher_tag,
            port_up_to_date,
            latest_port_tag,
            vise_up_to_date,
        )
    })
    .await
    .map_err(|e| format!("Health summary task failed: {e}"))
}

#[cfg_attr(mobile, tauri::mobile_entry_point)]
pub fn run() {
    github::cleanup_self_update_artifacts();
    let initial_cfg = config::load_config();
    let _ = diagnostics::build_and_persist_health_summary(&initial_cfg, None, None, None, None, None);
    tauri::Builder::default()
        .plugin(tauri_plugin_dialog::init())
        .plugin(tauri_plugin_opener::init())
        .on_window_event(|window, event| {
            if let tauri::WindowEvent::CloseRequested { api, .. } = event {
                let state = window.state::<AppState>();
                let game_running = state
                    .game
                    .lock()
                    .map(|mut g| g.status().running)
                    .unwrap_or(false);
                let bg_active = state.bg_finalize_active.load(Ordering::SeqCst);
                if game_running || bg_active {
                    api.prevent_close();
                    state.pending_close_exit.store(true, Ordering::SeqCst);
                    let _ = window.hide();
                    let still_running = state
                        .game
                        .lock()
                        .map(|mut g| g.status().running)
                        .unwrap_or(false);
                    let still_bg = state.bg_finalize_active.load(Ordering::SeqCst);
                    if !still_running && !still_bg {
                        window.app_handle().exit(0);
                    }
                }
            }
        })
        .setup(|app| {
            #[cfg(windows)]
            if let Some(win) = app.get_webview_window("main") {
                let _ = win.with_webview(|wv| unsafe {
                    if let Ok(core) = wv.controller().CoreWebView2() {
                        if let Ok(settings) = core.Settings() {
                            let _ = settings.SetAreDefaultContextMenusEnabled(false);
                            let _ = settings.SetIsZoomControlEnabled(false);
                            let _ = settings.SetIsStatusBarEnabled(false);
                            let _ = settings.SetAreDevToolsEnabled(cfg!(debug_assertions));
                        }
                    }
                });
            }
            Ok(())
        })
        .manage(AppState {
            config: Mutex::new(initial_cfg),
            game: Arc::new(Mutex::new(RunningGame::default())),
            ru_dub: Arc::new(ru_dub::RuDubControl::default()),
            bg_finalize_active: Arc::new(AtomicBool::new(false)),
            pending_close_exit: Arc::new(AtomicBool::new(false)),
        })
        .invoke_handler(tauri::generate_handler![
            get_config,
            save_config_cmd,
            get_presets,
            get_launch_presets_cmd,
            get_default_storage_dir_cmd,
            run_diagnostics_cmd,
            scan_for_game_cmd,
            check_integrity_cmd,
            list_mods_cmd,
            get_mods_dir_cmd,
            toggle_mod_cmd,
            delete_mod_cmd,
            install_mod_cmd,
            get_vise_status_cmd,
            install_vise_cmd,
            uninstall_vise_cmd,
            upsert_port_cmd,
            remove_port_cmd,
            get_ports_disk_status_cmd,
            install_or_update_port_cmd,
            uninstall_port_cmd,
            self_update_launcher_cmd,
            load_settings_xml_cmd,
            save_settings_xml_params_cmd,
            save_settings_xml_raw_cmd,
            restore_settings_xml_backup_cmd,
            apply_xml_graphics_profile_cmd,
            restore_settings_xml_original_cmd,
            load_settings_ini_cmd,
            save_settings_ini_cmd,
            load_unified_graphics_cmd,
            save_unified_graphics_cmd,
            apply_unified_graphics_profile_cmd,
            restore_unified_graphics_original_cmd,
            get_saves_overview_cmd,
            create_save_backup_cmd,
            restore_save_backup_cmd,
            install_100_save_cmd,
            install_prologue_save_cmd,
            check_github_updates_cmd,
            install_github_release_cmd,
            launch_game_cmd,
            compile_all_shaders_cmd,
            cancel_shader_compile_cmd,
            stop_game_cmd,
            get_process_status_cmd,
            get_cache_status_cmd,
            run_pack_cache_cmd,
            run_zip_logs_cmd,
            check_nv_profile_cmd,
            apply_nv_profile_uac_cmd,
            list_recent_logs_cmd,
            read_log_tail_cmd,
            get_ru_dub_status_cmd,
            backup_ru_dub_game_files_cmd,
            install_ru_dub_cmd,
            uninstall_ru_dub_cmd,
            cancel_ru_dub_cmd,
            delete_ru_dub_backup_cmd,
            open_folder_cmd,
            get_upscaler_stack_status_cmd,
            check_optiscaler_update_cmd,
            install_optiscaler_cmd,
            install_streamline_archives_cmd,
            configure_optiscaler_cmd,
            set_optiscaler_shortcut_cmd,
            uninstall_optiscaler_cmd,
            get_workshop_health_cmd,
        ])
        .run(tauri::generate_context!())
        .expect("error while running RAGE Workshop");
}
