import React, { useEffect, useRef, useState } from 'react';
import { createPortal } from 'react-dom';

interface TooltipProps {
  text: string;
  children: React.ReactElement;
  placement?: 'top' | 'bottom';
  className?: string;
}

/**
 * Native launcher hover tooltip rendered into document.body portal so it never
 * clips inside overflow-hidden cards, with viewport clamping & crisp animation.
 */
export const Tooltip: React.FC<TooltipProps> = ({
  text,
  children,
  placement = 'top',
  className = 'inline-flex',
}) => {
  const triggerRef = useRef<HTMLSpanElement | null>(null);
  const timerRef = useRef<number | null>(null);
  const [coords, setCoords] = useState<{ left: number; top: number; actualPlacement: 'top' | 'bottom' } | null>(null);

  const clearTimer = () => {
    if (timerRef.current !== null) {
      window.clearTimeout(timerRef.current);
      timerRef.current = null;
    }
  };

  useEffect(() => clearTimer, []);

  const show = () => {
    if (!text.trim()) return;
    clearTimer();
    timerRef.current = window.setTimeout(() => {
      const el = triggerRef.current;
      if (!el) return;
      const rect = el.getBoundingClientRect();
      const vw = window.innerWidth;
      const vh = window.innerHeight;
      const preferBottom = placement === 'bottom' || rect.top < 74;
      const actualPlacement = preferBottom && rect.bottom + 72 < vh ? 'bottom' : 'top';
      const centerX = rect.left + rect.width / 2;
      const clampedLeft = Math.max(150, Math.min(vw - 150, centerX));
      const top = actualPlacement === 'bottom' ? rect.bottom + 8 : rect.top - 8;
      setCoords({ left: clampedLeft, top, actualPlacement });
    }, 160);
  };

  const hide = () => {
    clearTimer();
    setCoords(null);
  };

  return (
    <span
      ref={triggerRef}
      className={className}
      onMouseEnter={show}
      onMouseLeave={hide}
      onMouseDown={hide}
      onFocus={show}
      onBlur={hide}
    >
      {children}
      {coords &&
        createPortal(
          <div
            role="tooltip"
            style={{
              left: `${coords.left}px`,
              top: `${coords.top}px`,
              transform:
                coords.actualPlacement === 'bottom'
                  ? 'translate(-50%, 0)'
                  : 'translate(-50%, -100%)',
            }}
            className="fixed z-[9999] pointer-events-none max-w-[290px] px-3 py-2 rounded-lg bg-surface-container-lowest border border-outline-variant shadow-xl text-xs font-body font-normal text-on-surface leading-snug animate-tooltip-pop"
          >
            {text}
          </div>,
          document.body
        )}
    </span>
  );
};
