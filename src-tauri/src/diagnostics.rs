use std::fs;
use std::path::{Path, PathBuf};
use std::time::Duration;

use chrono::Utc;
use sysinfo::System;
use tauri::{AppHandle, Emitter};

use crate::config::{
    app_config_dir, detect_local_game_dirs, detect_local_port_exes, infer_shader_replace_dir,
};
use crate::models::{
    GpuInfo, IntegrityCheckItem, IntegrityReport, LauncherConfig, NvProfileStatus, ScanResult,
    SystemDiagnostics, TaskProgressEvent, WorkshopHealthSummary,
};
use crate::runner::{check_nv_profile_sync, recommended_nv_heap_mb};

fn vendor_name(id: u32) -> String {
    match id {
        0x10DE => "NVIDIA".into(),
        0x1002 => "AMD".into(),
        0x8086 => "Intel".into(),
        0x1414 => "Microsoft".into(),
        _ => format!("0x{id:04X}"),
    }
}

#[cfg(windows)]
pub fn query_gpus() -> Vec<GpuInfo> {
    use windows::Win32::Graphics::Direct3D::D3D_FEATURE_LEVEL_12_0;
    use windows::Win32::Graphics::Direct3D12::{D3D12CreateDevice, ID3D12Device};
    use windows::Win32::Graphics::Dxgi::{
        CreateDXGIFactory1, DXGI_ADAPTER_FLAG_SOFTWARE, IDXGIFactory1,
    };

    let mut result = Vec::new();
    let factory: IDXGIFactory1 = match unsafe { CreateDXGIFactory1() } {
        Ok(f) => f,
        Err(_) => return result,
    };

    let mut index = 0u32;
    while let Ok(adapter) = unsafe { factory.EnumAdapters1(index) } {
        index += 1;
        let Ok(desc) = (unsafe { adapter.GetDesc1() }) else {
            continue;
        };
        if (desc.Flags & DXGI_ADAPTER_FLAG_SOFTWARE.0 as u32) != 0 {
            continue;
        }
        let end = desc
            .Description
            .iter()
            .position(|&c| c == 0)
            .unwrap_or(desc.Description.len());
        let name = String::from_utf16_lossy(&desc.Description[..end]).trim().to_string();
        let vram_mib = (desc.DedicatedVideoMemory as u64) >> 20;
        let mut device: Option<ID3D12Device> = None;
        let dx12_supported =
            unsafe { D3D12CreateDevice(&adapter, D3D_FEATURE_LEVEL_12_0, &mut device) }.is_ok();
        result.push(GpuInfo {
            name,
            vram_mib,
            vendor_id: desc.VendorId,
            vendor_name: vendor_name(desc.VendorId),
            dx12_supported,
        });
    }
    // Sort discrete/highest-VRAM GPUs first.
    result.sort_by(|a, b| b.vram_mib.cmp(&a.vram_mib));
    result
}

#[cfg(not(windows))]
pub fn query_gpus() -> Vec<GpuInfo> {
    Vec::new()
}

pub async fn run_diagnostics(cfg: &LauncherConfig) -> SystemDiagnostics {
    let gpus = query_gpus();
    let primary_gpu = gpus.first().cloned();

    let mut sys = System::new();
    sys.refresh_cpu_list(sysinfo::CpuRefreshKind::everything());
    sys.refresh_memory();

    let cpu_brand = sys
        .cpus()
        .first()
        .map(|c| c.brand().trim().to_string())
        .filter(|s| !s.is_empty())
        .unwrap_or_else(|| "Unknown CPU".into());
    let physical_cores = sys.physical_core_count().unwrap_or(0);
    let logical_cores = sys.cpus().len();
    let ram_gib = (sys.total_memory() as f64) / (1024.0 * 1024.0 * 1024.0);
    let os_version = format!(
        "{} {}",
        System::name().unwrap_or_else(|| "Windows".into()),
        System::os_version().unwrap_or_default()
    )
    .trim()
    .to_string();

    // Real GitHub API reachability probe
    let client = reqwest::Client::builder()
        .timeout(Duration::from_secs(5))
        .user_agent("RAGE-Workshop/1.0")
        .build();
    let (github_reachable, github_status) = match client {
        Ok(c) => match c.get("https://api.github.com/rate_limit").send().await {
            Ok(resp) => {
                let code = resp.status();
                (
                    code.is_success() || code.as_u16() == 403,
                    format!("HTTP {}", code.as_u16()),
                )
            }
            Err(e) => (false, format!("Offline ({e})")),
        },
        Err(e) => (false, format!("Client error: {e}")),
    };

    let active_exe = cfg
        .ports
        .iter()
        .find(|p| p.id == cfg.active_port_id)
        .map(|p| p.exe_path.clone())
        .unwrap_or_default();
    let is_nvidia = primary_gpu.as_ref().is_some_and(|g| g.vendor_id == 0x10DE);
    let primary_vram = primary_gpu.as_ref().map(|g| g.vram_mib).unwrap_or(0);
    let nv_shader_heap_status: Option<NvProfileStatus> = if is_nvidia && !active_exe.is_empty() {
        Some(check_nv_profile_sync(&active_exe, is_nvidia, primary_vram))
    } else if is_nvidia {
        Some(NvProfileStatus {
            available: false,
            is_nvidia: true,
            ok: false,
            current_mb: None,
            recommended_mb: recommended_nv_heap_mb(primary_vram),
            vram_mib: primary_vram,
            status_kind: "too_low".into(),
            raw_output: "Port executable not configured yet".into(),
        })
    } else {
        None
    };

    SystemDiagnostics {
        gpus,
        primary_gpu,
        cpu_brand,
        physical_cores,
        logical_cores,
        ram_gib: (ram_gib * 10.0).round() / 10.0,
        os_version,
        github_reachable,
        github_status,
        nv_shader_heap_status,
        detected_game_paths: detect_local_game_dirs(),
        detected_port_exes: detect_local_port_exes(),
    }
}

#[cfg(windows)]
fn fixed_drives() -> Vec<PathBuf> {
    use windows::core::PCWSTR;
    use windows::Win32::Storage::FileSystem::{GetDriveTypeW, GetLogicalDrives};

    const DRIVE_FIXED: u32 = 3;
    let mask = unsafe { GetLogicalDrives() };
    let mut drives = Vec::new();
    for i in 0..26u32 {
        if (mask & (1 << i)) == 0 {
            continue;
        }
        let letter = (b'A' + i as u8) as char;
        let root_str = format!("{letter}:\\");
        let wide: Vec<u16> = root_str.encode_utf16().chain(std::iter::once(0)).collect();
        let kind = unsafe { GetDriveTypeW(PCWSTR(wide.as_ptr())) };
        if kind == DRIVE_FIXED {
            drives.push(PathBuf::from(root_str));
        }
    }
    drives
}

#[cfg(not(windows))]
fn fixed_drives() -> Vec<PathBuf> {
    Vec::new()
}

fn should_skip_dir(name: &str) -> bool {
    let lower = name.to_ascii_lowercase();
    matches!(
        lower.as_str(),
        "windows"
            | "$recycle.bin"
            | "system volume information"
            | "programdata"
            | "node_modules"
            | ".git"
            | "appdata"
            | "recovery"
            | "perflogs"
            | "intel"
            | "nvidia"
            | "amd"
            | "msocache"
            | "temp"
            | "cache"
    )
}

pub fn scan_drives_for_game(app: &AppHandle, task_id: &str) -> ScanResult {
    let drives = fixed_drives();
    let total_drives = drives.len().max(1);
    let mut game_dirs = Vec::new();
    let mut port_exes = Vec::new();
    let mut scanned_dirs = 0u64;

    let emit = |pct: f64, msg: String, done: bool| {
        let _ = app.emit(
            "task-progress",
            TaskProgressEvent {
                task_id: task_id.to_string(),
                phase: "scan".into(),
                percent: pct.clamp(0.0, 100.0),
                message: msg,
                speed_mb_s: None,
                done,
                error: None,
            },
        );
    };

    emit(2.0, format!("Scanning {} drive(s)...", drives.len()), false);

    for (idx, drive) in drives.iter().enumerate() {
        let base_pct = (idx as f64 / total_drives as f64) * 95.0;
        emit(
            base_pct + 2.0,
            format!("Scanning {} ...", drive.display()),
            false,
        );

        let walker = walkdir::WalkDir::new(drive)
            .max_depth(4)
            .follow_links(false)
            .into_iter()
            .filter_entry(|e| {
                if e.depth() == 0 {
                    return true;
                }
                if e.file_type().is_dir() {
                    let name = e.file_name().to_string_lossy();
                    return !should_skip_dir(&name);
                }
                true
            });

        for entry in walker.flatten() {
            if entry.file_type().is_dir() {
                scanned_dirs += 1;
                if scanned_dirs.is_multiple_of(250) {
                    emit(
                        (base_pct + (idx as f64 * 0.1) + 5.0).min(96.0),
                        format!("{} ({} folders checked)", drive.display(), scanned_dirs),
                        false,
                    );
                }
                continue;
            }
            if !entry.file_type().is_file() {
                continue;
            }
            let fname = entry.file_name().to_string_lossy();
            if fname.eq_ignore_ascii_case("game_scarlett_master.exe") {
                if let Some(parent) = entry.path().parent() {
                    let s = parent.to_string_lossy().to_string();
                    if !game_dirs.iter().any(|x: &String| x.eq_ignore_ascii_case(&s)) {
                        game_dirs.push(s);
                    }
                }
            } else if fname.eq_ignore_ascii_case("rage-workshop-port.exe")
                || fname.eq_ignore_ascii_case("larp.exe")
            {
                let s = entry.path().to_string_lossy().to_string();
                if !port_exes.iter().any(|x: &String| x.eq_ignore_ascii_case(&s)) {
                    if fname.eq_ignore_ascii_case("rage-workshop-port.exe") {
                        port_exes.insert(0, s);
                    } else {
                        port_exes.push(s);
                    }
                }
            }
        }
    }

    emit(
        100.0,
        format!(
            "Found {} game folder(s), {} port binary(ies)",
            game_dirs.len(),
            port_exes.len()
        ),
        true,
    );

    ScanResult {
        game_dirs,
        port_exes,
        scanned_dirs,
    }
}

pub fn check_integrity(cfg: &LauncherConfig) -> IntegrityReport {
    let mut items = Vec::new();
    let active_port = cfg.ports.iter().find(|p| p.id == cfg.active_port_id);

    // 1. Game executable
    let game_exe = PathBuf::from(&cfg.game_dir).join("game_scarlett_master.exe");
    let game_ok = !cfg.game_dir.trim().is_empty() && game_exe.is_file();
    items.push(IntegrityCheckItem {
        id: "game_exe".into(),
        label_ru: "Исполняемый файл игры (game_scarlett_master.exe)".into(),
        label_en: "Game executable (game_scarlett_master.exe)".into(),
        ok: game_ok,
        detail: if game_ok {
            let sz = fs::metadata(&game_exe).map(|m| m.len()).unwrap_or(0);
            format!("{} ({:.1} MB)", game_exe.display(), sz as f64 / 1_048_576.0)
        } else {
            "Not found — select GTA 6 folder in settings/wizard".into()
        },
        severity: if game_ok { "ok" } else { "error" }.into(),
    });

    // 2. Port executable
    let port_exe_str = active_port.map(|p| p.exe_path.clone()).unwrap_or_default();
    let port_exe = PathBuf::from(&port_exe_str);
    let port_ok = !port_exe_str.trim().is_empty() && port_exe.is_file();
    items.push(IntegrityCheckItem {
        id: "port_exe".into(),
        label_ru: "Бинарник активного порта (larp.exe)".into(),
        label_en: "Active port binary (larp.exe)".into(),
        ok: port_ok,
        detail: if port_ok {
            let sz = fs::metadata(&port_exe).map(|m| m.len()).unwrap_or(0);
            format!("{} ({:.2} MB)", port_exe.display(), sz as f64 / 1_048_576.0)
        } else {
            "Executable path not set or missing".into()
        },
        severity: if port_ok { "ok" } else { "error" }.into(),
    });

    // 3. D3D12 Agility SDK beside port binary
    let d3d12_core = port_exe
        .parent()
        .map(|d| d.join("D3D12").join("D3D12Core.dll"));
    let agility_ok = d3d12_core.as_ref().is_some_and(|p| p.is_file());
    items.push(IntegrityCheckItem {
        id: "agility_sdk".into(),
        label_ru: "DirectX 12 Agility SDK (D3D12Core.dll)".into(),
        label_en: "DirectX 12 Agility SDK (D3D12Core.dll)".into(),
        ok: agility_ok,
        detail: if agility_ok {
            d3d12_core.unwrap().to_string_lossy().to_string()
        } else {
            "D3D12\\D3D12Core.dll not found beside port exe".into()
        },
        severity: if agility_ok { "ok" } else { "warn" }.into(),
    });

    // 4. Shader replacements (.dxil)
    let sr_dir_str = active_port
        .map(|p| {
            if !p.shader_replace_dir.trim().is_empty() {
                p.shader_replace_dir.clone()
            } else if port_ok {
                infer_shader_replace_dir(&port_exe)
            } else {
                String::new()
            }
        })
        .unwrap_or_default();
    let dxil_count = if !sr_dir_str.is_empty() && Path::new(&sr_dir_str).is_dir() {
        fs::read_dir(&sr_dir_str)
            .map(|rd| {
                rd.flatten()
                    .filter(|e| {
                        e.path()
                            .extension()
                            .and_then(|s| s.to_str())
                            .is_some_and(|ext| ext.eq_ignore_ascii_case("dxil"))
                    })
                    .count()
            })
            .unwrap_or(0)
    } else {
        0
    };
    let sr_ok = dxil_count > 0;
    items.push(IntegrityCheckItem {
        id: "shader_replace".into(),
        label_ru: "Шейдерные замены (shader-replace/*.dxil)".into(),
        label_en: "Shader replacements (shader-replace/*.dxil)".into(),
        ok: sr_ok,
        detail: if sr_ok {
            format!("{dxil_count} .dxil files in {sr_dir_str}")
        } else {
            "No .dxil replacement directory detected".into()
        },
        severity: if sr_ok { "ok" } else { "warn" }.into(),
    });

    // 5. Packed shader & pipeline cache
    let cache = crate::runner::get_cache_status(cfg);
    let cache_ok = cache.is_warmed;
    items.push(IntegrityCheckItem {
        id: "shader_cache".into(),
        label_ru: "Упакованный кэш шейдеров и пайплайнов (shaders.pak + blobs.pak)".into(),
        label_en: "Packed shader & pipeline cache (shaders.pak + blobs.pak)".into(),
        ok: cache_ok,
        detail: if cache_ok {
            format!(
                "{} shaders ({:.1} MiB), {} pipelines ({:.1} MiB) — {}",
                cache.packed_shader_count,
                cache.shaders_pak_bytes as f64 / 1_048_576.0,
                cache.packed_blob_count,
                cache.blobs_pak_bytes as f64 / 1_048_576.0,
                cache.cache_dir
            )
        } else {
            format!(
                "Not warmed yet ({} shaders, {} pipelines in {}) — run Compile All Shaders or pack-cache",
                cache.packed_shader_count,
                cache.packed_blob_count,
                cache.cache_dir
            )
        },
        severity: if cache_ok { "ok" } else { "warn" }.into(),
    });

    // 6. NVIDIA Shader Heap check (when NVIDIA GPU present)
    let gpus = query_gpus();
    let primary_gpu = gpus.first();
    let is_nvidia = primary_gpu.is_some_and(|g| g.vendor_id == 0x10DE);
    let vram_mib = primary_gpu.map(|g| g.vram_mib).unwrap_or(0);
    if is_nvidia && port_ok {
        let nv = check_nv_profile_sync(&port_exe_str, true, vram_mib);
        let rec = nv.recommended_mb;
        items.push(IntegrityCheckItem {
            id: "nv_shader_heap".into(),
            label_ru: format!("NVIDIA Shader Heap ({rec} MiB профиль драйвера)"),
            label_en: format!("NVIDIA Shader Heap ({rec} MiB driver profile)"),
            ok: nv.ok,
            detail: nv.raw_output,
            severity: if nv.ok { "ok" } else { "warn" }.into(),
        });
    }

    // 7. OptiScaler + Intel XeFG + Streamline / DLSS check
    let up_stack = crate::optiscaler::get_upscaler_stack_status(cfg);
    items.push(IntegrityCheckItem {
        id: "optiscaler".into(),
        label_ru: "OptiScaler + Intel XeFG (dxgi.dll + libxess_fg.dll)".into(),
        label_en: "OptiScaler + Intel XeFG (dxgi.dll + libxess_fg.dll)".into(),
        ok: up_stack.optiscaler_installed,
        detail: if up_stack.optiscaler_installed {
            format!(
                "{} ({}), XeFG={}, FG={} -> {}",
                up_stack.optiscaler_proxy_name.as_deref().unwrap_or("dxgi.dll"),
                up_stack.optiscaler_version.as_deref().unwrap_or("installed"),
                up_stack.xefg_ready,
                up_stack.fg_input.as_deref().unwrap_or("auto"),
                up_stack.fg_output.as_deref().unwrap_or("auto")
            )
        } else {
            "OptiScaler not installed yet (optional — install in Mods tab)".into()
        },
        severity: if up_stack.optiscaler_installed { "ok" } else { "warn" }.into(),
    });
    items.push(IntegrityCheckItem {
        id: "streamline_dlss".into(),
        label_ru: "Streamline + NVIDIA DLSS / DLSS-G (streamline\\*.dll)".into(),
        label_en: "Streamline + NVIDIA DLSS / DLSS-G (streamline\\*.dll)".into(),
        ok: up_stack.streamline_ready,
        detail: format!(
            "DLLs: {} | Streamline={} | DLSS={} | DLSS-G={}",
            up_stack.streamline_dll_count,
            up_stack.streamline_version.as_deref().unwrap_or("—"),
            up_stack.dlss_version.as_deref().unwrap_or("—"),
            up_stack.dlssg_version.as_deref().unwrap_or("—"),
        ),
        severity: if up_stack.streamline_ready { "ok" } else { "warn" }.into(),
    });

    // 8. VISE Trainer (real filenames: xinput1_4.dll, vise_core.dll, profiles/1.0.2.1.json, plugins/vise-menu.asi, vise.ini)
    let (vise_inst, vise_ok, vise_missing) = port_exe
        .parent()
        .map(crate::vise::check_vise_integrity)
        .unwrap_or((false, false, Vec::new()));
    items.push(IntegrityCheckItem {
        id: "vise_trainer".into(),
        label_ru: "Трейнер VISE".into(),
        label_en: "VISE Trainer".into(),
        ok: vise_inst && vise_ok,
        detail: if vise_inst && vise_ok {
            "Установлен и целостен (xinput1_4.dll, vise_core.dll, profiles/, plugins/vise-menu.asi)".into()
        } else if vise_inst && !vise_ok {
            format!(
                "Повреждён / Неполная установка — отсутствуют: {}",
                vise_missing.join(", ")
            )
        } else {
            "Не установлен (по желанию во вкладке Моды)".into()
        },
        severity: if vise_inst && !vise_ok {
            "warn"
        } else if vise_ok {
            "ok"
        } else {
            "warn"
        }
        .into(),
    });

    // 9. Russian Dub (MGV Dub) & backup verification
    let dub_ctl = crate::ru_dub::RuDubControl::default();
    let dub = crate::ru_dub::get_ru_dub_status(cfg, &dub_ctl);
    let patched_cnt = dub.targets.iter().filter(|t| t.patched).count();
    let existing_cnt = dub.targets.iter().filter(|t| t.exists_in_game).count();
    items.push(IntegrityCheckItem {
        id: "ru_dub".into(),
        label_ru: "Русская озвучка (MGV Dub) и резервная копия".into(),
        label_en: "Russian Dub (MGV Dub) & Backup".into(),
        ok: dub.installed && dub.has_backup,
        detail: format!(
            "Файлов игры найдено: {existing_cnt}/{} | Патч: {patched_cnt}/{} | Бэкап: {}",
            dub.targets.len(),
            dub.targets.len(),
            if dub.has_backup { "есть" } else { "нет" }
        ),
        severity: if dub.installed || existing_cnt == dub.targets.len() {
            "ok"
        } else {
            "warn"
        }
        .into(),
    });

    // 10. User Mods (.asi / .dll)
    let mod_dirs = crate::mods::mod_search_dirs(cfg);
    let mod_entries = crate::mods::list_mods_in_dirs(&mod_dirs);
    let enabled_mods = mod_entries.iter().filter(|m| m.enabled).count();
    items.push(IntegrityCheckItem {
        id: "mods_active".into(),
        label_ru: "Моды (.asi / .dll)".into(),
        label_en: "Mods (.asi / .dll)".into(),
        ok: true,
        detail: format!(
            "Активно: {enabled_mods} из {} ({} папок)",
            mod_entries.len(),
            mod_dirs.len()
        ),
        severity: "ok".into(),
    });

    // 11. Saves & Backups
    let saves_ov = crate::saves::get_saves_overview(cfg);
    items.push(IntegrityCheckItem {
        id: "saves_backup".into(),
        label_ru: "Сохранения и резервные копии".into(),
        label_en: "Saves & Backups".into(),
        ok: saves_ov.exists && !saves_ov.backups.is_empty(),
        detail: format!(
            "Слотов: {} ({} файлов) | Бэкапов: {} | Последнее изменение: {}",
            saves_ov.container_count,
            saves_ov.file_count,
            saves_ov.backups.len(),
            saves_ov.modified_at.as_deref().unwrap_or("нет")
        ),
        severity: if saves_ov.exists { "ok" } else { "warn" }.into(),
    });

    let all_ok = items.iter().all(|i| i.severity != "error");
    IntegrityReport {
        all_ok,
        items,
        checked_at: Utc::now().to_rfc3339(),
    }
}

pub fn workshop_state_file_path() -> PathBuf {
    app_config_dir().join("workshop-state.json")
}

pub fn load_persisted_health_summary() -> Option<WorkshopHealthSummary> {
    let raw = fs::read_to_string(workshop_state_file_path()).ok()?;
    serde_json::from_str::<WorkshopHealthSummary>(&raw).ok()
}

pub fn record_last_auto_pack_timestamp() {
    let mut existing = match load_persisted_health_summary() {
        Some(s) => s,
        None => return,
    };
    existing.last_auto_pack_at = Some(Utc::now().to_rfc3339());
    existing.updated_at = Utc::now().to_rfc3339();
    if let Ok(json) = serde_json::to_string_pretty(&existing) {
        let p = workshop_state_file_path();
        if let Some(parent) = p.parent() {
            let _ = fs::create_dir_all(parent);
        }
        let tmp = p.with_extension("json.tmp");
        if fs::write(&tmp, &json).is_ok() {
            let _ = fs::rename(&tmp, &p);
        }
    }
}

pub fn build_and_persist_health_summary(
    cfg: &LauncherConfig,
    launcher_up_to_date: Option<bool>,
    latest_launcher_tag: Option<String>,
    port_up_to_date: Option<bool>,
    latest_port_tag: Option<String>,
    vise_up_to_date: Option<bool>,
) -> WorkshopHealthSummary {
    let prev = load_persisted_health_summary();
    let active_port = cfg.ports.iter().find(|p| p.id == cfg.active_port_id);
    let port_disk = active_port
        .map(|p| crate::config::port_disk_status(cfg, p))
        .unwrap_or(crate::models::PortDiskStatus {
            port_id: cfg.active_port_id.clone(),
            installed: false,
            managed: false,
            install_dir: String::new(),
            exe_exists: false,
            total_size_bytes: 0,
            data_dir: String::new(),
            cache_dir: String::new(),
        });
    let game_dir_ok = !cfg.game_dir.trim().is_empty()
        && Path::new(cfg.game_dir.trim())
            .join("game_scarlett_master.exe")
            .is_file();

    let runner_dir = active_port
        .and_then(|p| Path::new(p.exe_path.trim()).parent())
        .map(Path::to_path_buf);
    let (vise_installed, vise_integrity_ok, _) = runner_dir
        .as_deref()
        .map(crate::vise::check_vise_integrity)
        .unwrap_or((false, false, Vec::new()));
    let vise_version = runner_dir.as_ref().and_then(|d| {
        if !vise_installed {
            return None;
        }
        if !vise_integrity_ok {
            return Some("damaged".into());
        }
        crate::optiscaler::read_pe_file_version(&d.join("vise_core.dll"))
            .or_else(|| crate::optiscaler::read_pe_file_version(&d.join("xinput1_4.dll")))
            .or_else(|| Some("installed".into()))
    });

    let dub_ctl = crate::ru_dub::RuDubControl::default();
    let dub = crate::ru_dub::get_ru_dub_status(cfg, &dub_ctl);
    let up_stack = crate::optiscaler::get_upscaler_stack_status(cfg);
    let mod_entries = crate::mods::list_mods_in_dirs(&crate::mods::mod_search_dirs(cfg));
    let saves_ov = crate::saves::get_saves_overview(cfg);
    let cache = crate::runner::get_cache_status(cfg);
    let state_path = workshop_state_file_path();

    let current_launcher_ver = format!("v{}", env!("CARGO_PKG_VERSION"));
    let resolved_latest_launcher_tag = latest_launcher_tag
        .or_else(|| prev.as_ref().and_then(|p| p.latest_launcher_tag.clone()));
    let resolved_launcher_up_to_date = match launcher_up_to_date {
        Some(v) => Some(v),
        None => {
            if let Some(ref tag) = resolved_latest_launcher_tag {
                // Never preserve stale `prev.launcher_up_to_date = false` once current >= latest!
                if !crate::github::is_version_newer(&current_launcher_ver, tag) {
                    Some(true)
                } else {
                    prev.as_ref()
                        .filter(|p| p.launcher_version == current_launcher_ver)
                        .and_then(|p| p.launcher_up_to_date)
                }
            } else {
                prev.as_ref()
                    .filter(|p| p.launcher_version == current_launcher_ver)
                    .and_then(|p| p.launcher_up_to_date)
            }
        }
    };

    let current_port_ver = active_port
        .map(|p| p.installed_version.clone())
        .unwrap_or_default();
    let prev_same_port = prev.as_ref().filter(|p| p.port_id == cfg.active_port_id);
    let resolved_latest_port_tag = latest_port_tag
        .or_else(|| prev_same_port.and_then(|p| p.latest_port_tag.clone()));
    let resolved_port_up_to_date = match port_up_to_date {
        Some(v) => Some(v),
        None => {
            if let Some(ref tag) = resolved_latest_port_tag {
                if !current_port_ver.is_empty()
                    && !current_port_ver.eq_ignore_ascii_case("not-installed")
                    && !crate::github::is_version_newer(&current_port_ver, tag)
                {
                    Some(true)
                } else {
                    prev_same_port
                        .filter(|p| p.port_version == current_port_ver)
                        .and_then(|p| p.port_up_to_date)
                }
            } else {
                prev_same_port
                    .filter(|p| p.port_version == current_port_ver)
                    .and_then(|p| p.port_up_to_date)
            }
        }
    };

    let summary = WorkshopHealthSummary {
        updated_at: Utc::now().to_rfc3339(),
        state_file_path: state_path.to_string_lossy().to_string(),
        launcher_version: current_launcher_ver,
        launcher_up_to_date: resolved_launcher_up_to_date,
        latest_launcher_tag: resolved_latest_launcher_tag,
        port_id: cfg.active_port_id.clone(),
        port_installed: port_disk.installed && port_disk.exe_exists,
        port_version: current_port_ver,
        port_up_to_date: resolved_port_up_to_date,
        latest_port_tag: resolved_latest_port_tag,
        game_dir_ok,
        vise_installed,
        vise_version,
        vise_up_to_date: vise_up_to_date
            .or_else(|| prev.as_ref().and_then(|p| p.vise_up_to_date)),
        ru_dub_installed: dub.installed,
        ru_dub_has_backup: dub.has_backup,
        ru_dub_patched_count: dub.targets.iter().filter(|t| t.patched).count(),
        ru_dub_total_targets: dub.targets.len(),
        optiscaler_installed: up_stack.optiscaler_installed,
        streamline_ready: up_stack.streamline_ready,
        xefg_ready: up_stack.xefg_ready,
        mods_total: mod_entries.len(),
        mods_enabled: mod_entries.iter().filter(|m| m.enabled).count(),
        saves_exists: saves_ov.exists,
        saves_container_count: saves_ov.container_count,
        saves_file_count: saves_ov.file_count,
        saves_total_bytes: saves_ov.total_size_bytes,
        saves_modified_at: saves_ov.modified_at.clone(),
        saves_backup_count: saves_ov.backups.len(),
        last_save_backup_at: saves_ov.backups.first().map(|b| b.modified_at.clone()),
        shader_cache_warmed: cache.is_warmed,
        packed_shader_count: cache.packed_shader_count,
        packed_blob_count: cache.packed_blob_count,
        loose_cache_files: cache.loose_shader_files + cache.loose_blob_files,
        last_auto_pack_at: prev.and_then(|p| p.last_auto_pack_at),
    };

    if let Some(parent) = state_path.parent() {
        let _ = fs::create_dir_all(parent);
    }
    if let Ok(json) = serde_json::to_string_pretty(&summary) {
        let tmp = state_path.with_extension("json.tmp");
        if fs::write(&tmp, &json).is_ok() {
            let _ = fs::rename(&tmp, &state_path);
        }
    }

    summary
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn workshop_health_summary_populates_fields() {
        let cfg = crate::config::default_config();
        let summary = build_and_persist_health_summary(
            &cfg,
            Some(true),
            Some("v1.3.0".into()),
            Some(true),
            Some("v1.3.0".into()),
            None,
        );
        assert_eq!(summary.launcher_up_to_date, Some(true));
        assert_eq!(summary.port_id, cfg.active_port_id);
        assert!(Path::new(&summary.state_file_path).file_name().is_some());

        // Stale `launcher_up_to_date = false` from an older tag must NOT persist once current >= latest_tag
        let _ = build_and_persist_health_summary(
            &cfg,
            Some(false),
            Some("v1.3.0".into()),
            None,
            None,
            None,
        );
        let refreshed = build_and_persist_health_summary(&cfg, None, None, None, None, None);
        assert_eq!(
            refreshed.launcher_up_to_date,
            Some(true),
            "current launcher >= v1.3.0 must never retain stale false"
        );
    }

    #[test]
    fn integrity_check_detects_vise_complete_vs_damaged_install() {
        let tmp = tempfile::tempdir().unwrap();
        let bin = tmp.path().join("bin");
        fs::create_dir_all(bin.join("profiles")).unwrap();
        fs::create_dir_all(bin.join("plugins")).unwrap();
        let exe = bin.join("rage-workshop-port.exe");
        fs::write(&exe, b"MZ").unwrap();

        let mut cfg = crate::config::default_config();
        cfg.ports[0].exe_path = exe.to_string_lossy().to_string();

        // Partial VISE (missing profiles/1.0.2.1.json)
        fs::write(bin.join("xinput1_4.dll"), b"MZ").unwrap();
        fs::write(bin.join("vise_core.dll"), b"MZ").unwrap();
        fs::write(bin.join("plugins/vise-menu.asi"), b"MZ").unwrap();
        let rep_bad = check_integrity(&cfg);
        let vise_item_bad = rep_bad.items.iter().find(|i| i.id == "vise_trainer").unwrap();
        assert!(!vise_item_bad.ok);
        assert!(vise_item_bad.detail.contains("profiles/1.0.2.1.json"));

        // Complete VISE
        fs::write(bin.join("profiles/1.0.2.1.json"), b"{}").unwrap();
        fs::write(bin.join("profiles/natives.1.0.2.1.json"), b"{}").unwrap();
        fs::write(bin.join("vise.ini"), b"[vise]\nenable_overlay = true\n").unwrap();
        let rep_ok = check_integrity(&cfg);
        let vise_item_ok = rep_ok.items.iter().find(|i| i.id == "vise_trainer").unwrap();
        assert!(vise_item_ok.ok);
    }
}
