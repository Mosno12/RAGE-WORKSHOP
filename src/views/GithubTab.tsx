import React, { useEffect, useState } from 'react';
import type { GithubCheckResponse, LauncherConfig, TaskProgressEvent } from '../types';
import { api, formatBytes, formatDate } from '../lib/api';
import { t } from '../i18n/translations';
import { Icon } from '../components/Icon';
import { ProgressBar } from '../components/ProgressBar';
import { Tooltip } from '../components/Tooltip';

interface GithubTabProps {
  config: LauncherConfig;
  githubCheck: GithubCheckResponse | null;
  ghLoading: boolean;
  installingPortId: string | null;
  downloadProgress: TaskProgressEvent | null;
  onUpdateConfig: (next: LauncherConfig) => Promise<void>;
  onCheckGithub: () => Promise<void>;
  onChangePortChannel: (portId: string, channel: 'main' | 'release-candidate') => Promise<void>;
  onInstallPortTag: (portId: string, targetTag?: string | null) => Promise<void>;
  onInstallAsset: (
    tagName: string,
    assetUrl: string,
    assetName: string,
    sha256AssetUrl: string | null
  ) => Promise<void>;
}

export const GithubTab: React.FC<GithubTabProps> = ({
  config,
  githubCheck,
  ghLoading,
  installingPortId,
  downloadProgress,
  onUpdateConfig,
  onCheckGithub,
  onChangePortChannel,
  onInstallPortTag,
  onInstallAsset,
}) => {
  const lang = config.language;
  const activePort = config.ports.find((p) => p.id === config.activePortId) ?? config.ports[0];
  const lockedRepo = activePort?.githubRepo || 'Mosno12/RAGE-WORKSHOP';
  const repoWebUrl = lockedRepo.startsWith('http://') || lockedRepo.startsWith('https://')
    ? lockedRepo
    : `https://github.com/${lockedRepo}`;
  const isAnalogPort = activePort?.id === 'analog-port';
  const [installingAsset, setInstallingAsset] = useState<string | null>(null);
  const [selectedTag, setSelectedTag] = useState<string>('');

  const releases = githubCheck?.releases ?? [];

  useEffect(() => {
    const defaultTag =
      githubCheck?.latestRelease?.tagName ?? githubCheck?.releases[0]?.tagName ?? '';
    setSelectedTag(defaultTag);
  }, [githubCheck?.repo, githubCheck?.channel, githubCheck?.latestRelease?.tagName]);

  const selectedRelease =
    releases.find((r) => r.tagName === selectedTag) ??
    githubCheck?.latestRelease ??
    releases[0] ??
    null;

  const handleDownload = async (
    tagName: string,
    assetUrl: string,
    assetName: string,
    sha256AssetUrl: string | null
  ) => {
    setInstallingAsset(assetName);
    try {
      await onInstallAsset(tagName, assetUrl, assetName, sha256AssetUrl);
    } finally {
      setInstallingAsset(null);
    }
  };

  return (
    <div className="animate-panel-enter flex flex-col gap-4">
      {/* Locked Official Repository Header */}
      <div className="bg-surface-container-lowest border border-outline-variant rounded-xl p-5 flex flex-col gap-4">
        <div className="flex flex-wrap items-start justify-between gap-3">
          <div>
            <h2 className="font-headline text-lg font-semibold text-on-surface">
              {t(lang, 'ghTitle')}
            </h2>
            <p className="text-xs text-on-surface-variant mt-0.5">{t(lang, 'ghSubtitle')}</p>
          </div>
          <div className="flex items-center gap-2">
            <Tooltip
              text={
                lang === 'ru'
                  ? 'Проверить наличие новых релизов и свежих коммитов в официальном репозитории'
                  : 'Check for new official releases and recent commits on GitHub'
              }
            >
              <button
                type="button"
                disabled={ghLoading}
                onClick={() => void onCheckGithub()}
                className="inline-flex items-center gap-1.5 px-4 py-2 rounded-lg bg-primary text-on-primary text-sm font-semibold hover:bg-primary-container disabled:opacity-50"
              >
                <Icon name="sync" size={18} />
                <span>{ghLoading ? '...' : t(lang, 'ghCheckNow')}</span>
              </button>
            </Tooltip>

            <Tooltip
              text={
                lang === 'ru'
                  ? 'Открыть официальный репозиторий на GitHub в браузере'
                  : 'Open the official GitHub repository in your browser'
              }
            >
              <button
                type="button"
                onClick={() => void api.openExternal(repoWebUrl)}
                className="inline-flex items-center gap-1.5 px-3 py-2 rounded-lg border border-outline-variant bg-surface-container-low text-xs font-semibold text-on-surface hover:border-primary"
              >
                <Icon name="open_in_new" size={16} />
                <span>{lockedRepo.includes('git.larpcity.xyz') ? 'git.larpcity.xyz' : t(lang, 'ghOpenGithub')}</span>
              </button>
            </Tooltip>
          </div>
        </div>

        <div className="grid grid-cols-1 md:grid-cols-12 gap-3 items-center pt-3 border-t border-outline-variant">
          <div className="md:col-span-6 flex flex-wrap items-center gap-2">
            <Tooltip
              text={
                lang === 'ru'
                  ? 'Официальный репозиторий активного порта (изменение заблокировано для безопасности обновлений)'
                  : 'Official repository of the active port (locked to prevent tampering)'
              }
            >
              <span className="inline-flex items-center gap-1.5 px-3 py-1.5 rounded-lg bg-surface-container-low border border-outline-variant font-mono text-xs text-on-surface">
                <Icon name="lock" size={14} className="text-secondary" />
                <span>{lockedRepo}</span>
              </span>
            </Tooltip>
            {isAnalogPort && activePort ? (
              <div className="inline-flex items-center rounded-lg border border-outline-variant bg-surface-container-low p-0.5">
                {(['main', 'release-candidate'] as const).map((ch) => {
                  const active = (activePort.channel || 'main') === ch;
                  return (
                    <Tooltip
                      key={ch}
                      text={
                        ch === 'main'
                          ? lang === 'ru'
                            ? 'Стабильный канал LarpCity: выбирает стабильные релизы (включая v1.2.5) без -rc/-alpha/-beta'
                            : 'Stable LarpCity channel: picks stable releases (including v1.2.5), excluding -rc/-alpha/-beta'
                          : lang === 'ru'
                            ? 'Канал Release Candidate: включает предрелизы v1.2.6-rc.* для тестирования'
                            : 'Release Candidate channel: includes v1.2.6-rc.* pre-releases for testing'
                      }
                    >
                      <button
                        type="button"
                        disabled={ghLoading}
                        onClick={() => void onChangePortChannel(activePort.id, ch)}
                        className={`px-2.5 py-1 rounded-md font-mono text-xs font-semibold transition-colors disabled:opacity-50 ${
                          active
                            ? 'bg-primary text-on-primary shadow-xs'
                            : 'text-on-surface-variant hover:text-on-surface'
                        }`}
                      >
                        {ch === 'main' ? t(lang, 'ghChannelStable') : t(lang, 'ghChannelRc')}
                      </button>
                    </Tooltip>
                  );
                })}
              </div>
            ) : (
              <Tooltip
                text={
                  lang === 'ru'
                    ? 'Единственная официальная ветка обновлений данного репозитория'
                    : 'Official release branch of this repository'
                }
              >
                <span className="inline-flex items-center gap-1 px-2.5 py-1.5 rounded-lg bg-surface-container-low border border-outline-variant font-mono text-xs text-on-surface-variant">
                  <Icon name="account_tree" size={14} />
                  <span>main</span>
                </span>
              </Tooltip>
            )}
          </div>

          <Tooltip
            className="md:col-span-6 flex"
            text={
              lang === 'ru'
                ? 'При запуске лаунчер проверяет GitHub и при наличии нового релиза требует обновить сборку перед стартом игры'
                : 'On startup, checks GitHub and enforces updating when a new release is available'
            }
          >
            <label className="w-full flex items-center justify-end gap-2.5 text-xs font-medium text-on-surface">
              <span>{t(lang, 'autoUpdateToggle')}</span>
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
        </div>
      </div>

      {/* Live Download / SHA-256 / Extract Progress */}
      {downloadProgress && !downloadProgress.done && (
        <div className="bg-surface-container-lowest border border-secondary/60 rounded-xl p-4 animate-slide-down">
          <ProgressBar
            percent={downloadProgress.percent}
            label={downloadProgress.message}
            speedMbS={downloadProgress.speedMbS}
            accent="secondary"
          />
        </div>
      )}

      {/* Status Strip */}
      {githubCheck && (
        <div className="px-4 py-2.5 rounded-xl bg-surface-container-low border border-outline-variant flex flex-wrap items-center justify-between gap-2 text-xs">
          <div className="flex items-center gap-2">
            <span
              className={`w-2 h-2 rounded-full ${
                githubCheck.reachable ? 'bg-success' : 'bg-warning'
              }`}
            />
            <span className="font-mono text-on-surface">{githubCheck.repo}</span>
            <span className="text-on-surface-variant">• {githubCheck.statusMessage}</span>
          </div>
          <span className="font-mono text-on-surface-variant tabular-nums">
            {formatDate(githubCheck.checkedAt, lang)}
          </span>
        </div>
      )}

      {/* 12-Col Releases + Commits */}
      <div className="grid grid-cols-12 gap-4 items-start">
        <div className="col-span-12 lg:col-span-7 bg-surface-container-lowest border border-outline-variant rounded-xl p-5 flex flex-col gap-4">
          <div className="flex flex-wrap items-center justify-between gap-2">
            <div className="flex items-center gap-2">
              <h3 className="font-headline text-base font-semibold text-on-surface">
                {t(lang, 'ghLatestRelease')}
              </h3>
              {selectedRelease?.prerelease && (
                <span className="font-mono text-[10px] px-2 py-0.5 rounded-full bg-warning-container text-on-warning-container font-semibold">
                  {t(lang, 'ghPrereleaseBadge')}
                </span>
              )}
            </div>
            <div className="flex flex-wrap items-center gap-2">
              {releases.length > 1 ? (
                <Tooltip
                  text={
                    lang === 'ru'
                      ? 'Выберите нужную версию Windows-релиза для просмотра заметок и установки'
                      : 'Choose any Windows release version to inspect release notes and install'
                  }
                >
                  <select
                    aria-label={t(lang, 'ghSelectVersion')}
                    value={selectedRelease?.tagName ?? ''}
                    onChange={(e) => setSelectedTag(e.target.value)}
                    className="px-2.5 py-1 rounded-lg border border-outline-variant bg-surface-container-low font-mono text-xs font-semibold text-on-surface focus:outline-none focus:border-primary"
                  >
                    {releases.map((rel) => {
                      const isRec = githubCheck?.latestRelease?.tagName === rel.tagName;
                      const suffix = [
                        rel.prerelease ? 'pre' : null,
                        isRec ? (lang === 'ru' ? 'рек.' : 'latest') : null,
                      ]
                        .filter(Boolean)
                        .join(', ');
                      return (
                        <option key={rel.tagName} value={rel.tagName}>
                          {rel.tagName}
                          {suffix ? ` (${suffix})` : ''}
                        </option>
                      );
                    })}
                  </select>
                </Tooltip>
              ) : (
                selectedRelease && (
                  <span className="font-mono text-xs px-2.5 py-0.5 rounded-full bg-secondary-container text-on-secondary-container font-semibold">
                    {selectedRelease.tagName}
                  </span>
                )
              )}

              {selectedRelease && activePort && (
                <Tooltip
                  text={
                    lang === 'ru'
                      ? `Установить или обновить ${activePort.name} на выбранную версию ${selectedRelease.tagName} (автоматический выбор -FULL / -UPDATE .zip)`
                      : `Install or update ${activePort.name} to ${selectedRelease.tagName} (auto-picks -FULL / -UPDATE .zip)`
                  }
                >
                  <button
                    type="button"
                    disabled={installingAsset !== null || installingPortId !== null}
                    onClick={() => void onInstallPortTag(activePort.id, selectedRelease.tagName)}
                    className="inline-flex items-center gap-1 px-2.5 py-1 rounded-lg bg-secondary text-on-secondary text-xs font-semibold hover:opacity-90 disabled:opacity-50"
                  >
                    <Icon name="system_update" size={14} />
                    <span>
                      {installingPortId === activePort.id ? '...' : t(lang, 'ghInstallSelectedTag')}
                    </span>
                  </button>
                </Tooltip>
              )}
            </div>
          </div>

          {!selectedRelease ? (
            <div className="p-4 rounded-lg bg-surface-container-low border border-outline-variant text-sm text-on-surface-variant">
              {t(lang, 'ghNoReleaseCard')}
            </div>
          ) : (
            <div className="flex flex-col gap-3">
              <div className="flex flex-wrap items-center justify-between gap-2">
                <div className="font-headline text-base font-semibold text-on-surface">
                  {selectedRelease.name}
                </div>
                <span className="font-mono text-xs text-on-surface-variant tabular-nums">
                  {formatDate(selectedRelease.publishedAt, lang)}
                </span>
              </div>

              {selectedRelease.body && (
                <pre className="p-3 rounded-lg bg-surface-container-low border border-outline-variant text-xs font-body text-on-surface whitespace-pre-wrap max-h-52 overflow-y-auto">
                  {selectedRelease.body}
                </pre>
              )}

              <div className="flex flex-col gap-2">
                {selectedRelease.assets.length === 0 ? (
                  <div className="text-xs text-on-surface-variant">{t(lang, 'updateNoAsset')}</div>
                ) : (
                  selectedRelease.assets.map((asset) => (
                    <div
                      key={asset.name}
                      className="p-3 rounded-lg bg-surface-container-low border border-outline-variant flex flex-wrap items-center justify-between gap-2"
                    >
                      <div className="min-w-0">
                        <div className="font-mono text-xs font-medium text-on-surface truncate">
                          {asset.name}
                        </div>
                        {asset.sizeBytes > 0 && (
                          <div className="font-mono text-[11px] text-on-surface-variant tabular-nums">
                            {formatBytes(asset.sizeBytes)}
                          </div>
                        )}
                      </div>
                      <Tooltip
                        text={
                          lang === 'ru'
                            ? 'Скачать архив релиза, проверить SHA-256 и установить в папку портов'
                            : 'Download this release asset, verify SHA-256, and install to ports folder'
                        }
                      >
                        <button
                          type="button"
                          disabled={installingAsset !== null || installingPortId !== null}
                          onClick={() =>
                            void handleDownload(
                              selectedRelease.tagName,
                              asset.downloadUrl,
                              asset.name,
                              selectedRelease.sha256AssetUrl
                            )
                          }
                          className="inline-flex items-center gap-1.5 px-3 py-1.5 rounded-lg bg-primary text-on-primary text-xs font-semibold hover:bg-primary-container disabled:opacity-50"
                        >
                          <Icon name="download" size={16} />
                          <span>
                            {installingAsset === asset.name ? '...' : t(lang, 'ghDownloadInstall')}
                          </span>
                        </button>
                      </Tooltip>
                    </div>
                  ))
                )}
              </div>
            </div>
          )}
        </div>

        {/* Right: Recent Commits on main */}
        <aside className="col-span-12 lg:col-span-5 bg-surface-container-lowest border border-outline-variant rounded-xl overflow-hidden">
          <div className="px-4 py-3 bg-surface-container-low border-b border-outline-variant flex items-center justify-between">
            <h3 className="font-headline text-sm font-semibold text-on-surface">
              {t(lang, 'ghCommitsTitle')} ({githubCheck?.commits.length ?? 0})
            </h3>
            <span className="font-mono text-[11px] text-on-surface-variant">main</span>
          </div>

          {!githubCheck || githubCheck.commits.length === 0 ? (
            <div className="p-5 text-xs text-on-surface-variant">
              {lang === 'ru'
                ? 'Коммиты появятся здесь после публикации ветки main или когда API GitHub доступен.'
                : 'Commits will appear here once main has commits and GitHub API is reachable.'}
            </div>
          ) : (
            <div className="divide-y divide-outline-variant max-h-[460px] overflow-y-auto">
              {githubCheck.commits.map((c) => (
                <button
                  key={c.sha}
                  type="button"
                  onClick={() => void api.openExternal(c.htmlUrl)}
                  className="w-full text-left block px-4 py-3 hover:bg-surface-container-low/70 transition-colors"
                >
                  <div className="flex items-center justify-between gap-2">
                    <span className="font-mono text-xs font-semibold text-primary">
                      {c.shortSha}
                    </span>
                    <span className="font-mono text-[11px] text-on-surface-variant tabular-nums">
                      {formatDate(c.date, lang)}
                    </span>
                  </div>
                  <div className="text-xs font-medium text-on-surface mt-1 line-clamp-2">
                    {c.message}
                  </div>
                  <div className="text-[11px] text-on-surface-variant mt-0.5">{c.author}</div>
                </button>
              ))}
            </div>
          )}
        </aside>
      </div>
    </div>
  );
};
