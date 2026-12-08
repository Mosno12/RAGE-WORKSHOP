import React from 'react';
import type { ToastItem } from '../types';
import { Icon } from './Icon';

interface ToastContainerProps {
  toasts: ToastItem[];
  onDismiss: (id: string) => void;
}

const iconFor = (kind: ToastItem['kind']) => {
  switch (kind) {
    case 'success':
      return 'check_circle';
    case 'warning':
      return 'warning';
    case 'error':
      return 'error';
    default:
      return 'info';
  }
};

const styleFor = (kind: ToastItem['kind']) => {
  switch (kind) {
    case 'success':
      return 'border-success bg-surface-container-lowest text-on-surface';
    case 'warning':
      return 'border-warning bg-surface-container-lowest text-on-surface';
    case 'error':
      return 'border-error bg-surface-container-lowest text-on-surface';
    default:
      return 'border-secondary bg-surface-container-lowest text-on-surface';
  }
};

const iconColorFor = (kind: ToastItem['kind']) => {
  switch (kind) {
    case 'success':
      return 'text-success';
    case 'warning':
      return 'text-warning';
    case 'error':
      return 'text-error';
    default:
      return 'text-secondary';
  }
};

export const ToastContainer: React.FC<ToastContainerProps> = ({ toasts, onDismiss }) => {
  if (toasts.length === 0) return null;
  return (
    <div
      className="fixed bottom-5 right-5 z-50 flex flex-col gap-2 max-w-md pointer-events-none"
      aria-live="polite"
    >
      {toasts.map((toast) => (
        <div
          key={toast.id}
          className={`animate-toast-enter pointer-events-auto flex items-start gap-2.5 px-3.5 py-2.5 rounded-md border shadow-md ${styleFor(toast.kind)}`}
        >
          <Icon name={iconFor(toast.kind)} size={18} className={`mt-0.5 shrink-0 ${iconColorFor(toast.kind)}`} />
          <p className="text-sm leading-snug flex-1 break-words">{toast.message}</p>
          <button
            type="button"
            onClick={() => onDismiss(toast.id)}
            className="text-on-surface-variant hover:text-on-surface transition-colors duration-120"
            aria-label="Close"
          >
            <Icon name="close" size={16} />
          </button>
        </div>
      ))}
    </div>
  );
};
