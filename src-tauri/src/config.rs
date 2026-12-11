use std::fs;
use std::path::{Path, PathBuf};

use crate::models::{
    ConsoleModel, Language, LaunchOptions, LaunchPresetInfo, LauncherConfig, PortDiskStatus,
    PortProfile, SkinId, ThemeMode,
};

pub fn app_config_dir() -> PathBuf {
    let base = dirs::config_dir()
        .or_else(dirs::data_local_dir)
        .unwrap_or_else(|| PathBuf::from("."));
    base.join("RAGE Workshop")
}

pub fn app_data_dir() -> PathBuf {
    let base = dirs::data_local_dir().unwrap_or_else(|| PathBuf::from("."));
    base.join("RAGE Workshop")
}

pub fn config_file_path() -> PathBuf {
    app_config_dir().join("launcher-config.json")
}

pub fn larp_local_dir() -> PathBuf {
    dirs::data_local_dir()
        .unwrap_or_else(|| PathBuf::from("."))
        .join("larp")
}

pub fn managed_port_dir(cfg: &LauncherConfig, port_id: &str) -> PathBuf {
    let slug = if port_id == "analog-port" {
        "larp"
    } else {
        "rage-workshop"
    };
    resolve_workshop_root(cfg).join("ports").join(slug)
}

pub fn resolve_data_root_for_port(cfg: &LauncherConfig, port_id: &str) -> PathBuf {
    if port_id == "analog-port" {
        return managed_port_dir(cfg, "analog-port").join("data");
    }
    let trimmed = cfg.storage_dir.trim();
    if !trimmed.is_empty() {
        PathBuf::from(trimmed).join("rage-workshop").join("data")
    } else {
        larp_local_dir().join("data")
    }
}

pub fn resolve_cache_dir_for_port(cfg: &LauncherConfig, port_id: &str) -> PathBuf {
    if port_id == "analog-port" {
        return managed_port_dir(cfg, "analog-port").join("cache");
    }
    let trimmed = cfg.storage_dir.trim();
    if !trimmed.is_empty() {
        PathBuf::from(trimmed).join("rage-workshop").join("cache")
    } else {
        larp_local_dir().join("cache")
    }
}

pub fn resolve_larp_data_root(cfg: &LauncherConfig) -> PathBuf {
    resolve_data_root_for_port(cfg, &cfg.active_port_id)
}

pub fn resolve_larp_cache_dir(cfg: &LauncherConfig) -> PathBuf {
    resolve_cache_dir_for_port(cfg, &cfg.active_port_id)
}

pub fn resolve_workshop_root(cfg: &LauncherConfig) -> PathBuf {
    let trimmed = cfg.storage_dir.trim();
    if !trimmed.is_empty() {
        PathBuf::from(trimmed)
    } else {
        app_data_dir()
    }
}

pub fn storage_env_pairs(cfg: &LauncherConfig) -> Vec<(&'static str, String)> {
    if cfg.active_port_id == "analog-port" {
        return vec![
            (
                "LARP_DATA_DIR",
                resolve_data_root_for_port(cfg, "analog-port")
                    .to_string_lossy()
                    .to_string(),
            ),
            (
                "LARP_CACHE_DIR",
                resolve_cache_dir_for_port(cfg, "analog-port")
                    .to_string_lossy()
                    .to_string(),
            ),
        ];
    }
    let trimmed = cfg.storage_dir.trim();
    if trimmed.is_empty() {
        return Vec::new();
    }
    vec![
        (
            "LARP_DATA_DIR",
            resolve_data_root_for_port(cfg, "my-port")
                .to_string_lossy()
                .to_string(),
        ),
        (
            "LARP_CACHE_DIR",
            resolve_cache_dir_for_port(cfg, "my-port")
                .to_string_lossy()
                .to_string(),
        ),
    ]
}

/// Resolves the root folder of an installed port (e.g. `<ports>/larp` when exe is `<ports>/larp/bin/larp.exe`).
pub fn resolve_port_root_dir(port: &PortProfile) -> Option<PathBuf> {
    if !port.install_dir.trim().is_empty() {
        let p = PathBuf::from(port.install_dir.trim());
        if p.is_dir() {
            return Some(p);
        }
    }
    let exe = Path::new(port.exe_path.trim());
    if port.exe_path.trim().is_empty() {
        return None;
    }
    let parent = exe.parent()?;
    if parent
        .file_name()
        .and_then(|s| s.to_str())
        .is_some_and(|n| n.eq_ignore_ascii_case("bin"))
    {
        parent.parent().map(Path::to_path_buf)
    } else {
        Some(parent.to_path_buf())
    }
}

/// Auto-configures `<port_root>\game-dir.txt` (UTF-8 without BOM) and standard subdirectories
/// so both direct RAGE Workshop launches and bundled `larpcity/larp` `.bat` scripts work cleanly.
pub fn sync_port_config_files(cfg: &LauncherConfig, port_id: &str) {
    let Some(port) = cfg.ports.iter().find(|p| p.id == port_id) else {
        return;
    };
    let Some(root) = resolve_port_root_dir(port) else {
        return;
    };
    if !root.is_dir() {
        return;
    }
    let game = cfg.game_dir.trim().trim_end_matches(['\\', '/']);
    if !game.is_empty() {
        let _ = fs::write(root.join("game-dir.txt"), format!("{game}\r\n"));
    }
    if port_id == "analog-port" {
        for sub in ["data", "cache", "logs", "mods"] {
            let _ = fs::create_dir_all(root.join(sub));
        }
    }
}

pub fn port_disk_status(cfg: &LauncherConfig, port: &PortProfile) -> PortDiskStatus {
    let managed_dir = managed_port_dir(cfg, &port.id);
    let exe_exists = !port.exe_path.trim().is_empty() && Path::new(port.exe_path.trim()).is_file();
    let effective_install_dir = if !port.install_dir.trim().is_empty() {
        PathBuf::from(port.install_dir.trim())
    } else if managed_dir.is_dir() {
        managed_dir.clone()
    } else {
        PathBuf::new()
    };
    let managed = effective_install_dir.is_dir()
        && effective_install_dir
            .to_string_lossy()
            .to_ascii_lowercase()
            .starts_with(&managed_dir.to_string_lossy().to_ascii_lowercase());

    let mut total_size_bytes = 0u64;
    if managed {
        for entry in walkdir::WalkDir::new(&effective_install_dir)
            .into_iter()
            .flatten()
        {
            if entry.file_type().is_file() {
                total_size_bytes += entry.metadata().map(|m| m.len()).unwrap_or(0);
            }
        }
    } else if exe_exists {
        total_size_bytes = fs::metadata(port.exe_path.trim()).map(|m| m.len()).unwrap_or(0);
    }

    PortDiskStatus {
        port_id: port.id.clone(),
        installed: exe_exists,
        managed,
        install_dir: effective_install_dir.to_string_lossy().to_string(),
        exe_exists,
        total_size_bytes,
        data_dir: resolve_data_root_for_port(cfg, &port.id)
            .to_string_lossy()
            .to_string(),
        cache_dir: resolve_cache_dir_for_port(cfg, &port.id)
            .to_string_lossy()
            .to_string(),
    }
}

/// Discovers `<data_root>\<TitleId>` (preferring a TitleId dir that contains
/// `storage\settings\settings.xml`, `settings.ini`, or `saves`, and falling back to `7952987A`).
pub fn resolve_larp_title_data_dir(cfg: &LauncherConfig, port_override: &str) -> (String, PathBuf) {
    if !port_override.trim().is_empty() {
        let p = PathBuf::from(port_override.trim());
        let tid = p
            .file_name()
            .and_then(|s| s.to_str())
            .unwrap_or("7952987A")
            .to_string();
        return (tid, p);
    }
    let data_root = resolve_larp_data_root(cfg);
    if let Ok(entries) = fs::read_dir(&data_root) {
        let mut best: Option<(String, PathBuf)> = None;
        for entry in entries.flatten() {
            let path = entry.path();
            if !path.is_dir() {
                continue;
            }
            let name = entry.file_name().to_string_lossy().to_string();
            let has_xml = path.join("storage").join("settings").join("settings.xml").is_file();
            let has_ini = path.join("settings.ini").is_file();
            let has_saves = path.join("saves").is_dir();
            if has_xml || has_ini || has_saves {
                if name.eq_ignore_ascii_case("7952987A") {
                    return (name, path);
                }
                if best.is_none() {
                    best = Some((name, path));
                }
            }
        }
        if let Some(found) = best {
            return found;
        }
    }
    ("7952987A".to_string(), data_root.join("7952987A"))
}

pub fn detect_local_port_exes() -> Vec<String> {
    let mut found = Vec::new();
    let mut push_if = |p: PathBuf| {
        if p.is_file() {
            let s = p.to_string_lossy().to_string();
            if !found.iter().any(|x: &String| x.eq_ignore_ascii_case(&s)) {
                found.push(s);
            }
        }
    };

    // Check next to our own executable first (portable distribution).
    if let Ok(curr) = std::env::current_exe() {
        if let Some(dir) = curr.parent() {
            for bin in ["rage-workshop-port.exe", "larp.exe"] {
                push_if(dir.join(bin));
                push_if(dir.join("port").join(bin));
                if let Some(parent) = dir.parent() {
                    push_if(parent.join(bin));
                }
            }
        }
    }

    // Check RAGE Workshop downloaded ports dir.
    let ports_dir = app_data_dir().join("ports");
    if ports_dir.is_dir() {
        for entry in walkdir::WalkDir::new(&ports_dir)
            .max_depth(4)
            .into_iter()
            .flatten()
        {
            let name = entry.file_name().to_string_lossy();
            if entry.file_type().is_file()
                && (name.eq_ignore_ascii_case("rage-workshop-port.exe")
                    || name.eq_ignore_ascii_case("larp.exe"))
            {
                push_if(entry.path().to_path_buf());
            }
        }
    }

    // Common developer / user locations on fixed drives (non-hardcoded discovery).
    for drive in ["C", "D", "E", "F"] {
        for rel in [
            "work\\larp\\target\\release\\rage-workshop-port.exe",
            "Games\\RAGE-Workshop\\rage-workshop-port.exe",
            "RAGE-Workshop\\rage-workshop-port.exe",
            "work\\larp\\target\\release\\larp.exe",
            "larp\\larp.exe",
            "Games\\larp\\larp.exe",
            "Games\\RAGE-Workshop\\larp.exe",
        ] {
            push_if(PathBuf::from(format!("{drive}:\\{rel}")));
        }
    }

    found
}

pub fn detect_local_game_dirs() -> Vec<String> {
    let mut found = Vec::new();
    let mut push_if = |p: PathBuf| {
        if p.join("game_scarlett_master.exe").is_file() {
            let s = p.to_string_lossy().to_string();
            if !found.iter().any(|x: &String| x.eq_ignore_ascii_case(&s)) {
                found.push(s);
            }
        }
    };

    if let Ok(env_dir) = std::env::var("LARP_GAME_DIR") {
        if !env_dir.trim().is_empty() {
            push_if(PathBuf::from(env_dir.trim()));
        }
    }

    for drive in ["C", "D", "E", "F", "G"] {
        for rel in [
            "GTA6.Xbox.v1.0.2.1",
            "Games\\GTA6.Xbox.v1.0.2.1",
            "Games\\GTA6",
            "Games\\GTA 6",
            "Games\\GTA6_LeonidaPort",
            "XboxGames\\GTA6",
        ] {
            push_if(PathBuf::from(format!("{drive}:\\{rel}")));
        }
    }

    found
}

pub fn port_has_dittosr(port: &PortProfile) -> bool {
    let exe_trimmed = port.exe_path.trim();
    if !exe_trimmed.is_empty() {
        if let Some(exe_dir) = Path::new(exe_trimmed).parent() {
            if exe_dir.join("dittosr").is_dir() {
                return true;
            }
        }
    }
    if let Some(root) = resolve_port_root_dir(port) {
        if root.join("dittosr").is_dir() || root.join("bin").join("dittosr").is_dir() {
            return true;
        }
    }
    false
}

pub fn builtin_launch_presets_for_port(has_dittosr: bool) -> Vec<LaunchPresetInfo> {
    let stock_base = LaunchOptions {
        preset_id: "Native1080Stock".into(),
        console: ConsoleModel::SeriesS,
        resolution: "1920x1080".into(),
        stream_budget_mb: None,
        upscaler: "off".into(),
        upscaler_scale: "quality".into(),
        frame_gen: "off".into(),
        frame_generator: "dlss".into(),
        fg_backend: "ngx".into(),
        reflex: "off".into(),
        vrs: "off".into(),
        title_profile: "off".into(),
        texture_detail: "full".into(),
        controls: String::new(),
        frame_priority: "highest".into(),
        trickle_compute: true,
        trickle_pause_3d: true,
        subrender_workers: 5,
        kept_max_mb: 512,
        cpu_profile: false,
        auto_pack_after_compile: true,
        dlss_preset: "auto".into(),
        lod_scale: "default".into(),
        dsp_reverb: true,
        no_tearing: false,
        fast_replace_shaders: false,
        mfg_unlocker: false,
        preload_threads: "auto".into(),
        custom_f10_mode: false,
        hires_sleep: true,
        dev_log: false,
        optiscaler_mode: "auto".into(),
        shader_compile_mode: "precompile_all".into(),
        optiscaler_shortcut_key: "0x24".into(),
        optiscaler_manual_input_polling: true,
        auto_apply_graphics_profile: false,
    };

    let mut presets = vec![
        // ======================== STOCK ========================
        LaunchPresetInfo {
            id: "Native1080Stock".into(),
            name_ru: "Нативный 1080p (Сток)".into(),
            name_en: "Native 1080p (Stock)".into(),
            desc_ru: "100% оригинальная графика консоли (1920×1080, без DLSS/VRS, полные текстуры, авто-бюджет VRAM)".into(),
            desc_en: "100% stock console visuals (1920×1080, no DLSS/VRS, full textures, VRAM-adaptive stream budget)".into(),
            badge: "STOCK".into(),
            category: "stock".into(),
            preferred_console: None,
            target_gpu_ru: "Любой DX12 GPU (8+ ГБ VRAM)".into(),
            target_gpu_en: "Any DX12 GPU (8+ GB VRAM)".into(),
            min_vram_gb: 8,
            expected_fps_ru: "25–35 FPS (базовый)".into(),
            expected_fps_en: "25–35 FPS (base)".into(),
            recommended_xml_profile: Some("stock".into()),
            is_compile_profile: false,
            options: stock_base.clone(),
        },
        LaunchPresetInfo {
            id: "Native1080Turbo".into(),
            name_ru: "Нативный 1080p Turbo (Без апскейлера)".into(),
            name_en: "Native 1080p Turbo (No Upscaler)".into(),
            desc_ru: "Чистый нативный рендер 1080p без DLSS/FSR с Foveated VRS, профилем Turbo и быстрыми шейдерами".into(),
            desc_en: "Clean native 1080p TAA render without external upscaler, using Foveated VRS, Turbo profile, and fast shaders".into(),
            badge: "TURBO".into(),
            category: "stock".into(),
            preferred_console: None,
            target_gpu_ru: "Любой DX12 GPU (8+ ГБ VRAM)".into(),
            target_gpu_en: "Any DX12 GPU (8+ GB VRAM)".into(),
            min_vram_gb: 8,
            expected_fps_ru: "35–50 FPS (натив)".into(),
            expected_fps_en: "35–50 FPS (native)".into(),
            recommended_xml_profile: Some("medium".into()),
            is_compile_profile: false,
            options: LaunchOptions {
                preset_id: "Native1080Turbo".into(),
                vrs: "foveated".into(),
                title_profile: "turbo".into(),
                texture_detail: "1 level down".into(),
                fast_replace_shaders: true,
                ..stock_base.clone()
            },
        },
        LaunchPresetInfo {
            id: "CustomF10".into(),
            name_ru: "Свободный режим F10 / settings.ini".into(),
            name_en: "Custom F10 / settings.ini Mode".into(),
            desc_ru: "Не блокирует графические LARP_* переменные — меню F10 в игре и settings.ini работают в реальном времени".into(),
            desc_en: "Omits locked graphics LARP_* overrides so in-game F10 overlay and settings.ini have full live control".into(),
            badge: "F10 / INI".into(),
            category: "stock".into(),
            preferred_console: None,
            target_gpu_ru: "Любой GPU (ручная настройка через F10 / settings.ini)".into(),
            target_gpu_en: "Any GPU (live tuning via F10 menu / settings.ini)".into(),
            min_vram_gb: 6,
            expected_fps_ru: "Зависит от настроек F10".into(),
            expected_fps_en: "Depends on F10 settings".into(),
            recommended_xml_profile: None,
            is_compile_profile: false,
            options: LaunchOptions {
                preset_id: "CustomF10".into(),
                custom_f10_mode: true,
                ..stock_base.clone()
            },
        },
        // ======================== FPS ========================
        LaunchPresetInfo {
            id: "BalancedFPS".into(),
            name_ru: "Сбалансированный FPS (FSR Quality)".into(),
            name_en: "Balanced FPS (FSR Quality)".into(),
            desc_ru: "Универсальный баланс чёткости и плавности: FSR Quality + Foveated VRS + Balanced + полные текстуры".into(),
            desc_en: "All-around clarity and smoothness: FSR Quality + Foveated VRS + Balanced title tune + full textures".into(),
            badge: "BALANCED".into(),
            category: "fps".into(),
            preferred_console: None,
            target_gpu_ru: "Любой DX12 GPU (NVIDIA / AMD / Intel 8+ ГБ)".into(),
            target_gpu_en: "Any DX12 GPU (NVIDIA / AMD / Intel 8+ GB)".into(),
            min_vram_gb: 8,
            expected_fps_ru: "35–48 FPS (базовый)".into(),
            expected_fps_en: "35–48 FPS (base)".into(),
            recommended_xml_profile: Some("medium".into()),
            is_compile_profile: false,
            options: LaunchOptions {
                preset_id: "BalancedFPS".into(),
                upscaler: "fsr".into(),
                upscaler_scale: "quality".into(),
                vrs: "foveated".into(),
                title_profile: "balanced".into(),
                texture_detail: "full".into(),
                ..stock_base.clone()
            },
        },
        LaunchPresetInfo {
            id: "UltraFPS1080".into(),
            name_ru: "Максимум базового FPS (1080p)".into(),
            name_en: "Max Base FPS (1080p)".into(),
            desc_ru: "Максимальный реальный FPS без генерации кадров: FSR Performance + VRS 2×2 + Turbo + быстрые шейдеры + без DSP Reverb".into(),
            desc_en: "Maximum native base FPS without frame gen: FSR Performance + VRS 2×2 + Turbo + fast shaders + DSP Reverb off".into(),
            badge: "MAX FPS".into(),
            category: "fps".into(),
            preferred_console: None,
            target_gpu_ru: "Любой DX12 GPU (упор на максимум базового FPS)".into(),
            target_gpu_en: "Any DX12 GPU (maximum base FPS focus)".into(),
            min_vram_gb: 8,
            expected_fps_ru: "45–60+ FPS (базовый)".into(),
            expected_fps_en: "45–60+ FPS (base)".into(),
            recommended_xml_profile: Some("low".into()),
            is_compile_profile: false,
            options: LaunchOptions {
                preset_id: "UltraFPS1080".into(),
                upscaler: "fsr".into(),
                upscaler_scale: "performance".into(),
                vrs: "2x2".into(),
                title_profile: "turbo".into(),
                texture_detail: "1 level down".into(),
                fast_replace_shaders: true,
                dsp_reverb: false,
                ..stock_base.clone()
            },
        },
        // ======================== DLSS ========================
        LaunchPresetInfo {
            id: "QualityVisual".into(),
            name_ru: "DLSS Quality (Чёткость без FG)".into(),
            name_en: "DLSS Quality (No FG)".into(),
            desc_ru: "Максимальная чёткость на RTX с DLSS Quality, Reflex On и полными текстурами без генерации кадров".into(),
            desc_en: "Crisp RTX visual quality with DLSS Quality, Reflex On, full textures, and zero FG latency overhead".into(),
            badge: "DLSS Q".into(),
            category: "dlss".into(),
            preferred_console: None,
            target_gpu_ru: "NVIDIA RTX 20 / 30 / 40 / 50 (8+ ГБ)".into(),
            target_gpu_en: "NVIDIA RTX 20 / 30 / 40 / 50 (8+ GB)".into(),
            min_vram_gb: 8,
            expected_fps_ru: "35–50 FPS (высокая чёткость)".into(),
            expected_fps_en: "35–50 FPS (high clarity)".into(),
            recommended_xml_profile: Some("stock".into()),
            is_compile_profile: false,
            options: LaunchOptions {
                preset_id: "QualityVisual".into(),
                upscaler: "dlss".into(),
                upscaler_scale: "quality".into(),
                reflex: "on".into(),
                ..stock_base.clone()
            },
        },
        // ======================== OPTISCALER + STREAMLINE + XeFG / MFG ========================
        LaunchPresetInfo {
            id: "OptiStreamlineXeFG2x".into(),
            name_ru: "OptiScaler: DLSS Q + Streamline + XeFG 2× (Рекомендуется)".into(),
            name_en: "OptiScaler: DLSS Q + Streamline + XeFG 2× (Recommended)".into(),
            desc_ru: "Идеальная связка: DLSS Quality (Streamline) + Intel XeFG 2× без дёрганий камеры и артефактов HUD (клавиша меню настраивается, по умолчанию Home)".into(),
            desc_en: "Zero-HUD-artifact combo: DLSS Quality via Streamline + OptiScaler Intel XeFG 2× with smooth camera motion (configurable overlay key, default Home)".into(),
            badge: "OPTI XeFG".into(),
            category: "optiscaler".into(),
            preferred_console: None,
            target_gpu_ru: "NVIDIA RTX 20 / 30 / 40 / 50 (8+ ГБ VRAM)".into(),
            target_gpu_en: "NVIDIA RTX 20 / 30 / 40 / 50 (8+ GB VRAM)".into(),
            min_vram_gb: 8,
            expected_fps_ru: "75–105 FPS (XeFG 2× без артефактов)".into(),
            expected_fps_en: "75–105 FPS (XeFG 2× smooth)".into(),
            recommended_xml_profile: Some("high".into()),
            is_compile_profile: false,
            options: LaunchOptions {
                preset_id: "OptiStreamlineXeFG2x".into(),
                upscaler: "dlss".into(),
                upscaler_scale: "quality".into(),
                frame_gen: "2x".into(),
                frame_generator: "dlss".into(),
                fg_backend: "streamline".into(),
                reflex: "on".into(),
                vrs: "foveated".into(),
                title_profile: "balanced".into(),
                dlss_preset: "K".into(),
                optiscaler_mode: "dlss_xefg_2x".into(),
                fast_replace_shaders: true,
                ..stock_base.clone()
            },
        },
        LaunchPresetInfo {
            id: "OptiStreamlineMFG3x".into(),
            name_ru: "OptiScaler: DLSS Q + Streamline MFG 3× (Реальная 3× генерация)".into(),
            name_en: "OptiScaler: DLSS Q + Streamline MFG 3× (Real 3× Frame Gen)".into(),
            desc_ru: "Настоящая 3× генерация кадров на RTX 50 (и RTX 40 с MFG Unlocker): OptiScaler для DLSS Quality (Preset K) и оверлея + нативный Streamline sl.dlss_g.dll 3× MFG".into(),
            desc_en: "True 3× Multi-Frame Gen on RTX 50 Blackwell (and RTX 40 w/ MFG Unlocker): OptiScaler DLSS Quality (Preset K) & overlay + native Streamline sl.dlss_g.dll 3× MFG".into(),
            badge: "OPTI MFG 3X".into(),
            category: "optiscaler".into(),
            preferred_console: None,
            target_gpu_ru: "NVIDIA RTX 50 Blackwell (RTX 40 с MFG Unlocker, 8+ ГБ)".into(),
            target_gpu_en: "NVIDIA RTX 50 Blackwell (RTX 40 w/ MFG Unlocker, 8+ GB)".into(),
            min_vram_gb: 8,
            expected_fps_ru: "110–150 FPS (реальный 3× MFG)".into(),
            expected_fps_en: "110–150 FPS (real 3× MFG)".into(),
            recommended_xml_profile: Some("medium".into()),
            is_compile_profile: false,
            options: LaunchOptions {
                preset_id: "OptiStreamlineMFG3x".into(),
                upscaler: "dlss".into(),
                upscaler_scale: "quality".into(),
                frame_gen: "3x".into(),
                frame_generator: "dlss".into(),
                fg_backend: "streamline".into(),
                reflex: "boost".into(),
                vrs: "foveated".into(),
                title_profile: "balanced".into(),
                dlss_preset: "K".into(),
                optiscaler_mode: "dlss_sl_mfg_3x".into(),
                fast_replace_shaders: true,
                ..stock_base.clone()
            },
        },
        LaunchPresetInfo {
            id: "OptiStreamlineXeFG3x".into(),
            name_ru: "OptiScaler: DLSS Balanced + Streamline + XeFG 3×".into(),
            name_en: "OptiScaler: DLSS Balanced + Streamline + XeFG 3×".into(),
            desc_ru: "DLSS Balanced (Streamline) + Intel XeFG InterpolationCount=2, Reflex Boost и быстрые шейдеры (Примечание: XeFG 1.3.1 на NVIDIA ограничен 2× — для реальных 3× выберите OptiScaler MFG 3×)".into(),
            desc_en: "DLSS Balanced via Streamline + OptiScaler Intel XeFG InterpolationCount=2, Reflex Boost, fast shaders (Note: XeFG 1.3.1 caps at 2× on NVIDIA — use OptiScaler MFG 3× for true 3×)".into(),
            badge: "OPTI XeFG 3X".into(),
            category: "optiscaler".into(),
            preferred_console: None,
            target_gpu_ru: "Intel Arc / NVIDIA RTX 30–50 (XeFG 1.3.x = 2× на NVIDIA)".into(),
            target_gpu_en: "Intel Arc / NVIDIA RTX 30–50 (XeFG 1.3.x caps 2× on NVIDIA)".into(),
            min_vram_gb: 8,
            expected_fps_ru: "85–135 FPS (XeFG 3× / 2× на NVIDIA)".into(),
            expected_fps_en: "85–135 FPS (XeFG 3× / 2× on NVIDIA)".into(),
            recommended_xml_profile: Some("medium".into()),
            is_compile_profile: false,
            options: LaunchOptions {
                preset_id: "OptiStreamlineXeFG3x".into(),
                upscaler: "dlss".into(),
                upscaler_scale: "balanced".into(),
                frame_gen: "3x".into(),
                frame_generator: "dlss".into(),
                fg_backend: "streamline".into(),
                reflex: "boost".into(),
                vrs: "foveated".into(),
                title_profile: "turbo".into(),
                dlss_preset: "K".into(),
                optiscaler_mode: "dlss_xefg_3x".into(),
                fast_replace_shaders: true,
                ..stock_base.clone()
            },
        },
        LaunchPresetInfo {
            id: "OptiUltraClarity1440p".into(),
            name_ru: "OptiScaler Ultra 1440p: DLSS Q + XeFG 2×".into(),
            name_en: "OptiScaler Ultra 1440p: DLSS Q + XeFG 2×".into(),
            desc_ru: "Максимальное качество в 1440p (Series X, полные текстуры, DLSS Preset K + Intel XeFG 2× через Streamline)".into(),
            desc_en: "Crisp 1440p fidelity (Series X, full textures, DLSS Preset K + OptiScaler Intel XeFG 2× via Streamline)".into(),
            badge: "OPTI 1440P".into(),
            category: "optiscaler".into(),
            preferred_console: Some(ConsoleModel::SeriesX),
            target_gpu_ru: "NVIDIA RTX 4070 / 4080 / 5070+ (12+ ГБ VRAM)".into(),
            target_gpu_en: "NVIDIA RTX 4070 / 4080 / 5070+ (12+ GB VRAM)".into(),
            min_vram_gb: 12,
            expected_fps_ru: "70–100 FPS (1440p XeFG 2×)".into(),
            expected_fps_en: "70–100 FPS (1440p XeFG 2×)".into(),
            recommended_xml_profile: Some("ultra".into()),
            is_compile_profile: false,
            options: LaunchOptions {
                preset_id: "OptiUltraClarity1440p".into(),
                console: ConsoleModel::SeriesX,
                resolution: "2560x1440".into(),
                upscaler: "dlss".into(),
                upscaler_scale: "quality".into(),
                frame_gen: "2x".into(),
                frame_generator: "dlss".into(),
                fg_backend: "streamline".into(),
                reflex: "boost".into(),
                dlss_preset: "K".into(),
                optiscaler_mode: "dlss_xefg_2x".into(),
                ..stock_base.clone()
            },
        },
        LaunchPresetInfo {
            id: "DLSSBalanced2x".into(),
            name_ru: "DLSS Balanced + FG 2× (NGX)".into(),
            name_en: "DLSS Balanced + FG 2× (NGX)".into(),
            desc_ru: "Плавные 65–90 FPS на RTX 40/50 через стабильный NGX бэкенд, Reflex Boost, Foveated VRS и полные текстуры".into(),
            desc_en: "Smooth 65–90 FPS on RTX 40/50 via rock-solid NGX FG 2×, Reflex Boost, Foveated VRS, and full textures".into(),
            badge: "DLSS 2x".into(),
            category: "dlss".into(),
            preferred_console: None,
            target_gpu_ru: "NVIDIA RTX 40 / 50 (8+ ГБ VRAM)".into(),
            target_gpu_en: "NVIDIA RTX 40 / 50 (8+ GB VRAM)".into(),
            min_vram_gb: 8,
            expected_fps_ru: "65–90 FPS (FG 2× NGX)".into(),
            expected_fps_en: "65–90 FPS (FG 2× NGX)".into(),
            recommended_xml_profile: Some("medium".into()),
            is_compile_profile: false,
            options: LaunchOptions {
                preset_id: "DLSSBalanced2x".into(),
                upscaler: "dlss".into(),
                upscaler_scale: "balanced".into(),
                frame_gen: "2x".into(),
                frame_generator: "dlss".into(),
                fg_backend: "ngx".into(),
                reflex: "boost".into(),
                vrs: "foveated".into(),
                title_profile: "balanced".into(),
                texture_detail: "full".into(),
                ..stock_base.clone()
            },
        },
        LaunchPresetInfo {
            id: "DLSS3x".into(),
            name_ru: "DLSS Quality + MFG 3× (NGX)".into(),
            name_en: "DLSS Quality + MFG 3× (NGX)".into(),
            desc_ru: "90–125 FPS на RTX 50 Blackwell через нативный NGX MFG 3× (владельцам RTX 40 Ada включите переключатель MFG Unlocker → Streamline в настройках запуска)".into(),
            desc_en: "90–125 FPS on RTX 50 Blackwell via native NGX MFG 3× (RTX 40 Ada users: toggle MFG Unlocker → Streamline in Launch Options)".into(),
            badge: "MFG 3x".into(),
            category: "dlss".into(),
            preferred_console: None,
            target_gpu_ru: "NVIDIA RTX 50 Blackwell (RTX 40 с MFG Unlocker)".into(),
            target_gpu_en: "NVIDIA RTX 50 Blackwell (RTX 40 w/ MFG Unlocker)".into(),
            min_vram_gb: 8,
            expected_fps_ru: "90–125 FPS (MFG 3× NGX)".into(),
            expected_fps_en: "90–125 FPS (MFG 3× NGX)".into(),
            recommended_xml_profile: Some("medium".into()),
            is_compile_profile: false,
            options: LaunchOptions {
                preset_id: "DLSS3x".into(),
                upscaler: "dlss".into(),
                upscaler_scale: "quality".into(),
                frame_gen: "3x".into(),
                frame_generator: "dlss".into(),
                fg_backend: "ngx".into(),
                reflex: "boost".into(),
                vrs: "foveated".into(),
                title_profile: "turbo".into(),
                texture_detail: "1 level down".into(),
                fast_replace_shaders: true,
                ..stock_base.clone()
            },
        },
        LaunchPresetInfo {
            id: "DLSS4xMax".into(),
            name_ru: "DLSS Perf + MFG 4× Max (NGX)".into(),
            name_en: "DLSS Perf + MFG 4× Max (NGX)".into(),
            desc_ru: "Максимальный потолок FPS на RTX 50 Blackwell через нативный NGX MFG 4× (для RTX 40 Ada включите MFG Unlocker → Streamline) + быстрые шейдеры + DSP Reverb: ВЫКЛ".into(),
            desc_en: "Maximum FPS ceiling on RTX 50 Blackwell via native NGX MFG 4× (RTX 40 Ada: enable MFG Unlocker → Streamline) + fast shaders + DSP Reverb OFF".into(),
            badge: "MFG 4x".into(),
            category: "dlss".into(),
            preferred_console: None,
            target_gpu_ru: "NVIDIA RTX 50 Blackwell (RTX 40 с MFG Unlocker)".into(),
            target_gpu_en: "NVIDIA RTX 50 Blackwell (RTX 40 w/ MFG Unlocker)".into(),
            min_vram_gb: 8,
            expected_fps_ru: "120–165+ FPS (MFG 4× NGX)".into(),
            expected_fps_en: "120–165+ FPS (MFG 4× NGX)".into(),
            recommended_xml_profile: Some("low".into()),
            is_compile_profile: false,
            options: LaunchOptions {
                preset_id: "DLSS4xMax".into(),
                upscaler: "dlss".into(),
                upscaler_scale: "performance".into(),
                frame_gen: "4x".into(),
                frame_generator: "dlss".into(),
                fg_backend: "ngx".into(),
                reflex: "boost".into(),
                vrs: "foveated".into(),
                title_profile: "turbo".into(),
                texture_detail: "1 level down".into(),
                fast_replace_shaders: true,
                dsp_reverb: false,
                ..stock_base.clone()
            },
        },
        LaunchPresetInfo {
            id: "DLSS6xBlackwell".into(),
            name_ru: "DLSS Balanced + MFG 6× (Blackwell)".into(),
            name_en: "DLSS Balanced + MFG 6× (Blackwell)".into(),
            desc_ru: "Эксклюзив для RTX 50 Blackwell и мониторов 180–240+ Гц: нативный NGX MFG 6× + DLSS Balanced + Reflex Boost + Turbo".into(),
            desc_en: "RTX 50 Blackwell high-refresh profile (180–240+ Hz): native NGX MFG 6× + DLSS Balanced + Reflex Boost + Turbo".into(),
            badge: "MFG 6x".into(),
            category: "dlss".into(),
            preferred_console: None,
            target_gpu_ru: "NVIDIA RTX 50 Blackwell (монитор 180–240+ Гц)".into(),
            target_gpu_en: "NVIDIA RTX 50 Blackwell (180–240+ Hz monitor)".into(),
            min_vram_gb: 8,
            expected_fps_ru: "180–240+ FPS (MFG 6× NGX)".into(),
            expected_fps_en: "180–240+ FPS (MFG 6× NGX)".into(),
            recommended_xml_profile: Some("medium".into()),
            is_compile_profile: false,
            options: LaunchOptions {
                preset_id: "DLSS6xBlackwell".into(),
                upscaler: "dlss".into(),
                upscaler_scale: "balanced".into(),
                frame_gen: "6x".into(),
                frame_generator: "dlss".into(),
                fg_backend: "ngx".into(),
                reflex: "boost".into(),
                vrs: "foveated".into(),
                title_profile: "turbo".into(),
                texture_detail: "1 level down".into(),
                fast_replace_shaders: true,
                ..stock_base.clone()
            },
        },
        // ======================== FSR / UNIVERSAL ========================
        LaunchPresetInfo {
            id: "FSR1080Turbo".into(),
            name_ru: "FSR 3.1 Turbo (AMD / Универсальный)".into(),
            name_en: "FSR 3.1 Turbo (Universal)".into(),
            desc_ru: "Стабильные 38–52 базовых FPS на любых GPU: FSR 3.1 Quality + Foveated VRS + Turbo + быстрые шейдеры".into(),
            desc_en: "Smooth 38–52 base FPS on any GPU: FSR 3.1 Quality + Foveated VRS + Turbo + fast shaders".into(),
            badge: "FSR 3.1".into(),
            category: "fsr".into(),
            preferred_console: None,
            target_gpu_ru: "AMD Radeon / Intel Arc / NVIDIA GTX-RTX".into(),
            target_gpu_en: "AMD Radeon / Intel Arc / NVIDIA GTX-RTX".into(),
            min_vram_gb: 8,
            expected_fps_ru: "38–52 FPS (FSR 3.1)".into(),
            expected_fps_en: "38–52 FPS (FSR 3.1)".into(),
            recommended_xml_profile: Some("medium".into()),
            is_compile_profile: false,
            options: LaunchOptions {
                preset_id: "FSR1080Turbo".into(),
                upscaler: "fsr".into(),
                upscaler_scale: "quality".into(),
                vrs: "foveated".into(),
                title_profile: "turbo".into(),
                texture_detail: "1 level down".into(),
                fast_replace_shaders: true,
                ..stock_base.clone()
            },
        },
        LaunchPresetInfo {
            id: "FSR31FG2x".into(),
            name_ru: "FSR 3.1 Balanced + FSR FG 2×".into(),
            name_en: "FSR 3.1 Balanced + FSR FG 2×".into(),
            desc_ru: "Кросс-вендорная генерация кадров FSR 3.1 FG 2× для AMD, Intel Arc и NVIDIA RTX 20/30".into(),
            desc_en: "Cross-vendor FSR 3.1 Frame Generation 2× for AMD Radeon, Intel Arc, and NVIDIA RTX 20/30+".into(),
            badge: "FSR FG".into(),
            category: "fsr".into(),
            preferred_console: None,
            target_gpu_ru: "AMD Radeon / Intel Arc / RTX 20–50 (8+ ГБ)".into(),
            target_gpu_en: "AMD Radeon / Intel Arc / RTX 20–50 (8+ GB)".into(),
            min_vram_gb: 8,
            expected_fps_ru: "65–95 FPS (FSR FG 2×)".into(),
            expected_fps_en: "65–95 FPS (FSR FG 2×)".into(),
            recommended_xml_profile: Some("medium".into()),
            is_compile_profile: false,
            options: LaunchOptions {
                preset_id: "FSR31FG2x".into(),
                upscaler: "fsr".into(),
                upscaler_scale: "balanced".into(),
                frame_gen: "2x".into(),
                frame_generator: "fsr".into(),
                fg_backend: "ngx".into(),
                reflex: "on".into(),
                vrs: "foveated".into(),
                title_profile: "balanced".into(),
                texture_detail: "1 level down".into(),
                ..stock_base.clone()
            },
        },
        LaunchPresetInfo {
            id: "UniversalMVFG3x".into(),
            name_ru: "Универсальный MVFG 3× (AMD / Intel / RTX)".into(),
            name_en: "Universal MVFG 3× (Any DX12 GPU)".into(),
            desc_ru: "Трёхкратная генерация кадров по векторам движения на любой DX12 видеокарте + FSR Quality".into(),
            desc_en: "Motion-vector 3× frame generation on any DX12 GPU paired with FSR Quality and Foveated VRS".into(),
            badge: "MVFG 3x".into(),
            category: "fsr".into(),
            preferred_console: None,
            target_gpu_ru: "Любой DX12 GPU (AMD / Intel / RTX 20–30)".into(),
            target_gpu_en: "Any DX12 GPU (AMD / Intel / RTX 20–30)".into(),
            min_vram_gb: 8,
            expected_fps_ru: "85–115 FPS (MVFG 3×)".into(),
            expected_fps_en: "85–115 FPS (MVFG 3×)".into(),
            recommended_xml_profile: Some("medium".into()),
            is_compile_profile: false,
            options: LaunchOptions {
                preset_id: "UniversalMVFG3x".into(),
                upscaler: "fsr".into(),
                upscaler_scale: "quality".into(),
                frame_gen: "3x".into(),
                frame_generator: "mvfg".into(),
                fg_backend: "ngx".into(),
                reflex: "off".into(),
                vrs: "foveated".into(),
                title_profile: "balanced".into(),
                texture_detail: "1 level down".into(),
                ..stock_base.clone()
            },
        },
    ];

    if has_dittosr {
        presets.push(LaunchPresetInfo {
            id: "DittoSRBalanced".into(),
            name_ru: "DittoSR Quality + Ditto FG 2×".into(),
            name_en: "DittoSR Quality + Ditto FG 2×".into(),
            desc_ru: "Альтернативный нейро-апскейлер DittoSR Quality + генерация кадров Ditto 2× (активен при наличии dittosr/)".into(),
            desc_en: "Alternative DittoSR Quality upscaler + Ditto 2× frame generation (available when dittosr/ is installed)".into(),
            badge: "DITTO".into(),
            category: "fsr".into(),
            preferred_console: None,
            target_gpu_ru: "Любой DX12 GPU (требуется папка dittosr)".into(),
            target_gpu_en: "Any DX12 GPU (requires dittosr bundle)".into(),
            min_vram_gb: 8,
            expected_fps_ru: "60–85 FPS (DittoSR + FG 2×)".into(),
            expected_fps_en: "60–85 FPS (DittoSR + FG 2×)".into(),
            recommended_xml_profile: Some("stock".into()),
            is_compile_profile: false,
            options: LaunchOptions {
                preset_id: "DittoSRBalanced".into(),
                upscaler: "dittosr".into(),
                upscaler_scale: "quality".into(),
                frame_gen: "2x".into(),
                frame_generator: "ditto".into(),
                fg_backend: "ngx".into(),
                vrs: "foveated".into(),
                title_profile: "balanced".into(),
                texture_detail: "full".into(),
                ..stock_base.clone()
            },
        });
    }

    // ======================== VISUAL / 1440p ========================
    presets.extend([
        LaunchPresetInfo {
            id: "Visual1440pDLSS".into(),
            name_ru: "1440p Качество (Series X + DLSS Q)".into(),
            name_en: "1440p Quality (Series X + DLSS Q)".into(),
            desc_ru: "Профиль Xbox Series X в 2560×1440 с DLSS Quality, полными текстурами и без VRS/title_tune".into(),
            desc_en: "Xbox Series X profile at 2560×1440 with DLSS Quality, full textures, and untouched console fidelity".into(),
            badge: "1440p Q".into(),
            category: "visual".into(),
            preferred_console: Some(ConsoleModel::SeriesX),
            target_gpu_ru: "NVIDIA RTX 3080 / 4070+ (12+ ГБ VRAM)".into(),
            target_gpu_en: "NVIDIA RTX 3080 / 4070+ (12+ GB VRAM)".into(),
            min_vram_gb: 12,
            expected_fps_ru: "32–48 FPS (чёткий 1440p)".into(),
            expected_fps_en: "32–48 FPS (crisp 1440p)".into(),
            recommended_xml_profile: Some("high".into()),
            is_compile_profile: false,
            options: LaunchOptions {
                preset_id: "Visual1440pDLSS".into(),
                console: ConsoleModel::SeriesX,
                resolution: "2560x1440".into(),
                upscaler: "dlss".into(),
                upscaler_scale: "quality".into(),
                reflex: "on".into(),
                ..stock_base.clone()
            },
        },
        LaunchPresetInfo {
            id: "SeriesXUltra1440".into(),
            name_ru: "Series X Ultra 1440p + DLSS FG 2×".into(),
            name_en: "Series X Ultra 1440p + DLSS FG 2×".into(),
            desc_ru: "Максимальная детализация 2560×1440 (Series X, LOD 1.5×, полные текстуры, DLSS Q + NGX FG 2×)".into(),
            desc_en: "Maximum 2560×1440 fidelity (Series X, 1.5× LOD distance, full textures, DLSS Q + NGX FG 2×)".into(),
            badge: "SERIES X".into(),
            category: "visual".into(),
            preferred_console: Some(ConsoleModel::SeriesX),
            target_gpu_ru: "NVIDIA RTX 4080 / 5070 Ti / 5080 / 5090 (16+ ГБ)".into(),
            target_gpu_en: "NVIDIA RTX 4080 / 5070 Ti / 5080 / 5090 (16+ GB)".into(),
            min_vram_gb: 16,
            expected_fps_ru: "65–100 FPS (1440p Ultra + FG 2×)".into(),
            expected_fps_en: "65–100 FPS (1440p Ultra + FG 2×)".into(),
            recommended_xml_profile: Some("ultra".into()),
            is_compile_profile: false,
            options: LaunchOptions {
                preset_id: "SeriesXUltra1440".into(),
                console: ConsoleModel::SeriesX,
                resolution: "2560x1440".into(),
                upscaler: "dlss".into(),
                upscaler_scale: "quality".into(),
                frame_gen: "2x".into(),
                frame_generator: "dlss".into(),
                fg_backend: "ngx".into(),
                reflex: "boost".into(),
                lod_scale: "1.5".into(),
                ..stock_base.clone()
            },
        },
        // ======================== BOOST & CLARITY ========================
        LaunchPresetInfo {
            id: "CpuLatencyBoost".into(),
            name_ru: "Буст CPU + Минимальный инпут-лаг".into(),
            name_en: "CPU + Ultra-Low Input Latency Boost".into(),
            desc_ru: "Ускоренный отклик камеры и мыши: 6 воркеров рендера, Reflex Boost, hi-res sleep, Foveated VRS: ВКЛ, DSP Reverb: ВЫКЛ, быстрые шейдеры".into(),
            desc_en: "Snappy camera response: 6 subrender workers, Reflex Boost, hi-res sleep, Foveated VRS: ON, DSP Reverb: OFF, fast shaders".into(),
            badge: "CPU BOOST".into(),
            category: "boost".into(),
            preferred_console: Some(ConsoleModel::SeriesS),
            target_gpu_ru: "Любой 6+ ядерный CPU + RTX GPU (8+ ГБ)".into(),
            target_gpu_en: "6+ core CPU + NVIDIA RTX GPU (8+ GB)".into(),
            min_vram_gb: 8,
            expected_fps_ru: "55–85 FPS (отзывчивое управление)".into(),
            expected_fps_en: "55–85 FPS (low latency)".into(),
            recommended_xml_profile: Some("medium".into()),
            is_compile_profile: false,
            options: LaunchOptions {
                preset_id: "CpuLatencyBoost".into(),
                upscaler: "dlss".into(),
                upscaler_scale: "quality".into(),
                reflex: "boost".into(),
                vrs: "foveated".into(),
                title_profile: "turbo".into(),
                subrender_workers: 6,
                kept_max_mb: 768,
                dsp_reverb: false,
                fast_replace_shaders: true,
                hires_sleep: true,
                ..stock_base.clone()
            },
        },
        LaunchPresetInfo {
            id: "GpuStutterFreeBoost".into(),
            name_ru: "Буст без фризов (Smooth Streamline 2×)".into(),
            name_en: "Stutter-Free Boost (Smooth Streamline 2×)".into(),
            desc_ru: "Ровный фрейм-тайм без дёргания персонажа: DLSS Balanced + Streamline 2× + расширенный кэш 1024 МБ + Turbo".into(),
            desc_en: "Zero-stutter frametimes: DLSS Balanced + Streamline 2× + 1024 MB retained view cache + Turbo + fast shaders".into(),
            badge: "NO STUTTER".into(),
            category: "boost".into(),
            preferred_console: Some(ConsoleModel::SeriesS),
            target_gpu_ru: "NVIDIA RTX 30 / 40 / 50 (8+ ГБ VRAM)".into(),
            target_gpu_en: "NVIDIA RTX 30 / 40 / 50 (8+ GB VRAM)".into(),
            min_vram_gb: 8,
            expected_fps_ru: "70–95 FPS (ровный фреймтайм)".into(),
            expected_fps_en: "70–95 FPS (flat frametime)".into(),
            recommended_xml_profile: Some("medium".into()),
            is_compile_profile: false,
            options: LaunchOptions {
                preset_id: "GpuStutterFreeBoost".into(),
                upscaler: "dlss".into(),
                upscaler_scale: "balanced".into(),
                frame_gen: "2x".into(),
                frame_generator: "dlss".into(),
                fg_backend: "streamline".into(),
                reflex: "on".into(),
                vrs: "foveated".into(),
                title_profile: "turbo".into(),
                kept_max_mb: 1024,
                dlss_preset: "K".into(),
                fast_replace_shaders: true,
                ..stock_base.clone()
            },
        },
        LaunchPresetInfo {
            id: "MaxClarity1080p".into(),
            name_ru: "Максимальная чёткость (DLAA + Preset K)".into(),
            name_en: "Maximum Clarity (DLAA Native + Preset K)".into(),
            desc_ru: "Кристальная картинка без мыла: нативное разрешение DLAA, DLSS Preset K, полные текстуры, VRS выключен, OptiScaler XeFG 2× + Streamline".into(),
            desc_en: "Crystal-sharp image: native DLAA, DLSS Preset K, full textures, VRS off, OptiScaler XeFG 2× via Streamline".into(),
            badge: "DLAA K".into(),
            category: "boost".into(),
            preferred_console: None,
            target_gpu_ru: "NVIDIA RTX 3070 / 4070 / 5070+ (8+ ГБ VRAM)".into(),
            target_gpu_en: "NVIDIA RTX 3070 / 4070 / 5070+ (8+ GB VRAM)".into(),
            min_vram_gb: 8,
            expected_fps_ru: "55–85 FPS (эталон чёткости)".into(),
            expected_fps_en: "55–85 FPS (peak sharpness)".into(),
            recommended_xml_profile: Some("high".into()),
            is_compile_profile: false,
            options: LaunchOptions {
                preset_id: "MaxClarity1080p".into(),
                upscaler: "dlss".into(),
                upscaler_scale: "native".into(),
                frame_gen: "2x".into(),
                frame_generator: "dlss".into(),
                fg_backend: "streamline".into(),
                reflex: "on".into(),
                vrs: "off".into(),
                title_profile: "off".into(),
                dlss_preset: "K".into(),
                optiscaler_mode: "dlss_xefg_2x".into(),
                ..stock_base.clone()
            },
        },
        LaunchPresetInfo {
            id: "EsportsMaxFPSBoost".into(),
            name_ru: "Буст Максимум FPS (936p + Ultra Perf + Turbo 3×)".into(),
            name_en: "Max FPS Boost (936p + Ultra Perf + Turbo 3×)".into(),
            desc_ru: "Предельный FPS на слабых GPU или 144+ Гц мониторах: 1664×936, DLSS Ultra Perf, VRS 2×2, текстуры −2 ур., Turbo и Streamline MFG 3×".into(),
            desc_en: "Ceiling FPS for lighter GPUs or high-Hz displays: 1664×936, DLSS Ultra Perf, VRS 2×2, -2 textures, Turbo, Streamline MFG 3×".into(),
            badge: "MAX FPS".into(),
            category: "boost".into(),
            preferred_console: Some(ConsoleModel::SeriesS),
            target_gpu_ru: "Любой RTX (6+ ГБ VRAM) / High-Hz мониторы".into(),
            target_gpu_en: "Any RTX (6+ GB VRAM) / High-Hz displays".into(),
            min_vram_gb: 6,
            expected_fps_ru: "110–170+ FPS".into(),
            expected_fps_en: "110–170+ FPS".into(),
            recommended_xml_profile: Some("low".into()),
            is_compile_profile: false,
            options: LaunchOptions {
                preset_id: "EsportsMaxFPSBoost".into(),
                resolution: "1664x936".into(),
                upscaler: "dlss".into(),
                upscaler_scale: "ultra performance".into(),
                frame_gen: "3x".into(),
                frame_generator: "dlss".into(),
                fg_backend: "streamline".into(),
                reflex: "boost".into(),
                vrs: "2x2".into(),
                title_profile: "turbo".into(),
                texture_detail: "2 levels down".into(),
                kept_max_mb: 1536,
                dsp_reverb: false,
                fast_replace_shaders: true,
                optiscaler_mode: "dlss_sl_mfg_3x".into(),
                ..stock_base.clone()
            },
        },
        // ======================== LOW VRAM ========================
        LaunchPresetInfo {
            id: "LowVramPotato".into(),
            name_ru: "Минимум VRAM 6–8 ГБ (936p + FSR Perf)".into(),
            name_en: "Low VRAM 6–8 GB (936p + FSR Perf)".into(),
            desc_ru: "Безопасный профиль для 6–8 ГБ GPU: 1664×936, FSR Performance, VRS 2×2, текстуры −2 уровня, бюджет 2560 МБ".into(),
            desc_en: "VRAM-safe profile for 6–8 GB GPUs: 1664×936, FSR Performance, VRS 2×2, textures −2 levels, 2560 MB budget".into(),
            badge: "LOW VRAM".into(),
            category: "low_vram".into(),
            preferred_console: Some(ConsoleModel::SeriesS),
            target_gpu_ru: "GPU 6–8 ГБ VRAM (RTX 2060 / 3060 Laptop / RX 6600)".into(),
            target_gpu_en: "6–8 GB VRAM GPUs (RTX 2060 / 3060 Laptop / RX 6600)".into(),
            min_vram_gb: 6,
            expected_fps_ru: "40–60 FPS (минимум VRAM)".into(),
            expected_fps_en: "40–60 FPS (minimal VRAM)".into(),
            recommended_xml_profile: Some("low".into()),
            is_compile_profile: false,
            options: LaunchOptions {
                preset_id: "LowVramPotato".into(),
                console: ConsoleModel::SeriesS,
                resolution: "1664x936".into(),
                stream_budget_mb: Some(2560),
                upscaler: "fsr".into(),
                upscaler_scale: "performance".into(),
                vrs: "2x2".into(),
                title_profile: "turbo".into(),
                texture_detail: "2 levels down".into(),
                lod_scale: "default".into(),
                fast_replace_shaders: true,
                dsp_reverb: false,
                kept_max_mb: 1536,
                ..stock_base.clone()
            },
        },
        // ======================== MAINTENANCE ========================
        LaunchPresetInfo {
            id: "CompileAllShaders".into(),
            name_ru: "Скомпилировать все шейдеры (Офлайн + pack-cache)".into(),
            name_en: "Compile All Shaders (Offline + pack-cache)".into(),
            desc_ru: "Полная офлайн-компиляция всех шейдеров и пайплайнов (LARP_PRELOAD=1) с авто-упаковкой в shaders.pak / blobs.pak".into(),
            desc_en: "Full unattended shader & pipeline compilation (LARP_PRELOAD=1) with automatic pack-cache into shaders.pak / blobs.pak".into(),
            badge: "COMPILE".into(),
            category: "maintenance".into(),
            preferred_console: None,
            target_gpu_ru: "Любой GPU (прогрев кэша до игры или после обновления драйвера)".into(),
            target_gpu_en: "Any GPU (cache warm-up before play or after driver update)".into(),
            min_vram_gb: 6,
            expected_fps_ru: "Прогрев кэша (авто-выход)".into(),
            expected_fps_en: "Cache warm-up (auto-exit)".into(),
            recommended_xml_profile: None,
            is_compile_profile: true,
            options: LaunchOptions {
                preset_id: "CompileAllShaders".into(),
                auto_pack_after_compile: true,
                ..stock_base
            },
        },
    ]);

    presets
}

pub fn builtin_presets() -> Vec<LaunchPresetInfo> {
    builtin_launch_presets_for_port(false)
}

/// Computes the recommended stream budget (in MB) based on real physical VRAM
/// and target console profile when user chose `Auto` (`None`).
pub fn resolve_auto_stream_budget(
    vram_mib: u64,
    console: &ConsoleModel,
    fg_enabled: bool,
    resolution: &str,
) -> u32 {
    if vram_mib == 0 {
        return 0;
    }
    // 6 GB class GPU (5_000..7_600 MiB): explicit safe floor above 2048 MiB TileHeap boot crash threshold.
    if (5_000..7_600).contains(&vram_mib) {
        return if fg_enabled { 2432 } else { 2560 };
    }
    // < 5 GiB or >= 9.5 GiB: let port manage budget automatically (0 = omitted).
    if vram_mib < 5_000 || vram_mib >= 9_800 {
        return 0;
    }
    let heavy_output = fg_enabled
        || matches!(
            resolution,
            "2560x1440" | "3440x1440" | "3840x2160" | "5120x1440"
        );
    // 8 GB class GPU (e.g. RTX 5060 / 4060 / 3070): raised floor to 3840 MiB to eliminate streaming refusals.
    let _ = (console, heavy_output);
    3840
}

/// Resolves the effective `--stream-budget` passed to the port.
/// When `Xbox Series X` is selected on an 8 GB GPU with a Series S preset's
/// default `2816 MiB` budget, lifts it to `3840 MiB` so the title's streamer
/// avoids tight refusal loops on P-cores.
pub fn resolve_effective_stream_budget(opts: &LaunchOptions, vram_mib: u64) -> u32 {
    let fg_enabled = !opts.frame_gen.is_empty() && opts.frame_gen != "off";
    match opts.stream_budget_mb {
        None => resolve_auto_stream_budget(vram_mib, &opts.console, fg_enabled, &opts.resolution),
        Some(2816)
            if opts.console == ConsoleModel::SeriesX && (7_600..9_800).contains(&vram_mib) =>
        {
            3840
        }
        Some(mb) => mb,
    }
}

pub fn default_config() -> LauncherConfig {
    let detected_exes = detect_local_port_exes();
    let detected_games = detect_local_game_dirs();

    let primary_exe = detected_exes
        .iter()
        .find(|p| {
            Path::new(p)
                .file_name()
                .and_then(|s| s.to_str())
                .is_some_and(|n| n.eq_ignore_ascii_case("rage-workshop-port.exe"))
        })
        .cloned()
        .unwrap_or_default();
    let game_dir = detected_games.first().cloned().unwrap_or_default();

    let primary_shader_replace = if !primary_exe.is_empty() {
        infer_shader_replace_dir(Path::new(&primary_exe))
    } else {
        String::new()
    };

    let ports = vec![
        PortProfile {
            id: "my-port".into(),
            name: "RAGE Workshop".into(),
            subtitle: "Основной оптимизированный порт (DX12 • Mosno12/RAGE-WORKSHOP)".into(),
            kind: "primary".into(),
            api: "DX12".into(),
            exe_path: primary_exe.clone(),
            install_dir: String::new(),
            shader_replace_dir: primary_shader_replace,
            mods_dir: String::new(),
            data_dir: String::new(),
            github_repo: "Mosno12/RAGE-WORKSHOP".into(),
            channel: "main".into(),
            installed_version: if primary_exe.is_empty() {
                "not-installed".into()
            } else {
                "local".into()
            },
            pinned_version: None,
            extra_args: String::new(),
            is_builtin: true,
        },
        PortProfile {
            id: "analog-port".into(),
            name: "LarpCity (larp)".into(),
            subtitle: "Порт сообщества с автонастройкой и раздельной папкой (DX12 • git.larpcity.xyz/larpcity/larp)".into(),
            kind: "analog".into(),
            api: "DX12".into(),
            exe_path: String::new(),
            install_dir: String::new(),
            shader_replace_dir: String::new(),
            mods_dir: String::new(),
            data_dir: String::new(),
            github_repo: "https://git.larpcity.xyz/larpcity/larp".into(),
            channel: "main".into(),
            installed_version: "not-installed".into(),
            pinned_version: None,
            extra_args: String::new(),
            is_builtin: true,
        },
    ];

    let default_options = builtin_presets()
        .into_iter()
        .next()
        .expect("builtin presets non-empty")
        .options;

    LauncherConfig {
        version: 5,
        onboarding_completed: false,
        language: Language::Ru,
        theme: ThemeMode::Light,
        skin: SkinId::ViceLight,
        game_dir,
        storage_dir: String::new(),
        ru_dub_backup_dir: String::new(),
        active_port_id: "my-port".into(),
        auto_check_updates: true,
        auto_backup: true,
        github_token: String::new(),
        launch_options: default_options,
        ports,
    }
}

pub fn infer_shader_replace_dir(exe_path: &Path) -> String {
    if let Some(dir) = exe_path.parent() {
        let beside = dir.join("shader-replace");
        if beside.is_dir() {
            return beside.to_string_lossy().to_string();
        }
        if let Some(parent) = dir.parent() {
            let up = parent.join("shader-replace");
            if up.is_dir() {
                return up.to_string_lossy().to_string();
            }
            if let Some(gp) = parent.parent() {
                let up2 = gp.join("shader-replace");
                if up2.is_dir() {
                    return up2.to_string_lossy().to_string();
                }
            }
        }
    }
    String::new()
}

/// Resolves sibling `shader-replace-fast` directory next to `base_sr` (or beside/above `exe_path`).
pub fn resolve_fast_shader_replace_dir(base_sr: &str, exe_path: &Path) -> Option<PathBuf> {
    if !base_sr.trim().is_empty() {
        let base = Path::new(base_sr.trim());
        if let Some(parent) = base.parent() {
            let sibling = parent.join("shader-replace-fast");
            if sibling.is_dir() {
                return Some(sibling);
            }
        }
    }
    if let Some(dir) = exe_path.parent() {
        let beside = dir.join("shader-replace-fast");
        if beside.is_dir() {
            return Some(beside);
        }
        if let Some(parent) = dir.parent() {
            let up = parent.join("shader-replace-fast");
            if up.is_dir() {
                return Some(up);
            }
            if let Some(gp) = parent.parent() {
                let up2 = gp.join("shader-replace-fast");
                if up2.is_dir() {
                    return Some(up2);
                }
            }
        }
    }
    None
}

pub fn normalize_ports(cfg: &mut LauncherConfig) {
    let defaults = default_config().ports;
    let mut primary = cfg
        .ports
        .iter()
        .find(|p| p.id == "my-port")
        .cloned()
        .unwrap_or_else(|| defaults[0].clone());
    let mut analog = cfg
        .ports
        .iter()
        .find(|p| p.id == "analog-port")
        .cloned()
        .unwrap_or_else(|| defaults[1].clone());

    // Auto-migrate stale `...\larp.exe` on `my-port` when `rage-workshop-port.exe` exists beside it
    if !primary.exe_path.trim().is_empty() {
        let p = PathBuf::from(primary.exe_path.trim());
        if p.file_name()
            .and_then(|s| s.to_str())
            .is_some_and(|n| n.eq_ignore_ascii_case("larp.exe"))
        {
            if let Some(dir) = p.parent() {
                let renamed = dir.join("rage-workshop-port.exe");
                if renamed.is_file() {
                    primary.exe_path = renamed.to_string_lossy().to_string();
                }
            }
        }
    }

    primary.name = "RAGE Workshop".into();
    primary.kind = "primary".into();
    primary.api = "DX12".into();
    primary.github_repo = "Mosno12/RAGE-WORKSHOP".into();
    primary.channel = "main".into();
    primary.is_builtin = true;

    analog.name = "LarpCity (larp)".into();
    analog.subtitle = "Порт сообщества с автонастройкой и раздельной папкой (DX12 • git.larpcity.xyz/larpcity/larp)".into();
    analog.kind = "analog".into();
    analog.api = "DX12".into();
    // Auto-migrate legacy GitHub larpcity/larp repo URL -> Gitea at git.larpcity.xyz
    let analog_repo_lower = analog
        .github_repo
        .trim()
        .trim_end_matches('/')
        .trim_end_matches(".git")
        .to_ascii_lowercase();
    if analog_repo_lower.is_empty()
        || analog_repo_lower == "larpcity/larp"
        || analog_repo_lower == "https://github.com/larpcity/larp"
        || analog_repo_lower == "http://github.com/larpcity/larp"
        || analog_repo_lower == "github.com/larpcity/larp"
        || !analog_repo_lower.contains("git.larpcity.xyz")
    {
        analog.github_repo = "https://git.larpcity.xyz/larpcity/larp".into();
    }
    if analog.channel != "main" && analog.channel != "release-candidate" {
        analog.channel = "main".into();
    }
    analog.is_builtin = true;

    cfg.ports = vec![primary, analog];
    if cfg.active_port_id != "my-port" && cfg.active_port_id != "analog-port" {
        cfg.active_port_id = "my-port".into();
    }
    // Schema v1/v2 -> v3 migration: enable `trickle_pause_3d` (pauses E-core compute
    // trickle during active 3D play) and turn off `cpu_profile` (~88k QPC/frame CPU tax;
    // `[SPIKE]` > 65 ms freeze logging stays active at ~0% cost via `LARP_HOSTMEM_LOG=1`).
    if cfg.version < 3 {
        cfg.launch_options.trickle_pause_3d = true;
        cfg.launch_options.cpu_profile = false;
    }
    // Schema v<4 -> v4 migration: normalize invalid legacy upscaler/FG/VRS tokens
    // and ensure Wave 13 fields carry valid defaults.
    if cfg.version < 4 {
        if cfg.launch_options.fg_backend == "native" {
            cfg.launch_options.fg_backend = "ngx".into();
        }
        if cfg.launch_options.upscaler_scale == "ultra-performance" {
            cfg.launch_options.upscaler_scale = "ultra performance".into();
        }
        if cfg.launch_options.upscaler == "xess" {
            cfg.launch_options.upscaler = "dlss".into();
        }
        if cfg.launch_options.vrs == "uniform" {
            cfg.launch_options.vrs = "1x2".into();
        }
        if cfg.launch_options.dlss_preset.trim().is_empty() {
            cfg.launch_options.dlss_preset = "auto".into();
        }
        if cfg.launch_options.lod_scale.trim().is_empty() {
            cfg.launch_options.lod_scale = "default".into();
        }
        cfg.version = 5;
    }
    // Always migrate legacy preset id `FirstLaunchCompile` -> `CompileAllShaders`
    // and ensure `preload_threads`, `optiscaler_mode`, and `shader_compile_mode` carry valid defaults.
    if cfg.launch_options.preset_id == "FirstLaunchCompile" {
        cfg.launch_options.preset_id = "CompileAllShaders".into();
    }
    if cfg.launch_options.preload_threads.trim().is_empty() {
        cfg.launch_options.preload_threads = "auto".into();
    }
    if cfg.launch_options.optiscaler_mode.trim().is_empty() {
        cfg.launch_options.optiscaler_mode = "auto".into();
    }
    if cfg.launch_options.shader_compile_mode.trim().is_empty() {
        cfg.launch_options.shader_compile_mode = "precompile_all".into();
    }
    if cfg.launch_options.optiscaler_shortcut_key.trim().is_empty() {
        cfg.launch_options.optiscaler_shortcut_key = "0x24".into();
    }
    if cfg.launch_options.resolution == "1600x900" {
        cfg.launch_options.resolution = "1664x936".into();
    }
}

pub fn load_config_from(path: &Path) -> LauncherConfig {
    if let Ok(text) = fs::read_to_string(path) {
        if let Ok(mut cfg) = serde_json::from_str::<LauncherConfig>(&text) {
            let prev_ver = cfg.version;
            let prev_preset = cfg.launch_options.preset_id.clone();
            let prev_res = cfg.launch_options.resolution.clone();
            let prev_analog_repo = cfg
                .ports
                .iter()
                .find(|p| p.id == "analog-port")
                .map(|p| p.github_repo.clone())
                .unwrap_or_default();
            normalize_ports(&mut cfg);
            let next_analog_repo = cfg
                .ports
                .iter()
                .find(|p| p.id == "analog-port")
                .map(|p| p.github_repo.clone())
                .unwrap_or_default();
            if cfg.version != prev_ver
                || cfg.launch_options.preset_id != prev_preset
                || cfg.launch_options.resolution != prev_res
                || next_analog_repo != prev_analog_repo
            {
                let _ = save_config_to(path, &cfg);
            }
            return cfg;
        }
    }
    default_config()
}

pub fn save_config_to(path: &Path, cfg: &LauncherConfig) -> Result<(), String> {
    if let Some(parent) = path.parent() {
        fs::create_dir_all(parent).map_err(|e| format!("create config dir failed: {e}"))?;
    }
    let json = serde_json::to_string_pretty(cfg).map_err(|e| format!("serialize config: {e}"))?;
    let tmp = path.with_extension("json.tmp");
    fs::write(&tmp, &json).map_err(|e| format!("write temp config: {e}"))?;
    fs::rename(&tmp, path).map_err(|e| format!("rename temp config: {e}"))?;
    Ok(())
}

pub fn load_config() -> LauncherConfig {
    load_config_from(&config_file_path())
}

pub fn save_config(cfg: &LauncherConfig) -> Result<(), String> {
    save_config_to(&config_file_path(), cfg)
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn config_round_trip_atomic() {
        let dir = tempfile::tempdir().unwrap();
        let path = dir.path().join("launcher-config.json");
        let mut cfg = default_config();
        cfg.onboarding_completed = true;
        cfg.theme = ThemeMode::Dark;
        cfg.skin = SkinId::ViceNight;
        cfg.language = Language::En;
        save_config_to(&path, &cfg).unwrap();
        let loaded = load_config_from(&path);
        assert!(loaded.onboarding_completed);
        assert_eq!(loaded.theme, ThemeMode::Dark);
        assert_eq!(loaded.skin, SkinId::ViceNight);
        assert_eq!(loaded.language, Language::En);
        assert_eq!(loaded.ports[0].github_repo, "Mosno12/RAGE-WORKSHOP");
        assert_eq!(
            loaded.ports[1].github_repo,
            "https://git.larpcity.xyz/larpcity/larp"
        );
        assert_eq!(loaded.ports[0].pinned_version, None);
        assert_eq!(loaded.ports[1].pinned_version, None);
    }

    #[test]
    fn migrates_legacy_larpcity_github_repo_to_gitea_and_persists_pinned_version() {
        let dir = tempfile::tempdir().unwrap();
        let path = dir.path().join("launcher-config.json");
        let mut cfg = default_config();
        cfg.ports[1].github_repo = "larpcity/larp".into();
        cfg.ports[1].pinned_version = Some("v1.3.1-rc.3".into());
        save_config_to(&path, &cfg).unwrap();

        let loaded = load_config_from(&path);
        assert_eq!(
            loaded.ports[1].github_repo,
            "https://git.larpcity.xyz/larpcity/larp"
        );
        assert_eq!(loaded.ports[1].pinned_version.as_deref(), Some("v1.3.1-rc.3"));

        // Also test full GitHub URL migration
        let mut cfg2 = loaded;
        cfg2.ports[1].github_repo = "https://github.com/larpcity/larp".into();
        normalize_ports(&mut cfg2);
        assert_eq!(
            cfg2.ports[1].github_repo,
            "https://git.larpcity.xyz/larpcity/larp"
        );
    }

    #[test]
    fn auto_stream_budget_respects_vram_tiers() {
        // Unknown GPU VRAM -> 0 (omit flag, let port decide)
        assert_eq!(
            resolve_auto_stream_budget(0, &ConsoleModel::SeriesS, false, "1920x1080"),
            0
        );
        // 6 GB class GPU (5_000..7_600 MiB): safe floor above 2048 MiB TileHeap crash threshold
        assert_eq!(
            resolve_auto_stream_budget(6144, &ConsoleModel::SeriesS, false, "1920x1080"),
            2560
        );
        assert_eq!(
            resolve_auto_stream_budget(6144, &ConsoleModel::SeriesS, true, "1920x1080"),
            2432
        );
        assert_eq!(
            resolve_auto_stream_budget(5600, &ConsoleModel::SeriesX, false, "1920x1080"),
            2560
        );
        assert_eq!(
            resolve_auto_stream_budget(5600, &ConsoleModel::SeriesX, true, "2560x1440"),
            2432
        );
        // 8 GB class GPU (RTX 5060 / 4060 / 3070): raised 3840 MiB floor across Series S/X and 1080p/heavy outputs
        assert_eq!(
            resolve_auto_stream_budget(7895, &ConsoleModel::SeriesS, false, "1920x1080"),
            3840
        );
        assert_eq!(
            resolve_auto_stream_budget(7895, &ConsoleModel::SeriesS, true, "1920x1080"),
            3840
        );
        assert_eq!(
            resolve_auto_stream_budget(7895, &ConsoleModel::SeriesS, false, "2560x1440"),
            3840
        );
        assert_eq!(
            resolve_auto_stream_budget(7895, &ConsoleModel::SeriesS, false, "3440x1440"),
            3840
        );
        assert_eq!(
            resolve_auto_stream_budget(7895, &ConsoleModel::SeriesS, false, "5120x1440"),
            3840
        );
        assert_eq!(
            resolve_auto_stream_budget(7895, &ConsoleModel::SeriesX, false, "1920x1080"),
            3840
        );
        assert_eq!(
            resolve_auto_stream_budget(7895, &ConsoleModel::SeriesX, true, "1920x1080"),
            3840
        );
        assert_eq!(
            resolve_auto_stream_budget(7895, &ConsoleModel::SeriesX, false, "3440x1440"),
            3840
        );
        assert_eq!(
            resolve_auto_stream_budget(7895, &ConsoleModel::SeriesX, false, "5120x1440"),
            3840
        );
        // >= 10 GB GPU -> 0 (let port auto-scale)
        assert_eq!(
            resolve_auto_stream_budget(12288, &ConsoleModel::SeriesX, false, "1920x1080"),
            0
        );

        // DLSS3x uses Auto (None) stream budget -> 3840 on 8GB, 0 on 12GB.
        let mut opts = builtin_presets()
            .into_iter()
            .find(|p| p.id == "DLSS3x")
            .unwrap()
            .options;
        assert_eq!(opts.stream_budget_mb, None);
        assert_eq!(resolve_effective_stream_budget(&opts, 7895), 3840);
        assert_eq!(resolve_effective_stream_budget(&opts, 12288), 0);
        opts.console = ConsoleModel::SeriesX;
        assert_eq!(resolve_effective_stream_budget(&opts, 7895), 3840);
        opts.frame_gen = "off".into();
        assert_eq!(resolve_effective_stream_budget(&opts, 7895), 3840);

        // Explicit 2816 on Series X + 8GB lifts to 3840
        opts.stream_budget_mb = Some(2816);
        assert_eq!(resolve_effective_stream_budget(&opts, 7895), 3840);
        opts.resolution = "3440x1440".into();
        assert_eq!(resolve_effective_stream_budget(&opts, 7895), 3840);
        opts.stream_budget_mb = Some(3072);
        assert_eq!(resolve_effective_stream_budget(&opts, 7895), 3072);

        // LowVramPotato carries explicit 2560 MiB + 1536 kept_max_mb
        let low_vram = builtin_presets()
            .into_iter()
            .find(|p| p.id == "LowVramPotato")
            .unwrap()
            .options;
        assert_eq!(low_vram.resolution, "1664x936");
        assert_eq!(low_vram.stream_budget_mb, Some(2560));
        assert_eq!(low_vram.kept_max_mb, 1536);
        assert_eq!(resolve_effective_stream_budget(&low_vram, 6144), 2560);
    }

    #[test]
    fn builtin_preset_catalog_has_all_presets_and_invariants() {
        let base = builtin_launch_presets_for_port(false);
        let with_ditto = builtin_launch_presets_for_port(true);
        assert_eq!(base.len(), 25, "25 shipped presets without dittosr");
        assert_eq!(with_ditto.len(), 26, "26 presets with conditional DittoSRBalanced");
        assert!(!base.iter().any(|p| p.id == "DittoSRBalanced"));
        assert!(with_ditto.iter().any(|p| p.id == "DittoSRBalanced"));

        let expected_ids = [
            "Native1080Stock",
            "Native1080Turbo",
            "CustomF10",
            "BalancedFPS",
            "UltraFPS1080",
            "QualityVisual",
            "OptiStreamlineXeFG2x",
            "OptiStreamlineMFG3x",
            "OptiStreamlineXeFG3x",
            "OptiUltraClarity1440p",
            "DLSSBalanced2x",
            "DLSS3x",
            "DLSS4xMax",
            "DLSS6xBlackwell",
            "FSR1080Turbo",
            "FSR31FG2x",
            "UniversalMVFG3x",
            "DittoSRBalanced",
            "Visual1440pDLSS",
            "SeriesXUltra1440",
            "CpuLatencyBoost",
            "GpuStutterFreeBoost",
            "MaxClarity1080p",
            "EsportsMaxFPSBoost",
            "LowVramPotato",
            "CompileAllShaders",
        ];
        for id in expected_ids {
            assert!(
                with_ditto.iter().any(|p| p.id == id),
                "missing preset {id}"
            );
        }

        // Check universal invariants across every preset
        for p in &with_ditto {
            assert_eq!(p.id, p.options.preset_id);
            assert!(!p.options.dev_log, "dev_log must default OFF in {}", p.id);
            assert!(p.options.hires_sleep, "hires_sleep must default ON in {}", p.id);
            assert_eq!(p.options.preload_threads, "auto");
            assert!(
                p.options.fg_backend == "ngx" || p.options.fg_backend == "streamline",
                "unexpected fg_backend {} in {}",
                p.options.fg_backend,
                p.id
            );
            assert!(!p.target_gpu_ru.is_empty() && !p.target_gpu_en.is_empty());
            assert!(!p.expected_fps_ru.is_empty() && !p.expected_fps_en.is_empty());
            assert!(p.min_vram_gb >= 6);
            if p.options.title_profile != "off" {
                assert_eq!(
                    p.options.lod_scale, "default",
                    "preset {} must not compound title_profile with lod_scale",
                    p.id
                );
            }
            if p.id == "CompileAllShaders" {
                assert!(p.is_compile_profile);
                assert_eq!(p.category, "maintenance");
                assert_eq!(p.preferred_console, None);
            } else {
                assert!(!p.is_compile_profile);
            }
            if p.id == "CustomF10" {
                assert!(p.options.custom_f10_mode);
            } else {
                assert!(!p.options.custom_f10_mode);
            }
        }

        // Verify v1.4.0 preset fixes & invariants
        let find = |id: &str| with_ditto.iter().find(|p| p.id == id).unwrap();
        assert_eq!(find("OptiStreamlineMFG3x").options.optiscaler_mode, "dlss_sl_mfg_3x");
        assert_eq!(find("OptiStreamlineMFG3x").options.frame_gen, "3x");
        assert_eq!(find("OptiStreamlineMFG3x").options.fg_backend, "streamline");
        assert_eq!(find("OptiStreamlineXeFG3x").options.frame_gen, "3x");
        assert_eq!(find("MaxClarity1080p").options.optiscaler_mode, "dlss_xefg_2x");
        assert_eq!(find("EsportsMaxFPSBoost").options.frame_gen, "3x");
        assert_eq!(find("EsportsMaxFPSBoost").options.optiscaler_mode, "dlss_sl_mfg_3x");
        assert!(find("CpuLatencyBoost").desc_ru.contains("Foveated VRS: ВКЛ"));
        assert!(find("CpuLatencyBoost").desc_ru.contains("DSP Reverb: ВЫКЛ"));
        assert_eq!(find("Native1080Stock").options.optiscaler_shortcut_key, "0x24");
        assert!(find("Native1080Stock").options.optiscaler_manual_input_polling);
        assert!(!find("Native1080Stock").options.auto_apply_graphics_profile);

        // Verify Series X visual presets and Series S low-VRAM preset preferred_console
        assert_eq!(find("Visual1440pDLSS").preferred_console, Some(ConsoleModel::SeriesX));
        assert_eq!(find("SeriesXUltra1440").preferred_console, Some(ConsoleModel::SeriesX));
        assert_eq!(find("SeriesXUltra1440").options.lod_scale, "1.5");
        assert_eq!(find("LowVramPotato").preferred_console, Some(ConsoleModel::SeriesS));

        // Verify port_has_dittosr detects dittosr beside exe
        let tmp = tempfile::tempdir().unwrap();
        let bin = tmp.path().join("bin");
        fs::create_dir_all(&bin).unwrap();
        let exe = bin.join("rage-workshop-port.exe");
        fs::write(&exe, b"MZ").unwrap();
        let mut port = default_config().ports.remove(0);
        port.exe_path = exe.to_string_lossy().to_string();
        assert!(!port_has_dittosr(&port));
        fs::create_dir_all(bin.join("dittosr")).unwrap();
        assert!(port_has_dittosr(&port));
    }

    #[test]
    fn migrates_legacy_first_launch_compile_and_backcompat_serde_defaults() {
        let tmp = tempfile::tempdir().unwrap();
        let path = tmp.path().join("launcher-config.json");

        let mut base = default_config();
        base.launch_options.preset_id = "FirstLaunchCompile".into();
        base.launch_options.resolution = "1600x900".into();

        // Strip all 5 new fields to simulate an existing v4 config from disk
        let mut val = serde_json::to_value(&base).unwrap();
        let lo = val.get_mut("launchOptions").unwrap().as_object_mut().unwrap();
        lo.remove("mfgUnlocker");
        lo.remove("preloadThreads");
        lo.remove("customF10Mode");
        lo.remove("hiresSleep");
        lo.remove("devLog");
        fs::write(&path, serde_json::to_string_pretty(&val).unwrap()).unwrap();

        let loaded = load_config_from(&path);
        assert_eq!(loaded.launch_options.preset_id, "CompileAllShaders");
        assert_eq!(loaded.launch_options.resolution, "1664x936");
        assert!(!loaded.launch_options.mfg_unlocker);
        assert_eq!(loaded.launch_options.preload_threads, "auto");
        assert!(!loaded.launch_options.custom_f10_mode);
        assert!(loaded.launch_options.hires_sleep);
        assert!(!loaded.launch_options.dev_log);

        // Migration persisted cleanly to disk
        let persisted: LauncherConfig =
            serde_json::from_str(&fs::read_to_string(&path).unwrap()).unwrap();
        assert_eq!(persisted.launch_options.preset_id, "CompileAllShaders");
    }

    #[test]
    fn custom_storage_dir_resolves_all_subdirs() {
        let mut cfg = default_config();
        assert_eq!(cfg.ports.len(), 2);
        assert!(storage_env_pairs(&cfg).is_empty());
        assert_eq!(resolve_larp_data_root(&cfg), larp_local_dir().join("data"));
        assert_eq!(resolve_larp_cache_dir(&cfg), larp_local_dir().join("cache"));
        assert_eq!(resolve_workshop_root(&cfg), app_data_dir());

        let tmp = tempfile::tempdir().unwrap();
        let custom = tmp.path().join("RAGEData");
        cfg.storage_dir = custom.to_string_lossy().to_string();
        assert_eq!(
            resolve_larp_data_root(&cfg),
            custom.join("rage-workshop").join("data")
        );
        assert_eq!(
            resolve_larp_cache_dir(&cfg),
            custom.join("rage-workshop").join("cache")
        );
        assert_eq!(resolve_workshop_root(&cfg), custom);
        let pairs = storage_env_pairs(&cfg);
        assert_eq!(pairs.len(), 2);
        assert_eq!(pairs[0].0, "LARP_DATA_DIR");
        assert_eq!(pairs[1].0, "LARP_CACHE_DIR");

        // Switching to analog-port isolates data & cache under ports/larp/
        cfg.active_port_id = "analog-port".into();
        assert_eq!(
            resolve_larp_data_root(&cfg),
            custom.join("ports").join("larp").join("data")
        );
        assert_eq!(
            resolve_larp_cache_dir(&cfg),
            custom.join("ports").join("larp").join("cache")
        );

        let cfg_file = tmp.path().join("cfg.json");
        save_config_to(&cfg_file, &cfg).unwrap();
        let reloaded = load_config_from(&cfg_file);
        assert_eq!(reloaded.storage_dir, cfg.storage_dir);
        assert_eq!(reloaded.ports.len(), 2);
    }

    #[test]
    fn migrates_legacy_larp_exe_to_rage_workshop_port() {
        let tmp = tempfile::tempdir().unwrap();
        let old_exe = tmp.path().join("larp.exe");
        let new_exe = tmp.path().join("rage-workshop-port.exe");
        fs::write(&old_exe, b"MZ").unwrap();
        fs::write(&new_exe, b"MZ").unwrap();

        let mut cfg = default_config();
        cfg.ports[0].exe_path = old_exe.to_string_lossy().to_string();
        normalize_ports(&mut cfg);
        assert_eq!(cfg.ports[0].exe_path, new_exe.to_string_lossy().to_string());
    }

    #[test]
    fn migrates_v1_v2_config_and_persists_to_disk_without_overwriting_v4_choice() {
        let tmp = tempfile::tempdir().unwrap();
        let path = tmp.path().join("launcher-config.json");

        // v1 with trickle_pause_3d=false and cpu_profile=true -> migrated to v4 and persisted.
        let mut v1 = default_config();
        v1.version = 1;
        v1.launch_options.trickle_pause_3d = false;
        v1.launch_options.cpu_profile = true;
        save_config_to(&path, &v1).unwrap();
        let migrated = load_config_from(&path);
        assert_eq!(migrated.version, 5);
        assert!(migrated.launch_options.trickle_pause_3d);
        assert!(!migrated.launch_options.cpu_profile);
        let raw_on_disk = fs::read_to_string(&path).unwrap();
        let persisted: LauncherConfig = serde_json::from_str(&raw_on_disk).unwrap();
        assert_eq!(persisted.version, 5);
        assert!(persisted.launch_options.trickle_pause_3d);
        assert!(!persisted.launch_options.cpu_profile);

        // v2 with cpu_profile=true -> migrated to v5 with cpu_profile=false.
        let mut v2 = default_config();
        v2.version = 2;
        v2.launch_options.cpu_profile = true;
        save_config_to(&path, &v2).unwrap();
        let migrated_v2 = load_config_from(&path);
        assert_eq!(migrated_v2.version, 5);
        assert!(!migrated_v2.launch_options.cpu_profile);

        // Once on v5, explicit user overrides are preserved.
        let mut v4_custom = migrated_v2;
        v4_custom.launch_options.trickle_pause_3d = false;
        v4_custom.launch_options.cpu_profile = true;
        v4_custom.launch_options.dsp_reverb = false;
        v4_custom.launch_options.no_tearing = true;
        v4_custom.launch_options.fast_replace_shaders = true;
        save_config_to(&path, &v4_custom).unwrap();
        let reloaded = load_config_from(&path);
        assert_eq!(reloaded.version, 5);
        assert!(!reloaded.launch_options.trickle_pause_3d);
        assert!(reloaded.launch_options.cpu_profile);
        assert!(!reloaded.launch_options.dsp_reverb);
        assert!(reloaded.launch_options.no_tearing);
        assert!(reloaded.launch_options.fast_replace_shaders);
    }

    #[test]
    fn migrates_v3_legacy_tokens_to_v4_and_preserves_defaults_and_analog_channel() {
        let tmp = tempfile::tempdir().unwrap();
        let path = tmp.path().join("launcher-config.json");

        // Simulate a real v3 JSON file on disk that lacks the 5 new Wave 13 fields
        // and carries all 4 invalid legacy tokens plus an RC channel on analog-port.
        let mut base = default_config();
        base.version = 3;
        base.launch_options.trickle_pause_3d = false;
        base.launch_options.cpu_profile = true;
        base.launch_options.fg_backend = "native".into();
        base.launch_options.upscaler_scale = "ultra-performance".into();
        base.launch_options.upscaler = "xess".into();
        base.launch_options.vrs = "uniform".into();
        base.ports[1].channel = "release-candidate".into();

        let mut val = serde_json::to_value(&base).unwrap();
        let lo = val.get_mut("launchOptions").unwrap().as_object_mut().unwrap();
        lo.remove("dlssPreset");
        lo.remove("lodScale");
        lo.remove("dspReverb");
        lo.remove("noTearing");
        lo.remove("fastReplaceShaders");
        fs::write(&path, serde_json::to_string_pretty(&val).unwrap()).unwrap();

        let loaded = load_config_from(&path);
        assert_eq!(loaded.version, 5);
        // Legacy v3 tokens normalized
        assert_eq!(loaded.launch_options.fg_backend, "ngx");
        assert_eq!(loaded.launch_options.upscaler_scale, "ultra performance");
        assert_eq!(loaded.launch_options.upscaler, "dlss");
        assert_eq!(loaded.launch_options.vrs, "1x2");
        // Explicit v3 toggles NOT overwritten by v<3 branch
        assert!(!loaded.launch_options.trickle_pause_3d);
        assert!(loaded.launch_options.cpu_profile);
        // Backward-compatible serde defaults for new Wave 13 fields
        assert_eq!(loaded.launch_options.dlss_preset, "auto");
        assert_eq!(loaded.launch_options.lod_scale, "default");
        assert!(loaded.launch_options.dsp_reverb);
        assert!(!loaded.launch_options.no_tearing);
        assert!(!loaded.launch_options.fast_replace_shaders);
        // Analog port RC channel preserved; primary port stays main
        assert_eq!(loaded.ports[0].channel, "main");
        assert_eq!(loaded.ports[1].channel, "release-candidate");

        // Confirm migrated v4 schema persisted cleanly to disk
        let persisted: LauncherConfig =
            serde_json::from_str(&fs::read_to_string(&path).unwrap()).unwrap();
        assert_eq!(persisted.version, 5);
        assert_eq!(persisted.launch_options.fg_backend, "ngx");
        assert_eq!(persisted.launch_options.upscaler_scale, "ultra performance");

        // All built-in presets with active title_profile keep lod_scale == "default"
        // to avoid compounding below 0.35.
        for preset in builtin_presets() {
            if preset.options.title_profile != "off" {
                assert_eq!(
                    preset.options.lod_scale, "default",
                    "preset {} must keep lod_scale=default when title_profile!=off",
                    preset.id
                );
            }
        }
    }
}
