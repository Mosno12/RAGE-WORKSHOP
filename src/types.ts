export type SkinId = 'vice-light' | 'oceanic-teal' | 'vice-night';
export type ThemeMode = 'light' | 'dark';
export type Language = 'ru' | 'en';
export type ConsoleModel = 'series-s' | 'series-x';
export type TabId = 'mods' | 'ports' | 'configs' | 'saves' | 'github';

export interface PortProfile {
  id: string;
  name: string;
  subtitle: string;
  kind: 'primary' | 'analog' | 'backup' | 'custom' | string;
  api: string;
  exePath: string;
  installDir: string;
  shaderReplaceDir: string;
  modsDir: string;
  dataDir: string;
  githubRepo: string;
  channel: string;
  installedVersion: string;
  extraArgs: string;
  isBuiltin: boolean;
}

export interface LaunchOptions {
  presetId: string;
  console: ConsoleModel;
  resolution: string;
  streamBudgetMb: number | null;
  upscaler: string;
  upscalerScale: string;
  frameGen: string;
  frameGenerator: string;
  fgBackend: string;
  reflex: string;
  vrs: string;
  titleProfile: string;
  textureDetail: string;
  controls: string;
  framePriority: string;
  trickleCompute: boolean;
  tricklePause3d: boolean;
  subrenderWorkers: number;
  keptMaxMb: number;
  cpuProfile: boolean;
  autoPackAfterCompile: boolean;
  dlssPreset: string;
  lodScale: string;
  dspReverb: boolean;
  noTearing: boolean;
  fastReplaceShaders: boolean;
  mfgUnlocker: boolean;
  preloadThreads: string;
  customF10Mode: boolean;
  hiresSleep: boolean;
  devLog: boolean;
}

export interface LauncherConfig {
  version: number;
  onboardingCompleted: boolean;
  language: Language;
  theme: ThemeMode;
  skin: SkinId;
  gameDir: string;
  storageDir: string;
  ruDubBackupDir: string;
  activePortId: string;
  autoCheckUpdates: boolean;
  autoBackup: boolean;
  githubToken: string;
  launchOptions: LaunchOptions;
  ports: PortProfile[];
}

export interface LaunchPresetInfo {
  id: string;
  nameRu: string;
  nameEn: string;
  descRu: string;
  descEn: string;
  badge: string;
  category: 'stock' | 'fps' | 'dlss' | 'fsr' | 'visual' | 'low_vram' | 'maintenance' | string;
  preferredConsole: ConsoleModel | null;
  targetGpuRu: string;
  targetGpuEn: string;
  minVramGb: number;
  expectedFpsRu: string;
  expectedFpsEn: string;
  recommendedXmlProfile: 'stock' | 'low' | 'medium' | 'high' | 'ultra' | null | string;
  isCompileProfile: boolean;
  options: LaunchOptions;
}

export interface GpuInfo {
  name: string;
  vramMib: number;
  vendorId: number;
  vendorName: string;
  dx12Supported: boolean;
}

export interface NvProfileStatus {
  available: boolean;
  isNvidia: boolean;
  ok: boolean;
  currentMb: number | null;
  recommendedMb: number;
  vramMib: number;
  statusKind:
    | 'ok'
    | 'too_low'
    | 'oversized_for_vram'
    | 'suboptimal_low'
    | 'partial_exe'
    | 'not_applicable'
    | string;
  rawOutput: string;
}

export interface SystemDiagnostics {
  gpus: GpuInfo[];
  primaryGpu: GpuInfo | null;
  cpuBrand: string;
  physicalCores: number;
  logicalCores: number;
  ramGib: number;
  osVersion: string;
  githubReachable: boolean;
  githubStatus: string;
  nvShaderHeapStatus: NvProfileStatus | null;
  detectedGamePaths: string[];
  detectedPortExes: string[];
}

export interface ScanResult {
  gameDirs: string[];
  portExes: string[];
  scannedDirs: number;
}

export interface IntegrityCheckItem {
  id: string;
  labelRu: string;
  labelEn: string;
  ok: boolean;
  detail: string;
  severity: 'ok' | 'warn' | 'error' | string;
}

export interface IntegrityReport {
  allOk: boolean;
  items: IntegrityCheckItem[];
  checkedAt: string;
}

export interface ModEntry {
  id: string;
  fileName: string;
  displayName: string;
  extension: string;
  enabled: boolean;
  fullPath: string;
  folder: string;
  sizeBytes: number;
  modifiedAt: string;
  sha256: string;
}

export interface ModInstallResult {
  installedFiles: string[];
  targetDir: string;
}

export interface XmlParam {
  section: string;
  key: string;
  value: string;
  valueType: 'bool' | 'int' | 'float' | 'string' | string;
  group: 'render' | 'shadows_rt' | 'textures_lod' | 'video_misc' | string;
}

export interface SettingsXmlDoc {
  path: string;
  exists: boolean;
  backupExists: boolean;
  originalBackupExists: boolean;
  modifiedAt: string | null;
  sizeBytes: number;
  rawXml: string;
  params: XmlParam[];
}

export interface IniEntry {
  section: string;
  key: string;
  value: string;
  description: string;
  allowedValues: string[];
}

export interface SettingsIniDoc {
  path: string;
  exists: boolean;
  backupExists: boolean;
  modifiedAt: string | null;
  sizeBytes: number;
  entries: IniEntry[];
}

export interface SaveBackupEntry {
  id: string;
  name: string;
  path: string;
  kind: 'zip' | 'folder' | string;
  sizeBytes: number;
  fileCount: number;
  modifiedAt: string;
}

export interface SavesOverview {
  titleId: string;
  savesDir: string;
  exists: boolean;
  totalSizeBytes: number;
  fileCount: number;
  containerCount: number;
  modifiedAt: string | null;
  backupsDir: string;
  backups: SaveBackupEntry[];
}

export interface GithubAsset {
  name: string;
  downloadUrl: string;
  sizeBytes: number;
  contentType: string;
}

export interface GithubReleaseInfo {
  tagName: string;
  name: string;
  body: string;
  publishedAt: string;
  htmlUrl: string;
  prerelease: boolean;
  assets: GithubAsset[];
  sha256AssetUrl: string | null;
}

export interface GithubCommitInfo {
  sha: string;
  shortSha: string;
  message: string;
  author: string;
  date: string;
  htmlUrl: string;
}

export interface GithubCheckResponse {
  repo: string;
  channel: string;
  reachable: boolean;
  statusMessage: string;
  hasUpdate: boolean;
  recommendedAssetMode: 'full' | 'update' | string;
  recommendedAsset: GithubAsset | null;
  launcherUpdateAvailable: boolean;
  launcherAssetName: string | null;
  launcherAssetUrl: string | null;
  latestRelease: GithubReleaseInfo | null;
  releases: GithubReleaseInfo[];
  commits: GithubCommitInfo[];
  checkedAt: string;
}

export interface PortDiskStatus {
  portId: string;
  installed: boolean;
  managed: boolean;
  installDir: string;
  exeExists: boolean;
  totalSizeBytes: number;
  dataDir: string;
  cacheDir: string;
}

export interface GithubInstallResult {
  installDir: string;
  exePath: string | null;
  sha256: string;
  sha256Verified: boolean | null;
  filesExtracted: number;
}

export interface CacheStatus {
  cacheDir: string;
  shadersPakBytes: number;
  blobsPakBytes: number;
  looseShaderFiles: number;
  looseBlobFiles: number;
  totalCacheBytes: number;
  packedShaderCount: number;
  packedBlobCount: number;
  activeBlobDir: string | null;
  isWarmed: boolean;
}

export interface ProcessStatus {
  running: boolean;
  pid: number | null;
  portId: string | null;
  presetId: string | null;
  logFile: string | null;
  startedAt: string | null;
  compileMode: boolean;
}

export interface LogFileInfo {
  name: string;
  path: string;
  sizeBytes: number;
  modifiedAt: string;
}

export interface TaskProgressEvent {
  taskId: string;
  phase: string;
  percent: number;
  message: string;
  speedMbS: number | null;
  done: boolean;
  error: string | null;
}

export interface ToastItem {
  id: string;
  kind: 'info' | 'success' | 'warning' | 'error';
  message: string;
}

export interface ViseStatus {
  installed: boolean;
  runnerDir: string;
  installedVersion: string | null;
  latestVersion: string | null;
  latestAssetName: string | null;
  latestAssetUrl: string | null;
  latestShaUrl: string | null;
  hasLog: boolean;
  hasBackupXinput: boolean;
}

export interface RuDubTargetFileStatus {
  fileName: string;
  stageName: string;
  existsInGame: boolean;
  gameSizeBytes: number;
  backedUp: boolean;
  backupSizeBytes: number;
  patched: boolean;
}

export interface RuDubStatus {
  downloadUrl: string;
  gameDir: string;
  gameDirValid: boolean;
  gameDriveFreeBytes: number;
  backupDir: string;
  backupDirIsCustom: boolean;
  backupDriveFreeBytes: number;
  totalBackupRequiredBytes: number;
  hasBackup: boolean;
  backupMatchesGameDir: boolean;
  backupCreatedAt: string | null;
  backupTotalBytes: number;
  installed: boolean;
  installedAt: string | null;
  installedFiles: string[];
  sourceUsed: string | null;
  cachedArchivePath: string | null;
  partialArchiveBytes: number;
  busy: boolean;
  targets: RuDubTargetFileStatus[];
}
