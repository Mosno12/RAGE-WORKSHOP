use serde::{Deserialize, Serialize};

#[derive(Debug, Clone, Serialize, Deserialize, PartialEq, Eq)]
#[serde(rename_all = "kebab-case")]
pub enum SkinId {
    ViceLight,
    OceanicTeal,
    ViceNight,
}

#[derive(Debug, Clone, Serialize, Deserialize, PartialEq, Eq)]
#[serde(rename_all = "lowercase")]
pub enum ThemeMode {
    Light,
    Dark,
}

#[derive(Debug, Clone, Serialize, Deserialize, PartialEq, Eq)]
#[serde(rename_all = "lowercase")]
pub enum Language {
    Ru,
    En,
}

#[derive(Debug, Clone, Serialize, Deserialize, PartialEq, Eq)]
#[serde(rename_all = "kebab-case")]
pub enum ConsoleModel {
    SeriesS,
    SeriesX,
}

impl ConsoleModel {
    pub fn cli_value(&self) -> &'static str {
        match self {
            ConsoleModel::SeriesS => "series-s",
            ConsoleModel::SeriesX => "series-x",
        }
    }
}

#[derive(Debug, Clone, Serialize, Deserialize)]
#[serde(rename_all = "camelCase")]
pub struct PortProfile {
    pub id: String,
    pub name: String,
    pub subtitle: String,
    pub kind: String, // "primary" | "analog" | "backup" | "custom"
    pub api: String,  // "DX12" | "Vulkan"
    pub exe_path: String,
    #[serde(default)]
    pub install_dir: String,
    pub shader_replace_dir: String,
    pub mods_dir: String,
    pub data_dir: String,
    pub github_repo: String,
    pub channel: String, // "main" | "release-candidate" | "nightly"
    pub installed_version: String,
    #[serde(default)]
    pub pinned_version: Option<String>,
    pub extra_args: String,
    pub is_builtin: bool,
}

fn default_dlss_preset() -> String {
    "auto".into()
}

fn default_lod_scale() -> String {
    "default".into()
}

fn default_true() -> bool {
    true
}

fn default_preload_threads() -> String {
    "auto".into()
}

fn default_optiscaler_mode() -> String {
    "auto".into()
}

fn default_shader_compile_mode() -> String {
    "precompile_all".into()
}

fn default_optiscaler_shortcut_key() -> String {
    "0x24".into()
}

#[derive(Debug, Clone, Serialize, Deserialize)]
#[serde(rename_all = "camelCase")]
pub struct LaunchOptions {
    pub preset_id: String,
    pub console: ConsoleModel,
    pub resolution: String,
    pub stream_budget_mb: Option<u32>, // None = auto by real GPU VRAM
    pub upscaler: String,              // "off" | "dlss" | "fsr" | "dittosr"
    pub upscaler_scale: String,        // "native" | "ultra quality" | "quality" | "balanced" | "performance" | "ultra performance"
    pub frame_gen: String,             // "off" | "2x" | "3x" | "4x" | "5x" | "6x"
    pub frame_generator: String,       // "dlss" | "fsr" | "mvfg" | "ditto"
    pub fg_backend: String,            // "streamline" | "ngx"
    pub reflex: String,                // "off" | "on" | "boost"
    pub vrs: String,                   // "off" | "foveated" | "1x2" | "2x2"
    pub title_profile: String,         // "off" | "balanced" | "turbo"
    pub texture_detail: String,        // "full" | "1 level down" | "2 levels down"
    pub controls: String,              // "" | "mnk" | "pad"
    pub frame_priority: String,        // "highest" | "above_normal" | "normal"
    pub trickle_compute: bool,
    pub trickle_pause_3d: bool,
    pub subrender_workers: u32,
    pub kept_max_mb: u32,
    pub cpu_profile: bool,
    pub auto_pack_after_compile: bool,
    #[serde(default = "default_dlss_preset")]
    pub dlss_preset: String,           // "auto" | "M" | "K" | "J"
    #[serde(default = "default_lod_scale")]
    pub lod_scale: String,             // "default" | "0.5" | "0.75" | "1" | "1.5" | "2"
    #[serde(default = "default_true")]
    pub dsp_reverb: bool,
    #[serde(default)]
    pub no_tearing: bool,
    #[serde(default)]
    pub fast_replace_shaders: bool,
    #[serde(default)]
    pub mfg_unlocker: bool,
    #[serde(default = "default_preload_threads")]
    pub preload_threads: String, // "auto" | "low" | "medium" | "high" | "max"
    #[serde(default)]
    pub custom_f10_mode: bool,
    #[serde(default = "default_true")]
    pub hires_sleep: bool,
    #[serde(default)]
    pub dev_log: bool,
    #[serde(default = "default_optiscaler_mode")]
    pub optiscaler_mode: String, // "auto" | "off" | "dlss_xefg_2x" | "dlss_xefg_3x" | "dlss_sl_mfg_3x" | "dlss_fsrfg" | "dlss_nukems" | "upscaler_only"
    #[serde(default = "default_shader_compile_mode")]
    pub shader_compile_mode: String, // "precompile_all" | "on_the_fly"
    #[serde(default = "default_optiscaler_shortcut_key")]
    pub optiscaler_shortcut_key: String, // canonical VK hex e.g. "0x24" (Home)
    #[serde(default = "default_true")]
    pub optiscaler_manual_input_polling: bool,
    #[serde(default = "default_true")]
    pub auto_apply_graphics_profile: bool,
}

#[derive(Debug, Clone, Serialize, Deserialize)]
#[serde(rename_all = "camelCase")]
pub struct LauncherConfig {
    pub version: u32,
    pub onboarding_completed: bool,
    pub language: Language,
    pub theme: ThemeMode,
    pub skin: SkinId,
    pub game_dir: String,
    #[serde(default)]
    pub storage_dir: String,
    #[serde(default)]
    pub ru_dub_backup_dir: String,
    pub active_port_id: String,
    pub auto_check_updates: bool,
    pub auto_backup: bool,
    pub github_token: String,
    pub launch_options: LaunchOptions,
    pub ports: Vec<PortProfile>,
}

#[derive(Debug, Clone, Serialize, Deserialize)]
#[serde(rename_all = "camelCase")]
pub struct LaunchPresetInfo {
    pub id: String,
    pub name_ru: String,
    pub name_en: String,
    pub desc_ru: String,
    pub desc_en: String,
    pub badge: String,
    pub category: String, // "stock" | "fps" | "dlss" | "fsr" | "visual" | "low_vram" | "maintenance"
    pub preferred_console: Option<ConsoleModel>,
    pub target_gpu_ru: String,
    pub target_gpu_en: String,
    pub min_vram_gb: u32,
    pub expected_fps_ru: String,
    pub expected_fps_en: String,
    pub recommended_xml_profile: Option<String>, // "stock" | "low" | "medium" | "high" | "ultra"
    pub is_compile_profile: bool,
    pub options: LaunchOptions,
}

#[derive(Debug, Clone, Serialize, Deserialize)]
#[serde(rename_all = "camelCase")]
pub struct GpuInfo {
    pub name: String,
    pub vram_mib: u64,
    pub vendor_id: u32,
    pub vendor_name: String,
    pub dx12_supported: bool,
}

#[derive(Debug, Clone, Serialize, Deserialize)]
#[serde(rename_all = "camelCase")]
pub struct SystemDiagnostics {
    pub gpus: Vec<GpuInfo>,
    pub primary_gpu: Option<GpuInfo>,
    pub cpu_brand: String,
    pub physical_cores: usize,
    pub logical_cores: usize,
    pub ram_gib: f64,
    pub os_version: String,
    pub github_reachable: bool,
    pub github_status: String,
    pub nv_shader_heap_status: Option<NvProfileStatus>,
    pub detected_game_paths: Vec<String>,
    pub detected_port_exes: Vec<String>,
}

#[derive(Debug, Clone, Serialize, Deserialize)]
#[serde(rename_all = "camelCase")]
pub struct ScanResult {
    pub game_dirs: Vec<String>,
    pub port_exes: Vec<String>,
    pub scanned_dirs: u64,
}

#[derive(Debug, Clone, Serialize, Deserialize)]
#[serde(rename_all = "camelCase")]
pub struct IntegrityCheckItem {
    pub id: String,
    pub label_ru: String,
    pub label_en: String,
    pub ok: bool,
    pub detail: String,
    pub severity: String, // "ok" | "warn" | "error"
}

#[derive(Debug, Clone, Serialize, Deserialize)]
#[serde(rename_all = "camelCase")]
pub struct IntegrityReport {
    pub all_ok: bool,
    pub items: Vec<IntegrityCheckItem>,
    pub checked_at: String,
}

#[derive(Debug, Clone, Serialize, Deserialize)]
#[serde(rename_all = "camelCase")]
pub struct ModEntry {
    pub id: String,
    pub file_name: String,
    pub display_name: String,
    pub extension: String, // "asi" | "dll"
    pub enabled: bool,
    pub full_path: String,
    pub folder: String,
    pub size_bytes: u64,
    pub modified_at: String,
    pub sha256: String,
}

#[derive(Debug, Clone, Serialize, Deserialize)]
#[serde(rename_all = "camelCase")]
pub struct ModInstallResult {
    pub installed_files: Vec<String>,
    pub target_dir: String,
}

#[derive(Debug, Clone, Serialize, Deserialize)]
#[serde(rename_all = "camelCase")]
pub struct XmlParam {
    pub section: String, // "graphics" | "advancedGraphics" | "video" | "audio"
    pub key: String,
    pub value: String,
    pub value_type: String, // "bool" | "int" | "float" | "string"
    pub group: String,      // "render" | "shadows_rt" | "textures_lod" | "video_misc"
}

#[derive(Debug, Clone, Serialize, Deserialize)]
#[serde(rename_all = "camelCase")]
pub struct SettingsXmlDoc {
    pub path: String,
    pub exists: bool,
    pub backup_exists: bool,
    pub original_backup_exists: bool,
    pub modified_at: Option<String>,
    pub size_bytes: u64,
    pub raw_xml: String,
    pub params: Vec<XmlParam>,
}

#[derive(Debug, Clone, Serialize, Deserialize)]
#[serde(rename_all = "camelCase")]
pub struct IniEntry {
    pub section: String,
    pub key: String,
    pub value: String,
    pub description: String,
    pub allowed_values: Vec<String>,
}

#[derive(Debug, Clone, Serialize, Deserialize)]
#[serde(rename_all = "camelCase")]
pub struct SettingsIniDoc {
    pub path: String,
    pub exists: bool,
    pub backup_exists: bool,
    #[serde(default)]
    pub original_backup_exists: bool,
    pub modified_at: Option<String>,
    pub size_bytes: u64,
    pub entries: Vec<IniEntry>,
}

#[derive(Debug, Clone, Serialize, Deserialize)]
#[serde(rename_all = "camelCase")]
pub struct UnifiedGraphicsDoc {
    pub xml: SettingsXmlDoc,
    pub ini: SettingsIniDoc,
}

#[derive(Debug, Clone, Serialize, Deserialize)]
#[serde(rename_all = "camelCase")]
pub struct SaveBackupEntry {
    pub id: String,
    pub name: String,
    pub path: String,
    pub kind: String, // "zip" | "folder"
    pub size_bytes: u64,
    pub file_count: u64,
    pub modified_at: String,
}

#[derive(Debug, Clone, Serialize, Deserialize)]
#[serde(rename_all = "camelCase")]
pub struct SavesOverview {
    pub title_id: String,
    pub saves_dir: String,
    pub exists: bool,
    pub total_size_bytes: u64,
    pub file_count: u64,
    pub container_count: u64,
    pub modified_at: Option<String>,
    pub backups_dir: String,
    pub backups: Vec<SaveBackupEntry>,
}

#[derive(Debug, Clone, Serialize, Deserialize)]
#[serde(rename_all = "camelCase")]
pub struct GithubAsset {
    pub name: String,
    pub download_url: String,
    pub size_bytes: u64,
    pub content_type: String,
}

#[derive(Debug, Clone, Serialize, Deserialize)]
#[serde(rename_all = "camelCase")]
pub struct GithubReleaseInfo {
    pub tag_name: String,
    pub name: String,
    pub body: String,
    pub published_at: String,
    pub html_url: String,
    pub prerelease: bool,
    pub assets: Vec<GithubAsset>,
    pub sha256_asset_url: Option<String>,
}

#[derive(Debug, Clone, Serialize, Deserialize)]
#[serde(rename_all = "camelCase")]
pub struct GithubCommitInfo {
    pub sha: String,
    pub short_sha: String,
    pub message: String,
    pub author: String,
    pub date: String,
    pub html_url: String,
}

#[derive(Debug, Clone, Serialize, Deserialize)]
#[serde(rename_all = "camelCase")]
pub struct GithubCheckResponse {
    pub repo: String,
    pub channel: String,
    pub reachable: bool,
    pub status_message: String,
    pub has_update: bool,
    pub recommended_asset_mode: String, // "full" | "update"
    pub recommended_asset: Option<GithubAsset>,
    pub launcher_update_available: bool,
    pub launcher_asset_name: Option<String>,
    pub launcher_asset_url: Option<String>,
    pub latest_release: Option<GithubReleaseInfo>,
    pub releases: Vec<GithubReleaseInfo>,
    pub commits: Vec<GithubCommitInfo>,
    pub checked_at: String,
}

#[derive(Debug, Clone, Serialize, Deserialize)]
#[serde(rename_all = "camelCase")]
pub struct PortDiskStatus {
    pub port_id: String,
    pub installed: bool,
    pub managed: bool,
    pub install_dir: String,
    pub exe_exists: bool,
    pub total_size_bytes: u64,
    pub data_dir: String,
    pub cache_dir: String,
}

#[derive(Debug, Clone, Serialize, Deserialize)]
#[serde(rename_all = "camelCase")]
pub struct GithubInstallResult {
    pub install_dir: String,
    pub exe_path: Option<String>,
    pub sha256: String,
    pub sha256_verified: Option<bool>,
    pub files_extracted: u64,
}

#[derive(Debug, Clone, Serialize, Deserialize)]
#[serde(rename_all = "camelCase")]
pub struct CacheStatus {
    pub cache_dir: String,
    pub shaders_pak_bytes: u64,
    pub blobs_pak_bytes: u64,
    pub loose_shader_files: u64,
    pub loose_blob_files: u64,
    pub total_cache_bytes: u64,
    pub packed_shader_count: u64,
    pub packed_blob_count: u64,
    pub active_blob_dir: Option<String>,
    pub is_warmed: bool,
}

#[derive(Debug, Clone, Serialize, Deserialize)]
#[serde(rename_all = "camelCase")]
pub struct NvProfileStatus {
    pub available: bool,
    pub is_nvidia: bool,
    pub ok: bool,
    pub current_mb: Option<u32>,
    pub recommended_mb: u32,
    pub vram_mib: u64,
    /// "ok" | "too_low" | "oversized_for_vram" | "suboptimal_low" | "partial_exe" | "not_applicable"
    pub status_kind: String,
    pub raw_output: String,
}

#[derive(Debug, Clone, Serialize, Deserialize)]
#[serde(rename_all = "camelCase")]
pub struct ProcessStatus {
    pub running: bool,
    pub pid: Option<u32>,
    pub port_id: Option<String>,
    pub preset_id: Option<String>,
    pub log_file: Option<String>,
    pub started_at: Option<String>,
    pub compile_mode: bool,
}

#[derive(Debug, Clone, Serialize, Deserialize)]
#[serde(rename_all = "camelCase")]
pub struct LogFileInfo {
    pub name: String,
    pub path: String,
    pub size_bytes: u64,
    pub modified_at: String,
}

#[derive(Debug, Clone, Serialize, Deserialize)]
#[serde(rename_all = "camelCase")]
pub struct TaskProgressEvent {
    pub task_id: String,
    pub phase: String,
    pub percent: f64,
    pub message: String,
    pub speed_mb_s: Option<f64>,
    pub done: bool,
    pub error: Option<String>,
}

#[derive(Debug, Clone, Serialize, Deserialize)]
#[serde(rename_all = "camelCase")]
pub struct ViseStatus {
    pub installed: bool,
    #[serde(default)]
    pub integrity_ok: bool,
    #[serde(default)]
    pub missing_files: Vec<String>,
    pub runner_dir: String,
    pub installed_version: Option<String>,
    pub latest_version: Option<String>,
    pub latest_asset_name: Option<String>,
    pub latest_asset_url: Option<String>,
    pub latest_sha_url: Option<String>,
    pub has_log: bool,
    pub has_backup_xinput: bool,
}

#[derive(Debug, Clone, Serialize, Deserialize)]
#[serde(rename_all = "camelCase")]
pub struct RuDubTargetFileStatus {
    pub file_name: String,
    pub stage_name: String,
    #[serde(default)]
    pub rel_path: String,
    pub exists_in_game: bool,
    pub game_size_bytes: u64,
    pub backed_up: bool,
    pub backup_size_bytes: u64,
    pub patched: bool,
}

#[derive(Debug, Clone, Serialize, Deserialize)]
#[serde(rename_all = "camelCase")]
pub struct RuDubStatus {
    pub download_url: String,
    #[serde(default)]
    pub primary_url: String,
    #[serde(default)]
    pub mirror_url: String,
    pub game_dir: String,
    pub game_dir_valid: bool,
    pub game_drive_free_bytes: u64,
    pub backup_dir: String,
    pub backup_dir_is_custom: bool,
    pub backup_drive_free_bytes: u64,
    pub total_backup_required_bytes: u64,
    pub has_backup: bool,
    pub backup_matches_game_dir: bool,
    pub backup_created_at: Option<String>,
    pub backup_total_bytes: u64,
    pub installed: bool,
    pub installed_at: Option<String>,
    pub installed_files: Vec<String>,
    pub source_used: Option<String>,
    pub cached_archive_path: Option<String>,
    pub partial_archive_bytes: u64,
    pub busy: bool,
    pub targets: Vec<RuDubTargetFileStatus>,
}

#[derive(Debug, Clone, Serialize, Deserialize)]
#[serde(rename_all = "camelCase")]
pub struct DetectedDownloadArchive {
    pub kind: String, // "optiscaler" | "streamline" | "dlss" | "dlssg"
    pub file_name: String,
    pub path: String,
    pub size_bytes: u64,
}

#[derive(Debug, Clone, Serialize, Deserialize)]
#[serde(rename_all = "camelCase")]
pub struct UpscalerStackStatus {
    pub bin_dir: String,
    pub optiscaler_installed: bool,
    #[serde(default)]
    pub optiscaler_standby: bool,
    pub optiscaler_proxy_name: Option<String>,
    pub optiscaler_version: Option<String>,
    #[serde(default)]
    pub optiscaler_release_tag: Option<String>,
    #[serde(default)]
    pub optiscaler_latest_version: Option<String>,
    #[serde(default)]
    pub optiscaler_update_available: bool,
    pub optiscaler_ini_exists: bool,
    pub fg_input: Option<String>,
    pub fg_output: Option<String>,
    pub dx12_upscaler: Option<String>,
    pub xefg_interpolation: Option<String>,
    pub shortcut_key: Option<String>,
    #[serde(default)]
    pub manual_input_polling: Option<bool>,
    #[serde(default)]
    pub xefg_max_multiplier: u8,
    pub streamline_dir: String,
    pub streamline_ready: bool,
    pub streamline_dll_count: usize,
    pub streamline_version: Option<String>,
    pub dlss_version: Option<String>,
    pub dlssg_version: Option<String>,
    pub dlssd_version: Option<String>,
    pub xefg_ready: bool,
    pub xefg_version: Option<String>,
    pub xess_version: Option<String>,
    pub fakenvapi_present: bool,
    pub nukem_present: bool,
    pub detected_archives: Vec<DetectedDownloadArchive>,
}

#[derive(Debug, Clone, Serialize, Deserialize)]
#[serde(rename_all = "camelCase")]
pub struct WorkshopHealthSummary {
    pub updated_at: String,
    pub state_file_path: String,
    pub launcher_version: String,
    pub launcher_up_to_date: Option<bool>,
    pub latest_launcher_tag: Option<String>,
    pub port_id: String,
    pub port_installed: bool,
    pub port_version: String,
    pub port_up_to_date: Option<bool>,
    pub latest_port_tag: Option<String>,
    pub game_dir_ok: bool,
    pub vise_installed: bool,
    pub vise_version: Option<String>,
    pub vise_up_to_date: Option<bool>,
    pub ru_dub_installed: bool,
    pub ru_dub_has_backup: bool,
    pub ru_dub_patched_count: usize,
    pub ru_dub_total_targets: usize,
    pub optiscaler_installed: bool,
    pub streamline_ready: bool,
    pub xefg_ready: bool,
    pub mods_total: usize,
    pub mods_enabled: usize,
    pub saves_exists: bool,
    pub saves_container_count: u64,
    pub saves_file_count: u64,
    pub saves_total_bytes: u64,
    pub saves_modified_at: Option<String>,
    pub saves_backup_count: usize,
    pub last_save_backup_at: Option<String>,
    pub shader_cache_warmed: bool,
    pub packed_shader_count: u64,
    pub packed_blob_count: u64,
    pub loose_cache_files: u64,
    pub last_auto_pack_at: Option<String>,
}
