import React, { useMemo } from 'react';
import type {
  CacheStatus,
  ConsoleModel,
  GithubCheckResponse,
  LauncherConfig,
  LaunchPresetInfo,
  PortDiskStatus,
  PortProfile,
  ProcessStatus,
  TabId,
  TaskProgressEvent,
  WorkshopHealthSummary,
} from '../types';
import { t } from '../i18n/translations';
import {
  formatCompactCount,
  getCompilePhaseLabel,
  groupPresetsByCategory,
} from '../lib/presets';
import { Icon } from '../components/Icon';
import { ProgressBar } from '../components/ProgressBar';
import { Tooltip } from '../components/Tooltip';

interface HeaderBarProps {
  config: LauncherConfig;
  activePort: PortProfile | undefined;
  activePortDisk: PortDiskStatus | undefined;
  cacheStatus: CacheStatus | null;
  presets: LaunchPresetInfo[];
  processStatus: ProcessStatus;
  githubCheck: GithubCheckResponse | null;
  ghLoading: boolean;
  installingPortId: string | null;
  workshopHealth: WorkshopHealthSummary | null;
  globalTask: TaskProgressEvent | null;
  downloadProgress?: TaskProgressEvent | null;
  compileProgress: TaskProgressEvent | null;
  activeTab: TabId;
  checkingIntegrity: boolean;
  onSelectTab: (tab: TabId) => void;
  onChangeConsole: (consoleModel: ConsoleModel) => void;
  onSelectPreset: (presetId: string) => void;
  onSwitchPortVersion: (tagName: string) => void;
  onLaunch: () => void;
  onStop: () => void;
  onCompileAllShaders: () => void;
  onCancelShaderCompile: () => void;
  onDismissCompileProgress: () => void;
  onToggleDevLog: () => void;
  onInstallActivePort: () => void;
  onVerifyIntegrity: () => void;
}

export const HeaderBar: React.FC<HeaderBarProps> = ({
  config,
  activePort,
  activePortDisk,
  cacheStatus,
  presets,
  processStatus,
  githubCheck,
  ghLoading,
  installingPortId,
  workshopHealth,
  globalTask,
  downloadProgress,
  compileProgress,
  activeTab,
  checkingIntegrity,
  onSelectTab,
  onChangeConsole,
  onSelectPreset,
  onSwitchPortVersion,
  onLaunch,
  onStop,
  onCompileAllShaders,
  onCancelShaderCompile,
  onDismissCompileProgress,
  onToggleDevLog,
  onInstallActivePort,
  onVerifyIntegrity,
}) => {
  const lang = config.language;
  const portInstalled = activePortDisk?.installed ?? Boolean(activePort?.exePath?.trim());
  const isInstallingThis = installingPortId === activePort?.id;

  const groupedPresets = useMemo(() => groupPresetsByCategory(presets), [presets]);
  const currentPreset = useMemo(
    () => presets.find((p) => p.id === config.launchOptions.presetId),
    [presets, config.launchOptions.presetId]
  );

  const isCompiling =
    Boolean(processStatus.running && processStatus.compileMode) ||
    Boolean(compileProgress && !compileProgress.done);

  const ghLabel = ghLoading
    ? t(lang, 'ghChecking')
    : !githubCheck
      ? t(lang, 'ghNoReleases')
      : !githubCheck.reachable
        ? lang === 'ru'
          ? 'Офлайн-режим (GitHub недоступен)'
          : 'Offline mode (GitHub unreachable)'
        : !portInstalled && githubCheck.latestRelease
          ? lang === 'ru'
            ? `Доступна установка ${githubCheck.latestRelease.tagName}`
            : `Ready to install ${githubCheck.latestRelease.tagName}`
          : githubCheck.hasUpdate
            ? `${t(lang, 'ghUpdateAvail')} (${githubCheck.latestRelease?.tagName ?? ''})`
            : githubCheck.latestRelease
              ? `${t(lang, 'ghUpToDate')} (${githubCheck.latestRelease.tagName})`
              : t(lang, 'ghNoReleases');

  const tabs: { id: TabId; icon: string; label: string; tipRu: string; tipEn: string }[] = [
    {
      id: 'mods',
      icon: 'extension',
      label: t(lang, 'tabMods'),
      tipRu: 'Установка VISE (трейнер F4 + Luau/ASI) и управление модами .asi / .dll активного порта',
      tipEn: 'Install VISE (F4 trainer + Luau/ASI loader) and toggle .asi / .dll mods for the active port',
    },
    {
      id: 'ports',
      icon: 'swap_horiz',
      label: t(lang, 'tabPorts'),
      tipRu: 'Переключение, установка (FULL), обновление (UPDATE) и полное удаление между RAGE Workshop и LarpCity (larp)',
      tipEn: 'Switch, install (FULL), update (UPDATE), or uninstall between RAGE Workshop and LarpCity (larp)',
    },
    {
      id: 'configs',
      icon: 'tune',
      label: t(lang, 'tabConfigs'),
      tipRu: 'Пресеты FPS/графики, настройки settings.xml, меню F10 (settings.ini), кэш и логи активного порта',
      tipEn: 'FPS/visual presets, settings.xml, F10 settings.ini, shader cache & logs for the active port',
    },
    {
      id: 'saves',
      icon: 'save',
      label: t(lang, 'tabSaves'),
      tipRu: 'Установка 100% сохранения, создание .zip бэкапов и восстановление для активного порта',
      tipEn: '1-click 100% save installer, full .zip backups, and restore for the active port',
    },
    {
      id: 'github',
      icon: 'sync',
      label: t(lang, 'tabGithub'),
      tipRu: 'Официальные релизы (FULL / UPDATE) и коммиты ветки main активного порта',
      tipEn: 'Official releases (FULL / UPDATE) and main branch commits for the active port',
    },
  ];

  const shaderCountExact = cacheStatus?.packedShaderCount ?? 0;
  const blobCountExact = cacheStatus?.packedBlobCount ?? 0;
  const isCacheWarmed = Boolean(cacheStatus?.isWarmed);
  const devLogEnabled = Boolean(config.launchOptions.devLog);

  return (
    <header className="bg-surface-container-lowest border border-outline-variant rounded-xl overflow-hidden shadow-xs">
      <div className="px-5 py-3.5 flex flex-wrap items-center justify-between gap-3">
        <div className="flex flex-wrap items-center gap-2.5">
          {/* Console Selector */}
          <div className="flex items-center rounded-lg border border-outline-variant bg-surface-container-low p-0.5">
            {(['series-s', 'series-x'] as ConsoleModel[]).map((c) => {
              const active = config.launchOptions.console === c;
              const tip =
                c === 'series-s'
                  ? lang === 'ru'
                    ? 'Профиль Xbox Series S: меньшее потребление VRAM и более высокий базовый FPS (рекомендуется для 8 ГБ GPU)'
                    : 'Xbox Series S profile: lower VRAM footprint and higher base FPS (recommended for 8 GB GPUs)'
                  : lang === 'ru'
                    ? 'Профиль Xbox Series X: более высокая детализация, дальность и качество RT-эффектов (требует больше VRAM)'
                    : 'Xbox Series X profile: higher fidelity, draw distance, and RT quality (higher VRAM demand)';
              return (
                <Tooltip key={c} text={tip}>
                  <button
                    type="button"
                    onClick={() => onChangeConsole(c)}
                    className={`px-3 py-1.5 rounded-md text-xs font-semibold transition-all duration-150 ${
                      active
                        ? 'bg-primary text-on-primary shadow-xs'
                        : 'text-on-surface-variant hover:text-on-surface'
                    }`}
                  >
                    {c === 'series-s' ? 'Xbox Series S' : 'Xbox Series X'}
                  </button>
                </Tooltip>
              );
            })}
          </div>

          {/* Preset Picker (grouped by category) */}
          <Tooltip
            text={
              currentPreset
                ? lang === 'ru'
                  ? currentPreset.descRu
                  : currentPreset.descEn
                : lang === 'ru'
                  ? 'Выбор готового пресета графики и производительности для запуска'
                  : 'Choose a launch performance & visual preset'
            }
          >
            <div className="flex items-center gap-2">
              <span className="text-xs font-semibold text-on-surface-variant">
                {t(lang, 'presetLabel')}:
              </span>
              <select
                value={config.launchOptions.presetId}
                onChange={(e) => onSelectPreset(e.target.value)}
                className="px-3 py-1.5 rounded-lg border border-outline-variant bg-surface-container-low text-sm font-medium text-on-surface focus:outline-none focus:border-primary max-w-[260px]"
              >
                {groupedPresets.map((grp) => (
                  <optgroup
                    key={grp.meta.id}
                    label={lang === 'ru' ? grp.meta.groupRu : grp.meta.groupEn}
                  >
                    {grp.items.map((p) => (
                      <option key={p.id} value={p.id}>
                        {lang === 'ru' ? p.nameRu : p.nameEn}
                      </option>
                    ))}
                  </optgroup>
                ))}
              </select>
            </div>
          </Tooltip>

          {/* Active Port Version Switcher (1-click switch across GitHub / git.larpcity.xyz releases) */}
          <Tooltip
            text={
              lang === 'ru'
                ? `Выбрать и установить любую версию активного порта (${activePort?.name ?? ''}) в 1 клик${activePort?.pinnedVersion ? ` • Закреплено: ${activePort.pinnedVersion}` : ''}`
                : `Pick and install any version of the active port (${activePort?.name ?? ''}) in 1 click${activePort?.pinnedVersion ? ` • Pinned: ${activePort.pinnedVersion}` : ''}`
            }
          >
            <div className="flex items-center gap-1.5">
              <Icon
                name={activePort?.pinnedVersion ? 'push_pin' : 'deployed_code'}
                size={15}
                className={activePort?.pinnedVersion ? 'text-primary' : 'text-secondary'}
              />
              <select
                aria-label={lang === 'ru' ? 'Переключатель версии порта' : 'Port version switcher'}
                disabled={isInstallingThis || ghLoading && !(githubCheck?.releases?.length)}
                value={
                  githubCheck?.releases.find(
                    (r) =>
                      r.tagName.replace(/^[vV]+/, '').toLowerCase() ===
                      (activePort?.installedVersion ?? '').replace(/^[vV]+/, '').toLowerCase()
                  )?.tagName ?? activePort?.installedVersion ?? ''
                }
                onChange={(e) => {
                  const tag = e.target.value;
                  if (tag && tag !== activePort?.installedVersion) {
                    onSwitchPortVersion(tag);
                  }
                }}
                className="px-2.5 py-1.5 rounded-lg border border-outline-variant bg-surface-container-low font-mono text-xs font-semibold text-on-surface focus:outline-none focus:border-primary max-w-[185px] disabled:opacity-50"
              >
                {!(githubCheck?.releases ?? []).some(
                  (r) =>
                    r.tagName.replace(/^[vV]+/, '').toLowerCase() ===
                    (activePort?.installedVersion ?? '').replace(/^[vV]+/, '').toLowerCase()
                ) && (
                  <option value={activePort?.installedVersion || 'not-installed'}>
                    {activePort?.installedVersion || 'local'}
                  </option>
                )}
                {(githubCheck?.releases ?? []).map((rel) => {
                  const isLatest = githubCheck?.latestRelease?.tagName === rel.tagName;
                  const isPinned =
                    activePort?.pinnedVersion &&
                    activePort.pinnedVersion.replace(/^[vV]+/, '').toLowerCase() ===
                      rel.tagName.replace(/^[vV]+/, '').toLowerCase();
                  const suffix = [
                    isPinned ? (lang === 'ru' ? 'закр.' : 'pinned') : null,
                    isLatest ? (lang === 'ru' ? 'посл.' : 'latest') : null,
                    rel.prerelease ? 'pre' : null,
                  ]
                    .filter(Boolean)
                    .join(', ');
                  return (
                    <option key={rel.tagName} value={rel.tagName}>
                      {rel.tagName}
                      {suffix ? ` (${suffix})` : ''}
                    </option>
                  );
                })}
              </select>
            </div>
          </Tooltip>

          {/* Active Port & GitHub Status Pill */}
          <Tooltip
            text={
              lang === 'ru'
                ? 'Статус подключения к GitHub-репозиторию активного порта (нажмите для перехода к обновлениям)'
                : 'GitHub connection status for the active port (click to open Updates tab)'
            }
          >
            <button
              type="button"
              onClick={() => onSelectTab('github')}
              className={`inline-flex items-center gap-1.5 px-2.5 py-1 rounded-full border text-xs font-semibold transition-colors ${
                githubCheck && !githubCheck.reachable
                  ? 'bg-warning-container/70 border-warning/40 text-on-warning-container'
                  : githubCheck?.hasUpdate || !portInstalled
                    ? 'bg-surface-variant border-primary/40 text-primary'
                    : 'bg-surface-container-low border-outline-variant text-secondary'
              }`}
            >
              <Icon
                name={githubCheck && !githubCheck.reachable ? 'cloud_off' : 'cloud_done'}
                size={15}
              />
              <span>{ghLabel}</span>
            </button>
          </Tooltip>

          {/* Cache Warmth Pill + 1-Click Compile Shaders Button */}
          {portInstalled && cacheStatus && (
            <div className="inline-flex items-center gap-1.5">
              <Tooltip
                text={
                  isCacheWarmed
                    ? lang === 'ru'
                      ? `Кэш шейдеров прогрет: ${shaderCountExact.toLocaleString('ru-RU')} шейдеров (shaders.pak) и ${blobCountExact.toLocaleString('ru-RU')} пайплайнов (blobs.pak).`
                      : `Shader cache is warmed: ${shaderCountExact.toLocaleString('en-US')} shaders (shaders.pak) and ${blobCountExact.toLocaleString('en-US')} pipelines (blobs.pak).`
                    : lang === 'ru'
                      ? `Кэш шейдеров ещё не прогрет (${shaderCountExact.toLocaleString('ru-RU')} шейдеров / ${blobCountExact.toLocaleString('ru-RU')} пайплайнов). Нажмите «Скомпилировать шейдеры» рядом, чтобы предварительно собрать Пакет 1 (~60k PSO) и упаковать его в shaders.pak / blobs.pak.`
                      : `Shader cache is not warmed yet (${shaderCountExact.toLocaleString('en-US')} shaders / ${blobCountExact.toLocaleString('en-US')} pipelines). Click "Compile Shaders" beside this badge to precompile Batch 1 (~60k PSOs) and pack into shaders.pak / blobs.pak.`
                }
              >
                <span
                  className={`inline-flex items-center gap-1.5 px-2.5 py-1 rounded-full border text-xs font-semibold font-mono tabular-nums ${
                    isCacheWarmed
                      ? 'bg-success-container/75 border-success/35 text-on-success-container'
                      : 'bg-warning-container/80 border-warning/40 text-on-warning-container'
                  }`}
                >
                  <Icon name={isCacheWarmed ? 'check_circle' : 'auto_awesome'} size={14} />
                  <span>
                    {isCacheWarmed
                      ? `${formatCompactCount(shaderCountExact)} sh / ${formatCompactCount(blobCountExact)} pso`
                      : `${t(lang, 'cacheNotWarmed')} (${formatCompactCount(shaderCountExact)}/${formatCompactCount(blobCountExact)})`}
                  </span>
                </span>
              </Tooltip>

              <Tooltip
                text={
                  lang === 'ru'
                    ? 'Запустить одноразовую предкомпиляцию всех шейдеров и упаковку pack-cache без изменения выбранного игрового пресета'
                    : 'Run one-shot shader pre-compilation and pack-cache without changing your active gameplay preset'
                }
              >
                <button
                  type="button"
                  disabled={processStatus.running || isCompiling}
                  onClick={onCompileAllShaders}
                  className={`inline-flex items-center gap-1 px-2.5 py-1 rounded-full border text-xs font-semibold transition-colors disabled:opacity-50 ${
                    !isCacheWarmed
                      ? 'bg-secondary text-on-secondary border-secondary hover:opacity-90'
                      : 'bg-surface-container-low border-outline-variant text-on-surface hover:border-secondary hover:text-secondary'
                  }`}
                >
                  <Icon name="bolt" size={14} />
                  <span>{t(lang, 'compileShaders')}</span>
                </button>
              </Tooltip>
            </div>
          )}

          {/* Compact Dev Log Toggle Pill */}
          <Tooltip
            text={
              devLogEnabled
                ? lang === 'ru'
                  ? 'Dev Log включён: пишутся файлы логов, консоль и телеметрия VRAM/SPIKE. Нажмите, чтобы выключить (0 накладных расходов).'
                  : 'Dev Log is ON: disk logs, live console, and VRAM/SPIKE telemetry are active. Click to disable (zero overhead).'
                : lang === 'ru'
                  ? 'Dev Log выключен (0 накладных расходов на FPS и диск). Нажмите, чтобы включить запись логов диагностики.'
                  : 'Dev Log is OFF (zero FPS/disk logging overhead). Click to enable diagnostic logging.'
            }
          >
            <button
              type="button"
              onClick={onToggleDevLog}
              className={`inline-flex items-center gap-1.5 px-2.5 py-1 rounded-full border text-xs font-semibold transition-colors ${
                devLogEnabled
                  ? 'bg-surface-variant border-primary/45 text-primary'
                  : 'bg-surface-container-low border-outline-variant text-on-surface-variant hover:text-on-surface'
              }`}
            >
              <Icon name={devLogEnabled ? 'terminal' : 'visibility_off'} size={14} />
              <span>{devLogEnabled ? t(lang, 'devLogOn') : t(lang, 'devLogOff')}</span>
            </button>
          </Tooltip>
        </div>

        <div className="flex flex-wrap items-center gap-2.5">
          {processStatus.running && processStatus.pid && (
            <Tooltip
              text={
                processStatus.compileMode
                  ? lang === 'ru'
                    ? 'Идёт компиляция кэша шейдеров. Идентификатор процесса Windows (PID).'
                    : 'Shader cache compilation is running. Windows Process ID (PID).'
                  : lang === 'ru'
                    ? 'Игра сейчас запущена. Идентификатор системного процесса Windows (PID).'
                    : 'Game is currently running. Windows Process ID (PID).'
              }
            >
              <span className="inline-flex items-center gap-1.5 px-2.5 py-1 rounded-full bg-success-container text-on-success-container font-mono text-xs tabular-nums">
                <span className="w-2 h-2 rounded-full bg-success animate-pulse" />
                {processStatus.compileMode ? t(lang, 'compilingPid') : t(lang, 'runningPid')}{' '}
                {processStatus.pid}
              </span>
            </Tooltip>
          )}

          <Tooltip
            text={
              lang === 'ru'
                ? 'Проверить наличие файлов игры, исполняемого файла порта, шейдеров, кэша и профиля NVIDIA'
                : 'Verify game files, port executable, shader replacements, cache, and NVIDIA shader heap'
            }
          >
            <button
              type="button"
              disabled={checkingIntegrity}
              onClick={onVerifyIntegrity}
              className="inline-flex items-center gap-1.5 px-3.5 py-2 rounded-lg border border-outline-variant bg-surface-container-lowest text-sm font-semibold text-on-surface hover:bg-surface-container-low transition-colors disabled:opacity-50"
            >
              <Icon name="verified_user" size={18} className="text-secondary" />
              <span>{checkingIntegrity ? t(lang, 'checking') : t(lang, 'verifyIntegrity')}</span>
            </button>
          </Tooltip>

          {processStatus.running ? (
            processStatus.compileMode ? (
              <Tooltip
                text={
                  lang === 'ru'
                    ? 'Отменить текущую компиляцию шейдеров и остановить процесс'
                    : 'Cancel shader compilation and stop the background process'
                }
              >
                <button
                  type="button"
                  onClick={onCancelShaderCompile}
                  className="inline-flex items-center gap-1.5 px-5 py-2 rounded-lg bg-error text-white border border-error text-sm font-semibold hover:opacity-90"
                >
                  <Icon name="cancel" size={18} />
                  <span>{t(lang, 'cancelCompile')}</span>
                </button>
              </Tooltip>
            ) : (
              <Tooltip
                text={
                  lang === 'ru'
                    ? 'Немедленно завершить запущенный процесс игры по его точному PID'
                    : 'Immediately terminate the running game process by its exact PID'
                }
              >
                <button
                  type="button"
                  onClick={onStop}
                  className="inline-flex items-center gap-1.5 px-5 py-2 rounded-lg bg-error text-white border border-error text-sm font-semibold hover:opacity-90"
                >
                  <Icon name="stop" size={18} filled />
                  <span>{t(lang, 'stopGame')}</span>
                </button>
              </Tooltip>
            )
          ) : !portInstalled ? (
            <Tooltip
              text={
                lang === 'ru'
                  ? `Порт «${activePort?.name ?? 'RAGE Workshop'}» ещё не скачан. Нажмите, чтобы скачать полную версию (-FULL.zip) с GitHub и автоматически настроить.`
                  : `Port "${activePort?.name ?? 'RAGE Workshop'}" is not installed yet. Click to download -FULL.zip from GitHub and auto-configure.`
              }
            >
              <button
                type="button"
                disabled={isInstallingThis}
                onClick={onInstallActivePort}
                className="inline-flex items-center gap-1.5 px-5 py-2 rounded-lg bg-secondary text-on-secondary border border-secondary hover:opacity-90 text-sm font-semibold shadow-sm disabled:opacity-50"
              >
                <Icon name="download" size={20} />
                <span>
                  {isInstallingThis
                    ? lang === 'ru'
                      ? 'Установка...'
                      : 'Installing...'
                    : lang === 'ru'
                      ? `Установить ${activePort?.name ?? 'порт'}`
                      : `Install ${activePort?.name ?? 'port'}`}
                </span>
              </button>
            </Tooltip>
          ) : currentPreset?.isCompileProfile ? (
            <Tooltip
              text={
                lang === 'ru'
                  ? 'Запустить предкомпиляцию всех шейдеров и автоматическую упаковку shaders.pak / blobs.pak'
                  : 'Run shader pre-compilation and automatically pack shaders.pak / blobs.pak'
              }
            >
              <button
                type="button"
                disabled={isCompiling}
                onClick={onCompileAllShaders}
                className="inline-flex items-center gap-1.5 px-5 py-2 rounded-lg bg-secondary text-on-secondary border border-secondary hover:opacity-90 text-sm font-semibold shadow-sm disabled:opacity-50"
              >
                <Icon name="bolt" size={20} filled />
                <span>{t(lang, 'compileShaders')}</span>
              </button>
            </Tooltip>
          ) : (
            <Tooltip
              text={
                lang === 'ru'
                  ? `Запустить GTA 6 через активный порт (${activePort?.name ?? 'RAGE Workshop'}) с выбранным пресетом`
                  : `Launch GTA 6 via active port (${activePort?.name ?? 'RAGE Workshop'}) using the selected preset`
              }
            >
              <button
                type="button"
                onClick={onLaunch}
                className="inline-flex items-center gap-1.5 px-5 py-2 rounded-lg bg-primary text-on-primary border border-primary hover:bg-primary-container text-sm font-semibold shadow-sm"
              >
                <Icon name="play_arrow" size={20} filled />
                <span>{t(lang, 'launchGame')}</span>
              </button>
            </Tooltip>
          )}
        </div>
      </div>

      {/* Inline Shader Compilation Progress Strip */}
      {compileProgress && (
        <div className="px-5 pb-3 animate-slide-down">
          <div
            className={`p-3 rounded-xl border flex flex-col gap-2 ${
              compileProgress.error || compileProgress.phase === 'error'
                ? 'bg-error-container/40 border-error/45'
                : compileProgress.phase === 'done'
                  ? 'bg-success-container/45 border-success/40'
                  : compileProgress.phase === 'cancelled'
                    ? 'bg-warning-container/45 border-warning/40'
                    : 'bg-surface-container-low border-secondary/45'
            }`}
          >
            <div className="flex flex-wrap items-center justify-between gap-2">
              <div className="flex items-center gap-2 min-w-0 flex-1">
                <span
                  className={`inline-flex items-center gap-1.5 px-2 py-0.5 rounded-full text-[11px] font-semibold shrink-0 ${
                    compileProgress.error || compileProgress.phase === 'error'
                      ? 'bg-error text-white'
                      : compileProgress.phase === 'done'
                        ? 'bg-success text-white'
                        : compileProgress.phase === 'cancelled'
                          ? 'bg-warning text-white'
                          : 'bg-secondary text-on-secondary'
                  }`}
                >
                  {!compileProgress.done && (
                    <span className="w-1.5 h-1.5 rounded-full bg-current animate-pulse" />
                  )}
                  <span>{getCompilePhaseLabel(compileProgress.phase, lang)}</span>
                </span>
                <span
                  className="text-xs font-mono text-on-surface truncate"
                  title={compileProgress.error || compileProgress.message}
                >
                  {compileProgress.error || compileProgress.message}
                </span>
              </div>

              <div className="flex items-center gap-2 shrink-0">
                <span className="font-mono text-xs font-semibold tabular-nums text-on-surface">
                  {Math.round(compileProgress.percent)}%
                </span>
                {!compileProgress.done ? (
                  <button
                    type="button"
                    onClick={onCancelShaderCompile}
                    className="inline-flex items-center gap-1 px-2.5 py-1 rounded-md border border-error/50 bg-error-container/60 text-on-error-container text-xs font-semibold hover:bg-error hover:text-white transition-colors"
                  >
                    <Icon name="close" size={14} />
                    <span>{t(lang, 'cancelCompile')}</span>
                  </button>
                ) : (
                  <button
                    type="button"
                    onClick={onDismissCompileProgress}
                    aria-label={t(lang, 'close')}
                    className="p-1 rounded-md text-on-surface-variant hover:text-on-surface hover:bg-surface-container transition-colors"
                  >
                    <Icon name="close" size={15} />
                  </button>
                )}
              </div>
            </div>

            <ProgressBar
              percent={compileProgress.percent}
              accent={compileProgress.phase === 'packing' ? 'primary' : 'secondary'}
              compact
            />
          </div>
        </div>
      )}

      {/* Global Background Task / Version Switch Progress Bar */}
      {(() => {
        const activeBar =
          globalTask && !globalTask.done
            ? globalTask
            : downloadProgress && !downloadProgress.done
              ? downloadProgress
              : null;
        if (!activeBar) return null;
        return (
          <div className="px-5 pb-3 animate-slide-down">
            <ProgressBar
              percent={activeBar.percent}
              label={activeBar.message}
              speedMbS={activeBar.speedMbS}
              accent="secondary"
              compact
            />
          </div>
        );
      })()}

      {/* Live Component & Backup Verification Strip (persisted in workshop-state.json) */}
      {workshopHealth && (
        <div className="px-5 py-2 bg-surface-container-low/70 border-t border-outline-variant flex flex-wrap items-center gap-1.5 text-[11px]">
          <Tooltip
            text={
              lang === 'ru'
                ? `Версия лаунчера: ${workshopHealth.launcherVersion}. Состояние сохраняется в ${workshopHealth.stateFilePath}`
                : `Launcher version: ${workshopHealth.launcherVersion}. State persisted in ${workshopHealth.stateFilePath}`
            }
          >
            <button
              type="button"
              onClick={() => onSelectTab('github')}
              className={`inline-flex items-center gap-1 px-2 py-0.5 rounded-md border font-mono ${
                workshopHealth.launcherUpToDate === false
                  ? 'bg-warning-container/80 border-warning/40 text-on-warning-container font-semibold'
                  : 'bg-surface-container-lowest border-outline-variant text-on-surface-variant'
              }`}
            >
              <span>
                {lang === 'ru' ? 'Лаунчер' : 'App'} {workshopHealth.launcherVersion}
              </span>
              <span>
                {workshopHealth.launcherUpToDate === true
                  ? '✓'
                  : workshopHealth.launcherUpToDate === false
                    ? '• upd'
                    : ''}
              </span>
            </button>
          </Tooltip>

          {(() => {
            const optiMode = config.launchOptions.optiscalerMode.trim().toLowerCase();
            const optiRequested =
              optiMode !== 'off' &&
              (config.launchOptions.presetId.startsWith('Opti') ||
                (optiMode !== '' && optiMode !== 'auto'));
            const optiMissingForPreset = optiRequested && !workshopHealth.optiscalerInstalled;
            return (
              <Tooltip
                text={
                  optiMissingForPreset
                    ? lang === 'ru'
                      ? 'Выбран пресет OptiScaler, но dxgi.dll не установлен в bin/. Нажмите, чтобы перейти во вкладку «Моды» и установить OptiScaler.'
                      : 'An OptiScaler preset is active, but dxgi.dll is missing from bin/. Click to open Mods tab and install OptiScaler.'
                    : lang === 'ru'
                      ? 'Статус OptiScaler / Streamline / XeFG (нажмите для настройки во вкладке «Моды»)'
                      : 'OptiScaler / Streamline / XeFG status (click to configure in Mods tab)'
                }
              >
                <button
                  type="button"
                  onClick={() => onSelectTab('mods')}
                  className={`inline-flex items-center gap-1 px-2 py-0.5 rounded-md border font-mono ${
                    optiMissingForPreset
                      ? 'bg-error-container/75 border-error/45 text-on-error-container font-semibold'
                      : workshopHealth.optiscalerInstalled && workshopHealth.streamlineReady
                        ? 'bg-success-container/60 border-success/35 text-on-success-container'
                        : 'bg-surface-container-lowest border-outline-variant text-on-surface-variant'
                  }`}
                >
                  <span>
                    OptiScaler{workshopHealth.xefgReady ? '+XeFG' : ''}{' '}
                    {workshopHealth.optiscalerInstalled
                      ? '✓'
                      : optiMissingForPreset
                        ? lang === 'ru'
                          ? 'НЕ УСТАНОВЛЕН!'
                          : 'MISSING!'
                        : '—'}
                  </span>
                </button>
              </Tooltip>
            );
          })()}

          <button
            type="button"
            onClick={() => onSelectTab('mods')}
            className={`inline-flex items-center gap-1 px-2 py-0.5 rounded-md border font-mono ${
              workshopHealth.ruDubInstalled
                ? 'bg-primary/15 border-primary/40 text-primary'
                : workshopHealth.ruDubHasBackup
                  ? 'bg-success-container/60 border-success/35 text-on-success-container'
                  : 'bg-surface-container-lowest border-outline-variant text-on-surface-variant'
            }`}
          >
            <span>
              RU {workshopHealth.ruDubInstalled ? '✓' : '—'}
              {workshopHealth.ruDubHasBackup ? ' (bak ✓)' : ''}
            </span>
          </button>

          <button
            type="button"
            onClick={() => onSelectTab('mods')}
            className={`inline-flex items-center gap-1 px-2 py-0.5 rounded-md border font-mono ${
              workshopHealth.viseInstalled
                ? 'bg-success-container/60 border-success/35 text-on-success-container'
                : 'bg-surface-container-lowest border-outline-variant text-on-surface-variant'
            }`}
          >
            <span>
              VISE {workshopHealth.viseInstalled ? `${workshopHealth.viseVersion ?? '✓'}` : '—'}
            </span>
          </button>

          <button
            type="button"
            onClick={() => onSelectTab('saves')}
            className={`inline-flex items-center gap-1 px-2 py-0.5 rounded-md border font-mono ${
              workshopHealth.savesBackupCount > 0
                ? 'bg-success-container/60 border-success/35 text-on-success-container'
                : 'bg-surface-container-lowest border-outline-variant text-on-surface-variant'
            }`}
          >
            <span>
              {lang === 'ru' ? 'Сейвы' : 'Saves'}: {workshopHealth.savesContainerCount} / bak:{' '}
              {workshopHealth.savesBackupCount}
            </span>
          </button>

          {processStatus.running && (
            <span className="ml-auto font-mono text-[10px] text-secondary font-semibold">
              {lang === 'ru'
                ? 'Фоновая упаковка .pak / .bak после закрытия игры активна'
                : 'Auto background .pak / .bak pack armed on exit'}
            </span>
          )}
        </div>
      )}

      {/* 5 Main Navigation Tabs */}
      <nav
        aria-label="Main navigation"
        className="px-5 bg-surface-container-low border-t border-outline-variant flex items-center gap-1 overflow-x-auto"
      >
        {tabs.map((tab) => {
          const active = activeTab === tab.id;
          return (
            <Tooltip key={tab.id} placement="bottom" text={lang === 'ru' ? tab.tipRu : tab.tipEn}>
              <button
                type="button"
                onClick={() => onSelectTab(tab.id)}
                className={`inline-flex items-center gap-2 px-4 py-2.5 text-sm font-semibold border-b-2 whitespace-nowrap transition-all duration-150 ${
                  active
                    ? 'border-primary text-primary bg-surface-container-lowest/75'
                    : 'border-transparent text-on-surface-variant hover:text-on-surface hover:bg-surface-container/60'
                }`}
              >
                <Icon name={tab.icon} size={18} filled={active} />
                <span>{tab.label}</span>
              </button>
            </Tooltip>
          );
        })}
      </nav>
    </header>
  );
};
