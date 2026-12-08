import React from 'react';

interface IconProps {
  name: string;
  size?: number;
  filled?: boolean;
  className?: string;
}

export const Icon: React.FC<IconProps> = ({ name, size = 20, filled = false, className = '' }) => (
  <span
    aria-hidden="true"
    className={`material-symbols-outlined ${filled ? 'filled' : ''} ${className}`}
    style={{ fontSize: `${size}px`, width: `${size}px`, height: `${size}px` }}
  >
    {name}
  </span>
);
