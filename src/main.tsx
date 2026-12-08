import React from 'react';
import ReactDOM from 'react-dom/client';
import './styles/theme.css';
import App from './App';

// =========================================================================
// Native Desktop Launcher Lockdown — Block All Browser Behavior
// =========================================================================
window.addEventListener(
  'contextmenu',
  (e) => {
    e.preventDefault();
  },
  { capture: true }
);

window.addEventListener(
  'keydown',
  (e) => {
    const key = e.key.toLowerCase();
    const ctrl = e.ctrlKey || e.metaKey;
    const blockedFunction = e.key === 'F5' || e.key === 'F12' || e.key === 'F3' || e.key === 'F7';
    const blockedCtrl =
      ctrl &&
      (key === 'r' ||
        key === 'p' ||
        key === 's' ||
        key === 'u' ||
        key === 'f' ||
        key === 'g' ||
        key === 'j' ||
        key === 'h' ||
        key === '+' ||
        key === '-' ||
        key === '=' ||
        key === '0');
    const blockedDevTools = ctrl && e.shiftKey && (key === 'i' || key === 'j' || key === 'c');
    const blockedNav = e.altKey && (e.key === 'ArrowLeft' || e.key === 'ArrowRight');

    if (blockedFunction || blockedCtrl || blockedDevTools || blockedNav) {
      e.preventDefault();
      e.stopPropagation();
    }
  },
  { capture: true }
);

window.addEventListener('dragover', (e) => e.preventDefault(), { capture: true });
window.addEventListener('drop', (e) => e.preventDefault(), { capture: true });
window.addEventListener(
  'auxclick',
  (e) => {
    if (e.button === 1) e.preventDefault();
  },
  { capture: true }
);

ReactDOM.createRoot(document.getElementById('root') as HTMLElement).render(
  <React.StrictMode>
    <App />
  </React.StrictMode>
);
