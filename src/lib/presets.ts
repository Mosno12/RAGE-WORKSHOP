import type { ConsoleModel, Language, LaunchOptions, LaunchPresetInfo } from '../types';

export interface PresetCategoryMeta {
  id: string;
  groupRu: string;
  groupEn: string;
  pillRu: string;
  pillEn: string;
}

export const PRESET_CATEGORIES: PresetCategoryMeta[] = [
  {
    id: 'stock',
    groupRu: 'Сток и F10',
    groupEn: 'Stock & F10',
    pillRu: 'Сток / F10',
    pillEn: 'Stock / F10',
  },
  {
    id: 'fps',
    groupRu: 'Баланс / FPS',
    groupEn: 'Balanced / FPS',
    pillRu: 'FPS',
    pillEn: 'FPS',
  },
  {
    id: 'optiscaler',
    groupRu: 'OptiScaler + Streamline + XeFG',
    groupEn: 'OptiScaler + Streamline + XeFG',
    pillRu: 'OptiScaler + XeFG',
    pillEn: 'OptiScaler + XeFG',
  },
  {
    id: 'boost',
    groupRu: 'Бусты FPS / Latency / Чёткость',
    groupEn: 'FPS / Latency / Clarity Boosts',
    pillRu: 'Бусты',
    pillEn: 'Boosts',
  },
  {
    id: 'dlss',
    groupRu: 'NVIDIA DLSS и MFG',
    groupEn: 'NVIDIA DLSS & MFG',
    pillRu: 'NVIDIA DLSS',
    pillEn: 'NVIDIA DLSS',
  },
  {
    id: 'fsr',
    groupRu: 'AMD / Intel / Универсальные',
    groupEn: 'AMD / Intel / Universal',
    pillRu: 'AMD / Унив.',
    pillEn: 'AMD / Univ.',
  },
  {
    id: 'visual',
    groupRu: 'Качество / 1440p',
    groupEn: 'Quality / 1440p',
    pillRu: '1440p',
    pillEn: '1440p',
  },
  {
    id: 'low_vram',
    groupRu: 'Мало VRAM',
    groupEn: 'Low VRAM',
    pillRu: 'Мало VRAM',
    pillEn: 'Low VRAM',
  },
  {
    id: 'maintenance',
    groupRu: 'Обслуживание и шейдеры',
    groupEn: 'Maintenance',
    pillRu: 'Шейдеры',
    pillEn: 'Shaders',
  },
];

export function adjustBudgetForConsole(
  budget: number | null,
  consoleModel: ConsoleModel,
  frameGen: string,
  resolution: string,
  primaryGpuVramMib = 0
): number | null {
  if (budget === null) return null;

  const heavy =
    (frameGen !== '' && frameGen !== 'off') ||
    resolution === '2560x1440' ||
    resolution === '3440x1440' ||
    resolution === '3840x2160' ||
    resolution === '5120x1440';

  let adjusted = budget;
  if (consoleModel === 'series-x' && adjusted === 2816) {
    adjusted = 3840;
  } else if (consoleModel === 'series-s' && (adjusted === 3328 || adjusted === 3456)) {
    adjusted = 3840;
  }
  void heavy;

  // Prevent TileHeap boot crashes on 6 GB class discrete GPUs if a manual budget dips too low.
  if (primaryGpuVramMib >= 5000 && primaryGpuVramMib < 7600 && adjusted < 2432) {
    adjusted = 2432;
  }

  return adjusted;
}

export function applyPresetToOptions(
  prev: LaunchOptions,
  preset: LaunchPresetInfo,
  primaryGpuVramMib: number
): LaunchOptions {
  const nextConsole: ConsoleModel = preset.preferredConsole ?? prev.console;
  const nextBudget = adjustBudgetForConsole(
    preset.options.streamBudgetMb,
    nextConsole,
    preset.options.frameGen,
    preset.options.resolution,
    primaryGpuVramMib
  );

  return {
    ...preset.options,
    presetId: preset.id,
    console: nextConsole,
    streamBudgetMb: nextBudget,
    controls: prev.controls,
    devLog: prev.devLog,
    hiresSleep: prev.hiresSleep,
    preloadThreads: prev.preloadThreads,
    mfgUnlocker: preset.options.mfgUnlocker,
    noTearing: prev.noTearing,
    shaderCompileMode: prev.shaderCompileMode || preset.options.shaderCompileMode || 'precompile_all',
    optiscalerShortcutKey: prev.optiscalerShortcutKey || preset.options.optiscalerShortcutKey || '0x24',
    optiscalerManualInputPolling:
      prev.optiscalerManualInputPolling ?? preset.options.optiscalerManualInputPolling ?? true,
    autoApplyGraphicsProfile:
      prev.autoApplyGraphicsProfile ?? preset.options.autoApplyGraphicsProfile ?? false,
  };
}

export function groupPresetsByCategory(
  presets: LaunchPresetInfo[]
): { meta: PresetCategoryMeta; items: LaunchPresetInfo[] }[] {
  const knownIds = new Set(PRESET_CATEGORIES.map((c) => c.id));
  const grouped: { meta: PresetCategoryMeta; items: LaunchPresetInfo[] }[] = [];

  for (const meta of PRESET_CATEGORIES) {
    const items = presets.filter((p) => p.category === meta.id);
    if (items.length > 0) {
      grouped.push({ meta, items });
    }
  }

  const other = presets.filter((p) => !knownIds.has(p.category));
  if (other.length > 0) {
    grouped.push({
      meta: {
        id: 'other',
        groupRu: 'Другие',
        groupEn: 'Other',
        pillRu: 'Другие',
        pillEn: 'Other',
      },
      items: other,
    });
  }

  return grouped;
}

export function formatCompactCount(count: number): string {
  if (!Number.isFinite(count) || count <= 0) return '0';
  if (count >= 1000) {
    return `${(count / 1000).toFixed(count >= 10000 ? 1 : 2)}k`;
  }
  return String(Math.round(count));
}

export function getCompilePhaseLabel(phase: string, lang: Language): string {
  switch (phase) {
    case 'compiling':
      return lang === 'ru' ? 'Компиляция' : 'Compiling';
    case 'flushing':
      return lang === 'ru' ? 'Запись кэша' : 'Flushing';
    case 'packing':
      return lang === 'ru' ? 'Упаковка' : 'Packing';
    case 'done':
      return lang === 'ru' ? 'Готово' : 'Done';
    case 'cancelled':
      return lang === 'ru' ? 'Отменено' : 'Cancelled';
    case 'error':
      return lang === 'ru' ? 'Ошибка' : 'Error';
    default:
      return lang === 'ru' ? 'Компиляция' : 'Compiling';
  }
}
