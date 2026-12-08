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
  onUpdateNow: () => void;
}

export const ForcedUpdateModal: React.FC<ForcedUpdateModalProps> = ({
  lang,
  installedVersion,
  githubCheck,
  downloadProgress,
  updating,
  onUpdateNow,
}) => {
  if (!githubCheck?.reachable || !githubCheck.hasUpdate || !githubCheck.latestRelease) {
    return null;
  }

  const rel = githubCheck.latestRelease;
  const isLauncherSelfUpdate = githubCheck.launcherUpdateAvailable;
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

          <div className="flex items-center justify-end pt-2">
            <button
              type="button"
              disabled={isDownloading}
              onClick={onUpdateNow}
              className="inline-flex items-center gap-2 px-6 py-2.5 rounded-lg bg-primary text-on-primary text-sm font-semibold hover:bg-primary-container disabled:opacity-60"
            >
              <Icon name="download" size={19} />
              <span>
                {isDownloading
                  ? lang === 'ru'
                    ? 'Загрузка и проверка SHA-256...'
                    : 'Downloading & verifying SHA-256...'
                  : t(lang, 'updateNow')}
              </span>
            </button>
          </div>
        </div>
      </div>
    </div>
  );
};
