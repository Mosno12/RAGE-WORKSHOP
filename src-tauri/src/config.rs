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

pub fn builtin_presets() -> Vec<LaunchPresetInfo> {
    let stock_base = LaunchOptions {
        preset_id: "Native1080Stock".into(),
        console: ConsoleModel::SeriesS,
        resolution: "1920x1080".into(),
        stream_budget_mb: None,
        upscaler: "off".into(),
        upscaler_scale: "quality".into(),
        frame_gen: "off".into(),
        frame_generator: "dlss".into(),
        fg_backend: "streamline".into(),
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
    };

    vec![
        LaunchPresetInfo {
            id: "Native1080Stock".into(),
            name_ru: "Нативный 1080p (Сток)".into(),
            name_en: "Native 1080p (Stock)".into(),
            desc_ru: "100% оригинальная графика консоли (1920×1080, без DLSS/VRS, полные текстуры, адаптивный бюджет VRAM)".into(),
            desc_en: "100% stock console visuals (1920×1080, no DLSS/VRS, full textures, VRAM-adaptive stream budget)".into(),
            badge: "STOCK".into(),
            options: stock_base.clone(),
        },
        LaunchPresetInfo {
            id: "QualityVisual".into(),
            name_ru: "Качество DLSS (Без FG)".into(),
            name_en: "DLSS Quality (No FG)".into(),
            desc_ru: "Максимальная чёткость с DLSS Quality, полными текстурами и повышенным базовым FPS (+35..55%)".into(),
            desc_en: "High visual clarity with DLSS Quality, full textures, and +35..55% base FPS headroom".into(),
            badge: "DLSS".into(),
            options: LaunchOptions {
                preset_id: "QualityVisual".into(),
                upscaler: "dlss".into(),
                upscaler_scale: "quality".into(),
                reflex: "on".into(),
                ..stock_base.clone()
            },
        },
        LaunchPresetInfo {
            id: "FSR1080Turbo".into(),
            name_ru: "FSR 3.1 Turbo (AMD / Универсальный)".into(),
            name_en: "FSR 3.1 Turbo (Universal)".into(),
            desc_ru: "Стабильные 30+ FPS на любых GPU: FSR 3.1 Quality + Foveated VRS + профиль Turbo".into(),
            desc_en: "Smooth 30+ base FPS on any GPU: FSR 3.1 Quality + Foveated VRS + Turbo profile".into(),
            badge: "FSR 3.1".into(),
            options: LaunchOptions {
                preset_id: "FSR1080Turbo".into(),
                stream_budget_mb: Some(2816),
                upscaler: "fsr".into(),
                upscaler_scale: "quality".into(),
                vrs: "foveated".into(),
                title_profile: "turbo".into(),
                texture_detail: "1 level down".into(),
                ..stock_base.clone()
            },
        },
        LaunchPresetInfo {
            id: "Native1080Turbo".into(),
            name_ru: "Нативный 1080p Turbo (Без DLSS)".into(),
            name_en: "Native 1080p Turbo (No DLSS)".into(),
            desc_ru: "Чистый нативный рендер без апскейлера с Foveated VRS и оптимизацией сцены Turbo".into(),
            desc_en: "Native TAA render without external upscaler, using Foveated VRS and Turbo profile".into(),
            badge: "TURBO".into(),
            options: LaunchOptions {
                preset_id: "Native1080Turbo".into(),
                stream_budget_mb: Some(2816),
                vrs: "foveated".into(),
                title_profile: "turbo".into(),
                texture_detail: "1 level down".into(),
                ..stock_base.clone()
            },
        },
        LaunchPresetInfo {
            id: "DLSS3x".into(),
            name_ru: "DLSS Quality + MFG 3×".into(),
            name_en: "DLSS Quality + MFG 3×".into(),
            desc_ru: "80–100+ итоговых FPS на RTX 40/50: DLSS Quality + Streamline MFG 3× + Reflex Boost".into(),
            desc_en: "80–100+ output FPS on RTX 40/50: DLSS Quality + Streamline MFG 3× + Reflex Boost".into(),
            badge: "MFG 3×".into(),
            options: LaunchOptions {
                preset_id: "DLSS3x".into(),
                stream_budget_mb: Some(2816),
                upscaler: "dlss".into(),
                upscaler_scale: "quality".into(),
                frame_gen: "3x".into(),
                frame_generator: "dlss".into(),
                fg_backend: "streamline".into(),
                reflex: "boost".into(),
                vrs: "foveated".into(),
                title_profile: "turbo".into(),
                texture_detail: "1 level down".into(),
                ..stock_base.clone()
            },
        },
        LaunchPresetInfo {
            id: "DLSS4xMax".into(),
            name_ru: "DLSS Perf + MFG 4× Max".into(),
            name_en: "DLSS Perf + MFG 4× Max".into(),
            desc_ru: "Максимальный потолок FPS с DLSS Performance + MFG 4× + Reflex Boost".into(),
            desc_en: "Maximum output FPS ceiling with DLSS Performance + MFG 4× + Reflex Boost".into(),
            badge: "MFG 4×".into(),
            options: LaunchOptions {
                preset_id: "DLSS4xMax".into(),
                stream_budget_mb: Some(2816),
                upscaler: "dlss".into(),
                upscaler_scale: "performance".into(),
                frame_gen: "4x".into(),
                frame_generator: "dlss".into(),
                fg_backend: "streamline".into(),
                reflex: "boost".into(),
                vrs: "foveated".into(),
                title_profile: "turbo".into(),
                texture_detail: "1 level down".into(),
                ..stock_base.clone()
            },
        },
        LaunchPresetInfo {
            id: "FirstLaunchCompile".into(),
            name_ru: "Первый запуск (Компиляция + pack-cache)".into(),
            name_en: "First Launch (Compile + pack-cache)".into(),
            desc_ru: "Прогрев всех шейдеров и пайплайнов с автоматической упаковкой в shaders.pak / blobs.pak после выхода".into(),
            desc_en: "Warms shader & pipeline caches and automatically packs shaders.pak / blobs.pak on exit".into(),
            badge: "INIT".into(),
            options: LaunchOptions {
                preset_id: "FirstLaunchCompile".into(),
                auto_pack_after_compile: true,
                ..stock_base
            },
        },
    ]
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
    // < 7.5 GiB or >= 9.5 GiB: let port manage budget automatically (0 = omitted).
    if vram_mib < 7_600 || vram_mib >= 9_800 {
        return 0;
    }
    let heavy_output = fg_enabled || resolution == "2560x1440" || resolution == "3840x2160";
    // 8 GB class GPU (e.g. RTX 5060 / 4060 / 3070)
    match console {
        ConsoleModel::SeriesX => {
            if heavy_output {
                3456
            } else {
                3584
            }
        }
        ConsoleModel::SeriesS => {
            if heavy_output {
                3520
            } else {
                3648
            }
        }
    }
}

/// Resolves the effective `--stream-budget` passed to the port.
/// When `Xbox Series X` is selected on an 8 GB GPU with a Series S preset's
/// default `2816 MiB` budget, lifts it to `3328` (with FG/1440p+) or `3456`
/// (1080p) so the title's streamer avoids tight refusal loops on P-cores.
pub fn resolve_effective_stream_budget(opts: &LaunchOptions, vram_mib: u64) -> u32 {
    let fg_enabled = !opts.frame_gen.is_empty() && opts.frame_gen != "off";
    let heavy_output =
        fg_enabled || opts.resolution == "2560x1440" || opts.resolution == "3840x2160";
    match opts.stream_budget_mb {
        None => resolve_auto_stream_budget(vram_mib, &opts.console, fg_enabled, &opts.resolution),
        Some(2816)
            if opts.console == ConsoleModel::SeriesX && (7_600..9_800).contains(&vram_mib) =>
        {
            if heavy_output {
                3328
            } else {
                3456
            }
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
            extra_args: String::new(),
            is_builtin: true,
        },
        PortProfile {
            id: "analog-port".into(),
            name: "LarpCity (larp)".into(),
            subtitle: "Порт сообщества с автонастройкой и раздельной папкой (DX12 • larpcity/larp)".into(),
            kind: "analog".into(),
            api: "DX12".into(),
            exe_path: String::new(),
            install_dir: String::new(),
            shader_replace_dir: String::new(),
            mods_dir: String::new(),
            data_dir: String::new(),
            github_repo: "larpcity/larp".into(),
            channel: "main".into(),
            installed_version: "not-installed".into(),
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
        version: 4,
        onboarding_completed: false,
        language: Language::Ru,
        theme: ThemeMode::Light,
        skin: SkinId::ViceLight,
        game_dir,
        storage_dir: String::new(),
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
    analog.kind = "analog".into();
    analog.api = "DX12".into();
    analog.github_repo = "larpcity/larp".into();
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
        cfg.version = 4;
    }
}

pub fn load_config_from(path: &Path) -> LauncherConfig {
    if let Ok(text) = fs::read_to_string(path) {
        if let Ok(mut cfg) = serde_json::from_str::<LauncherConfig>(&text) {
            let prev_ver = cfg.version;
            normalize_ports(&mut cfg);
            if cfg.version != prev_ver {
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
        assert_eq!(loaded.ports[1].github_repo, "larpcity/larp");
    }

    #[test]
    fn auto_stream_budget_respects_vram_tiers() {
        assert_eq!(
            resolve_auto_stream_budget(6144, &ConsoleModel::SeriesS, false, "1920x1080"),
            0
        );
        assert_eq!(
            resolve_auto_stream_budget(7895, &ConsoleModel::SeriesS, false, "1920x1080"),
            3648
        );
        assert_eq!(
            resolve_auto_stream_budget(7895, &ConsoleModel::SeriesS, true, "1920x1080"),
            3520
        );
        assert_eq!(
            resolve_auto_stream_budget(7895, &ConsoleModel::SeriesS, false, "2560x1440"),
            3520
        );
        assert_eq!(
            resolve_auto_stream_budget(7895, &ConsoleModel::SeriesX, false, "1920x1080"),
            3584
        );
        assert_eq!(
            resolve_auto_stream_budget(7895, &ConsoleModel::SeriesX, true, "1920x1080"),
            3456
        );
        assert_eq!(
            resolve_auto_stream_budget(12288, &ConsoleModel::SeriesX, false, "1920x1080"),
            0
        );

        let mut opts = builtin_presets()
            .into_iter()
            .find(|p| p.id == "DLSS3x")
            .unwrap()
            .options;
        assert_eq!(resolve_effective_stream_budget(&opts, 7895), 2816);
        opts.console = ConsoleModel::SeriesX;
        assert_eq!(resolve_effective_stream_budget(&opts, 7895), 3328);
        opts.frame_gen = "off".into();
        assert_eq!(resolve_effective_stream_budget(&opts, 7895), 3456);
        opts.stream_budget_mb = Some(3072);
        assert_eq!(resolve_effective_stream_budget(&opts, 7895), 3072);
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
        assert_eq!(migrated.version, 4);
        assert!(migrated.launch_options.trickle_pause_3d);
        assert!(!migrated.launch_options.cpu_profile);
        let raw_on_disk = fs::read_to_string(&path).unwrap();
        let persisted: LauncherConfig = serde_json::from_str(&raw_on_disk).unwrap();
        assert_eq!(persisted.version, 4);
        assert!(persisted.launch_options.trickle_pause_3d);
        assert!(!persisted.launch_options.cpu_profile);

        // v2 with cpu_profile=true -> migrated to v4 with cpu_profile=false.
        let mut v2 = default_config();
        v2.version = 2;
        v2.launch_options.cpu_profile = true;
        save_config_to(&path, &v2).unwrap();
        let migrated_v2 = load_config_from(&path);
        assert_eq!(migrated_v2.version, 4);
        assert!(!migrated_v2.launch_options.cpu_profile);

        // Once on v4, explicit user overrides are preserved.
        let mut v4_custom = migrated_v2;
        v4_custom.launch_options.trickle_pause_3d = false;
        v4_custom.launch_options.cpu_profile = true;
        v4_custom.launch_options.dsp_reverb = false;
        v4_custom.launch_options.no_tearing = true;
        v4_custom.launch_options.fast_replace_shaders = true;
        save_config_to(&path, &v4_custom).unwrap();
        let reloaded = load_config_from(&path);
        assert_eq!(reloaded.version, 4);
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
        assert_eq!(loaded.version, 4);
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
        assert_eq!(persisted.version, 4);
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
