import React, { useEffect, useState } from 'react';
import { getCurrentWindow } from '@tauri-apps/api/window';
import type { Language, PortProfile, ThemeMode } from '../types';
import { t } from '../i18n/translations';
import { Icon } from './Icon';
import { Tooltip } from './Tooltip';

interface TitleBarProps {
  lang: Language;
  theme: ThemeMode;
  activePort?: PortProfile;
  showWizardButton: boolean;
  onToggleLang: () => void;
  onToggleTheme: () => void;
  onOpenWizard: () => void;
}

export const TitleBar: React.FC<TitleBarProps> = ({
  lang,
  theme,
  activePort,
  showWizardButton,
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
        <span
          data-tauri-drag-region
          className="font-mono text-[11px] px-2 py-0.5 rounded bg-surface-container-low border border-outline-variant text-on-surface-variant tabular-nums shrink-0"
        >
          {t(lang, 'subtitle')} • {activePort?.installedVersion || 'local'}
        </span>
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
