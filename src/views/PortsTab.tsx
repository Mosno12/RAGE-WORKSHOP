import React, { useEffect, useState } from 'react';
import type {
  GithubCheckResponse,
  LauncherConfig,
  PortDiskStatus,
  PortProfile,
  TaskProgressEvent,
} from '../types';
import { api, formatBytes } from '../lib/api';
import { t } from '../i18n/translations';
import { Icon } from '../components/Icon';
import { ProgressBar } from '../components/ProgressBar';
import { Tooltip } from '../components/Tooltip';

interface PortsTabProps {
  config: LauncherConfig;
  portsDisk: PortDiskStatus[];
  installingPortId: string | null;
  portTaskProgress: TaskProgressEvent | null;
  onConfigReplaced: (next: LauncherConfig) => void;
  onInstallOrUpdatePort: (portId: string, targetTag?: string | null) => Promise<void>;
  onChangePortChannel: (portId: string, channel: 'main' | 'release-candidate') => Promise<void>;
  onUninstallPort: (portId: string) => Promise<void>;
  onNotify: (kind: 'info' | 'success' | 'warning' | 'error', msg: string) => void;
}

export const PortsTab: React.FC<PortsTabProps> = ({
  config,
  portsDisk,
  installingPortId,
  portTaskProgress,
  onConfigReplaced,
  onInstallOrUpdatePort,
  onChangePortChannel,
  onUninstallPort,
  onNotify,
}) => {
  const lang = config.language;
  const [selectedId, setSelectedId] = useState<string>(config.activePortId);
  const [exeDraft, setExeDraft] = useState<string>('');
  const [saving, setSaving] = useState(false);
  const [showManualPath, setShowManualPath] = useState(false);
  const [confirmUninstallId, setConfirmUninstallId] = useState<string | null>(null);
  const [analogReleases, setAnalogReleases] = useState<GithubCheckResponse | null>(null);
  const [analogReleasesLoading, setAnalogReleasesLoading] = useState(false);
  const [selectedAnalogTag, setSelectedAnalogTag] = useState<string>('');
  const [switchProgress, setSwitchProgress] = useState<{ percent: number; label: string } | null>(
    null
  );

  const selectedPort =
    config.ports.find((p) => p.id === selectedId) ?? config.ports[0] ?? null;
  const analogPort = config.ports.find((p) => p.id === 'analog-port') ?? null;
  const diskOf = (id: string) => portsDisk.find((d) => d.portId === id);
  const selectedDisk = selectedPort ? diskOf(selectedPort.id) : undefined;

  useEffect(() => {
    if (selectedPort) {
      setExeDraft(selectedPort.exePath);
      setConfirmUninstallId(null);
    }
  }, [selectedPort]);

  useEffect(() => {
    if (!analogPort || selectedPort?.id !== 'analog-port') return;
    let active = true;
    setAnalogReleasesLoading(true);
    void api
      .checkGithubUpdates(analogPort.githubRepo, analogPort.channel)
      .then((res) => {
        if (!active) return;
        setAnalogReleases(res);
        setSelectedAnalogTag('');
      })
      .catch(() => {
        // non-fatal offline fallback
      })
      .finally(() => {
        if (active) setAnalogReleasesLoading(false);
      });
    return () => {
      active = false;
    };
  }, [selectedPort?.id, analogPort?.githubRepo, analogPort?.channel]);

  const handleSwitchPort = async (port: PortProfile) => {
    setSwitchProgress({
      percent: 30,
      label: `${t(lang, 'switchingPort')} (${port.name})`,
    });
    try {
      await new Promise((r) => setTimeout(r, 80));
      setSwitchProgress({
        percent: 75,
        label:
          lang === 'ru'
            ? `Переключение изолированных данных и кэша на «${port.name}»...`
            : `Switching isolated data & cache to "${port.name}"...`,
      });
      const updated = await api.upsertPort(port, true);
      onConfigReplaced(updated);
      setSwitchProgress({
        percent: 100,
        label: lang === 'ru' ? `Активный порт: ${port.name}` : `Active port: ${port.name}`,
      });
      onNotify(
        'success',
        lang === 'ru'
          ? `Активный порт переключён на ${port.name}`
          : `Active port switched to ${port.name}`
      );
      setTimeout(() => setSwitchProgress(null), 600);
    } catch (err) {
      setSwitchProgress(null);
      onNotify('error', String(err));
    }
  };

  const handleSaveExePath = async () => {
    if (!selectedPort) return;
    setSaving(true);
    try {
      const updated = await api.upsertPort(
        {
          ...selectedPort,
          exePath: exeDraft.trim(),
          installedVersion:
            exeDraft.trim().length > 0
              ? selectedPort.installedVersion === 'not-installed'
                ? 'local'
                : selectedPort.installedVersion
              : 'not-installed',
        },
        selectedPort.id === config.activePortId
      );
      onConfigReplaced(updated);
      onNotify(
        'success',
        lang === 'ru'
          ? `Путь для «${selectedPort.name}» сохранён`
          : `Path saved for "${selectedPort.name}"`
      );
    } catch (err) {
      onNotify('error', String(err));
    } finally {
      setSaving(false);
    }
  };

  const handleBrowseExe = async () => {
    const picked = await api.pickFile(t(lang, 'portExeLabel'), [
      { name: 'Port Executable', extensions: ['exe'] },
    ]);
    if (picked) setExeDraft(picked);
  };

  const handleOpenDir = async (dirPath: string) => {
    if (!dirPath.trim()) return;
    try {
      await api.openFolder(dirPath);
    } catch (err) {
      onNotify('error', String(err));
    }
  };

  const portTip = (id: string) =>
    id === 'my-port'
      ? lang === 'ru'
        ? 'Наш оптимизированный порт RAGE Workshop (rage-workshop-port.exe, DX12). Первая установка качает -FULL.zip, обновления — лёгкий -UPDATE.zip из Mosno12/RAGE-WORKSHOP.'
        : 'Our optimized RAGE Workshop port (rage-workshop-port.exe, DX12). First install downloads -FULL.zip, updates use -UPDATE.zip from Mosno12/RAGE-WORKSHOP.'
      : lang === 'ru'
        ? 'Официальный порт сообщества LarpCity (larp). Имеет полностью изолированные сохранения, кэш, моды и автонастройку game-dir.txt. Первая установка — -FULL.zip, обновления — -UPDATE.zip.'
        : 'Official community LarpCity (larp) port with fully isolated saves, cache, mods, and automatic game-dir.txt setup. First install uses -FULL.zip, updates use -UPDATE.zip.';

  return (
    <div className="animate-panel-enter flex flex-col gap-4">
      <div className="bg-surface-container-lowest border border-outline-variant rounded-xl p-4 flex flex-wrap items-center justify-between gap-3">
        <div>
          <h2 className="font-headline text-lg font-semibold text-on-surface">
            {t(lang, 'portsTitle')}
          </h2>
          <p className="text-xs text-on-surface-variant mt-0.5">
            {lang === 'ru'
              ? 'Только 2 официальных порта с полностью раздельными сохранениями, конфигами и кэшем. Первая загрузка идёт по -FULL, обновления — по -UPDATE.'
              : 'Strictly 2 official ports with fully isolated saves, configs, and shader caches. Fresh installs use -FULL; updates use -UPDATE.'}
          </p>
        </div>
        <span className="inline-flex items-center gap-1.5 px-2.5 py-1 rounded-full bg-surface-container-low border border-outline-variant text-xs font-semibold text-on-surface-variant">
          <Icon name="lock" size={14} />
          <span>2 / 2 {lang === 'ru' ? 'официальных порта' : 'official ports'}</span>
        </span>
      </div>

      {switchProgress && (
        <div className="bg-surface-container-lowest border border-primary/50 rounded-xl p-4 animate-slide-down">
          <ProgressBar
            percent={switchProgress.percent}
            label={switchProgress.label}
            accent="primary"
          />
        </div>
      )}

      {installingPortId && portTaskProgress && !portTaskProgress.done && (
        <div className="bg-surface-container-lowest border border-secondary/60 rounded-xl p-4 animate-slide-down">
          <ProgressBar
            percent={portTaskProgress.percent}
            label={portTaskProgress.message}
            speedMbS={portTaskProgress.speedMbS}
            accent="secondary"
          />
        </div>
      )}

      <div className="grid grid-cols-12 gap-4 items-start">
        {/* Left: Strictly 2 Port Cards */}
        <div className="col-span-12 lg:col-span-7 flex flex-col gap-3">
          {config.ports.map((port) => {
            const isActive = port.id === config.activePortId;
            const isSelected = selectedPort?.id === port.id;
            const disk = diskOf(port.id);
            const installed = disk?.installed ?? Boolean(port.exePath.trim());
            const isBusyThis = installingPortId === port.id;

            return (
              <Tooltip key={port.id} className="block" text={portTip(port.id)}>
                <div
                  onClick={() => setSelectedId(port.id)}
                  className={`rw-card-hover p-4 rounded-xl border cursor-pointer flex flex-col gap-3 ${
                    isSelected
                      ? 'border-primary bg-surface-container-lowest'
                      : 'border-outline-variant bg-surface-container-lowest hover:bg-surface-container-low'
                  }`}
                >
                  <div className="flex items-start justify-between gap-3">
                    <div className="min-w-0">
                      <div className="flex flex-wrap items-center gap-2">
                        <span className="font-headline text-base font-bold text-on-surface">
                          {port.name}
                        </span>
                        <span className="font-mono text-[11px] px-2 py-0.5 rounded bg-surface-container border border-outline-variant text-on-surface-variant">
                          {port.api}
                        </span>
                        <span
                          className={`font-mono text-[11px] px-2 py-0.5 rounded-full font-semibold ${
                            installed
                              ? 'bg-success-container text-on-success-container'
                              : 'bg-warning-container text-on-warning-container'
                          }`}
                        >
                          {installed
                            ? `${lang === 'ru' ? 'Установлен' : 'Installed'} • ${port.installedVersion}${port.pinnedVersion ? ' 📌' : ''}`
                            : lang === 'ru'
                              ? 'Не установлен'
                              : 'Not installed'}
                        </span>
                      </div>
                      <p className="text-xs text-on-surface-variant mt-1">{port.subtitle}</p>
                    </div>

                    <div className="flex items-center gap-2 shrink-0">
                      {!installed ? (
                        <button
                          type="button"
                          disabled={installingPortId !== null}
                          onClick={(e) => {
                            e.stopPropagation();
                            void onInstallOrUpdatePort(port.id);
                          }}
                          className="inline-flex items-center gap-1.5 px-3.5 py-1.5 rounded-lg bg-secondary text-on-secondary text-xs font-semibold hover:opacity-90 disabled:opacity-50"
                        >
                          <Icon name="download" size={16} />
                          <span>
                            {isBusyThis
                              ? '...'
                              : lang === 'ru'
                                ? 'Установить (FULL)'
                                : 'Install (FULL)'}
                          </span>
                        </button>
                      ) : isActive ? (
                        <span className="inline-flex items-center gap-1 px-2.5 py-1 rounded-full bg-success-container text-on-success-container text-xs font-semibold">
                          <Icon name="check_circle" size={14} filled />
                          <span>{t(lang, 'activeBadge')}</span>
                        </span>
                      ) : (
                        <button
                          type="button"
                          onClick={(e) => {
                            e.stopPropagation();
                            void handleSwitchPort(port);
                          }}
                          className="inline-flex items-center gap-1 px-3 py-1.5 rounded-lg border border-primary text-primary hover:bg-primary hover:text-on-primary text-xs font-semibold"
                        >
                          <Icon name="swap_horiz" size={15} />
                          <span>{t(lang, 'switchPort')}</span>
                        </button>
                      )}
                    </div>
                  </div>

                  <div className="flex flex-wrap items-center justify-between gap-2 pt-2 border-t border-outline-variant/60 text-xs font-mono">
                    <div className="flex flex-wrap items-center gap-2">
                      <span className="text-secondary inline-flex items-center gap-1">
                        <Icon name="lock" size={12} />
                        {port.githubRepo} ({port.channel === 'release-candidate' ? 'RC' : 'main'})
                      </span>
                      {port.id === 'analog-port' && (
                        <div
                          onClick={(e) => e.stopPropagation()}
                          className="inline-flex items-center rounded-md border border-outline-variant bg-surface-container-low p-0.5"
                        >
                          {(['main', 'release-candidate'] as const).map((ch) => {
                            const chActive = (port.channel || 'main') === ch;
                            return (
                              <button
                                key={ch}
                                type="button"
                                disabled={installingPortId !== null}
                                onClick={() => void onChangePortChannel(port.id, ch)}
                                className={`px-2 py-0.5 rounded text-[10px] font-semibold transition-colors ${
                                  chActive
                                    ? 'bg-primary text-on-primary'
                                    : 'text-on-surface-variant hover:text-on-surface'
                                }`}
                              >
                                {ch === 'main' ? t(lang, 'ghChannelStable') : t(lang, 'ghChannelRc')}
                              </button>
                            );
                          })}
                        </div>
                      )}
                    </div>
                    <span className="text-on-surface-variant tabular-nums">
                      {disk && disk.totalSizeBytes > 0
                        ? formatBytes(disk.totalSizeBytes)
                        : lang === 'ru'
                          ? 'Требуется загрузка с GitHub'
                          : 'Download from GitHub'}
                    </span>
                  </div>
                </div>
              </Tooltip>
            );
          })}
        </div>

        {/* Right Port Lifecycle & Isolated Storage Inspector */}
        <aside className="col-span-12 lg:col-span-5 bg-surface-container-lowest border border-outline-variant rounded-xl p-5 flex flex-col gap-4">
          <div className="flex items-center justify-between">
            <h3 className="font-headline text-base font-semibold text-on-surface">
              {selectedPort?.name ?? t(lang, 'portInspector')}
            </h3>
            {selectedDisk && (
              <span className="font-mono text-xs text-on-surface-variant tabular-nums">
                {selectedDisk.installed ? formatBytes(selectedDisk.totalSizeBytes) : '0 B'}
              </span>
            )}
          </div>

          {selectedPort && (
            <>
              {/* Isolated paths summary */}
              <div className="p-3.5 rounded-lg bg-surface-container-low border border-outline-variant flex flex-col gap-2 text-xs">
                <div className="flex items-center justify-between gap-2">
                  <span className="font-semibold text-on-surface">
                    {lang === 'ru' ? 'Изолированное хранилище порта' : 'Isolated port storage'}
                  </span>
                  <span className="px-2 py-0.5 rounded bg-secondary-container text-on-secondary-container font-mono text-[10px] font-semibold">
                    game-dir.txt: AUTO
                  </span>
                </div>
                {selectedDisk && (
                  <div className="flex flex-col gap-1 font-mono text-[11px] text-on-surface-variant">
                    <div className="truncate" title={selectedDisk.dataDir}>
                      data: {selectedDisk.dataDir}
                    </div>
                    <div className="truncate" title={selectedDisk.cacheDir}>
                      cache: {selectedDisk.cacheDir}
                    </div>
                  </div>
                )}
              </div>

              {/* Channel & Release Picker for LarpCity (`analog-port`) */}
              {selectedPort.id === 'analog-port' && (
                <div className="p-3.5 rounded-lg bg-surface-container-low border border-outline-variant flex flex-col gap-2.5 text-xs">
                  <div className="flex items-center justify-between gap-2">
                    <span className="font-semibold text-on-surface">{t(lang, 'ghChannel')}</span>
                    <div className="inline-flex items-center rounded-md border border-outline-variant bg-surface-container-lowest p-0.5">
                      {(['main', 'release-candidate'] as const).map((ch) => {
                        const chActive = (selectedPort.channel || 'main') === ch;
                        return (
                          <button
                            key={ch}
                            type="button"
                            disabled={installingPortId !== null || analogReleasesLoading}
                            onClick={() => void onChangePortChannel(selectedPort.id, ch)}
                            className={`px-2.5 py-0.5 rounded font-mono text-[11px] font-semibold transition-colors ${
                              chActive
                                ? 'bg-primary text-on-primary'
                                : 'text-on-surface-variant hover:text-on-surface'
                            }`}
                          >
                            {ch === 'main' ? t(lang, 'ghChannelStable') : t(lang, 'ghChannelRc')}
                          </button>
                        );
                      })}
                    </div>
                  </div>
                  <label className="flex flex-col gap-1 text-on-surface-variant font-semibold">
                    <span>{t(lang, 'ghSelectVersion')}</span>
                    <select
                      value={selectedAnalogTag}
                      disabled={analogReleasesLoading || installingPortId !== null}
                      onChange={(e) => setSelectedAnalogTag(e.target.value)}
                      className="px-2.5 py-1.5 rounded-lg border border-outline-variant bg-surface-container-lowest font-mono text-xs text-on-surface focus:outline-none focus:border-primary disabled:opacity-60"
                    >
                      <option value="">
                        {analogReleasesLoading
                          ? '...'
                          : analogReleases?.latestRelease
                            ? `${lang === 'ru' ? 'Авто по каналу' : 'Auto (channel)'} — ${analogReleases.latestRelease.tagName}`
                            : lang === 'ru'
                              ? 'Авто по каналу (последний релиз)'
                              : 'Auto (latest for channel)'}
                      </option>
                      {(analogReleases?.releases ?? []).map((rel) => (
                        <option key={rel.tagName} value={rel.tagName}>
                          {rel.tagName}
                          {rel.prerelease ? ' (pre-release)' : ''}
                        </option>
                      ))}
                    </select>
                  </label>
                </div>
              )}

              {/* Primary Install / Update / Switch Actions */}
              <div className="flex flex-col gap-2">
                <Tooltip
                  className="block"
                  text={
                    selectedDisk?.installed && selectedDisk.managed
                      ? lang === 'ru'
                        ? 'Проверить релиз на GitHub и установить обновление по -UPDATE.zip поверх установленного порта (сохраняя настройки и game-dir.txt)'
                        : 'Check GitHub and overlay -UPDATE.zip on top of this installed port (preserving settings & game-dir.txt)'
                      : lang === 'ru'
                        ? 'Скачать полную сборку (-FULL.zip) с GitHub со всеми DLL/DLSS/FSR, автоматически настроить game-dir.txt и подключить к лаунчеру'
                        : 'Download the complete -FULL.zip build from GitHub with all DLLs/DLSS/FSR and auto-configure game-dir.txt'
                  }
                >
                  <button
                    type="button"
                    disabled={installingPortId !== null}
                    onClick={() =>
                      void onInstallOrUpdatePort(
                        selectedPort.id,
                        selectedPort.id === 'analog-port' && selectedAnalogTag
                          ? selectedAnalogTag
                          : null
                      )
                    }
                    className="w-full inline-flex items-center justify-center gap-2 px-4 py-2.5 rounded-lg bg-primary text-on-primary text-sm font-semibold hover:bg-primary-container disabled:opacity-50"
                  >
                    <Icon
                      name={selectedDisk?.installed && selectedDisk.managed ? 'system_update' : 'download'}
                      size={18}
                    />
                    <span>
                      {installingPortId === selectedPort.id
                        ? lang === 'ru'
                          ? 'Загрузка и установка...'
                          : 'Downloading & installing...'
                        : selectedDisk?.installed && selectedDisk.managed
                          ? lang === 'ru'
                            ? `Обновить ${selectedPort.name}${selectedPort.id === 'analog-port' && selectedAnalogTag ? ` → ${selectedAnalogTag}` : ''} (-UPDATE)`
                            : `Update ${selectedPort.name}${selectedPort.id === 'analog-port' && selectedAnalogTag ? ` → ${selectedAnalogTag}` : ''} (-UPDATE)`
                          : lang === 'ru'
                            ? `Установить ${selectedPort.name}${selectedPort.id === 'analog-port' && selectedAnalogTag ? ` ${selectedAnalogTag}` : ''} (-FULL)`
                            : `Install ${selectedPort.name}${selectedPort.id === 'analog-port' && selectedAnalogTag ? ` ${selectedAnalogTag}` : ''} (-FULL)`}
                    </span>
                  </button>
                </Tooltip>

                {selectedPort.id !== config.activePortId && (
                  <button
                    type="button"
                    disabled={installingPortId !== null}
                    onClick={() => void handleSwitchPort(selectedPort)}
                    className="w-full inline-flex items-center justify-center gap-1.5 px-4 py-2 rounded-lg border border-secondary text-secondary hover:bg-secondary hover:text-on-secondary text-sm font-semibold"
                  >
                    <Icon name="swap_horiz" size={18} />
                    <span>
                      {lang === 'ru'
                        ? `Сделать «${selectedPort.name}» активным`
                        : `Switch active port to "${selectedPort.name}"`}
                    </span>
                  </button>
                )}

                {selectedDisk?.managed && selectedDisk.installDir && (
                  <button
                    type="button"
                    onClick={() => void handleOpenDir(selectedDisk.installDir)}
                    className="w-full inline-flex items-center justify-center gap-1.5 px-3 py-1.5 rounded-lg border border-outline-variant bg-surface-container-low text-xs font-semibold text-on-surface hover:bg-surface-container"
                  >
                    <Icon name="folder_open" size={16} />
                    <span>{lang === 'ru' ? 'Открыть папку порта' : 'Open port folder'}</span>
                  </button>
                )}
              </div>

              {/* Complete 1-Click Port Uninstall (deletes entire managed folder: bin, DLLs, bats, cache, saves) */}
              {selectedDisk?.managed && (
                <div className="pt-3 border-t border-outline-variant flex flex-col gap-2">
                  {confirmUninstallId === selectedPort.id ? (
                    <div className="p-3 rounded-lg bg-error-container/45 border border-error/50 flex flex-col gap-2.5 animate-slide-down">
                      <p className="text-xs text-on-surface leading-snug">
                        {lang === 'ru'
                          ? `Вся папка «${selectedPort.name}» (бинарники, DLL, батники, кэш шейдеров и сохранения этого порта) будет полностью удалена с диска.`
                          : `The entire "${selectedPort.name}" folder (binaries, DLLs, bat scripts, shader cache, and this port's saves) will be permanently deleted.`}
                      </p>
                      <div className="flex items-center gap-2">
                        <button
                          type="button"
                          disabled={installingPortId !== null}
                          onClick={async () => {
                            await onUninstallPort(selectedPort.id);
                            setConfirmUninstallId(null);
                          }}
                          className="flex-1 px-3 py-1.5 rounded-lg bg-error text-white text-xs font-semibold"
                        >
                          {lang === 'ru' ? 'Да, удалить полностью' : 'Yes, delete everything'}
                        </button>
                        <button
                          type="button"
                          onClick={() => setConfirmUninstallId(null)}
                          className="px-3 py-1.5 rounded-lg border border-outline-variant bg-surface-container-lowest text-xs font-semibold text-on-surface"
                        >
                          {lang === 'ru' ? 'Отмена' : 'Cancel'}
                        </button>
                      </div>
                    </div>
                  ) : (
                    <Tooltip
                      className="block"
                      text={
                        lang === 'ru'
                          ? 'Полностью удалить установленный порт вместе с его бинарниками, DLL, батниками, кэшем и сохранениями в один клик'
                          : 'Completely uninstall this port including its binaries, DLLs, bat scripts, cache, and saves in one click'
                      }
                    >
                      <button
                        type="button"
                        disabled={installingPortId !== null}
                        onClick={() => setConfirmUninstallId(selectedPort.id)}
                        className="w-full inline-flex items-center justify-center gap-1.5 px-3.5 py-2 rounded-lg border border-error/45 text-error hover:bg-error-container/50 text-xs font-semibold"
                      >
                        <Icon name="delete_forever" size={17} />
                        <span>
                          {lang === 'ru'
                            ? `Удалить ${selectedPort.name} полностью`
                            : `Uninstall ${selectedPort.name} completely`}
                        </span>
                      </button>
                    </Tooltip>
                  )}
                </div>
              )}

              {/* Compact Local Path Override (for developers / pre-downloaded local builds) */}
              <div className="pt-2 border-t border-outline-variant">
                <button
                  type="button"
                  onClick={() => setShowManualPath((v) => !v)}
                  className="inline-flex items-center gap-1 text-xs font-semibold text-on-surface-variant hover:text-on-surface"
                >
                  <Icon name={showManualPath ? 'expand_less' : 'expand_more'} size={16} />
                  <span>
                    {lang === 'ru'
                      ? 'Указать локальный .exe вручную'
                      : 'Specify local .exe path manually'}
                  </span>
                </button>
                {showManualPath && (
                  <div className="mt-2.5 flex flex-col gap-2 animate-panel-enter">
                    <div className="flex gap-2">
                      <input
                        type="text"
                        value={exeDraft}
                        onChange={(e) => setExeDraft(e.target.value)}
                        placeholder={
                          selectedPort.id === 'my-port'
                            ? 'C:\\Tools\\RAGE-Workshop\\rage-workshop-port.exe'
                            : 'C:\\Tools\\larp\\bin\\larp.exe'
                        }
                        className="flex-1 min-w-0 px-2.5 py-1.5 rounded-lg border border-outline-variant bg-surface-container-low font-mono text-xs text-on-surface focus:outline-none focus:border-primary"
                      />
                      <button
                        type="button"
                        onClick={() => void handleBrowseExe()}
                        className="px-2.5 py-1.5 rounded-lg border border-outline-variant bg-surface-container-lowest text-xs font-semibold text-on-surface"
                      >
                        {t(lang, 'browse')}
                      </button>
                    </div>
                    <button
                      type="button"
                      disabled={saving}
                      onClick={() => void handleSaveExePath()}
                      className="self-start px-3 py-1.5 rounded-lg border border-primary text-primary hover:bg-primary hover:text-on-primary text-xs font-semibold"
                    >
                      {t(lang, 'savePort')}
                    </button>
                  </div>
                )}
              </div>
            </>
          )}
        </aside>
      </div>
    </div>
  );
};
