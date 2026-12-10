import React from 'react';
import type { GithubCheckResponse, Language, TaskProgressEvent } from '../types';
import { t } from '../i18n/translations';
import { Icon } from './Icon';
import { ProgressBar } from './ProgressBar';

interface ForcedUpdateModalProps {
  lang: Language;
  installedVersion: string;
  githubCheck: GithubCheckResponse | null;
  downloadProgress: TaskProgressEvent | null;
  updating: boolean;
  errorMessage: string | null;
  onUpdateNow: (stopRunning?: boolean) => void;
  onSkipOffline?: () => void;
}

function normalizeTag(tag: string | null | undefined): string {
  return (tag ?? '').trim().replace(/^[vV]+/, '').toLowerCase();
}

export function isPortRunningError(err: string | null | undefined): boolean {
  if (!err) return false;
  return (
    err.includes('PORT_RUNNING:') ||
    err.includes('os error 32') ||
    err.toLowerCase().includes('занят другим процессом')
  );
}

export function formatFriendlyUpdateError(err: string, lang: Language): string {
  if (err.startsWith('PORT_RUNNING:')) {
    const parts = err.split(':', 4);
    const exeName = parts[1] || 'rage-workshop-port.exe';
    const pids = parts[2] || '';
    return lang === 'ru'
      ? `Игра сейчас запущена (${exeName}${pids ? `, PID ${pids}` : ''}) и блокирует обновление файлов. Закройте GTA 6 или нажмите «Закрыть GTA 6 и обновить».`
      : `GTA 6 is currently running (${exeName}${pids ? `, PID ${pids}` : ''}) and locking port files. Close the game or click "Stop GTA 6 & Update".`;
  }
  return err;
}

export const ForcedUpdateModal: React.FC<ForcedUpdateModalProps> = ({
  lang,
  installedVersion,
  githubCheck,
  downloadProgress,
  updating,
  errorMessage,
  onUpdateNow,
  onSkipOffline,
}) => {
  if (!githubCheck?.reachable || !githubCheck.hasUpdate || !githubCheck.latestRelease) {
    return null;
  }

  const rel = githubCheck.latestRelease;
  const isLauncherSelfUpdate = githubCheck.launcherUpdateAvailable;

  // Never trap the user in a `v1.3.0 -> v1.3.0` loop once the port is already on `rel.tagName`
  // and no newer launcher binary is pending.
  if (
    !isLauncherSelfUpdate &&
    installedVersion &&
    normalizeTag(installedVersion) === normalizeTag(rel.tagName)
  ) {
    return null;
  }

  const modeLabel = isLauncherSelfUpdate
    ? lang === 'ru'
      ? 'Обновление лаунчера (rage-workshop-launcher.exe)'
      : 'Launcher self-update (rage-workshop-launcher.exe)'
    : githubCheck.recommendedAssetMode === 'update'
      ? lang === 'ru'
        ? 'Быстрый патч порта (-UPDATE.zip)'
        : 'Incremental port patch (-UPDATE.zip)'
      : lang === 'ru'
        ? 'Полный пакет порта (-FULL.zip)'
        : 'Full port package (-FULL.zip)';

  const isDownloading = updating || (downloadProgress != null && !downloadProgress.done);
  const effectiveError = errorMessage || (downloadProgress?.error ?? null);
  const lockedByGame = isPortRunningError(effectiveError);

  return (
    <div
      className="fixed inset-0 top-10 z-50 bg-black/65 backdrop-blur-sm flex items-center justify-center p-5 animate-modal-backdrop"
      role="alertdialog"
      aria-modal="true"
    >
      <div className="w-full max-w-xl bg-surface-container-lowest border border-primary/50 rounded-xl shadow-2xl overflow-hidden animate-modal-pop">
        <div className="px-6 py-4 bg-surface-variant/45 border-b border-outline-variant flex items-center gap-3">
          <span className="inline-flex items-center justify-center w-10 h-10 rounded-lg bg-primary text-on-primary shrink-0">
            <Icon name="system_update" size={22} filled />
          </span>
          <div className="min-w-0">
            <h2 className="font-headline text-lg font-bold text-on-surface">
              {t(lang, 'forcedUpdateTitle')}
            </h2>
            <p className="font-mono text-xs text-on-surface-variant tabular-nums">
              {githubCheck.repo} • {installedVersion || 'local'} →{' '}
              <span className="text-primary font-semibold">{rel.tagName}</span>
            </p>
          </div>
        </div>

        <div className="p-6 flex flex-col gap-4">
          <p className="text-sm text-on-surface leading-relaxed">{t(lang, 'forcedUpdateDesc')}</p>

          <div className="px-3 py-2 rounded-lg bg-surface-container-low border border-outline-variant font-mono text-xs text-secondary flex items-center gap-2">
            <Icon name="verified" size={16} />
            <span>{modeLabel}</span>
          </div>

          {rel.body && (
            <div className="p-3.5 rounded-lg bg-surface-container-low border border-outline-variant max-h-44 overflow-y-auto">
              <div className="text-xs font-semibold text-on-surface-variant mb-1.5">
                {lang === 'ru' ? 'Что нового в релизе:' : 'Release notes:'}
              </div>
              <pre className="text-xs font-body text-on-surface whitespace-pre-wrap leading-relaxed">
                {rel.body}
              </pre>
            </div>
          )}

          {isDownloading && downloadProgress && (
            <div className="p-3.5 rounded-lg bg-surface-container-low border border-secondary/50">
              <ProgressBar
                percent={downloadProgress.percent}
                label={downloadProgress.message}
                speedMbS={downloadProgress.speedMbS}
                accent="secondary"
              />
            </div>
          )}

          {effectiveError && !isDownloading && (
            <div className="p-3.5 rounded-lg bg-error-container/45 border border-error/50 text-xs text-on-surface leading-relaxed flex items-start gap-2.5">
              <Icon name="error" size={18} className="text-error shrink-0 mt-0.5" />
              <span>{formatFriendlyUpdateError(effectiveError, lang)}</span>
            </div>
          )}

          <div className="flex flex-wrap items-center justify-end gap-2.5 pt-2">
            {!isDownloading && onSkipOffline && (
              <button
                type="button"
                onClick={onSkipOffline}
                className="px-4 py-2.5 rounded-lg border border-outline-variant bg-surface-container-low text-xs font-semibold text-on-surface-variant hover:text-on-surface hover:bg-surface-container transition-colors"
              >
                {lang === 'ru' ? 'Позже / Остаться' : 'Later / Stay'}
              </button>
            )}

            {lockedByGame && !isLauncherSelfUpdate && (
              <button
                type="button"
                disabled={isDownloading}
                onClick={() => onUpdateNow(true)}
                className="inline-flex items-center gap-2 px-5 py-2.5 rounded-lg bg-error text-white text-sm font-semibold hover:opacity-90 disabled:opacity-60"
              >
                <Icon name="power_settings_new" size={18} />
                <span>
                  {lang === 'ru' ? 'Закрыть GTA 6 и обновить' : 'Stop GTA 6 & Update'}
                </span>
              </button>
            )}

            <button
              type="button"
              disabled={isDownloading}
              onClick={() => onUpdateNow(false)}
              className="inline-flex items-center gap-2 px-6 py-2.5 rounded-lg bg-primary text-on-primary text-sm font-semibold hover:bg-primary-container disabled:opacity-60"
            >
              <Icon name="download" size={19} />
              <span>
                {isDownloading
                  ? lang === 'ru'
                    ? 'Загрузка и проверка SHA-256...'
                    : 'Downloading & verifying SHA-256...'
                  : effectiveError
                    ? lang === 'ru'
                      ? 'Повторить обновление'
                      : 'Retry Update'
                    : t(lang, 'updateNow')}
              </span>
            </button>
          </div>
        </div>
      </div>
    </div>
  );
};
