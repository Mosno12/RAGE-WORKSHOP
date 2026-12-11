import React, { useCallback, useEffect, useMemo, useRef, useState } from 'react';
import type {
  CacheStatus,
  ConsoleModel,
  GithubCheckResponse,
  IntegrityReport,
  LauncherConfig,
  LaunchPresetInfo,
  PortDiskStatus,
  ProcessStatus,
  SkinId,
  SystemDiagnostics,
  TabId,
  TaskProgressEvent,
  ThemeMode,
  ToastItem,
  WorkshopHealthSummary,
} from './types';
import { api, newTaskId } from './lib/api';
import { adjustBudgetForConsole, applyPresetToOptions } from './lib/presets';
import { t } from './i18n/translations';
import { TitleBar } from './components/TitleBar';
import { ToastContainer } from './components/ToastContainer';
import {
  ForcedUpdateModal,
  formatFriendlyUpdateError,
} from './components/ForcedUpdateModal';
import { IntegrityModal } from './components/IntegrityModal';
import { OnboardingWizard } from './views/OnboardingWizard';
import { HeaderBar } from './views/HeaderBar';
import { ModsTab } from './views/ModsTab';
import { PortsTab } from './views/PortsTab';
import { ConfigsTab } from './views/ConfigsTab';
import { SavesTab } from './views/SavesTab';
import { GithubTab } from './views/GithubTab';

export { adjustBudgetForConsole, applyPresetToOptions };

export const App: React.FC = () => {
  const [config, setConfig] = useState<LauncherConfig | null>(null);
  const [portsDisk, setPortsDisk] = useState<PortDiskStatus[]>([]);
  const [cacheStatus, setCacheStatus] = useState<CacheStatus | null>(null);
  const [presets, setPresets] = useState<LaunchPresetInfo[]>([]);
  const [diagnostics, setDiagnostics] = useState<SystemDiagnostics | null>(null);
  const [diagLoading, setDiagLoading] = useState(false);
  const [processStatus, setProcessStatus] = useState<ProcessStatus>({
    running: false,
    pid: null,
    portId: null,
    presetId: null,
    logFile: null,
    startedAt: null,
    compileMode: false,
  });

  const [activeTab, setActiveTab] = useState<TabId>('mods');
  const [showWizard, setShowWizard] = useState(false);

  const [githubCheck, setGithubCheck] = useState<GithubCheckResponse | null>(null);
  const [ghLoading, setGhLoading] = useState(false);
  const [forcingUpdate, setForcingUpdate] = useState(false);
  const [forcedUpdateError, setForcedUpdateError] = useState<string | null>(null);
  const [forcedUpdateDismissed, setForcedUpdateDismissed] = useState(false);
  const [installingPortId, setInstallingPortId] = useState<string | null>(null);

  const [integrityReport, setIntegrityReport] = useState<IntegrityReport | null>(null);
  const [checkingIntegrity, setCheckingIntegrity] = useState(false);

  const [globalTask, setGlobalTask] = useState<TaskProgressEvent | null>(null);
  const [compileProgress, setCompileProgress] = useState<TaskProgressEvent | null>(null);
  const [downloadProgress, setDownloadProgress] = useState<TaskProgressEvent | null>(null);
  const [scanProgress, setScanProgress] = useState<TaskProgressEvent | null>(null);
  const [modProgress, setModProgress] = useState<TaskProgressEvent | null>(null);
  const [viseProgress, setViseProgress] = useState<TaskProgressEvent | null>(null);
  const [ruDubProgress, setRuDubProgress] = useState<TaskProgressEvent | null>(null);
  const [optiscalerProgress, setOptiscalerProgress] = useState<TaskProgressEvent | null>(null);
  const [saveProgress, setSaveProgress] = useState<TaskProgressEvent | null>(null);
  const [workshopHealth, setWorkshopHealth] = useState<WorkshopHealthSummary | null>(null);

  const [liveLogs, setLiveLogs] = useState<string[]>([]);
  const [toasts, setToasts] = useState<ToastItem[]>([]);
  const startupCheckedRef = useRef(false);
  const ghReqSeqRef = useRef(0);
  const githubCheckRef = useRef<GithubCheckResponse | null>(null);
  const pendingSaveRef = useRef<Promise<void>>(Promise.resolve());
  const saveSeqRef = useRef(0);
  const configRef = useRef<LauncherConfig | null>(null);
  const flushLaunchDraftRef = useRef<(() => void) | null>(null);
  const lastCompileDoneRef = useRef<{ at: number; message: string } | null>(null);

  const updateGithubCheck = useCallback(
    (
      next:
        | GithubCheckResponse
        | null
        | ((prev: GithubCheckResponse | null) => GithubCheckResponse | null)
    ) => {
      setGithubCheck((prev) => {
        const resolved = typeof next === 'function' ? next(prev) : next;
        githubCheckRef.current = resolved;
        return resolved;
      });
    },
    []
  );

  const registerFlushLaunchDraft = useCallback((fn: (() => void) | null) => {
    flushLaunchDraftRef.current = fn;
  }, []);

  const notify = useCallback((kind: ToastItem['kind'], message: string) => {
    const id = `${Date.now()}-${Math.random().toString(36).slice(2, 7)}`;
    setToasts((prev) => [...prev.slice(-4), { id, kind, message }]);
    window.setTimeout(() => {
      setToasts((prev) => prev.filter((item) => item.id !== id));
    }, 3200);
  }, []);

  const dismissToast = useCallback((id: string) => {
    setToasts((prev) => prev.filter((item) => item.id !== id));
  }, []);

  useEffect(() => {
    if (!config) return;
    const root = document.documentElement;
    root.classList.toggle('dark', config.theme === 'dark');
    root.classList.toggle('skin-oceanic-teal', config.skin === 'oceanic-teal');
    root.lang = config.language;
  }, [config]);

  const refreshWorkshopHealth = useCallback(async (ghOverride?: GithubCheckResponse | null) => {
    try {
      const gh = ghOverride !== undefined ? ghOverride : githubCheckRef.current;
      const isLauncherRepo =
        Boolean(gh?.repo) && gh!.repo.toLowerCase().includes('mosno12/rage-workshop');
      const summary = await api.getWorkshopHealth(
        gh && gh.reachable
          ? {
              launcherUpToDate: isLauncherRepo ? !gh.launcherUpdateAvailable : null,
              latestLauncherTag: isLauncherRepo ? (gh.latestRelease?.tagName ?? null) : null,
              portUpToDate: !gh.hasUpdate,
              latestPortTag: gh.latestRelease?.tagName ?? null,
            }
          : undefined
      );
      setWorkshopHealth(summary);
    } catch {
      // non-fatal
    }
  }, []);

  const refreshDiskTimerRef = useRef<number | null>(null);

  const refreshDiskStatusNow = useCallback(async () => {
    try {
      const [disk, cache, pr] = await Promise.all([
        api.getPortsDiskStatus(),
        api.getCacheStatus(),
        api.getPresets(),
      ]);
      setPortsDisk(disk);
      setCacheStatus(cache);
      setPresets(pr);
      void refreshWorkshopHealth();
    } catch {
      // non-fatal
    }
  }, [refreshWorkshopHealth]);

  const refreshDiskStatus = useCallback(() => {
    if (refreshDiskTimerRef.current !== null) {
      window.clearTimeout(refreshDiskTimerRef.current);
    }
    refreshDiskTimerRef.current = window.setTimeout(() => {
      refreshDiskTimerRef.current = null;
      void refreshDiskStatusNow();
    }, 300);
  }, [refreshDiskStatusNow]);

  const loadDiagnostics = useCallback(async () => {
    setDiagLoading(true);
    try {
      const d = await api.runDiagnostics();
      setDiagnostics(d);
    } catch (err) {
      notify('error', String(err));
    } finally {
      setDiagLoading(false);
    }
  }, [notify]);

  const checkGithub = useCallback(
    async (
      repoOverride?: string,
      channelOverride?: string,
      options?: { silent?: boolean }
    ) => {
      const seq = ++ghReqSeqRef.current;
      setGhLoading(true);
      try {
        const res = await api.checkGithubUpdates(repoOverride, channelOverride);
        if (seq !== ghReqSeqRef.current) return;
        updateGithubCheck(res);
        if (options?.silent) {
          setForcedUpdateDismissed(true);
        } else {
          setForcedUpdateDismissed(false);
        }
        void refreshWorkshopHealth(res);
      } catch (err) {
        if (seq === ghReqSeqRef.current && !options?.silent) {
          notify('error', String(err));
        }
      } finally {
        if (seq === ghReqSeqRef.current) {
          setGhLoading(false);
        }
      }
    },
    [notify, refreshWorkshopHealth, updateGithubCheck]
  );

  useEffect(() => {
    let active = true;
    void (async () => {
      try {
        const [cfg, pr, proc, disk, cache] = await Promise.all([
          api.getConfig(),
          api.getPresets(),
          api.getProcessStatus(),
          api.getPortsDiskStatus(),
          api.getCacheStatus(),
        ]);
        if (!active) return;
        configRef.current = cfg;
        setConfig(cfg);
        setPresets(pr);
        setProcessStatus(proc);
        setPortsDisk(disk);
        setCacheStatus(cache);
        setShowWizard(!cfg.onboardingCompleted);

        void loadDiagnostics();
        if (!startupCheckedRef.current) {
          startupCheckedRef.current = true;
          // Always populate top-bar release switcher on startup; suppress ForcedUpdateModal when autoCheckUpdates is off
          void checkGithub(undefined, undefined, { silent: !cfg.autoCheckUpdates });
        }
      } catch (err) {
        notify('error', String(err));
      }
    })();
    return () => {
      active = false;
    };
  }, [loadDiagnostics, checkGithub, notify]);

  useEffect(() => {
    const unlisteners: (() => void)[] = [];
    let cancelled = false;

    void (async () => {
      const u1 = await api.onTaskProgress((ev) => {
        if (ev.taskId === 'compile-all') {
          setCompileProgress(ev);
          if (ev.done) {
            lastCompileDoneRef.current = {
              at: Date.now(),
              message: ev.error || ev.message,
            };
            void refreshDiskStatus();
            if (ev.error) {
              notify('error', ev.error);
            } else if (ev.phase === 'done') {
              notify('success', ev.message);
            } else if (ev.phase === 'cancelled') {
              notify('info', ev.message);
            }
          }
          return;
        }
        setGlobalTask(ev.done ? null : ev);
        if (ev.taskId.startsWith('gh-') || ev.taskId.startsWith('port-')) setDownloadProgress(ev);
        if (ev.taskId.startsWith('scan-')) setScanProgress(ev);
        if (ev.taskId.startsWith('mod-')) setModProgress(ev);
        if (ev.taskId.startsWith('vise-')) setViseProgress(ev);
        if (ev.taskId.startsWith('rudub-')) setRuDubProgress(ev);
        if (ev.taskId.startsWith('opti-')) setOptiscalerProgress(ev);
        if (ev.taskId.startsWith('save-')) setSaveProgress(ev);
      });
      const u2 = await api.onGameLog((line) => {
        setLiveLogs((prev) => {
          const next = [...prev, line];
          return next.length > 800 ? next.slice(next.length - 800) : next;
        });
      });
      const u3 = await api.onGameExited(({ pid, code }) => {
        setProcessStatus((prev) => ({ ...prev, running: false, pid: null, compileMode: false }));
        notify('info', `GTA 6 (PID ${pid}) exited with code ${code}`);
        void refreshDiskStatus();
      });
      const u4 = await api.onCachePacked(({ ok, message }) => {
        const recentCompile = lastCompileDoneRef.current;
        const isDuplicateOfCompile =
          recentCompile !== null &&
          (Date.now() - recentCompile.at < 3000 || recentCompile.message === message);
        if (!isDuplicateOfCompile) {
          notify(ok ? 'success' : 'warning', message);
        }
        void refreshDiskStatus();
      });

      if (cancelled) {
        u1();
        u2();
        u3();
        u4();
      } else {
        unlisteners.push(u1, u2, u3, u4);
      }
    })();

    return () => {
      cancelled = true;
      for (const u of unlisteners) u();
    };
  }, [notify, refreshDiskStatus]);

  const persistConfig = useCallback(
    async (next: LauncherConfig) => {
      configRef.current = next;
      setConfig(next);
      const seq = ++saveSeqRef.current;
      const run = pendingSaveRef.current
        .catch(() => undefined)
        .then(async () => {
          try {
            const saved = await api.saveConfig(next);
            if (seq === saveSeqRef.current) {
              configRef.current = saved;
              setConfig(saved);
              if (saved.onboardingCompleted) {
                setShowWizard(false);
              }
              refreshDiskStatus();
            }
          } catch (err) {
            notify('error', String(err));
          }
        });
      pendingSaveRef.current = run;
      await run;
    },
    [notify, refreshDiskStatus]
  );

  const activePort = useMemo(
    () => config?.ports.find((p) => p.id === config.activePortId) ?? config?.ports[0],
    [config]
  );

  const activePortDisk = useMemo(
    () => portsDisk.find((d) => d.portId === activePort?.id),
    [portsDisk, activePort]
  );

  const primaryGpuVramMib = diagnostics?.primaryGpu?.vramMib ?? 0;

  const handleToggleTheme = () => {
    const current = configRef.current ?? config;
    if (!current) return;
    const nextTheme: ThemeMode = current.theme === 'dark' ? 'light' : 'dark';
    const nextSkin: SkinId =
      nextTheme === 'dark'
        ? 'vice-night'
        : current.skin === 'vice-night'
          ? 'vice-light'
          : current.skin;
    void persistConfig({ ...current, theme: nextTheme, skin: nextSkin });
  };

  const handleToggleLang = () => {
    const current = configRef.current ?? config;
    if (!current) return;
    void persistConfig({ ...current, language: current.language === 'ru' ? 'en' : 'ru' });
  };

  const handleChangeConsole = (consoleModel: ConsoleModel) => {
    if (!configRef.current && !config) return;
    flushLaunchDraftRef.current?.();
    const latest = configRef.current ?? config;
    if (!latest) return;
    const nextBudget = adjustBudgetForConsole(
      latest.launchOptions.streamBudgetMb,
      consoleModel,
      latest.launchOptions.frameGen,
      latest.launchOptions.resolution,
      primaryGpuVramMib
    );
    void persistConfig({
      ...latest,
      launchOptions: {
        ...latest.launchOptions,
        console: consoleModel,
        streamBudgetMb: nextBudget,
      },
    });
  };

  const handleSelectPreset = (presetId: string) => {
    const preset = presets.find((p) => p.id === presetId);
    if (!preset) return;
    flushLaunchDraftRef.current?.();
    const latest = configRef.current ?? config;
    if (!latest) return;
    const nextOptions = applyPresetToOptions(latest.launchOptions, preset, primaryGpuVramMib);
    void persistConfig({
      ...latest,
      launchOptions: nextOptions,
    });
    notify(
      'info',
      latest.language === 'ru'
        ? `Выбран пресет: ${preset.nameRu}`
        : `Selected preset: ${preset.nameEn}`
    );
    if (
      (nextOptions.autoApplyGraphicsProfile ?? false) &&
      preset.recommendedXmlProfile &&
      !preset.isCompileProfile
    ) {
      void api
        .applyUnifiedGraphicsProfile(preset.recommendedXmlProfile)
        .then(() => {
          notify(
            'success',
            latest.language === 'ru'
              ? `Профиль графики (XML + INI): ${preset.recommendedXmlProfile}`
              : `Graphics profile (XML + INI): ${preset.recommendedXmlProfile}`
          );
        })
        .catch(() => undefined);
    }
  };

  const handleToggleDevLog = useCallback(
    (forceValue?: boolean) => {
      flushLaunchDraftRef.current?.();
      const latest = configRef.current;
      if (!latest) return;
      const nextDevLog =
        typeof forceValue === 'boolean' ? forceValue : !latest.launchOptions.devLog;
      void persistConfig({
        ...latest,
        launchOptions: {
          ...latest.launchOptions,
          devLog: nextDevLog,
        },
      });
      notify(
        nextDevLog ? 'info' : 'success',
        latest.language === 'ru'
          ? nextDevLog
            ? 'Dev Log включён — логи и телеметрия будут записываться при запуске'
            : 'Dev Log выключен — 0 накладных расходов на логирование'
          : nextDevLog
            ? 'Dev Log enabled — logs and telemetry will be recorded on launch'
            : 'Dev Log disabled — zero logging overhead'
      );
    },
    [notify, persistConfig]
  );

  const handleCompileAllShaders = async () => {
    const current = configRef.current ?? config;
    if (!current) return;
    try {
      flushLaunchDraftRef.current?.();
      await pendingSaveRef.current;
      const latest = configRef.current ?? current;
      setLiveLogs([]);
      setCompileProgress({
        taskId: 'compile-all',
        phase: 'compiling',
        percent: 0,
        message:
          latest.language === 'ru'
            ? 'Запуск компиляции шейдеров (Пакет 1)...'
            : 'Starting shader compilation (Batch 1)...',
        speedMbS: null,
        done: false,
        error: null,
      });
      const status = await api.compileAllShaders();
      setProcessStatus(status);
      notify(
        'info',
        latest.language === 'ru'
          ? `Компиляция шейдеров запущена (PID ${status.pid})`
          : `Shader compilation started (PID ${status.pid})`
      );
    } catch (err) {
      setCompileProgress(null);
      notify('error', String(err));
    }
  };

  const handleCancelShaderCompile = async () => {
    const current = configRef.current ?? config;
    if (!current) return;
    try {
      const status = await api.cancelShaderCompile();
      setProcessStatus(status);
      notify(
        'info',
        current.language === 'ru' ? 'Компиляция шейдеров отменена' : 'Shader compilation cancelled'
      );
    } catch (err) {
      notify('error', String(err));
    }
  };

  const handleLaunch = async () => {
    const current = configRef.current ?? config;
    if (!current) return;
    try {
      flushLaunchDraftRef.current?.();
      await pendingSaveRef.current;
      const latest = configRef.current ?? current;
      const activePreset = presets.find((p) => p.id === latest.launchOptions.presetId);
      if (activePreset?.isCompileProfile) {
        await handleCompileAllShaders();
        return;
      }
      setLiveLogs([]);
      const status = await api.launchGame();
      setProcessStatus(status);
      notify(
        'success',
        latest.language === 'ru'
          ? `GTA 6 запущена (PID ${status.pid})`
          : `GTA 6 launched (PID ${status.pid})`
      );
    } catch (err) {
      notify('error', String(err));
    }
  };

  const handleStop = async () => {
    const current = configRef.current ?? config;
    if (!current) return;
    try {
      await api.stopGame();
      setProcessStatus((prev) => ({ ...prev, running: false, pid: null, compileMode: false }));
      notify('info', current.language === 'ru' ? 'Процесс остановлен' : 'Process stopped');
    } catch (err) {
      notify('error', String(err));
    }
  };

  const handleVerifyIntegrity = async () => {
    setCheckingIntegrity(true);
    try {
      const report = await api.checkIntegrity();
      setIntegrityReport(report);
    } catch (err) {
      notify('error', String(err));
    } finally {
      setCheckingIntegrity(false);
    }
  };

  const handleInstallOrUpdatePort = async (
    portId: string,
    targetTag?: string | null,
    stopRunning = false,
    options?: { silentModal?: boolean }
  ) => {
    const current = configRef.current ?? config;
    if (!current) return;
    setInstallingPortId(portId);
    if (!options?.silentModal) {
      setForcingUpdate(true);
    } else {
      setForcedUpdateDismissed(true);
    }
    setForcedUpdateError(null);
    setDownloadProgress(null);
    try {
      const updated = await api.installOrUpdatePort(
        portId,
        newTaskId('port'),
        targetTag,
        stopRunning
      );
      configRef.current = updated;
      setConfig(updated);
      const installedPort = updated.ports.find((p) => p.id === portId);
      const installedTagNorm = (installedPort?.installedVersion ?? '')
        .trim()
        .replace(/^[vV]+/, '')
        .toLowerCase();

      // Optimistically resolve ForcedUpdateModal immediately so UI never hangs on `v1.3.0 -> v1.3.0`
      // while re-verification finishes quietly in the background.
      if (portId === updated.activePortId) {
        updateGithubCheck((prev) => {
          if (!prev?.latestRelease) return prev;
          const latestNorm = prev.latestRelease.tagName
            .trim()
            .replace(/^[vV]+/, '')
            .toLowerCase();
          if (
            (installedTagNorm && installedTagNorm === latestNorm) ||
            Boolean(installedPort?.pinnedVersion)
          ) {
            return {
              ...prev,
              hasUpdate: Boolean(prev.launcherUpdateAvailable),
            };
          }
          return prev;
        });
      }

      setDownloadProgress(null);
      setInstallingPortId(null);
      setForcingUpdate(false);
      setForcedUpdateError(null);

      notify(
        'success',
        current.language === 'ru'
          ? `${installedPort?.name ?? 'Порт'} (${installedPort?.installedVersion ?? ''}) установлен и автоматически настроен!`
          : `${installedPort?.name ?? 'Port'} (${installedPort?.installedVersion ?? ''}) installed and auto-configured!`
      );

      void refreshDiskStatusNow();
      void checkGithub(undefined, undefined, {
        silent: Boolean(options?.silentModal) || !updated.autoCheckUpdates,
      });
    } catch (err) {
      const rawErr = String(err);
      if (!options?.silentModal) {
        setForcedUpdateError(rawErr);
      }
      setDownloadProgress(null);
      notify('error', formatFriendlyUpdateError(rawErr, current.language));
    } finally {
      setInstallingPortId(null);
      setForcingUpdate(false);
    }
  };

  const handleSwitchPortVersion = (tagName: string) => {
    const current = configRef.current ?? config;
    const port = current?.ports.find((p) => p.id === current.activePortId) ?? current?.ports[0];
    if (!port || !tagName) return;
    void handleInstallOrUpdatePort(port.id, tagName, false, { silentModal: true });
  };

  const handleChangePortChannel = async (
    portId: string,
    channel: 'main' | 'release-candidate'
  ) => {
    if (!config) return;
    const target = config.ports.find((p) => p.id === portId);
    if (!target || target.channel === channel) return;
    try {
      const updated = await api.upsertPort(
        { ...target, channel },
        portId === config.activePortId
      );
      configRef.current = updated;
      setConfig(updated);
      if (portId === updated.activePortId) {
        await checkGithub(target.githubRepo, channel, { silent: !updated.autoCheckUpdates });
      }
      notify(
        'info',
        config.language === 'ru'
          ? `${target.name}: канал обновлений → ${channel === 'release-candidate' ? 'RC (Release Candidate)' : 'Stable (main)'}`
          : `${target.name}: update channel → ${channel === 'release-candidate' ? 'RC (Release Candidate)' : 'Stable (main)'}`
      );
    } catch (err) {
      notify('error', String(err));
    }
  };

  const handleUninstallPort = async (portId: string) => {
    const current = configRef.current ?? config;
    if (!current) return;
    try {
      const updated = await api.uninstallPort(portId, true);
      configRef.current = updated;
      setConfig(updated);
      if (portId === current.activePortId) {
        setProcessStatus((prev) => ({ ...prev, running: false, pid: null, compileMode: false }));
      }
      void refreshDiskStatusNow();
      void checkGithub();
      const port = updated.ports.find((p) => p.id === portId);
      notify(
        'info',
        current.language === 'ru'
          ? `${port?.name ?? 'Порт'} полностью удалён (файлы, кэш и сохранения порта очищены)`
          : `${port?.name ?? 'Port'} completely removed (files, cache & saves deleted)`
      );
    } catch (err) {
      notify('error', formatFriendlyUpdateError(String(err), current.language));
    }
  };

  const handleInstallGithubAsset = async (
    tagName: string,
    assetUrl: string,
    assetName: string,
    sha256AssetUrl: string | null,
    stopRunning = false
  ) => {
    const current = configRef.current ?? config;
    if (!current || !activePort) return;
    setForcingUpdate(true);
    setForcedUpdateError(null);
    setDownloadProgress(null);
    try {
      if (assetName.toLowerCase().endsWith('.exe')) {
        await api.selfUpdateLauncher({
          assetUrl,
          assetName,
          sha256AssetUrl,
          taskId: newTaskId('gh'),
        });
        return;
      }
      const res = await api.installGithubRelease({
        portId: activePort.id,
        tagName,
        assetUrl,
        assetName,
        sha256AssetUrl,
        taskId: newTaskId('gh'),
        stopRunning,
      });
      const fresh = await api.getConfig();
      configRef.current = fresh;
      setConfig(fresh);
      setDownloadProgress(null);
      setForcingUpdate(false);
      const shaText =
        res.sha256Verified === true
          ? t(current.language, 'ghShaVerified')
          : t(current.language, 'ghShaComputed');
      notify(
        'success',
        `${tagName}: ${res.filesExtracted} files • ${shaText} (${res.sha256.slice(0, 12)}...)`
      );
      void refreshDiskStatusNow();
      void checkGithub(undefined, undefined, { silent: true });
    } catch (err) {
      const rawErr = String(err);
      setDownloadProgress(null);
      notify('error', formatFriendlyUpdateError(rawErr, current.language));
    } finally {
      setForcingUpdate(false);
    }
  };

  const handleForcedUpdateNow = async (stopRunning = false) => {
    const current = configRef.current ?? config;
    if (!githubCheck?.latestRelease || !activePort || !current) return;
    if (
      githubCheck.launcherUpdateAvailable &&
      githubCheck.launcherAssetUrl &&
      githubCheck.launcherAssetName
    ) {
      setForcingUpdate(true);
      setForcedUpdateError(null);
      setDownloadProgress(null);
      try {
        await api.selfUpdateLauncher({
          assetUrl: githubCheck.launcherAssetUrl,
          assetName: githubCheck.launcherAssetName,
          sha256AssetUrl: githubCheck.latestRelease.sha256AssetUrl,
          taskId: newTaskId('gh'),
        });
      } catch (err) {
        setForcedUpdateError(String(err));
        setDownloadProgress(null);
        notify('error', formatFriendlyUpdateError(String(err), current.language));
        setForcingUpdate(false);
      }
      return;
    }
    await handleInstallOrUpdatePort(activePort.id, null, stopRunning);
  };

  if (!config) {
    return (
      <div className="h-screen bg-surface text-on-surface flex items-center justify-center">
        <span className="font-mono text-sm text-on-surface-variant">Loading RAGE Workshop...</span>
      </div>
    );
  }

  return (
    <div className="h-screen flex flex-col bg-surface text-on-surface overflow-hidden border border-outline-variant/60">
      <TitleBar
        lang={config.language}
        theme={config.theme}
        activePort={activePort}
        githubCheck={githubCheck}
        installingPortId={installingPortId}
        showWizardButton={!showWizard}
        onSwitchPortVersion={handleSwitchPortVersion}
        onToggleLang={handleToggleLang}
        onToggleTheme={handleToggleTheme}
        onOpenWizard={() => setShowWizard(true)}
      />

      <div className="flex-1 overflow-y-auto">
        {showWizard ? (
          <OnboardingWizard
            config={config}
            diagnostics={diagnostics}
            diagLoading={diagLoading}
            scanProgress={scanProgress}
            installingPortId={installingPortId}
            portTaskProgress={downloadProgress}
            onRefreshDiag={() => void loadDiagnostics()}
            onUpdateConfig={persistConfig}
            onInstallPrimaryPort={() => handleInstallOrUpdatePort('my-port')}
            onNotify={notify}
          />
        ) : (
          <div className="max-w-[1280px] mx-auto px-5 py-5 flex flex-col gap-4">
            <HeaderBar
              config={config}
              activePort={activePort}
              activePortDisk={activePortDisk}
              cacheStatus={cacheStatus}
              presets={presets}
              processStatus={processStatus}
              githubCheck={githubCheck}
              ghLoading={ghLoading}
              installingPortId={installingPortId}
              workshopHealth={workshopHealth}
              globalTask={globalTask}
              downloadProgress={downloadProgress}
              compileProgress={compileProgress}
              activeTab={activeTab}
              checkingIntegrity={checkingIntegrity}
              onSelectTab={setActiveTab}
              onChangeConsole={handleChangeConsole}
              onSelectPreset={handleSelectPreset}
              onSwitchPortVersion={handleSwitchPortVersion}
              onLaunch={() => void handleLaunch()}
              onStop={() => void handleStop()}
              onCompileAllShaders={() => void handleCompileAllShaders()}
              onCancelShaderCompile={() => void handleCancelShaderCompile()}
              onDismissCompileProgress={() => setCompileProgress(null)}
              onToggleDevLog={() => handleToggleDevLog()}
              onInstallActivePort={() =>
                activePort ? void handleInstallOrUpdatePort(activePort.id) : undefined
              }
              onVerifyIntegrity={() => void handleVerifyIntegrity()}
            />

            <main key={config.activePortId}>
              {activeTab === 'mods' && (
                <ModsTab
                  lang={config.language}
                  config={config}
                  installProgress={modProgress}
                  viseProgress={viseProgress}
                  ruDubProgress={ruDubProgress}
                  optiscalerProgress={optiscalerProgress}
                  gameRunning={processStatus.running}
                  onUpdateConfig={persistConfig}
                  onRefreshHealth={() => void refreshWorkshopHealth()}
                  onNotify={notify}
                />
              )}

              {activeTab === 'ports' && (
                <PortsTab
                  config={config}
                  portsDisk={portsDisk}
                  installingPortId={installingPortId}
                  portTaskProgress={downloadProgress}
                  onConfigReplaced={(next) => {
                    configRef.current = next;
                    setConfig(next);
                    void refreshDiskStatus();
                    void checkGithub(undefined, undefined, { silent: !next.autoCheckUpdates });
                  }}
                  onInstallOrUpdatePort={handleInstallOrUpdatePort}
                  onChangePortChannel={handleChangePortChannel}
                  onUninstallPort={handleUninstallPort}
                  onNotify={notify}
                />
              )}

              {activeTab === 'configs' && (
                <ConfigsTab
                  config={config}
                  presets={presets}
                  diagnostics={diagnostics}
                  cacheStatus={cacheStatus}
                  processStatus={processStatus}
                  compileProgress={compileProgress}
                  liveLogs={liveLogs}
                  onClearLiveLogs={() => setLiveLogs([])}
                  onUpdateConfig={persistConfig}
                  onCompileAllShaders={() => void handleCompileAllShaders()}
                  onCancelShaderCompile={() => void handleCancelShaderCompile()}
                  onDismissCompileProgress={() => setCompileProgress(null)}
                  onToggleDevLog={(enabled) => handleToggleDevLog(enabled)}
                  registerFlushLaunchDraft={registerFlushLaunchDraft}
                  onNotify={notify}
                />
              )}

              {activeTab === 'saves' && (
                <SavesTab
                  lang={config.language}
                  saveProgress={saveProgress}
                  onNotify={notify}
                />
              )}

              {activeTab === 'github' && (
                <GithubTab
                  config={config}
                  githubCheck={githubCheck}
                  ghLoading={ghLoading}
                  installingPortId={installingPortId}
                  downloadProgress={downloadProgress}
                  onUpdateConfig={persistConfig}
                  onCheckGithub={() => checkGithub()}
                  onChangePortChannel={handleChangePortChannel}
                  onInstallPortTag={handleInstallOrUpdatePort}
                  onInstallAsset={handleInstallGithubAsset}
                />
              )}
            </main>
          </div>
        )}
      </div>

      {!forcedUpdateDismissed && (
        <ForcedUpdateModal
          lang={config.language}
          installedVersion={activePort?.installedVersion ?? 'local'}
          githubCheck={githubCheck}
          downloadProgress={downloadProgress}
          updating={forcingUpdate}
          errorMessage={forcedUpdateError}
          onUpdateNow={(stopRunning) => void handleForcedUpdateNow(stopRunning)}
          onSkipOffline={() => {
            setForcedUpdateDismissed(true);
            setForcedUpdateError(null);
            setDownloadProgress(null);
            // If user chooses "Later / Stay" on a port update (not launcher self-update),
            // pin their current port version so they aren't trapped in a repeat loop on restart.
            const gh = githubCheckRef.current;
            const cur = configRef.current;
            const port = cur?.ports.find((p) => p.id === cur.activePortId);
            if (
              gh &&
              !gh.launcherUpdateAvailable &&
              port &&
              port.installedVersion &&
              port.installedVersion !== 'local' &&
              port.installedVersion !== 'not-installed'
            ) {
              void api
                .upsertPort({ ...port, pinnedVersion: port.installedVersion }, true)
                .then((saved) => {
                  configRef.current = saved;
                  setConfig(saved);
                  updateGithubCheck((prev) => (prev ? { ...prev, hasUpdate: false } : prev));
                })
                .catch(() => undefined);
            }
          }}
        />
      )}

      <IntegrityModal
        lang={config.language}
        report={integrityReport}
        checking={checkingIntegrity}
        onRerun={() => void handleVerifyIntegrity()}
        onClose={() => setIntegrityReport(null)}
      />

      <ToastContainer toasts={toasts} onDismiss={dismissToast} />
    </div>
  );
};

export default App;
