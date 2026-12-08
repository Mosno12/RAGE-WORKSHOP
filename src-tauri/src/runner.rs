use std::collections::HashMap;
use std::fs::{self, File};
use std::io::{BufRead, BufReader, Write};
use std::path::{Path, PathBuf};
use std::process::{Child, Command, Stdio};
use std::sync::{Arc, Mutex};
use std::thread;

use chrono::{DateTime, Local, Utc};
use tauri::{AppHandle, Emitter};
use walkdir::WalkDir;

use crate::config::{
    app_data_dir, infer_shader_replace_dir, resolve_auto_stream_budget, resolve_larp_cache_dir,
    resolve_larp_title_data_dir, resolve_port_root_dir, resolve_workshop_root, storage_env_pairs,
    sync_port_config_files,
};
use crate::diagnostics::query_gpus;
use crate::models::{
    CacheStatus, LaunchOptions, LauncherConfig, LogFileInfo, NvProfileStatus, PortProfile,
    ProcessStatus, TaskProgressEvent,
};

#[derive(Default)]
pub struct RunningGame {
    pub child: Option<Child>,
    pub pid: Option<u32>,
    pub port_id: Option<String>,
    pub preset_id: Option<String>,
    pub log_file: Option<String>,
    pub started_at: Option<String>,
}

impl RunningGame {
    pub fn status(&mut self) -> ProcessStatus {
        if let Some(ref mut ch) = self.child {
            if let Ok(Some(_)) = ch.try_wait() {
                self.child = None;
                self.pid = None;
            }
        }
        ProcessStatus {
            running: self.pid.is_some(),
            pid: self.pid,
            port_id: self.port_id.clone(),
            preset_id: self.preset_id.clone(),
            log_file: self.log_file.clone(),
            started_at: self.started_at.clone(),
        }
    }
}

/// Builds the exact port CLI arguments and environment variables cleanly
/// matching Wave 9/10 stock & performance defaults and isolated per-port storage.
pub fn build_launch_spec(
    game_dir: &str,
    storage_envs: &[(&str, String)],
    port: &PortProfile,
    opts: &LaunchOptions,
    primary_vram_mib: u64,
) -> Result<(PathBuf, Vec<String>, HashMap<String, String>), String> {
    if port.exe_path.trim().is_empty() {
        return Err("Active port executable path is empty. Set larp.exe in Ports tab.".into());
    }
    let port_exe = PathBuf::from(port.exe_path.trim());
    if !port_exe.is_file() {
        return Err(format!("Port executable not found: {}", port_exe.display()));
    }
    if game_dir.trim().is_empty() {
        return Err("Game directory is empty. Select GTA 6 folder first.".into());
    }
    let game_exe = PathBuf::from(game_dir.trim()).join("game_scarlett_master.exe");
    if !game_exe.is_file() {
        return Err(format!(
            "game_scarlett_master.exe not found in {}",
            game_dir
        ));
    }

    let fg_enabled = !opts.frame_gen.is_empty() && opts.frame_gen != "off";
    let effective_budget = opts
        .stream_budget_mb
        .unwrap_or_else(|| resolve_auto_stream_budget(primary_vram_mib, fg_enabled, &opts.resolution));

    let mut args = vec![
        "run".to_string(),
        game_exe.to_string_lossy().to_string(),
        "--console".to_string(),
        opts.console.cli_value().to_string(),
    ];
    if effective_budget > 0 {
        args.push("--stream-budget".into());
        args.push(effective_budget.to_string());
    }
    args.push("--execute".into());
    for tok in port.extra_args.split_whitespace() {
        if !tok.is_empty() {
            args.push(tok.to_string());
        }
    }

    let mut env = HashMap::new();
    env.insert("LARP_CORES".into(), "fast".into());
    env.insert("LARP_BG_ECORES".into(), "1".into());
    env.insert("LARP_RESOLUTION".into(), opts.resolution.clone());
    env.insert("LARP_FRAME_RATE".into(), "60".into());
    env.insert("LARP_DISPLAY_MODE".into(), "borderless".into());
    env.insert("LARP_PRELOAD_THREADS".into(), "high".into());
    env.insert("LARP_TEXTURE_AT_CACHE".into(), "1".into());
    env.insert("LARP_COPY_MEMO".into(), "1".into());
    env.insert("LARP_HOSTMEM_LOG".into(), "1".into());
    env.insert("LARP_MESH_LS32".into(), "auto".into());
    env.insert("LARP_DESCRIPTOR_STRIPES".into(), "0".into());
    env.insert("LARP_SUBMIT_CORE_ALONE".into(), "0".into());
    env.insert("LARP_SUBRENDER_WORKERS".into(), opts.subrender_workers.to_string());
    env.insert("LARP_KEPT_MAX_MB".into(), opts.kept_max_mb.to_string());
    env.insert("LARP_TRICKLE_COMPUTE".into(), if opts.trickle_compute { "1" } else { "0" }.into());
    env.insert("LARP_TRICKLE_PAUSE_3D".into(), if opts.trickle_pause_3d { "1" } else { "0" }.into());
    env.insert("LARP_PIN_DRIVER_ECORES".into(), "1".into());
    env.insert("LARP_LOWPRIO_ECORES".into(), "1".into());
    env.insert("LARP_OPT_FAST_TABLE_BUILD".into(), "1".into());
    env.insert("LARP_OPT_FAST_MAKE_FROM".into(), "1".into());
    env.insert("LARP_OPT_LOCKFREE_VIEWS".into(), "1".into());
    env.insert("LARP_OPT_SPARSE_FAST_PENDING".into(), "1".into());
    env.insert("LARP_INLINE_COPY_MAX_KB".into(), "4096".into());
    env.insert("LARP_OPT_SKIP_EMPTY_LISTS".into(), "1".into());
    env.insert("LARP_OPT_SKIP_UNTOUCHED_LISTS".into(), "1".into());
    env.insert("LARP_OPT_STATE_DEDUP".into(), "1".into());
    env.insert("LARP_OPT_SHADOW_CACHE".into(), "1".into());
    env.insert("LARP_OPT_DRAW_FASTPATH".into(), "1".into());

    if !opts.frame_priority.is_empty() {
        env.insert("LARP_FRAME_PRIORITY".into(), opts.frame_priority.clone());
    }
    env.insert("LARP_TITLE_PROFILE".into(), opts.title_profile.clone());
    env.insert("LARP_VRS".into(), opts.vrs.clone());
    env.insert("LARP_UPSCALER".into(), opts.upscaler.clone());
    if opts.upscaler != "off" && !opts.upscaler_scale.is_empty() {
        env.insert("LARP_UPSCALER_SCALE".into(), opts.upscaler_scale.clone());
    }
    env.insert("LARP_FRAME_GENERATION".into(), opts.frame_gen.clone());
    if fg_enabled {
        env.insert("LARP_FRAME_GENERATOR".into(), opts.frame_generator.clone());
        env.insert("LARP_FG_BACKEND".into(), opts.fg_backend.clone());
    }
    env.insert("LARP_REFLEX".into(), opts.reflex.clone());
    env.insert("LARP_TEXTURE_DETAIL".into(), opts.texture_detail.clone());

    if opts.cpu_profile {
        env.insert("LARP_CPU_PROFILE".into(), "1".into());
    }
    if opts.controls == "mnk" {
        env.insert("LARP_CONTROLS".into(), "mnk".into());
        env.insert("LARP_PROMPTS".into(), "keys".into());
        env.insert("LARP_MOUSE_CAMERA".into(), "direct".into());
        env.insert("LARP_KEYBOARD_DRIVING".into(), "1".into());
        env.insert("LARP_VEHICLE_AUTO_CENTER".into(), "0".into());
    } else if opts.controls == "pad" {
        env.insert("LARP_CONTROLS".into(), "pad".into());
    }

    if let Some(exe_dir) = port_exe.parent() {
        let port_root = resolve_port_root_dir(port);
        let find_subdir = |name: &str| -> Option<PathBuf> {
            let beside = exe_dir.join(name);
            if beside.is_dir() {
                return Some(beside);
            }
            if let Some(ref root) = port_root {
                let in_root = root.join(name);
                if in_root.is_dir() {
                    return Some(in_root);
                }
                let in_bin = root.join("bin").join(name);
                if in_bin.is_dir() {
                    return Some(in_bin);
                }
            }
            None
        };
        if let Some(fsr) = find_subdir("fsr") {
            env.insert("LARP_FSR_PATH".into(), fsr.to_string_lossy().to_string());
        }
        if let Some(dlss) = find_subdir("dlss") {
            let s = dlss.to_string_lossy().to_string();
            env.insert("LARP_DLSS_PATH".into(), s.clone());
            env.insert("LARP_STREAMLINE_DIR".into(), s);
        }
        // Wire controls.ini if shipped beside exe or in port root (e.g. larpcity/larp)
        for cand in [
            Some(exe_dir.join("controls.ini")),
            port_root.as_ref().map(|r| r.join("controls.ini")),
        ]
        .into_iter()
        .flatten()
        {
            if cand.is_file() {
                env.insert("LARP_CONTROLS_INI".into(), cand.to_string_lossy().to_string());
                break;
            }
        }
    }
    let sr = if !port.shader_replace_dir.trim().is_empty() {
        port.shader_replace_dir.trim().to_string()
    } else {
        infer_shader_replace_dir(&port_exe)
    };
    if !sr.is_empty() && Path::new(&sr).is_dir() {
        env.insert("LARP_SHADER_REPLACE".into(), sr);
    }
    for (k, v) in storage_envs {
        env.insert((*k).to_string(), v.clone());
    }

    Ok((port_exe, args, env))
}

pub fn launch_game(
    app: AppHandle,
    state: Arc<Mutex<RunningGame>>,
    cfg: &LauncherConfig,
) -> Result<ProcessStatus, String> {
    {
        let mut guard = state.lock().map_err(|_| "State lock poisoned".to_string())?;
        if guard.status().running {
            return Err(format!(
                "GTA 6 is already running (PID {}).",
                guard.pid.unwrap_or(0)
            ));
        }
    }

    let port = cfg
        .ports
        .iter()
        .find(|p| p.id == cfg.active_port_id)
        .ok_or_else(|| "Active port profile not found".to_string())?;
    sync_port_config_files(cfg, &port.id);
    let storage_envs = storage_env_pairs(cfg);
    for (_, dir_str) in &storage_envs {
        let _ = fs::create_dir_all(dir_str);
    }

    let primary_vram = query_gpus().first().map(|g| g.vram_mib).unwrap_or(0);
    let (port_exe, args, env_map) = build_launch_spec(
        &cfg.game_dir,
        &storage_envs,
        port,
        &cfg.launch_options,
        primary_vram,
    )?;

    let logs_dir = if port.id == "analog-port" {
        crate::config::managed_port_dir(cfg, "analog-port").join("logs")
    } else {
        resolve_workshop_root(cfg).join("logs")
    };
    fs::create_dir_all(&logs_dir).map_err(|e| format!("Create logs dir: {e}"))?;
    let stamp = Local::now().format("%Y%m%d-%H%M%S");
    let log_path = logs_dir.join(format!(
        "rage-workshop-{}-{}.log",
        cfg.launch_options.preset_id.to_ascii_lowercase(),
        stamp
    ));
    let log_file = Arc::new(Mutex::new(
        File::create(&log_path).map_err(|e| format!("Create log file: {e}"))?,
    ));

    let mut cmd = Command::new(&port_exe);
    if let Some(dir) = port_exe.parent() {
        cmd.current_dir(dir);
    }
    cmd.args(&args)
        .envs(&env_map)
        .stdout(Stdio::piped())
        .stderr(Stdio::piped());

    #[cfg(windows)]
    {
        use std::os::windows::process::CommandExt;
        const CREATE_NO_WINDOW: u32 = 0x0800_0000;
        cmd.creation_flags(CREATE_NO_WINDOW);
    }

    let mut child = cmd.spawn().map_err(|e| format!("Failed to start {}: {e}", port_exe.display()))?;
    let pid = child.id();
    let stdout = child.stdout.take();
    let stderr = child.stderr.take();

    let started_at = Utc::now().to_rfc3339();
    let status = ProcessStatus {
        running: true,
        pid: Some(pid),
        port_id: Some(port.id.clone()),
        preset_id: Some(cfg.launch_options.preset_id.clone()),
        log_file: Some(log_path.to_string_lossy().to_string()),
        started_at: Some(started_at.clone()),
    };

    {
        let mut guard = state.lock().map_err(|_| "State lock poisoned".to_string())?;
        guard.child = Some(child);
        guard.pid = Some(pid);
        guard.port_id = Some(port.id.clone());
        guard.preset_id = Some(cfg.launch_options.preset_id.clone());
        guard.log_file = Some(log_path.to_string_lossy().to_string());
        guard.started_at = Some(started_at);
    }

    // Stream stdout & stderr to log file and UI live log panel
    if let Some(out) = stdout {
        let app_c = app.clone();
        let lf = log_file.clone();
        thread::spawn(move || {
            let reader = BufReader::new(out);
            for line in reader.lines().map_while(Result::ok) {
                if let Ok(mut f) = lf.lock() {
                    let _ = writeln!(f, "{line}");
                }
                let _ = app_c.emit("game-log", line);
            }
        });
    }
    if let Some(err) = stderr {
        let app_c = app.clone();
        let lf = log_file.clone();
        thread::spawn(move || {
            let reader = BufReader::new(err);
            for line in reader.lines().map_while(Result::ok) {
                if let Ok(mut f) = lf.lock() {
                    let _ = writeln!(f, "{line}");
                }
                let _ = app_c.emit("game-log", line);
            }
        });
    }

    // Watch child exit and automatically pack compiled shaders/pipelines on first launch
    // (or whenever significant new loose shaders accumulated) — never packing an empty cache.
    let pre_cache = get_cache_status(cfg);
    let is_first_compile =
        pre_cache.shaders_pak_bytes < 64 || cfg.launch_options.preset_id == "FirstLaunchCompile";
    if is_first_compile {
        let _ = app.emit(
            "game-log",
            "[RAGE Workshop] First-launch shader compilation active: shaders & pipelines will compile on this run and auto-pack into shaders.pak / blobs.pak on exit.".to_string(),
        );
    }
    let auto_pack_enabled = is_first_compile || cfg.launch_options.auto_pack_after_compile;
    let exe_for_pack = port_exe.clone();
    let pack_env = storage_env_pairs(cfg);
    let cfg_after = cfg.clone();
    let state_w = state.clone();
    let app_w = app.clone();
    thread::spawn(move || {
        loop {
            thread::sleep(std::time::Duration::from_millis(600));
            let exited = {
                let Ok(mut guard) = state_w.lock() else {
                    break;
                };
                if guard.pid != Some(pid) {
                    break;
                }
                match guard.child.as_mut().and_then(|c| c.try_wait().ok().flatten()) {
                    Some(code) => {
                        guard.child = None;
                        guard.pid = None;
                        Some(code.code().unwrap_or(-1))
                    }
                    None => None,
                }
            };
            if let Some(code) = exited {
                let _ = app_w.emit("game-exited", serde_json::json!({ "pid": pid, "code": code }));
                if auto_pack_enabled {
                    let post_cache = get_cache_status(&cfg_after);
                    let has_loose = post_cache.loose_shader_files > 0 || post_cache.loose_blob_files > 0;
                    let enough_for_incremental =
                        post_cache.loose_shader_files >= 50 || post_cache.loose_blob_files >= 50;
                    if (is_first_compile && has_loose) || (!is_first_compile && enough_for_incremental) {
                        let _ = app_w.emit(
                            "game-log",
                            format!(
                                "[RAGE Workshop] Auto-packing compiled cache ({} shaders, {} blobs)...",
                                post_cache.loose_shader_files, post_cache.loose_blob_files
                            ),
                        );
                        let _ = app_w.emit(
                            "task-progress",
                            TaskProgressEvent {
                                task_id: "pack-auto".into(),
                                phase: "packing".into(),
                                percent: 25.0,
                                message: "Packing compiled shaders & pipelines into shaders.pak / blobs.pak...".into(),
                                speed_mb_s: None,
                                done: false,
                                error: None,
                            },
                        );
                        match run_larp_subcommand(&exe_for_pack, &["pack-cache"], &pack_env) {
                            Ok(out) => {
                                for line in out.lines() {
                                    let _ = app_w.emit("game-log", line.to_string());
                                }
                                let _ = app_w.emit(
                                    "task-progress",
                                    TaskProgressEvent {
                                        task_id: "pack-auto".into(),
                                        phase: "done".into(),
                                        percent: 100.0,
                                        message: "Shader cache packed".into(),
                                        speed_mb_s: None,
                                        done: true,
                                        error: None,
                                    },
                                );
                                let _ = app_w.emit(
                                    "cache-packed",
                                    serde_json::json!({ "ok": true, "message": "Shader & pipeline cache packed into shaders.pak / blobs.pak" }),
                                );
                            }
                            Err(err) => {
                                let _ = app_w.emit(
                                    "task-progress",
                                    TaskProgressEvent {
                                        task_id: "pack-auto".into(),
                                        phase: "error".into(),
                                        percent: 100.0,
                                        message: err.clone(),
                                        speed_mb_s: None,
                                        done: true,
                                        error: Some(err.clone()),
                                    },
                                );
                                let _ = app_w.emit(
                                    "cache-packed",
                                    serde_json::json!({ "ok": false, "message": err }),
                                );
                            }
                        }
                    }
                }
                break;
            }
        }
    });

    Ok(status)
}

pub fn stop_game(state: Arc<Mutex<RunningGame>>) -> Result<(), String> {
    let mut guard = state.lock().map_err(|_| "State lock poisoned".to_string())?;
    let Some(pid) = guard.pid else {
        return Ok(());
    };
    if let Some(ref mut ch) = guard.child {
        let _ = ch.kill();
        let _ = ch.wait();
    }
    #[cfg(windows)]
    {
        use std::os::windows::process::CommandExt;
        const CREATE_NO_WINDOW: u32 = 0x0800_0000;
        let _ = Command::new("taskkill")
            .args(["/PID", &pid.to_string(), "/T", "/F"])
            .creation_flags(CREATE_NO_WINDOW)
            .output();
    }
    guard.child = None;
    guard.pid = None;
    Ok(())
}

pub fn run_larp_subcommand(
    exe_path: &Path,
    args: &[&str],
    extra_env: &[(&str, String)],
) -> Result<String, String> {
    if !exe_path.is_file() {
        return Err(format!("Port executable not found: {}", exe_path.display()));
    }
    let mut cmd = Command::new(exe_path);
    if let Some(dir) = exe_path.parent() {
        cmd.current_dir(dir);
    }
    cmd.args(args);
    for (k, v) in extra_env {
        cmd.env(k, v);
    }
    #[cfg(windows)]
    {
        use std::os::windows::process::CommandExt;
        const CREATE_NO_WINDOW: u32 = 0x0800_0000;
        cmd.creation_flags(CREATE_NO_WINDOW);
    }
    let out = cmd
        .output()
        .map_err(|e| format!("Failed to run {:?}: {e}", args))?;
    let stdout = String::from_utf8_lossy(&out.stdout);
    let stderr = String::from_utf8_lossy(&out.stderr);
    let combined = format!("{stdout}{stderr}").trim().to_string();
    if out.status.success() {
        Ok(combined)
    } else {
        Err(if combined.is_empty() {
            format!("Command exited with {}", out.status)
        } else {
            combined
        })
    }
}

pub fn check_nv_profile_sync(exe_path: &str, is_nvidia: bool) -> NvProfileStatus {
    if !is_nvidia {
        return NvProfileStatus {
            available: false,
            is_nvidia: false,
            ok: true,
            raw_output: "Non-NVIDIA GPU — NVIDIA shader heap profile not required".into(),
        };
    }
    let path = Path::new(exe_path);
    if !path.is_file() {
        return NvProfileStatus {
            available: false,
            is_nvidia: true,
            ok: false,
            raw_output: "Port executable not found".into(),
        };
    }
    match run_larp_subcommand(path, &["nv-profile"], &[]) {
        Ok(out) => {
            let lower = out.to_ascii_lowercase();
            let ok = lower.contains("2048") || lower.contains("1024") || lower.contains("already") || lower.contains("active");
            NvProfileStatus {
                available: true,
                is_nvidia: true,
                ok,
                raw_output: out,
            }
        }
        Err(e) => NvProfileStatus {
            available: true,
            is_nvidia: true,
            ok: false,
            raw_output: e,
        },
    }
}

#[cfg(windows)]
pub fn apply_nv_profile_uac(exe_path: &str) -> Result<String, String> {
    use windows::core::PCWSTR;
    use windows::Win32::UI::Shell::ShellExecuteW;
    use windows::Win32::UI::WindowsAndMessaging::SW_SHOWNORMAL;

    let path = Path::new(exe_path);
    if !path.is_file() {
        return Err(format!("Port executable not found: {exe_path}"));
    }
    let verb: Vec<u16> = "runas\0".encode_utf16().collect();
    let file: Vec<u16> = format!("{exe_path}\0").encode_utf16().collect();
    let params: Vec<u16> = "nv-profile --mb 2048\0".encode_utf16().collect();
    let dir: Vec<u16> = path
        .parent()
        .map(|d| format!("{}\0", d.display()))
        .unwrap_or_else(|| ".\0".into())
        .encode_utf16()
        .collect();

    let h = unsafe {
        ShellExecuteW(
            None,
            PCWSTR(verb.as_ptr()),
            PCWSTR(file.as_ptr()),
            PCWSTR(params.as_ptr()),
            PCWSTR(dir.as_ptr()),
            SW_SHOWNORMAL,
        )
    };
    if (h.0 as isize) <= 32 {
        Err("UAC elevation was cancelled or failed.".into())
    } else {
        Ok("Elevated NVIDIA 2048 MiB shader heap setup launched.".into())
    }
}

#[cfg(not(windows))]
pub fn apply_nv_profile_uac(_exe_path: &str) -> Result<String, String> {
    Err("NVIDIA driver profile setup is Windows-only.".into())
}

pub fn get_cache_status(cfg: &LauncherConfig) -> CacheStatus {
    let cache_dir = resolve_larp_cache_dir(cfg);
    let shaders_dir = cache_dir.join("shaders");
    let pipelines_dir = cache_dir.join("pipelines");

    let shaders_pak_bytes = fs::metadata(shaders_dir.join("shaders.pak"))
        .map(|m| m.len())
        .unwrap_or(0);

    let mut blobs_pak_bytes = 0u64;
    let mut loose_shader_files = 0u64;
    let mut loose_blob_files = 0u64;
    let mut total_cache_bytes = 0u64;

    if shaders_dir.is_dir() {
        for entry in WalkDir::new(&shaders_dir).into_iter().flatten() {
            if entry.file_type().is_file() {
                let sz = entry.metadata().map(|m| m.len()).unwrap_or(0);
                total_cache_bytes += sz;
                if !entry
                    .file_name()
                    .to_string_lossy()
                    .eq_ignore_ascii_case("shaders.pak")
                {
                    loose_shader_files += 1;
                }
            }
        }
    }

    if pipelines_dir.is_dir() {
        for entry in WalkDir::new(&pipelines_dir).into_iter().flatten() {
            if entry.file_type().is_file() {
                let sz = entry.metadata().map(|m| m.len()).unwrap_or(0);
                total_cache_bytes += sz;
                let fname = entry.file_name().to_string_lossy();
                if fname.eq_ignore_ascii_case("blobs.pak") {
                    blobs_pak_bytes += sz;
                } else if !fname.ends_with(".bin") && !fname.ends_with(".txt") {
                    loose_blob_files += 1;
                }
            }
        }
    }

    CacheStatus {
        cache_dir: cache_dir.to_string_lossy().to_string(),
        shaders_pak_bytes,
        blobs_pak_bytes,
        loose_shader_files,
        loose_blob_files,
        total_cache_bytes,
    }
}

pub fn list_recent_logs(cfg: &LauncherConfig) -> Vec<LogFileInfo> {
    let primary_logs = resolve_workshop_root(cfg).join("logs");
    let default_logs = app_data_dir().join("logs");
    let mut dirs = vec![primary_logs.clone()];
    if default_logs != primary_logs {
        dirs.push(default_logs);
    }
    if let Some(port) = cfg.ports.iter().find(|p| p.id == cfg.active_port_id) {
        if let Some(exe_dir) = Path::new(port.exe_path.trim()).parent() {
            dirs.push(exe_dir.join("logs"));
            if let Some(p1) = exe_dir.parent() {
                if let Some(root) = p1.parent() {
                    dirs.push(root.join("logs"));
                }
            }
        }
    }

    let mut files = Vec::new();
    for dir in dirs {
        if let Ok(rd) = fs::read_dir(&dir) {
            for entry in rd.flatten() {
                let path = entry.path();
                if path.is_file()
                    && path
                        .extension()
                        .and_then(|s| s.to_str())
                        .is_some_and(|e| e.eq_ignore_ascii_case("log"))
                {
                    let meta = fs::metadata(&path).ok();
                    let size_bytes = meta.as_ref().map(|m| m.len()).unwrap_or(0);
                    let modified_at = meta
                        .and_then(|m| m.modified().ok())
                        .map(|t| DateTime::<Utc>::from(t).to_rfc3339())
                        .unwrap_or_default();
                    files.push(LogFileInfo {
                        name: entry.file_name().to_string_lossy().to_string(),
                        path: path.to_string_lossy().to_string(),
                        size_bytes,
                        modified_at,
                    });
                }
            }
        }
    }

    // Also include crashes.log from title data dir if present
    let (_, title_dir) = resolve_larp_title_data_dir(cfg, "");
    let crashes = title_dir.join("crashes.log");
    if crashes.is_file() {
        let meta = fs::metadata(&crashes).ok();
        files.push(LogFileInfo {
            name: "crashes.log".into(),
            path: crashes.to_string_lossy().to_string(),
            size_bytes: meta.as_ref().map(|m| m.len()).unwrap_or(0),
            modified_at: meta
                .and_then(|m| m.modified().ok())
                .map(|t| DateTime::<Utc>::from(t).to_rfc3339())
                .unwrap_or_default(),
        });
    }

    files.sort_by(|a, b| b.modified_at.cmp(&a.modified_at));
    files.truncate(30);
    files
}

pub fn read_log_tail(path_str: &str, max_lines: usize) -> Result<String, String> {
    let path = Path::new(path_str);
    if !path.is_file() {
        return Err(format!("Log file not found: {path_str}"));
    }
    let bytes = fs::read(path).map_err(|e| format!("Read log: {e}"))?;
    let text = if bytes.len() >= 2 && (bytes[..2] == [0xFF, 0xFE] || bytes[..2] == [0xFE, 0xFF]) {
        let u16s: Vec<u16> = bytes[2..]
            .chunks_exact(2)
            .map(|c| {
                if bytes[0] == 0xFF {
                    u16::from_le_bytes([c[0], c[1]])
                } else {
                    u16::from_be_bytes([c[0], c[1]])
                }
            })
            .collect();
        String::from_utf16_lossy(&u16s)
    } else {
        String::from_utf8_lossy(&bytes).into_owned()
    };
    let lines: Vec<&str> = text.lines().collect();
    let start = lines.len().saturating_sub(max_lines);
    Ok(lines[start..].join("\n"))
}

#[cfg(test)]
mod tests {
    use super::*;
    use crate::config::builtin_presets;

    #[test]
    fn launch_spec_stock_series_x_and_8gb_vram() {
        let dir = tempfile::tempdir().unwrap();
        let game_dir = dir.path().join("game");
        let port_dir = dir.path().join("port");
        fs::create_dir_all(&game_dir).unwrap();
        fs::create_dir_all(&port_dir).unwrap();
        fs::write(game_dir.join("game_scarlett_master.exe"), b"MZ").unwrap();
        let larp_exe = port_dir.join("larp.exe");
        fs::write(&larp_exe, b"MZ").unwrap();

        let port = PortProfile {
            id: "my-port".into(),
            name: "RAGE Workshop".into(),
            subtitle: "".into(),
            kind: "primary".into(),
            api: "DX12".into(),
            exe_path: larp_exe.to_string_lossy().to_string(),
            install_dir: "".into(),
            shader_replace_dir: "".into(),
            mods_dir: "".into(),
            data_dir: "".into(),
            github_repo: "Mosno12/RAGE-WORKSHOP".into(),
            channel: "main".into(),
            installed_version: "1.0.0".into(),
            extra_args: "".into(),
            is_builtin: true,
        };
        let mut opts = builtin_presets().remove(0).options;
        opts.console = crate::models::ConsoleModel::SeriesX;

        let (_, args, env) =
            build_launch_spec(&game_dir.to_string_lossy(), &[], &port, &opts, 7895).unwrap();
        assert!(args.contains(&"series-x".to_string()));
        assert!(args.contains(&"--stream-budget".to_string()));
        assert!(args.contains(&"3648".to_string()));
        assert_eq!(env.get("LARP_UPSCALER").map(String::as_str), Some("off"));
        assert_eq!(env.get("LARP_VRS").map(String::as_str), Some("off"));
        assert_eq!(env.get("LARP_TEXTURE_DETAIL").map(String::as_str), Some("full"));
        assert_eq!(env.get("LARP_FRAME_PRIORITY").map(String::as_str), Some("highest"));
        assert!(!env.contains_key("LARP_DATA_DIR"));
        assert!(!env.contains_key("LARP_CACHE_DIR"));
    }

    #[test]
    fn launch_spec_sets_custom_storage_env() {
        let dir = tempfile::tempdir().unwrap();
        let game_dir = dir.path().join("game");
        let port_dir = dir.path().join("port");
        let custom_storage = dir.path().join("custom-storage");
        fs::create_dir_all(&game_dir).unwrap();
        fs::create_dir_all(&port_dir).unwrap();
        fs::write(game_dir.join("game_scarlett_master.exe"), b"MZ").unwrap();
        let larp_exe = port_dir.join("larp.exe");
        fs::write(&larp_exe, b"MZ").unwrap();

        let port = PortProfile {
            id: "my-port".into(),
            name: "RAGE Workshop".into(),
            subtitle: "".into(),
            kind: "primary".into(),
            api: "DX12".into(),
            exe_path: larp_exe.to_string_lossy().to_string(),
            install_dir: "".into(),
            shader_replace_dir: "".into(),
            mods_dir: "".into(),
            data_dir: "".into(),
            github_repo: "Mosno12/RAGE-WORKSHOP".into(),
            channel: "main".into(),
            installed_version: "1.0.0".into(),
            extra_args: "".into(),
            is_builtin: true,
        };
        let opts = builtin_presets().remove(0).options;
        let envs = vec![
            (
                "LARP_DATA_DIR",
                custom_storage.join("data").to_string_lossy().to_string(),
            ),
            (
                "LARP_CACHE_DIR",
                custom_storage.join("cache").to_string_lossy().to_string(),
            ),
        ];

        let (_, _, env) = build_launch_spec(
            &game_dir.to_string_lossy(),
            &envs,
            &port,
            &opts,
            7895,
        )
        .unwrap();
        assert_eq!(
            env.get("LARP_DATA_DIR").map(String::as_str),
            Some(custom_storage.join("data").to_string_lossy().as_ref())
        );
        assert_eq!(
            env.get("LARP_CACHE_DIR").map(String::as_str),
            Some(custom_storage.join("cache").to_string_lossy().as_ref())
        );
    }
}
