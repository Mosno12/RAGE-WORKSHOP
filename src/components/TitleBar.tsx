import React, { useEffect, useState } from 'react';
import { getCurrentWindow } from '@tauri-apps/api/window';
import type { GithubCheckResponse, Language, PortProfile, ThemeMode } from '../types';
import { t } from '../i18n/translations';
import { Icon } from './Icon';
import { Tooltip } from './Tooltip';

interface TitleBarProps {
  lang: Language;
  theme: ThemeMode;
  activePort?: PortProfile;
  githubCheck?: GithubCheckResponse | null;
  installingPortId?: string | null;
  showWizardButton: boolean;
  onSwitchPortVersion?: (tagName: string) => void;
  onToggleLang: () => void;
  onToggleTheme: () => void;
  onOpenWizard: () => void;
}

export const TitleBar: React.FC<TitleBarProps> = ({
  lang,
  theme,
  activePort,
  githubCheck,
  installingPortId,
  showWizardButton,
  onSwitchPortVersion,
  onToggleLang,
  onToggleTheme,
  onOpenWizard,
}) => {
  const [maximized, setMaximized] = useState(false);

  useEffect(() => {
    const win = getCurrentWindow();
    void win.isMaximized().then(setMaximized).catch(() => {});
  }, []);

  const handleMinimize = () => {
    void getCurrentWindow().minimize();
  };

  const handleMaximize = async () => {
    const win = getCurrentWindow();
    await win.toggleMaximize();
    setMaximized(await win.isMaximized());
  };

  const handleClose = () => {
    void getCurrentWindow().close();
  };

  return (
    <div
      data-tauri-drag-region
      className="h-10 shrink-0 bg-surface-container-lowest border-b border-outline-variant flex items-center justify-between px-3 select-none z-40"
    >
      {/* Draggable Brand Region */}
      <div data-tauri-drag-region className="flex items-center gap-2.5 min-w-0 flex-1 h-full">
        <span
          data-tauri-drag-region
          className="inline-flex items-center justify-center w-6 h-6 rounded bg-primary text-on-primary shrink-0"
        >
          <Icon name="sports_esports" size={15} filled />
        </span>
        <span
          data-tauri-drag-region
          className="font-headline text-sm font-bold text-on-surface tracking-tight truncate"
        >
          {t(lang, 'brand')}
        </span>
        {/* Interactive Non-Drag Port Version Pill */}
        <div
          className="flex items-center gap-1 shrink-0"
          onMouseDown={(e) => e.stopPropagation()}
        >
          <span
            data-tauri-drag-region
            className="font-mono text-[11px] text-on-surface-variant hidden sm:inline"
          >
            {t(lang, 'subtitle')} •
          </span>
          {githubCheck && githubCheck.releases.length > 0 && onSwitchPortVersion ? (
            <Tooltip
              placement="bottom"
              text={
                lang === 'ru'
                  ? `Быстрое переключение версии порта (${activePort?.name ?? ''}) в 1 клик`
                  : `Quick 1-click port version switcher (${activePort?.name ?? ''})`
              }
            >
              <select
                aria-label={lang === 'ru' ? 'Версия порта' : 'Port version'}
                disabled={installingPortId !== null && installingPortId !== undefined}
                value={
                  githubCheck.releases.find(
                    (r) =>
                      r.tagName.replace(/^[vV]+/, '').toLowerCase() ===
                      (activePort?.installedVersion ?? '').replace(/^[vV]+/, '').toLowerCase()
                  )?.tagName ?? activePort?.installedVersion ?? ''
                }
                onChange={(e) => {
                  const tag = e.target.value;
                  if (tag && tag !== activePort?.installedVersion) {
                    onSwitchPortVersion(tag);
                  }
                }}
                className="font-mono text-[11px] px-2 py-0.5 rounded bg-surface-container-low border border-outline-variant text-on-surface hover:border-primary focus:outline-none focus:border-primary tabular-nums cursor-pointer disabled:opacity-50 max-w-[175px]"
              >
                {!githubCheck.releases.some(
                  (r) =>
                    r.tagName.replace(/^[vV]+/, '').toLowerCase() ===
                    (activePort?.installedVersion ?? '').replace(/^[vV]+/, '').toLowerCase()
                ) && (
                  <option value={activePort?.installedVersion || 'local'}>
                    {activePort?.installedVersion || 'local'}
                  </option>
                )}
                {githubCheck.releases.map((rel) => {
                  const isLatest = githubCheck.latestRelease?.tagName === rel.tagName;
                  const isPinned =
                    activePort?.pinnedVersion &&
                    activePort.pinnedVersion.replace(/^[vV]+/, '').toLowerCase() ===
                      rel.tagName.replace(/^[vV]+/, '').toLowerCase();
                  return (
                    <option key={rel.tagName} value={rel.tagName}>
                      {rel.tagName}
                      {isPinned ? ' 📌' : isLatest ? ' ★' : rel.prerelease ? ' (pre)' : ''}
                    </option>
                  );
                })}
              </select>
            </Tooltip>
          ) : (
            <span className="font-mono text-[11px] px-2 py-0.5 rounded bg-surface-container-low border border-outline-variant text-on-surface-variant tabular-nums shrink-0">
              {activePort?.installedVersion || 'local'}
            </span>
          )}
        </div>
      </div>

      {/* Controls (Non-Draggable) */}
      <div className="flex items-center gap-1.5 shrink-0">
        {showWizardButton && (
          <Tooltip
            placement="bottom"
            text={
              lang === 'ru'
                ? 'Открыть 3-шаговый мастер настройки путей, хранилища и диагностики'
                : 'Open the 3-step setup wizard for paths, storage, and diagnostics'
            }
          >
            <button
              type="button"
              onClick={onOpenWizard}
              className="inline-flex items-center gap-1 px-2 py-1 rounded border border-outline-variant bg-surface-container-low text-xs font-semibold text-on-surface-variant hover:text-on-surface hover:bg-surface-container transition-colors"
            >
              <Icon name="tune" size={14} />
              <span className="hidden sm:inline">{t(lang, 'setupWizard')}</span>
            </button>
          </Tooltip>
        )}

        <Tooltip
          placement="bottom"
          text={
            lang === 'ru'
              ? 'Переключить язык интерфейса (Русский / English)'
              : 'Switch interface language (Russian / English)'
          }
        >
          <button
            type="button"
            onClick={onToggleLang}
            className="inline-flex items-center gap-1 px-2 py-1 rounded border border-outline-variant bg-surface-container-low text-xs font-semibold text-on-surface hover:bg-surface-container transition-colors"
          >
            <Icon name="translate" size={14} />
            <span className="font-mono">{lang.toUpperCase()}</span>
          </button>
        </Tooltip>

        <Tooltip
          placement="bottom"
          text={
            lang === 'ru'
              ? 'Мгновенно переключить светлую и чёрную тему лаунчера'
              : 'Instantly switch between Light and Dark launcher themes'
          }
        >
          <button
            type="button"
            onClick={onToggleTheme}
            className="inline-flex items-center gap-1 px-2 py-1 rounded border border-outline-variant bg-surface-container-low text-xs font-semibold text-on-surface hover:bg-surface-container transition-colors"
          >
            <Icon name={theme === 'dark' ? 'light_mode' : 'dark_mode'} size={14} />
            <span className="hidden sm:inline">
              {theme === 'dark' ? t(lang, 'themeDark') : t(lang, 'themeLight')}
            </span>
          </button>
        </Tooltip>

        <span className="h-4 w-px bg-outline-variant mx-1" aria-hidden="true" />

        {/* Native Window Controls */}
        <Tooltip placement="bottom" text={lang === 'ru' ? 'Свернуть окно' : 'Minimize window'}>
          <button
            type="button"
            onClick={handleMinimize}
            aria-label="Minimize"
            className="w-8 h-7 rounded flex items-center justify-center text-on-surface-variant hover:text-on-surface hover:bg-surface-container transition-colors"
          >
            <Icon name="remove" size={17} />
          </button>
        </Tooltip>

        <Tooltip
          placement="bottom"
          text={
            maximized
              ? lang === 'ru'
                ? 'Восстановить размер окна'
                : 'Restore window size'
              : lang === 'ru'
                ? 'Развернуть на весь экран'
                : 'Maximize window'
          }
        >
          <button
            type="button"
            onClick={() => void handleMaximize()}
            aria-label="Maximize"
            className="w-8 h-7 rounded flex items-center justify-center text-on-surface-variant hover:text-on-surface hover:bg-surface-container transition-colors"
          >
            <Icon name={maximized ? 'filter_none' : 'crop_square'} size={15} />
          </button>
        </Tooltip>

        <Tooltip placement="bottom" text={lang === 'ru' ? 'Закрыть RAGE Workshop' : 'Close RAGE Workshop'}>
          <button
            type="button"
            onClick={handleClose}
            aria-label="Close"
            className="w-8 h-7 rounded flex items-center justify-center text-on-surface-variant hover:bg-error hover:text-white transition-colors"
          >
            <Icon name="close" size={17} />
          </button>
        </Tooltip>
      </div>
    </div>
  );
};
