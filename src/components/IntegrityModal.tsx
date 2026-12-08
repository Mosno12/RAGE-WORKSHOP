import React from 'react';
import type { IntegrityReport, Language } from '../types';
import { formatDate } from '../lib/api';
import { t } from '../i18n/translations';
import { Icon } from './Icon';

interface IntegrityModalProps {
  lang: Language;
  report: IntegrityReport | null;
  checking: boolean;
  onRerun: () => void;
  onClose: () => void;
}

export const IntegrityModal: React.FC<IntegrityModalProps> = ({
  lang,
  report,
  checking,
  onRerun,
  onClose,
}) => {
  if (!report) return null;

  return (
    <div
      className="fixed inset-0 top-10 z-50 bg-black/55 backdrop-blur-sm flex items-center justify-center p-4 animate-modal-backdrop"
      role="dialog"
      aria-modal="true"
      onClick={onClose}
    >
      <div
        className="w-full max-w-2xl bg-surface-container-lowest border border-outline-variant rounded-xl shadow-2xl overflow-hidden animate-modal-pop"
        onClick={(e) => e.stopPropagation()}
      >
        <div className="px-5 py-4 bg-surface-container-low border-b border-outline-variant flex items-center justify-between gap-3">
          <div className="flex items-center gap-2.5">
            <Icon
              name={report.allOk ? 'verified_user' : 'warning'}
              size={22}
              className={report.allOk ? 'text-success' : 'text-warning'}
              filled
            />
            <div>
              <h2 className="font-headline text-base font-semibold text-on-surface">
                {t(lang, 'integrityTitle')}
              </h2>
              <div className="font-mono text-[11px] text-on-surface-variant tabular-nums">
                {formatDate(report.checkedAt, lang)}
              </div>
            </div>
          </div>
          <button
            type="button"
            onClick={onClose}
            className="p-1.5 rounded-lg text-on-surface-variant hover:text-on-surface hover:bg-surface-container"
          >
            <Icon name="close" size={20} />
          </button>
        </div>

        <div className="p-5 flex flex-col gap-2.5 max-h-[65vh] overflow-y-auto">
          {report.items.map((item) => {
            const badgeCls =
              item.severity === 'ok'
                ? 'bg-success-container text-on-success-container'
                : item.severity === 'warn'
                  ? 'bg-warning-container text-on-warning-container'
                  : 'bg-error-container text-on-error-container';
            const badgeText =
              item.severity === 'ok' ? 'OK' : item.severity === 'warn' ? 'WARN' : 'ERROR';
            return (
              <div
                key={item.id}
                className="p-3 rounded-lg bg-surface-container-low border border-outline-variant flex items-start justify-between gap-3"
              >
                <div className="min-w-0">
                  <div className="text-sm font-semibold text-on-surface">
                    {lang === 'ru' ? item.labelRu : item.labelEn}
                  </div>
                  <div className="font-mono text-xs text-on-surface-variant break-all mt-0.5">
                    {item.detail}
                  </div>
                </div>
                <span className={`px-2 py-0.5 rounded-full text-[11px] font-mono font-semibold shrink-0 ${badgeCls}`}>
                  {badgeText}
                </span>
              </div>
            );
          })}
        </div>

        <div className="px-5 py-3.5 bg-surface-container-low border-t border-outline-variant flex items-center justify-end gap-2">
          <button
            type="button"
            disabled={checking}
            onClick={onRerun}
            className="inline-flex items-center gap-1.5 px-3.5 py-1.5 rounded-lg border border-outline-variant bg-surface-container-lowest text-sm font-semibold text-on-surface hover:bg-surface-container disabled:opacity-50"
          >
            <Icon name="refresh" size={16} />
            <span>{t(lang, 'refresh')}</span>
          </button>
          <button
            type="button"
            onClick={onClose}
            className="px-4 py-1.5 rounded-lg bg-primary text-on-primary text-sm font-semibold hover:bg-primary-container"
          >
            {t(lang, 'close')}
          </button>
        </div>
      </div>
    </div>
  );
};
