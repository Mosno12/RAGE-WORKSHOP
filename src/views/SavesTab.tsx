import React, { useCallback, useEffect, useState } from 'react';
import type { Language, SaveBackupEntry, SavesOverview, TaskProgressEvent } from '../types';
import { api, formatBytes, formatDate, newTaskId } from '../lib/api';
import { t } from '../i18n/translations';
import { Icon } from '../components/Icon';
import { ProgressBar } from '../components/ProgressBar';
import { Tooltip } from '../components/Tooltip';

interface SavesTabProps {
  lang: Language;
  saveProgress: TaskProgressEvent | null;
  onNotify: (kind: 'info' | 'success' | 'warning' | 'error', msg: string) => void;
}

export const SavesTab: React.FC<SavesTabProps> = ({ lang, saveProgress, onNotify }) => {
  const [overview, setOverview] = useState<SavesOverview | null>(null);
  const [loading, setLoading] = useState(true);
  const [busy, setBusy] = useState(false);
  const [label, setLabel] = useState('');
  const [confirmRestoreId, setConfirmRestoreId] = useState<string | null>(null);
  const [confirmInstall100, setConfirmInstall100] = useState(false);
  const [confirmInstallPrologue, setConfirmInstallPrologue] = useState(false);

  const loadSaves = useCallback(async () => {
    setLoading(true);
    try {
      const data = await api.getSavesOverview();
      setOverview(data);
    } catch (err) {
      onNotify('error', String(err));
    } finally {
      setLoading(false);
    }
  }, [onNotify]);

  useEffect(() => {
    void loadSaves();
  }, [loadSaves]);

  const handleInstall100Save = async () => {
    setBusy(true);
    try {
      const next = await api.install100Save(newTaskId('save-100'));
      setOverview(next);
      setConfirmInstall100(false);
      onNotify(
        'success',
        lang === 'ru'
          ? '100% сохранение («Конец пути») установлено! Ваши прежние сохранения автоматически сохранены в бэкап.'
          : '100% story save installed! Your previous saves were automatically backed up.'
      );
    } catch (err) {
      onNotify('error', String(err));
    } finally {
      setBusy(false);
    }
  };

  const handleInstallPrologueSave = async () => {
    setBusy(true);
    try {
      const next = await api.installPrologueSave(newTaskId('save-prologue'));
      setOverview(next);
      setConfirmInstallPrologue(false);
      onNotify(
        'success',
        lang === 'ru'
          ? 'Сохранение «Пройден пролог» установлено! Прежние сохранения автоматически сохранены в бэкап.'
          : 'Prologue completed save installed! Your previous saves were automatically backed up.'
      );
    } catch (err) {
      onNotify('error', String(err));
    } finally {
      setBusy(false);
    }
  };

  const handleCreateBackup = async () => {
    setBusy(true);
    try {
      const next = await api.createSaveBackup(label.trim() || null, newTaskId('save-backup'));
      setOverview(next);
      setLabel('');
      onNotify(
        'success',
        lang === 'ru' ? 'Резервная копия saves (.zip) создана' : 'Saves .zip backup created'
      );
    } catch (err) {
      onNotify('error', String(err));
    } finally {
      setBusy(false);
    }
  };

  const handleRestore = async (entry: SaveBackupEntry) => {
    setBusy(true);
    try {
      const next = await api.restoreSaveBackup(entry.path, false, newTaskId('save-restore'));
      setOverview(next);
      setConfirmRestoreId(null);
      onNotify(
        'success',
        lang === 'ru'
          ? `Сохранения восстановлены из ${entry.name} (страховочный бэкап создан)`
          : `Restored saves from ${entry.name} (pre-restore safety backup created)`
      );
    } catch (err) {
      onNotify('error', String(err));
    } finally {
      setBusy(false);
    }
  };

  const handleImportZip = async () => {
    const picked = await api.pickFile(t(lang, 'savesImportZipBtn'), [
      { name: 'ZIP archive', extensions: ['zip'] },
    ]);
    if (!picked) return;
    setBusy(true);
    try {
      const next = await api.restoreSaveBackup(picked, true, newTaskId('save-import-zip'));
      setOverview(next);
      onNotify(
        'success',
        lang === 'ru'
          ? 'Сохранения импортированы из .zip архива (страховочный бэкап создан)'
          : 'Imported saves from .zip archive (pre-restore safety backup created)'
      );
    } catch (err) {
      onNotify('error', String(err));
    } finally {
      setBusy(false);
    }
  };

  const handleImportFolder = async () => {
    const picked = await api.pickDirectory(t(lang, 'savesImportFolderBtn'));
    if (!picked) return;
    setBusy(true);
    try {
      const next = await api.restoreSaveBackup(picked, true, newTaskId('save-import-dir'));
      setOverview(next);
      onNotify(
        'success',
        lang === 'ru'
          ? 'Папка сохранений импортирована (страховочный бэкап создан)'
          : 'Imported saves folder (pre-restore safety backup created)'
      );
    } catch (err) {
      onNotify('error', String(err));
    } finally {
      setBusy(false);
    }
  };

  const handleOpenFolder = async (path?: string) => {
    if (!path) return;
    try {
      await api.openFolder(path);
    } catch (err) {
      onNotify('error', String(err));
    }
  };

  return (
    <div className="animate-panel-enter flex flex-col gap-4">
      {/* Built-in Story Saves: 100% Complete & Prologue Completed */}
      <div className="grid grid-cols-1 lg:grid-cols-2 gap-3">
        <div className="bg-surface-container-lowest border border-primary/45 rounded-xl p-4 flex flex-wrap items-center justify-between gap-3 shadow-xs">
          <div className="flex items-start gap-3 min-w-0 flex-1">
            <span className="inline-flex items-center justify-center w-9 h-9 rounded-lg bg-primary text-on-primary shrink-0">
              <Icon name="military_tech" size={20} filled />
            </span>
            <div className="min-w-0">
              <div className="flex flex-wrap items-center gap-2">
                <h2 className="font-headline text-sm font-bold text-on-surface">
                  {lang === 'ru'
                    ? '100% Сохранение GTA 6 — «Конец пути»'
                    : '100% Story Save — GTA 6 Complete'}
                </h2>
                <span className="font-mono text-[10px] px-2 py-0.5 rounded-full bg-secondary-container text-on-secondary-container font-semibold">
                  100% • SARC0001 + SARC0015
                </span>
              </div>
              <p className="text-[11px] text-on-surface-variant mt-1 leading-snug">
                {lang === 'ru'
                  ? 'Полностью пройденный сюжет. Текущие сейвы предварительно страхуются в .zip-бэкап.'
                  : '100% story completion. Your current saves are backed up to .zip automatically.'}
              </p>
            </div>
          </div>

          <div className="flex items-center gap-2 shrink-0">
            {confirmInstall100 ? (
              <>
                <button
                  type="button"
                  disabled={busy}
                  onClick={() => void handleInstall100Save()}
                  className="inline-flex items-center gap-1 px-3 py-1.5 rounded-lg bg-primary text-on-primary text-xs font-semibold hover:bg-primary-container disabled:opacity-50"
                >
                  <Icon name="download" size={15} />
                  <span>{lang === 'ru' ? 'Подтвердить' : 'Confirm'}</span>
                </button>
                <button
                  type="button"
                  disabled={busy}
                  onClick={() => setConfirmInstall100(false)}
                  className="px-2.5 py-1.5 rounded-lg border border-outline-variant text-xs font-semibold text-on-surface-variant"
                >
                  {lang === 'ru' ? 'Отмена' : 'Cancel'}
                </button>
              </>
            ) : (
              <button
                type="button"
                disabled={busy}
                onClick={() => setConfirmInstall100(true)}
                className="inline-flex items-center gap-1.5 px-3.5 py-1.5 rounded-lg bg-primary text-on-primary text-xs font-semibold hover:bg-primary-container disabled:opacity-50"
              >
                <Icon name="cloud_download" size={16} />
                <span>{lang === 'ru' ? 'Установить 100%' : 'Install 100%'}</span>
              </button>
            )}
          </div>
        </div>

        <div className="bg-surface-container-lowest border border-secondary/45 rounded-xl p-4 flex flex-wrap items-center justify-between gap-3 shadow-xs">
          <div className="flex items-start gap-3 min-w-0 flex-1">
            <span className="inline-flex items-center justify-center w-9 h-9 rounded-lg bg-secondary text-on-secondary shrink-0">
              <Icon name="flag" size={20} filled />
            </span>
            <div className="min-w-0">
              <div className="flex flex-wrap items-center gap-2">
                <h2 className="font-headline text-sm font-bold text-on-surface">
                  {lang === 'ru'
                    ? 'Сохранение — «Пройден пролог»'
                    : 'Story Save — Prologue Completed'}
                </h2>
                <span className="font-mono text-[10px] px-2 py-0.5 rounded-full bg-surface-container text-on-surface-variant border border-outline-variant font-semibold">
                  SARC0000
                </span>
              </div>
              <p className="text-[11px] text-on-surface-variant mt-1 leading-snug">
                {lang === 'ru'
                  ? 'Сразу после пролога в открытом мире. Перед заменой автоматически создаётся .zip-бэкап.'
                  : 'Open world unlocked right after Prologue. Creates automatic .zip backup first.'}
              </p>
            </div>
          </div>

          <div className="flex items-center gap-2 shrink-0">
            {confirmInstallPrologue ? (
              <>
                <button
                  type="button"
                  disabled={busy}
                  onClick={() => void handleInstallPrologueSave()}
                  className="inline-flex items-center gap-1 px-3 py-1.5 rounded-lg bg-secondary text-on-secondary text-xs font-semibold hover:opacity-90 disabled:opacity-50"
                >
                  <Icon name="download" size={15} />
                  <span>{lang === 'ru' ? 'Подтвердить' : 'Confirm'}</span>
                </button>
                <button
                  type="button"
                  disabled={busy}
                  onClick={() => setConfirmInstallPrologue(false)}
                  className="px-2.5 py-1.5 rounded-lg border border-outline-variant text-xs font-semibold text-on-surface-variant"
                >
                  {lang === 'ru' ? 'Отмена' : 'Cancel'}
                </button>
              </>
            ) : (
              <button
                type="button"
                disabled={busy}
                onClick={() => setConfirmInstallPrologue(true)}
                className="inline-flex items-center gap-1.5 px-3.5 py-1.5 rounded-lg bg-secondary text-on-secondary text-xs font-semibold hover:opacity-90 disabled:opacity-50"
              >
                <Icon name="cloud_download" size={16} />
                <span>{lang === 'ru' ? 'Установить пролог' : 'Install Prologue'}</span>
              </button>
            )}
          </div>
        </div>
      </div>

      {/* Header */}
      <div className="bg-surface-container-lowest border border-outline-variant rounded-xl p-4 flex flex-wrap items-center justify-between gap-3">
        <div>
          <h2 className="font-headline text-lg font-semibold text-on-surface">
            {t(lang, 'savesTitle')}
          </h2>
          <p className="text-xs text-on-surface-variant mt-0.5">{t(lang, 'savesSubtitle')}</p>
        </div>
        <Tooltip text={lang === 'ru' ? 'Обновить статистику сохранений и список бэкапов' : 'Refresh save statistics and backups list'}>
          <button
            type="button"
            onClick={() => void loadSaves()}
            disabled={loading || busy}
            className="inline-flex items-center gap-1.5 px-3 py-2 rounded-lg border border-outline-variant bg-surface-container-lowest text-sm font-semibold text-on-surface hover:bg-surface-container-low"
          >
            <Icon name="refresh" size={18} />
            <span>{t(lang, 'refresh')}</span>
          </button>
        </Tooltip>
      </div>

      {(busy || (saveProgress && !saveProgress.done)) && saveProgress && (
        <div className="bg-surface-container-lowest border border-secondary/50 rounded-xl p-4 animate-slide-down">
          <ProgressBar
            percent={saveProgress.percent}
            label={saveProgress.message}
            speedMbS={saveProgress.speedMbS}
            accent="secondary"
          />
        </div>
      )}

      <div className="grid grid-cols-12 gap-4 items-start">
        <div className="col-span-12 lg:col-span-7 flex flex-col gap-4">
          <div className="bg-surface-container-lowest border border-outline-variant rounded-xl p-5 flex flex-col gap-3">
            <div className="flex flex-wrap items-center justify-between gap-2">
              <div className="flex items-center gap-2">
                <Icon name="save" size={20} className="text-primary" />
                <h3 className="font-headline text-base font-semibold text-on-surface">
                  {t(lang, 'savesCurrent')}
                </h3>
                {overview && (
                  <span className="font-mono text-xs px-2 py-0.5 rounded bg-surface-container border border-outline-variant text-on-surface-variant">
                    TitleId {overview.titleId}
                  </span>
                )}
              </div>
              {overview?.exists && (
                <Tooltip text={lang === 'ru' ? 'Открыть активную папку saves в Проводнике Windows' : 'Open the active saves folder in Explorer'}>
                  <button
                    type="button"
                    onClick={() => void handleOpenFolder(overview.savesDir)}
                    className="inline-flex items-center gap-1 px-2.5 py-1 rounded-lg border border-outline-variant text-xs font-semibold text-on-surface hover:bg-surface-container-low"
                  >
                    <Icon name="folder_open" size={15} />
                    <span>{t(lang, 'savesOpenFolder')}</span>
                  </button>
                </Tooltip>
              )}
            </div>

            {loading ? (
              <div className="text-sm text-on-surface-variant">...</div>
            ) : !overview || !overview.exists ? (
              <div className="p-3.5 rounded-lg bg-surface-container-low border border-outline-variant text-sm text-on-surface-variant">
                {t(lang, 'savesMissing')}
                {overview?.savesDir && (
                  <div className="font-mono text-xs mt-1 break-all">{overview.savesDir}</div>
                )}
              </div>
            ) : (
              <>
                <div className="font-mono text-xs text-on-surface-variant break-all">
                  {overview.savesDir}
                </div>
                <div className="grid grid-cols-2 sm:grid-cols-4 gap-2.5">
                  <div className="p-2.5 rounded-lg bg-surface-container-low border border-outline-variant">
                    <div className="text-[11px] text-on-surface-variant">{t(lang, 'modSize')}</div>
                    <div className="font-mono text-sm font-medium text-on-surface tabular-nums mt-0.5">
                      {formatBytes(overview.totalSizeBytes)}
                    </div>
                  </div>
                  <div className="p-2.5 rounded-lg bg-surface-container-low border border-outline-variant">
                    <div className="text-[11px] text-on-surface-variant">{t(lang, 'savesFiles')}</div>
                    <div className="font-mono text-sm font-medium text-on-surface tabular-nums mt-0.5">
                      {overview.fileCount}
                    </div>
                  </div>
                  <Tooltip
                    className="block"
                    text={
                      lang === 'ru'
                        ? 'Количество контейнеров XGameSave (SARC… слоты и автосохранения)'
                        : 'Number of XGameSave containers (SARC save slots & autosaves)'
                    }
                  >
                    <div className="p-2.5 rounded-lg bg-surface-container-low border border-outline-variant">
                      <div className="text-[11px] text-on-surface-variant">
                        {t(lang, 'savesContainers')}
                      </div>
                      <div className="font-mono text-sm font-medium text-on-surface tabular-nums mt-0.5">
                        {overview.containerCount}
                      </div>
                    </div>
                  </Tooltip>
                  <div className="p-2.5 rounded-lg bg-surface-container-low border border-outline-variant">
                    <div className="text-[11px] text-on-surface-variant">{t(lang, 'modModified')}</div>
                    <div className="font-mono text-xs font-medium text-on-surface tabular-nums mt-0.5">
                      {formatDate(overview.modifiedAt, lang)}
                    </div>
                  </div>
                </div>
              </>
            )}
          </div>

          <div className="bg-surface-container-lowest border border-outline-variant rounded-xl overflow-hidden">
            <div className="px-4 py-3 bg-surface-container-low border-b border-outline-variant flex items-center justify-between gap-2">
              <h3 className="font-headline text-sm font-semibold text-on-surface">
                {t(lang, 'savesBackupsList')} ({overview?.backups.length ?? 0})
              </h3>
              {overview?.backupsDir && (
                <button
                  type="button"
                  onClick={() => void handleOpenFolder(overview.backupsDir)}
                  className="text-xs font-semibold text-primary hover:underline"
                >
                  {lang === 'ru' ? 'Папка бэкапов' : 'Backups folder'}
                </button>
              )}
            </div>

            {!overview || overview.backups.length === 0 ? (
              <div className="p-6 text-sm text-on-surface-variant text-center">
                {t(lang, 'savesNoBackups')}
              </div>
            ) : (
              <div className="divide-y divide-outline-variant">
                {overview.backups.map((b) => (
                  <div
                    key={b.id}
                    className="px-4 py-3 flex flex-wrap items-center justify-between gap-3 hover:bg-surface-container-low/60"
                  >
                    <div className="min-w-0 flex-1">
                      <div className="flex items-center gap-2">
                        <Icon
                          name={b.kind === 'zip' ? 'folder_zip' : 'folder'}
                          size={17}
                          className={b.kind === 'zip' ? 'text-secondary' : 'text-primary'}
                        />
                        <span className="font-mono text-xs font-medium text-on-surface truncate">
                          {b.name}
                        </span>
                        <span className="font-mono text-[10px] px-1.5 py-0.5 rounded bg-surface-container border border-outline-variant uppercase text-on-surface-variant">
                          {b.kind}
                        </span>
                      </div>
                      <div className="flex flex-wrap items-center gap-2.5 mt-1 font-mono text-[11px] text-on-surface-variant tabular-nums">
                        <span>{formatBytes(b.sizeBytes)}</span>
                        <span>•</span>
                        <span>
                          {b.fileCount} {lang === 'ru' ? 'ф.' : 'files'}
                        </span>
                        <span>•</span>
                        <span>{formatDate(b.modifiedAt, lang)}</span>
                      </div>
                    </div>

                    {confirmRestoreId === b.id ? (
                      <div className="flex items-center gap-1.5">
                        <button
                          type="button"
                          disabled={busy}
                          onClick={() => void handleRestore(b)}
                          className="px-3 py-1.5 rounded-lg bg-primary text-on-primary text-xs font-semibold"
                        >
                          {lang === 'ru' ? 'Подтвердить' : 'Confirm'}
                        </button>
                        <button
                          type="button"
                          onClick={() => setConfirmRestoreId(null)}
                          className="px-2.5 py-1.5 rounded-lg border border-outline-variant text-xs font-semibold text-on-surface-variant"
                        >
                          {lang === 'ru' ? 'Отмена' : 'Cancel'}
                        </button>
                      </div>
                    ) : (
                      <Tooltip
                        text={
                          lang === 'ru'
                            ? 'Заменить текущую папку saves этой копией (текущие сохранения предварительно сохраняются в страховочный .zip)'
                            : 'Restore this backup into saves/ (automatically archives current saves first)'
                        }
                      >
                        <button
                          type="button"
                          disabled={busy}
                          onClick={() => setConfirmRestoreId(b.id)}
                          className="inline-flex items-center gap-1 px-3 py-1.5 rounded-lg border border-outline-variant bg-surface-container-lowest text-xs font-semibold text-on-surface hover:border-primary hover:text-primary disabled:opacity-50"
                        >
                          <Icon name="restore" size={16} />
                          <span>{t(lang, 'savesRestoreBtn')}</span>
                        </button>
                      </Tooltip>
                    )}
                  </div>
                ))}
              </div>
            )}
          </div>
        </div>

        {/* Right: Backup & Import Actions */}
        <aside className="col-span-12 lg:col-span-5 flex flex-col gap-4">
          <div className="bg-surface-container-lowest border border-outline-variant rounded-xl p-5 flex flex-col gap-3">
            <h3 className="font-headline text-base font-semibold text-on-surface">
              {t(lang, 'savesBackupBtn')}
            </h3>
            <input
              type="text"
              value={label}
              onChange={(e) => setLabel(e.target.value)}
              placeholder={t(lang, 'savesLabelPlaceholder')}
              className="px-3 py-2 rounded-lg border border-outline-variant bg-surface-container-low font-mono text-xs text-on-surface focus:outline-none focus:border-primary"
            />
            <Tooltip
              className="block"
              text={
                lang === 'ru'
                  ? 'Сжать всю текущую папку saves в архив .zip в папке saves_backups/'
                  : 'Archive the entire current saves folder into a .zip inside saves_backups/'
              }
            >
              <button
                type="button"
                disabled={busy || !overview?.exists}
                onClick={() => void handleCreateBackup()}
                className="w-full inline-flex items-center justify-center gap-1.5 px-4 py-2.5 rounded-lg bg-primary text-on-primary text-sm font-semibold hover:bg-primary-container disabled:opacity-50"
              >
                <Icon name="backup" size={18} />
                <span>{t(lang, 'savesBackupBtn')}</span>
              </button>
            </Tooltip>
          </div>

          <div className="bg-surface-container-lowest border border-outline-variant rounded-xl p-5 flex flex-col gap-3">
            <h3 className="font-headline text-base font-semibold text-on-surface">
              {lang === 'ru' ? 'Импорт внешних сохранений' : 'Import external saves'}
            </h3>
            <p className="text-xs text-on-surface-variant leading-relaxed">
              {lang === 'ru'
                ? 'Перед любой перезаписью папки saves RAGE Workshop автоматически создаёт страховочный .zip архив текущих сохранений.'
                : 'Before overwriting your saves folder, RAGE Workshop automatically archives your current saves into a pre-restore safety .zip.'}
            </p>
            <div className="flex flex-col gap-2">
              <Tooltip
                className="block"
                text={
                  lang === 'ru'
                    ? 'Выбрать внешний .zip-архив сохранений и безопасно распаковать в активную папку saves'
                    : 'Select an external .zip save archive and safely extract into saves/'
                }
              >
                <button
                  type="button"
                  disabled={busy}
                  onClick={() => void handleImportZip()}
                  className="w-full inline-flex items-center justify-center gap-1.5 px-4 py-2 rounded-lg border border-secondary text-secondary hover:bg-secondary hover:text-on-secondary text-sm font-semibold disabled:opacity-50"
                >
                  <Icon name="folder_zip" size={18} />
                  <span>{t(lang, 'savesImportZipBtn')}</span>
                </button>
              </Tooltip>
              <Tooltip
                className="block"
                text={
                  lang === 'ru'
                    ? 'Импортировать готовую папку сохранений (например, saves_backup_...)'
                    : 'Import an existing saves folder (such as saves_backup_...)'
                }
              >
                <button
                  type="button"
                  disabled={busy}
                  onClick={() => void handleImportFolder()}
                  className="w-full inline-flex items-center justify-center gap-1.5 px-4 py-2 rounded-lg border border-outline-variant bg-surface-container-lowest text-sm font-semibold text-on-surface hover:bg-surface-container-low disabled:opacity-50"
                >
                  <Icon name="drive_folder_upload" size={18} />
                  <span>{t(lang, 'savesImportFolderBtn')}</span>
                </button>
              </Tooltip>
            </div>
          </div>
        </aside>
      </div>
    </div>
  );
};
