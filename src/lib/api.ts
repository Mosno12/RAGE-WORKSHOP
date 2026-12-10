import { invoke } from '@tauri-apps/api/core';
import { listen, type UnlistenFn } from '@tauri-apps/api/event';
import { open as openDialog } from '@tauri-apps/plugin-dialog';
import { openUrl } from '@tauri-apps/plugin-opener';
import type {
  CacheStatus,
  GithubCheckResponse,
  GithubInstallResult,
  IniEntry,
  IntegrityReport,
  LauncherConfig,
  LaunchPresetInfo,
  LogFileInfo,
  ModEntry,
  ModInstallResult,
  NvProfileStatus,
  PortDiskStatus,
  PortProfile,
  ProcessStatus,
  RuDubStatus,
  SavesOverview,
  ScanResult,
  SettingsIniDoc,
  SettingsXmlDoc,
  SystemDiagnostics,
  TaskProgressEvent,
  UnifiedGraphicsDoc,
  UpscalerStackStatus,
  ViseStatus,
  WorkshopHealthSummary,
  XmlParam,
} from '../types';

export const api = {
  getConfig: () => invoke<LauncherConfig>('get_config'),
  saveConfig: (newConfig: LauncherConfig) =>
    invoke<LauncherConfig>('save_config_cmd', { newConfig }),
  getPresets: () => invoke<LaunchPresetInfo[]>('get_presets'),
  getDefaultStorageDir: () => invoke<string>('get_default_storage_dir_cmd'),
  runDiagnostics: () => invoke<SystemDiagnostics>('run_diagnostics_cmd'),
  scanForGame: (taskId: string) => invoke<ScanResult>('scan_for_game_cmd', { taskId }),
  checkIntegrity: () => invoke<IntegrityReport>('check_integrity_cmd'),

  listMods: () => invoke<ModEntry[]>('list_mods_cmd'),
  getModsDir: () => invoke<string>('get_mods_dir_cmd'),
  toggleMod: (path: string) => invoke<ModEntry>('toggle_mod_cmd', { path }),
  deleteMod: (path: string) => invoke<void>('delete_mod_cmd', { path }),
  installMod: (sourcePath: string, taskId: string) =>
    invoke<ModInstallResult>('install_mod_cmd', { sourcePath, taskId }),
  getViseStatus: () => invoke<ViseStatus>('get_vise_status_cmd'),
  installVise: (taskId: string) => invoke<ViseStatus>('install_vise_cmd', { taskId }),
  uninstallVise: () => invoke<void>('uninstall_vise_cmd'),

  getRuDubStatus: () => invoke<RuDubStatus>('get_ru_dub_status_cmd'),
  backupRuDubGameFiles: (taskId: string) =>
    invoke<RuDubStatus>('backup_ru_dub_game_files_cmd', { taskId }),
  installRuDub: (params: {
    sourceMode: 'download' | 'download_server1' | 'download_server2' | 'local_zip' | 'local_dir';
    localPath: string | null;
    autoBackup: boolean;
    cleanupTemp: boolean;
    taskId: string;
  }) => invoke<RuDubStatus>('install_ru_dub_cmd', params),
  uninstallRuDub: (taskId: string) => invoke<RuDubStatus>('uninstall_ru_dub_cmd', { taskId }),
  cancelRuDub: () => invoke<void>('cancel_ru_dub_cmd'),
  deleteRuDubBackup: () => invoke<RuDubStatus>('delete_ru_dub_backup_cmd'),

  getUpscalerStackStatus: () => invoke<UpscalerStackStatus>('get_upscaler_stack_status_cmd'),
  checkOptiScalerUpdate: () => invoke<UpscalerStackStatus>('check_optiscaler_update_cmd'),
  installOptiScaler: (params: {
    localSource: string | null;
    mode: string;
    shortcutKey: string;
    taskId: string;
  }) => invoke<UpscalerStackStatus>('install_optiscaler_cmd', params),
  installStreamlineArchives: (paths: string[]) =>
    invoke<UpscalerStackStatus>('install_streamline_archives_cmd', { paths }),
  configureOptiScaler: (mode: string, shortcutKey: string) =>
    invoke<UpscalerStackStatus>('configure_optiscaler_cmd', { mode, shortcutKey }),
  setOptiScalerShortcut: (shortcutKey: string, manualInputPolling: boolean) =>
    invoke<UpscalerStackStatus>('set_optiscaler_shortcut_cmd', {
      shortcutKey,
      manualInputPolling,
    }),
  uninstallOptiScaler: () => invoke<UpscalerStackStatus>('uninstall_optiscaler_cmd'),

  getWorkshopHealth: (params?: {
    launcherUpToDate?: boolean | null;
    latestLauncherTag?: string | null;
    portUpToDate?: boolean | null;
    latestPortTag?: string | null;
    viseUpToDate?: boolean | null;
  }) =>
    invoke<WorkshopHealthSummary>('get_workshop_health_cmd', {
      launcherUpToDate: params?.launcherUpToDate ?? null,
      latestLauncherTag: params?.latestLauncherTag ?? null,
      portUpToDate: params?.portUpToDate ?? null,
      latestPortTag: params?.latestPortTag ?? null,
      viseUpToDate: params?.viseUpToDate ?? null,
    }),

  upsertPort: (port: PortProfile, setActive: boolean) =>
    invoke<LauncherConfig>('upsert_port_cmd', { port, setActive }),
  removePort: (portId: string) => invoke<LauncherConfig>('remove_port_cmd', { portId }),
  getPortsDiskStatus: () => invoke<PortDiskStatus[]>('get_ports_disk_status_cmd'),
  installOrUpdatePort: (
    portId: string,
    taskId: string,
    targetTag?: string | null,
    stopRunning?: boolean
  ) =>
    invoke<LauncherConfig>('install_or_update_port_cmd', {
      portId,
      taskId,
      targetTag: targetTag ?? null,
      stopRunning: stopRunning ?? false,
    }),
  uninstallPort: (portId: string, stopRunning?: boolean) =>
    invoke<LauncherConfig>('uninstall_port_cmd', { portId, stopRunning: stopRunning ?? false }),
  selfUpdateLauncher: (params: {
    assetUrl: string;
    assetName: string;
    sha256AssetUrl: string | null;
    taskId: string;
  }) => invoke<void>('self_update_launcher_cmd', params),

  loadSettingsXml: () => invoke<SettingsXmlDoc>('load_settings_xml_cmd'),
  saveSettingsXmlParams: (params: XmlParam[]) =>
    invoke<SettingsXmlDoc>('save_settings_xml_params_cmd', { params }),
  saveSettingsXmlRaw: (rawXml: string) =>
    invoke<SettingsXmlDoc>('save_settings_xml_raw_cmd', { rawXml }),
  restoreSettingsXmlBackup: () => invoke<SettingsXmlDoc>('restore_settings_xml_backup_cmd'),
  applyXmlGraphicsProfile: (profile: string) =>
    invoke<SettingsXmlDoc>('apply_xml_graphics_profile_cmd', { profile }),
  restoreSettingsXmlOriginal: () => invoke<SettingsXmlDoc>('restore_settings_xml_original_cmd'),

  loadSettingsIni: () => invoke<SettingsIniDoc>('load_settings_ini_cmd'),
  saveSettingsIni: (entries: IniEntry[]) =>
    invoke<SettingsIniDoc>('save_settings_ini_cmd', { entries }),

  loadUnifiedGraphics: () => invoke<UnifiedGraphicsDoc>('load_unified_graphics_cmd'),
  saveUnifiedGraphics: (xmlParams: XmlParam[], iniEntries: IniEntry[]) =>
    invoke<UnifiedGraphicsDoc>('save_unified_graphics_cmd', { xmlParams, iniEntries }),
  applyUnifiedGraphicsProfile: (profile: string) =>
    invoke<UnifiedGraphicsDoc>('apply_unified_graphics_profile_cmd', { profile }),
  restoreUnifiedGraphicsOriginal: () =>
    invoke<UnifiedGraphicsDoc>('restore_unified_graphics_original_cmd'),

  getSavesOverview: () => invoke<SavesOverview>('get_saves_overview_cmd'),
  createSaveBackup: (label: string | null, taskId: string) =>
    invoke<SavesOverview>('create_save_backup_cmd', { label, taskId }),
  restoreSaveBackup: (sourcePath: string, isImport: boolean, taskId: string) =>
    invoke<SavesOverview>('restore_save_backup_cmd', { sourcePath, isImport, taskId }),
  install100Save: (taskId: string) => invoke<SavesOverview>('install_100_save_cmd', { taskId }),
  installPrologueSave: (taskId: string) =>
    invoke<SavesOverview>('install_prologue_save_cmd', { taskId }),

  checkGithubUpdates: (repo?: string, channel?: string, includePrereleases?: boolean) =>
    invoke<GithubCheckResponse>('check_github_updates_cmd', {
      repo: repo ?? null,
      channel: channel ?? null,
      includePrereleases: includePrereleases ?? null,
    }),
  installGithubRelease: (params: {
    portId: string;
    tagName: string;
    assetUrl: string;
    assetName: string;
    sha256AssetUrl: string | null;
    taskId: string;
    stopRunning?: boolean;
  }) => invoke<GithubInstallResult>('install_github_release_cmd', params),

  launchGame: () => invoke<ProcessStatus>('launch_game_cmd'),
  compileAllShaders: () => invoke<ProcessStatus>('compile_all_shaders_cmd'),
  cancelShaderCompile: () => invoke<ProcessStatus>('cancel_shader_compile_cmd'),
  stopGame: () => invoke<void>('stop_game_cmd'),
  getProcessStatus: () => invoke<ProcessStatus>('get_process_status_cmd'),
  getCacheStatus: () => invoke<CacheStatus>('get_cache_status_cmd'),
  runPackCache: () => invoke<string>('run_pack_cache_cmd'),
  runZipLogs: () => invoke<string>('run_zip_logs_cmd'),
  checkNvProfile: () => invoke<NvProfileStatus>('check_nv_profile_cmd'),
  applyNvProfileUac: (targetMb?: number) =>
    invoke<string>('apply_nv_profile_uac_cmd', { targetMb: targetMb ?? null }),
  listRecentLogs: () => invoke<LogFileInfo[]>('list_recent_logs_cmd'),
  readLogTail: (path: string, maxLines = 250) =>
    invoke<string>('read_log_tail_cmd', { path, maxLines }),

  pickDirectory: async (title: string): Promise<string | null> => {
    const selected = await openDialog({ directory: true, multiple: false, title });
    return typeof selected === 'string' ? selected : null;
  },
  pickFolder: async (title?: string): Promise<string | null> => {
    const selected = await openDialog({ directory: true, multiple: false, title });
    return typeof selected === 'string' ? selected : null;
  },
  pickFile: async (
    title: string,
    filters?: { name: string; extensions: string[] }[]
  ): Promise<string | null> => {
    const selected = await openDialog({ directory: false, multiple: false, title, filters });
    return typeof selected === 'string' ? selected : null;
  },
  openFolder: (path: string) => invoke<void>('open_folder_cmd', { path }),
  openExternal: (url: string) => openUrl(url),

  onTaskProgress: (cb: (ev: TaskProgressEvent) => void): Promise<UnlistenFn> =>
    listen<TaskProgressEvent>('task-progress', (e) => cb(e.payload)),
  onGameLog: (cb: (line: string) => void): Promise<UnlistenFn> =>
    listen<string>('game-log', (e) => cb(e.payload)),
  onGameExited: (cb: (payload: { pid: number; code: number }) => void): Promise<UnlistenFn> =>
    listen<{ pid: number; code: number }>('game-exited', (e) => cb(e.payload)),
  onCachePacked: (cb: (payload: { ok: boolean; message: string }) => void): Promise<UnlistenFn> =>
    listen<{ ok: boolean; message: string }>('cache-packed', (e) => cb(e.payload)),
};

export function formatBytes(bytes: number): string {
  if (!Number.isFinite(bytes) || bytes <= 0) return '0 B';
  const units = ['B', 'KB', 'MB', 'GB', 'TB'];
  let idx = 0;
  let val = bytes;
  while (val >= 1024 && idx < units.length - 1) {
    val /= 1024;
    idx += 1;
  }
  return `${val >= 100 || idx === 0 ? val.toFixed(0) : val.toFixed(1)} ${units[idx]}`;
}

export function formatDate(iso: string | null | undefined, lang: 'ru' | 'en'): string {
  if (!iso) return '—';
  const d = new Date(iso);
  if (Number.isNaN(d.getTime())) return iso;
  return d.toLocaleString(lang === 'ru' ? 'ru-RU' : 'en-US', {
    year: 'numeric',
    month: '2-digit',
    day: '2-digit',
    hour: '2-digit',
    minute: '2-digit',
  });
}

export function newTaskId(prefix: string): string {
  return `${prefix}-${Date.now()}-${Math.random().toString(36).slice(2, 7)}`;
}
