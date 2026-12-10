import React, { useCallback, useEffect, useMemo, useRef, useState } from 'react';
import type {
  Language,
  LauncherConfig,
  ModEntry,
  RuDubStatus,
  RuDubTargetFileStatus,
  TaskProgressEvent,
  UpscalerStackStatus,
  ViseStatus,
} from '../types';
import { api, formatBytes, formatDate, newTaskId } from '../lib/api';
import {
  DEFAULT_OPTISCALER_VK,
  formatVkKeyName,
  keyboardEventToVkHex,
  normalizeVkHex,
  OPTISCALER_VK_OPTIONS,
} from '../lib/vkKeys';
import { t } from '../i18n/translations';
import { Icon } from '../components/Icon';
import { ProgressBar } from '../components/ProgressBar';
import { Tooltip } from '../components/Tooltip';

interface ModsTabProps {
  lang: Language;
  config: LauncherConfig;
  installProgress: TaskProgressEvent | null;
  viseProgress: TaskProgressEvent | null;
  ruDubProgress: TaskProgressEvent | null;
  optiscalerProgress: TaskProgressEvent | null;
  gameRunning: boolean;
  onUpdateConfig: (next: LauncherConfig) => Promise<void>;
  onRefreshHealth?: () => void;
  onNotify: (kind: 'info' | 'success' | 'warning' | 'error', msg: string) => void;
}

type FilterMode = 'all' | 'active' | 'disabled';

function formatGbOrBytes(bytes: number, lang: Language): string {
  if (!Number.isFinite(bytes) || bytes <= 0) {
    return lang === 'ru' ? '0 Б' : '0 B';
  }
  const gb = bytes / (1024 * 1024 * 1024);
  if (gb >= 0.1) {
    return `${gb.toFixed(2)} ${lang === 'ru' ? 'ГБ' : 'GB'}`;
  }
  return formatBytes(bytes);
}

function getRuDubPhaseLabel(phase: string, lang: Language): string {
  const p = phase.toLowerCase();
  if (p.includes('backup')) {
    return lang === 'ru' ? 'Резервное копирование' : 'Backing up';
  }
  if (p.includes('download')) {
    return lang === 'ru' ? 'Скачивание russiamod.zip' : 'Downloading russiamod.zip';
  }
  if (p.includes('extract') || p.includes('unpack')) {
    return lang === 'ru' ? 'Распаковка архива' : 'Extracting archive';
  }
  if (p.includes('patch')) {
    return lang === 'ru' ? 'Патчинг RPF' : 'Patching RPF';
  }
  if (p.includes('restore') || p.includes('uninstall')) {
    return lang === 'ru' ? 'Восстановление бэкапа' : 'Restoring backup';
  }
  if (p === 'done' || p === 'completed') {
    return lang === 'ru' ? 'Готово' : 'Done';
  }
  if (p === 'cancelled' || p === 'canceled') {
    return lang === 'ru' ? 'Отменено' : 'Cancelled';
  }
  if (p === 'error' || p === 'failed') {
    return lang === 'ru' ? 'Ошибка' : 'Error';
  }
  return phase;
}

export const ModsTab: React.FC<ModsTabProps> = ({
  lang,
  config,
  installProgress,
  viseProgress,
  ruDubProgress,
  optiscalerProgress,
  gameRunning,
  onUpdateConfig,
  onRefreshHealth,
  onNotify,
}) => {
  const [mods, setMods] = useState<ModEntry[]>([]);
  const [modsDir, setModsDir] = useState<string>('');
  const [loading, setLoading] = useState(true);
  const [installing, setInstalling] = useState(false);
  const [filter, setFilter] = useState<FilterMode>('all');
  const [selectedId, setSelectedId] = useState<string | null>(null);
  const [confirmDeletePath, setConfirmDeletePath] = useState<string | null>(null);
  const [busyPath, setBusyPath] = useState<string | null>(null);

  // VISE (VI Script Extender) state
  const [viseStatus, setViseStatus] = useState<ViseStatus | null>(null);
  const [viseBusy, setViseBusy] = useState(false);
  const [confirmUninstallVise, setConfirmUninstallVise] = useState(false);

  // Russian Voiceover (MGV Dub) state
  const [ruDubStatus, setRuDubStatus] = useState<RuDubStatus | null>(null);
  const [ruDubBusy, setRuDubBusy] = useState(false);
  const [ruDubAutoBackup, setRuDubAutoBackup] = useState(true);
  const [ruDubCleanupTemp, setRuDubCleanupTemp] = useState(true);
  const [confirmUninstallRuDub, setConfirmUninstallRuDub] = useState(false);
  const [confirmDeleteRuDubBackup, setConfirmDeleteRuDubBackup] = useState(false);
  const ruDubAutoBackupTouchedRef = useRef(false);

  // OptiScaler + Streamline + XeFG state
  const [upscalerStack, setUpscalerStack] = useState<UpscalerStackStatus | null>(null);
  const [optiBusy, setOptiBusy] = useState(false);
  const [optiMode, setOptiMode] = useState<string>('dlss_xefg_2x');
  const [optiShortcutKey, setOptiShortcutKey] = useState<string>(
    normalizeVkHex(config.launchOptions.optiscalerShortcutKey ?? DEFAULT_OPTISCALER_VK)
  );
  const [optiManualPolling, setOptiManualPolling] = useState<boolean>(
    config.launchOptions.optiscalerManualInputPolling ?? true
  );
  const [capturingOptiKey, setCapturingOptiKey] = useState(false);
  const [confirmUninstallOpti, setConfirmUninstallOpti] = useState(false);
  const [optiCheckingUpdate, setOptiCheckingUpdate] = useState(false);
  const [showRuDubServerModal, setShowRuDubServerModal] = useState(false);

  const applyRuDubStatus = useCallback((status: RuDubStatus) => {
    setRuDubStatus(status);
    if (!ruDubAutoBackupTouchedRef.current) {
      setRuDubAutoBackup(!status.hasBackup);
    }
  }, []);

  const refreshRuDubStatus = useCallback(async () => {
    try {
      const status = await api.getRuDubStatus();
      applyRuDubStatus(status);
    } catch {
      // non-fatal during initial partial load
    }
  }, [applyRuDubStatus]);

  const applyUpscalerStatus = useCallback((st: UpscalerStackStatus) => {
    setUpscalerStack(st);
    if (st.shortcutKey) setOptiShortcutKey(normalizeVkHex(st.shortcutKey));
    if (typeof st.manualInputPolling === 'boolean') {
      setOptiManualPolling(st.manualInputPolling);
    }
    if (st.fgOutput === 'xefg') {
      if (st.xefgInterpolation === '2') setOptiMode('dlss_xefg_3x');
      else if (st.xefgInterpolation === '3') setOptiMode('dlss_xefg_4x');
      else setOptiMode('dlss_xefg_2x');
    } else if (st.fgOutput === 'fsrfg') {
      setOptiMode('dlss_fsrfg');
    } else if (st.fgInput === 'nukems') {
      setOptiMode('dlss_nukems');
    } else if (st.optiscalerInstalled && st.fgOutput === 'nofg') {
      setOptiMode('dlss_sl_mfg_3x');
    }
  }, []);

  const loadAll = useCallback(async () => {
    setLoading(true);
    try {
      const [list, dir, vise, ruDub, upStack] = await Promise.all([
        api.listMods(),
        api.getModsDir(),
        api.getViseStatus(),
        api.getRuDubStatus().catch(() => null),
        api.getUpscalerStackStatus().catch(() => null),
      ]);
      setMods(list);
      setModsDir(dir);
      setViseStatus(vise);
      if (ruDub) {
        applyRuDubStatus(ruDub);
      }
      if (upStack) {
        applyUpscalerStatus(upStack);
        // Non-blocking background update check so mods UI loads instantaneously
        void api
          .checkOptiScalerUpdate()
          .then((checked) => applyUpscalerStatus(checked))
          .catch(() => undefined);
      }
      onRefreshHealth?.();
      setSelectedId((prev) => {
        if (prev && list.some((m) => m.id === prev)) return prev;
        return list[0]?.id ?? null;
      });
    } catch (err) {
      onNotify('error', String(err));
    } finally {
      setLoading(false);
    }
  }, [applyRuDubStatus, applyUpscalerStatus, onNotify, onRefreshHealth]);

  useEffect(() => {
    void loadAll();
  }, [loadAll]);

  useEffect(() => {
    void refreshRuDubStatus();
  }, [config.gameDir, config.ruDubBackupDir, refreshRuDubStatus]);

  useEffect(() => {
    if (ruDubProgress?.done) {
      void refreshRuDubStatus();
    }
  }, [ruDubProgress?.done, refreshRuDubStatus]);

  const counts = useMemo(() => {
    const active = mods.filter((m) => m.enabled).length;
    return { all: mods.length, active, disabled: mods.length - active };
  }, [mods]);

  const filtered = useMemo(() => {
    if (filter === 'active') return mods.filter((m) => m.enabled);
    if (filter === 'disabled') return mods.filter((m) => !m.enabled);
    return mods;
  }, [mods, filter]);

  const selectedMod = useMemo(
    () => mods.find((m) => m.id === selectedId) ?? filtered[0] ?? null,
    [mods, selectedId, filtered]
  );

  // Detect folders containing an enabled `ViceHook.dll` so `.asi` mods beside it
  // show a clear "via ViceHook" badge (`#2741`: rage-workshop-port leaves them to ViceHook).
  const viceHookFolders = useMemo(() => {
    const folders = new Set<string>();
    for (const m of mods) {
      if (m.enabled && m.fileName.toLowerCase() === 'vicehook.dll') {
        folders.add(m.folder.toLowerCase());
      }
    }
    return folders;
  }, [mods]);

  const isLoadedViaViceHook = useCallback(
    (mod: ModEntry) =>
      mod.enabled &&
      mod.extension.toLowerCase() === 'asi' &&
      viceHookFolders.has(mod.folder.toLowerCase()),
    [viceHookFolders]
  );

  const handleInstallVise = async () => {
    setViseBusy(true);
    try {
      const updated = await api.installVise(newTaskId('vise'));
      setViseStatus(updated);
      onNotify(
        'success',
        lang === 'ru'
          ? `VISE ${updated.installedVersion ?? ''} установлен рядом с портом! Нажмите F4 / Insert в игре.`
          : `VISE ${updated.installedVersion ?? ''} installed next to port! Press F4 / Insert in-game.`
      );
    } catch (err) {
      onNotify('error', String(err));
    } finally {
      setViseBusy(false);
    }
  };

  const handleUninstallVise = async () => {
    setViseBusy(true);
    try {
      await api.uninstallVise();
      setConfirmUninstallVise(false);
      const updated = await api.getViseStatus();
      setViseStatus(updated);
      onNotify('info', lang === 'ru' ? 'VISE удалён из папки порта' : 'VISE removed from runner folder');
    } catch (err) {
      onNotify('error', String(err));
    } finally {
      setViseBusy(false);
    }
  };

  const handleBackupRuDub = async () => {
    setRuDubBusy(true);
    try {
      const updated = await api.backupRuDubGameFiles(newTaskId('rudub-backup'));
      applyRuDubStatus(updated);
      onNotify(
        'success',
        lang === 'ru'
          ? `Резервная копия создана (${formatGbOrBytes(updated.backupTotalBytes, lang)})`
          : `Backup created (${formatGbOrBytes(updated.backupTotalBytes, lang)})`
      );
    } catch (err) {
      onNotify('error', String(err));
      void refreshRuDubStatus();
    } finally {
      setRuDubBusy(false);
    }
  };

  const handleInstallRuDub = async (
    sourceMode: 'download' | 'download_server1' | 'download_server2' | 'local_zip' | 'local_dir'
  ) => {
    setShowRuDubServerModal(false);
    let localPath: string | null = null;
    if (sourceMode === 'local_zip') {
      localPath = await api.pickFile(
        lang === 'ru' ? 'Выберите архив russiamod.zip' : 'Select russiamod.zip archive',
        [{ name: 'ZIP archives (.zip)', extensions: ['zip'] }]
      );
      if (!localPath) return;
    } else if (sourceMode === 'local_dir') {
      localPath = await api.pickFolder(
        lang === 'ru'
          ? 'Выберите папку с распакованной озвучкой (DUB_PACK_for_friends)'
          : 'Select extracted voiceover folder (DUB_PACK_for_friends)'
      );
      if (!localPath) return;
    }

    setRuDubBusy(true);
    setConfirmUninstallRuDub(false);
    setConfirmDeleteRuDubBackup(false);
    try {
      const updated = await api.installRuDub({
        sourceMode,
        localPath,
        autoBackup: ruDubAutoBackup,
        cleanupTemp: ruDubCleanupTemp,
        taskId: newTaskId('rudub-install'),
      });
      applyRuDubStatus(updated);
      onNotify(
        'success',
        lang === 'ru'
          ? `Русская озвучка MGV Dub установлена (${updated.installedFiles.length} файлов)`
          : `MGV Dub Russian Voiceover installed (${updated.installedFiles.length} files)`
      );
    } catch (err) {
      onNotify('error', String(err));
      void refreshRuDubStatus();
    } finally {
      setRuDubBusy(false);
    }
  };

  const handleUninstallRuDub = async () => {
    if (!ruDubStatus?.hasBackup) return;
    setRuDubBusy(true);
    try {
      const updated = await api.uninstallRuDub(newTaskId('rudub-uninstall'));
      setConfirmUninstallRuDub(false);
      applyRuDubStatus(updated);
      onNotify(
        'success',
        lang === 'ru'
          ? 'Озвучка удалена — оригинальные файлы игры восстановлены из бэкапа'
          : 'Voiceover uninstalled — original game files restored from backup'
      );
    } catch (err) {
      onNotify('error', String(err));
      void refreshRuDubStatus();
    } finally {
      setRuDubBusy(false);
    }
  };

  const handleCancelRuDub = async () => {
    try {
      await api.cancelRuDub();
      onNotify(
        'info',
        lang === 'ru' ? 'Запрос отмены отправлен...' : 'Cancellation requested...'
      );
    } catch (err) {
      onNotify('error', String(err));
    }
  };

  const handlePickRuDubBackupDir = async () => {
    const dir = await api.pickFolder(t(lang, 'ruDubBackupFolder'));
    if (!dir) return;
    try {
      await onUpdateConfig({ ...config, ruDubBackupDir: dir });
      await refreshRuDubStatus();
    } catch (err) {
      onNotify('error', String(err));
    }
  };

  const handleResetRuDubBackupDir = async () => {
    try {
      await onUpdateConfig({ ...config, ruDubBackupDir: '' });
      await refreshRuDubStatus();
    } catch (err) {
      onNotify('error', String(err));
    }
  };

  const handleDeleteRuDubBackup = async () => {
    setRuDubBusy(true);
    try {
      const updated = await api.deleteRuDubBackup();
      setConfirmDeleteRuDubBackup(false);
      applyRuDubStatus(updated);
      onNotify(
        'info',
        lang === 'ru' ? 'Резервная копия озвучки удалена' : 'Voiceover backup deleted'
      );
    } catch (err) {
      onNotify('error', String(err));
      void refreshRuDubStatus();
    } finally {
      setRuDubBusy(false);
    }
  };

  const handleToggle = async (mod: ModEntry) => {
    setBusyPath(mod.fullPath);
    try {
      const updated = await api.toggleMod(mod.fullPath);
      setMods((prev) => prev.map((m) => (m.id === mod.id ? updated : m)));
      setSelectedId(updated.id);
      onNotify(
        'success',
        lang === 'ru'
          ? `${updated.displayName}: ${updated.enabled ? 'включён' : 'выключен'}`
          : `${updated.displayName}: ${updated.enabled ? 'enabled' : 'disabled'}`
      );
    } catch (err) {
      onNotify('error', String(err));
    } finally {
      setBusyPath(null);
    }
  };

  const handleInstall = async () => {
    const picked = await api.pickFile(t(lang, 'installModBtn'), [
      { name: 'Mods (.asi, .dll, .zip)', extensions: ['asi', 'dll', 'zip'] },
    ]);
    if (!picked) return;
    setInstalling(true);
    try {
      const res = await api.installMod(picked, newTaskId('mod-install'));
      onNotify(
        'success',
        lang === 'ru'
          ? `Установлено файлов: ${res.installedFiles.length} (${res.installedFiles.join(', ')})`
          : `Installed ${res.installedFiles.length} file(s): ${res.installedFiles.join(', ')}`
      );
      await loadAll();
    } catch (err) {
      onNotify('error', String(err));
    } finally {
      setInstalling(false);
    }
  };

  const handleDelete = async (mod: ModEntry) => {
    setBusyPath(mod.fullPath);
    try {
      await api.deleteMod(mod.fullPath);
      setConfirmDeletePath(null);
      onNotify('info', lang === 'ru' ? `Удалён файл ${mod.fileName}` : `Deleted ${mod.fileName}`);
      await loadAll();
    } catch (err) {
      onNotify('error', String(err));
    } finally {
      setBusyPath(null);
    }
  };

  const handleCopySha = async (sha: string) => {
    try {
      await navigator.clipboard.writeText(sha);
      onNotify('info', lang === 'ru' ? 'SHA-256 скопирован' : 'SHA-256 copied');
    } catch {
      onNotify('warning', lang === 'ru' ? 'Не удалось скопировать' : 'Copy failed');
    }
  };

  const handleOpenFolder = async (folderPath?: string) => {
    const target = folderPath || modsDir;
    if (!target) return;
    try {
      await api.openFolder(target);
    } catch (err) {
      onNotify('error', String(err));
    }
  };

  const handleInstallOptiScaler = async (fromLocal: boolean) => {
    let localSource: string | null = null;
    if (fromLocal) {
      localSource = await api.pickFile(
        lang === 'ru'
          ? 'Выберите архив OptiScaler (.7z / .zip)'
          : 'Select OptiScaler archive (.7z / .zip)',
        [{ name: 'OptiScaler (.7z, .zip)', extensions: ['7z', 'zip'] }]
      );
      if (!localSource) return;
    }
    setOptiBusy(true);
    try {
      const updated = await api.installOptiScaler({
        localSource,
        mode: optiMode,
        shortcutKey: optiShortcutKey,
        taskId: newTaskId('opti'),
      });
      applyUpscalerStatus(updated);
      onRefreshHealth?.();
      onNotify(
        'success',
        lang === 'ru'
          ? `OptiScaler + Intel XeFG установлен (${updated.optiscalerVersion ?? 'dxgi.dll'})!`
          : `OptiScaler + Intel XeFG installed (${updated.optiscalerVersion ?? 'dxgi.dll'})!`
      );
    } catch (err) {
      onNotify('error', String(err));
    } finally {
      setOptiBusy(false);
    }
  };

  const handleImportStreamlineArchives = async (presetPaths?: string[]) => {
    let paths = presetPaths;
    if (!paths || paths.length === 0) {
      const picked = await api.pickFile(
        lang === 'ru'
          ? 'Выберите ZIP Streamline SDK / nvngx_dlss / nvngx_dlssg'
          : 'Select Streamline SDK / nvngx_dlss / nvngx_dlssg ZIP',
        [{ name: 'ZIP archives (.zip)', extensions: ['zip'] }]
      );
      if (!picked) return;
      paths = [picked];
    }
    setOptiBusy(true);
    try {
      const updated = await api.installStreamlineArchives(paths);
      applyUpscalerStatus(updated);
      onRefreshHealth?.();
      onNotify(
        'success',
        lang === 'ru'
          ? `DLL скопированы в streamline\\ (${updated.streamlineDllCount} шт.) и синхронизированы`
          : `Copied ${updated.streamlineDllCount} DLL(s) to streamline\\ and synced`
      );
    } catch (err) {
      onNotify('error', String(err));
    } finally {
      setOptiBusy(false);
    }
  };

  const handleOneClickDownloadsStack = async () => {
    const detected = upscalerStack?.detectedArchives ?? [];
    if (detected.length === 0) return;
    setOptiBusy(true);
    try {
      const optiArch = detected.find((a) => a.kind === 'optiscaler');
      const slPaths = detected.filter((a) => a.kind !== 'optiscaler').map((a) => a.path);
      let latest: UpscalerStackStatus | null = null;
      if (slPaths.length > 0) {
        latest = await api.installStreamlineArchives(slPaths);
      }
      latest = await api.installOptiScaler({
        localSource: optiArch ? optiArch.path : null,
        mode: optiMode,
        shortcutKey: optiShortcutKey,
        taskId: newTaskId('opti'),
      });
      if (latest) {
        applyUpscalerStatus(latest);
      }
      onRefreshHealth?.();
      onNotify(
        'success',
        lang === 'ru'
          ? 'Стек OptiScaler + Streamline + DLSS/DLSS-G + XeFG полностью установлен и настроен!'
          : 'OptiScaler + Streamline + DLSS/DLSS-G + XeFG stack installed and configured!'
      );
    } catch (err) {
      onNotify('error', String(err));
    } finally {
      setOptiBusy(false);
    }
  };

  useEffect(() => {
    if (config.launchOptions.optiscalerShortcutKey) {
      setOptiShortcutKey(normalizeVkHex(config.launchOptions.optiscalerShortcutKey));
    }
    if (typeof config.launchOptions.optiscalerManualInputPolling === 'boolean') {
      setOptiManualPolling(config.launchOptions.optiscalerManualInputPolling);
    }
  }, [
    config.launchOptions.optiscalerShortcutKey,
    config.launchOptions.optiscalerManualInputPolling,
  ]);

  const handleSetOptiShortcut = useCallback(
    async (nextKey: string, nextPolling: boolean) => {
      const norm = normalizeVkHex(nextKey);
      setOptiShortcutKey(norm);
      setOptiManualPolling(nextPolling);
      setOptiBusy(true);
      try {
        const updated = await api.setOptiScalerShortcut(norm, nextPolling);
        applyUpscalerStatus(updated);
        await onUpdateConfig({
          ...config,
          launchOptions: {
            ...config.launchOptions,
            optiscalerShortcutKey: norm,
            optiscalerManualInputPolling: nextPolling,
          },
        });
        onNotify(
          'success',
          lang === 'ru'
            ? `Клавиша меню OptiScaler: ${formatVkKeyName(norm, lang)} (ManualInputPolling: ${nextPolling ? 'ВКЛ' : 'ВЫКЛ'})`
            : `OptiScaler overlay key: ${formatVkKeyName(norm, lang)} (ManualInputPolling: ${nextPolling ? 'ON' : 'OFF'})`
        );
      } catch (err) {
        onNotify('error', String(err));
      } finally {
        setOptiBusy(false);
      }
    },
    [applyUpscalerStatus, config, lang, onNotify, onUpdateConfig]
  );

  useEffect(() => {
    if (!capturingOptiKey) return;
    const onKeyDown = (e: KeyboardEvent) => {
      e.preventDefault();
      e.stopPropagation();
      if (e.key === 'Escape') {
        setCapturingOptiKey(false);
        return;
      }
      const vk = keyboardEventToVkHex(e);
      if (vk) {
        setCapturingOptiKey(false);
        void handleSetOptiShortcut(vk, optiManualPolling);
      }
    };
    window.addEventListener('keydown', onKeyDown, true);
    return () => window.removeEventListener('keydown', onKeyDown, true);
  }, [capturingOptiKey, handleSetOptiShortcut, optiManualPolling]);

  const handleUninstallOptiScaler = async () => {
    setOptiBusy(true);
    try {
      const updated = await api.uninstallOptiScaler();
      setConfirmUninstallOpti(false);
      applyUpscalerStatus(updated);
      onRefreshHealth?.();
      onNotify(
        'info',
        lang === 'ru' ? 'OptiScaler удалён из bin/' : 'OptiScaler removed from bin/'
      );
    } catch (err) {
      onNotify('error', String(err));
    } finally {
      setOptiBusy(false);
    }
  };

  const handleCheckOptiUpdate = async () => {
    setOptiCheckingUpdate(true);
    try {
      const checked = await api.checkOptiScalerUpdate();
      applyUpscalerStatus(checked);
      onNotify(
        checked.optiscalerUpdateAvailable ? 'info' : 'success',
        checked.optiscalerUpdateAvailable
          ? lang === 'ru'
            ? `Доступно обновление OptiScaler: ${checked.optiscalerLatestVersion}`
            : `OptiScaler update available: ${checked.optiscalerLatestVersion}`
          : lang === 'ru'
            ? 'У вас установлена актуальная версия OptiScaler'
            : 'OptiScaler is up to date'
      );
    } catch (err) {
      onNotify('error', String(err));
    } finally {
      setOptiCheckingUpdate(false);
    }
  };

  const viseHasUpdate =
    viseStatus?.installed &&
    viseStatus.latestVersion &&
    viseStatus.installedVersion &&
    viseStatus.latestVersion !== viseStatus.installedVersion;

  const ruDubBusyEffective =
    ruDubBusy ||
    Boolean(ruDubStatus?.busy) ||
    Boolean(ruDubProgress && !ruDubProgress.done);

  const renderRuDubTargetTooltip = (target: RuDubTargetFileStatus): string => {
    const parts: string[] = [
      `${target.relPath || target.fileName} (${target.stageName})`,
    ];
    parts.push(
      target.existsInGame
        ? `${lang === 'ru' ? 'В игре' : 'In game'}: ${formatGbOrBytes(target.gameSizeBytes, lang)}`
        : lang === 'ru'
          ? 'Не найден в папке игры'
          : 'Missing in game folder'
    );
    parts.push(
      target.backedUp
        ? `${lang === 'ru' ? 'В бэкапе' : 'Backed up'}: ${formatGbOrBytes(target.backupSizeBytes, lang)}`
        : lang === 'ru'
          ? 'Нет в бэкапе'
          : 'Not backed up'
    );
    parts.push(
      target.patched
        ? lang === 'ru'
          ? 'Пропатчен (MGV Dub)'
          : 'Patched (MGV Dub)'
        : lang === 'ru'
          ? 'Оригинал'
          : 'Original'
    );
    return parts.join(' • ');
  };

  return (
    <div className="animate-panel-enter flex flex-col gap-3">
      {/* Compact Card: OptiScaler + Streamline + DLSS + Intel XeFG */}
      <div className="bg-surface-container-lowest border border-primary/40 rounded-xl p-3.5 flex flex-col gap-2.5 shadow-xs">
        <div className="flex flex-wrap items-center justify-between gap-2.5">
          <div className="flex items-center gap-2.5 min-w-0 flex-1">
            <span className="inline-flex items-center justify-center w-8 h-8 rounded-lg bg-primary text-on-primary shrink-0">
              <Icon name="auto_fix_high" size={18} filled />
            </span>
            <div className="min-w-0 flex-1">
              <div className="flex flex-wrap items-center gap-1.5">
                <h2 className="font-headline text-sm font-bold text-on-surface">
                  OptiScaler + Streamline + DLSS + XeFG
                </h2>
                {upscalerStack?.optiscalerInstalled ? (
                  <span className="px-2 py-0.5 rounded-full bg-success-container text-on-success-container font-mono text-[10px] font-semibold">
                    {upscalerStack.optiscalerVersion ? `v${upscalerStack.optiscalerVersion}` : '✓'}
                    {!upscalerStack.optiscalerUpdateAvailable &&
                      upscalerStack.optiscalerLatestVersion &&
                      (lang === 'ru' ? ' • Актуальна' : ' • Latest')}
                  </span>
                ) : (
                  <span className="px-2 py-0.5 rounded-full bg-surface-container border border-outline-variant text-on-surface-variant text-[10px] font-semibold">
                    {lang === 'ru' ? 'Не установлен' : 'Not installed'}
                  </span>
                )}
                {upscalerStack?.optiscalerInstalled && upscalerStack.optiscalerStandby && (
                  <Tooltip
                    text={
                      lang === 'ru'
                        ? 'Автоматически включается только при запуске с OptiScaler-пресетом (или выбором режима OptiScaler в Конфигах). На обычном DLSS/FSR/Stock не запускается.'
                        : 'Activates automatically ONLY when launching an OptiScaler preset (or explicit OptiScaler mode in Configs).'
                    }
                  >
                    <span className="px-2 py-0.5 rounded-full bg-surface-container border border-outline-variant text-on-surface-variant text-[10px] font-semibold">
                      {lang === 'ru' ? 'В ожидании (по пресету)' : 'Standby (per preset)'}
                    </span>
                  </Tooltip>
                )}
                {upscalerStack?.xefgReady && (
                  <Tooltip
                    text={
                      upscalerStack.xefgMaxMultiplier === 2
                        ? lang === 'ru'
                          ? 'Intel XeFG 1.3.x на NVIDIA GPU ограничен 2×. Для реальной 3× генерации на RTX 5060 / RTX 40 выберите пресет «OptiScaler: DLSS Q + Streamline MFG 3×».'
                          : 'Intel XeFG 1.3.x caps at 2× on NVIDIA GPUs. Use "OptiScaler: DLSS Q + Streamline MFG 3×" for true 3× on RTX 50 / RTX 40.'
                        : 'Intel XeFG Frame Generation'
                    }
                  >
                    <span className="px-2 py-0.5 rounded-full bg-secondary-container text-on-secondary-container font-mono text-[10px] font-semibold">
                      XeFG {upscalerStack.xefgVersion ?? '✓'}
                      {upscalerStack.xefgMaxMultiplier === 2 ? ' (2× max NVIDIA)' : ''}
                    </span>
                  </Tooltip>
                )}
                <span
                  className={`px-2 py-0.5 rounded-full font-mono text-[10px] font-semibold ${
                    upscalerStack?.streamlineReady
                      ? 'bg-success-container/75 text-on-success-container'
                      : 'bg-warning-container/80 text-on-warning-container'
                  }`}
                >
                  SL {upscalerStack?.streamlineDllCount ?? 0} DLL
                  {upscalerStack?.dlssVersion ? ` • DLSS ${upscalerStack.dlssVersion}` : ''}
                </span>
              </div>
              <p className="text-[11px] text-on-surface-variant mt-0.5 truncate">
                {lang === 'ru'
                  ? `Запускается только с пресетами OptiScaler (оверлей: ${formatVkKeyName(optiShortcutKey, lang)}). Для реальных 3× на RTX 50/40 используйте пресет OptiScaler MFG 3×.`
                  : `Loads only with OptiScaler presets (overlay: ${formatVkKeyName(optiShortcutKey, lang)}). Use OptiScaler MFG 3× preset for true 3× on RTX 50/40.`}
              </p>
            </div>
          </div>

          {upscalerStack?.binDir && (
            <button
              type="button"
              onClick={() => void handleOpenFolder(upscalerStack.binDir)}
              className="inline-flex items-center gap-1 px-2.5 py-1.5 rounded-lg border border-outline-variant bg-surface-container-low text-xs font-semibold text-on-surface hover:bg-surface-container shrink-0"
            >
              <Icon name="folder_open" size={15} />
              <span>bin/</span>
            </button>
          )}
        </div>

        {/* Detected Downloads Auto-Setup Bar (deduplicated) */}
        {upscalerStack && upscalerStack.detectedArchives.length > 0 && (
          <div className="px-3 py-2 rounded-lg bg-secondary-container/40 border border-secondary/35 flex flex-wrap items-center justify-between gap-2">
            <div className="flex flex-wrap items-center gap-1.5 text-[11px]">
              <Icon name="inventory_2" size={15} className="text-secondary shrink-0" />
              <span className="font-semibold text-on-surface">
                {lang === 'ru' ? 'Найдено в Загрузках:' : 'Downloads:'}
              </span>
              {upscalerStack.detectedArchives.map((arch) => (
                <span
                  key={arch.path}
                  className="px-1.5 py-0.5 rounded bg-surface-container-lowest border border-outline-variant font-mono text-[10px] text-on-surface"
                  title={arch.path}
                >
                  {arch.fileName}
                </span>
              ))}
            </div>
            <button
              type="button"
              disabled={optiBusy || gameRunning}
              onClick={() => void handleOneClickDownloadsStack()}
              className="inline-flex items-center gap-1 px-3 py-1 rounded-lg bg-secondary text-on-secondary text-xs font-semibold hover:opacity-90 disabled:opacity-50"
            >
              <Icon name="bolt" size={14} filled />
              <span>
                {lang === 'ru' ? 'Установить всё в 1 клик' : '1-Click Install'}
              </span>
            </button>
          </div>
        )}

        {/* Compact Actions Row */}
        <div className="flex flex-wrap items-center gap-2">
          <select
            aria-label="Overlay key"
            disabled={optiBusy}
            value={optiShortcutKey}
            onChange={(e) => {
              void handleSetOptiShortcut(e.target.value, optiManualPolling);
            }}
            className="px-2 py-1.5 rounded-lg border border-outline-variant bg-surface-container-low font-mono text-xs text-on-surface disabled:opacity-50"
          >
            {!OPTISCALER_VK_OPTIONS.some((o) => o.hex === optiShortcutKey) && (
              <option value={optiShortcutKey}>
                Menu: {formatVkKeyName(optiShortcutKey, lang)} ({optiShortcutKey})
              </option>
            )}
            {OPTISCALER_VK_OPTIONS.map((opt) => (
              <option key={opt.hex} value={opt.hex}>
                Menu: {lang === 'ru' ? opt.labelRu : opt.labelEn}
              </option>
            ))}
          </select>

          <Tooltip
            text={
              lang === 'ru'
                ? 'Нажмите кнопку, а затем любую клавишу на клавиатуре (Esc — отмена) для назначения клавиши оверлея OptiScaler'
                : 'Click then press any key on your keyboard (Esc cancels) to bind the OptiScaler overlay hotkey'
            }
          >
            <button
              type="button"
              disabled={optiBusy}
              onClick={() => setCapturingOptiKey((v) => !v)}
              className={`inline-flex items-center gap-1 px-2.5 py-1.5 rounded-lg border text-xs font-semibold transition-colors disabled:opacity-50 ${
                capturingOptiKey
                  ? 'bg-primary text-on-primary border-primary animate-pulse'
                  : 'border-outline-variant bg-surface-container-lowest text-on-surface hover:border-primary'
              }`}
            >
              <Icon name="keyboard" size={14} />
              <span>
                {capturingOptiKey
                  ? lang === 'ru'
                    ? 'Нажмите клавишу... (Esc)'
                    : 'Press key... (Esc)'
                  : lang === 'ru'
                    ? 'Нажать клавишу...'
                    : 'Capture key...'}
              </span>
            </button>
          </Tooltip>

          <Tooltip
            text={
              lang === 'ru'
                ? 'Включает [Hotfix] ManualInputPolling=true в OptiScaler.ini — надёжный опрос горячей клавиши поверх перехвата WndProc в larp (рекомендуется ВКЛ)'
                : 'Sets [Hotfix] ManualInputPolling=true in OptiScaler.ini for reliable hotkey capture under larp WndProc hook (recommended ON)'
            }
          >
            <label className="inline-flex items-center gap-1.5 px-2.5 py-1.5 rounded-lg border border-outline-variant bg-surface-container-low text-[11px] font-medium text-on-surface cursor-pointer">
              <input
                type="checkbox"
                disabled={optiBusy}
                checked={optiManualPolling}
                onChange={(e) => void handleSetOptiShortcut(optiShortcutKey, e.target.checked)}
                className="accent-primary w-3.5 h-3.5"
              />
              <span className="font-mono">ManualInputPolling</span>
            </label>
          </Tooltip>

          {(!upscalerStack?.optiscalerInstalled || upscalerStack.optiscalerUpdateAvailable) && (
            <button
              type="button"
              disabled={optiBusy || gameRunning}
              onClick={() => void handleInstallOptiScaler(false)}
              className="inline-flex items-center gap-1.5 px-3 py-1.5 rounded-lg bg-primary text-on-primary text-xs font-semibold hover:bg-primary-container disabled:opacity-50"
            >
              <Icon name={upscalerStack?.optiscalerUpdateAvailable ? 'upgrade' : 'download'} size={15} />
              <span>
                {upscalerStack?.optiscalerUpdateAvailable
                  ? lang === 'ru'
                    ? `Обновить OptiScaler (${upscalerStack.optiscalerLatestVersion})`
                    : `Update OptiScaler (${upscalerStack.optiscalerLatestVersion})`
                  : lang === 'ru'
                    ? 'Установить OptiScaler'
                    : 'Install OptiScaler'}
              </span>
            </button>
          )}

          {upscalerStack?.optiscalerInstalled && !upscalerStack.optiscalerUpdateAvailable && (
            <button
              type="button"
              disabled={optiCheckingUpdate || optiBusy}
              onClick={() => void handleCheckOptiUpdate()}
              className="inline-flex items-center gap-1 px-2.5 py-1.5 rounded-lg border border-outline-variant bg-surface-container-lowest text-xs font-semibold text-on-surface hover:bg-surface-container-low disabled:opacity-50"
            >
              <Icon name="refresh" size={14} />
              <span>
                {optiCheckingUpdate
                  ? '...'
                  : lang === 'ru'
                    ? 'Проверить обновление'
                    : 'Check update'}
              </span>
            </button>
          )}

          <button
            type="button"
            disabled={optiBusy || gameRunning}
            onClick={() => void handleInstallOptiScaler(true)}
            className="inline-flex items-center gap-1 px-2.5 py-1.5 rounded-lg border border-outline-variant bg-surface-container-lowest text-xs font-semibold text-on-surface hover:bg-surface-container-low disabled:opacity-50"
          >
            <Icon name="folder_zip" size={15} />
            <span>{lang === 'ru' ? 'Из .7z / .zip' : 'From .7z/.zip'}</span>
          </button>

          <button
            type="button"
            disabled={optiBusy || gameRunning}
            onClick={() => void handleImportStreamlineArchives()}
            className="inline-flex items-center gap-1 px-2.5 py-1.5 rounded-lg border border-outline-variant bg-surface-container-lowest text-xs font-semibold text-on-surface hover:bg-surface-container-low disabled:opacity-50"
          >
            <Icon name="extension" size={15} />
            <span>+ Streamline / DLSS</span>
          </button>

          {upscalerStack?.optiscalerInstalled && (
            <div className="ml-auto flex items-center gap-1.5">
              {confirmUninstallOpti ? (
                <>
                  <button
                    type="button"
                    disabled={optiBusy || gameRunning}
                    onClick={() => void handleUninstallOptiScaler()}
                    className="px-3 py-1.5 rounded-lg bg-error text-white text-xs font-semibold"
                  >
                    {t(lang, 'ruDubConfirm')}
                  </button>
                  <button
                    type="button"
                    onClick={() => setConfirmUninstallOpti(false)}
                    className="px-2 py-1.5 rounded-lg border border-outline-variant text-xs font-semibold text-on-surface-variant"
                  >
                    {t(lang, 'ruDubCancel')}
                  </button>
                </>
              ) : (
                <button
                  type="button"
                  disabled={optiBusy || gameRunning}
                  onClick={() => setConfirmUninstallOpti(true)}
                  className="inline-flex items-center gap-1 px-2.5 py-1.5 rounded-lg border border-error/40 text-error hover:bg-error-container/50 text-xs font-semibold disabled:opacity-50"
                >
                  <Icon name="delete" size={14} />
                  <span>{lang === 'ru' ? 'Удалить' : 'Uninstall'}</span>
                </button>
              )}
            </div>
          )}
        </div>

        {(optiBusy || (optiscalerProgress && !optiscalerProgress.done)) && optiscalerProgress && (
          <div className="pt-2 border-t border-outline-variant animate-slide-down">
            <ProgressBar
              percent={optiscalerProgress.percent}
              label={optiscalerProgress.message}
              speedMbS={optiscalerProgress.speedMbS}
              accent="primary"
            />
          </div>
        )}
      </div>

      {/* Compact Card: VISE (VI Script Extender — letilav0/VISE) */}
      <div className="bg-surface-container-lowest border border-secondary/40 rounded-xl p-3.5 flex flex-col gap-2.5 shadow-xs">
        <div className="flex flex-wrap items-center justify-between gap-3">
          <div className="flex items-center gap-2.5 min-w-0 flex-1">
            <span className="inline-flex items-center justify-center w-8 h-8 rounded-lg bg-secondary text-on-secondary shrink-0">
              <Icon name="deployed_code" size={18} filled />
            </span>
            <div className="min-w-0 flex-1">
              <div className="flex flex-wrap items-center gap-1.5">
                <h2 className="font-headline text-sm font-bold text-on-surface">
                  VISE — VI Script Extender
                </h2>
                {viseStatus?.installed && viseStatus.integrityOk === false ? (
                  <Tooltip
                    text={
                      viseStatus.missingFiles && viseStatus.missingFiles.length > 0
                        ? `${lang === 'ru' ? 'Отсутствуют файлы:' : 'Missing files:'} ${viseStatus.missingFiles.join(', ')}`
                        : ''
                    }
                  >
                    <span className="px-2 py-0.5 rounded-full bg-error-container text-on-error-container border border-error/40 font-mono text-[10px] font-semibold">
                      {lang === 'ru'
                        ? 'Повреждён / Неполная установка'
                        : 'Damaged / Incomplete'}
                    </span>
                  </Tooltip>
                ) : viseStatus?.installed ? (
                  <span className="px-2 py-0.5 rounded-full bg-success-container text-on-success-container font-mono text-[10px] font-semibold">
                    {lang === 'ru' ? 'Установлен' : 'Installed'}
                    {viseStatus.installedVersion ? ` • ${viseStatus.installedVersion}` : ''}
                  </span>
                ) : (
                  <span className="px-2 py-0.5 rounded-full bg-surface-container border border-outline-variant text-on-surface-variant text-[10px] font-semibold">
                    {lang === 'ru' ? 'Не установлен' : 'Not installed'}
                  </span>
                )}
                {viseStatus?.latestVersion && (
                  <span className="font-mono text-[10px] text-secondary">
                    GitHub: {viseStatus.latestVersion}
                  </span>
                )}
              </div>
              <p className="text-[11px] text-on-surface-variant mt-0.5 truncate">
                {viseStatus?.installed &&
                viseStatus.integrityOk === false &&
                viseStatus.missingFiles &&
                viseStatus.missingFiles.length > 0
                  ? lang === 'ru'
                    ? `Не хватает файлов: ${viseStatus.missingFiles.join(', ')} — нажмите «Починить VISE».`
                    : `Missing files: ${viseStatus.missingFiles.join(', ')} — click "Repair VISE".`
                  : lang === 'ru'
                    ? 'Загрузчик Luau / .asi и меню-трейнер (F4 / Insert). Конфликтные бинды отключаются автоматически.'
                    : 'Luau / .asi script extender and trainer menu (F4 / Insert). Conflicting binds auto-disabled.'}
              </p>
            </div>
          </div>

          <div className="flex flex-wrap items-center gap-1.5 shrink-0">
            <button
              type="button"
              disabled={viseBusy || !viseStatus?.runnerDir}
              onClick={() => void handleInstallVise()}
              className={`inline-flex items-center gap-1 px-3 py-1.5 rounded-lg text-xs font-semibold hover:opacity-90 disabled:opacity-50 ${
                viseStatus?.installed && viseStatus.integrityOk === false
                  ? 'bg-error text-white'
                  : 'bg-secondary text-on-secondary'
              }`}
            >
              <Icon
                name={
                  viseStatus?.installed && viseStatus.integrityOk === false
                    ? 'build'
                    : viseHasUpdate
                      ? 'upgrade'
                      : 'download'
                }
                size={15}
              />
              <span>
                {viseBusy
                  ? '...'
                  : viseStatus?.installed && viseStatus.integrityOk === false
                    ? lang === 'ru'
                      ? 'Починить VISE'
                      : 'Repair VISE'
                    : viseHasUpdate
                      ? lang === 'ru'
                        ? `Обновить (${viseStatus?.latestVersion})`
                        : `Update (${viseStatus?.latestVersion})`
                      : viseStatus?.installed
                        ? lang === 'ru'
                          ? 'Переустановить'
                          : 'Reinstall'
                        : lang === 'ru'
                          ? 'Установить VISE'
                          : 'Install VISE'}
              </span>
            </button>

            {viseStatus?.installed &&
              (confirmUninstallVise ? (
                <div className="flex items-center gap-1">
                  <button
                    type="button"
                    disabled={viseBusy}
                    onClick={() => void handleUninstallVise()}
                    className="px-2.5 py-1.5 rounded-lg bg-error text-white text-xs font-semibold"
                  >
                    {lang === 'ru' ? 'Удалить' : 'Confirm'}
                  </button>
                  <button
                    type="button"
                    onClick={() => setConfirmUninstallVise(false)}
                    className="px-2 py-1.5 rounded-lg border border-outline-variant text-xs font-semibold text-on-surface-variant"
                  >
                    {lang === 'ru' ? 'Отмена' : 'Cancel'}
                  </button>
                </div>
              ) : (
                <button
                  type="button"
                  disabled={viseBusy}
                  onClick={() => setConfirmUninstallVise(true)}
                  className="inline-flex items-center gap-1 px-2.5 py-1.5 rounded-lg border border-error/40 text-error hover:bg-error-container/50 text-xs font-semibold"
                >
                  <Icon name="delete" size={14} />
                  <span>{lang === 'ru' ? 'Удалить' : 'Uninstall'}</span>
                </button>
              ))}

            <button
              type="button"
              onClick={() => void api.openExternal('https://github.com/letilav0/VISE/releases')}
              className="inline-flex items-center gap-1 px-2 py-1.5 rounded-lg border border-outline-variant bg-surface-container-low text-xs font-semibold text-on-surface-variant hover:text-on-surface"
            >
              <Icon name="open_in_new" size={14} />
              <span>GitHub</span>
            </button>
          </div>
        </div>

        {(viseBusy || (viseProgress && !viseProgress.done)) && viseProgress && (
          <div className="pt-2 border-t border-outline-variant animate-slide-down">
            <ProgressBar
              percent={viseProgress.percent}
              label={viseProgress.message}
              speedMbS={viseProgress.speedMbS}
              accent="secondary"
            />
          </div>
        )}
      </div>

      {/* Compact Card: GTA 6 Russian Voiceover (MGV Dub — Auto-Installer) */}
      <div className="bg-surface-container-lowest border border-primary/40 rounded-xl p-3.5 flex flex-col gap-2.5 shadow-xs">
        <div className="flex flex-wrap items-center justify-between gap-3">
          <div className="flex items-center gap-2.5 min-w-0 flex-1">
            <span className="inline-flex items-center justify-center w-8 h-8 rounded-lg bg-primary text-on-primary shrink-0">
              <Icon name="record_voice_over" size={18} filled />
            </span>
            <div className="min-w-0 flex-1">
              <div className="flex flex-wrap items-center gap-1.5">
                <h2 className="font-headline text-sm font-bold text-on-surface">
                  {t(lang, 'ruDubTitle')}
                </h2>

                {ruDubStatus?.installed ? (
                  <span className="px-2 py-0.5 rounded-full bg-success-container text-on-success-container font-mono text-[10px] font-semibold">
                    {t(lang, 'ruDubInstalled')}
                  </span>
                ) : (
                  <span className="px-2 py-0.5 rounded-full bg-surface-container border border-outline-variant text-on-surface-variant text-[10px] font-semibold">
                    {t(lang, 'ruDubNotInstalled')}
                  </span>
                )}

                {ruDubStatus?.hasBackup ? (
                  <span className="px-2 py-0.5 rounded-full bg-success-container text-on-success-container font-mono text-[10px] font-semibold">
                    {t(lang, 'ruDubBackupReady')} • {formatGbOrBytes(ruDubStatus.backupTotalBytes, lang)}
                  </span>
                ) : (
                  <span className="px-2 py-0.5 rounded-full bg-warning-container text-on-warning-container font-mono text-[10px] font-semibold">
                    {t(lang, 'ruDubBackupMissing')}
                  </span>
                )}

                {ruDubStatus?.hasBackup && !ruDubStatus.backupMatchesGameDir && (
                  <span className="px-2 py-0.5 rounded-full bg-warning-container/80 border border-warning/40 text-on-warning-container text-[10px] font-semibold">
                    {lang === 'ru' ? 'Другая папка игры' : 'Different game folder'}
                  </span>
                )}
              </div>
              <p className="text-[11px] text-on-surface-variant mt-0.5 truncate">
                {t(lang, 'ruDubSubtitle')}
              </p>
            </div>
          </div>

          {ruDubStatus?.backupDir && (
            <div className="flex flex-wrap items-center gap-2 shrink-0">
              <Tooltip
                text={
                  lang === 'ru'
                    ? 'Открыть папку с резервной копией и временным кэшем в Проводнике Windows'
                    : 'Open backup and temp cache folder in Windows Explorer'
                }
              >
                <button
                  type="button"
                  onClick={() => void handleOpenFolder(ruDubStatus.backupDir)}
                  className="inline-flex items-center gap-1.5 px-3 py-2 rounded-lg border border-outline-variant bg-surface-container-low text-xs font-semibold text-on-surface hover:bg-surface-container"
                >
                  <Icon name="folder_open" size={16} />
                  <span>{t(lang, 'ruDubOpenBackupFolder')}</span>
                </button>
              </Tooltip>

              {ruDubStatus.hasBackup && !ruDubStatus.installed && !ruDubBusyEffective && !gameRunning && (
                confirmDeleteRuDubBackup ? (
                  <div className="flex items-center gap-1.5">
                    <button
                      type="button"
                      onClick={() => void handleDeleteRuDubBackup()}
                      className="px-3 py-2 rounded-lg bg-error text-white text-xs font-semibold"
                    >
                      {t(lang, 'ruDubConfirm')}
                    </button>
                    <button
                      type="button"
                      onClick={() => setConfirmDeleteRuDubBackup(false)}
                      className="px-2.5 py-2 rounded-lg border border-outline-variant text-xs font-semibold text-on-surface-variant"
                    >
                      {t(lang, 'ruDubCancel')}
                    </button>
                  </div>
                ) : (
                  <Tooltip
                    text={
                      lang === 'ru'
                        ? 'Удалить резервную копию оригинальных файлов (доступно только когда озвучка не установлена)'
                        : 'Delete backup of original game files (available only while voiceover is not installed)'
                    }
                  >
                    <button
                      type="button"
                      onClick={() => setConfirmDeleteRuDubBackup(true)}
                      className="inline-flex items-center gap-1 px-3 py-2 rounded-lg border border-error/40 text-error hover:bg-error-container/50 text-xs font-semibold"
                    >
                      <Icon name="delete" size={16} />
                      <span>{t(lang, 'ruDubDeleteBackup')}</span>
                    </button>
                  </Tooltip>
                )
              )}
            </div>
          )}
        </div>

        {/* Compact Info Grid: Game Dir + Target .rpf Pills & Backup/Temp Dir */}
        {ruDubStatus && (
          <div className="grid grid-cols-1 lg:grid-cols-2 gap-3">
            <div className="p-3 rounded-lg bg-surface-container-low border border-outline-variant flex flex-col gap-2">
              <div className="flex items-center justify-between gap-2 text-xs">
                <span className="font-semibold text-on-surface">{t(lang, 'ruDubGameFolder')}</span>
                <span className="font-mono text-[11px] text-on-surface-variant tabular-nums">
                  {t(lang, 'ruDubFreeSpace')}: {formatGbOrBytes(ruDubStatus.gameDriveFreeBytes, lang)}
                </span>
              </div>
              <div
                className={`font-mono text-[11px] truncate ${
                  ruDubStatus.gameDirValid ? 'text-on-surface-variant' : 'text-error'
                }`}
                title={ruDubStatus.gameDir}
              >
                {ruDubStatus.gameDir || (lang === 'ru' ? 'Путь к GTA 6 не указан' : 'GTA 6 path not set')}
                {!ruDubStatus.gameDirValid && ruDubStatus.gameDir
                  ? lang === 'ru'
                    ? ' (не найдена)'
                    : ' (invalid)'
                  : ''}
              </div>
              <div className="flex flex-wrap items-center gap-1.5 pt-0.5">
                {ruDubStatus.targets.map((target) => {
                  const pillStyle = target.patched
                    ? 'bg-primary/15 border-primary/45 text-primary'
                    : target.backedUp
                      ? 'bg-success-container/70 border-success/40 text-on-success-container'
                      : target.existsInGame
                        ? 'bg-surface-container border-outline-variant text-on-surface-variant'
                        : 'bg-warning-container/60 border-warning/40 text-on-warning-container';
                  const tagText = target.patched
                    ? lang === 'ru'
                      ? 'RU'
                      : 'RU'
                    : target.backedUp
                      ? lang === 'ru'
                        ? 'Бэкап'
                        : 'Backup'
                      : target.existsInGame
                        ? lang === 'ru'
                          ? 'Ориг.'
                          : 'Orig'
                        : lang === 'ru'
                          ? 'Нет'
                          : 'Miss';
                  return (
                    <Tooltip key={target.fileName} text={renderRuDubTargetTooltip(target)}>
                      <span
                        className={`inline-flex items-center gap-1 px-2 py-0.5 rounded-md border font-mono text-[11px] ${pillStyle}`}
                      >
                        <span className="font-semibold">{target.fileName}</span>
                        <span className="opacity-80">• {tagText}</span>
                      </span>
                    </Tooltip>
                  );
                })}
              </div>
            </div>

            <div className="p-3 rounded-lg bg-surface-container-low border border-outline-variant flex flex-col gap-2">
              <div className="flex flex-wrap items-center justify-between gap-2 text-xs">
                <span className="font-semibold text-on-surface">{t(lang, 'ruDubBackupFolder')}</span>
                <div className="flex items-center gap-2 font-mono text-[11px] text-on-surface-variant tabular-nums">
                  <span>
                    {t(lang, 'ruDubFreeSpace')}: {formatGbOrBytes(ruDubStatus.backupDriveFreeBytes, lang)}
                  </span>
                  <span>•</span>
                  <span>
                    {t(lang, 'ruDubRequiredSpace')}: {formatGbOrBytes(ruDubStatus.totalBackupRequiredBytes, lang)}
                  </span>
                </div>
              </div>
              <div className="flex items-center justify-between gap-2">
                <div className="font-mono text-[11px] text-on-surface-variant truncate min-w-0 flex-1" title={ruDubStatus.backupDir}>
                  {ruDubStatus.backupDir}
                </div>
                <div className="flex items-center gap-1.5 shrink-0">
                  <button
                    type="button"
                    disabled={ruDubBusyEffective}
                    onClick={() => void handlePickRuDubBackupDir()}
                    className="px-2.5 py-1 rounded-md border border-outline-variant bg-surface-container-lowest text-[11px] font-semibold text-on-surface hover:bg-surface-container disabled:opacity-50"
                  >
                    {t(lang, 'ruDubChooseFolder')}
                  </button>
                  {(ruDubStatus.backupDirIsCustom || config.ruDubBackupDir.trim().length > 0) && (
                    <button
                      type="button"
                      disabled={ruDubBusyEffective}
                      onClick={() => void handleResetRuDubBackupDir()}
                      className="px-2 py-1 rounded-md border border-outline-variant text-[11px] font-semibold text-on-surface-variant hover:text-on-surface disabled:opacity-50"
                    >
                      {t(lang, 'ruDubResetDefault')}
                    </button>
                  )}
                </div>
              </div>

              {(ruDubStatus.cachedArchivePath || ruDubStatus.partialArchiveBytes > 0) && (
                <div className="flex items-center gap-1.5 pt-0.5">
                  <span className="inline-flex items-center gap-1.5 px-2.5 py-0.5 rounded-full bg-secondary-container text-on-secondary-container border border-secondary/35 font-mono text-[11px] font-semibold">
                    <Icon name="inventory_2" size={14} />
                    <span>
                      {lang === 'ru'
                        ? `Найден кэш / докачка: ${formatGbOrBytes(ruDubStatus.partialArchiveBytes, lang)}`
                        : `Cached / partial archive: ${formatGbOrBytes(ruDubStatus.partialArchiveBytes, lang)}`}
                    </span>
                  </span>
                </div>
              )}
            </div>
          </div>
        )}

        {/* Options */}
        <div className="flex flex-wrap items-center gap-x-6 gap-y-2 text-xs text-on-surface">
          <Tooltip
            text={
              lang === 'ru'
                ? 'Перед заменой .rpf файлов оригиналы будут скопированы в папку бэкапа. Без бэкапа удаление озвучки будет заблокировано.'
                : 'Original .rpf files will be copied to the backup folder before patching. Uninstall is blocked without a backup.'
            }
          >
            <label className="inline-flex items-center gap-2">
              <input
                type="checkbox"
                checked={ruDubAutoBackup}
                disabled={ruDubBusyEffective}
                onChange={(e) => {
                  ruDubAutoBackupTouchedRef.current = true;
                  setRuDubAutoBackup(e.target.checked);
                }}
                className="accent-primary w-4 h-4"
              />
              <span>{t(lang, 'ruDubAutoBackupLabel')}</span>
            </label>
          </Tooltip>

          <Tooltip
            text={
              lang === 'ru'
                ? 'После успешного патчинга удалить скачанный russiamod.zip и распакованные временные файлы для экономии места на диске.'
                : 'Delete downloaded russiamod.zip and temporary extracted files after patching completes to reclaim disk space.'
            }
          >
            <label className="inline-flex items-center gap-2">
              <input
                type="checkbox"
                checked={ruDubCleanupTemp}
                disabled={ruDubBusyEffective}
                onChange={(e) => setRuDubCleanupTemp(e.target.checked)}
                className="accent-primary w-4 h-4"
              />
              <span>{t(lang, 'ruDubCleanupTempLabel')}</span>
            </label>
          </Tooltip>
        </div>

        {/* Live Progress */}
        {ruDubBusyEffective && (
          <div className="pt-2.5 border-t border-outline-variant flex flex-col gap-2 animate-slide-down">
            <div className="flex items-center justify-between gap-2">
              <span className="px-2.5 py-0.5 rounded-full bg-secondary-container text-on-secondary-container font-mono text-[11px] font-semibold">
                {getRuDubPhaseLabel(ruDubProgress?.phase || 'working', lang)}
              </span>
              <button
                type="button"
                onClick={() => void handleCancelRuDub()}
                className="inline-flex items-center gap-1 px-2.5 py-1 rounded-md border border-error/40 text-error hover:bg-error-container/50 text-xs font-semibold"
              >
                <Icon name="close" size={14} />
                <span>{t(lang, 'ruDubCancel')}</span>
              </button>
            </div>
            <ProgressBar
              percent={ruDubProgress?.percent ?? 0}
              label={ruDubProgress?.message ?? (lang === 'ru' ? 'Выполняется операция...' : 'Working...')}
              speedMbS={ruDubProgress?.speedMbS ?? null}
              accent="secondary"
            />
          </div>
        )}

        {/* Action Buttons */}
        <div className="flex flex-wrap items-center gap-2 pt-1">
          <Tooltip
            text={
              lang === 'ru'
                ? 'Скопировать оригинальные .rpf файлы игры в папку резервной копии'
                : 'Copy original game .rpf files into the backup folder'
            }
          >
            <button
              type="button"
              disabled={
                ruDubBusyEffective ||
                gameRunning ||
                !ruDubStatus?.gameDirValid ||
                (ruDubStatus.installed && !ruDubStatus.hasBackup)
              }
              onClick={() => void handleBackupRuDub()}
              className="inline-flex items-center gap-1.5 px-3.5 py-2 rounded-lg border border-outline-variant bg-surface-container-low text-xs font-semibold text-on-surface hover:bg-surface-container disabled:opacity-50"
            >
              <Icon name="backup" size={17} />
              <span>{t(lang, 'ruDubBackupBtn')}</span>
            </button>
          </Tooltip>

          <Tooltip
            text={
              lang === 'ru'
                ? 'Выбрать сервер загрузки (Server 1 / Server 2) и автоматически установить русскую озвучку'
                : 'Choose a download server (Server 1 / Server 2) and auto-install Russian voiceover'
            }
          >
            <button
              type="button"
              disabled={ruDubBusyEffective || gameRunning || !ruDubStatus?.gameDirValid}
              onClick={() => setShowRuDubServerModal(true)}
              className="inline-flex items-center gap-1.5 px-4 py-2 rounded-lg bg-primary text-on-primary text-xs font-semibold hover:bg-primary-container disabled:opacity-50"
            >
              <Icon name="download" size={17} />
              <span>{t(lang, 'ruDubDownloadInstallBtn')}</span>
            </button>
          </Tooltip>

          <Tooltip
            text={
              lang === 'ru'
                ? 'Выбрать заранее скачанный архив (russia mod.zip / russiamod.zip) с диска'
                : 'Select a pre-downloaded archive (russia mod.zip / russiamod.zip) from disk'
            }
          >
            <button
              type="button"
              disabled={ruDubBusyEffective || gameRunning || !ruDubStatus?.gameDirValid}
              onClick={() => void handleInstallRuDub('local_zip')}
              className="inline-flex items-center gap-1.5 px-3 py-2 rounded-lg border border-outline-variant bg-surface-container-lowest text-xs font-semibold text-on-surface hover:bg-surface-container-low disabled:opacity-50"
            >
              <Icon name="folder_zip" size={17} />
              <span>{t(lang, 'ruDubLocalZipBtn')}</span>
            </button>
          </Tooltip>

          <Tooltip
            text={
              lang === 'ru'
                ? 'Выбрать распакованную папку с озвучкой (например, DUB_PACK_for_friends)'
                : 'Select an already extracted voiceover folder (e.g. DUB_PACK_for_friends)'
            }
          >
            <button
              type="button"
              disabled={ruDubBusyEffective || gameRunning || !ruDubStatus?.gameDirValid}
              onClick={() => void handleInstallRuDub('local_dir')}
              className="inline-flex items-center gap-1.5 px-3 py-2 rounded-lg border border-outline-variant bg-surface-container-lowest text-xs font-semibold text-on-surface hover:bg-surface-container-low disabled:opacity-50"
            >
              <Icon name="drive_folder_upload" size={17} />
              <span>{t(lang, 'ruDubLocalDirBtn')}</span>
            </button>
          </Tooltip>

          <div className="ml-auto flex items-center gap-1.5">
            {ruDubStatus?.hasBackup && confirmUninstallRuDub ? (
              <div className="flex items-center gap-1.5">
                <button
                  type="button"
                  disabled={ruDubBusyEffective || gameRunning || !ruDubStatus.hasBackup}
                  onClick={() => void handleUninstallRuDub()}
                  className="px-3 py-2 rounded-lg bg-error text-white text-xs font-semibold disabled:opacity-50"
                >
                  {t(lang, 'ruDubConfirm')}
                </button>
                <button
                  type="button"
                  disabled={ruDubBusyEffective}
                  onClick={() => setConfirmUninstallRuDub(false)}
                  className="px-2.5 py-2 rounded-lg border border-outline-variant text-xs font-semibold text-on-surface-variant"
                >
                  {t(lang, 'ruDubCancel')}
                </button>
              </div>
            ) : (
              <Tooltip
                text={
                  !ruDubStatus?.hasBackup
                    ? t(lang, 'ruDubUninstallBlockedNote')
                    : lang === 'ru'
                      ? 'Восстановить оригинальные файлы игры из созданной резервной копии'
                      : 'Restore original game files from the created backup'
                }
              >
                <button
                  type="button"
                  disabled={ruDubBusyEffective || gameRunning || !ruDubStatus?.hasBackup}
                  onClick={() => setConfirmUninstallRuDub(true)}
                  className="inline-flex items-center gap-1.5 px-3 py-2 rounded-lg border border-error/40 text-error hover:bg-error-container/50 text-xs font-semibold disabled:opacity-45"
                >
                  <Icon name="restore" size={17} />
                  <span>{t(lang, 'ruDubUninstallBtn')}</span>
                </button>
              </Tooltip>
            )}
          </div>
        </div>

        {/* Explicit Amber Note when Backup is Missing */}
        {ruDubStatus && !ruDubStatus.hasBackup && (
          <div className="px-3 py-2 rounded-lg bg-warning-container/70 border border-warning/40 text-on-warning-container text-xs flex items-center gap-2">
            <Icon name="warning" size={16} className="shrink-0" />
            <span>{t(lang, 'ruDubUninstallBlockedNote')}</span>
          </div>
        )}
      </div>

      {/* Top Action Header for .asi / .dll Mods */}
      <div className="bg-surface-container-lowest border border-outline-variant rounded-xl p-4 flex flex-wrap items-center justify-between gap-3">
        <div>
          <h2 className="font-headline text-lg font-semibold text-on-surface">
            {t(lang, 'modsTitle')}
          </h2>
          <p className="text-xs text-on-surface-variant mt-0.5">{t(lang, 'modsSubtitle')}</p>
        </div>
        <div className="flex flex-wrap items-center gap-2">
          <Tooltip
            text={
              lang === 'ru'
                ? 'Установить .asi, .dll или .zip архив с модом в папку mods/ (без изменения файлов GTA 6)'
                : 'Install a .asi, .dll, or .zip mod archive into mods/ without touching GTA 6 files'
            }
          >
            <button
              type="button"
              disabled={installing}
              onClick={handleInstall}
              className="inline-flex items-center gap-1.5 px-3.5 py-2 rounded-lg bg-primary text-on-primary text-sm font-semibold hover:bg-primary-container disabled:opacity-50"
            >
              <Icon name="upload_file" size={18} />
              <span>{t(lang, 'installModBtn')}</span>
            </button>
          </Tooltip>
          <Tooltip
            text={
              lang === 'ru'
                ? 'Открыть папку mods/ в Проводнике Windows'
                : 'Open the mods/ directory in Windows Explorer'
            }
          >
            <button
              type="button"
              onClick={() => void handleOpenFolder()}
              className="inline-flex items-center gap-1.5 px-3 py-2 rounded-lg border border-outline-variant bg-surface-container-lowest text-sm font-semibold text-on-surface hover:bg-surface-container-low"
            >
              <Icon name="folder_open" size={18} />
              <span>{t(lang, 'openModsFolder')}</span>
            </button>
          </Tooltip>
          <Tooltip text={lang === 'ru' ? 'Пересканировать список модов и статус VISE' : 'Rescan mods list and VISE status'}>
            <button
              type="button"
              onClick={() => void loadAll()}
              disabled={loading}
              className="inline-flex items-center gap-1.5 px-3 py-2 rounded-lg border border-outline-variant bg-surface-container-lowest text-sm font-semibold text-on-surface hover:bg-surface-container-low disabled:opacity-50"
            >
              <Icon name="refresh" size={18} />
              <span>{t(lang, 'refresh')}</span>
            </button>
          </Tooltip>
        </div>
      </div>

      {/* 3-Step Install Progress */}
      {(installing || (installProgress && !installProgress.done)) && installProgress && (
        <div className="bg-surface-container-lowest border border-secondary/50 rounded-xl p-4 animate-slide-down">
          <div className="text-xs font-semibold text-secondary mb-2">
            {t(lang, 'installProgressTitle')}
          </div>
          <ProgressBar
            percent={installProgress.percent}
            label={installProgress.message}
            accent="secondary"
          />
        </div>
      )}

      {/* 12-Col Split Workspace */}
      <div className="grid grid-cols-12 gap-4 items-start">
        <div className="col-span-12 lg:col-span-7 bg-surface-container-lowest border border-outline-variant rounded-xl overflow-hidden">
          <div className="px-4 py-3 bg-surface-container-low border-b border-outline-variant flex flex-wrap items-center justify-between gap-2">
            <div className="flex items-center gap-1">
              {(
                [
                  { id: 'all', label: t(lang, 'filterAll'), count: counts.all },
                  { id: 'active', label: t(lang, 'filterActive'), count: counts.active },
                  { id: 'disabled', label: t(lang, 'filterDisabled'), count: counts.disabled },
                ] as const
              ).map((item) => {
                const active = filter === item.id;
                return (
                  <button
                    key={item.id}
                    type="button"
                    onClick={() => setFilter(item.id)}
                    className={`inline-flex items-center gap-1.5 px-3 py-1 rounded-md text-xs font-semibold transition-colors ${
                      active
                        ? 'bg-primary text-on-primary'
                        : 'text-on-surface-variant hover:text-on-surface hover:bg-surface-container'
                    }`}
                  >
                    <span>{item.label}</span>
                    <span className="font-mono tabular-nums opacity-85">{item.count}</span>
                  </button>
                );
              })}
            </div>
            {modsDir && (
              <span className="font-mono text-[11px] text-on-surface-variant truncate max-w-[260px]">
                {modsDir}
              </span>
            )}
          </div>

          {loading ? (
            <div className="p-8 text-center text-sm text-on-surface-variant">...</div>
          ) : filtered.length === 0 ? (
            <div className="p-8 text-center flex flex-col items-center gap-2 text-on-surface-variant">
              <Icon name="extension_off" size={32} className="text-outline" />
              <p className="text-sm max-w-md">{t(lang, 'noModsFound')}</p>
            </div>
          ) : (
            <div className="divide-y divide-outline-variant">
              {filtered.map((mod) => {
                const isSelected = selectedMod?.id === mod.id;
                const isBusy = busyPath === mod.fullPath;
                return (
                  <div
                    key={mod.id}
                    onClick={() => {
                      setSelectedId(mod.id);
                      setConfirmDeletePath(null);
                    }}
                    className={`px-4 py-3 flex items-center justify-between gap-3 cursor-pointer transition-colors ${
                      isSelected ? 'bg-surface-variant/35' : 'hover:bg-surface-container-low/70'
                    }`}
                  >
                    <div className="min-w-0 flex-1">
                      <div className="flex flex-wrap items-center gap-2">
                        <span className="font-semibold text-sm text-on-surface truncate">
                          {mod.displayName}
                        </span>
                        <span className="font-mono text-[11px] px-1.5 py-0.5 rounded bg-surface-container border border-outline-variant text-on-surface-variant uppercase">
                          .{mod.extension}
                        </span>
                        {isLoadedViaViceHook(mod) && (
                          <Tooltip
                            text={
                              lang === 'ru'
                                ? 'Рядом найден активный ViceHook.dll: rage-workshop-port передаёт загрузку этого .asi в ViceHook (#2741 — без двойной загрузки и ошибки Error 126).'
                                : 'Active ViceHook.dll found in this folder: rage-workshop-port leaves this .asi to ViceHook (#2741 — avoids double-load and Error 126).'
                            }
                          >
                            <span className="font-mono text-[10px] px-1.5 py-0.5 rounded-full bg-secondary-container text-on-secondary-container border border-secondary/35 font-semibold">
                              {t(lang, 'modViaViceHook')}
                            </span>
                          </Tooltip>
                        )}
                      </div>
                      <div className="flex flex-wrap items-center gap-3 mt-1 font-mono text-xs text-on-surface-variant tabular-nums">
                        <span>{formatBytes(mod.sizeBytes)}</span>
                        <span>•</span>
                        <span>{formatDate(mod.modifiedAt, lang)}</span>
                      </div>
                    </div>

                    <Tooltip
                      text={
                        mod.enabled
                          ? lang === 'ru'
                            ? 'Выключить мод (переименует файл в .disabled без удаления)'
                            : 'Disable mod (renames file to .disabled without deleting)'
                          : lang === 'ru'
                            ? 'Включить мод обратно для следующего запуска игры'
                            : 'Re-enable mod for the next game launch'
                      }
                    >
                      <button
                        type="button"
                        role="switch"
                        aria-checked={mod.enabled}
                        disabled={isBusy}
                        onClick={(e) => {
                          e.stopPropagation();
                          void handleToggle(mod);
                        }}
                        className={`relative inline-flex h-6 w-11 shrink-0 items-center rounded-full border transition-colors disabled:opacity-50 ${
                          mod.enabled
                            ? 'bg-secondary border-secondary'
                            : 'bg-surface-container-high border-outline-variant'
                        }`}
                      >
                        <span
                          className={`inline-block h-4 w-4 rounded-full bg-white transition-transform duration-200 ${
                            mod.enabled ? 'translate-x-5.5' : 'translate-x-0.5'
                          }`}
                        />
                      </button>
                    </Tooltip>
                  </div>
                );
              })}
            </div>
          )}
        </div>

        {/* Right Inspector */}
        <aside className="col-span-12 lg:col-span-5 bg-surface-container-lowest border border-outline-variant rounded-xl p-5 flex flex-col gap-4">
          <div className="flex items-center justify-between">
            <h3 className="font-headline text-base font-semibold text-on-surface">
              {t(lang, 'modInspector')}
            </h3>
            {selectedMod && (
              <span
                className={`px-2.5 py-0.5 rounded-full text-xs font-semibold ${
                  selectedMod.enabled
                    ? 'bg-success-container text-on-success-container'
                    : 'bg-surface-container-high text-on-surface-variant'
                }`}
              >
                {selectedMod.enabled ? t(lang, 'modEnabled') : t(lang, 'modDisabled')}
              </span>
            )}
          </div>

          {!selectedMod ? (
            <p className="text-sm text-on-surface-variant py-6">{t(lang, 'modSelectHint')}</p>
          ) : (
            <div className="flex flex-col gap-3">
              <div className="p-3 rounded-lg bg-surface-container-low border border-outline-variant">
                <div className="flex flex-wrap items-center gap-2">
                  <div className="font-headline text-base font-semibold text-on-surface break-all">
                    {selectedMod.displayName}
                  </div>
                  {isLoadedViaViceHook(selectedMod) && (
                    <span className="font-mono text-[10px] px-2 py-0.5 rounded-full bg-secondary-container text-on-secondary-container border border-secondary/35 font-semibold">
                      {t(lang, 'modViaViceHook')}
                    </span>
                  )}
                </div>
                <div className="font-mono text-xs text-on-surface-variant break-all mt-0.5">
                  {selectedMod.fileName}
                </div>
                {isLoadedViaViceHook(selectedMod) && (
                  <p className="text-[11px] text-on-surface-variant mt-2 leading-snug">
                    {lang === 'ru'
                      ? 'В этой папке активен ViceHook.dll — rage-workshop-port передаёт загрузку этого .asi-плагина в ViceHook (#2741), предотвращая двойную загрузку и ошибку Windows Error 126.'
                      : 'Active ViceHook.dll is present in this folder — rage-workshop-port leaves this .asi plugin to ViceHook (#2741), preventing double-loading and Windows Error 126.'}
                  </p>
                )}
              </div>

              <dl className="grid grid-cols-2 gap-2.5 text-xs">
                <div className="p-2.5 rounded-lg bg-surface-container-low border border-outline-variant">
                  <dt className="text-on-surface-variant">{t(lang, 'modSize')}</dt>
                  <dd className="font-mono text-sm text-on-surface mt-0.5 tabular-nums">
                    {formatBytes(selectedMod.sizeBytes)}
                  </dd>
                </div>
                <div className="p-2.5 rounded-lg bg-surface-container-low border border-outline-variant">
                  <dt className="text-on-surface-variant">{t(lang, 'modModified')}</dt>
                  <dd className="font-mono text-sm text-on-surface mt-0.5 tabular-nums">
                    {formatDate(selectedMod.modifiedAt, lang)}
                  </dd>
                </div>
                <div className="col-span-2 p-2.5 rounded-lg bg-surface-container-low border border-outline-variant">
                  <dt className="text-on-surface-variant">{t(lang, 'modFolder')}</dt>
                  <dd className="font-mono text-xs text-on-surface mt-0.5 break-all">
                    {selectedMod.folder}
                  </dd>
                </div>
                <div className="col-span-2 p-2.5 rounded-lg bg-surface-container-low border border-outline-variant">
                  <div className="flex items-center justify-between">
                    <dt className="text-on-surface-variant">{t(lang, 'modSha256')}</dt>
                    <Tooltip text={lang === 'ru' ? 'Скопировать SHA-256 контрольную сумму файла' : 'Copy file SHA-256 checksum'}>
                      <button
                        type="button"
                        onClick={() => void handleCopySha(selectedMod.sha256)}
                        className="text-primary hover:underline text-xs font-semibold"
                      >
                        {lang === 'ru' ? 'Копировать' : 'Copy'}
                      </button>
                    </Tooltip>
                  </div>
                  <dd className="font-mono text-[11px] text-on-surface mt-1 break-all">
                    {selectedMod.sha256}
                  </dd>
                </div>
              </dl>

              <div className="flex flex-wrap items-center gap-2 pt-2 border-t border-outline-variant">
                <button
                  type="button"
                  onClick={() => void handleOpenFolder(selectedMod.folder)}
                  className="inline-flex items-center gap-1.5 px-3 py-1.5 rounded-lg border border-outline-variant bg-surface-container-lowest text-xs font-semibold text-on-surface hover:bg-surface-container-low"
                >
                  <Icon name="folder_open" size={16} />
                  <span>{t(lang, 'openModsFolder')}</span>
                </button>

                {confirmDeletePath === selectedMod.fullPath ? (
                  <div className="flex items-center gap-1.5 ml-auto">
                    <button
                      type="button"
                      onClick={() => void handleDelete(selectedMod)}
                      className="px-3 py-1.5 rounded-lg bg-error text-white text-xs font-semibold"
                    >
                      {lang === 'ru' ? 'Подтвердить' : 'Confirm'}
                    </button>
                    <button
                      type="button"
                      onClick={() => setConfirmDeletePath(null)}
                      className="px-2.5 py-1.5 rounded-lg border border-outline-variant text-xs font-semibold text-on-surface-variant"
                    >
                      {lang === 'ru' ? 'Отмена' : 'Cancel'}
                    </button>
                  </div>
                ) : (
                  <Tooltip text={lang === 'ru' ? 'Удалить файл мода с диска безвозвратно' : 'Permanently delete this mod file from disk'}>
                    <button
                      type="button"
                      onClick={() => setConfirmDeletePath(selectedMod.fullPath)}
                      className="inline-flex items-center gap-1.5 px-3 py-1.5 rounded-lg border border-error/40 text-error hover:bg-error-container/50 text-xs font-semibold ml-auto"
                    >
                      <Icon name="delete" size={16} />
                      <span>{t(lang, 'deleteMod')}</span>
                    </button>
                  </Tooltip>
                )}
              </div>
            </div>
          )}
        </aside>
      </div>

      {/* Server Selection Modal for Russian Dub Download */}
      {showRuDubServerModal && (
        <div
          className="fixed inset-0 z-50 flex items-center justify-center bg-black/55 backdrop-blur-xs p-4"
          onClick={() => setShowRuDubServerModal(false)}
        >
          <div
            className="w-full max-w-md rounded-2xl border border-outline-variant bg-surface-container-lowest p-5 shadow-xl flex flex-col gap-4"
            onClick={(e) => e.stopPropagation()}
          >
            <div className="flex items-start justify-between gap-3">
              <div>
                <h3 className="font-headline text-base font-bold text-on-surface">
                  {lang === 'ru' ? 'Выбор сервера загрузки' : 'Select Download Server'}
                </h3>
                <p className="text-xs text-on-surface-variant mt-1">
                  {lang === 'ru'
                    ? 'Выберите сервер для скачивания архива русской озвучки.'
                    : 'Choose which server to download the voiceover archive from.'}
                </p>
              </div>
              <button
                type="button"
                onClick={() => setShowRuDubServerModal(false)}
                className="p-1 rounded-lg text-on-surface-variant hover:text-on-surface"
              >
                <Icon name="close" size={18} />
              </button>
            </div>

            <div className="grid grid-cols-1 sm:grid-cols-2 gap-2.5">
              <button
                type="button"
                onClick={() => void handleInstallRuDub('download_server1')}
                className="p-3.5 rounded-xl border border-primary/50 bg-primary/10 hover:bg-primary/20 text-left flex flex-col gap-1 transition-colors"
              >
                <div className="flex items-center justify-between gap-2">
                  <span className="font-headline text-sm font-bold text-primary">
                    Server 1
                  </span>
                  <span className="px-1.5 py-0.5 rounded bg-success-container text-on-success-container font-mono text-[10px] font-semibold">
                    {lang === 'ru' ? 'Рекомендуется' : 'Recommended'}
                  </span>
                </div>
                <span className="text-[11px] text-on-surface-variant">
                  {lang === 'ru' ? 'Основной быстрый канал' : 'Primary fast server'}
                </span>
              </button>

              <button
                type="button"
                onClick={() => void handleInstallRuDub('download_server2')}
                className="p-3.5 rounded-xl border border-outline-variant bg-surface-container-low hover:bg-surface-container text-left flex flex-col gap-1 transition-colors"
              >
                <div className="flex items-center justify-between gap-2">
                  <span className="font-headline text-sm font-bold text-on-surface">
                    Server 2
                  </span>
                  <span className="px-1.5 py-0.5 rounded bg-surface-container border border-outline-variant text-on-surface-variant font-mono text-[10px] font-semibold">
                    {lang === 'ru' ? 'Зеркало' : 'Mirror'}
                  </span>
                </div>
                <span className="text-[11px] text-on-surface-variant">
                  {lang === 'ru' ? 'Запасной сервер загрузки' : 'Backup mirror server'}
                </span>
              </button>
            </div>

            <div className="flex justify-end">
              <button
                type="button"
                onClick={() => setShowRuDubServerModal(false)}
                className="px-3.5 py-1.5 rounded-lg border border-outline-variant text-xs font-semibold text-on-surface-variant hover:text-on-surface"
              >
                {t(lang, 'ruDubCancel')}
              </button>
            </div>
          </div>
        </div>
      )}
    </div>
  );
};
