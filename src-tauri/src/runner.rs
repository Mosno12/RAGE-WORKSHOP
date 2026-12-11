use std::collections::HashMap;
use std::fs::{self, File, OpenOptions};
use std::io::{BufRead, BufReader, Read, Seek, SeekFrom, Write};
use std::path::{Path, PathBuf};
use std::process::{Child, Command, Stdio};
use std::sync::atomic::{AtomicBool, Ordering};
use std::sync::{Arc, Mutex};
use std::thread;
use std::time::{Duration, Instant, SystemTime};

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
    pub exit_code: Option<i32>,
    pub port_id: Option<String>,
    pub preset_id: Option<String>,
    pub log_file: Option<String>,
    pub started_at: Option<String>,
    pub compile_mode: bool,
    pub cancel_requested: Arc<AtomicBool>,
}

impl RunningGame {
    pub fn status(&mut self) -> ProcessStatus {
        if self.exit_code.is_none() {
            if let Some(ref mut ch) = self.child {
                if let Ok(Some(st)) = ch.try_wait() {
                    self.exit_code = Some(st.code().unwrap_or(-1));
                    self.child = None;
                }
            }
        }
        let running = self.pid.is_some() && self.exit_code.is_none();
        ProcessStatus {
            running,
            pid: if running { self.pid } else { None },
            port_id: self.port_id.clone(),
            preset_id: self.preset_id.clone(),
            log_file: self.log_file.clone(),
            started_at: self.started_at.clone(),
            compile_mode: running && self.compile_mode,
        }
    }
}

#[derive(Debug, Clone, PartialEq, Eq)]
pub enum CompileLogEvent {
    Progress {
        made: u64,
        total: u64,
        compiled: u64,
        loaded: u64,
        blobs_queued: u64,
    },
    Flushing,
    PreloadDone {
        made: Option<u64>,
    },
}

fn strip_ansi(input: &str) -> String {
    let mut out = String::with_capacity(input.len());
    let mut chars = input.chars().peekable();
    while let Some(c) = chars.next() {
        if c == '\x1b' && chars.peek() == Some(&'[') {
            chars.next();
            for nc in chars.by_ref() {
                if ('@'..='~').contains(&nc) {
                    break;
                }
            }
        } else {
            out.push(c);
        }
    }
    out
}

fn extract_u64_field(line: &str, key: &str) -> Option<u64> {
    let needle = format!("{key}=");
    let mut rest = line;
    while let Some(idx) = rest.find(&needle) {
        let valid_boundary = idx == 0
            || rest[..idx]
                .chars()
                .next_back()
                .is_some_and(|c| c.is_whitespace() || c == ',' || c == ':' || c == '{');
        let after = &rest[idx + needle.len()..];
        if valid_boundary {
            let digits: String = after.chars().take_while(|c| c.is_ascii_digit()).collect();
            if let Ok(v) = digits.parse::<u64>() {
                return Some(v);
            }
        }
        rest = after;
    }
    None
}

pub fn parse_compile_log_line(raw: &str) -> Option<CompileLogEvent> {
    let clean = strip_ansi(raw);
    if clean.contains("pipelines: progress") {
        let made = extract_u64_field(&clean, "made")?;
        let total = extract_u64_field(&clean, "total")?;
        let compiled = extract_u64_field(&clean, "compiled").unwrap_or(0);
        let loaded = extract_u64_field(&clean, "loaded").unwrap_or(0);
        let blobs_queued = extract_u64_field(&clean, "blobs_queued").unwrap_or(0);
        return Some(CompileLogEvent::Progress {
            made,
            total,
            compiled,
            loaded,
            blobs_queued,
        });
    }
    if clean.contains("pipelines: every queued one is made") {
        return Some(CompileLogEvent::Flushing);
    }
    if clean.contains("pipelines: preload done") {
        let made = extract_u64_field(&clean, "made");
        return Some(CompileLogEvent::PreloadDone { made });
    }
    None
}

fn format_eta_secs(secs: u64) -> String {
    if secs >= 3600 {
        format!("{}h {:02}m", secs / 3600, (secs % 3600) / 60)
    } else if secs >= 60 {
        format!("{}m {:02}s", secs / 60, secs % 60)
    } else {
        format!("{secs}s")
    }
}

fn emit_compile_event(
    app: &AppHandle,
    ev: CompileLogEvent,
    started_at: Instant,
    saw_structured: &AtomicBool,
) {
    saw_structured.store(true, Ordering::Release);
    match ev {
        CompileLogEvent::Progress {
            made,
            total,
            compiled,
            loaded,
            blobs_queued,
        } => {
            let elapsed = started_at.elapsed().as_secs_f64().max(0.5);
            let rate = (made as f64) / elapsed;
            let pct = if total > 0 {
                ((made as f64 / total as f64) * 92.0).clamp(1.0, 92.0)
            } else {
                5.0
            };
            let msg = if made < 300 || rate < 12.0 {
                format!(
                    "{made} / {total} PSO — компилируются тяжёлые шейдеры, загрузка скоро ускорится... | compiled={compiled} loaded={loaded} queued={blobs_queued}"
                )
            } else if total > made {
                let rem = ((total - made) as f64 / rate).round() as u64;
                if rem > 1200 {
                    format!(
                        "{made} / {total} PSO — компилируются тяжёлые шейдеры, загрузка скоро ускорится... | compiled={compiled} loaded={loaded} queued={blobs_queued}"
                    )
                } else {
                    format!(
                        "{made} / {total} PSO ({rate:.0} PSO/s, ETA {}) | compiled={compiled} loaded={loaded} queued={blobs_queued}",
                        format_eta_secs(rem)
                    )
                }
            } else {
                format!(
                    "{made} / {total} PSO ({rate:.0} PSO/s) | compiled={compiled} loaded={loaded} queued={blobs_queued}"
                )
            };
            let _ = app.emit(
                "task-progress",
                TaskProgressEvent {
                    task_id: "compile-all".into(),
                    phase: "compiling".into(),
                    percent: pct,
                    message: msg,
                    speed_mb_s: None,
                    done: false,
                    error: None,
                },
            );
        }
        CompileLogEvent::Flushing => {
            let _ = app.emit(
                "task-progress",
                TaskProgressEvent {
                    task_id: "compile-all".into(),
                    phase: "flushing".into(),
                    percent: 93.0,
                    message: "All queued pipelines compiled — flushing blobs to disk...".into(),
                    speed_mb_s: None,
                    done: false,
                    error: None,
                },
            );
        }
        CompileLogEvent::PreloadDone { made } => {
            let detail = match made {
                Some(n) => format!("Preload complete ({n} PSOs) — finalizing for pack-cache..."),
                None => "Preload complete — finalizing for pack-cache...".into(),
            };
            let _ = app.emit(
                "task-progress",
                TaskProgressEvent {
                    task_id: "compile-all".into(),
                    phase: "flushing".into(),
                    percent: 94.0,
                    message: detail,
                    speed_mb_s: None,
                    done: false,
                    error: None,
                },
            );
        }
    }
}

/// Decides whether normal gameplay exit should trigger incremental auto `pack-cache`.
pub fn should_auto_pack(pre: &CacheStatus, post: &CacheStatus, is_first_compile: bool) -> bool {
    let delta_loose = post
        .loose_shader_files
        .saturating_sub(pre.loose_shader_files)
        + post.loose_blob_files.saturating_sub(pre.loose_blob_files);
    let has_loose = post.loose_shader_files + post.loose_blob_files > 0;
    delta_loose >= 50 || (is_first_compile && has_loose)
}

/// Builds the exact port CLI arguments and environment variables cleanly
/// matching Wave 9/10/13 stock & performance defaults, Dev Log isolation,
/// Hi-Res Sleep control, CustomF10 live mode, and offline compile mode.
pub fn build_launch_spec(
    game_dir: &str,
    storage_envs: &[(&str, String)],
    port: &PortProfile,
    opts: &LaunchOptions,
    primary_vram_mib: u64,
    is_first_compile: bool,
    compile_mode: bool,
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
    if !compile_mode && !opts.custom_f10_mode && effective_budget > 0 {
        args.push("--stream-budget".into());
        args.push(effective_budget.to_string());
    }
    args.push("--execute".into());
    if !compile_mode {
        for tok in port.extra_args.split_whitespace() {
            if !tok.is_empty() {
                args.push(tok.to_string());
            }
        }
    }

    let mut env = HashMap::new();
    env.insert("LARP_CORES".into(), "fast".into());
    env.insert("LARP_BG_ECORES".into(), "1".into());
    env.insert("LARP_DISPLAY_MODE".into(), "borderless".into());
    env.insert("LARP_TEXTURE_AT_CACHE".into(), "1".into());
    env.insert("LARP_COPY_MEMO".into(), "1".into());
    env.insert("LARP_MESH_LS32".into(), "auto".into());
    env.insert("LARP_DESCRIPTOR_STRIPES".into(), "0".into());
    env.insert("LARP_SUBMIT_CORE_ALONE".into(), "0".into());
    env.insert(
        "LARP_SUBRENDER_WORKERS".into(),
        opts.subrender_workers.to_string(),
    );
    env.insert("LARP_KEPT_MAX_MB".into(), opts.kept_max_mb.to_string());
    env.insert(
        "LARP_TRICKLE_COMPUTE".into(),
        if opts.trickle_compute { "1" } else { "0" }.into(),
    );
    env.insert(
        "LARP_TRICKLE_PAUSE_3D".into(),
        if opts.trickle_pause_3d { "1" } else { "0" }.into(),
    );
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
    env.insert(
        "LARP_OPT_HIRES_SLEEP".into(),
        if opts.hires_sleep { "1" } else { "0" }.into(),
    );

    // Preload threads: omit when "auto" or empty so port's RAM-safe memory_cap(ram_gib) applies.
    let preload_trimmed = opts.preload_threads.trim();
    if !preload_trimmed.is_empty() && !preload_trimmed.eq_ignore_ascii_case("auto") {
        env.insert(
            "LARP_PRELOAD_THREADS".into(),
            preload_trimmed.to_ascii_lowercase(),
        );
    }

    if !opts.frame_priority.is_empty() {
        env.insert("LARP_FRAME_PRIORITY".into(), opts.frame_priority.clone());
    }

    // Master Dev Log switch: all diagnostic logging & telemetry ONLY when opts.dev_log == true.
    if opts.dev_log {
        env.insert("LARP_HOSTMEM_LOG".into(), "1".into());
        if opts.cpu_profile && !compile_mode {
            env.insert("LARP_CPU_PROFILE".into(), "1".into());
        }
    } else if compile_mode {
        env.insert(
            "LARP_LOG".into(),
            "larp_gpu::pipeline::make=info,error".into(),
        );
    } else {
        env.insert("LARP_LOG".into(), "off".into());
    }

    if compile_mode {
        env.insert("LARP_PRELOAD".into(), "1".into());
        env.insert("LARP_PREWARM_COLD".into(), "all".into());
        env.insert("LARP_SHADER_CACHE_SYNC".into(), "1".into());
        env.insert("LARP_PRELOAD_FLUSH_S".into(), "300".into());
        env.insert("LARP_SKIP_INTRO".into(), "1".into());
        env.insert("LARP_NO_ADVISOR".into(), "1".into());
        env.insert("LARP_NO_MODS".into(), "1".into());
        // Neutralize any stale F10/menu_style.ini Streamline/FG overrides during offline compile.
        env.insert("LARP_RESOLUTION".into(), "1920x1080".into());
        env.insert("LARP_FRAME_RATE".into(), "60".into());
        env.insert("LARP_UPSCALER".into(), "off".into());
        env.insert("LARP_FRAME_GENERATION".into(), "off".into());
        env.insert("LARP_FG_BACKEND".into(), "ngx".into());
        env.insert("LARP_MFG_UNLOCKER".into(), "0".into());
        env.insert("LARP_REFLEX".into(), "off".into());
        env.insert("LARP_VRS".into(), "off".into());
        env.insert("LARP_TITLE_PROFILE".into(), "off".into());
        env.insert("LARP_TEXTURE_DETAIL".into(), "full".into());
    } else {
        if is_first_compile && opts.shader_compile_mode != "on_the_fly" {
            env.insert("LARP_PREWARM_COLD".into(), "all".into());
        }

        if !opts.custom_f10_mode {
            env.insert("LARP_RESOLUTION".into(), opts.resolution.clone());
            env.insert("LARP_FRAME_RATE".into(), "60".into());
            env.insert("LARP_TITLE_PROFILE".into(), opts.title_profile.clone());
            let effective_vrs = if opts.vrs == "uniform" {
                "1x2"
            } else {
                opts.vrs.as_str()
            };
            env.insert("LARP_VRS".into(), effective_vrs.into());

            // Safeguard: Frame Generation requires an active upscaler hook matching the generator vendor.
            let (effective_upscaler, effective_upscaler_scale) =
                if fg_enabled && (opts.upscaler.is_empty() || opts.upscaler == "off") {
                    match opts.frame_generator.as_str() {
                        "fsr" | "mvfg" => ("fsr", "native"),
                        "ditto" => ("dittosr", "native"),
                        _ => ("dlss", "native"),
                    }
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
                env.insert(
                    "LARP_UPSCALER_SCALE".into(),
                    effective_upscaler_scale.into(),
                );
            }
            env.insert("LARP_FRAME_GENERATION".into(), opts.frame_gen.clone());
            if fg_enabled {
                env.insert("LARP_FRAME_GENERATOR".into(), opts.frame_generator.clone());
            }
            // Always emit LARP_MFG_UNLOCKER and LARP_FG_BACKEND explicitly so stale
            // menu_style.ini Streamline/MFG entries can never leak across presets.
            env.insert(
                "LARP_MFG_UNLOCKER".into(),
                if opts.mfg_unlocker { "1" } else { "0" }.into(),
            );
            let effective_fg_backend = if fg_enabled
                && opts.frame_generator == "dlss"
                && (opts.fg_backend == "streamline" || opts.mfg_unlocker)
            {
                "streamline"
            } else {
                "ngx"
            };
            env.insert("LARP_FG_BACKEND".into(), effective_fg_backend.into());
            env.insert("LARP_REFLEX".into(), opts.reflex.clone());
            env.insert("LARP_TEXTURE_DETAIL".into(), opts.texture_detail.clone());

            if !opts.dlss_preset.is_empty() && !opts.dlss_preset.eq_ignore_ascii_case("auto") {
                env.insert("LARP_DLSS_PRESET".into(), opts.dlss_preset.clone());
            }
            // Enforce title_tune safety: never compound LARP_LOD_SCALE when title_profile != "off".
            let title_tune_active = !opts.title_profile.is_empty()
                && !opts.title_profile.eq_ignore_ascii_case("off");
            if !title_tune_active
                && !opts.lod_scale.is_empty()
                && !opts.lod_scale.eq_ignore_ascii_case("default")
            {
                env.insert("LARP_LOD_SCALE".into(), opts.lod_scale.clone());
            }

            if !opts.dsp_reverb {
                env.insert("LARP_DSP_REVERB".into(), "0".into());
            }
            if opts.no_tearing {
                env.insert("LARP_NO_TEARING".into(), "1".into());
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
        }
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
        let opti_wanted = !compile_mode && crate::optiscaler::should_enable_optiscaler(opts);
        let opti_present = crate::optiscaler::detect_optiscaler_proxy(exe_dir).is_some();
        let streamline_sub = find_subdir("streamline");
        let dlss_sub = find_subdir("dlss");

        if let Some(fsr) = find_subdir("fsr") {
            env.insert("LARP_FSR_PATH".into(), fsr.to_string_lossy().to_string());
        }
        if let Some(ref dlss) = dlss_sub {
            env.insert(
                "LARP_DLSS_PATH".into(),
                dlss.to_string_lossy().to_string(),
            );
        } else if let Some(ref sl) = streamline_sub {
            env.insert(
                "LARP_DLSS_PATH".into(),
                sl.to_string_lossy().to_string(),
            );
        }
        // Prioritize explicit `<bin>/streamline` folder for Streamline SDK v2.14+, falling back to `dlss/`.
        if let Some(ref sl) = streamline_sub {
            env.insert(
                "LARP_STREAMLINE_DIR".into(),
                sl.to_string_lossy().to_string(),
            );
        } else if let Some(ref dlss) = dlss_sub {
            env.insert(
                "LARP_STREAMLINE_DIR".into(),
                dlss.to_string_lossy().to_string(),
            );
        }
        let streamline_has_custom_dlls = streamline_sub.as_ref().is_some_and(|dir| {
            fs::read_dir(dir).ok().is_some_and(|mut rd| {
                rd.any(|e| {
                    e.ok().is_some_and(|f| {
                        f.file_name()
                            .to_string_lossy()
                            .to_ascii_lowercase()
                            .ends_with(".dll")
                    })
                })
            })
        });
        let streamline_fg_active = !compile_mode
            && (opts.fg_backend == "streamline"
                || (fg_enabled && opts.frame_generator == "dlss" && opts.mfg_unlocker));
        if (opti_wanted && opti_present) || (streamline_fg_active && streamline_has_custom_dlls) {
            // Allow custom newer Streamline/DLSS/XeFG DLLs when OptiScaler is active OR when
            // Streamline FG backend is selected with custom DLLs installed in `bin\streamline\`.
            env.insert("LARP_STREAMLINE_VERIFY".into(), "0".into());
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

fn launch_process_internal(
    app: AppHandle,
    state: Arc<Mutex<RunningGame>>,
    cfg: &LauncherConfig,
    compile_mode: bool,
    bg_finalize_active: Arc<AtomicBool>,
    pending_close_exit: Arc<AtomicBool>,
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

    let pre_cache = get_cache_status(cfg);
    let is_first_compile = !pre_cache.is_warmed || compile_mode;
    let dev_log_enabled = cfg.launch_options.dev_log;

    let primary_vram = query_gpus().first().map(|g| g.vram_mib).unwrap_or(0);
    let (port_exe, args, env_map) = build_launch_spec(
        &cfg.game_dir,
        &storage_envs,
        port,
        &cfg.launch_options,
        primary_vram,
        is_first_compile,
        compile_mode,
    )?;

    let mut cmd = Command::new(&port_exe);
    let mut disabled_vise: Vec<String> = Vec::new();
    if let Some(dir) = port_exe.parent() {
        disabled_vise = crate::vise::sanitize_vise_conflicts(dir);
        let enable_opti = !compile_mode && crate::optiscaler::should_enable_optiscaler(&cfg.launch_options);
        if enable_opti && crate::optiscaler::detect_optiscaler_proxy(dir).is_none() {
            return Err(format!(
                "Выбран пресет OptiScaler ({}), но dxgi.dll (OptiScaler) не найден в {}. Установите OptiScaler во вкладке «Моды» или выберите пресет без OptiScaler.",
                cfg.launch_options.preset_id,
                dir.display()
            ));
        }
        crate::optiscaler::set_optiscaler_runtime_active(dir, enable_opti);
        if enable_opti {
            crate::optiscaler::sync_optiscaler_before_launch(dir, &cfg.launch_options);
        }
        cmd.current_dir(dir);
    }

    // Set up stdio according to Dev Log & compile_mode rules:
    // - dev_log == false && !compile_mode: no log file, Stdio::null() for both stdout & stderr, no tailer thread.
    // - dev_log == false && compile_mode: no log file, stdout=null, stderr=piped for in-memory progress parsing only.
    // - dev_log == true: shared append log file on disk, stdout & stderr redirected to it, tailer emits game-log (+ progress in compile_mode).
    let log_path_opt: Option<PathBuf> = if dev_log_enabled {
        let logs_dir = if port.id == "analog-port" {
            crate::config::managed_port_dir(cfg, "analog-port").join("logs")
        } else {
            resolve_workshop_root(cfg).join("logs")
        };
        fs::create_dir_all(&logs_dir).map_err(|e| format!("Create logs dir: {e}"))?;
        let stamp = Local::now().format("%Y%m%d-%H%M%S");
        let slug = if compile_mode {
            "compile".to_string()
        } else {
            cfg.launch_options.preset_id.to_ascii_lowercase()
        };
        let log_path = logs_dir.join(format!("rage-workshop-{slug}-{stamp}.log"));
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
        if !disabled_vise.is_empty() {
            let _ = writeln!(
                log_out,
                "[RAGE Workshop] Auto-disabled conflicting/background VISE entries: {}",
                disabled_vise.join(", ")
            );
        }
        if compile_mode {
            let _ = writeln!(
                log_out,
                "[RAGE Workshop] Offline shader & pipeline compilation active (LARP_PRELOAD=1, LARP_PREWARM_COLD=all, LARP_SHADER_CACHE_SYNC=1)."
            );
        } else if is_first_compile {
            let _ = writeln!(
                log_out,
                "[RAGE Workshop] First-launch shader compilation active: shaders & pipelines will compile on this run and auto-pack into shaders.pak / blobs.pak on exit."
            );
        }
        let _ = log_out.flush();
        let log_err = log_out
            .try_clone()
            .map_err(|e| format!("Clone log file handle: {e}"))?;

        cmd.args(&args)
            .envs(&env_map)
            .stdout(Stdio::from(log_out))
            .stderr(Stdio::from(log_err));
        Some(log_path)
    } else if compile_mode {
        cmd.args(&args)
            .envs(&env_map)
            .stdout(Stdio::null())
            .stderr(Stdio::piped());
        None
    } else {
        cmd.args(&args)
            .envs(&env_map)
            .stdout(Stdio::null())
            .stderr(Stdio::null());
        None
    };

    #[cfg(windows)]
    {
        use std::os::windows::process::CommandExt;
        const CREATE_NO_WINDOW: u32 = 0x0800_0000;
        cmd.creation_flags(CREATE_NO_WINDOW);
    }

    let mut child = cmd
        .spawn()
        .map_err(|e| format!("Failed to start {}: {e}", port_exe.display()))?;
    let pid = child.id();
    let piped_stderr = if compile_mode && !dev_log_enabled {
        child.stderr.take()
    } else {
        None
    };

    let started_at = Utc::now().to_rfc3339();
    let started_instant = Instant::now();
    let effective_preset_id = if compile_mode {
        "CompileAllShaders".to_string()
    } else {
        cfg.launch_options.preset_id.clone()
    };
    let log_file_str = log_path_opt
        .as_ref()
        .map(|p| p.to_string_lossy().to_string());

    let cancel_flag = Arc::new(AtomicBool::new(false));
    let status = ProcessStatus {
        running: true,
        pid: Some(pid),
        port_id: Some(port.id.clone()),
        preset_id: Some(effective_preset_id.clone()),
        log_file: log_file_str.clone(),
        started_at: Some(started_at.clone()),
        compile_mode,
    };

    {
        let mut guard = state.lock().map_err(|_| "State lock poisoned".to_string())?;
        guard.child = Some(child);
        guard.pid = Some(pid);
        guard.exit_code = None;
        guard.port_id = Some(port.id.clone());
        guard.preset_id = Some(effective_preset_id);
        guard.log_file = log_file_str;
        guard.started_at = Some(started_at);
        guard.compile_mode = compile_mode;
        guard.cancel_requested = Arc::clone(&cancel_flag);
    }

    if compile_mode {
        let _ = app.emit(
            "task-progress",
            TaskProgressEvent {
                task_id: "compile-all".into(),
                phase: "compiling".into(),
                percent: 1.0,
                message: "Starting full shader & pipeline compilation...".into(),
                speed_mb_s: None,
                done: false,
                error: None,
            },
        );
    }

    let child_exited = Arc::new(AtomicBool::new(false));
    let saw_structured_progress = Arc::new(AtomicBool::new(false));

    // Mode A: Dev Log ON -> 150 ms file tail-reader feeding live UI logs (and compile progress if compile_mode).
    if let Some(tail_path) = log_path_opt {
        let app_c = app.clone();
        let exited_flag = Arc::clone(&child_exited);
        let saw_flag = Arc::clone(&saw_structured_progress);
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
                        if compile_mode {
                            if let Some(ev) = parse_compile_log_line(&line) {
                                emit_compile_event(&app_c, ev, started_instant, &saw_flag);
                            }
                        }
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
                    if compile_mode {
                        if let Some(ev) = parse_compile_log_line(&line) {
                            emit_compile_event(&app_c, ev, started_instant, &saw_flag);
                        }
                    }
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
    } else if let Some(stderr) = piped_stderr {
        // Mode B: compile_mode && !dev_log -> parse stderr in memory ONLY for progress, discard lines!
        let app_c = app.clone();
        let saw_flag = Arc::clone(&saw_structured_progress);
        thread::spawn(move || {
            let reader = BufReader::new(stderr);
            for line in reader.lines().map_while(Result::ok) {
                if let Some(ev) = parse_compile_log_line(&line) {
                    emit_compile_event(&app_c, ev, started_instant, &saw_flag);
                }
            }
        });
    }

    // Mode C: 2-second loose-file polling fallback in compile_mode for older port binaries
    // that do not emit periodic `pipelines: progress` lines.
    if compile_mode {
        let app_p = app.clone();
        let cfg_p = cfg.clone();
        let pre_shaders = pre_cache.loose_shader_files;
        let pre_blobs = pre_cache.loose_blob_files;
        let exited_p = Arc::clone(&child_exited);
        let saw_p = Arc::clone(&saw_structured_progress);
        thread::spawn(move || {
            loop {
                for _ in 0..10 {
                    if exited_p.load(Ordering::Acquire) || saw_p.load(Ordering::Acquire) {
                        return;
                    }
                    thread::sleep(Duration::from_millis(200));
                }
                if exited_p.load(Ordering::Acquire) || saw_p.load(Ordering::Acquire) {
                    return;
                }
                let cur = get_cache_status(&cfg_p);
                let delta_sh = cur.loose_shader_files.saturating_sub(pre_shaders);
                let delta_bl = cur.loose_blob_files.saturating_sub(pre_blobs);
                let delta_total = delta_sh + delta_bl;
                let pct = (4.0 + (delta_total as f64 / 60_000.0) * 84.0).clamp(4.0, 88.0);
                let _ = app_p.emit(
                    "task-progress",
                    TaskProgressEvent {
                        task_id: "compile-all".into(),
                        phase: "compiling".into(),
                        percent: pct,
                        message: if delta_total < 500 {
                            format!(
                                "Компилируются тяжёлые шейдеры ({} файлов), загрузка скоро ускорится...",
                                cur.loose_shader_files + cur.loose_blob_files
                            )
                        } else {
                            format!(
                                "Компиляция шейдеров и пайплайнов... ({} шейдеров, {} пайплайнов)",
                                cur.loose_shader_files, cur.loose_blob_files
                            )
                        },
                        speed_mb_s: None,
                        done: false,
                        error: None,
                    },
                );
            }
        });
    }

    // Watch child exit and automatically pack compiled shaders/pipelines on compile completion
    // or whenever >= 50 new loose shaders/blobs accumulated during gameplay.
    let auto_pack_enabled = is_first_compile || cfg.launch_options.auto_pack_after_compile;
    let exe_for_pack = port_exe.clone();
    let pack_env = storage_env_pairs(cfg);
    let cfg_after = cfg.clone();
    let state_w = state.clone();
    let app_w = app.clone();
    let exited_w = Arc::clone(&child_exited);
    let cancel_w = Arc::clone(&cancel_flag);
    let bg_active_w = Arc::clone(&bg_finalize_active);
    let pending_exit_w = Arc::clone(&pending_close_exit);
    thread::spawn(move || {
        loop {
            thread::sleep(Duration::from_millis(250));
            let exited = {
                let Ok(mut guard) = state_w.lock() else {
                    exited_w.store(true, Ordering::Release);
                    break;
                };
                if guard.pid != Some(pid) {
                    exited_w.store(true, Ordering::Release);
                    break;
                }
                let code_opt = if let Some(code) = guard.exit_code.take() {
                    Some(code)
                } else {
                    guard
                        .child
                        .as_mut()
                        .and_then(|c| c.try_wait().ok().flatten())
                        .map(|s| s.code().unwrap_or(-1))
                };
                if let Some(code) = code_opt {
                    guard.child = None;
                    guard.pid = None;
                    guard.compile_mode = false;
                    Some(code)
                } else {
                    None
                }
            };
            if let Some(code) = exited {
                bg_active_w.store(true, Ordering::SeqCst);
                exited_w.store(true, Ordering::Release);
                let _ = app_w.emit("game-exited", serde_json::json!({ "pid": pid, "code": code }));
                let cancelled = cancel_w.load(Ordering::Acquire);

                if compile_mode {
                    if cancelled {
                        let _ = app_w.emit(
                            "task-progress",
                            TaskProgressEvent {
                                task_id: "compile-all".into(),
                                phase: "cancelled".into(),
                                percent: 0.0,
                                message: "Shader compilation cancelled. Partial loose files kept on disk for resume.".into(),
                                speed_mb_s: None,
                                done: true,
                                error: None,
                            },
                        );
                    } else if code != 0 {
                        let err_msg = format!("Shader compiler exited with code {code}");
                        let _ = app_w.emit(
                            "task-progress",
                            TaskProgressEvent {
                                task_id: "compile-all".into(),
                                phase: "error".into(),
                                percent: 100.0,
                                message: err_msg.clone(),
                                speed_mb_s: None,
                                done: true,
                                error: Some(err_msg),
                            },
                        );
                    } else {
                        let _ = app_w.emit(
                            "task-progress",
                            TaskProgressEvent {
                                task_id: "compile-all".into(),
                                phase: "packing".into(),
                                percent: 95.0,
                                message: "Packing compiled shaders & pipelines into shaders.pak / blobs.pak...".into(),
                                speed_mb_s: None,
                                done: false,
                                error: None,
                            },
                        );
                        match run_larp_subcommand(&exe_for_pack, &["pack-cache"], &pack_env) {
                            Ok(out) => {
                                if dev_log_enabled {
                                    for line in out.lines() {
                                        let _ = app_w.emit("game-log", line.to_string());
                                    }
                                }
                                let final_cache = get_cache_status(&cfg_after);
                                let sh_mb = final_cache.shaders_pak_bytes as f64 / 1_048_576.0;
                                let bl_mb = final_cache.blobs_pak_bytes as f64 / 1_048_576.0;
                                let summary = format!(
                                    "Packed {} shaders ({:.1} MiB shaders.pak) and {} pipelines ({:.1} MiB blobs.pak). Batch 1 ready; any new Batch 2 world PSOs auto-pack after first gameplay.",
                                    final_cache.packed_shader_count,
                                    sh_mb,
                                    final_cache.packed_blob_count,
                                    bl_mb
                                );
                                let _ = app_w.emit(
                                    "task-progress",
                                    TaskProgressEvent {
                                        task_id: "compile-all".into(),
                                        phase: "done".into(),
                                        percent: 100.0,
                                        message: summary.clone(),
                                        speed_mb_s: None,
                                        done: true,
                                        error: None,
                                    },
                                );
                                let _ = app_w.emit(
                                    "cache-packed",
                                    serde_json::json!({ "ok": true, "message": summary }),
                                );
                                crate::diagnostics::record_last_auto_pack_timestamp();
                            }
                            Err(err) => {
                                let _ = app_w.emit(
                                    "task-progress",
                                    TaskProgressEvent {
                                        task_id: "compile-all".into(),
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
                } else if !cancelled && auto_pack_enabled {
                    let post_cache = get_cache_status(&cfg_after);
                    let total_loose = post_cache.loose_shader_files + post_cache.loose_blob_files;
                    if total_loose > 0 {
                        if dev_log_enabled {
                            let _ = app_w.emit(
                                "game-log",
                                format!(
                                    "[RAGE Workshop] Auto-packing compiled cache ({} loose shaders, {} loose blobs)...",
                                    post_cache.loose_shader_files, post_cache.loose_blob_files
                                ),
                            );
                        }
                        let _ = app_w.emit(
                            "task-progress",
                            TaskProgressEvent {
                                task_id: "pack-auto".into(),
                                phase: "packing".into(),
                                percent: 25.0,
                                message: format!(
                                    "Packing {} shaders & {} PSOs into shaders.pak / blobs.pak...",
                                    post_cache.loose_shader_files, post_cache.loose_blob_files
                                ),
                                speed_mb_s: None,
                                done: false,
                                error: None,
                            },
                        );
                        match run_larp_subcommand(&exe_for_pack, &["pack-cache"], &pack_env) {
                            Ok(out) => {
                                if dev_log_enabled {
                                    for line in out.lines() {
                                        let _ = app_w.emit("game-log", line.to_string());
                                    }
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
                                crate::diagnostics::record_last_auto_pack_timestamp();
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
                if !compile_mode && cfg_after.auto_backup {
                    match crate::saves::create_session_auto_backup_if_changed(&cfg_after) {
                        Ok(Some(zip_path)) => {
                            let _ = app_w.emit(
                                "saves-auto-backed-up",
                                serde_json::json!({ "ok": true, "path": zip_path }),
                            );
                        }
                        Ok(None) => {}
                        Err(_) => {}
                    }
                }
                let _ = crate::diagnostics::build_and_persist_health_summary(
                    &cfg_after,
                    None,
                    None,
                    None,
                    None,
                    None,
                );
                bg_active_w.store(false, Ordering::SeqCst);
                if pending_exit_w.load(Ordering::SeqCst) {
                    app_w.exit(0);
                }
                break;
            }
        }
    });

    Ok(status)
}

pub fn launch_game(
    app: AppHandle,
    state: Arc<Mutex<RunningGame>>,
    cfg: &LauncherConfig,
) -> Result<ProcessStatus, String> {
    launch_game_with_bg(
        app,
        state,
        cfg,
        Arc::new(AtomicBool::new(false)),
        Arc::new(AtomicBool::new(false)),
    )
}

pub fn launch_game_with_bg(
    app: AppHandle,
    state: Arc<Mutex<RunningGame>>,
    cfg: &LauncherConfig,
    bg_finalize_active: Arc<AtomicBool>,
    pending_close_exit: Arc<AtomicBool>,
) -> Result<ProcessStatus, String> {
    let compile_mode = cfg.launch_options.preset_id == "CompileAllShaders";
    launch_process_internal(
        app,
        state,
        cfg,
        compile_mode,
        bg_finalize_active,
        pending_close_exit,
    )
}

pub fn launch_shader_compile(
    app: AppHandle,
    state: Arc<Mutex<RunningGame>>,
    cfg: &LauncherConfig,
) -> Result<ProcessStatus, String> {
    launch_shader_compile_with_bg(
        app,
        state,
        cfg,
        Arc::new(AtomicBool::new(false)),
        Arc::new(AtomicBool::new(false)),
    )
}

pub fn launch_shader_compile_with_bg(
    app: AppHandle,
    state: Arc<Mutex<RunningGame>>,
    cfg: &LauncherConfig,
    bg_finalize_active: Arc<AtomicBool>,
    pending_close_exit: Arc<AtomicBool>,
) -> Result<ProcessStatus, String> {
    launch_process_internal(
        app,
        state,
        cfg,
        true,
        bg_finalize_active,
        pending_close_exit,
    )
}

fn terminate_running_child(guard: &mut RunningGame) {
    let Some(pid) = guard.pid else {
        return;
    };
    if let Some(ref mut ch) = guard.child {
        let _ = ch.kill();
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
    // Intentionally do NOT clear `guard.pid` here so the exit watcher thread always
    // observes process termination, emits `game-exited`, and runs auto `pack-cache`
    // (unless `cancel_requested` is set).
}

pub fn stop_game(state: Arc<Mutex<RunningGame>>) -> Result<(), String> {
    let mut guard = state.lock().map_err(|_| "State lock poisoned".to_string())?;
    if guard.pid.is_none() {
        return Ok(());
    }
    if guard.compile_mode {
        guard.cancel_requested.store(true, Ordering::Release);
    }
    terminate_running_child(&mut guard);
    Ok(())
}

pub fn cancel_shader_compile(state: Arc<Mutex<RunningGame>>) -> Result<ProcessStatus, String> {
    let mut guard = state.lock().map_err(|_| "State lock poisoned".to_string())?;
    guard.cancel_requested.store(true, Ordering::Release);
    terminate_running_child(&mut guard);
    Ok(ProcessStatus {
        running: false,
        pid: None,
        port_id: guard.port_id.clone(),
        preset_id: guard.preset_id.clone(),
        log_file: guard.log_file.clone(),
        started_at: guard.started_at.clone(),
        compile_mode: false,
    })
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

pub fn parse_shpk_count(path: &Path) -> u64 {
    let Ok(mut f) = File::open(path) else {
        return 0;
    };
    let mut hdr = [0u8; 12];
    if f.read_exact(&mut hdr).is_err() {
        return 0;
    }
    if &hdr[0..4] != b"SHPK" {
        return 0;
    }
    u32::from_le_bytes([hdr[8], hdr[9], hdr[10], hdr[11]]) as u64
}

pub fn parse_blobs_idx_count(path: &Path) -> u64 {
    let Ok(mut f) = File::open(path) else {
        return 0;
    };
    let Ok(meta) = f.metadata() else {
        return 0;
    };
    let len = meta.len();
    if len < 16 {
        return 0;
    }
    let mut hdr = [0u8; 16];
    if f.read_exact(&mut hdr).is_err() {
        return 0;
    }
    if &hdr[0..8] != b"LPBPIDX1" {
        return 0;
    }
    let by_len = (len - 16) / 48;
    let hdr_count = u64::from_le_bytes([
        hdr[8], hdr[9], hdr[10], hdr[11], hdr[12], hdr[13], hdr[14], hdr[15],
    ]);
    if hdr_count > 0 {
        hdr_count.min(by_len)
    } else {
        by_len
    }
}

fn is_two_hex_dir(name: &str) -> bool {
    name.len() == 2 && name.bytes().all(|b| b.is_ascii_hexdigit())
}

fn is_non_loose_cache_file(name: &str) -> bool {
    let lower = name.to_ascii_lowercase();
    lower == "blobs.idx"
        || lower == "blobs.pak"
        || lower == "shaders.pak"
        || lower.starts_with(".tmp")
        || lower.ends_with(".tmp")
        || lower.ends_with(".pak")
        || lower.ends_with(".idx")
        || lower.ends_with(".next")
}

fn blob_dir_activity_time(dir: &Path) -> SystemTime {
    let mut best = fs::metadata(dir)
        .and_then(|m| m.modified())
        .unwrap_or(SystemTime::UNIX_EPOCH);
    for candidate in [dir.join("blobs.idx"), dir.join("blobs.pak")] {
        if let Ok(t) = fs::metadata(&candidate).and_then(|m| m.modified()) {
            if t > best {
                best = t;
            }
        }
    }
    if let Ok(rd) = fs::read_dir(dir) {
        for sub in rd.flatten() {
            let name = sub.file_name().to_string_lossy().to_string();
            if is_two_hex_dir(&name) {
                if let Ok(t) = sub.metadata().and_then(|m| m.modified()) {
                    if t > best {
                        best = t;
                    }
                }
            }
        }
    }
    best
}

pub fn get_cache_status_at(cache_dir: &Path) -> CacheStatus {
    let shaders_dir = cache_dir.join("shaders");
    let pipelines_dir = cache_dir.join("pipelines");

    let shaders_pak_path = shaders_dir.join("shaders.pak");
    let shaders_pak_bytes = fs::metadata(&shaders_pak_path)
        .map(|m| m.len())
        .unwrap_or(0);
    let packed_shader_count = parse_shpk_count(&shaders_pak_path);

    let mut blobs_pak_bytes = 0u64;
    let mut packed_blob_count = 0u64;
    let mut active_blob_dir: Option<String> = None;
    let mut loose_shader_files = 0u64;
    let mut loose_blob_files = 0u64;
    let mut total_cache_bytes = 0u64;

    if shaders_dir.is_dir() {
        if let Ok(rd) = fs::read_dir(&shaders_dir) {
            for entry in rd.flatten() {
                let path = entry.path();
                let Ok(ft) = entry.file_type() else { continue };
                if ft.is_file() {
                    total_cache_bytes += entry.metadata().map(|m| m.len()).unwrap_or(0);
                } else if ft.is_dir() {
                    let dir_name = entry.file_name().to_string_lossy().to_string();
                    if is_two_hex_dir(&dir_name) {
                        if let Ok(files) = fs::read_dir(&path) {
                            for f in files.flatten() {
                                if f.file_type().is_ok_and(|t| t.is_file()) {
                                    let fname_os = f.file_name();
                                    let fname = fname_os.to_string_lossy();
                                    if !is_non_loose_cache_file(&fname) {
                                        loose_shader_files += 1;
                                    }
                                    total_cache_bytes += f.metadata().map(|m| m.len()).unwrap_or(0);
                                }
                            }
                        }
                    }
                }
            }
        }
    }

    if pipelines_dir.is_dir() {
        // Single-pass scan: sum top-level files, locate the most recently active `blobs-*` dir,
        // and count loose files inside the active dir without traversing 60k+ files twice!
        let mut best_dir: Option<(SystemTime, u64, String, PathBuf)> = None;
        let mut blob_dirs: Vec<PathBuf> = Vec::new();
        if let Ok(rd) = fs::read_dir(&pipelines_dir) {
            for entry in rd.flatten() {
                let path = entry.path();
                let Ok(ft) = entry.file_type() else { continue };
                if ft.is_file() {
                    total_cache_bytes += entry.metadata().map(|m| m.len()).unwrap_or(0);
                    continue;
                }
                if !ft.is_dir() {
                    continue;
                }
                let name = entry.file_name().to_string_lossy().to_string();
                if !name.to_ascii_lowercase().starts_with("blobs") {
                    continue;
                }
                blob_dirs.push(path.clone());
                let mtime = blob_dir_activity_time(&path);
                let idx_count = parse_blobs_idx_count(&path.join("blobs.idx"));
                let replace = match &best_dir {
                    None => true,
                    Some((bt, bc, bn, _)) => {
                        mtime > *bt
                            || (mtime == *bt && idx_count > *bc)
                            || (mtime == *bt && idx_count == *bc && name > *bn)
                    }
                };
                if replace {
                    best_dir = Some((mtime, idx_count, name, path));
                }
            }
        }

        // Add `.pak`/`.idx` sizes for non-active blob dirs cheaply (avoid scanning 256 subdirs of old dirs).
        let active_dir_path = best_dir.as_ref().map(|(_, _, _, p)| p.clone());
        for dir in &blob_dirs {
            if active_dir_path.as_ref() == Some(dir) {
                continue;
            }
            for f in ["blobs.pak", "blobs.idx"] {
                total_cache_bytes += fs::metadata(dir.join(f)).map(|m| m.len()).unwrap_or(0);
            }
        }

        if let Some((_, idx_count, name, active_path)) = best_dir {
            active_blob_dir = Some(name);
            blobs_pak_bytes = fs::metadata(active_path.join("blobs.pak"))
                .map(|m| m.len())
                .unwrap_or(0);
            let idx_bytes = fs::metadata(active_path.join("blobs.idx"))
                .map(|m| m.len())
                .unwrap_or(0);
            total_cache_bytes += blobs_pak_bytes + idx_bytes;
            packed_blob_count = idx_count;

            // Single pass over `<active_blob_dir>/<2-hex>/` for loose count + byte size.
            if let Ok(rd) = fs::read_dir(&active_path) {
                for sub in rd.flatten() {
                    if !sub.file_type().is_ok_and(|t| t.is_dir()) {
                        continue;
                    }
                    let sub_name = sub.file_name().to_string_lossy().to_string();
                    if !is_two_hex_dir(&sub_name) {
                        continue;
                    }
                    if let Ok(files) = fs::read_dir(sub.path()) {
                        for f in files.flatten() {
                            if f.file_type().is_ok_and(|t| t.is_file()) {
                                let fname_os = f.file_name();
                                let fname = fname_os.to_string_lossy();
                                if !is_non_loose_cache_file(&fname) {
                                    loose_blob_files += 1;
                                }
                                total_cache_bytes += f.metadata().map(|m| m.len()).unwrap_or(0);
                            }
                        }
                    }
                }
            }
        }
    }

    let is_warmed = shaders_pak_bytes >= 1_048_576 && packed_blob_count >= 2500;

    CacheStatus {
        cache_dir: cache_dir.to_string_lossy().to_string(),
        shaders_pak_bytes,
        blobs_pak_bytes,
        loose_shader_files,
        loose_blob_files,
        total_cache_bytes,
        packed_shader_count,
        packed_blob_count,
        active_blob_dir,
        is_warmed,
    }
}

pub fn get_cache_status(cfg: &LauncherConfig) -> CacheStatus {
    let cache_dir = resolve_larp_cache_dir(cfg);
    get_cache_status_at(&cache_dir)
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
            pinned_version: None,
            extra_args: "".into(),
            is_builtin: true,
        };
        let mut opts = builtin_presets().remove(0).options;
        opts.console = crate::models::ConsoleModel::SeriesX;

        let (_, args, env) = build_launch_spec(
            &game_dir.to_string_lossy(),
            &[],
            &port,
            &opts,
            7895,
            false,
            false,
        )
        .unwrap();
        assert!(args.contains(&"series-x".to_string()));
        assert!(args.contains(&"--stream-budget".to_string()));
        assert!(args.contains(&"3840".to_string()));
        assert_eq!(env.get("LARP_UPSCALER").map(String::as_str), Some("off"));
        assert_eq!(env.get("LARP_VRS").map(String::as_str), Some("off"));
        assert_eq!(env.get("LARP_TEXTURE_DETAIL").map(String::as_str), Some("full"));
        assert_eq!(env.get("LARP_FRAME_PRIORITY").map(String::as_str), Some("highest"));
        assert_eq!(env.get("LARP_DESCRIPTOR_STRIPES").map(String::as_str), Some("0"));
        assert_eq!(env.get("LARP_TRICKLE_PAUSE_3D").map(String::as_str), Some("1"));
        assert_eq!(env.get("LARP_OPT_HIRES_SLEEP").map(String::as_str), Some("1"));
        assert_eq!(env.get("LARP_FG_BACKEND").map(String::as_str), Some("ngx"));
        assert_eq!(env.get("LARP_MFG_UNLOCKER").map(String::as_str), Some("0"));
        // Dev Log OFF by default -> LARP_LOG=off, NO LARP_HOSTMEM_LOG, NO LARP_CPU_PROFILE
        assert_eq!(env.get("LARP_LOG").map(String::as_str), Some("off"));
        assert!(!env.contains_key("LARP_HOSTMEM_LOG"));
        assert!(!env.contains_key("LARP_CPU_PROFILE"));
        assert!(!env.contains_key("LARP_PRELOAD_THREADS"));
        assert!(!env.contains_key("LARP_PREWARM_COLD"));
        assert!(!env.contains_key("LARP_DATA_DIR"));
        assert!(!env.contains_key("LARP_CACHE_DIR"));

        // Series X with Auto DLSS3x -> 3840 (with or without FG) on 8 GB
        let mut dlss3x = builtin_presets()
            .into_iter()
            .find(|p| p.id == "DLSS3x")
            .unwrap()
            .options;
        dlss3x.console = crate::models::ConsoleModel::SeriesX;
        let (_, args_fg, _) = build_launch_spec(
            &game_dir.to_string_lossy(),
            &[],
            &port,
            &dlss3x,
            7895,
            false,
            false,
        )
        .unwrap();
        assert!(args_fg.contains(&"3840".to_string()));
        dlss3x.frame_gen = "off".into();
        let (_, args_nofg, _) = build_launch_spec(
            &game_dir.to_string_lossy(),
            &[],
            &port,
            &dlss3x,
            7895,
            false,
            false,
        )
        .unwrap();
        assert!(args_nofg.contains(&"3840".to_string()));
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
            pinned_version: None,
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
            false,
            false,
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
            pinned_version: None,
            extra_args: "".into(),
            is_builtin: true,
        };

        // 1. FSR FG / MVFG / Ditto MUST always emit LARP_FG_BACKEND=ngx (never streamline, even if requested or mfg_unlocker=true).
        for gen in ["fsr", "mvfg", "ditto"] {
            let mut opts = builtin_presets().remove(0).options;
            opts.upscaler = "fsr".into();
            opts.upscaler_scale = "ultra quality".into();
            opts.frame_gen = "2x".into();
            opts.frame_generator = gen.into();
            opts.fg_backend = "streamline".into();
            opts.mfg_unlocker = true;
            let (_, _, env) = build_launch_spec(
                &game_dir.to_string_lossy(),
                &[],
                &port,
                &opts,
                7895,
                false,
                false,
            )
            .unwrap();
            assert_eq!(env.get("LARP_FRAME_GENERATOR").map(String::as_str), Some(gen));
            assert_eq!(
                env.get("LARP_FG_BACKEND").map(String::as_str),
                Some("ngx"),
                "LARP_FG_BACKEND must stay ngx for {gen}"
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

        // 2. Vendor-aware FG upscaler safeguard when upscaler=="off":
        // fsr/mvfg -> fsr+native, ditto -> dittosr+native, dlss -> dlss+native.
        for (gen, expected_up) in [
            ("fsr", "fsr"),
            ("mvfg", "fsr"),
            ("ditto", "dittosr"),
            ("dlss", "dlss"),
        ] {
            let mut fg_no_up = builtin_presets().remove(0).options;
            fg_no_up.upscaler = "off".into();
            fg_no_up.upscaler_scale = "quality".into();
            fg_no_up.frame_gen = "3x".into();
            fg_no_up.frame_generator = gen.into();
            fg_no_up.fg_backend = "ngx".into();
            let (_, _, env_fb) = build_launch_spec(
                &game_dir.to_string_lossy(),
                &[],
                &port,
                &fg_no_up,
                7895,
                false,
                false,
            )
            .unwrap();
            assert_eq!(
                env_fb.get("LARP_UPSCALER").map(String::as_str),
                Some(expected_up),
                "FG fallback upscaler for {gen}"
            );
            assert_eq!(
                env_fb.get("LARP_UPSCALER_SCALE").map(String::as_str),
                Some("native")
            );
        }

        // 3. NGX vs Streamline vs MFG Unlocker for DLSS FG:
        let mut dlss_ngx = builtin_presets().remove(0).options;
        dlss_ngx.upscaler = "dlss".into();
        dlss_ngx.frame_gen = "3x".into();
        dlss_ngx.frame_generator = "dlss".into();
        dlss_ngx.fg_backend = "ngx".into();
        dlss_ngx.mfg_unlocker = false;
        let (_, _, env_ngx) = build_launch_spec(
            &game_dir.to_string_lossy(),
            &[],
            &port,
            &dlss_ngx,
            7895,
            false,
            false,
        )
        .unwrap();
        assert_eq!(env_ngx.get("LARP_FG_BACKEND").map(String::as_str), Some("ngx"));
        assert_eq!(env_ngx.get("LARP_MFG_UNLOCKER").map(String::as_str), Some("0"));

        // Enabling mfg_unlocker promotes DLSS FG backend to streamline
        dlss_ngx.mfg_unlocker = true;
        let (_, _, env_mfg) = build_launch_spec(
            &game_dir.to_string_lossy(),
            &[],
            &port,
            &dlss_ngx,
            7895,
            false,
            false,
        )
        .unwrap();
        assert_eq!(env_mfg.get("LARP_FG_BACKEND").map(String::as_str), Some("streamline"));
        assert_eq!(env_mfg.get("LARP_MFG_UNLOCKER").map(String::as_str), Some("1"));

        // Explicit streamline without mfg_unlocker emits streamline + LARP_MFG_UNLOCKER=0
        dlss_ngx.mfg_unlocker = false;
        dlss_ngx.fg_backend = "streamline".into();
        let (_, _, env_sl) = build_launch_spec(
            &game_dir.to_string_lossy(),
            &[],
            &port,
            &dlss_ngx,
            7895,
            false,
            false,
        )
        .unwrap();
        assert_eq!(env_sl.get("LARP_FG_BACKEND").map(String::as_str), Some("streamline"));
        assert_eq!(env_sl.get("LARP_MFG_UNLOCKER").map(String::as_str), Some("0"));

        // 4. Wave 13 controls + title_tune LOD safety:
        let mut wave13 = builtin_presets().remove(0).options;
        wave13.dlss_preset = "K".into();
        wave13.lod_scale = "0.75".into();
        wave13.dsp_reverb = false;
        wave13.no_tearing = true;
        wave13.fast_replace_shaders = true;
        wave13.vrs = "2x2".into();
        wave13.hires_sleep = false;
        wave13.preload_threads = "medium".into();
        let (_, _, env_w13) = build_launch_spec(
            &game_dir.to_string_lossy(),
            &[],
            &port,
            &wave13,
            7895,
            false,
            false,
        )
        .unwrap();
        assert_eq!(env_w13.get("LARP_DLSS_PRESET").map(String::as_str), Some("K"));
        assert_eq!(env_w13.get("LARP_LOD_SCALE").map(String::as_str), Some("0.75"));
        assert_eq!(env_w13.get("LARP_DSP_REVERB").map(String::as_str), Some("0"));
        assert_eq!(env_w13.get("LARP_NO_TEARING").map(String::as_str), Some("1"));
        assert_eq!(env_w13.get("LARP_VRS").map(String::as_str), Some("2x2"));
        assert_eq!(env_w13.get("LARP_OPT_HIRES_SLEEP").map(String::as_str), Some("0"));
        assert_eq!(env_w13.get("LARP_PRELOAD_THREADS").map(String::as_str), Some("medium"));
        assert_eq!(
            env_w13.get("LARP_SHADER_REPLACE").map(String::as_str),
            Some(sr_fast.to_string_lossy().as_ref())
        );

        // When title_profile != "off", LARP_LOD_SCALE must be suppressed!
        wave13.title_profile = "turbo".into();
        let (_, _, env_tt) = build_launch_spec(
            &game_dir.to_string_lossy(),
            &[],
            &port,
            &wave13,
            7895,
            false,
            false,
        )
        .unwrap();
        assert!(!env_tt.contains_key("LARP_LOD_SCALE"));

        // 5. Defaults omit optional Wave 13 env vars and use default shader-replace.
        let defaults = builtin_presets().remove(0).options;
        let (_, _, env_def) = build_launch_spec(
            &game_dir.to_string_lossy(),
            &[],
            &port,
            &defaults,
            7895,
            false,
            false,
        )
        .unwrap();
        assert!(!env_def.contains_key("LARP_DLSS_PRESET"));
        assert!(!env_def.contains_key("LARP_LOD_SCALE"));
        assert!(!env_def.contains_key("LARP_DSP_REVERB"));
        assert!(!env_def.contains_key("LARP_NO_TEARING"));
        assert!(!env_def.contains_key("LARP_PRELOAD_THREADS"));
        assert_eq!(env_def.get("LARP_OPT_HIRES_SLEEP").map(String::as_str), Some("1"));
        assert_eq!(
            env_def.get("LARP_SHADER_REPLACE").map(String::as_str),
            Some(sr_default.to_string_lossy().as_ref())
        );
    }

    #[test]
    fn launch_spec_dev_log_custom_f10_and_compile_mode() {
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
            pinned_version: None,
            extra_args: "".into(),
            is_builtin: true,
        };
        let storage_envs = vec![
            ("LARP_DATA_DIR", dir.path().join("data").to_string_lossy().to_string()),
            ("LARP_CACHE_DIR", dir.path().join("cache").to_string_lossy().to_string()),
        ];

        // 1. Dev Log OFF + normal gameplay (even with cpu_profile=true!):
        let mut dev_off = builtin_presets().remove(0).options;
        dev_off.dev_log = false;
        dev_off.cpu_profile = true;
        let (_, _, env_off) = build_launch_spec(
            &game_dir.to_string_lossy(),
            &storage_envs,
            &port,
            &dev_off,
            7895,
            false,
            false,
        )
        .unwrap();
        assert_eq!(env_off.get("LARP_LOG").map(String::as_str), Some("off"));
        assert!(!env_off.contains_key("LARP_HOSTMEM_LOG"));
        assert!(!env_off.contains_key("LARP_CPU_PROFILE"));

        // 2. Dev Log ON + normal gameplay:
        let mut dev_on = dev_off.clone();
        dev_on.dev_log = true;
        let (_, _, env_on) = build_launch_spec(
            &game_dir.to_string_lossy(),
            &storage_envs,
            &port,
            &dev_on,
            7895,
            true, // first compile
            false,
        )
        .unwrap();
        assert!(!env_on.contains_key("LARP_LOG"));
        assert_eq!(env_on.get("LARP_HOSTMEM_LOG").map(String::as_str), Some("1"));
        assert_eq!(env_on.get("LARP_CPU_PROFILE").map(String::as_str), Some("1"));
        assert_eq!(env_on.get("LARP_PREWARM_COLD").map(String::as_str), Some("all"));

        // 3. Compile mode + Dev Log OFF:
        let mut compile_opts = dev_off.clone();
        compile_opts.console = crate::models::ConsoleModel::SeriesX;
        compile_opts.fast_replace_shaders = true;
        let (_, args_cmp, env_cmp_off) = build_launch_spec(
            &game_dir.to_string_lossy(),
            &storage_envs,
            &port,
            &compile_opts,
            7895,
            true,
            true,
        )
        .unwrap();
        assert!(args_cmp.contains(&"series-x".to_string()));
        assert_eq!(
            env_cmp_off.get("LARP_LOG").map(String::as_str),
            Some("larp_gpu::pipeline::make=info,error")
        );
        assert!(!env_cmp_off.contains_key("LARP_HOSTMEM_LOG"));
        assert!(!env_cmp_off.contains_key("LARP_CPU_PROFILE"));
        assert_eq!(env_cmp_off.get("LARP_PRELOAD").map(String::as_str), Some("1"));
        assert_eq!(env_cmp_off.get("LARP_PREWARM_COLD").map(String::as_str), Some("all"));
        assert_eq!(env_cmp_off.get("LARP_SHADER_CACHE_SYNC").map(String::as_str), Some("1"));
        assert_eq!(env_cmp_off.get("LARP_PRELOAD_FLUSH_S").map(String::as_str), Some("300"));
        assert_eq!(env_cmp_off.get("LARP_SKIP_INTRO").map(String::as_str), Some("1"));
        assert_eq!(env_cmp_off.get("LARP_NO_ADVISOR").map(String::as_str), Some("1"));
        assert_eq!(env_cmp_off.get("LARP_NO_MODS").map(String::as_str), Some("1"));
        assert_eq!(
            env_cmp_off.get("LARP_SHADER_REPLACE").map(String::as_str),
            Some(sr_fast.to_string_lossy().as_ref())
        );
        assert!(env_cmp_off.contains_key("LARP_CACHE_DIR"));
        assert!(env_cmp_off.contains_key("LARP_DATA_DIR"));

        // 4. Compile mode + Dev Log ON:
        compile_opts.dev_log = true;
        let (_, _, env_cmp_on) = build_launch_spec(
            &game_dir.to_string_lossy(),
            &storage_envs,
            &port,
            &compile_opts,
            7895,
            true,
            true,
        )
        .unwrap();
        assert!(!env_cmp_on.contains_key("LARP_LOG"));
        assert_eq!(env_cmp_on.get("LARP_HOSTMEM_LOG").map(String::as_str), Some("1"));

        // 5. CustomF10 omits all locked graphics/upscaler/FG/audio/controls env vars AND --stream-budget:
        let mut f10_opts = builtin_presets()
            .into_iter()
            .find(|p| p.id == "CustomF10")
            .unwrap()
            .options;
        f10_opts.dsp_reverb = false;
        f10_opts.no_tearing = true;
        f10_opts.controls = "mnk".into();
        assert!(f10_opts.custom_f10_mode);
        let (_, args_f10, env_f10) = build_launch_spec(
            &game_dir.to_string_lossy(),
            &storage_envs,
            &port,
            &f10_opts,
            7895,
            false,
            false,
        )
        .unwrap();
        assert!(
            !args_f10.contains(&"--stream-budget".to_string()),
            "CustomF10 must omit --stream-budget"
        );
        for omitted in [
            "LARP_RESOLUTION",
            "LARP_FRAME_RATE",
            "LARP_UPSCALER",
            "LARP_UPSCALER_SCALE",
            "LARP_FRAME_GENERATION",
            "LARP_FRAME_GENERATOR",
            "LARP_FG_BACKEND",
            "LARP_MFG_UNLOCKER",
            "LARP_REFLEX",
            "LARP_VRS",
            "LARP_TITLE_PROFILE",
            "LARP_TEXTURE_DETAIL",
            "LARP_LOD_SCALE",
            "LARP_DSP_REVERB",
            "LARP_NO_TEARING",
            "LARP_CONTROLS",
        ] {
            assert!(
                !env_f10.contains_key(omitted),
                "CustomF10 must omit {omitted}"
            );
        }
        assert_eq!(env_f10.get("LARP_OPT_HIRES_SLEEP").map(String::as_str), Some("1"));
        assert_eq!(env_f10.get("LARP_LOG").map(String::as_str), Some("off"));

        // 6. Streamline FG backend with custom DLLs in bin\streamline\ injects LARP_STREAMLINE_VERIFY=0 even without OptiScaler:
        let sl_dir = port_dir.join("streamline");
        fs::create_dir_all(&sl_dir).unwrap();
        fs::write(sl_dir.join("sl.interposer.dll"), b"MZ").unwrap();
        let sl_preset = builtin_presets()
            .into_iter()
            .find(|p| p.id == "GpuStutterFreeBoost")
            .unwrap()
            .options;
        let (_, _, env_sl_verify) = build_launch_spec(
            &game_dir.to_string_lossy(),
            &storage_envs,
            &port,
            &sl_preset,
            7895,
            false,
            false,
        )
        .unwrap();
        assert_eq!(
            env_sl_verify.get("LARP_STREAMLINE_VERIFY").map(String::as_str),
            Some("0")
        );
    }

    #[test]
    fn cache_status_parses_shpk_lpbpidx1_active_blob_dir_and_auto_pack_delta() {
        let dir = tempfile::tempdir().unwrap();
        let cache = dir.path();
        let shaders_dir = cache.join("shaders");
        let pipelines_dir = cache.join("pipelines");
        fs::create_dir_all(shaders_dir.join("ab")).unwrap();
        fs::create_dir_all(shaders_dir.join("nothex")).unwrap();

        // Write valid SHPK header with 4,123 shaders + >= 1 MiB size
        let mut shpk = vec![0u8; 1_048_576 + 128];
        shpk[0..4].copy_from_slice(b"SHPK");
        shpk[4..8].copy_from_slice(&1u32.to_le_bytes());
        shpk[8..12].copy_from_slice(&4123u32.to_le_bytes());
        fs::write(shaders_dir.join("shaders.pak"), &shpk).unwrap();
        // Real loose shaders vs ignored tmp/non-2-hex files
        fs::write(shaders_dir.join("ab").join("001122"), b"sh1").unwrap();
        fs::write(shaders_dir.join("ab").join("334455"), b"sh2").unwrap();
        fs::write(shaders_dir.join("ab").join(".tmp-123-1"), b"tmp").unwrap();
        fs::write(shaders_dir.join("ab").join("foo.tmp"), b"tmp").unwrap();
        fs::write(shaders_dir.join("nothex").join("ignored"), b"no").unwrap();

        // Older blobs dir with 500 entries
        let old_dir = pipelines_dir.join("blobs-windows-v1-old");
        fs::create_dir_all(old_dir.join("01")).unwrap();
        let mut old_idx = Vec::with_capacity(16 + 500 * 48);
        old_idx.extend_from_slice(b"LPBPIDX1");
        old_idx.extend_from_slice(&500u64.to_le_bytes());
        old_idx.resize(16 + 500 * 48, 0);
        fs::write(old_dir.join("blobs.idx"), &old_idx).unwrap();
        fs::write(old_dir.join("blobs.pak"), vec![0u8; 1024]).unwrap();

        // Sleep briefly so new_dir has strictly newer mtime
        thread::sleep(Duration::from_millis(30));

        // Active newer blobs dir with 3,000 entries (>= 2500 -> is_warmed == true)
        let new_dir = pipelines_dir.join("blobs-windows-v1-sdk621-new");
        fs::create_dir_all(new_dir.join("fe")).unwrap();
        let mut new_idx = Vec::with_capacity(16 + 3000 * 48);
        new_idx.extend_from_slice(b"LPBPIDX1");
        new_idx.extend_from_slice(&3000u64.to_le_bytes());
        new_idx.resize(16 + 3000 * 48, 0);
        fs::write(new_dir.join("blobs.idx"), &new_idx).unwrap();
        fs::write(new_dir.join("blobs.pak"), vec![0u8; 8192]).unwrap();
        fs::write(new_dir.join("fe").join("deadbeef"), b"blob1").unwrap();
        fs::write(new_dir.join("fe").join("cafebabe"), b"blob2").unwrap();
        fs::write(new_dir.join("fe").join("partial.tmp"), b"tmp").unwrap();

        let status = get_cache_status_at(cache);
        assert_eq!(status.packed_shader_count, 4123);
        assert_eq!(status.packed_blob_count, 3000);
        assert_eq!(status.blobs_pak_bytes, 8192);
        assert_eq!(status.loose_shader_files, 2);
        assert_eq!(status.loose_blob_files, 2);
        assert_eq!(
            status.active_blob_dir.as_deref(),
            Some("blobs-windows-v1-sdk621-new")
        );
        assert!(status.is_warmed);

        // Fewer than 2500 blobs -> NOT warmed
        let mut small_idx = Vec::with_capacity(16 + 100 * 48);
        small_idx.extend_from_slice(b"LPBPIDX1");
        small_idx.extend_from_slice(&100u64.to_le_bytes());
        small_idx.resize(16 + 100 * 48, 0);
        fs::write(new_dir.join("blobs.idx"), &small_idx).unwrap();
        let cold = get_cache_status_at(cache);
        assert_eq!(cold.packed_blob_count, 100);
        assert!(!cold.is_warmed);

        // Invalid magic returns 0
        fs::write(shaders_dir.join("shaders.pak"), b"BAD!00001234").unwrap();
        fs::write(new_dir.join("blobs.idx"), b"BADMAGIC00000000").unwrap();
        let bad = get_cache_status_at(cache);
        assert_eq!(bad.packed_shader_count, 0);
        assert_eq!(bad.packed_blob_count, 0);
        assert!(!bad.is_warmed);

        // Delta auto-pack rule: unchanged large loose count does NOT trigger, delta >= 50 DOES trigger
        let pre = CacheStatus {
            cache_dir: String::new(),
            shaders_pak_bytes: 2_000_000,
            blobs_pak_bytes: 2_000_000,
            loose_shader_files: 500,
            loose_blob_files: 1000,
            total_cache_bytes: 0,
            packed_shader_count: 4000,
            packed_blob_count: 5000,
            active_blob_dir: None,
            is_warmed: true,
        };
        let mut post_same = pre.clone();
        post_same.loose_shader_files += 10;
        post_same.loose_blob_files += 39;
        assert!(!should_auto_pack(&pre, &post_same, false));
        post_same.loose_blob_files += 1; // total delta == 50
        assert!(should_auto_pack(&pre, &post_same, false));
        // First compile packs if ANY loose files exist
        let mut post_first = pre.clone();
        post_first.loose_shader_files = 1;
        post_first.loose_blob_files = 0;
        assert!(should_auto_pack(&pre, &post_first, true));
    }

    #[test]
    fn compile_progress_line_parser_handles_progress_flushing_and_done() {
        let line = "\x1b[32m2026-12-09T03:00:01Z  INFO\x1b[0m larp_gpu::pipeline::make: pipelines: progress made=15234 total=60619 compiled=15000 loaded=234 blobs_queued=88";
        assert_eq!(
            parse_compile_log_line(line),
            Some(CompileLogEvent::Progress {
                made: 15234,
                total: 60619,
                compiled: 15000,
                loaded: 234,
                blobs_queued: 88,
            })
        );

        let flush = "INFO larp_gpu::pipeline::make: pipelines: every queued one is made, the title gets its input";
        assert_eq!(
            parse_compile_log_line(flush),
            Some(CompileLogEvent::Flushing)
        );

        let done = "INFO larp_gpu::pipeline::make: pipelines: preload done, leaving made=60619 blobs_not_written=0";
        assert_eq!(
            parse_compile_log_line(done),
            Some(CompileLogEvent::PreloadDone { made: Some(60619) })
        );

        assert_eq!(parse_compile_log_line("INFO unrelated log line"), None);
    }
}
