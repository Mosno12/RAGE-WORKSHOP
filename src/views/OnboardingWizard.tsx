import React, { useEffect, useState } from 'react';
import type {
  Language,
  LauncherConfig,
  SkinId,
  SystemDiagnostics,
  TaskProgressEvent,
  ThemeMode,
} from '../types';
import { api, newTaskId } from '../lib/api';
import { t } from '../i18n/translations';
import { Icon } from '../components/Icon';
import { ProgressBar } from '../components/ProgressBar';
import { Tooltip } from '../components/Tooltip';

interface OnboardingWizardProps {
  config: LauncherConfig;
  diagnostics: SystemDiagnostics | null;
  diagLoading: boolean;
  scanProgress: TaskProgressEvent | null;
  installingPortId: string | null;
  portTaskProgress: TaskProgressEvent | null;
  onRefreshDiag: () => void;
  onUpdateConfig: (next: LauncherConfig) => Promise<void>;
  onInstallPrimaryPort: () => Promise<void>;
  onNotify: (kind: 'info' | 'success' | 'warning' | 'error', msg: string) => void;
}

export const OnboardingWizard: React.FC<OnboardingWizardProps> = ({
  config,
  diagnostics,
  diagLoading,
  scanProgress,
  installingPortId,
  portTaskProgress,
  onRefreshDiag,
  onUpdateConfig,
  onInstallPrimaryPort,
  onNotify,
}) => {
  const [step, setStep] = useState<1 | 2 | 3>(1);
  const [scanning, setScanning] = useState(false);
  const [nvApplying, setNvApplying] = useState(false);
  const [foundGames, setFoundGames] = useState<string[]>(diagnostics?.detectedGamePaths ?? []);
  const [foundPorts, setFoundPorts] = useState<string[]>(diagnostics?.detectedPortExes ?? []);
  const [defaultStorageDir, setDefaultStorageDir] = useState<string>('');

  useEffect(() => {
    let alive = true;
    void api
      .getDefaultStorageDir()
      .then((dir) => {
        if (alive) setDefaultStorageDir(dir);
      })
      .catch(() => {});
    return () => {
      alive = false;
    };
  }, []);

  const lang = config.language;
  const activePort = config.ports.find((p) => p.id === config.activePortId) ?? config.ports[0];

  const setLang = (language: Language) => {
    void onUpdateConfig({ ...config, language });
  };

  const pickSkin = (skin: SkinId) => {
    const theme: ThemeMode = skin === 'vice-night' ? 'dark' : 'light';
    void onUpdateConfig({ ...config, skin, theme });
  };

  const setGameDir = (gameDir: string) => {
    void onUpdateConfig({ ...config, gameDir });
  };

  const setPrimaryExe = (exePath: string) => {
    const ports = config.ports.map((p) =>
      p.id === config.activePortId ? { ...p, exePath } : p
    );
    void onUpdateConfig({ ...config, ports });
  };

  const setStorageDir = (storageDir: string) => {
    void onUpdateConfig({ ...config, storageDir });
  };

  const handleBrowseGame = async () => {
    const dir = await api.pickDirectory(t(lang, 'gameDirLabel'));
    if (dir) setGameDir(dir);
  };

  const handleBrowsePort = async () => {
    const exe = await api.pickFile(t(lang, 'portExeLabel'), [
      { name: 'Executable', extensions: ['exe'] },
    ]);
    if (exe) setPrimaryExe(exe);
  };

  const handleApplyNvProfile = async (targetMb: number) => {
    setNvApplying(true);
    try {
      const msg = await api.applyNvProfileUac(targetMb);
      onNotify('info', msg);
      setTimeout(() => onRefreshDiag(), 2200);
    } catch (err) {
      onNotify('error', String(err));
    } finally {
      setNvApplying(false);
    }
  };

  const handleBrowseStorage = async () => {
    const dir = await api.pickDirectory(t(lang, 'storageDirLabel'));
    if (dir) setStorageDir(dir);
  };

  const handleAutoScan = async () => {
    setScanning(true);
    try {
      const res = await api.scanForGame(newTaskId('scan'));
      setFoundGames(res.gameDirs);
      setFoundPorts(res.portExes);
      if (res.gameDirs.length > 0 && !config.gameDir) {
        setGameDir(res.gameDirs[0]);
      }
      if (res.portExes.length > 0 && !activePort?.exePath) {
        setPrimaryExe(res.portExes[0]);
      }
      onNotify(
        'success',
        lang === 'ru'
          ? `Сканирование завершено: найдено игр ${res.gameDirs.length}, портов ${res.portExes.length}`
          : `Scan complete: found ${res.gameDirs.length} game(s), ${res.portExes.length} port(s)`
      );
    } catch (err) {
      onNotify('error', String(err));
    } finally {
      setScanning(false);
    }
  };

  const handleFinish = async () => {
    await onUpdateConfig({ ...config, onboardingCompleted: true });
  };

  const detectedGamesMerged = Array.from(
    new Set([...(diagnostics?.detectedGamePaths ?? []), ...foundGames])
  );
  const detectedPortsMerged = Array.from(
    new Set([...(diagnostics?.detectedPortExes ?? []), ...foundPorts])
  );

  return (
    <div className="min-h-full bg-surface text-on-surface flex flex-col justify-center py-8 px-6">
      <div className="max-w-[1060px] w-full mx-auto flex flex-col gap-5">
        <div className="bg-surface-container-lowest border border-outline-variant rounded-xl overflow-hidden shadow-sm">
          {/* Stepper Indicator */}
          <div className="px-6 py-4 border-b border-outline-variant bg-surface-container-low flex flex-wrap items-center justify-between gap-3">
            <div className="flex flex-wrap items-center gap-2.5">
              {[
                {
                  n: 1 as const,
                  label: t(lang, 'step1Title'),
                  icon: 'rocket_launch',
                  tipRu: 'Выбор языка и реальная проверка видеокарты, ОЗУ и DX12',
                  tipEn: 'Language selection and real GPU, RAM & DX12 verification',
                },
                {
                  n: 2 as const,
                  label: t(lang, 'step2Title'),
                  icon: 'folder_managed',
                  tipRu: 'Указание папки GTA 6, бинарника порта и папки хранения данных/кэша',
                  tipEn: 'Configure GTA 6 folder, port executable, and saves/cache storage folder',
                },
                {
                  n: 3 as const,
                  label: t(lang, 'step3Title'),
                  icon: 'palette',
                  tipRu: 'Выбор оформления, автообновлений и автобэкапов',
                  tipEn: 'Choose launcher theme, auto-updates, and automatic backups',
                },
              ].map((item, i) => {
                const active = step === item.n;
                const done = step > item.n;
                return (
                  <React.Fragment key={item.n}>
                    <Tooltip text={lang === 'ru' ? item.tipRu : item.tipEn}>
                      <button
                        type="button"
                        onClick={() => setStep(item.n)}
                        className={`inline-flex items-center gap-2 px-3 py-1.5 rounded-lg border text-sm font-semibold transition-all duration-150 ${
                          active
                            ? 'bg-primary text-on-primary border-primary shadow-xs'
                            : done
                              ? 'bg-secondary-container text-on-secondary-container border-secondary/40'
                              : 'bg-surface-container-lowest text-on-surface-variant border-outline-variant hover:text-on-surface'
                        }`}
                      >
                        <Icon name={done ? 'check_circle' : item.icon} size={17} />
                        <span>
                          {item.n}. {item.label}
                        </span>
                      </button>
                    </Tooltip>
                    {i < 2 && <Icon name="chevron_right" size={18} className="text-outline" />}
                  </React.Fragment>
                );
              })}
            </div>
            <span className="font-mono text-xs px-2.5 py-1 rounded-md bg-surface-container-lowest border border-outline-variant text-on-surface-variant tabular-nums">
              {t(lang, 'onboardBadge')} • {step}/3
            </span>
          </div>

          {/* Step Body */}
          <div key={step} className="p-6 animate-panel-enter">
            {step === 1 && (
              <div className="grid grid-cols-12 gap-6">
                <div className="col-span-12 lg:col-span-5 flex flex-col gap-4">
                  <div>
                    <h1 className="font-display text-2xl font-bold text-on-surface">
                      {t(lang, 'onboardTitle')}
                    </h1>
                    <p className="text-sm text-on-surface-variant mt-1.5">
                      {t(lang, 'onboardLead')}
                    </p>
                  </div>

                  <div className="p-4 rounded-xl bg-surface-container-low border border-outline-variant flex flex-col gap-2.5">
                    <span className="text-sm font-semibold text-on-surface">
                      {t(lang, 'chooseLang')}
                    </span>
                    <div className="grid grid-cols-2 gap-2">
                      {(
                        [
                          { id: 'ru' as const, label: 'Русский', code: 'RU' },
                          { id: 'en' as const, label: 'English', code: 'EN' },
                        ] as const
                      ).map((opt) => (
                        <button
                          key={opt.id}
                          type="button"
                          onClick={() => setLang(opt.id)}
                          className={`px-3 py-2 rounded-lg border text-sm font-semibold flex items-center justify-between transition-all duration-150 ${
                            lang === opt.id
                              ? 'bg-primary text-on-primary border-primary shadow-xs'
                              : 'bg-surface-container-lowest text-on-surface border-outline-variant hover:bg-surface-container'
                          }`}
                        >
                          <span>{opt.label}</span>
                          <span className="font-mono text-xs opacity-80">{opt.code}</span>
                        </button>
                      ))}
                    </div>
                  </div>
                </div>

                <div className="col-span-12 lg:col-span-7 flex flex-col gap-3">
                  <div className="flex items-center justify-between">
                    <h2 className="font-headline text-base font-semibold text-on-surface">
                      {t(lang, 'systemDiag')}
                    </h2>
                    <Tooltip
                      text={
                        lang === 'ru'
                          ? 'Повторно считать видеокарту, объём VRAM, CPU, ОЗУ и доступность GitHub'
                          : 'Re-probe real GPU, VRAM, CPU, RAM, and GitHub reachability'
                      }
                    >
                      <button
                        type="button"
                        onClick={onRefreshDiag}
                        disabled={diagLoading}
                        className="inline-flex items-center gap-1.5 px-3 py-1 rounded-lg border border-outline-variant text-xs font-semibold text-on-surface hover:bg-surface-container-low transition-colors disabled:opacity-50"
                      >
                        <Icon name="refresh" size={15} />
                        <span>{t(lang, 'refreshDiag')}</span>
                      </button>
                    </Tooltip>
                  </div>

                  <div className="grid grid-cols-1 gap-2.5">
                    <Tooltip
                      className="block"
                      text={
                        lang === 'ru'
                          ? 'Реальная видеокарта и видеопамять, считанные через Win32 DXGI. Используется для авторасчёта бюджета стриминга (--stream-budget).'
                          : 'Real GPU and dedicated VRAM detected via Win32 DXGI. Used to auto-tune --stream-budget.'
                      }
                    >
                      <div className="p-3.5 rounded-lg bg-surface-container-low border border-outline-variant flex items-center justify-between gap-3">
                        <div className="min-w-0">
                          <div className="text-xs font-semibold text-on-surface-variant">
                            {t(lang, 'gpuLabel')}
                          </div>
                          <div className="font-mono text-sm text-on-surface truncate mt-0.5">
                            {diagnostics?.primaryGpu
                              ? `${diagnostics.primaryGpu.name} (${diagnostics.primaryGpu.vramMib} MiB)`
                              : diagLoading
                                ? '...'
                                : '—'}
                          </div>
                        </div>
                        <span
                          className={`px-2.5 py-0.5 rounded-full text-xs font-semibold shrink-0 ${
                            diagnostics?.primaryGpu?.dx12Supported
                              ? 'bg-success-container text-on-success-container'
                              : 'bg-warning-container text-on-warning-container'
                          }`}
                        >
                          {diagnostics?.primaryGpu?.dx12Supported
                            ? t(lang, 'dx12Ready')
                            : t(lang, 'dx12Missing')}
                        </span>
                      </div>
                    </Tooltip>

                    <Tooltip
                      className="block"
                      text={
                        lang === 'ru'
                          ? 'Процессор, число физических/логических ядер и общий объём оперативной памяти вашей системы'
                          : 'Processor model, physical/logical core count, and total system memory'
                      }
                    >
                      <div className="p-3.5 rounded-lg bg-surface-container-low border border-outline-variant flex items-center justify-between gap-3">
                        <div className="min-w-0">
                          <div className="text-xs font-semibold text-on-surface-variant">
                            {t(lang, 'cpuLabel')}
                          </div>
                          <div className="font-mono text-sm text-on-surface truncate mt-0.5">
                            {diagnostics
                              ? `${diagnostics.cpuBrand} • ${diagnostics.physicalCores}C/${diagnostics.logicalCores}T • ${diagnostics.ramGib} GiB RAM`
                              : '...'}
                          </div>
                        </div>
                        <span className="font-mono text-xs px-2 py-0.5 rounded bg-surface-container-lowest border border-outline-variant text-on-surface-variant shrink-0">
                          {diagnostics?.osVersion ?? 'Windows'}
                        </span>
                      </div>
                    </Tooltip>

                    <Tooltip
                      className="block"
                      text={
                        lang === 'ru'
                          ? 'Проверка связи с официальным репозиторием Mosno12/RAGE-WORKSHOP для обязательных обновлений и загрузок'
                          : 'Connectivity check to official Mosno12/RAGE-WORKSHOP repository for updates and downloads'
                      }
                    >
                      <div className="p-3.5 rounded-lg bg-surface-container-low border border-outline-variant flex items-center justify-between gap-3">
                        <div className="min-w-0">
                          <div className="text-xs font-semibold text-on-surface-variant">
                            {t(lang, 'githubLabel')}
                          </div>
                          <div className="font-mono text-xs text-on-surface mt-0.5">
                            {activePort?.githubRepo || 'Mosno12/RAGE-WORKSHOP'} •{' '}
                            {diagnostics?.githubStatus ?? '...'}
                          </div>
                        </div>
                        <span
                          className={`px-2.5 py-0.5 rounded-full text-xs font-semibold shrink-0 ${
                            diagnostics?.githubReachable
                              ? 'bg-success-container text-on-success-container'
                              : 'bg-warning-container text-on-warning-container'
                          }`}
                        >
                          {diagnostics?.githubReachable ? t(lang, 'online') : t(lang, 'offline')}
                        </span>
                      </div>
                    </Tooltip>

                    {diagnostics?.nvShaderHeapStatus && (() => {
                      const nv = diagnostics.nvShaderHeapStatus;
                      const recMb = nv.recommendedMb || 1024;
                      const isNotApplicable =
                        nv.statusKind === 'not_applicable' || nv.isNvidia === false;
                      const isOversized = nv.statusKind === 'oversized_for_vram';
                      const applyLabel = isOversized
                        ? lang === 'ru'
                          ? `Снизить до ${recMb} MiB (UAC)`
                          : `Lower to ${recMb} MiB (UAC)`
                        : lang === 'ru'
                          ? `Применить ${recMb} MiB (UAC)`
                          : `Apply ${recMb} MiB (UAC)`;
                      return (
                        <Tooltip
                          className="block"
                          text={
                            isNotApplicable
                              ? lang === 'ru'
                                ? 'Видеокарта не NVIDIA — профиль буфера шейдеров NVIDIA не требуется.'
                                : 'Non-NVIDIA GPU — NVIDIA shader heap profile is not required.'
                              : lang === 'ru'
                                ? `Настройка драйвера NVIDIA (0x001ABC0F): для вашей видеокарты рекомендуется ${recMb} MiB (1024 MiB для 8–10 ГБ, 2048 MiB для 12 ГБ+).`
                                : `NVIDIA driver setting (0x001ABC0F): ${recMb} MiB is recommended for your GPU (1024 MiB for 8–10 GB, 2048 MiB for 12 GB+).`
                          }
                        >
                          <div className="p-3.5 rounded-lg bg-surface-container-low border border-outline-variant flex flex-col gap-2">
                            <div className="flex items-center justify-between gap-3">
                              <div className="min-w-0">
                                <div className="text-xs font-semibold text-on-surface-variant">
                                  {isNotApplicable
                                    ? t(lang, 'nvHeapLabel')
                                    : `${t(lang, 'nvHeapLabel')} (${recMb} MiB)`}
                                </div>
                                <div className="font-mono text-xs text-on-surface whitespace-pre-wrap break-all mt-0.5">
                                  {nv.rawOutput}
                                </div>
                              </div>
                              <span
                                className={`px-2.5 py-0.5 rounded-full text-xs font-semibold shrink-0 ${
                                  isNotApplicable
                                    ? 'bg-surface-container border border-outline-variant text-on-surface-variant'
                                    : nv.ok
                                      ? 'bg-success-container text-on-success-container'
                                      : 'bg-warning-container text-on-warning-container'
                                }`}
                              >
                                {isNotApplicable ? 'N/A' : nv.ok ? 'OK' : 'WARN'}
                              </span>
                            </div>
                            {!isNotApplicable && !nv.ok && nv.available && (
                              <button
                                type="button"
                                disabled={nvApplying}
                                onClick={() => void handleApplyNvProfile(recMb)}
                                className="self-start inline-flex items-center gap-1.5 px-3 py-1.5 rounded-lg border border-primary text-primary hover:bg-primary hover:text-on-primary text-xs font-semibold disabled:opacity-50"
                              >
                                <Icon name="admin_panel_settings" size={14} />
                                <span>{nvApplying ? '...' : applyLabel}</span>
                              </button>
                            )}
                          </div>
                        </Tooltip>
                      );
                    })()}
                  </div>
                </div>
              </div>
            )}

            {step === 2 && (
              <div className="flex flex-col gap-5">
                <div className="grid grid-cols-12 gap-4">
                  <div className="col-span-12 flex flex-col gap-1.5">
                    <label className="text-sm font-semibold text-on-surface">
                      {t(lang, 'gameDirLabel')}
                    </label>
                    <div className="flex flex-wrap gap-2">
                      <input
                        type="text"
                        value={config.gameDir}
                        onChange={(e) => setGameDir(e.target.value)}
                        placeholder="C:\Games\GTA6"
                        className="flex-1 min-w-[260px] px-3 py-2 rounded-lg border border-outline-variant bg-surface-container-low font-mono text-sm text-on-surface focus:outline-none focus:border-primary"
                      />
                      <Tooltip
                        text={
                          lang === 'ru'
                            ? 'Выбрать вручную папку, в которой лежит game_scarlett_master.exe'
                            : 'Browse manually for the folder containing game_scarlett_master.exe'
                        }
                      >
                        <button
                          type="button"
                          onClick={handleBrowseGame}
                          className="inline-flex items-center gap-1.5 px-3.5 py-2 rounded-lg border border-outline-variant bg-surface-container-lowest text-sm font-semibold text-on-surface hover:bg-surface-container"
                        >
                          <Icon name="folder_open" size={18} />
                          <span>{t(lang, 'browse')}</span>
                        </button>
                      </Tooltip>
                      <Tooltip
                        text={
                          lang === 'ru'
                            ? 'Быстро просканировать локальные диски для поиска GTA 6 и бинарника порта'
                            : 'Scan local fixed drives to automatically locate GTA 6 and the port binary'
                        }
                      >
                        <button
                          type="button"
                          disabled={scanning}
                          onClick={handleAutoScan}
                          className="inline-flex items-center gap-1.5 px-3.5 py-2 rounded-lg bg-secondary text-on-secondary border border-secondary text-sm font-semibold hover:opacity-90 disabled:opacity-50"
                        >
                          <Icon name="search" size={18} />
                          <span>{scanning ? t(lang, 'scanning') : t(lang, 'autoSearch')}</span>
                        </button>
                      </Tooltip>
                    </div>
                  </div>

                  <div className="col-span-12 flex flex-col gap-1.5">
                    <label className="text-sm font-semibold text-on-surface">
                      {t(lang, 'portExeLabel')}
                    </label>
                    <div className="flex flex-wrap gap-2">
                      <input
                        type="text"
                        value={activePort?.exePath ?? ''}
                        onChange={(e) => setPrimaryExe(e.target.value)}
                        placeholder="C:\Tools\RAGE-Workshop\rage-workshop-port.exe"
                        className="flex-1 min-w-[260px] px-3 py-2 rounded-lg border border-outline-variant bg-surface-container-low font-mono text-sm text-on-surface focus:outline-none focus:border-primary"
                      />
                      <Tooltip
                        text={
                          lang === 'ru'
                            ? 'Указать исполняемый файл порта (rage-workshop-port.exe или larp.exe)'
                            : 'Select the port executable (rage-workshop-port.exe or larp.exe)'
                        }
                      >
                        <button
                          type="button"
                          onClick={handleBrowsePort}
                          className="inline-flex items-center gap-1.5 px-3.5 py-2 rounded-lg border border-outline-variant bg-surface-container-lowest text-sm font-semibold text-on-surface hover:bg-surface-container"
                        >
                          <Icon name="folder_open" size={18} />
                          <span>{t(lang, 'browse')}</span>
                        </button>
                      </Tooltip>
                      <Tooltip
                        text={
                          lang === 'ru'
                            ? 'Скачать официальный порт RAGE Workshop (-FULL.zip) напрямую с GitHub (Mosno12/RAGE-WORKSHOP)'
                            : 'Download the official RAGE Workshop port (-FULL.zip) directly from GitHub (Mosno12/RAGE-WORKSHOP)'
                        }
                      >
                        <button
                          type="button"
                          disabled={installingPortId !== null}
                          onClick={() => void onInstallPrimaryPort()}
                          className="inline-flex items-center gap-1.5 px-3.5 py-2 rounded-lg bg-primary text-on-primary text-sm font-semibold hover:bg-primary-container disabled:opacity-50"
                        >
                          <Icon name="cloud_download" size={18} />
                          <span>
                            {installingPortId
                              ? '...'
                              : lang === 'ru'
                                ? 'Скачать с GitHub (FULL)'
                                : 'Download from GitHub (FULL)'}
                          </span>
                        </button>
                      </Tooltip>
                    </div>
                    {installingPortId && portTaskProgress && !portTaskProgress.done && (
                      <div className="mt-2 p-3 rounded-lg bg-surface-container-low border border-secondary/50 animate-slide-down">
                        <ProgressBar
                          percent={portTaskProgress.percent}
                          label={portTaskProgress.message}
                          speedMbS={portTaskProgress.speedMbS}
                          accent="secondary"
                        />
                      </div>
                    )}
                  </div>

                  {/* Storage Folder (saves, cache, configs, logs, ports) */}
                  <div className="col-span-12 flex flex-col gap-1.5 pt-2 border-t border-outline-variant">
                    <label className="text-sm font-semibold text-on-surface">
                      {t(lang, 'storageDirLabel')}
                    </label>
                    <div className="flex flex-wrap gap-2">
                      <input
                        type="text"
                        value={config.storageDir}
                        onChange={(e) => setStorageDir(e.target.value)}
                        placeholder={defaultStorageDir || '%LOCALAPPDATA%\\larp'}
                        className="flex-1 min-w-[260px] px-3 py-2 rounded-lg border border-outline-variant bg-surface-container-low font-mono text-sm text-on-surface focus:outline-none focus:border-primary"
                      />
                      <Tooltip
                        text={
                          lang === 'ru'
                            ? 'Выбрать отдельную папку (например на диске D:) для сохранений, кэша шейдеров и логов'
                            : 'Choose a custom folder (e.g. on D:) to store saves, shader caches, and logs'
                        }
                      >
                        <button
                          type="button"
                          onClick={handleBrowseStorage}
                          className="inline-flex items-center gap-1.5 px-3.5 py-2 rounded-lg border border-outline-variant bg-surface-container-lowest text-sm font-semibold text-on-surface hover:bg-surface-container"
                        >
                          <Icon name="folder_open" size={18} />
                          <span>{t(lang, 'browse')}</span>
                        </button>
                      </Tooltip>
                      {config.storageDir.trim().length > 0 && (
                        <Tooltip
                          text={
                            lang === 'ru'
                              ? 'Вернуть стандартное хранилище Windows (%LOCALAPPDATA%\\larp)'
                              : 'Revert to default Windows storage (%LOCALAPPDATA%\\larp)'
                          }
                        >
                          <button
                            type="button"
                            onClick={() => setStorageDir('')}
                            className="inline-flex items-center gap-1.5 px-3 py-2 rounded-lg border border-outline-variant bg-surface-container-low text-xs font-semibold text-on-surface-variant hover:text-on-surface hover:bg-surface-container"
                          >
                            <Icon name="restart_alt" size={16} />
                            <span>{t(lang, 'storageDefaultBtn')}</span>
                          </button>
                        </Tooltip>
                      )}
                    </div>
                    <p className="text-xs text-on-surface-variant leading-relaxed">
                      {t(lang, 'storageDirHint')}
                    </p>
                    {(() => {
                      const base = (config.storageDir.trim() || defaultStorageDir).replace(
                        /[\\/]+$/,
                        ''
                      );
                      if (!base) return null;
                      return (
                        <div className="flex flex-wrap items-center gap-2 pt-1 font-mono text-[11px] text-on-surface-variant">
                          <span className="px-2 py-0.5 rounded bg-surface-container-low border border-outline-variant">
                            data: {base}\data
                          </span>
                          <span className="px-2 py-0.5 rounded bg-surface-container-low border border-outline-variant">
                            cache: {base}\cache
                          </span>
                          <span className="px-2 py-0.5 rounded bg-surface-container-low border border-outline-variant">
                            {config.storageDir.trim()
                              ? `logs & ports: ${base}\\{logs,ports}`
                              : 'logs & ports: %LOCALAPPDATA%\\RAGE Workshop'}
                          </span>
                        </div>
                      );
                    })()}
                  </div>
                </div>

                {scanProgress && (
                  <div className="p-3.5 rounded-lg bg-surface-container-low border border-outline-variant">
                    <ProgressBar
                      percent={scanProgress.percent}
                      label={scanProgress.message}
                      accent="secondary"
                    />
                  </div>
                )}

                {(detectedGamesMerged.length > 0 || detectedPortsMerged.length > 0) && (
                  <div className="p-4 rounded-lg bg-surface-container-low border border-outline-variant flex flex-col gap-2.5">
                    <span className="text-xs font-semibold text-on-surface-variant">
                      {t(lang, 'detectedFound')}
                    </span>
                    <div className="flex flex-wrap gap-2">
                      {detectedGamesMerged.map((g) => (
                        <button
                          key={g}
                          type="button"
                          onClick={() => setGameDir(g)}
                          className="inline-flex items-center gap-1.5 px-2.5 py-1 rounded-md border border-outline-variant bg-surface-container-lowest hover:border-primary text-xs font-mono text-on-surface transition-colors"
                        >
                          <Icon name="sports_esports" size={14} className="text-primary" />
                          <span>{g}</span>
                        </button>
                      ))}
                      {detectedPortsMerged.map((p) => (
                        <button
                          key={p}
                          type="button"
                          onClick={() => setPrimaryExe(p)}
                          className="inline-flex items-center gap-1.5 px-2.5 py-1 rounded-md border border-outline-variant bg-surface-container-lowest hover:border-secondary text-xs font-mono text-on-surface transition-colors"
                        >
                          <Icon name="terminal" size={14} className="text-secondary" />
                          <span>{p}</span>
                        </button>
                      ))}
                    </div>
                  </div>
                )}
              </div>
            )}

            {step === 3 && (
              <div className="flex flex-col gap-5">
                <div>
                  <h2 className="font-headline text-lg font-semibold text-on-surface">
                    {t(lang, 'skinTitle')}
                  </h2>
                  <div className="grid grid-cols-1 md:grid-cols-3 gap-3 mt-3">
                    {(
                      [
                        {
                          id: 'vice-light' as const,
                          name: t(lang, 'skinViceLight'),
                          desc: t(lang, 'skinViceLightDesc'),
                          swatches: ['#FBF9FC', '#80008C', '#006A63'],
                        },
                        {
                          id: 'oceanic-teal' as const,
                          name: t(lang, 'skinOceanic'),
                          desc: t(lang, 'skinOceanicDesc'),
                          swatches: ['#F7FBFA', '#006A63', '#80008C'],
                        },
                        {
                          id: 'vice-night' as const,
                          name: t(lang, 'skinNight'),
                          desc: t(lang, 'skinNightDesc'),
                          swatches: ['#111115', '#E879F9', '#2DD4BF'],
                        },
                      ] as const
                    ).map((sk) => {
                      const selected = config.skin === sk.id;
                      return (
                        <button
                          key={sk.id}
                          type="button"
                          onClick={() => pickSkin(sk.id)}
                          className={`rw-card-hover text-left p-4 rounded-xl border flex flex-col gap-2.5 ${
                            selected
                              ? 'border-primary bg-surface-variant/35'
                              : 'border-outline-variant bg-surface-container-low hover:bg-surface-container'
                          }`}
                        >
                          <div className="flex items-center justify-between">
                            <span className="font-headline font-semibold text-on-surface">
                              {sk.name}
                            </span>
                            <div className="flex items-center gap-1">
                              {sk.swatches.map((hex) => (
                                <span
                                  key={hex}
                                  className="w-4 h-4 rounded-full border border-outline-variant"
                                  style={{ backgroundColor: hex }}
                                />
                              ))}
                            </div>
                          </div>
                          <p className="text-xs text-on-surface-variant leading-relaxed">
                            {sk.desc}
                          </p>
                        </button>
                      );
                    })}
                  </div>
                </div>

                <div className="grid grid-cols-1 md:grid-cols-2 gap-3">
                  <Tooltip
                    className="block"
                    text={
                      lang === 'ru'
                        ? 'При запуске лаунчера автоматически проверять наличие обязательных обновлений на GitHub'
                        : 'Automatically check for mandatory GitHub releases on launcher startup'
                    }
                  >
                    <label className="p-3.5 rounded-lg bg-surface-container-low border border-outline-variant flex items-center justify-between gap-3">
                      <span className="text-sm font-medium text-on-surface">
                        {t(lang, 'autoUpdateToggle')}
                      </span>
                      <input
                        type="checkbox"
                        checked={config.autoCheckUpdates}
                        onChange={(e) =>
                          void onUpdateConfig({ ...config, autoCheckUpdates: e.target.checked })
                        }
                        className="w-4 h-4 accent-primary"
                      />
                    </label>
                  </Tooltip>

                  <Tooltip
                    className="block"
                    text={
                      lang === 'ru'
                        ? 'Перед каждым сохранением settings.xml / settings.ini или заменой сохранений автоматически создавать резервную копию'
                        : 'Automatically create .bak and pre-restore save backups before modifying files'
                    }
                  >
                    <label className="p-3.5 rounded-lg bg-surface-container-low border border-outline-variant flex items-center justify-between gap-3">
                      <span className="text-sm font-medium text-on-surface">
                        {t(lang, 'autoBackupToggle')}
                      </span>
                      <input
                        type="checkbox"
                        checked={config.autoBackup}
                        onChange={(e) =>
                          void onUpdateConfig({ ...config, autoBackup: e.target.checked })
                        }
                        className="w-4 h-4 accent-primary"
                      />
                    </label>
                  </Tooltip>
                </div>
              </div>
            )}
          </div>

          {/* Footer Navigation */}
          <div className="px-6 py-4 bg-surface-container-low border-t border-outline-variant flex items-center justify-between">
            <button
              type="button"
              disabled={step === 1}
              onClick={() => setStep((s) => (s === 3 ? 2 : 1))}
              className="px-4 py-2 rounded-lg border border-outline-variant bg-surface-container-lowest text-sm font-semibold text-on-surface-variant hover:text-on-surface disabled:opacity-40"
            >
              {t(lang, 'back')}
            </button>

            {step < 3 ? (
              <button
                type="button"
                onClick={() => setStep((s) => (s === 1 ? 2 : 3))}
                className="inline-flex items-center gap-1.5 px-5 py-2 rounded-lg bg-primary text-on-primary text-sm font-semibold hover:bg-primary-container"
              >
                <span>{t(lang, 'next')}</span>
                <Icon name="arrow_forward" size={18} />
              </button>
            ) : (
              <button
                type="button"
                onClick={handleFinish}
                className="inline-flex items-center gap-1.5 px-5 py-2 rounded-lg bg-primary text-on-primary text-sm font-semibold hover:bg-primary-container shadow-sm"
              >
                <Icon name="rocket_launch" size={18} />
                <span>{t(lang, 'finishSetup')}</span>
              </button>
            )}
          </div>
        </div>
      </div>
    </div>
  );
};
