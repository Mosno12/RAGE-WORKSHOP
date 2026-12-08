import React from 'react';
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
} from '../types';
import { t } from '../i18n/translations';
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
  globalTask: TaskProgressEvent | null;
  activeTab: TabId;
  checkingIntegrity: boolean;
  onSelectTab: (tab: TabId) => void;
  onChangeConsole: (consoleModel: ConsoleModel) => void;
  onSelectPreset: (presetId: string) => void;
  onLaunch: () => void;
  onStop: () => void;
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
  globalTask,
  activeTab,
  checkingIntegrity,
  onSelectTab,
  onChangeConsole,
  onSelectPreset,
  onLaunch,
  onStop,
  onInstallActivePort,
  onVerifyIntegrity,
}) => {
  const lang = config.language;
  const portInstalled = activePortDisk?.installed ?? Boolean(activePort?.exePath?.trim());
  const isInstallingThis = installingPortId === activePort?.id;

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

  const currentPreset = presets.find((p) => p.id === config.launchOptions.presetId);

  return (
    <header className="bg-surface-container-lowest border border-outline-variant rounded-xl overflow-hidden shadow-xs">
      <div className="px-5 py-4 flex flex-wrap items-center justify-between gap-4">
        <div className="flex flex-wrap items-center gap-3">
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

          {/* Preset Picker */}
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
                className="px-3 py-1.5 rounded-lg border border-outline-variant bg-surface-container-low text-sm font-medium text-on-surface focus:outline-none focus:border-primary"
              >
                {presets.map((p) => (
                  <option key={p.id} value={p.id}>
                    {lang === 'ru' ? p.nameRu : p.nameEn}
                  </option>
                ))}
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

          {/* First-Launch Auto Shader Compile Indicator */}
          {portInstalled && cacheStatus && cacheStatus.shadersPakBytes < 64 && (
            <Tooltip
              text={
                lang === 'ru'
                  ? 'Кэш шейдеров ещё не собран: при первом запуске GTA 6 скомпилирует все шейдеры и пайплайны под вашу GPU, а после выхода лаунчер автоматически упакует их в shaders.pak / blobs.pak для быстрых следующих стартов.'
                  : 'Shader cache not packed yet: on your first launch GTA 6 will compile shaders & pipelines for your GPU, and RAGE Workshop will automatically run pack-cache on exit so subsequent launches start fast.'
              }
            >
              <span className="inline-flex items-center gap-1.5 px-2.5 py-1 rounded-full bg-secondary-container text-on-secondary-container border border-secondary/35 text-xs font-semibold">
                <Icon name="auto_awesome" size={14} />
                <span>
                  {lang === 'ru'
                    ? 'Первый запуск: авто-компиляция кэша'
                    : 'First run: auto shader compile'}
                </span>
              </span>
            </Tooltip>
          )}
        </div>

        <div className="flex flex-wrap items-center gap-2.5">
          {processStatus.running && processStatus.pid && (
            <Tooltip
              text={
                lang === 'ru'
                  ? 'Игра сейчас запущена. Идентификатор системного процесса Windows (PID).'
                  : 'Game is currently running. Windows Process ID (PID).'
              }
            >
              <span className="inline-flex items-center gap-1.5 px-2.5 py-1 rounded-full bg-success-container text-on-success-container font-mono text-xs tabular-nums">
                <span className="w-2 h-2 rounded-full bg-success animate-pulse" />
                {t(lang, 'runningPid')} {processStatus.pid}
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

      {/* Global Background Task Bar */}
      {globalTask && !globalTask.done && (
        <div className="px-5 pb-3 animate-slide-down">
          <ProgressBar
            percent={globalTask.percent}
            label={globalTask.message}
            speedMbS={globalTask.speedMbS}
            accent="secondary"
            compact
          />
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
