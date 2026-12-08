use std::collections::HashMap;
use std::fs::{self, File, OpenOptions};
use std::io::{Read, Seek, SeekFrom, Write};
use std::path::{Path, PathBuf};
use std::process::{Child, Command, Stdio};
use std::sync::atomic::{AtomicBool, Ordering};
use std::sync::{Arc, Mutex};
use std::thread;
use std::time::Duration;

use chrono::{DateTime, Local, Utc};
use tauri::{AppHandle, Emitter};
use walkdir::WalkDir;

use crate::config::{
    app_data_dir, infer_shader_replace_dir, resolve_effective_stream_budget,
    resolve_fast_shader_replace_dir, resolve_larp_cache_dir, resolve_larp_title_data_dir,
    resolve_port_root_dir, resolve_workshop_root, storage_env_pairs, sync_port_config_files,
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
    let effective_budget = resolve_effective_stream_budget(opts, primary_vram_mib);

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
    let effective_vrs = if opts.vrs == "uniform" {
        "1x2"
    } else {
        opts.vrs.as_str()
    };
    env.insert("LARP_VRS".into(), effective_vrs.into());

    // Safeguard: Frame Generation in `larp` requires an active upscaler hook;
    // when FG is enabled with upscaler == "off", auto-engage DLSS Native (DLAA)
    // so FG never silently generates 0 frames.
    let (effective_upscaler, effective_upscaler_scale) =
        if fg_enabled && (opts.upscaler.is_empty() || opts.upscaler == "off") {
            ("dlss", "native")
        } else {
            let up = if opts.upscaler == "xess" {
                "dlss"
            } else {
                opts.upscaler.as_str()
            };
            let scale = if opts.upscaler_scale == "ultra-performance" {
                "ultra performance"
            } else {
                opts.upscaler_scale.as_str()
            };
            (up, scale)
        };
    env.insert("LARP_UPSCALER".into(), effective_upscaler.into());
    if effective_upscaler != "off" && !effective_upscaler_scale.is_empty() {
        env.insert("LARP_UPSCALER_SCALE".into(), effective_upscaler_scale.into());
    }
    env.insert("LARP_FRAME_GENERATION".into(), opts.frame_gen.clone());
    if fg_enabled {
        env.insert("LARP_FRAME_GENERATOR".into(), opts.frame_generator.clone());
        // Emit LARP_FG_BACKEND ONLY when using DLSS FG — never for fsr / mvfg / ditto
        // (Streamline hijacks present and bypasses non-DLSS generators!).
        if opts.frame_generator == "dlss" && !opts.fg_backend.is_empty() {
            let backend = if opts.fg_backend == "native" {
                "ngx"
            } else {
                opts.fg_backend.as_str()
            };
            env.insert("LARP_FG_BACKEND".into(), backend.into());
        }
    }
    env.insert("LARP_REFLEX".into(), opts.reflex.clone());
    env.insert("LARP_TEXTURE_DETAIL".into(), opts.texture_detail.clone());

    if !opts.dlss_preset.is_empty() && !opts.dlss_preset.eq_ignore_ascii_case("auto") {
        env.insert("LARP_DLSS_PRESET".into(), opts.dlss_preset.clone());
    }
    if !opts.lod_scale.is_empty() && !opts.lod_scale.eq_ignore_ascii_case("default") {
        env.insert("LARP_LOD_SCALE".into(), opts.lod_scale.clone());
    }
    if !opts.dsp_reverb {
        env.insert("LARP_DSP_REVERB".into(), "0".into());
    }
    if opts.no_tearing {
        env.insert("LARP_NO_TEARING".into(), "1".into());
    }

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
        if let Some(dittosr) = find_subdir("dittosr") {
            env.insert(
                "LARP_DITTOSR_PATH".into(),
                dittosr.to_string_lossy().to_string(),
            );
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
    let base_sr = if !port.shader_replace_dir.trim().is_empty() {
        port.shader_replace_dir.trim().to_string()
    } else {
        infer_shader_replace_dir(&port_exe)
    };
    let sr = if opts.fast_replace_shaders {
        if let Some(fast_dir) = resolve_fast_shader_replace_dir(&base_sr, &port_exe) {
            fast_dir.to_string_lossy().to_string()
        } else {
            base_sr
        }
    } else {
        base_sr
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
    // Truncate/create fresh log file, then open in shared append mode so both
    // child stdout/stderr write directly to disk with zero anonymous pipes
    // (closing the launcher mid-game can never trigger `os error 232` or lose logs).
    File::create(&log_path).map_err(|e| format!("Create log file: {e}"))?;
    let mut log_out_opts = OpenOptions::new();
    log_out_opts.create(true).append(true);
    #[cfg(windows)]
    {
        use std::os::windows::fs::OpenOptionsExt;
        // FILE_SHARE_READ | FILE_SHARE_WRITE | FILE_SHARE_DELETE
        log_out_opts.share_mode(0x7);
    }
    let mut log_out = log_out_opts
        .open(&log_path)
        .map_err(|e| format!("Open shared log file: {e}"))?;

    let pre_cache = get_cache_status(cfg);
    let is_first_compile =
        pre_cache.shaders_pak_bytes < 64 || cfg.launch_options.preset_id == "FirstLaunchCompile";

    let mut cmd = Command::new(&port_exe);
    if let Some(dir) = port_exe.parent() {
        let disabled_vise = crate::vise::sanitize_vise_conflicts(dir);
        if !disabled_vise.is_empty() {
            let notice = format!(
                "[RAGE Workshop] Auto-disabled conflicting/background VISE entries: {}",
                disabled_vise.join(", ")
            );
            let _ = writeln!(log_out, "{notice}");
        }
        cmd.current_dir(dir);
    }
    if is_first_compile {
        let _ = writeln!(
            log_out,
            "[RAGE Workshop] First-launch shader compilation active: shaders & pipelines will compile on this run and auto-pack into shaders.pak / blobs.pak on exit."
        );
    }
    let _ = log_out.flush();
    let log_err = log_out
        .try_clone()
        .map_err(|e| format!("Clone log file handle: {e}"))?;

    // Note: intentionally do NOT set `LARP_LOG_FILE` here because both stdout
    // and stderr are already redirected directly to `log_path` via `Stdio::from`.
    cmd.args(&args)
        .envs(&env_map)
        .stdout(Stdio::from(log_out))
        .stderr(Stdio::from(log_err));

    #[cfg(windows)]
    {
        use std::os::windows::process::CommandExt;
        const CREATE_NO_WINDOW: u32 = 0x0800_0000;
        cmd.creation_flags(CREATE_NO_WINDOW);
    }

    let child = cmd
        .spawn()
        .map_err(|e| format!("Failed to start {}: {e}", port_exe.display()))?;
    let pid = child.id();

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

    let child_exited = Arc::new(AtomicBool::new(false));

    // Lightweight 150 ms file tail-reader feeding live UI logs without holding
    // any pipe attached to the child process.
    {
        let tail_path = log_path.clone();
        let app_c = app.clone();
        let exited_flag = Arc::clone(&child_exited);
        thread::spawn(move || {
            let mut offset = 0u64;
            let mut carry: Vec<u8> = Vec::new();
            let mut chunk: Vec<u8> = Vec::new();

            let mut drain_once = |flush_partial: bool| {
                let mut ro = OpenOptions::new();
                ro.read(true);
                #[cfg(windows)]
                {
                    use std::os::windows::fs::OpenOptionsExt;
                    ro.share_mode(0x7);
                }
                let Ok(mut f) = ro.open(&tail_path) else {
                    return;
                };
                if f.seek(SeekFrom::Start(offset)).is_err() {
                    return;
                }
                chunk.clear();
                let Ok(read_n) = f.read_to_end(&mut chunk) else {
                    return;
                };
                if read_n > 0 {
                    offset += read_n as u64;
                    carry.extend_from_slice(&chunk);
                    let mut start = 0usize;
                    while let Some(rel_nl) = carry[start..].iter().position(|&b| b == b'\n') {
                        let end = start + rel_nl;
                        let line_slice = if end > start && carry[end - 1] == b'\r' {
                            &carry[start..end - 1]
                        } else {
                            &carry[start..end]
                        };
                        let line = String::from_utf8_lossy(line_slice).into_owned();
                        let _ = app_c.emit("game-log", line);
                        start = end + 1;
                    }
                    if start > 0 {
                        carry.drain(..start);
                    }
                }
                if flush_partial && !carry.is_empty() {
                    let trimmed = if carry.last() == Some(&b'\r') {
                        &carry[..carry.len() - 1]
                    } else {
                        &carry[..]
                    };
                    let line = String::from_utf8_lossy(trimmed).into_owned();
                    let _ = app_c.emit("game-log", line);
                    carry.clear();
                }
            };

            loop {
                drain_once(false);
                if exited_flag.load(Ordering::Acquire) {
                    thread::sleep(Duration::from_millis(120));
                    drain_once(true);
                    break;
                }
                thread::sleep(Duration::from_millis(150));
            }
        });
    }

    // Watch child exit and automatically pack compiled shaders/pipelines on first launch
    // (or whenever significant new loose shaders accumulated) — never packing an empty cache.
    let auto_pack_enabled = is_first_compile || cfg.launch_options.auto_pack_after_compile;
    let exe_for_pack = port_exe.clone();
    let pack_env = storage_env_pairs(cfg);
    let cfg_after = cfg.clone();
    let state_w = state.clone();
    let app_w = app.clone();
    let exited_w = Arc::clone(&child_exited);
    thread::spawn(move || {
        loop {
            thread::sleep(Duration::from_millis(600));
            let exited = {
                let Ok(mut guard) = state_w.lock() else {
                    exited_w.store(true, Ordering::Release);
                    break;
                };
                if guard.pid != Some(pid) {
                    exited_w.store(true, Ordering::Release);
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
                exited_w.store(true, Ordering::Release);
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

fn run_larp_subcommand_split(
    exe_path: &Path,
    args: &[&str],
    extra_env: &[(&str, String)],
) -> Result<(String, String), String> {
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
    let stdout = String::from_utf8_lossy(&out.stdout).into_owned();
    let stderr = String::from_utf8_lossy(&out.stderr).into_owned();
    if out.status.success() {
        Ok((stdout, stderr))
    } else {
        let combined = format!("{stdout}{stderr}").trim().to_string();
        Err(if combined.is_empty() {
            format!("Command exited with {}", out.status)
        } else {
            combined
        })
    }
}

pub fn run_larp_subcommand(
    exe_path: &Path,
    args: &[&str],
    extra_env: &[(&str, String)],
) -> Result<String, String> {
    let (stdout, stderr) = run_larp_subcommand_split(exe_path, args, extra_env)?;
    Ok(format!("{stdout}{stderr}").trim().to_string())
}

/// NVIDIA dedicated VRAM threshold (11 GiB = 11,264 MiB) above which a 2048 MiB
/// driver shader heap is recommended; 8–10 GB cards (or unknown VRAM) use 1024 MiB.
pub const NV_LARGE_VRAM_THRESHOLD_MIB: u64 = 11_264;

pub fn recommended_nv_heap_mb(vram_mib: u64) -> u32 {
    if vram_mib >= NV_LARGE_VRAM_THRESHOLD_MIB {
        2048
    } else {
        1024
    }
}

#[derive(serde::Deserialize)]
#[serde(rename_all = "camelCase")]
struct NvProfileJsonReport {
    own_exe: String,
    own_mb: Option<u32>,
    vram_mib: Option<u64>,
    recommended_mb: u32,
    #[serde(default)]
    entries: Vec<NvProfileJsonEntry>,
}

#[derive(serde::Deserialize)]
#[serde(rename_all = "camelCase")]
struct NvProfileJsonEntry {
    exe: String,
    profile: Option<String>,
    mb: Option<u32>,
}

fn parse_mb_from_line(rest: &str) -> Option<u32> {
    let lower = rest.to_ascii_lowercase();
    if lower.trim_start().starts_with("in no profile") {
        return None;
    }
    // Narrow to the shader-heap clause when present so a user profile whose
    // name happens to contain "default" or "not set" never causes a false negative.
    let clause_start = lower.rfind("shader heap").unwrap_or(0);
    let clause = &rest[clause_start..];
    let clause_lower = &lower[clause_start..];
    if clause_lower.contains("not set") || clause_lower.contains("default") {
        return None;
    }
    let idx = clause_lower.find("mib").or_else(|| clause_lower.find("mb"))?;
    let before = clause[..idx].trim_end();
    let digits = before
        .rsplit(|c: char| !c.is_ascii_digit())
        .next()
        .unwrap_or("");
    digits.parse::<u32>().ok()
}

fn classify_nv_heap_status(
    own_mb: Option<u32>,
    other_configured: bool,
    vram_mib: u64,
    recommended_mb: u32,
) -> (bool, &'static str) {
    match own_mb {
        None => {
            if other_configured {
                (false, "partial_exe")
            } else {
                (false, "too_low")
            }
        }
        Some(mb) if mb < 1024 => (false, "too_low"),
        Some(mb) if mb >= 2048 && vram_mib > 0 && vram_mib < NV_LARGE_VRAM_THRESHOLD_MIB => {
            (false, "oversized_for_vram")
        }
        Some(mb) if mb < recommended_mb => (false, "suboptimal_low"),
        Some(_) => (true, "ok"),
    }
}

fn format_json_report_summary(report: &NvProfileJsonReport) -> String {
    let mut lines = Vec::new();
    for entry in &report.entries {
        let state = match (&entry.profile, entry.mb) {
            (None, _) => "in no profile (512 MiB default)".to_string(),
            (Some(p), None) => format!("in profile \"{p}\", shader heap not set (512 MiB default)"),
            (Some(p), Some(mb)) => format!("in profile \"{p}\", shader heap {mb} MiB"),
        };
        lines.push(format!("{}: {state}", entry.exe));
    }
    if lines.is_empty() {
        let state = match report.own_mb {
            Some(mb) => format!("shader heap {mb} MiB"),
            None => "in no profile (512 MiB default)".to_string(),
        };
        lines.push(format!("{}: {state}", report.own_exe));
    }
    lines.join("\n")
}

fn extract_nv_profile_json_report(raw: &str) -> Option<NvProfileJsonReport> {
    use serde::Deserialize;

    let trimmed = raw.trim().trim_start_matches('\u{FEFF}');
    if trimmed.is_empty() {
        return None;
    }
    if let Ok(report) = serde_json::from_str::<NvProfileJsonReport>(trimmed) {
        return Some(report);
    }
    for line in raw.lines() {
        let candidate = line.trim().trim_start_matches('\u{FEFF}');
        if candidate.starts_with('{') && candidate.ends_with('}') {
            if let Ok(report) = serde_json::from_str::<NvProfileJsonReport>(candidate) {
                return Some(report);
            }
        }
    }
    // Anchored fallback: every valid NvProfileJsonReport contains `"ownExe"`.
    // Scan backwards from each `"ownExe"` occurrence for enclosing `'{'`
    // boundaries (bounded per anchor) so thousands of leading `{` log tokens
    // cannot trigger quadratic deserialization work.
    const MAX_BRACES_PER_ANCHOR: usize = 64;
    const MAX_ANCHORS: usize = 16;
    for (anchor_idx, _) in raw.rmatch_indices("\"ownExe\"").take(MAX_ANCHORS) {
        for (brace_idx, _) in raw[..anchor_idx]
            .rmatch_indices('{')
            .take(MAX_BRACES_PER_ANCHOR)
        {
            let mut de = serde_json::Deserializer::from_str(&raw[brace_idx..]);
            if let Ok(report) = NvProfileJsonReport::deserialize(&mut de) {
                return Some(report);
            }
        }
    }
    None
}

fn try_parse_nv_profile_json(
    exe_name: &str,
    raw_json: &str,
    vram_mib: u64,
) -> Option<NvProfileStatus> {
    let report = extract_nv_profile_json_report(raw_json)?;
    let eff_vram = if vram_mib > 0 {
        vram_mib
    } else {
        report.vram_mib.unwrap_or(0)
    };
    let rec = if eff_vram > 0 {
        recommended_nv_heap_mb(eff_vram)
    } else if report.recommended_mb >= 1024 {
        report.recommended_mb
    } else {
        1024
    };
    let own_mb = report.own_mb.or_else(|| {
        report
            .entries
            .iter()
            .find(|e| e.exe.eq_ignore_ascii_case(exe_name))
            .and_then(|e| e.mb)
    });
    let other_configured = report
        .entries
        .iter()
        .any(|e| !e.exe.eq_ignore_ascii_case(exe_name) && e.mb.is_some_and(|m| m >= 1024));
    let (ok, kind) = classify_nv_heap_status(own_mb, other_configured, eff_vram, rec);
    Some(NvProfileStatus {
        available: true,
        is_nvidia: true,
        ok,
        current_mb: own_mb,
        recommended_mb: rec,
        vram_mib: eff_vram,
        status_kind: kind.into(),
        raw_output: format_json_report_summary(&report),
    })
}

/// Evaluates `nv-profile` output (structured `--json` when available, else
/// strict per-executable line matching on `exe_name`) without ever confusing
/// `larp.exe` with `rage-workshop-port.exe`.
pub fn evaluate_nv_profile_output(
    exe_name: &str,
    json_output: Option<&str>,
    text_output: &str,
    vram_mib: u64,
) -> NvProfileStatus {
    if let Some(raw_json) = json_output {
        if let Some(status) = try_parse_nv_profile_json(exe_name, raw_json, vram_mib) {
            return status;
        }
    }

    let rec = recommended_nv_heap_mb(vram_mib);
    let target_lower = exe_name.to_ascii_lowercase();
    let mut own_matched = false;
    let mut own_mb: Option<u32> = None;
    let mut other_configured = false;

    for line in text_output.lines() {
        let trimmed = line.trim();
        let Some((lhs, rhs)) = trimmed.split_once(':') else {
            continue;
        };
        let lhs_exe = lhs.trim().to_ascii_lowercase();
        let parsed = parse_mb_from_line(rhs);
        if lhs_exe == target_lower {
            own_matched = true;
            own_mb = parsed;
        } else if lhs_exe.ends_with(".exe") && parsed.is_some_and(|m| m >= 1024) {
            other_configured = true;
        }
    }

    let (ok, kind) = if own_matched {
        classify_nv_heap_status(own_mb, other_configured, vram_mib, rec)
    } else if other_configured {
        (false, "partial_exe")
    } else {
        (false, "too_low")
    };

    NvProfileStatus {
        available: true,
        is_nvidia: true,
        ok,
        current_mb: own_mb,
        recommended_mb: rec,
        vram_mib,
        status_kind: kind.into(),
        raw_output: text_output.to_string(),
    }
}

pub fn check_nv_profile_sync(exe_path: &str, is_nvidia: bool, vram_mib: u64) -> NvProfileStatus {
    let rec = recommended_nv_heap_mb(vram_mib);
    if !is_nvidia {
        return NvProfileStatus {
            available: false,
            is_nvidia: false,
            ok: true,
            current_mb: None,
            recommended_mb: rec,
            vram_mib,
            status_kind: "not_applicable".into(),
            raw_output: "Non-NVIDIA GPU — NVIDIA shader heap profile not required".into(),
        };
    }
    let path = Path::new(exe_path);
    if !path.is_file() {
        return NvProfileStatus {
            available: false,
            is_nvidia: true,
            ok: false,
            current_mb: None,
            recommended_mb: rec,
            vram_mib,
            status_kind: "too_low".into(),
            raw_output: "Port executable not found".into(),
        };
    }
    let exe_name = path
        .file_name()
        .and_then(|s| s.to_str())
        .unwrap_or("rage-workshop-port.exe");
    if let Ok((stdout, _stderr)) = run_larp_subcommand_split(path, &["nv-profile", "--json"], &[]) {
        if let Some(status) = try_parse_nv_profile_json(exe_name, &stdout, vram_mib) {
            return status;
        }
    }
    match run_larp_subcommand(path, &["nv-profile"], &[]) {
        Ok(out) => evaluate_nv_profile_output(exe_name, None, &out, vram_mib),
        Err(e) => NvProfileStatus {
            available: true,
            is_nvidia: true,
            ok: false,
            current_mb: None,
            recommended_mb: rec,
            vram_mib,
            status_kind: "too_low".into(),
            raw_output: e,
        },
    }
}

#[cfg(windows)]
pub fn apply_nv_profile_uac(exe_path: &str, target_mb: u32) -> Result<String, String> {
    use windows::core::PCWSTR;
    use windows::Win32::UI::Shell::ShellExecuteW;
    use windows::Win32::UI::WindowsAndMessaging::SW_SHOWNORMAL;

    let path = Path::new(exe_path);
    if !path.is_file() {
        return Err(format!("Port executable not found: {exe_path}"));
    }
    let mb = if target_mb >= 2048 { 2048 } else { 1024 };
    let verb: Vec<u16> = "runas\0".encode_utf16().collect();
    let file: Vec<u16> = format!("{exe_path}\0").encode_utf16().collect();
    let params: Vec<u16> = format!("nv-profile --mb {mb}\0").encode_utf16().collect();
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
        Ok(format!("Elevated NVIDIA {mb} MiB shader heap setup launched."))
    }
}

#[cfg(not(windows))]
pub fn apply_nv_profile_uac(_exe_path: &str, _target_mb: u32) -> Result<String, String> {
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
        assert!(args.contains(&"3584".to_string()));
        assert_eq!(env.get("LARP_UPSCALER").map(String::as_str), Some("off"));
        assert_eq!(env.get("LARP_VRS").map(String::as_str), Some("off"));
        assert_eq!(env.get("LARP_TEXTURE_DETAIL").map(String::as_str), Some("full"));
        assert_eq!(env.get("LARP_FRAME_PRIORITY").map(String::as_str), Some("highest"));
        assert_eq!(env.get("LARP_DESCRIPTOR_STRIPES").map(String::as_str), Some("0"));
        assert_eq!(env.get("LARP_TRICKLE_PAUSE_3D").map(String::as_str), Some("1"));
        assert!(!env.contains_key("LARP_CPU_PROFILE"));
        assert!(!env.contains_key("LARP_DATA_DIR"));
        assert!(!env.contains_key("LARP_CACHE_DIR"));

        // Series X carrying Series S preset 2816 MiB budget is auto-lifted to 3328 (with FG) / 3456 (no FG)
        let mut dlss3x = builtin_presets()
            .into_iter()
            .find(|p| p.id == "DLSS3x")
            .unwrap()
            .options;
        dlss3x.console = crate::models::ConsoleModel::SeriesX;
        let (_, args_fg, _) =
            build_launch_spec(&game_dir.to_string_lossy(), &[], &port, &dlss3x, 7895).unwrap();
        assert!(args_fg.contains(&"3328".to_string()));
        dlss3x.frame_gen = "off".into();
        let (_, args_nofg, _) =
            build_launch_spec(&game_dir.to_string_lossy(), &[], &port, &dlss3x, 7895).unwrap();
        assert!(args_nofg.contains(&"3456".to_string()));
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

    #[test]
    fn nv_profile_parser_prevents_multiline_false_positives_and_enforces_vram_tiers() {
        // Exact real-world bug: larp.exe has 1024 MiB while rage-workshop-port.exe is unconfigured!
        let text_partial = "larp.exe: in profile \"larp\", shader heap 1024 MiB\n\
                            rage-workshop-port.exe: in no profile (512 MiB default)";
        let st = evaluate_nv_profile_output("rage-workshop-port.exe", None, text_partial, 7895);
        assert!(!st.ok, "must NOT falsely report ok when only larp.exe is configured");
        assert_eq!(st.current_mb, None);
        assert_eq!(st.recommended_mb, 1024);
        assert_eq!(st.status_kind, "partial_exe");

        // 8 GB GPU with 1024 MiB configured on own exe -> OK.
        let text_8g_ok = "larp.exe: in profile \"larp\", shader heap 1024 MiB\n\
                          rage-workshop-port.exe: in profile \"larp\", shader heap 1024 MiB";
        let st_ok = evaluate_nv_profile_output("rage-workshop-port.exe", None, text_8g_ok, 7895);
        assert!(st_ok.ok);
        assert_eq!(st_ok.current_mb, Some(1024));
        assert_eq!(st_ok.recommended_mb, 1024);
        assert_eq!(st_ok.status_kind, "ok");

        // 8 GB GPU with 2048 MiB -> oversized_for_vram (prompts downgrade to 1024 MiB).
        let text_8g_2048 = "rage-workshop-port.exe: in profile \"larp\", shader heap 2048 MiB";
        let st_over = evaluate_nv_profile_output("rage-workshop-port.exe", None, text_8g_2048, 7895);
        assert!(!st_over.ok);
        assert_eq!(st_over.current_mb, Some(2048));
        assert_eq!(st_over.recommended_mb, 1024);
        assert_eq!(st_over.status_kind, "oversized_for_vram");

        // 12 GB GPU with 1024 MiB -> suboptimal_low; with 2048 MiB -> ok.
        let st_12g_low = evaluate_nv_profile_output("rage-workshop-port.exe", None, text_8g_ok, 12_288);
        assert!(!st_12g_low.ok);
        assert_eq!(st_12g_low.recommended_mb, 2048);
        assert_eq!(st_12g_low.status_kind, "suboptimal_low");

        let st_12g_ok = evaluate_nv_profile_output("rage-workshop-port.exe", None, text_8g_2048, 12_288);
        assert!(st_12g_ok.ok);
        assert_eq!(st_12g_ok.recommended_mb, 2048);
        assert_eq!(st_12g_ok.status_kind, "ok");

        // Structured JSON output parsing.
        let json_partial = r#"{"ownExe":"rage-workshop-port.exe","ownMb":null,"vramMib":7895,"recommendedMb":1024,"entries":[{"exe":"larp.exe","profile":"larp","mb":1024},{"exe":"rage-workshop-port.exe","profile":null,"mb":null}]}"#;
        let st_json = evaluate_nv_profile_output("rage-workshop-port.exe", Some(json_partial), "", 7895);
        assert!(!st_json.ok);
        assert_eq!(st_json.current_mb, None);
        assert_eq!(st_json.recommended_mb, 1024);
        assert_eq!(st_json.status_kind, "partial_exe");
        assert!(st_json.raw_output.contains("rage-workshop-port.exe"));

        // Malformed JSON falls back cleanly to plain-text parsing without blanking raw_output.
        let st_fallback =
            evaluate_nv_profile_output("rage-workshop-port.exe", Some("{truncated"), text_8g_ok, 7895);
        assert!(st_fallback.ok);
        assert_eq!(st_fallback.current_mb, Some(1024));
        assert!(st_fallback.raw_output.contains("rage-workshop-port.exe"));

        // Non-NVIDIA status is not_applicable and ok.
        let st_amd = check_nv_profile_sync("missing.exe", false, 16_384);
        assert!(st_amd.ok);
        assert_eq!(st_amd.status_kind, "not_applicable");
    }

    #[test]
    fn nv_profile_json_parser_resists_non_json_prefix_suffix_and_braces() {
        let payload = r#"{"ownExe":"rage-workshop-port.exe","ownMb":1024,"vramMib":7895,"recommendedMb":1024,"entries":[{"exe":"larp.exe","profile":"larp","mb":1024},{"exe":"rage-workshop-port.exe","profile":"larp","mb":1024}]}"#;

        // Multiline stderr prefix/suffix (including bogus `{brace}` chatter) around JSON line.
        let noisy_multiline = format!(
            "2026-12-08 WARN nvapi {{driver}} init notice\r\n{payload}\r\nINFO shutdown {{ok}}\r\n"
        );
        let st_multi = try_parse_nv_profile_json("rage-workshop-port.exe", &noisy_multiline, 7895)
            .expect("must locate JSON line amid multiline stderr chatter");
        assert!(st_multi.ok);
        assert_eq!(st_multi.current_mb, Some(1024));
        assert_eq!(st_multi.recommended_mb, 1024);
        assert_eq!(st_multi.status_kind, "ok");

        // Inline non-JSON prefix and suffix on the same line without newlines.
        let noisy_inline = format!("[warn] {{ignored}} {payload} [trailing stderr without newline]");
        let st_inline = try_parse_nv_profile_json("rage-workshop-port.exe", &noisy_inline, 7895)
            .expect("must extract JSON object despite inline prefix/suffix");
        assert!(st_inline.ok);
        assert_eq!(st_inline.current_mb, Some(1024));
        assert_eq!(st_inline.status_kind, "ok");

        // Multi-line pretty-printed JSON with leading/trailing text.
        let pretty = "stderr banner\n{\n  \"ownExe\": \"rage-workshop-port.exe\",\n  \"ownMb\": 2048,\n  \"vramMib\": 7895,\n  \"recommendedMb\": 1024,\n  \"entries\": []\n}\nstderr footer";
        let st_pretty = try_parse_nv_profile_json("rage-workshop-port.exe", pretty, 7895)
            .expect("must parse multi-line JSON object");
        assert!(!st_pretty.ok);
        assert_eq!(st_pretty.current_mb, Some(2048));
        assert_eq!(st_pretty.status_kind, "oversized_for_vram");

        // Pure non-JSON / empty / truncated payloads still return None cleanly.
        assert!(try_parse_nv_profile_json("rage-workshop-port.exe", "", 7895).is_none());
        assert!(try_parse_nv_profile_json("rage-workshop-port.exe", "just {not: json}", 7895).is_none());
        assert!(try_parse_nv_profile_json("rage-workshop-port.exe", "{\"ownExe\":\"x\"", 7895).is_none());

        // UTF-8 BOM prefix before JSON parses cleanly.
        let bom_payload = format!("\u{FEFF}{payload}");
        let st_bom = try_parse_nv_profile_json("rage-workshop-port.exe", &bom_payload, 7895)
            .expect("must strip UTF-8 BOM before JSON");
        assert!(st_bom.ok);
        assert_eq!(st_bom.current_mb, Some(1024));

        // Custom key ordering (`entries` before `ownExe`) with inline prefix/suffix.
        let reordered = r#"noise {"entries":[{"exe":"larp.exe","profile":"larp","mb":1024},{"exe":"rage-workshop-port.exe","profile":"larp","mb":1024}],"ownExe":"rage-workshop-port.exe","ownMb":1024,"vramMib":7895,"recommendedMb":1024} tail"#;
        let st_reordered = try_parse_nv_profile_json("rage-workshop-port.exe", reordered, 7895)
            .expect("must handle entries preceding ownExe");
        assert!(st_reordered.ok);
        assert_eq!(st_reordered.current_mb, Some(1024));

        // Pathological noise with 20,000 leading `{` bytes does not stall and still extracts trailing JSON.
        let brace_flood = "{".repeat(20_000);
        assert!(try_parse_nv_profile_json("rage-workshop-port.exe", &brace_flood, 7895).is_none());
        let flood_then_json = format!("{brace_flood}\n{payload}\ntrailing");
        let st_flood = try_parse_nv_profile_json("rage-workshop-port.exe", &flood_then_json, 7895)
            .expect("must extract JSON despite thousands of preceding braces");
        assert!(st_flood.ok);
        assert_eq!(st_flood.current_mb, Some(1024));

        // Plain-text fallback must not misread a profile whose name contains "Default".
        let text_named_default =
            "rage-workshop-port.exe: profile \"My Default Profile\", shader heap 1024 MiB (0x40000000)";
        let st_default_name =
            evaluate_nv_profile_output("rage-workshop-port.exe", None, text_named_default, 7895);
        assert!(st_default_name.ok);
        assert_eq!(st_default_name.current_mb, Some(1024));
        assert_eq!(st_default_name.status_kind, "ok");

        let text_default_unset =
            "rage-workshop-port.exe: profile \"My Default Profile\", shader heap not set (the driver's 512 MiB)";
        let st_default_unset =
            evaluate_nv_profile_output("rage-workshop-port.exe", None, text_default_unset, 7895);
        assert!(!st_default_unset.ok);
        assert_eq!(st_default_unset.current_mb, None);
        assert_eq!(st_default_unset.status_kind, "too_low");
    }

    #[test]
    fn launch_spec_wave13_fg_backend_safeguards_and_new_env_vars() {
        let dir = tempfile::tempdir().unwrap();
        let game_dir = dir.path().join("game");
        let port_dir = dir.path().join("port");
        let sr_default = port_dir.join("shader-replace");
        let sr_fast = port_dir.join("shader-replace-fast");
        fs::create_dir_all(&game_dir).unwrap();
        fs::create_dir_all(&sr_default).unwrap();
        fs::create_dir_all(&sr_fast).unwrap();
        fs::write(game_dir.join("game_scarlett_master.exe"), b"MZ").unwrap();
        let port_exe = port_dir.join("rage-workshop-port.exe");
        fs::write(&port_exe, b"MZ").unwrap();

        let port = PortProfile {
            id: "my-port".into(),
            name: "RAGE Workshop".into(),
            subtitle: "".into(),
            kind: "primary".into(),
            api: "DX12".into(),
            exe_path: port_exe.to_string_lossy().to_string(),
            install_dir: "".into(),
            shader_replace_dir: sr_default.to_string_lossy().to_string(),
            mods_dir: "".into(),
            data_dir: "".into(),
            github_repo: "Mosno12/RAGE-WORKSHOP".into(),
            channel: "main".into(),
            installed_version: "local".into(),
            extra_args: "".into(),
            is_builtin: true,
        };

        // 1. FSR FG / MVFG / Ditto must NEVER emit LARP_FG_BACKEND (even if fg_backend == "streamline").
        for gen in ["fsr", "mvfg", "ditto"] {
            let mut opts = builtin_presets().remove(0).options;
            opts.upscaler = "fsr".into();
            opts.upscaler_scale = "ultra quality".into();
            opts.frame_gen = "2x".into();
            opts.frame_generator = gen.into();
            opts.fg_backend = "streamline".into();
            let (_, _, env) =
                build_launch_spec(&game_dir.to_string_lossy(), &[], &port, &opts, 7895).unwrap();
            assert_eq!(env.get("LARP_FRAME_GENERATOR").map(String::as_str), Some(gen));
            assert!(
                !env.contains_key("LARP_FG_BACKEND"),
                "LARP_FG_BACKEND must be omitted for {gen}"
            );
            assert_eq!(
                env.get("LARP_UPSCALER_SCALE").map(String::as_str),
                Some("ultra quality")
            );
            assert_eq!(
                env.get("LARP_DESCRIPTOR_STRIPES").map(String::as_str),
                Some("0")
            );
        }

        // 2. DLSS FG emits LARP_FG_BACKEND ("ngx" / "streamline"), and auto-switches upscaler="off" -> dlss+native.
        let mut fg_no_upscale = builtin_presets().remove(0).options;
        fg_no_upscale.upscaler = "off".into();
        fg_no_upscale.upscaler_scale = "quality".into();
        fg_no_upscale.frame_gen = "5x".into();
        fg_no_upscale.frame_generator = "dlss".into();
        fg_no_upscale.fg_backend = "ngx".into();
        let (_, _, env_dlss) = build_launch_spec(
            &game_dir.to_string_lossy(),
            &[],
            &port,
            &fg_no_upscale,
            7895,
        )
        .unwrap();
        assert_eq!(env_dlss.get("LARP_UPSCALER").map(String::as_str), Some("dlss"));
        assert_eq!(
            env_dlss.get("LARP_UPSCALER_SCALE").map(String::as_str),
            Some("native")
        );
        assert_eq!(env_dlss.get("LARP_FRAME_GENERATION").map(String::as_str), Some("5x"));
        assert_eq!(env_dlss.get("LARP_FG_BACKEND").map(String::as_str), Some("ngx"));
        assert_eq!(
            env_dlss.get("LARP_DESCRIPTOR_STRIPES").map(String::as_str),
            Some("0")
        );

        // 3. Wave 13 new controls: LARP_DLSS_PRESET, LARP_LOD_SCALE, LARP_DSP_REVERB=0, LARP_NO_TEARING=1, shader-replace-fast.
        let mut wave13 = builtin_presets().remove(0).options;
        wave13.dlss_preset = "K".into();
        wave13.lod_scale = "0.75".into();
        wave13.dsp_reverb = false;
        wave13.no_tearing = true;
        wave13.fast_replace_shaders = true;
        wave13.vrs = "2x2".into();
        let (_, _, env_w13) =
            build_launch_spec(&game_dir.to_string_lossy(), &[], &port, &wave13, 7895).unwrap();
        assert_eq!(env_w13.get("LARP_DLSS_PRESET").map(String::as_str), Some("K"));
        assert_eq!(env_w13.get("LARP_LOD_SCALE").map(String::as_str), Some("0.75"));
        assert_eq!(env_w13.get("LARP_DSP_REVERB").map(String::as_str), Some("0"));
        assert_eq!(env_w13.get("LARP_NO_TEARING").map(String::as_str), Some("1"));
        assert_eq!(env_w13.get("LARP_VRS").map(String::as_str), Some("2x2"));
        assert_eq!(
            env_w13.get("LARP_SHADER_REPLACE").map(String::as_str),
            Some(sr_fast.to_string_lossy().as_ref())
        );
        assert_eq!(
            env_w13.get("LARP_DESCRIPTOR_STRIPES").map(String::as_str),
            Some("0")
        );

        // 4. Defaults omit optional Wave 13 env vars and use default shader-replace.
        let defaults = builtin_presets().remove(0).options;
        let (_, _, env_def) =
            build_launch_spec(&game_dir.to_string_lossy(), &[], &port, &defaults, 7895).unwrap();
        assert!(!env_def.contains_key("LARP_DLSS_PRESET"));
        assert!(!env_def.contains_key("LARP_LOD_SCALE"));
        assert!(!env_def.contains_key("LARP_DSP_REVERB"));
        assert!(!env_def.contains_key("LARP_NO_TEARING"));
        assert_eq!(
            env_def.get("LARP_SHADER_REPLACE").map(String::as_str),
            Some(sr_default.to_string_lossy().as_ref())
        );
        assert_eq!(
            env_def.get("LARP_DESCRIPTOR_STRIPES").map(String::as_str),
            Some("0")
        );
    }
}
