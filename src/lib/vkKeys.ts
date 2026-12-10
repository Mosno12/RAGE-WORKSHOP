import type { Language } from '../types';

export interface VkKeyOption {
  hex: string;
  labelRu: string;
  labelEn: string;
}

export const DEFAULT_OPTISCALER_VK = '0x24'; // VK_HOME

export const OPTISCALER_VK_OPTIONS: VkKeyOption[] = [
  { hex: '0x24', labelRu: 'Home (по умолч. ★)', labelEn: 'Home (default ★)' },
  { hex: '0x2D', labelRu: 'Insert', labelEn: 'Insert' },
  { hex: '0x77', labelRu: 'F8', labelEn: 'F8' },
  { hex: '0x78', labelRu: 'F9', labelEn: 'F9' },
  { hex: '0x7A', labelRu: 'F11', labelEn: 'F11' },
  { hex: '0x21', labelRu: 'PageUp', labelEn: 'PageUp' },
  { hex: '0x22', labelRu: 'PageDown', labelEn: 'PageDown' },
  { hex: '0x13', labelRu: 'Pause', labelEn: 'Pause' },
  { hex: '0x91', labelRu: 'ScrollLock', labelEn: 'ScrollLock' },
  { hex: '0x08', labelRu: 'Backspace', labelEn: 'Backspace' },
  { hex: '0x23', labelRu: 'End (откл. FGShortcut)', labelEn: 'End (disables FGShortcut)' },
  { hex: '-1', labelRu: 'Отключить (-1)', labelEn: 'Disabled (-1)' },
];

const EXTRA_VK_NAMES: Record<string, string> = {
  '0x24': 'Home',
  '0x2D': 'Insert',
  '0x23': 'End',
  '0x21': 'PageUp',
  '0x22': 'PageDown',
  '0x13': 'Pause',
  '0x91': 'ScrollLock',
  '0x08': 'Backspace',
  '0x2E': 'Delete',
  '0x09': 'Tab',
  '0xC0': '` (Tilde)',
  '0x70': 'F1',
  '0x71': 'F2',
  '0x72': 'F3',
  '0x73': 'F4',
  '0x74': 'F5',
  '0x75': 'F6',
  '0x76': 'F7',
  '0x77': 'F8',
  '0x78': 'F9',
  '0x79': 'F10',
  '0x7A': 'F11',
  '0x7B': 'F12',
  '0x6A': 'Num *',
  '0x6B': 'Num +',
  '0x6D': 'Num -',
  '0x6F': 'Num /',
};

export function normalizeVkHex(raw: string | null | undefined): string {
  const t = (raw ?? '').trim();
  if (!t || t.toLowerCase() === 'auto') return DEFAULT_OPTISCALER_VK;
  if (t === '-1' || t.toLowerCase() === 'off' || t.toLowerCase() === 'disabled') return '-1';
  if (t.toLowerCase().startsWith('0x')) {
    const n = Number.parseInt(t.slice(2), 16);
    if (Number.isFinite(n) && n > 0 && n <= 0xff) {
      return `0x${n.toString(16).toUpperCase().padStart(2, '0')}`;
    }
  }
  const dec = Number.parseInt(t, 10);
  if (Number.isFinite(dec) && dec > 0 && dec <= 0xff) {
    return `0x${dec.toString(16).toUpperCase().padStart(2, '0')}`;
  }
  return DEFAULT_OPTISCALER_VK;
}

export function formatVkKeyName(raw: string | null | undefined, lang: Language): string {
  const norm = normalizeVkHex(raw);
  if (norm === '-1') return lang === 'ru' ? 'Отключено' : 'Disabled';
  if (EXTRA_VK_NAMES[norm]) return EXTRA_VK_NAMES[norm];
  const n = Number.parseInt(norm.slice(2), 16);
  if (n >= 0x30 && n <= 0x39) return String.fromCharCode(n);
  if (n >= 0x41 && n <= 0x5a) return String.fromCharCode(n);
  if (n >= 0x60 && n <= 0x69) return `Num ${n - 0x60}`;
  return norm;
}

const CODE_TO_VK: Record<string, number> = {
  Home: 0x24,
  Insert: 0x2d,
  End: 0x23,
  PageUp: 0x21,
  PageDown: 0x22,
  Pause: 0x13,
  ScrollLock: 0x91,
  Backspace: 0x08,
  Delete: 0x2e,
  Tab: 0x09,
  Backquote: 0xc0,
  F1: 0x70,
  F2: 0x71,
  F3: 0x72,
  F4: 0x73,
  F5: 0x74,
  F6: 0x75,
  F7: 0x76,
  F8: 0x77,
  F9: 0x78,
  F10: 0x79,
  F11: 0x7a,
  F12: 0x7b,
  NumpadMultiply: 0x6a,
  NumpadAdd: 0x6b,
  NumpadSubtract: 0x6d,
  NumpadDivide: 0x6f,
};

/** Maps a DOM KeyboardEvent to a canonical Windows VK hex string (or null for modifiers/Escape). */
export function keyboardEventToVkHex(e: KeyboardEvent): string | null {
  if (
    e.key === 'Escape' ||
    e.key === 'Shift' ||
    e.key === 'Control' ||
    e.key === 'Alt' ||
    e.key === 'Meta'
  ) {
    return null;
  }
  if (CODE_TO_VK[e.code] !== undefined) {
    return `0x${CODE_TO_VK[e.code].toString(16).toUpperCase().padStart(2, '0')}`;
  }
  if (/^Numpad[0-9]$/.test(e.code)) {
    const d = Number(e.code.slice(6));
    return `0x${(0x60 + d).toString(16).toUpperCase().padStart(2, '0')}`;
  }
  if (/^Key[A-Z]$/.test(e.code)) {
    const ch = e.code.charCodeAt(3);
    return `0x${ch.toString(16).toUpperCase().padStart(2, '0')}`;
  }
  if (/^Digit[0-9]$/.test(e.code)) {
    const ch = e.code.charCodeAt(5);
    return `0x${ch.toString(16).toUpperCase().padStart(2, '0')}`;
  }
  const kc = e.keyCode;
  if (kc > 0 && kc <= 0xff) {
    return `0x${kc.toString(16).toUpperCase().padStart(2, '0')}`;
  }
  return null;
}
