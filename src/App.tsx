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
} from './types';
import { api, newTaskId } from './lib/api';
import { t } from './i18n/translations';
import { TitleBar } from './components/TitleBar';
import { ToastContainer } from './components/ToastContainer';
import { ForcedUpdateModal } from './components/ForcedUpdateModal';
import { IntegrityModal } from './components/IntegrityModal';
import { OnboardingWizard } from './views/OnboardingWizard';
import { HeaderBar } from './views/HeaderBar';
import { ModsTab } from './views/ModsTab';
import { PortsTab } from './views/PortsTab';
import { ConfigsTab } from './views/ConfigsTab';
import { SavesTab } from './views/SavesTab';
import { GithubTab } from './views/GithubTab';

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
  });

  const [activeTab, setActiveTab] = useState<TabId>('mods');
  const [showWizard, setShowWizard] = useState(false);

  const [githubCheck, setGithubCheck] = useState<GithubCheckResponse | null>(null);
  const [ghLoading, setGhLoading] = useState(false);
  const [forcingUpdate, setForcingUpdate] = useState(false);
  const [installingPortId, setInstallingPortId] = useState<string | null>(null);

  const [integrityReport, setIntegrityReport] = useState<IntegrityReport | null>(null);
  const [checkingIntegrity, setCheckingIntegrity] = useState(false);

  const [globalTask, setGlobalTask] = useState<TaskProgressEvent | null>(null);
  const [downloadProgress, setDownloadProgress] = useState<TaskProgressEvent | null>(null);
  const [scanProgress, setScanProgress] = useState<TaskProgressEvent | null>(null);
  const [modProgress, setModProgress] = useState<TaskProgressEvent | null>(null);
  const [viseProgress, setViseProgress] = useState<TaskProgressEvent | null>(null);
  const [saveProgress, setSaveProgress] = useState<TaskProgressEvent | null>(null);

  const [liveLogs, setLiveLogs] = useState<string[]>([]);
  const [toasts, setToasts] = useState<ToastItem[]>([]);
  const startupCheckedRef = useRef(false);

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

  const refreshDiskStatus = useCallback(async () => {
    try {
      const [disk, cache] = await Promise.all([api.getPortsDiskStatus(), api.getCacheStatus()]);
      setPortsDisk(disk);
      setCacheStatus(cache);
    } catch {
      // non-fatal
    }
  }, []);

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
    async (repoOverride?: string, channelOverride?: string) => {
      setGhLoading(true);
      try {
        const res = await api.checkGithubUpdates(repoOverride, channelOverride);
        setGithubCheck(res);
      } catch (err) {
        notify('error', String(err));
      } finally {
        setGhLoading(false);
      }
    },
    [notify]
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
        setConfig(cfg);
        setPresets(pr);
        setProcessStatus(proc);
        setPortsDisk(disk);
        setCacheStatus(cache);
        setShowWizard(!cfg.onboardingCompleted);

        void loadDiagnostics();
        if (cfg.autoCheckUpdates && !startupCheckedRef.current) {
          startupCheckedRef.current = true;
          void checkGithub();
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
        setGlobalTask(ev.done ? null : ev);
        if (ev.taskId.startsWith('gh-') || ev.taskId.startsWith('port-')) setDownloadProgress(ev);
        if (ev.taskId.startsWith('scan-')) setScanProgress(ev);
        if (ev.taskId.startsWith('mod-')) setModProgress(ev);
        if (ev.taskId.startsWith('vise-')) setViseProgress(ev);
        if (ev.taskId.startsWith('save-')) setSaveProgress(ev);
      });
      const u2 = await api.onGameLog((line) => {
        setLiveLogs((prev) => {
          const next = [...prev, line];
          return next.length > 800 ? next.slice(next.length - 800) : next;
        });
      });
      const u3 = await api.onGameExited(({ pid, code }) => {
        setProcessStatus((prev) => ({ ...prev, running: false, pid: null }));
        notify('info', `GTA 6 (PID ${pid}) exited with code ${code}`);
        void refreshDiskStatus();
      });
      const u4 = await api.onCachePacked(({ ok, message }) => {
        notify(ok ? 'success' : 'warning', message);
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
      setConfig(next);
      try {
        const saved = await api.saveConfig(next);
        setConfig(saved);
        if (saved.onboardingCompleted) {
          setShowWizard(false);
        }
        await refreshDiskStatus();
      } catch (err) {
        notify('error', String(err));
      }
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

  const handleToggleTheme = () => {
    if (!config) return;
    const nextTheme: ThemeMode = config.theme === 'dark' ? 'light' : 'dark';
    const nextSkin: SkinId =
      nextTheme === 'dark'
        ? 'vice-night'
        : config.skin === 'vice-night'
          ? 'vice-light'
          : config.skin;
    void persistConfig({ ...config, theme: nextTheme, skin: nextSkin });
  };

  const handleToggleLang = () => {
    if (!config) return;
    void persistConfig({ ...config, language: config.language === 'ru' ? 'en' : 'ru' });
  };

  const handleChangeConsole = (consoleModel: ConsoleModel) => {
    if (!config) return;
    void persistConfig({
      ...config,
      launchOptions: { ...config.launchOptions, console: consoleModel },
    });
  };

  const handleSelectPreset = (presetId: string) => {
    if (!config) return;
    const preset = presets.find((p) => p.id === presetId);
    if (!preset) return;
    void persistConfig({
      ...config,
      launchOptions: {
        ...preset.options,
        console: config.launchOptions.console,
        controls: config.launchOptions.controls,
      },
    });
    notify(
      'info',
      config.language === 'ru'
        ? `Выбран пресет: ${preset.nameRu}`
        : `Selected preset: ${preset.nameEn}`
    );
  };

  const handleLaunch = async () => {
    if (!config) return;
    try {
      setLiveLogs([]);
      const status = await api.launchGame();
      setProcessStatus(status);
      notify(
        'success',
        config.language === 'ru'
          ? `GTA 6 запущена (PID ${status.pid})`
          : `GTA 6 launched (PID ${status.pid})`
      );
    } catch (err) {
      notify('error', String(err));
    }
  };

  const handleStop = async () => {
    if (!config) return;
    try {
      await api.stopGame();
      setProcessStatus((prev) => ({ ...prev, running: false, pid: null }));
      notify('info', config.language === 'ru' ? 'Процесс остановлен' : 'Process stopped');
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

  const handleInstallOrUpdatePort = async (portId: string, targetTag?: string | null) => {
    if (!config) return;
    setInstallingPortId(portId);
    setForcingUpdate(true);
    try {
      const updated = await api.installOrUpdatePort(portId, newTaskId('port'), targetTag);
      setConfig(updated);
      await refreshDiskStatus();
      await checkGithub();
      const port = updated.ports.find((p) => p.id === portId);
      notify(
        'success',
        config.language === 'ru'
          ? `${port?.name ?? 'Порт'} (${port?.installedVersion ?? ''}) установлен и автоматически настроен!`
          : `${port?.name ?? 'Port'} (${port?.installedVersion ?? ''}) installed and auto-configured!`
      );
    } catch (err) {
      notify('error', String(err));
    } finally {
      setInstallingPortId(null);
      setForcingUpdate(false);
    }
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
      setConfig(updated);
      if (portId === updated.activePortId) {
        await checkGithub(target.githubRepo, channel);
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
    if (!config) return;
    try {
      const updated = await api.uninstallPort(portId);
      setConfig(updated);
      await refreshDiskStatus();
      await checkGithub();
      const port = updated.ports.find((p) => p.id === portId);
      notify(
        'info',
        config.language === 'ru'
          ? `${port?.name ?? 'Порт'} полностью удалён (файлы, кэш и сохранения порта очищены)`
          : `${port?.name ?? 'Port'} completely removed (files, cache & saves deleted)`
      );
    } catch (err) {
      notify('error', String(err));
    }
  };

  const handleInstallGithubAsset = async (
    tagName: string,
    assetUrl: string,
    assetName: string,
    sha256AssetUrl: string | null
  ) => {
    if (!config || !activePort) return;
    setForcingUpdate(true);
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
      });
      const fresh = await api.getConfig();
      setConfig(fresh);
      await refreshDiskStatus();
      const shaText =
        res.sha256Verified === true
          ? t(config.language, 'ghShaVerified')
          : t(config.language, 'ghShaComputed');
      notify(
        'success',
        `${tagName}: ${res.filesExtracted} files • ${shaText} (${res.sha256.slice(0, 12)}...)`
      );
      await checkGithub();
    } catch (err) {
      notify('error', String(err));
    } finally {
      setForcingUpdate(false);
    }
  };

  const handleForcedUpdateNow = async () => {
    if (!githubCheck?.latestRelease || !activePort) return;
    if (
      githubCheck.launcherUpdateAvailable &&
      githubCheck.launcherAssetUrl &&
      githubCheck.launcherAssetName
    ) {
      setForcingUpdate(true);
      try {
        await api.selfUpdateLauncher({
          assetUrl: githubCheck.launcherAssetUrl,
          assetName: githubCheck.launcherAssetName,
          sha256AssetUrl: githubCheck.latestRelease.sha256AssetUrl,
          taskId: newTaskId('gh'),
        });
      } catch (err) {
        notify('error', String(err));
        setForcingUpdate(false);
      }
      return;
    }
    await handleInstallOrUpdatePort(activePort.id);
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
        showWizardButton={!showWizard}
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
              globalTask={globalTask}
              activeTab={activeTab}
              checkingIntegrity={checkingIntegrity}
              onSelectTab={setActiveTab}
              onChangeConsole={handleChangeConsole}
              onSelectPreset={handleSelectPreset}
              onLaunch={() => void handleLaunch()}
              onStop={() => void handleStop()}
              onInstallActivePort={() =>
                activePort ? void handleInstallOrUpdatePort(activePort.id) : undefined
              }
              onVerifyIntegrity={() => void handleVerifyIntegrity()}
            />

            <main key={config.activePortId}>
              {activeTab === 'mods' && (
                <ModsTab
                  lang={config.language}
                  installProgress={modProgress}
                  viseProgress={viseProgress}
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
                    setConfig(next);
                    void refreshDiskStatus();
                    void checkGithub();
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
                  liveLogs={liveLogs}
                  onClearLiveLogs={() => setLiveLogs([])}
                  onUpdateConfig={persistConfig}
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

      <ForcedUpdateModal
        lang={config.language}
        installedVersion={activePort?.installedVersion ?? 'local'}
        githubCheck={githubCheck}
        downloadProgress={downloadProgress}
        updating={forcingUpdate}
        onUpdateNow={() => void handleForcedUpdateNow()}
      />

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
