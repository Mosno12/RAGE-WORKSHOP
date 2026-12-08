import React, { useCallback, useEffect, useMemo, useState } from 'react';
import type { Language, ModEntry, TaskProgressEvent, ViseStatus } from '../types';
import { api, formatBytes, formatDate, newTaskId } from '../lib/api';
import { t } from '../i18n/translations';
import { Icon } from '../components/Icon';
import { ProgressBar } from '../components/ProgressBar';
import { Tooltip } from '../components/Tooltip';

interface ModsTabProps {
  lang: Language;
  installProgress: TaskProgressEvent | null;
  viseProgress: TaskProgressEvent | null;
  onNotify: (kind: 'info' | 'success' | 'warning' | 'error', msg: string) => void;
}

type FilterMode = 'all' | 'active' | 'disabled';

export const ModsTab: React.FC<ModsTabProps> = ({
  lang,
  installProgress,
  viseProgress,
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

  const loadAll = useCallback(async () => {
    setLoading(true);
    try {
      const [list, dir, vise] = await Promise.all([
        api.listMods(),
        api.getModsDir(),
        api.getViseStatus(),
      ]);
      setMods(list);
      setModsDir(dir);
      setViseStatus(vise);
      setSelectedId((prev) => {
        if (prev && list.some((m) => m.id === prev)) return prev;
        return list[0]?.id ?? null;
      });
    } catch (err) {
      onNotify('error', String(err));
    } finally {
      setLoading(false);
    }
  }, [onNotify]);

  useEffect(() => {
    void loadAll();
  }, [loadAll]);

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

  const viseHasUpdate =
    viseStatus?.installed &&
    viseStatus.latestVersion &&
    viseStatus.installedVersion &&
    viseStatus.latestVersion !== viseStatus.installedVersion;

  return (
    <div className="animate-panel-enter flex flex-col gap-4">
      {/* Featured Card: VISE (VI Script Extender — letilav0/VISE) */}
      <div className="bg-surface-container-lowest border border-secondary/45 rounded-xl p-5 flex flex-col gap-3.5 shadow-xs">
        <div className="flex flex-wrap items-start justify-between gap-4">
          <div className="flex items-start gap-3 min-w-0">
            <span className="inline-flex items-center justify-center w-10 h-10 rounded-lg bg-secondary text-on-secondary shrink-0">
              <Icon name="deployed_code" size={22} filled />
            </span>
            <div className="min-w-0">
              <div className="flex flex-wrap items-center gap-2">
                <h2 className="font-headline text-base font-bold text-on-surface">
                  VISE — VI Script Extender
                </h2>
                {viseStatus?.installed ? (
                  <span className="px-2.5 py-0.5 rounded-full bg-success-container text-on-success-container font-mono text-[11px] font-semibold">
                    {lang === 'ru' ? 'Установлен' : 'Installed'}
                    {viseStatus.installedVersion ? ` • ${viseStatus.installedVersion}` : ''}
                  </span>
                ) : (
                  <span className="px-2.5 py-0.5 rounded-full bg-surface-container border border-outline-variant text-on-surface-variant text-[11px] font-semibold">
                    {lang === 'ru' ? 'Не установлен' : 'Not installed'}
                  </span>
                )}
                {viseStatus?.latestVersion && (
                  <span className="font-mono text-[11px] text-secondary">
                    GitHub: {viseStatus.latestVersion}
                  </span>
                )}
              </div>
              <p className="text-xs text-on-surface-variant mt-1 leading-relaxed">
                {lang === 'ru'
                  ? 'Официальный загрузчик скриптов Luau / .asi и встроенное меню-трейнер (открывается в игре на F4 или Insert) от letilav0/VISE. Ставится рядом с портом без изменения файлов игры; конфликтующие vise-mnk.asi и демо-скрипт F5–F10 отключаются автоматически, чтобы сохранить нативные бинды порта (F10 → Controls).'
                  : 'Official Luau / .asi script extender and built-in trainer menu (press F4 or Insert in-game) from letilav0/VISE. Installs beside the port binary without touching game files; conflicting vise-mnk.asi and F5-F10 demo script are auto-disabled so native port controls (F10 -> Controls) stay intact.'}
              </p>
              {viseStatus?.runnerDir && (
                <div className="font-mono text-[11px] text-on-surface-variant mt-1 truncate">
                  {lang === 'ru' ? 'Папка установки:' : 'Target folder:'} {viseStatus.runnerDir}
                </div>
              )}
            </div>
          </div>

          <div className="flex flex-wrap items-center gap-2 shrink-0">
            <Tooltip
              text={
                lang === 'ru'
                  ? 'Скачать последний релиз VISE-Runner-Bundle с GitHub (letilav0/VISE), проверить SHA-256 и установить рядом с исполняемым файлом порта (сохраняя vise.ini)'
                  : 'Download latest VISE-Runner-Bundle from letilav0/VISE, verify SHA-256, and install beside your port binary (preserving vise.ini)'
              }
            >
              <button
                type="button"
                disabled={viseBusy || !viseStatus?.runnerDir}
                onClick={() => void handleInstallVise()}
                className="inline-flex items-center gap-1.5 px-4 py-2 rounded-lg bg-secondary text-on-secondary text-sm font-semibold hover:opacity-90 disabled:opacity-50"
              >
                <Icon name={viseHasUpdate ? 'upgrade' : 'download'} size={18} />
                <span>
                  {viseBusy
                    ? '...'
                    : viseHasUpdate
                      ? lang === 'ru'
                        ? `Обновить VISE (${viseStatus?.latestVersion})`
                        : `Update VISE (${viseStatus?.latestVersion})`
                      : viseStatus?.installed
                        ? lang === 'ru'
                          ? 'Переустановить VISE'
                          : 'Reinstall VISE'
                        : lang === 'ru'
                          ? 'Установить VISE'
                          : 'Install VISE'}
                </span>
              </button>
            </Tooltip>

            {viseStatus?.installed &&
              (confirmUninstallVise ? (
                <div className="flex items-center gap-1.5">
                  <button
                    type="button"
                    disabled={viseBusy}
                    onClick={() => void handleUninstallVise()}
                    className="px-3 py-2 rounded-lg bg-error text-white text-xs font-semibold"
                  >
                    {lang === 'ru' ? 'Удалить VISE' : 'Confirm'}
                  </button>
                  <button
                    type="button"
                    onClick={() => setConfirmUninstallVise(false)}
                    className="px-2.5 py-2 rounded-lg border border-outline-variant text-xs font-semibold text-on-surface-variant"
                  >
                    {lang === 'ru' ? 'Отмена' : 'Cancel'}
                  </button>
                </div>
              ) : (
                <Tooltip
                  text={
                    lang === 'ru'
                      ? 'Аккуратно удалить файлы VISE и восстановить резервную копию xinput1_4.dll, если она была'
                      : 'Cleanly remove VISE files and restore any backed-up xinput1_4.dll'
                  }
                >
                  <button
                    type="button"
                    disabled={viseBusy}
                    onClick={() => setConfirmUninstallVise(true)}
                    className="inline-flex items-center gap-1 px-3 py-2 rounded-lg border border-error/40 text-error hover:bg-error-container/50 text-xs font-semibold"
                  >
                    <Icon name="delete" size={16} />
                    <span>{lang === 'ru' ? 'Удалить' : 'Uninstall'}</span>
                  </button>
                </Tooltip>
              ))}

            <Tooltip
              text={
                lang === 'ru'
                  ? 'Открыть страницу релизов VISE на GitHub в браузере'
                  : 'Open letilav0/VISE releases page on GitHub'
              }
            >
              <button
                type="button"
                onClick={() => void api.openExternal('https://github.com/letilav0/VISE/releases')}
                className="inline-flex items-center gap-1 px-2.5 py-2 rounded-lg border border-outline-variant bg-surface-container-low text-xs font-semibold text-on-surface-variant hover:text-on-surface"
              >
                <Icon name="open_in_new" size={16} />
                <span>GitHub</span>
              </button>
            </Tooltip>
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
    </div>
  );
};
