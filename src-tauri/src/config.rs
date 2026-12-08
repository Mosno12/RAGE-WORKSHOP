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
        trickle_pause_3d: false,
        subrender_workers: 5,
        kept_max_mb: 512,
        cpu_profile: false,
        auto_pack_after_compile: true,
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

/// Computes the recommended stream budget (in MB) based on real physical VRAM when user chose `Auto` (`None`).
pub fn resolve_auto_stream_budget(vram_mib: u64, fg_enabled: bool, resolution: &str) -> u32 {
    if vram_mib == 0 {
        return 0;
    }
    // < 7.5 GiB or >= 9.5 GiB: let larp manage budget automatically (0 = omitted).
    if vram_mib < 7_600 || vram_mib >= 9_800 {
        return 0;
    }
    // 8 GB class GPU (e.g. RTX 5060 / 4060 / 3070)
    if fg_enabled || resolution == "2560x1440" || resolution == "3840x2160" {
        3520
    } else {
        3648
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
        version: 1,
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
    analog.channel = "main".into();
    analog.is_builtin = true;

    cfg.ports = vec![primary, analog];
    if cfg.active_port_id != "my-port" && cfg.active_port_id != "analog-port" {
        cfg.active_port_id = "my-port".into();
    }
}

pub fn load_config_from(path: &Path) -> LauncherConfig {
    if let Ok(text) = fs::read_to_string(path) {
        if let Ok(mut cfg) = serde_json::from_str::<LauncherConfig>(&text) {
            normalize_ports(&mut cfg);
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
        assert_eq!(resolve_auto_stream_budget(6144, false, "1920x1080"), 0);
        assert_eq!(resolve_auto_stream_budget(7895, false, "1920x1080"), 3648);
        assert_eq!(resolve_auto_stream_budget(7895, true, "1920x1080"), 3520);
        assert_eq!(resolve_auto_stream_budget(7895, false, "2560x1440"), 3520);
        assert_eq!(resolve_auto_stream_budget(12288, false, "1920x1080"), 0);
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
}
