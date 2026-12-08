import React, { useEffect, useRef, useState } from 'react';

interface ProgressBarProps {
  percent: number;
  label?: string;
  speedMbS?: number | null;
  accent?: 'primary' | 'secondary';
  compact?: boolean;
}

/**
 * Smooth progress bar using requestAnimationFrame with easeOutCubic interpolation
 * and tabular-nums percentages, honoring prefers-reduced-motion.
 */
export const ProgressBar: React.FC<ProgressBarProps> = ({
  percent,
  label,
  speedMbS,
  accent = 'secondary',
  compact = false,
}) => {
  const clamped = Math.max(0, Math.min(100, Number.isFinite(percent) ? percent : 0));
  const [display, setDisplay] = useState(clamped);
  const currentRef = useRef(clamped);

  useEffect(() => {
    const prefersReduced =
      typeof window !== 'undefined' &&
      window.matchMedia('(prefers-reduced-motion: reduce)').matches;
    if (prefersReduced) {
      currentRef.current = clamped;
      setDisplay(clamped);
      return;
    }

    const startVal = currentRef.current;
    const delta = clamped - startVal;
    if (Math.abs(delta) < 0.05) {
      currentRef.current = clamped;
      setDisplay(clamped);
      return;
    }

    const duration = 260;
    const startTime = performance.now();
    let raf = 0;

    const tick = (now: number) => {
      const t = Math.min(1, (now - startTime) / duration);
      const eased = 1 - Math.pow(1 - t, 3); // easeOutCubic
      const next = startVal + delta * eased;
      currentRef.current = next;
      setDisplay(next);
      if (t < 1) {
        raf = requestAnimationFrame(tick);
      }
    };

    raf = requestAnimationFrame(tick);
    return () => cancelAnimationFrame(raf);
  }, [clamped]);

  const barBg = accent === 'primary' ? 'bg-primary' : 'bg-secondary';

  return (
    <div className="w-full flex flex-col gap-1">
      {(label || speedMbS != null) && (
        <div className="flex items-center justify-between gap-2 text-xs">
          <span className="text-on-surface-variant truncate">{label ?? ''}</span>
          <div className="flex items-center gap-2 font-mono tabular-nums text-on-surface shrink-0">
            {speedMbS != null && speedMbS > 0 && (
              <span className="text-secondary">{speedMbS.toFixed(1)} MB/s</span>
            )}
            <span>{Math.round(display)}%</span>
          </div>
        </div>
      )}
      <div
        className={`w-full ${compact ? 'h-1.5' : 'h-2'} rounded-full bg-surface-container-high overflow-hidden border border-outline-variant/40`}
        role="progressbar"
        aria-valuenow={Math.round(display)}
        aria-valuemin={0}
        aria-valuemax={100}
      >
        <div
          className={`h-full rounded-full ${barBg}`}
          style={{ width: `${display.toFixed(2)}%` }}
        />
      </div>
    </div>
  );
};
