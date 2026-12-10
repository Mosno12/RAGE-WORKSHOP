import React, { useCallback, useEffect, useMemo, useRef, useState } from 'react';
import type {
  CacheStatus,
  IniEntry,
  LauncherConfig,
  LaunchOptions,
  LaunchPresetInfo,
  LogFileInfo,
  NvProfileStatus,
  ProcessStatus,
  SettingsIniDoc,
  SettingsXmlDoc,
  SystemDiagnostics,
  TaskProgressEvent,
  UnifiedGraphicsDoc,
  XmlParam,
} from '../types';
import { api, formatBytes, formatDate } from '../lib/api';
import {
  adjustBudgetForConsole,
  applyPresetToOptions,
  getCompilePhaseLabel,
  PRESET_CATEGORIES,
} from '../lib/presets';
import {
  DEFAULT_OPTISCALER_VK,
  formatVkKeyName,
  keyboardEventToVkHex,
  normalizeVkHex,
  OPTISCALER_VK_OPTIONS,
} from '../lib/vkKeys';
import {
  GRAPHICS_EDITOR_CATEGORIES,
  UNIFIED_GRAPHICS_PROFILES,
  type GraphicsFieldSpec,
} from '../lib/graphicsSchema';
import { t } from '../i18n/translations';
import { Icon } from '../components/Icon';
import { ProgressBar } from '../components/ProgressBar';
import { Tooltip } from '../components/Tooltip';

interface ConfigsTabProps {
  config: LauncherConfig;
  presets: LaunchPresetInfo[];
  diagnostics: SystemDiagnostics | null;
  cacheStatus: CacheStatus | null;
  processStatus: ProcessStatus;
  compileProgress: TaskProgressEvent | null;
  liveLogs: string[];
  onClearLiveLogs: () => void;
  onUpdateConfig: (next: LauncherConfig) => Promise<void>;
  onCompileAllShaders: () => void;
  onCancelShaderCompile: () => void;
  onDismissCompileProgress: () => void;
  onToggleDevLog: (enabled: boolean) => void;
  registerFlushLaunchDraft?: (fn: (() => void) | null) => void;
  onNotify: (kind: 'info' | 'success' | 'warning' | 'error', msg: string) => void;
}

type SubTab = 'launch' | 'graphics' | 'xml' | 'ini' | 'tools';

const RESOLUTION_OPTIONS: { value: string; label: string }[] = [
  { value: '1280x720', label: '1280×720' },
  { value: '1664x936', label: '1664×936' },
  { value: '1920x1080', label: '1920×1080' },
  { value: '2560x1440', label: '2560×1440' },
  { value: '3440x1440', label: '3440×1440 (21:9 UW)' },
  { value: '3840x2160', label: '3840×2160 (4K)' },
  { value: '5120x1440', label: '5120×1440 (32:9 SUW)' },
];

const XML_PROFILES = ['stock', 'low', 'medium', 'high', 'ultra'] as const;

const KEY_XML_KEYS = new Set([
  'grassLod',
  'smallCullThreshold',
  'rtDynamicShadows',
  'rtLODLightShadows',
  'shadowLongShadows',
  'shadowParticleShadows',
  'ssroSampleCount',
  'waterReflectionResX',
  'waterReflectionSSR',
  'directionalScreenSpaceShadowQuality',
  'worldHeightShadowQuality',
  'treeTessellationEnabled',
  'maxTexUpgradesPerFrame',
  'vehicleHDCount',
]);

const XML_META: Record<string, { ru: string; en: string; tipRu: string; tipEn: string }> = {
  grassLod: {
    ru: 'Дальность травы (Grass LOD)',
    en: 'Grass LOD',
    tipRu: 'Дальность и плотность растительности. Понижение (0.45–0.65) ощутимо повышает FPS на природе и в парках.',
    tipEn: 'Foliage distance & density. Lowering (0.45–0.65) boosts FPS around vegetation.',
  },
  smallCullThreshold: {
    ru: 'Отсечение мелких объектов (Small Cull)',
    en: 'Small Cull Threshold',
    tipRu: 'Порог отсечения мелкого декора на расстоянии. Более высокие значения (1.2–1.5) снижают число draw-вызовов CPU.',
    tipEn: 'Distance culling threshold for tiny props. Higher values (1.2–1.5) cut CPU draw calls.',
  },
  rtDynamicShadows: {
    ru: 'RT динамические тени',
    en: 'RT Dynamic Shadows',
    tipRu: 'Трассировка лучей для динамических теней. Отключение заметно снижает нагрузку на GPU и VRAM.',
    tipEn: 'Ray-traced dynamic shadows. Disabling noticeably frees GPU & VRAM.',
  },
  rtLODLightShadows: {
    ru: 'RT тени дальних источников света',
    en: 'RT Distant Light Shadows',
    tipRu: 'Тени с трассировкой лучей от удалённых фонарей и фар. Отключение ускоряет ночные сцены.',
    tipEn: 'Ray-traced shadows from distant lights. Disabling improves night FPS.',
  },
  shadowLongShadows: {
    ru: 'Длинные тени (Long Shadows)',
    en: 'Long Shadows',
    tipRu: 'Протяжённые тени на закате и рассвете. Увеличивает стоимость прохода теней.',
    tipEn: 'Extended shadows during sunrise/sunset. Adds shadow-pass GPU cost.',
  },
  shadowParticleShadows: {
    ru: 'Тени от частиц (Particle Shadows)',
    en: 'Particle Shadows',
    tipRu: 'Отбрасывание теней от дыма и эффектов частиц. Отключение экономит GPU в экшн-сценах.',
    tipEn: 'Shadows cast by smoke and particle effects. Disabling saves GPU in heavy effects.',
  },
  ssroSampleCount: {
    ru: 'Сэмплы экранных отражений (SSRO)',
    en: 'SSRO Sample Count',
    tipRu: 'Число выборок трассировки экранных отражений (1 — быстрее, 3–4 — чище отражения).',
    tipEn: 'Screen-space reflection sample count (1 for speed, 3–4 for cleaner reflections).',
  },
  waterReflectionResX: {
    ru: 'Ширина буфера отражений воды',
    en: 'Water Reflection Res X',
    tipRu: 'Горизонтальное разрешение карты отражений воды (256 — Low, 512 — Stock/Med, 1024 — High/Ultra).',
    tipEn: 'Horizontal water reflection buffer resolution (256 Low, 512 Stock/Med, 1024 High/Ultra).',
  },
  waterReflectionResY: {
    ru: 'Высота буфера отражений воды',
    en: 'Water Reflection Res Y',
    tipRu: 'Вертикальное разрешение карты отражений воды (128 — Low, 256 — Stock/Med, 512 — High/Ultra).',
    tipEn: 'Vertical water reflection buffer resolution (128 Low, 256 Stock/Med, 512 High/Ultra).',
  },
  waterReflectionSSR: {
    ru: 'Отражения на воде (Water SSR)',
    en: 'Water SSR Reflections',
    tipRu: 'Экранные отражения на поверхности воды. Отключение экономит GPU в прибрежных зонах и у каналов.',
    tipEn: 'Screen-space water reflections. Disabling helps near beaches and canals.',
  },
  directionalScreenSpaceShadowQuality: {
    ru: 'Качество направленных SS-теней',
    en: 'Directional SS Shadow Quality',
    tipRu: 'Качество направленных контактных теней в экранном пространстве (0 — Stock, 1 — High, 2 — Ultra).',
    tipEn: 'Directional screen-space contact shadow quality (0 Stock, 1 High, 2 Ultra).',
  },
  worldHeightShadowQuality: {
    ru: 'Качество теней карты высот мира',
    en: 'World Height Shadow Quality',
    tipRu: 'Дальние тени рельефа и зданий по карте высот (0 — Stock, 1 — High, 2 — Ultra).',
    tipEn: 'Distant terrain & skyline heightmap shadow quality (0 Stock, 1 High, 2 Ultra).',
  },
  treeTessellationEnabled: {
    ru: 'Тесселяция деревьев',
    en: 'Tree Tessellation',
    tipRu: 'Детализация геометрии стволов и ветвей тесселяцией. Отключение экономит GPU в лесных зонах.',
    tipEn: 'Geometric tessellation for tree trunks and branches. Disabling saves GPU in foliage.',
  },
  maxTexUpgradesPerFrame: {
    ru: 'Макс. подгрузок текстур за кадр',
    en: 'Max Texture Upgrades / Frame',
    tipRu: 'Лимит стриминга новых текстур за 1 кадр (3–5 для плавного фреймтайма, 8–12 для быстрой подгрузки на 12+ ГБ GPU).',
    tipEn: 'Texture streaming upload cap per frame (3–5 for smoother pacing, 8–12 on 12+ GB GPUs).',
  },
  vehicleHDCount: {
    ru: 'Лимит HD-моделей транспорта',
    en: 'HD Vehicle Count',
    tipRu: 'Число ближайших машин с максимальной геометрией и интерьером (0 — сток Series S, 4–8 — High/Ultra).',
    tipEn: 'Number of nearby vehicles rendered with full HD geometry (0 Series S stock, 4–8 High/Ultra).',
  },
  lodScale: {
    ru: 'Масштаб детализации (LOD)',
    en: 'LOD Scale',
    tipRu: 'Дальность прорисовки геометрии зданий и объектов (управляется также через пресеты запуска).',
    tipEn: 'Geometry detail distance multiplier (also controlled by launch presets).',
  },
  asyncComputeEnabled: {
    ru: 'Асинхронные вычисления (Async Compute)',
    en: 'Async Compute',
    tipRu: 'Выполнение compute-шейдеров параллельно с 3D-рендерингом на GPU. Рекомендуется держать включённым на DX12.',
    tipEn: 'Runs compute workloads concurrently with graphics on DX12 GPUs. Recommended ON.',
  },
  vrsEnabled: {
    ru: 'VRS в движке RAGE',
    en: 'Engine VRS',
    tipRu: 'Variable Rate Shading на уровне движка — ускоряет заливку периферийных пикселей.',
    tipEn: 'Engine-level Variable Rate Shading to save pixel shading bandwidth.',
  },
  manualMipBias: {
    ru: 'Сдвиг Mip-уровней текстур',
    en: 'Manual Mip Bias',
    tipRu: 'Отрицательные значения (-0.5) делают текстуры резче, положительные (+0.5..+1.0) экономят VRAM.',
    tipEn: 'Negative values sharpen textures; positive values reduce VRAM pressure.',
  },
  decorationResolutionShift: {
    ru: 'Сдвиг разрешения декораций',
    en: 'Decoration Resolution Shift',
    tipRu: 'Сдвиг мип-уровня декоративных элементов (2 — Low, 1 — Stock/Med, 0 — High/Ultra).',
    tipEn: 'Resolution shift for decorative details (2 Low, 1 Stock/Med, 0 High/Ultra).',
  },
  lensFlaresScreenResDivExponent: {
    ru: 'Делитель разрешения бликов (Lens Flares)',
    en: 'Lens Flares Res Divisor',
    tipRu: 'Степень уменьшения буфера бликов линзы (3 — Low, 2 — Stock/Med, 1 — High/Ultra).',
    tipEn: 'Downsample exponent for lens flare buffer (3 Low, 2 Stock/Med, 1 High/Ultra).',
  },
  shadowAlphaTintedShadows: {
    ru: 'Цветные тени через альфа-канал',
    en: 'Alpha-Tinted Shadows',
    tipRu: 'Окрашенные тени через полупрозрачные материалы (включается в профиле Ultra).',
    tipEn: 'Colored shadows through translucent materials (enabled in Ultra profile).',
  },
  volumetricsRaymarchResolutionUnclamped: {
    ru: 'Объёмный свет без лимита разрешения',
    en: 'Unclamped Volumetric Raymarch',
    tipRu: 'Снимает ограничение разрешения объёмного тумана и лучей света (профиль Ultra).',
    tipEn: 'Removes resolution clamp on volumetric fog and godrays (Ultra profile).',
  },
};

export const ConfigsTab: React.FC<ConfigsTabProps> = ({
  config,
  presets,
  diagnostics,
  cacheStatus: propCacheStatus,
  processStatus,
  compileProgress,
  liveLogs,
  onClearLiveLogs,
  onUpdateConfig,
  onCompileAllShaders,
  onCancelShaderCompile,
  onDismissCompileProgress,
  onToggleDevLog,
  registerFlushLaunchDraft,
  onNotify,
}) => {
  const lang = config.language;
  const [subTab, setSubTab] = useState<SubTab>('launch');

  const [launchDraft, setLaunchDraft] = useState<LaunchOptions>(config.launchOptions);
  const [saveState, setSaveState] = useState<'saved' | 'saving'>('saved');

  const [presetCategory, setPresetCategory] = useState<string>('all');
  const [presetsExpanded, setPresetsExpanded] = useState<boolean>(false);
  const [capturingOptiKey, setCapturingOptiKey] = useState<boolean>(false);

  const [unifiedDoc, setUnifiedDoc] = useState<UnifiedGraphicsDoc | null>(null);
  const [graphicsXmlMap, setGraphicsXmlMap] = useState<Record<string, string>>({});
  const [graphicsIniMap, setGraphicsIniMap] = useState<Record<string, string>>({});
  const [graphicsLoading, setGraphicsLoading] = useState(false);
  const [graphicsSaving, setGraphicsSaving] = useState(false);
  const [graphicsDirty, setGraphicsDirty] = useState(false);
  const [graphicsActiveProfile, setGraphicsActiveProfile] = useState<string | null>(null);

  const [xmlDoc, setXmlDoc] = useState<SettingsXmlDoc | null>(null);
  const [xmlParams, setXmlParams] = useState<XmlParam[]>([]);
  const [xmlAdvancedOpen, setXmlAdvancedOpen] = useState(false);
  const [xmlSearch, setXmlSearch] = useState('');
  const [xmlLoading, setXmlLoading] = useState(false);
  const [xmlSaving, setXmlSaving] = useState(false);

  const [iniDoc, setIniDoc] = useState<SettingsIniDoc | null>(null);
  const [iniEntries, setIniEntries] = useState<IniEntry[]>([]);
  const [iniSearch, setIniSearch] = useState('');
  const [iniLoading, setIniLoading] = useState(false);
  const [iniSaving, setIniSaving] = useState(false);

  const [defaultStorageDir, setDefaultStorageDir] = useState<string>('');
  const [localCacheStatus, setLocalCacheStatus] = useState<CacheStatus | null>(propCacheStatus);
  const [nvStatus, setNvStatus] = useState<NvProfileStatus | null>(
    diagnostics?.nvShaderHeapStatus ?? null
  );
  const [toolBusy, setToolBusy] = useState<string | null>(null);
  const [toolOutput, setToolOutput] = useState<string>('');
  const [recentLogs, setRecentLogs] = useState<LogFileInfo[]>([]);
  const [selectedLogPath, setSelectedLogPath] = useState<string>('__live__');
  const [fileLogContent, setFileLogContent] = useState<string>('');

  const configRef = useRef(config);
  configRef.current = config;
  const onUpdateConfigRef = useRef(onUpdateConfig);
  onUpdateConfigRef.current = onUpdateConfig;
  const latestDraftRef = useRef<LaunchOptions>(config.launchOptions);
  const dirtyRef = useRef(false);
  const debounceTimerRef = useRef<number | null>(null);

  const vramMib = diagnostics?.primaryGpu?.vramMib ?? 0;
  const effectiveCacheStatus = localCacheStatus ?? propCacheStatus;
  const isCompiling =
    Boolean(processStatus.running && processStatus.compileMode) ||
    Boolean(compileProgress && !compileProgress.done);

  useEffect(() => {
    if (propCacheStatus) {
      setLocalCacheStatus(propCacheStatus);
    }
  }, [propCacheStatus]);

  useEffect(() => {
    if (!dirtyRef.current) {
      latestDraftRef.current = config.launchOptions;
      setLaunchDraft(config.launchOptions);
    }
  }, [config.launchOptions]);

  const flushPendingDraft = useCallback(() => {
    if (debounceTimerRef.current !== null) {
      window.clearTimeout(debounceTimerRef.current);
      debounceTimerRef.current = null;
    }
    if (!dirtyRef.current) return;
    dirtyRef.current = false;
    const nextToSave = latestDraftRef.current;
    setSaveState('saving');
    void onUpdateConfigRef
      .current({ ...configRef.current, launchOptions: nextToSave })
      .finally(() => {
        if (!dirtyRef.current) {
          setSaveState('saved');
        }
      });
  }, []);

  useEffect(() => {
    registerFlushLaunchDraft?.(flushPendingDraft);
    return () => {
      flushPendingDraft();
      registerFlushLaunchDraft?.(null);
    };
  }, [flushPendingDraft, registerFlushLaunchDraft]);

  const commitLaunchDraft = useCallback((next: LaunchOptions, immediate = false) => {
    latestDraftRef.current = next;
    setLaunchDraft(next);
    if (debounceTimerRef.current !== null) {
      window.clearTimeout(debounceTimerRef.current);
      debounceTimerRef.current = null;
    }
    setSaveState('saving');
    if (immediate) {
      dirtyRef.current = false;
      void onUpdateConfigRef
        .current({ ...configRef.current, launchOptions: next })
        .finally(() => {
          if (!dirtyRef.current) {
            setSaveState('saved');
          }
        });
      return;
    }
    dirtyRef.current = true;
    debounceTimerRef.current = window.setTimeout(() => {
      debounceTimerRef.current = null;
      dirtyRef.current = false;
      const snapshot = latestDraftRef.current;
      void onUpdateConfigRef
        .current({ ...configRef.current, launchOptions: snapshot })
        .finally(() => {
          if (!dirtyRef.current) {
            setSaveState('saved');
          }
        });
    }, 200);
  }, []);

  const hydrateGraphicsMaps = useCallback((doc: UnifiedGraphicsDoc) => {
    setUnifiedDoc(doc);
    setXmlDoc(doc.xml);
    setXmlParams(doc.xml.params);
    setIniDoc(doc.ini);
    setIniEntries(doc.ini.entries);
    const xm: Record<string, string> = {};
    for (const p of doc.xml.params) {
      xm[`${p.section}.${p.key}`] = p.value;
    }
    const im: Record<string, string> = {};
    for (const e of doc.ini.entries) {
      im[`${e.section}.${e.key}`] = e.value;
    }
    setGraphicsXmlMap(xm);
    setGraphicsIniMap(im);
    setGraphicsDirty(false);
  }, []);

  const loadUnifiedGraphics = useCallback(async () => {
    setGraphicsLoading(true);
    try {
      const doc = await api.loadUnifiedGraphics();
      hydrateGraphicsMaps(doc);
    } catch (err) {
      onNotify('error', String(err));
    } finally {
      setGraphicsLoading(false);
    }
  }, [hydrateGraphicsMaps, onNotify]);

  const loadXml = useCallback(async () => {
    setXmlLoading(true);
    try {
      const doc = await api.loadSettingsXml();
      setXmlDoc(doc);
      setXmlParams(doc.params);
    } catch (err) {
      onNotify('error', String(err));
    } finally {
      setXmlLoading(false);
    }
  }, [onNotify]);

  const loadIni = useCallback(async () => {
    setIniLoading(true);
    try {
      const doc = await api.loadSettingsIni();
      setIniDoc(doc);
      setIniEntries(doc.entries);
    } catch (err) {
      onNotify('error', String(err));
    } finally {
      setIniLoading(false);
    }
  }, [onNotify]);

  const loadTools = useCallback(async () => {
    try {
      const [cache, logs, nv, defStorage] = await Promise.all([
        api.getCacheStatus(),
        api.listRecentLogs(),
        api.checkNvProfile(),
        api.getDefaultStorageDir(),
      ]);
      setLocalCacheStatus(cache);
      setRecentLogs(logs);
      setNvStatus(nv);
      setDefaultStorageDir(defStorage);
    } catch (err) {
      onNotify('error', String(err));
    }
  }, [onNotify]);

  useEffect(() => {
    if (subTab === 'graphics' && !unifiedDoc) void loadUnifiedGraphics();
    if (subTab === 'xml' && !xmlDoc) void loadXml();
    if (subTab === 'ini' && !iniDoc) void loadIni();
    if (subTab === 'tools') void loadTools();
  }, [subTab, unifiedDoc, xmlDoc, iniDoc, loadUnifiedGraphics, loadXml, loadIni, loadTools]);

  const handleSetOptiShortcut = useCallback(
    async (nextKey: string, nextPolling: boolean) => {
      const norm = normalizeVkHex(nextKey);
      const nextDraft: LaunchOptions = {
        ...latestDraftRef.current,
        optiscalerShortcutKey: norm,
        optiscalerManualInputPolling: nextPolling,
      };
      commitLaunchDraft(nextDraft, true);
      try {
        await api.setOptiScalerShortcut(norm, nextPolling);
        onNotify(
          'success',
          lang === 'ru'
            ? `Клавиша меню OptiScaler: ${formatVkKeyName(norm, lang)} (ManualInputPolling: ${nextPolling ? 'ВКЛ' : 'ВЫКЛ'})`
            : `OptiScaler overlay key: ${formatVkKeyName(norm, lang)} (ManualInputPolling: ${nextPolling ? 'ON' : 'OFF'})`
        );
      } catch (err) {
        onNotify('error', String(err));
      }
    },
    [commitLaunchDraft, lang, onNotify]
  );

  useEffect(() => {
    if (!capturingOptiKey) return;
    const onKeyDown = (e: KeyboardEvent) => {
      e.preventDefault();
      e.stopPropagation();
      if (e.key === 'Escape') {
        setCapturingOptiKey(false);
        return;
      }
      const vk = keyboardEventToVkHex(e);
      if (vk) {
        setCapturingOptiKey(false);
        void handleSetOptiShortcut(
          vk,
          latestDraftRef.current.optiscalerManualInputPolling ?? true
        );
      }
    };
    window.addEventListener('keydown', onKeyDown, true);
    return () => window.removeEventListener('keydown', onKeyDown, true);
  }, [capturingOptiKey, handleSetOptiShortcut]);

  useEffect(() => {
    if (selectedLogPath === '__live__') return;
    let active = true;
    void api
      .readLogTail(selectedLogPath, 300)
      .then((txt) => {
        if (active) setFileLogContent(txt);
      })
      .catch((err) => {
        if (active) setFileLogContent(String(err));
      });
    return () => {
      active = false;
    };
  }, [selectedLogPath]);

  const handleSelectPresetCard = async (preset: LaunchPresetInfo) => {
    const nextOptions = applyPresetToOptions(latestDraftRef.current, preset, vramMib);
    commitLaunchDraft(nextOptions, true);
    onNotify(
      'info',
      lang === 'ru'
        ? `Пресет применён и сохранён: ${preset.nameRu}`
        : `Preset applied & saved: ${preset.nameEn}`
    );

    if (
      (nextOptions.autoApplyGraphicsProfile ?? true) &&
      preset.recommendedXmlProfile &&
      !preset.isCompileProfile
    ) {
      try {
        const updatedDoc = await api.applyUnifiedGraphicsProfile(preset.recommendedXmlProfile);
        hydrateGraphicsMaps(updatedDoc);
        setGraphicsActiveProfile(preset.recommendedXmlProfile);
        onNotify(
          'success',
          lang === 'ru'
            ? `Графика (XML + INI): применён профиль «${preset.recommendedXmlProfile}»`
            : `Graphics (XML + INI): applied "${preset.recommendedXmlProfile}" profile`
        );
      } catch (err) {
        onNotify(
          'warning',
          lang === 'ru'
            ? `Пресет сохранён, но профиль графики не применён: ${String(err)}`
            : `Preset saved, but graphics profile was skipped: ${String(err)}`
        );
      }
    }
  };

  const getGraphicsFieldValue = (field: GraphicsFieldSpec): string => {
    const mapKey = `${field.section}.${field.key}`;
    if (field.target === 'xml') {
      return graphicsXmlMap[mapKey] ?? field.defaultValue;
    }
    return graphicsIniMap[mapKey] ?? field.defaultValue;
  };

  const setGraphicsFieldValue = (field: GraphicsFieldSpec, value: string) => {
    const mapKey = `${field.section}.${field.key}`;
    if (field.target === 'xml') {
      setGraphicsXmlMap((prev) => ({ ...prev, [mapKey]: value }));
    } else {
      setGraphicsIniMap((prev) => ({ ...prev, [mapKey]: value }));
    }
    setGraphicsDirty(true);
    setGraphicsActiveProfile(null);
  };

  const handleSaveUnifiedGraphics = async () => {
    setGraphicsSaving(true);
    try {
      const xmlOut: XmlParam[] = [];
      const iniOut: IniEntry[] = [];
      for (const cat of GRAPHICS_EDITOR_CATEGORIES) {
        for (const f of cat.fields) {
          const val = getGraphicsFieldValue(f);
          if (f.target === 'xml') {
            xmlOut.push({
              section: f.section,
              key: f.key,
              value: val,
              valueType:
                f.control === 'toggle'
                  ? 'bool'
                  : f.decimals === 0
                    ? 'int'
                    : 'float',
              group: cat.id,
            });
          } else {
            iniOut.push({
              section: f.section,
              key: f.key,
              value: val,
              description: '',
              allowedValues: [],
            });
          }
        }
      }
      const saved = await api.saveUnifiedGraphics(xmlOut, iniOut);
      hydrateGraphicsMaps(saved);
      onNotify(
        'success',
        lang === 'ru'
          ? 'Настройки графики сохранены в settings.xml и settings.ini (.bak + .orig.bak обновлены)'
          : 'Graphics saved to settings.xml and settings.ini (.bak + .orig.bak updated)'
      );
    } catch (err) {
      onNotify('error', String(err));
    } finally {
      setGraphicsSaving(false);
    }
  };

  const handleApplyUnifiedProfile = async (profileId: string) => {
    setGraphicsSaving(true);
    try {
      const saved = await api.applyUnifiedGraphicsProfile(profileId);
      hydrateGraphicsMaps(saved);
      setGraphicsActiveProfile(profileId);
      onNotify(
        'success',
        lang === 'ru'
          ? `Профиль графики «${profileId}» применён к settings.xml и settings.ini`
          : `Graphics profile "${profileId}" applied to settings.xml and settings.ini`
      );
    } catch (err) {
      onNotify('error', String(err));
    } finally {
      setGraphicsSaving(false);
    }
  };

  const handleRestoreUnifiedOriginal = async () => {
    setGraphicsSaving(true);
    try {
      const restored = await api.restoreUnifiedGraphicsOriginal();
      hydrateGraphicsMaps(restored);
      setGraphicsActiveProfile('stock');
      onNotify(
        'success',
        lang === 'ru'
          ? 'Оригинальные настройки графики восстановлены (.orig.bak)'
          : 'Original graphics settings restored (.orig.bak)'
      );
    } catch (err) {
      onNotify('error', String(err));
    } finally {
      setGraphicsSaving(false);
    }
  };

  const updateXmlParam = (section: string, key: string, value: string) => {
    setXmlParams((prev) =>
      prev.map((p) => (p.section === section && p.key === key ? { ...p, value } : p))
    );
  };

  const handleSaveXml = async () => {
    setXmlSaving(true);
    try {
      const saved = await api.saveSettingsXmlParams(xmlParams);
      setXmlDoc(saved);
      setXmlParams(saved.params);
      onNotify(
        'success',
        lang === 'ru'
          ? 'settings.xml сохранён (резервная копия .bak обновлена)'
          : 'settings.xml saved (.bak backup updated)'
      );
    } catch (err) {
      onNotify('error', String(err));
    } finally {
      setXmlSaving(false);
    }
  };

  const handleApplyXmlProfile = async (profile: string) => {
    setXmlSaving(true);
    try {
      const saved = await api.applyXmlGraphicsProfile(profile);
      setXmlDoc(saved);
      setXmlParams(saved.params);
      onNotify(
        'success',
        lang === 'ru'
          ? `Профиль settings.xml «${profile}» применён (.orig.bak сохранён)`
          : `settings.xml profile "${profile}" applied (.orig.bak preserved)`
      );
    } catch (err) {
      onNotify('error', String(err));
    } finally {
      setXmlSaving(false);
    }
  };

  const handleRestoreXmlBak = async () => {
    setXmlSaving(true);
    try {
      const restored = await api.restoreSettingsXmlBackup();
      setXmlDoc(restored);
      setXmlParams(restored.params);
      onNotify(
        'info',
        lang === 'ru' ? 'settings.xml восстановлен из .bak' : 'settings.xml restored from .bak'
      );
    } catch (err) {
      onNotify('error', String(err));
    } finally {
      setXmlSaving(false);
    }
  };

  const handleRestoreXmlOriginal = async () => {
    setXmlSaving(true);
    try {
      const restored = await api.restoreSettingsXmlOriginal();
      setXmlDoc(restored);
      setXmlParams(restored.params);
      onNotify(
        'success',
        lang === 'ru'
          ? 'settings.xml восстановлен из оригинала (.orig.bak)'
          : 'settings.xml restored from original (.orig.bak)'
      );
    } catch (err) {
      onNotify('error', String(err));
    } finally {
      setXmlSaving(false);
    }
  };

  const keyXmlParams = useMemo(() => {
    const matched = xmlParams.filter((p) => KEY_XML_KEYS.has(p.key));
    return matched.length > 0 ? matched : xmlParams.slice(0, 8);
  }, [xmlParams]);

  const groupedXmlParams = useMemo(() => {
    const q = xmlSearch.trim().toLowerCase();
    const list = q
      ? xmlParams.filter(
          (p) =>
            p.key.toLowerCase().includes(q) ||
            p.section.toLowerCase().includes(q) ||
            p.value.toLowerCase().includes(q) ||
            (XML_META[p.key]?.ru.toLowerCase().includes(q) ?? false) ||
            (XML_META[p.key]?.en.toLowerCase().includes(q) ?? false)
        )
      : xmlParams;

    const groups: Record<string, XmlParam[]> = {
      render: [],
      shadows_rt: [],
      textures_lod: [],
      video_misc: [],
    };
    for (const p of list) {
      const bucket = groups[p.group] ? p.group : 'video_misc';
      groups[bucket].push(p);
    }
    return groups;
  }, [xmlParams, xmlSearch]);

  const updateIniEntry = (section: string, key: string, value: string) => {
    setIniEntries((prev) =>
      prev.map((e) => (e.section === section && e.key === key ? { ...e, value } : e))
    );
  };

  const handleSaveIni = async () => {
    setIniSaving(true);
    try {
      const saved = await api.saveSettingsIni(iniEntries);
      setIniDoc(saved);
      setIniEntries(saved.entries);
      onNotify(
        'success',
        lang === 'ru'
          ? 'settings.ini сохранён (резервная копия .bak обновлена)'
          : 'settings.ini saved (.bak backup updated)'
      );
    } catch (err) {
      onNotify('error', String(err));
    } finally {
      setIniSaving(false);
    }
  };

  const groupedIni = useMemo(() => {
    const q = iniSearch.trim().toLowerCase();
    const filtered = q
      ? iniEntries.filter(
          (e) =>
            e.key.toLowerCase().includes(q) ||
            e.section.toLowerCase().includes(q) ||
            e.description.toLowerCase().includes(q) ||
            e.value.toLowerCase().includes(q)
        )
      : iniEntries;
    const map = new Map<string, IniEntry[]>();
    for (const entry of filtered) {
      const arr = map.get(entry.section) ?? [];
      arr.push(entry);
      map.set(entry.section, arr);
    }
    return Array.from(map.entries());
  }, [iniEntries, iniSearch]);

  const handleRunPackCache = async () => {
    setToolBusy('pack-cache');
    try {
      const out = await api.runPackCache();
      setToolOutput(out);
      await loadTools();
      onNotify('success', lang === 'ru' ? 'pack-cache завершён' : 'pack-cache completed');
    } catch (err) {
      setToolOutput(String(err));
      onNotify('error', String(err));
    } finally {
      setToolBusy(null);
    }
  };

  const handleRunZipLogs = async () => {
    setToolBusy('zip-logs');
    try {
      const out = await api.runZipLogs();
      setToolOutput(out);
      onNotify('success', lang === 'ru' ? 'Архив логов собран' : 'Log bundle created');
    } catch (err) {
      setToolOutput(String(err));
      onNotify('error', String(err));
    } finally {
      setToolBusy(null);
    }
  };

  const handleApplyNvProfile = async (targetMb?: number) => {
    setToolBusy('nv-profile');
    try {
      const msg = await api.applyNvProfileUac(targetMb);
      setToolOutput(msg);
      onNotify('info', msg);
      setTimeout(() => void loadTools(), 2200);
    } catch (err) {
      setToolOutput(String(err));
      onNotify('error', String(err));
    } finally {
      setToolBusy(null);
    }
  };

  const handleBrowseStorage = async () => {
    const dir = await api.pickDirectory(t(lang, 'storageDirLabel'));
    if (!dir) return;
    await onUpdateConfig({ ...config, storageDir: dir });
    onNotify(
      'success',
      lang === 'ru' ? `Папка хранения обновлена: ${dir}` : `Storage folder updated: ${dir}`
    );
    setXmlDoc(null);
    setIniDoc(null);
    await loadTools();
  };

  const handleResetStorage = async () => {
    await onUpdateConfig({ ...config, storageDir: '' });
    onNotify(
      'info',
      lang === 'ru'
        ? 'Возвращена стандартная папка хранения Windows'
        : 'Restored default Windows storage folder'
    );
    setXmlDoc(null);
    setIniDoc(null);
    await loadTools();
  };

  const categoryCounts = useMemo(() => {
    const map = new Map<string, number>();
    for (const p of presets) {
      map.set(p.category, (map.get(p.category) ?? 0) + 1);
    }
    return map;
  }, [presets]);

  const visiblePresets = useMemo(
    () =>
      presetCategory === 'all'
        ? presets
        : presets.filter((p) => p.category === presetCategory),
    [presets, presetCategory]
  );

  const selectedPreset = useMemo(
    () => presets.find((p) => p.id === launchDraft.presetId),
    [presets, launchDraft.presetId]
  );

  const renderCompilePanel = (compact = false) => (
    <div className="p-4 rounded-xl bg-surface-container-low border border-secondary/40 flex flex-col gap-3">
      <div className="flex flex-wrap items-center justify-between gap-2">
        <div className="flex items-center gap-2">
          <Icon name="bolt" size={18} className="text-secondary" />
          <h4 className="font-headline text-sm font-semibold text-on-surface">
            {t(lang, 'compileAllShaders')}
          </h4>
          {effectiveCacheStatus && (
            <span
              className={`px-2 py-0.5 rounded-full text-[11px] font-mono font-semibold tabular-nums ${
                effectiveCacheStatus.isWarmed
                  ? 'bg-success-container text-on-success-container'
                  : 'bg-warning-container text-on-warning-container'
              }`}
            >
              {effectiveCacheStatus.isWarmed ? t(lang, 'cacheWarmed') : t(lang, 'cacheNotWarmed')} (
              {effectiveCacheStatus.packedShaderCount.toLocaleString(lang === 'ru' ? 'ru-RU' : 'en-US')}{' '}
              sh /{' '}
              {effectiveCacheStatus.packedBlobCount.toLocaleString(lang === 'ru' ? 'ru-RU' : 'en-US')}{' '}
              pso)
            </span>
          )}
        </div>

        <div className="flex items-center gap-2">
          {isCompiling ? (
            <button
              type="button"
              onClick={onCancelShaderCompile}
              className="inline-flex items-center gap-1.5 px-3.5 py-1.5 rounded-lg bg-error text-white text-xs font-semibold hover:opacity-90"
            >
              <Icon name="cancel" size={16} />
              <span>{t(lang, 'cancelCompile')}</span>
            </button>
          ) : (
            <button
              type="button"
              disabled={processStatus.running}
              onClick={onCompileAllShaders}
              className="inline-flex items-center gap-1.5 px-4 py-1.5 rounded-lg bg-secondary text-on-secondary text-xs font-semibold hover:opacity-90 disabled:opacity-50"
            >
              <Icon name="bolt" size={16} filled />
              <span>{t(lang, 'compileAllShaders')}</span>
            </button>
          )}
        </div>
      </div>

      {compileProgress && (
        <div className="p-3 rounded-lg bg-surface-container-lowest border border-outline-variant flex flex-col gap-2">
          <div className="flex items-center justify-between gap-2 text-xs">
            <div className="flex items-center gap-2 min-w-0">
              <span className="px-2 py-0.5 rounded-full bg-secondary-container text-on-secondary-container font-semibold text-[11px] shrink-0">
                {getCompilePhaseLabel(compileProgress.phase, lang)}
              </span>
              <span className="font-mono text-on-surface truncate" title={compileProgress.message}>
                {compileProgress.error || compileProgress.message}
              </span>
            </div>
            <div className="flex items-center gap-2 shrink-0">
              <span className="font-mono font-semibold tabular-nums text-on-surface">
                {Math.round(compileProgress.percent)}%
              </span>
              {compileProgress.done && (
                <button
                  type="button"
                  onClick={onDismissCompileProgress}
                  className="p-0.5 rounded text-on-surface-variant hover:text-on-surface"
                >
                  <Icon name="close" size={14} />
                </button>
              )}
            </div>
          </div>
          <ProgressBar
            percent={compileProgress.percent}
            accent={compileProgress.phase === 'packing' ? 'primary' : 'secondary'}
            compact
          />
        </div>
      )}

      {!compact && (
        <div className="text-xs text-on-surface-variant leading-relaxed bg-surface-container-lowest/70 border border-outline-variant/60 rounded-lg p-3">
          <div className="font-semibold text-on-surface mb-1">{t(lang, 'compileBatchNoteTitle')}</div>
          <p>{t(lang, 'compileBatchNoteBody')}</p>
        </div>
      )}
    </div>
  );

  const renderXmlControl = (param: XmlParam) => {
    const meta = XML_META[param.key];
    const displayLabel = meta ? (lang === 'ru' ? meta.ru : meta.en) : param.key;
    const tipText = meta
      ? lang === 'ru'
        ? meta.tipRu
        : meta.tipEn
      : lang === 'ru'
        ? `Параметр движка RAGE <${param.key}> в секции <${param.section}> файла settings.xml.`
        : `RAGE engine parameter <${param.key}> in <${param.section}> of settings.xml.`;

    const isBool =
      param.valueType === 'bool' ||
      param.value.toLowerCase() === 'true' ||
      param.value.toLowerCase() === 'false';
    const isFloat = param.valueType === 'float';
    const isInt = param.valueType === 'int';

    if (isBool) {
      const checked = param.value.toLowerCase() === 'true';
      return (
        <Tooltip key={`${param.section}.${param.key}`} className="block" text={tipText}>
          <label className="p-3 rounded-lg bg-surface-container-low border border-outline-variant flex items-center justify-between gap-3 hover:border-primary/50 transition-colors">
            <div className="min-w-0">
              <div className="text-xs font-semibold text-on-surface truncate">{displayLabel}</div>
              <div className="font-mono text-[10px] text-on-surface-variant truncate">
                {param.key}
              </div>
            </div>
            <input
              type="checkbox"
              checked={checked}
              onChange={(e) =>
                updateXmlParam(param.section, param.key, e.target.checked ? 'true' : 'false')
              }
              className="w-4 h-4 accent-primary shrink-0"
            />
          </label>
        </Tooltip>
      );
    }

    const lowerKey = param.key.toLowerCase();
    if (
      isFloat &&
      (lowerKey.includes('lod') ||
        lowerKey.includes('cullthreshold') ||
        lowerKey.includes('shadowquality') ||
        lowerKey.includes('bias'))
    ) {
      const num = Number.parseFloat(param.value);
      const isSlodScale =
        lowerKey.includes('texlodscale_slod') || lowerKey.includes('slod');
      const min = isSlodScale ? 1 : lowerKey.includes('bias') ? -2 : 0;
      const max = isSlodScale ? 64 : 2;
      const step = isSlodScale || lowerKey.includes('shadowquality') ? 1 : 0.05;
      return (
        <Tooltip key={`${param.section}.${param.key}`} className="block" text={tipText}>
          <div className="p-3 rounded-lg bg-surface-container-low border border-outline-variant flex flex-col gap-1.5 hover:border-primary/50 transition-colors">
            <div className="flex items-center justify-between gap-2">
              <span className="text-xs font-semibold text-on-surface truncate">{displayLabel}</span>
              <span className="font-mono text-xs text-primary tabular-nums">{param.value}</span>
            </div>
            <input
              type="range"
              min={min}
              max={max}
              step={step}
              value={Number.isFinite(num) ? num : 1}
              onChange={(e) =>
                updateXmlParam(param.section, param.key, Number(e.target.value).toFixed(2))
              }
              className="w-full rw-slider"
            />
          </div>
        </Tooltip>
      );
    }

    return (
      <Tooltip key={`${param.section}.${param.key}`} className="block" text={tipText}>
        <label className="p-3 rounded-lg bg-surface-container-low border border-outline-variant flex flex-col gap-1 hover:border-primary/50 transition-colors">
          <div className="flex items-center justify-between gap-2">
            <span className="text-xs font-semibold text-on-surface truncate">{displayLabel}</span>
            <span className="text-[10px] font-mono text-on-surface-variant">{param.section}</span>
          </div>
          <input
            type={isInt || isFloat ? 'number' : 'text'}
            step={isFloat ? '0.05' : '1'}
            value={param.value}
            onChange={(e) => updateXmlParam(param.section, param.key, e.target.value)}
            className="px-2.5 py-1 rounded-md border border-outline-variant bg-surface-container-lowest font-mono text-xs text-on-surface focus:outline-none focus:border-primary tabular-nums"
          />
        </label>
      </Tooltip>
    );
  };

  const subTabs: { id: SubTab; icon: string; label: string; tipRu: string; tipEn: string }[] = [
    {
      id: 'launch',
      icon: 'rocket_launch',
      label: t(lang, 'subLaunch'),
      tipRu: 'Пресеты FPS, разрешение, DLSS/FSR, генерация кадров, OptiScaler, Reflex, VRS и Dev Log',
      tipEn: 'FPS presets, resolution, DLSS/FSR, Frame Gen, OptiScaler, Reflex, VRS, and Dev Log',
    },
    {
      id: 'graphics',
      icon: 'palette',
      label: lang === 'ru' ? 'Редактор графики' : 'Graphics Editor',
      tipRu: 'Единый визуальный редактор графики: 6 профилей (Potato–Ultra) и 5 категорий параметров settings.ini + settings.xml',
      tipEn: 'Unified visual graphics editor: 6 profiles (Potato–Ultra) and 5 categories across settings.ini + settings.xml',
    },
    {
      id: 'xml',
      icon: 'tune',
      label: t(lang, 'subXml'),
      tipRu: 'Расширенный редактор settings.xml (<advancedGraphics>) с резервными копиями',
      tipEn: 'Advanced settings.xml (<advancedGraphics>) editor with backups',
    },
    {
      id: 'ini',
      icon: 'sliders',
      label: t(lang, 'subIni'),
      tipRu: 'Все ключи settings.ini (F10) с сохранением комментариев',
      tipEn: 'All settings.ini (F10) keys with comment preservation',
    },
    {
      id: 'tools',
      icon: 'build',
      label: t(lang, 'subTools'),
      tipRu: 'Папка хранилища, компиляция и упаковка кэша шейдеров (pack-cache), профиль NVIDIA Shader Heap и логи',
      tipEn: 'Storage folder, shader compile & cache packer (pack-cache), NVIDIA Shader Heap setup, and logs',
    },
  ];

  const hasCustomResolution = !RESOLUTION_OPTIONS.some((r) => r.value === launchDraft.resolution);

  return (
    <div className="animate-panel-enter flex flex-col gap-4">
      {/* Sub-tab Strip */}
      <div className="bg-surface-container-lowest border border-outline-variant rounded-xl p-3 flex flex-wrap items-center justify-between gap-3">
        <div className="flex flex-wrap items-center gap-1.5">
          {subTabs.map((st) => {
            const active = subTab === st.id;
            return (
              <Tooltip key={st.id} text={lang === 'ru' ? st.tipRu : st.tipEn}>
                <button
                  type="button"
                  onClick={() => setSubTab(st.id)}
                  className={`inline-flex items-center gap-1.5 px-3.5 py-1.5 rounded-lg text-xs font-semibold transition-all duration-150 ${
                    active
                      ? 'bg-primary text-on-primary shadow-xs'
                      : 'bg-surface-container-low text-on-surface-variant hover:text-on-surface hover:bg-surface-container'
                  }`}
                >
                  <Icon name={st.icon} size={16} />
                  <span>{st.label}</span>
                </button>
              </Tooltip>
            );
          })}
        </div>
        {vramMib > 0 && (
          <span className="font-mono text-xs text-on-surface-variant tabular-nums">
            {diagnostics?.primaryGpu?.name} • {vramMib} MiB VRAM
          </span>
        )}
      </div>

      {/* =================================================================
          SUB-TAB 1: LAUNCH PRESETS & RUNTIME TUNING
         ================================================================= */}
      {subTab === 'launch' && (
        <div key="launch" className="animate-panel-enter flex flex-col gap-4">
          <div className="bg-surface-container-lowest border border-outline-variant rounded-xl p-5 flex flex-col gap-4">
            <div className="flex flex-wrap items-center justify-between gap-3">
              <div className="flex items-center gap-2.5">
                <h3 className="font-headline text-base font-semibold text-on-surface">
                  {t(lang, 'launchSettingsTitle')}
                </h3>
                <span
                  className={`inline-flex items-center gap-1.5 px-2.5 py-0.5 rounded-full text-[11px] font-semibold border ${
                    saveState === 'saving'
                      ? 'bg-surface-variant border-primary/40 text-primary'
                      : 'bg-success-container/70 border-success/35 text-on-success-container'
                  }`}
                >
                  <Icon name={saveState === 'saving' ? 'sync' : 'check_circle'} size={13} />
                  <span>
                    {saveState === 'saving'
                      ? t(lang, 'autoSavingStatus')
                      : t(lang, 'autoSavedStatus')}
                  </span>
                </span>
              </div>

              {/* Persisted checkbox for auto-applying recommended graphics profile (XML + INI) */}
              <Tooltip
                text={
                  lang === 'ru'
                    ? 'Если включено, выбор пресета также автоматически применит рекомендованный профиль графики (Potato/Low/Medium/High/Ultra/Stock) в settings.xml и settings.ini (сохраняя оригиналы .orig.bak).'
                    : 'When enabled, selecting a preset also applies its recommended unified graphics profile to both settings.xml and settings.ini (preserving .orig.bak).'
                }
              >
                <label className="inline-flex items-center gap-2 px-3 py-1.5 rounded-lg border border-outline-variant bg-surface-container-low text-xs font-medium text-on-surface hover:border-primary/40 transition-colors cursor-pointer">
                  <input
                    type="checkbox"
                    checked={launchDraft.autoApplyGraphicsProfile !== false}
                    onChange={(e) =>
                      commitLaunchDraft(
                        { ...launchDraft, autoApplyGraphicsProfile: e.target.checked },
                        true
                      )
                    }
                    className="accent-primary w-3.5 h-3.5 shrink-0"
                  />
                  <span>{t(lang, 'applyRecommendedXmlLabel')}</span>
                </label>
              </Tooltip>
            </div>

            {/* Collapsible Presets Drawer (compact by default so Modes take center stage) */}
            <div className="rounded-xl border border-outline-variant bg-surface-container-low/70 p-3 flex flex-col gap-3">
              <div className="flex flex-wrap items-center justify-between gap-2">
                <div className="flex flex-wrap items-center gap-2 min-w-0">
                  <span className="text-xs font-semibold text-on-surface">
                    {lang === 'ru' ? 'Текущий пресет:' : 'Active preset:'}
                  </span>
                  <span className="px-2.5 py-0.5 rounded-full bg-primary/15 border border-primary/40 text-primary font-mono text-xs font-semibold">
                    {selectedPreset
                      ? lang === 'ru'
                        ? selectedPreset.nameRu
                        : selectedPreset.nameEn
                      : launchDraft.presetId}
                  </span>
                  {selectedPreset && (
                    <span className="font-mono text-[11px] text-secondary font-semibold">
                      {lang === 'ru'
                        ? selectedPreset.expectedFpsRu
                        : selectedPreset.expectedFpsEn}
                    </span>
                  )}
                </div>
                <button
                  type="button"
                  onClick={() => setPresetsExpanded((v) => !v)}
                  className="inline-flex items-center gap-1.5 px-3 py-1.5 rounded-lg border border-outline-variant bg-surface-container-lowest text-xs font-semibold text-on-surface hover:border-primary/45 transition-colors shrink-0"
                >
                  <Icon
                    name={presetsExpanded ? 'expand_less' : 'expand_more'}
                    size={16}
                  />
                  <span>
                    {presetsExpanded
                      ? lang === 'ru'
                        ? 'Свернуть пресеты'
                        : 'Collapse presets'
                      : lang === 'ru'
                        ? `Выбрать пресет (${presets.length})`
                        : `Browse presets (${presets.length})`}
                  </span>
                </button>
              </div>

              {presetsExpanded && (
                <div className="flex flex-col gap-3 pt-2 border-t border-outline-variant">
                  {/* Category Filter Pills */}
                  <div className="flex flex-wrap items-center gap-1.5">
                    <button
                      type="button"
                      onClick={() => setPresetCategory('all')}
                      className={`px-3 py-1 rounded-full text-xs font-semibold border transition-colors ${
                        presetCategory === 'all'
                          ? 'bg-primary text-on-primary border-primary'
                          : 'bg-surface-container-low text-on-surface-variant border-outline-variant hover:text-on-surface'
                      }`}
                    >
                      {t(lang, 'filterAll')} ({presets.length})
                    </button>
                    {PRESET_CATEGORIES.map((cat) => {
                      const count = categoryCounts.get(cat.id) ?? 0;
                      if (count === 0) return null;
                      const active = presetCategory === cat.id;
                      return (
                        <button
                          key={cat.id}
                          type="button"
                          onClick={() => setPresetCategory(cat.id)}
                          className={`px-3 py-1 rounded-full text-xs font-semibold border transition-colors ${
                            active
                              ? 'bg-primary text-on-primary border-primary'
                              : 'bg-surface-container-low text-on-surface-variant border-outline-variant hover:text-on-surface'
                          }`}
                        >
                          {lang === 'ru' ? cat.pillRu : cat.pillEn} ({count})
                        </button>
                      );
                    })}
                  </div>

                  {/* Categorized Preset Cards */}
                  <div className="grid grid-cols-1 md:grid-cols-2 xl:grid-cols-3 gap-2.5">
                    {visiblePresets.map((p) => {
                      const selected = launchDraft.presetId === p.id;
                      const gpuLabel = lang === 'ru' ? p.targetGpuRu : p.targetGpuEn;
                      const fpsLabel = lang === 'ru' ? p.expectedFpsRu : p.expectedFpsEn;
                      const vramWarn =
                        p.minVramGb > 0 && vramMib > 0 && vramMib < p.minVramGb * 1024 - 512;

                      return (
                        <Tooltip key={p.id} className="block" text={lang === 'ru' ? p.descRu : p.descEn}>
                          <div
                            role="button"
                            tabIndex={0}
                            onClick={() => void handleSelectPresetCard(p)}
                            onKeyDown={(e) => {
                              if (e.key === 'Enter' || e.key === ' ') {
                                e.preventDefault();
                                void handleSelectPresetCard(p);
                              }
                            }}
                            className={`rw-card-hover w-full h-full text-left p-3 rounded-xl border flex flex-col justify-between gap-2 cursor-pointer ${
                              selected
                                ? 'border-primary bg-surface-variant/30'
                                : 'border-outline-variant bg-surface-container-lowest hover:bg-surface-container'
                            }`}
                          >
                            <div className="flex flex-col gap-1">
                              <div className="flex items-start justify-between gap-2">
                                <span className="font-headline text-sm font-semibold text-on-surface leading-tight">
                                  {lang === 'ru' ? p.nameRu : p.nameEn}
                                </span>
                                <span className="font-mono text-[10px] px-1.5 py-0.5 rounded bg-surface-container-low border border-outline-variant text-secondary font-semibold shrink-0">
                                  {p.badge}
                                </span>
                              </div>
                              <p className="text-xs text-on-surface-variant leading-snug">
                                {lang === 'ru' ? p.descRu : p.descEn}
                              </p>
                            </div>

                            <div className="flex flex-col gap-2 pt-1">
                              <div className="flex flex-wrap items-center gap-1.5 text-[10px] font-mono">
                                {gpuLabel && (
                                  <span
                                    className={`px-1.5 py-0.5 rounded border ${
                                      vramWarn
                                        ? 'bg-warning-container/70 border-warning/40 text-on-warning-container'
                                        : 'bg-surface-container-low border-outline-variant text-on-surface-variant'
                                    }`}
                                  >
                                    {gpuLabel}
                                  </span>
                                )}
                                {fpsLabel && (
                                  <span className="px-1.5 py-0.5 rounded bg-surface-container-low border border-outline-variant text-primary font-semibold">
                                    {fpsLabel}
                                  </span>
                                )}
                                {p.preferredConsole && (
                                  <span className="px-1.5 py-0.5 rounded bg-surface-container-low border border-outline-variant text-on-surface-variant">
                                    {p.preferredConsole === 'series-x' ? 'Series X' : 'Series S'}
                                  </span>
                                )}
                                {p.recommendedXmlProfile && (
                                  <span className="px-1.5 py-0.5 rounded bg-secondary-container/60 border border-secondary/30 text-on-secondary-container font-semibold">
                                    XML: {p.recommendedXmlProfile}
                                  </span>
                                )}
                              </div>

                              {p.isCompileProfile && (
                                <button
                                  type="button"
                                  disabled={processStatus.running || isCompiling}
                                  onClick={(e) => {
                                    e.stopPropagation();
                                    onCompileAllShaders();
                                  }}
                                  className="w-full inline-flex items-center justify-center gap-1.5 px-3 py-1.5 rounded-lg bg-secondary text-on-secondary text-xs font-semibold hover:opacity-90 disabled:opacity-50"
                                >
                                  <Icon name="bolt" size={15} filled />
                                  <span>{t(lang, 'compileAllShaders')}</span>
                                </button>
                              )}
                            </div>
                          </div>
                        </Tooltip>
                      );
                    })}
                  </div>
                </div>
              )}
            </div>

            {/* Shader Compile Utility Panel (shown on maintenance filter, compile preset, or active progress) */}
            {(presetCategory === 'maintenance' ||
              selectedPreset?.isCompileProfile ||
              compileProgress !== null) &&
              renderCompilePanel(false)}

            {/* Launch Parameters Grid */}
            <div className="grid grid-cols-1 sm:grid-cols-2 lg:grid-cols-3 gap-3.5 pt-3 border-t border-outline-variant">
              <Tooltip
                className="block"
                text={
                  lang === 'ru'
                    ? 'Выбор целевой консоли (--console): Series S экономнее по VRAM и даёт выше FPS, Series X включает максимальную графику.'
                    : 'Target console profile (--console): Series S saves VRAM for higher FPS; Series X enables higher fidelity.'
                }
              >
                <label className="flex flex-col gap-1 text-xs font-semibold text-on-surface-variant">
                  <span>{t(lang, 'consoleMode')}</span>
                  <select
                    value={launchDraft.console}
                    onChange={(e) => {
                      const nextConsole = e.target.value as 'series-s' | 'series-x';
                      commitLaunchDraft({
                        ...launchDraft,
                        console: nextConsole,
                        streamBudgetMb: adjustBudgetForConsole(
                          launchDraft.streamBudgetMb,
                          nextConsole,
                          launchDraft.frameGen,
                          launchDraft.resolution,
                          vramMib
                        ),
                      });
                    }}
                    className="px-3 py-2 rounded-lg border border-outline-variant bg-surface-container-low text-sm text-on-surface"
                  >
                    <option value="series-s">Xbox Series S (1080p / Low VRAM)</option>
                    <option value="series-x">Xbox Series X (High Fidelity)</option>
                  </select>
                </label>
              </Tooltip>

              <Tooltip
                className="block"
                text={
                  lang === 'ru'
                    ? 'Итоговое разрешение окна игры (LARP_RESOLUTION). Поддерживаются 16:9 (1280×720, 1664×936, 1920×1080, 2560×1440, 3840×2160) и ультраширокие 3440×1440 / 5120×1440.'
                    : 'Final output resolution (LARP_RESOLUTION). Supports 16:9 (1280×720, 1664×936, 1920×1080, 2560×1440, 3840×2160) and ultrawide 3440×1440 / 5120×1440.'
                }
              >
                <label className="flex flex-col gap-1 text-xs font-semibold text-on-surface-variant">
                  <span>{t(lang, 'resolution')}</span>
                  <select
                    value={launchDraft.resolution}
                    onChange={(e) =>
                      commitLaunchDraft({ ...launchDraft, resolution: e.target.value })
                    }
                    className="px-3 py-2 rounded-lg border border-outline-variant bg-surface-container-low font-mono text-sm text-on-surface"
                  >
                    {hasCustomResolution && (
                      <option value={launchDraft.resolution}>{launchDraft.resolution}</option>
                    )}
                    {RESOLUTION_OPTIONS.map((opt) => (
                      <option key={opt.value} value={opt.value}>
                        {opt.label}
                      </option>
                    ))}
                  </select>
                </label>
              </Tooltip>

              <Tooltip
                className="block"
                text={
                  lang === 'ru'
                    ? 'Лимит видеопамяти под стриминг текстур и геометрии (--stream-budget). В режиме Авто подбирается под реальный объём VRAM вашей видеокарты.'
                    : 'Streaming memory cap (--stream-budget). Auto picks a safe budget based on your real GPU VRAM.'
                }
              >
                <div className="flex flex-col gap-1 text-xs font-semibold text-on-surface-variant">
                  <div className="flex items-center justify-between">
                    <span>{t(lang, 'streamBudget')}</span>
                    <label className="inline-flex items-center gap-1 font-normal">
                      <input
                        type="checkbox"
                        checked={launchDraft.streamBudgetMb === null}
                        onChange={(e) =>
                          commitLaunchDraft({
                            ...launchDraft,
                            streamBudgetMb: e.target.checked
                              ? null
                              : adjustBudgetForConsole(
                                  2816,
                                  launchDraft.console,
                                  launchDraft.frameGen,
                                  launchDraft.resolution,
                                  vramMib
                                ),
                          })
                        }
                        className="accent-primary"
                      />
                      <span>{t(lang, 'streamBudgetAuto')}</span>
                    </label>
                  </div>
                  <input
                    type="number"
                    min={1536}
                    max={16384}
                    step={256}
                    disabled={launchDraft.streamBudgetMb === null}
                    value={launchDraft.streamBudgetMb ?? ''}
                    placeholder={lang === 'ru' ? 'Авто по VRAM' : 'Auto VRAM'}
                    onChange={(e) =>
                      commitLaunchDraft({
                        ...launchDraft,
                        streamBudgetMb: e.target.value ? Number(e.target.value) : null,
                      })
                    }
                    className="px-3 py-2 rounded-lg border border-outline-variant bg-surface-container-low font-mono text-sm text-on-surface disabled:opacity-50 tabular-nums"
                  />
                </div>
              </Tooltip>

              <Tooltip
                className="block"
                text={
                  lang === 'ru'
                    ? 'Технология масштабирования изображения (LARP_UPSCALER). DLSS — для NVIDIA RTX, FSR 3.1 — универсальный для любых видеокарт, DittoSR — внешний апскейлер (папка dittosr).'
                    : 'Image upscaler (LARP_UPSCALER). DLSS for NVIDIA RTX, FSR 3.1 for all GPUs, DittoSR for custom dittosr folder.'
                }
              >
                <label className="flex flex-col gap-1 text-xs font-semibold text-on-surface-variant">
                  <span>{t(lang, 'upscaler')}</span>
                  <select
                    value={launchDraft.upscaler}
                    onChange={(e) => {
                      const nextUpscaler = e.target.value;
                      if (nextUpscaler === 'off' && launchDraft.frameGen !== 'off') {
                        commitLaunchDraft({
                          ...launchDraft,
                          upscaler: 'off',
                          frameGen: 'off',
                        });
                      } else {
                        commitLaunchDraft({ ...launchDraft, upscaler: nextUpscaler });
                      }
                    }}
                    className="px-3 py-2 rounded-lg border border-outline-variant bg-surface-container-low text-sm text-on-surface"
                  >
                    <option value="off">Off (Native TAA)</option>
                    <option value="dlss">NVIDIA DLSS</option>
                    <option value="fsr">AMD FSR 3.1</option>
                    <option value="dittosr">DittoSR</option>
                  </select>
                </label>
              </Tooltip>

              <Tooltip
                className="block"
                text={
                  lang === 'ru'
                    ? 'Степень масштабирования апскейлера (LARP_UPSCALER_SCALE): Native AA (1.0×), Ultra Quality (0.77×), Quality (0.67×), Balanced (0.58×), Performance (0.50×), Ultra Performance (0.33×).'
                    : 'Upscaler scale mode (LARP_UPSCALER_SCALE): Native AA (1.0×), Ultra Quality (0.77×), Quality (0.67×), Balanced (0.58×), Performance (0.50×), Ultra Performance (0.33×).'
                }
              >
                <label className="flex flex-col gap-1 text-xs font-semibold text-on-surface-variant">
                  <span>{t(lang, 'upscalerScale')}</span>
                  <select
                    value={launchDraft.upscalerScale}
                    disabled={launchDraft.upscaler === 'off'}
                    onChange={(e) =>
                      commitLaunchDraft({ ...launchDraft, upscalerScale: e.target.value })
                    }
                    className="px-3 py-2 rounded-lg border border-outline-variant bg-surface-container-low text-sm text-on-surface disabled:opacity-50"
                  >
                    <option value="native">Native AA (DLAA)</option>
                    <option value="ultra quality">Ultra Quality (0.77×)</option>
                    <option value="quality">Quality (0.67×)</option>
                    <option value="balanced">Balanced (0.58×)</option>
                    <option value="performance">Performance (0.50×)</option>
                    <option value="ultra performance">Ultra Performance (0.33×)</option>
                  </select>
                </label>
              </Tooltip>

              <Tooltip
                className="block"
                text={
                  lang === 'ru'
                    ? 'Модель Transformer для NVIDIA DLSS 4 (LARP_DLSS_PRESET): Auto — выбор порта (M), M — быстрый и экономный по VRAM, K — максимальная чёткость, J — предыдущий Transformer.'
                    : 'NVIDIA DLSS 4 Transformer model (LARP_DLSS_PRESET): Auto (port default M), M (fast/low-VRAM), K (max clarity), J (legacy Transformer).'
                }
              >
                <label className="flex flex-col gap-1 text-xs font-semibold text-on-surface-variant">
                  <span>{t(lang, 'dlssPreset')}</span>
                  <select
                    value={launchDraft.dlssPreset}
                    disabled={launchDraft.upscaler !== 'dlss'}
                    onChange={(e) =>
                      commitLaunchDraft({ ...launchDraft, dlssPreset: e.target.value })
                    }
                    className="px-3 py-2 rounded-lg border border-outline-variant bg-surface-container-low text-sm text-on-surface disabled:opacity-50"
                  >
                    <option value="auto">Auto (Default — M)</option>
                    <option value="M">Preset M (Fast / 8 GB)</option>
                    <option value="K">Preset K (Max Clarity)</option>
                    <option value="J">Preset J (Legacy)</option>
                  </select>
                </label>
              </Tooltip>

              <Tooltip
                className="block"
                text={
                  lang === 'ru'
                    ? 'Генерация промежуточных кадров (LARP_FRAME_GENERATION): 2× для RTX 40+/FSR/Ditto, 3×–6× Multi-Frame Gen для RTX 50 Blackwell или RTX 40 с MFG Unlocker / MVFG.'
                    : 'Frame Generation multiplier (LARP_FRAME_GENERATION): 2× for RTX 40+/FSR/Ditto, 3×–6× MFG for RTX 50 Blackwell or RTX 40 with MFG Unlocker / MVFG.'
                }
              >
                <label className="flex flex-col gap-1 text-xs font-semibold text-on-surface-variant">
                  <span>{t(lang, 'frameGen')}</span>
                  <select
                    value={launchDraft.frameGen}
                    onChange={(e) => {
                      const nextFg = e.target.value;
                      if (nextFg !== 'off' && launchDraft.upscaler === 'off') {
                        const autoUpscaler =
                          launchDraft.frameGenerator === 'fsr' ||
                          launchDraft.frameGenerator === 'mvfg'
                            ? 'fsr'
                            : launchDraft.frameGenerator === 'ditto'
                              ? 'dittosr'
                              : 'dlss';
                        commitLaunchDraft({
                          ...launchDraft,
                          frameGen: nextFg,
                          upscaler: autoUpscaler,
                          upscalerScale: 'native',
                        });
                      } else {
                        commitLaunchDraft({ ...launchDraft, frameGen: nextFg });
                      }
                    }}
                    className="px-3 py-2 rounded-lg border border-outline-variant bg-surface-container-low text-sm text-on-surface"
                  >
                    <option value="off">Off</option>
                    <option value="2x">2× Frame Generation</option>
                    <option value="3x">3× Multi-Frame Gen</option>
                    <option value="4x">4× Multi-Frame Gen</option>
                    <option value="5x">5× Multi-Frame Gen (RTX 50 / MVFG)</option>
                    <option value="6x">6× Multi-Frame Gen (RTX 50 / MVFG)</option>
                  </select>
                </label>
              </Tooltip>

              <Tooltip
                className="block"
                text={
                  lang === 'ru'
                    ? 'NVIDIA Reflex (LARP_REFLEX): уменьшает задержку ввода (input lag), особенно важно при включённом Frame Gen.'
                    : 'NVIDIA Reflex (LARP_REFLEX): reduces input latency, strongly recommended with Frame Gen.'
                }
              >
                <label className="flex flex-col gap-1 text-xs font-semibold text-on-surface-variant">
                  <span>{t(lang, 'reflex')}</span>
                  <select
                    value={launchDraft.reflex}
                    onChange={(e) => commitLaunchDraft({ ...launchDraft, reflex: e.target.value })}
                    className="px-3 py-2 rounded-lg border border-outline-variant bg-surface-container-low text-sm text-on-surface"
                  >
                    <option value="off">Off</option>
                    <option value="on">On</option>
                    <option value="boost">On + Boost</option>
                  </select>
                </label>
              </Tooltip>

              <Tooltip
                className="block"
                text={
                  lang === 'ru'
                    ? 'Variable Rate Shading (LARP_VRS): Foveated сохраняет чёткий центр (1×1) и экономит GPU по краям (2×2); 1×2 и 2×2 задают фиксированную сетку шейдинга.'
                    : 'Variable Rate Shading (LARP_VRS): Foveated keeps the center 1×1 sharp while shading edges at 2×2; 1×2 and 2×2 apply fixed coarse rates.'
                }
              >
                <label className="flex flex-col gap-1 text-xs font-semibold text-on-surface-variant">
                  <span>{t(lang, 'vrs')}</span>
                  <select
                    value={launchDraft.vrs}
                    onChange={(e) => commitLaunchDraft({ ...launchDraft, vrs: e.target.value })}
                    className="px-3 py-2 rounded-lg border border-outline-variant bg-surface-container-low text-sm text-on-surface"
                  >
                    <option value="off">Off</option>
                    <option value="foveated">Foveated (Center 1×1, edges 2×2)</option>
                    <option value="1x2">1×2 (Horizontal half-rate)</option>
                    <option value="2x2">2×2 (Quarter-rate shading)</option>
                  </select>
                </label>
              </Tooltip>

              <Tooltip
                className="block"
                text={
                  lang === 'ru'
                    ? 'Профиль оптимизации рендер-проходов сцены (LARP_TITLE_PROFILE): Off — 100% сток, Turbo — максимальный базовый FPS.'
                    : 'Scene pass optimization profile (LARP_TITLE_PROFILE): Off for 100% stock, Turbo for maximum base FPS.'
                }
              >
                <label className="flex flex-col gap-1 text-xs font-semibold text-on-surface-variant">
                  <span>{t(lang, 'titleProfile')}</span>
                  <select
                    value={launchDraft.titleProfile}
                    onChange={(e) =>
                      commitLaunchDraft({ ...launchDraft, titleProfile: e.target.value })
                    }
                    className="px-3 py-2 rounded-lg border border-outline-variant bg-surface-container-low text-sm text-on-surface"
                  >
                    <option value="off">Off (100% Stock)</option>
                    <option value="balanced">Balanced</option>
                    <option value="turbo">Turbo (High FPS)</option>
                  </select>
                </label>
              </Tooltip>

              <Tooltip
                className="block"
                text={
                  lang === 'ru'
                    ? 'Удержание дальности детализации мира (LARP_LOD_SCALE): 0.75 снижает число HD-объектов и экономит CPU/VRAM. При активном профиле Balanced/Turbo рекомендуется оставить Default во избежание двойного снижения.'
                    : 'World object detail distance hold (LARP_LOD_SCALE): 0.75 cuts HD drawables to save CPU/VRAM. Leave at Default when Scene Profile is Balanced/Turbo.'
                }
              >
                <label className="flex flex-col gap-1 text-xs font-semibold text-on-surface-variant">
                  <span>{t(lang, 'lodScale')}</span>
                  <select
                    value={launchDraft.lodScale}
                    onChange={(e) =>
                      commitLaunchDraft({ ...launchDraft, lodScale: e.target.value })
                    }
                    className="px-3 py-2 rounded-lg border border-outline-variant bg-surface-container-low text-sm text-on-surface"
                  >
                    <option value="default">
                      Default ({lang === 'ru' ? 'По профилю' : 'Title / Profile'})
                    </option>
                    <option value="0.5">0.5× ({lang === 'ru' ? 'Макс. FPS' : 'Max FPS'})</option>
                    <option value="0.75">
                      0.75× ({lang === 'ru' ? 'Оптимум 8 ГБ' : '8 GB Balanced'})
                    </option>
                    <option value="1">1.0× ({lang === 'ru' ? 'Сток консоли' : 'Stock Console'})</option>
                    <option value="1.5">1.5× ({lang === 'ru' ? 'Дальше' : 'Extended'})</option>
                    <option value="2">2.0× ({lang === 'ru' ? 'Максимум' : 'Ultra'})</option>
                  </select>
                </label>
              </Tooltip>

              <Tooltip
                className="block"
                text={
                  lang === 'ru'
                    ? 'Детализация текстур (LARP_TEXTURE_DETAIL): «1 level down» экономит ~1–1.5 ГБ VRAM без заметного мыла.'
                    : 'Texture mip detail (LARP_TEXTURE_DETAIL): "1 level down" saves ~1–1.5 GB VRAM cleanly.'
                }
              >
                <label className="flex flex-col gap-1 text-xs font-semibold text-on-surface-variant">
                  <span>{t(lang, 'textureDetail')}</span>
                  <select
                    value={launchDraft.textureDetail}
                    onChange={(e) =>
                      commitLaunchDraft({ ...launchDraft, textureDetail: e.target.value })
                    }
                    className="px-3 py-2 rounded-lg border border-outline-variant bg-surface-container-low text-sm text-on-surface"
                  >
                    <option value="full">Full (Original Mip 0)</option>
                    <option value="1 level down">1 level down (VRAM Saver)</option>
                    <option value="2 levels down">2 levels down (Ultra Low VRAM)</option>
                  </select>
                </label>
              </Tooltip>

              <Tooltip
                className="block"
                text={
                  lang === 'ru'
                    ? 'Режим ввода (LARP_CONTROLS): Клавиатура+Мышь включает прямую камеру и ПК-подсказки клавиш.'
                    : 'Input mode (LARP_CONTROLS): Keyboard+Mouse enables direct mouse camera and PC key prompts.'
                }
              >
                <label className="flex flex-col gap-1 text-xs font-semibold text-on-surface-variant">
                  <span>{t(lang, 'controlsMode')}</span>
                  <select
                    value={launchDraft.controls}
                    onChange={(e) =>
                      commitLaunchDraft({ ...launchDraft, controls: e.target.value })
                    }
                    className="px-3 py-2 rounded-lg border border-outline-variant bg-surface-container-low text-sm text-on-surface"
                  >
                    <option value="">{t(lang, 'controlsAuto')}</option>
                    <option value="mnk">{t(lang, 'controlsMnk')}</option>
                    <option value="pad">{t(lang, 'controlsPad')}</option>
                  </select>
                </label>
              </Tooltip>

              <Tooltip
                className="block"
                text={
                  lang === 'ru'
                    ? 'Приоритет потока отправки команд в GPU (LARP_FRAME_PRIORITY). Highest снижает пики времени кадра.'
                    : 'GPU command submission thread priority (LARP_FRAME_PRIORITY). Highest lowers frame-time spikes.'
                }
              >
                <label className="flex flex-col gap-1 text-xs font-semibold text-on-surface-variant">
                  <span>{t(lang, 'framePriority')}</span>
                  <select
                    value={launchDraft.framePriority}
                    onChange={(e) =>
                      commitLaunchDraft({ ...launchDraft, framePriority: e.target.value })
                    }
                    className="px-3 py-2 rounded-lg border border-outline-variant bg-surface-container-low text-sm text-on-surface"
                  >
                    <option value="normal">Normal</option>
                    <option value="above_normal">Above Normal</option>
                    <option value="highest">Highest (Recommended)</option>
                  </select>
                </label>
              </Tooltip>

              <Tooltip
                className="block"
                text={
                  lang === 'ru'
                    ? 'Интенсивность потоков CPU при предкомпиляции шейдеров (LARP_PRELOAD_THREADS): auto подбирает оптимальное число потоков, low/medium снижают нагрев CPU, max задействует все ядра.'
                    : 'CPU thread concurrency for shader pre-compilation (LARP_PRELOAD_THREADS): auto picks a balanced count, low/medium reduce CPU heat, max uses all cores.'
                }
              >
                <label className="flex flex-col gap-1 text-xs font-semibold text-on-surface-variant">
                  <span>{t(lang, 'preloadThreads')}</span>
                  <select
                    value={launchDraft.preloadThreads || 'auto'}
                    onChange={(e) =>
                      commitLaunchDraft({ ...launchDraft, preloadThreads: e.target.value })
                    }
                    className="px-3 py-2 rounded-lg border border-outline-variant bg-surface-container-low text-sm text-on-surface"
                  >
                    <option value="auto">Auto</option>
                    <option value="low">Low</option>
                    <option value="medium">Medium</option>
                    <option value="high">High</option>
                    <option value="max">Max</option>
                  </select>
                </label>
              </Tooltip>

              <Tooltip
                className="block"
                text={
                  lang === 'ru'
                    ? 'Число рабочих потоков параллельной записи команд DX12 (LARP_SUBRENDER_WORKERS). Оптимально 4–6 для 6–10-ядерных CPU.'
                    : 'Parallel DX12 command recording workers (LARP_SUBRENDER_WORKERS). 4–6 is ideal on 6–10 core CPUs.'
                }
              >
                <label className="flex flex-col gap-1 text-xs font-semibold text-on-surface-variant">
                  <span>Subrender Workers</span>
                  <input
                    type="number"
                    min={1}
                    max={16}
                    value={launchDraft.subrenderWorkers}
                    onChange={(e) =>
                      commitLaunchDraft({
                        ...launchDraft,
                        subrenderWorkers: Math.max(1, Number(e.target.value) || 5),
                      })
                    }
                    className="px-3 py-2 rounded-lg border border-outline-variant bg-surface-container-low font-mono text-sm text-on-surface tabular-nums"
                  />
                </label>
              </Tooltip>

              <Tooltip
                className="block"
                text={
                  lang === 'ru'
                    ? 'Лимит кэша удержанных текстур в ОЗУ (LARP_KEPT_MAX_MB) для быстрого возврата без повторного чтения с диска.'
                    : 'RAM cap for kept mip-texture cache (LARP_KEPT_MAX_MB) to avoid re-reading textures from disk.'
                }
              >
                <label className="flex flex-col gap-1 text-xs font-semibold text-on-surface-variant">
                  <span>Kept Max MB</span>
                  <input
                    type="number"
                    min={128}
                    max={4096}
                    step={64}
                    value={launchDraft.keptMaxMb}
                    onChange={(e) =>
                      commitLaunchDraft({
                        ...launchDraft,
                        keptMaxMb: Math.max(128, Number(e.target.value) || 512),
                      })
                    }
                    className="px-3 py-2 rounded-lg border border-outline-variant bg-surface-container-low font-mono text-sm text-on-surface tabular-nums"
                  />
                </label>
              </Tooltip>

              <Tooltip
                className="block"
                text={
                  lang === 'ru'
                    ? 'Движок генерации кадров (LARP_FRAME_GENERATOR: DLSS / FSR / MVFG / Ditto) и бэкенд NGX / Streamline (NGX рекомендуется по умолчанию для DLSS FG; при включённом MFG Unlocker автоматически используется Streamline).'
                    : 'Frame generator engine (LARP_FRAME_GENERATOR: DLSS / FSR / MVFG / Ditto) and NGX / Streamline backend (NGX is recommended default for DLSS FG; Streamline is used automatically when MFG Unlocker is enabled).'
                }
              >
                <label className="flex flex-col gap-1 text-xs font-semibold text-on-surface-variant">
                  <span>FG Generator / Backend</span>
                  <div className="grid grid-cols-2 gap-2">
                    <select
                      value={launchDraft.frameGenerator}
                      disabled={launchDraft.frameGen === 'off'}
                      onChange={(e) =>
                        commitLaunchDraft({ ...launchDraft, frameGenerator: e.target.value })
                      }
                      className="px-2 py-2 rounded-lg border border-outline-variant bg-surface-container-low text-xs text-on-surface disabled:opacity-50"
                    >
                      <option value="dlss">DLSS FG</option>
                      <option value="fsr">FSR FG (2×)</option>
                      <option value="mvfg">MVFG (up to 6×)</option>
                      <option value="ditto">Ditto FG (2×)</option>
                    </select>
                    <select
                      value={launchDraft.fgBackend}
                      disabled={
                        launchDraft.frameGen === 'off' || launchDraft.frameGenerator !== 'dlss'
                      }
                      onChange={(e) =>
                        commitLaunchDraft({ ...launchDraft, fgBackend: e.target.value })
                      }
                      className="px-2 py-2 rounded-lg border border-outline-variant bg-surface-container-low text-xs text-on-surface disabled:opacity-50"
                    >
                      <option value="ngx">NGX (Native)</option>
                      <option value="streamline">Streamline</option>
                    </select>
                  </div>
                </label>
              </Tooltip>

              <Tooltip
                className="block"
                text={
                  lang === 'ru'
                    ? 'Управление режимом OptiScaler (dxgi.dll) перед запуском: DLSS+Streamline MFG 3× даёт реальную 3× генерацию на RTX 50/40; Intel XeFG 1.3.1 на NVIDIA ограничен 2×.'
                    : 'Controls OptiScaler (dxgi.dll) mode on launch: DLSS+Streamline MFG 3× delivers true 3× on RTX 50/40; Intel XeFG 1.3.1 caps at 2× on NVIDIA.'
                }
              >
                <label className="flex flex-col gap-1 text-xs font-semibold text-on-surface-variant">
                  <span>{t(lang, 'optiscalerModeLabel')}</span>
                  <select
                    value={launchDraft.optiscalerMode || 'auto'}
                    onChange={(e) =>
                      commitLaunchDraft({ ...launchDraft, optiscalerMode: e.target.value })
                    }
                    className="px-3 py-2 rounded-lg border border-outline-variant bg-surface-container-low text-sm text-on-surface"
                  >
                    <option value="auto">Auto (OptiScaler.ini)</option>
                    <option value="off">Off (Disabled / Standby)</option>
                    <option value="dlss_xefg_2x">DLSS (Streamline) + Intel XeFG 2× (Rec)</option>
                    <option value="dlss_sl_mfg_3x">DLSS + Streamline MFG 3× (Real 3× RTX 50/40)</option>
                    <option value="dlss_xefg_3x">DLSS (Streamline) + Intel XeFG 3× (2× cap NVIDIA)</option>
                    <option value="dlss_xefg_4x">DLSS (Streamline) + Intel XeFG 4× (2× cap NVIDIA)</option>
                    <option value="dlss_fsrfg">DLSS + FSR Frame Gen</option>
                    <option value="dlss_nukems">DLSS + Nukem FG</option>
                    <option value="upscaler_only">Upscaler Only (FG Off)</option>
                  </select>
                </label>
              </Tooltip>
            </div>

            {/* OptiScaler Overlay Hotkey & Polling Controls (synchronized with OptiScaler.ini without clobbering FG) */}
            {(() => {
              const curVk = normalizeVkHex(
                launchDraft.optiscalerShortcutKey ?? DEFAULT_OPTISCALER_VK
              );
              const curPolling = launchDraft.optiscalerManualInputPolling !== false;
              const isXefgMulti =
                launchDraft.optiscalerMode === 'dlss_xefg_3x' ||
                launchDraft.optiscalerMode === 'dlss_xefg_4x';
              return (
                <div className="p-3.5 rounded-xl bg-surface-container-low border border-outline-variant flex flex-col gap-2.5">
                  <div className="flex flex-wrap items-center justify-between gap-2">
                    <div className="flex items-center gap-2">
                      <Icon name="keyboard" size={16} className="text-primary" />
                      <span className="text-xs font-semibold text-on-surface">
                        {lang === 'ru'
                          ? `Клавиша меню OptiScaler (${formatVkKeyName(curVk, lang)})`
                          : `OptiScaler Overlay Hotkey (${formatVkKeyName(curVk, lang)})`}
                      </span>
                    </div>
                    <span className="font-mono text-[11px] text-on-surface-variant">
                      [Menu] ShortcutKey={curVk} • ManualInputPolling={curPolling ? 'true' : 'false'}
                    </span>
                  </div>

                  <div className="flex flex-wrap items-center gap-2">
                    <select
                      aria-label={lang === 'ru' ? 'Клавиша OptiScaler' : 'OptiScaler hotkey'}
                      value={curVk}
                      onChange={(e) => void handleSetOptiShortcut(e.target.value, curPolling)}
                      className="px-2.5 py-1.5 rounded-lg border border-outline-variant bg-surface-container-lowest font-mono text-xs text-on-surface"
                    >
                      {!OPTISCALER_VK_OPTIONS.some((o) => o.hex === curVk) && (
                        <option value={curVk}>
                          {formatVkKeyName(curVk, lang)} ({curVk})
                        </option>
                      )}
                      {OPTISCALER_VK_OPTIONS.map((opt) => (
                        <option key={opt.hex} value={opt.hex}>
                          {lang === 'ru' ? opt.labelRu : opt.labelEn}
                        </option>
                      ))}
                    </select>

                    <button
                      type="button"
                      onClick={() => setCapturingOptiKey((v) => !v)}
                      className={`inline-flex items-center gap-1.5 px-3 py-1.5 rounded-lg border text-xs font-semibold transition-colors ${
                        capturingOptiKey
                          ? 'bg-primary text-on-primary border-primary animate-pulse'
                          : 'border-outline-variant bg-surface-container-lowest text-on-surface hover:border-primary'
                      }`}
                    >
                      <Icon name="keyboard" size={14} />
                      <span>
                        {capturingOptiKey
                          ? lang === 'ru'
                            ? 'Нажмите клавишу... (Esc — отмена)'
                            : 'Press any key... (Esc to cancel)'
                          : lang === 'ru'
                            ? 'Нажать клавишу...'
                            : 'Capture key...'}
                      </span>
                    </button>

                    <Tooltip
                      text={
                        lang === 'ru'
                          ? 'Включает [Hotfix] ManualInputPolling=true в OptiScaler.ini — надёжный перехват клавиши поверх WndProc в larp'
                          : 'Enables [Hotfix] ManualInputPolling=true in OptiScaler.ini for reliable hotkey detection under larp WndProc'
                      }
                    >
                      <label className="inline-flex items-center gap-2 px-3 py-1.5 rounded-lg border border-outline-variant bg-surface-container-lowest text-xs text-on-surface cursor-pointer">
                        <input
                          type="checkbox"
                          checked={curPolling}
                          onChange={(e) => void handleSetOptiShortcut(curVk, e.target.checked)}
                          className="accent-primary w-3.5 h-3.5"
                        />
                        <span className="font-mono text-[11px]">ManualInputPolling</span>
                      </label>
                    </Tooltip>
                  </div>

                  {isXefgMulti && (
                    <div className="px-3 py-2 rounded-lg bg-warning-container/50 border border-warning/40 text-[11px] text-on-surface flex items-center gap-2">
                      <Icon name="info" size={15} className="text-warning shrink-0" />
                      <span>
                        {lang === 'ru'
                          ? 'Intel XeFG 1.3.1 на видеокартах NVIDIA ограничен 2× генерацией. Для реальных 3× на RTX 5060 / RTX 40 выберите режим «DLSS + Streamline MFG 3×» или пресет OptiStreamlineMFG3x.'
                          : 'Intel XeFG 1.3.1 caps at 2× on NVIDIA GPUs. Select "DLSS + Streamline MFG 3×" or the OptiStreamlineMFG3x preset for true 3× on RTX 50 / RTX 40.'}
                      </span>
                    </div>
                  )}
                </div>
              );
            })()}

            {/* 2-Mode Shader Compilation Switch */}
            <div className="p-3.5 rounded-xl bg-surface-container-low border border-outline-variant flex flex-col gap-2.5">
              <div className="flex flex-wrap items-center justify-between gap-2">
                <span className="text-xs font-semibold text-on-surface">
                  {t(lang, 'shaderCompileModeTitle')}
                </span>
                <span className="font-mono text-[11px] text-secondary font-semibold">
                  {(launchDraft.shaderCompileMode || 'precompile_all') === 'precompile_all'
                    ? 'LARP_PREWARM_COLD=all'
                    : 'on-the-fly'}
                </span>
              </div>
              <div className="grid grid-cols-1 md:grid-cols-2 gap-2">
                {[
                  {
                    id: 'precompile_all',
                    label: t(lang, 'shaderCompileModePrecompile'),
                    descRu:
                      'Предварительно прогревает все холодные шейдеры при первом старте и пакует их в shaders.pak / blobs.pak — игра идёт максимально плавно без микрофризов.',
                    descEn:
                      'Pre-warms cold shaders upfront and packs shaders.pak / blobs.pak for smooth stutter-free gameplay.',
                  },
                  {
                    id: 'on_the_fly',
                    label: t(lang, 'shaderCompileModeOnTheFly'),
                    descRu:
                      'Быстрый мгновенный вход в игру без долгой загрузки: шейдеры компилируются прямо во время езды/камеры (возможны редкие статтеры на новых участках карты).',
                    descEn:
                      'Instant entry with no startup wait: shaders compile live as you drive/move camera (occasional brief stutters in new areas).',
                  },
                ].map((modeOpt) => {
                  const active =
                    (launchDraft.shaderCompileMode || 'precompile_all') === modeOpt.id;
                  return (
                    <button
                      key={modeOpt.id}
                      type="button"
                      onClick={() =>
                        commitLaunchDraft(
                          { ...launchDraft, shaderCompileMode: modeOpt.id },
                          true
                        )
                      }
                      className={`p-3 rounded-lg border text-left transition-all ${
                        active
                          ? 'bg-surface-container-lowest border-primary shadow-xs'
                          : 'bg-surface-container/60 border-outline-variant hover:border-primary/40'
                      }`}
                    >
                      <div className="flex items-center justify-between gap-2">
                        <span className="text-xs font-semibold text-on-surface">
                          {modeOpt.label}
                        </span>
                        {active && (
                          <Icon name="check_circle" size={16} className="text-primary shrink-0" />
                        )}
                      </div>
                      <p className="text-[11px] text-on-surface-variant mt-1 leading-snug">
                        {lang === 'ru' ? modeOpt.descRu : modeOpt.descEn}
                      </p>
                    </button>
                  );
                })}
              </div>
            </div>

            {/* Runtime Feature Toggles */}
            <div className="grid grid-cols-1 md:grid-cols-2 gap-2.5 pt-2">
              <Tooltip
                className="block"
                text={
                  lang === 'ru'
                    ? 'Включает LARP_MFG_UNLOCKER=1: разблокирует Multi-Frame Generation (3×/4×) на видеокартах NVIDIA RTX 40 Ada и автоматически переключает бэкенд DLSS FG на Streamline.'
                    : 'Sets LARP_MFG_UNLOCKER=1: unlocks 3×/4× Multi-Frame Generation on NVIDIA RTX 40 Ada GPUs and automatically switches the DLSS FG backend to Streamline.'
                }
              >
                <label className="p-3 rounded-lg bg-surface-container-low border border-outline-variant flex items-center justify-between gap-2 text-xs">
                  <span className="text-on-surface font-medium">{t(lang, 'mfgUnlocker')}</span>
                  <input
                    type="checkbox"
                    checked={Boolean(launchDraft.mfgUnlocker)}
                    onChange={(e) =>
                      commitLaunchDraft({ ...launchDraft, mfgUnlocker: e.target.checked })
                    }
                    className="accent-primary w-4 h-4 shrink-0"
                  />
                </label>
              </Tooltip>

              <Tooltip
                className="block"
                text={
                  lang === 'ru'
                    ? 'Когда включено, лаунчер не передаёт жёсткие переменные среды графики/апскейлера, чтобы меню F10 и settings.ini управлялись напрямую в игре.'
                    : 'When enabled, the launcher omits locked graphics/upscaler environment overrides so the in-game F10 menu and settings.ini take full effect live.'
                }
              >
                <label
                  className={`p-3 rounded-lg border flex items-center justify-between gap-2 text-xs transition-colors ${
                    launchDraft.customF10Mode
                      ? 'bg-surface-variant/35 border-primary/50'
                      : 'bg-surface-container-low border-outline-variant'
                  }`}
                >
                  <div className="flex items-center gap-2 min-w-0">
                    <span className="text-on-surface font-medium">{t(lang, 'customF10Mode')}</span>
                    {launchDraft.customF10Mode && (
                      <span className="px-1.5 py-0.5 rounded bg-primary text-on-primary font-mono text-[10px] font-semibold shrink-0">
                        F10 LIVE
                      </span>
                    )}
                  </div>
                  <input
                    type="checkbox"
                    checked={Boolean(launchDraft.customF10Mode)}
                    onChange={(e) =>
                      commitLaunchDraft({ ...launchDraft, customF10Mode: e.target.checked })
                    }
                    className="accent-primary w-4 h-4 shrink-0"
                  />
                </label>
              </Tooltip>

              <Tooltip
                className="block"
                text={
                  lang === 'ru'
                    ? 'Компилирует Compute-пайплайны в фоне на E-ядрах без блокировки основного кадра (LARP_TRICKLE_COMPUTE).'
                    : 'Pre-warms Compute PSOs in the background on E-cores without stalling frames (LARP_TRICKLE_COMPUTE).'
                }
              >
                <label className="p-3 rounded-lg bg-surface-container-low border border-outline-variant flex items-center justify-between gap-2 text-xs">
                  <span className="text-on-surface font-medium">{t(lang, 'trickleCompute')}</span>
                  <input
                    type="checkbox"
                    checked={launchDraft.trickleCompute}
                    onChange={(e) =>
                      commitLaunchDraft({ ...launchDraft, trickleCompute: e.target.checked })
                    }
                    className="accent-primary w-4 h-4 shrink-0"
                  />
                </label>
              </Tooltip>

              <Tooltip
                className="block"
                text={
                  lang === 'ru'
                    ? 'Приостанавливает фоновую компиляцию Compute PSO во время активного 3D-геймплея (LARP_TRICKLE_PAUSE_3D=1), чтобы не занимать ядра CPU и VRAM в игре.'
                    : 'Pauses background Compute PSO trickle during active 3D gameplay (LARP_TRICKLE_PAUSE_3D=1) so it does not consume CPU cores or VRAM in-game.'
                }
              >
                <label className="p-3 rounded-lg bg-surface-container-low border border-outline-variant flex items-center justify-between gap-2 text-xs">
                  <span className="text-on-surface font-medium">{t(lang, 'tricklePause3d')}</span>
                  <input
                    type="checkbox"
                    checked={launchDraft.tricklePause3d}
                    onChange={(e) =>
                      commitLaunchDraft({ ...launchDraft, tricklePause3d: e.target.checked })
                    }
                    className="accent-primary w-4 h-4 shrink-0"
                  />
                </label>
              </Tooltip>

              <Tooltip
                className="block"
                text={
                  lang === 'ru'
                    ? 'После завершения предкомпиляции шейдеров автоматически упаковывает разрозненные файлы в быстрые shaders.pak / blobs.pak.'
                    : 'Automatically runs pack-cache after shader compilation exits to merge loose files into fast .pak archives.'
                }
              >
                <label className="p-3 rounded-lg bg-surface-container-low border border-outline-variant flex items-center justify-between gap-2 text-xs">
                  <span className="text-on-surface font-medium">{t(lang, 'autoPackCompile')}</span>
                  <input
                    type="checkbox"
                    checked={launchDraft.autoPackAfterCompile}
                    onChange={(e) =>
                      commitLaunchDraft({
                        ...launchDraft,
                        autoPackAfterCompile: e.target.checked,
                      })
                    }
                    className="accent-primary w-4 h-4 shrink-0"
                  />
                </label>
              </Tooltip>

              <Tooltip
                className="block"
                text={
                  lang === 'ru'
                    ? 'CPU-свёрточная реверберация звука (chad.dll). Выключение задаёт LARP_DSP_REVERB=0: передаёт сухой сигнал без FFT-нагрузки на E-ядра и устраняет треск звука при тяжёлом стриминге.'
                    : 'CPU FFT convolution reverb (chad.dll). Turning OFF sets LARP_DSP_REVERB=0 to pass dry audio through, freeing E-cores and preventing audio crackle during heavy streaming.'
                }
              >
                <label className="p-3 rounded-lg bg-surface-container-low border border-outline-variant flex items-center justify-between gap-2 text-xs">
                  <span className="text-on-surface font-medium">{t(lang, 'dspReverb')}</span>
                  <input
                    type="checkbox"
                    checked={launchDraft.dspReverb}
                    onChange={(e) =>
                      commitLaunchDraft({ ...launchDraft, dspReverb: e.target.checked })
                    }
                    className="accent-primary w-4 h-4 shrink-0"
                  />
                </label>
              </Tooltip>

              <Tooltip
                className="block"
                text={
                  lang === 'ru'
                    ? 'Задаёт LARP_NO_TEARING=1 в оконном без рамок режиме: устраняет пульсацию яркости / мерцание VRR на видеокартах RTX 50 Blackwell (#3161).'
                    : 'Sets LARP_NO_TEARING=1 in borderless mode: eliminates whole-screen brightness pulsing / VRR flicker on RTX 50 Blackwell GPUs (#3161).'
                }
              >
                <label className="p-3 rounded-lg bg-surface-container-low border border-outline-variant flex items-center justify-between gap-2 text-xs">
                  <span className="text-on-surface font-medium">{t(lang, 'noTearing')}</span>
                  <input
                    type="checkbox"
                    checked={launchDraft.noTearing}
                    onChange={(e) =>
                      commitLaunchDraft({ ...launchDraft, noTearing: e.target.checked })
                    }
                    className="accent-primary w-4 h-4 shrink-0"
                  />
                </label>
              </Tooltip>

              <Tooltip
                className="block"
                text={
                  lang === 'ru'
                    ? 'Если рядом с shader-replace присутствует папка shader-replace-fast, передаёт её через LARP_SHADER_REPLACE (fast-math для 50 fp16-безопасных замен: +3–7% FPS на GPU без пересборки shaders.pak).'
                    : 'When a sibling shader-replace-fast folder exists beside shader-replace, passes it via LARP_SHADER_REPLACE (fast-math on 50 fp16-safe replacement shaders: +3–7% GPU FPS without touching shaders.pak).'
                }
              >
                <label className="p-3 rounded-lg bg-surface-container-low border border-outline-variant flex items-center justify-between gap-2 text-xs">
                  <span className="text-on-surface font-medium">
                    {t(lang, 'fastReplaceShaders')}
                  </span>
                  <input
                    type="checkbox"
                    checked={launchDraft.fastReplaceShaders}
                    onChange={(e) =>
                      commitLaunchDraft({
                        ...launchDraft,
                        fastReplaceShaders: e.target.checked,
                      })
                    }
                    className="accent-primary w-4 h-4 shrink-0"
                  />
                </label>
              </Tooltip>
            </div>
          </div>

          {/* Dedicated Dev Log & Diagnostics Section */}
          <div className="bg-surface-container-lowest border border-outline-variant rounded-xl p-5 flex flex-col gap-3.5">
            <div className="flex items-center justify-between gap-2">
              <div className="flex items-center gap-2">
                <Icon name="terminal" size={18} className="text-primary" />
                <h3 className="font-headline text-sm font-semibold text-on-surface">
                  {t(lang, 'devLogSectionTitle')}
                </h3>
              </div>
              <span
                className={`px-2 py-0.5 rounded-full text-[11px] font-mono font-semibold ${
                  launchDraft.devLog
                    ? 'bg-surface-variant text-primary border border-primary/40'
                    : 'bg-surface-container-low text-on-surface-variant border border-outline-variant'
                }`}
              >
                {launchDraft.devLog ? t(lang, 'devLogOn') : t(lang, 'devLogOff')}
              </span>
            </div>

            <div className="grid grid-cols-1 gap-2.5">
              {/* Dev Log Master Toggle */}
              <label
                className={`p-3.5 rounded-xl border flex items-start justify-between gap-4 transition-colors ${
                  launchDraft.devLog
                    ? 'bg-surface-variant/30 border-primary/50'
                    : 'bg-surface-container-low border-outline-variant'
                }`}
              >
                <div className="flex flex-col gap-1">
                  <span className="text-xs font-semibold text-on-surface">
                    {t(lang, 'devLogToggleTitle')}
                  </span>
                  <span className="text-xs text-on-surface-variant leading-snug">
                    {t(lang, 'devLogToggleDesc')}
                  </span>
                </div>
                <input
                  type="checkbox"
                  checked={Boolean(launchDraft.devLog)}
                  onChange={(e) =>
                    commitLaunchDraft({ ...launchDraft, devLog: e.target.checked }, true)
                  }
                  className="accent-primary w-4 h-4 mt-0.5 shrink-0"
                />
              </label>

              <div className="grid grid-cols-1 md:grid-cols-2 gap-2.5">
                {/* Hi-Res Sleep Toggle */}
                <Tooltip
                  className="block"
                  text={t(lang, 'hiresSleepDesc')}
                >
                  <label className="p-3 rounded-lg bg-surface-container-low border border-outline-variant flex items-start justify-between gap-3 text-xs h-full">
                    <div className="flex flex-col gap-0.5">
                      <span className="text-on-surface font-semibold">
                        {t(lang, 'hiresSleepTitle')}
                      </span>
                      <span className="text-[11px] text-on-surface-variant leading-snug">
                        {lang === 'ru'
                          ? 'По умолчанию ВКЛ. Выключайте только для A/B-замеров системного времени CPU.'
                          : 'ON by default. Disable only for A/B CPU kernel-time testing.'}
                      </span>
                    </div>
                    <input
                      type="checkbox"
                      checked={launchDraft.hiresSleep !== false}
                      onChange={(e) =>
                        commitLaunchDraft({ ...launchDraft, hiresSleep: e.target.checked })
                      }
                      className="accent-primary w-4 h-4 mt-0.5 shrink-0"
                    />
                  </label>
                </Tooltip>

                {/* CPU Profile Toggle (gated by Dev Log) */}
                <Tooltip
                  className="block"
                  text={
                    lang === 'ru'
                      ? 'Включает LARP_CPU_PROFILE=1 (подетальный QPC-профилировщик каждого draw-вызова: ~3–5 мс/кадр нагрузки на CPU). Работает только при включённом Dev Log.'
                      : 'Enables LARP_CPU_PROFILE=1 (per-draw QPC profiling: ~3–5 ms/frame CPU overhead). Active only when Dev Log is enabled.'
                  }
                >
                  <label
                    className={`p-3 rounded-lg bg-surface-container-low border border-outline-variant flex items-start justify-between gap-3 text-xs h-full transition-opacity ${
                      !launchDraft.devLog ? 'opacity-50' : ''
                    }`}
                  >
                    <div className="flex flex-col gap-0.5">
                      <span className="text-on-surface font-semibold">{t(lang, 'cpuProfile')}</span>
                      <span className="text-[11px] text-on-surface-variant leading-snug">
                        {!launchDraft.devLog
                          ? t(lang, 'cpuProfileNeedsDevLog')
                          : lang === 'ru'
                            ? 'Включайте только для глубокой диагностики CPU (~3–5 мс/кадр).'
                            : 'Enable only for deep CPU profiling (~3–5 ms/frame cost).'}
                      </span>
                    </div>
                    <input
                      type="checkbox"
                      disabled={!launchDraft.devLog}
                      checked={Boolean(launchDraft.cpuProfile)}
                      onChange={(e) =>
                        commitLaunchDraft({ ...launchDraft, cpuProfile: e.target.checked })
                      }
                      className="accent-primary w-4 h-4 mt-0.5 shrink-0"
                    />
                  </label>
                </Tooltip>
              </div>
            </div>
          </div>
        </div>
      )}

      {/* =================================================================
          SUB-TAB 1.5: UNIFIED VISUAL GRAPHICS EDITOR (settings.ini + settings.xml)
         ================================================================= */}
      {subTab === 'graphics' && (
        <div key="graphics" className="animate-panel-enter flex flex-col gap-4">
          {/* Top Action & Status Bar */}
          <div className="bg-surface-container-lowest border border-outline-variant rounded-xl p-4 flex flex-wrap items-center justify-between gap-3">
            <div className="flex flex-col gap-1 min-w-0">
              <div className="flex flex-wrap items-center gap-2">
                <Icon name="palette" size={18} className="text-primary" />
                <h3 className="font-headline text-base font-bold text-on-surface">
                  {lang === 'ru'
                    ? 'Единый визуальный редактор графики GTA 6'
                    : 'Unified Visual Graphics Editor (GTA 6)'}
                </h3>
                {graphicsDirty && (
                  <span className="px-2 py-0.5 rounded-full bg-warning-container text-on-warning-container text-[11px] font-semibold">
                    {lang === 'ru' ? 'Есть несохранённые изменения' : 'Unsaved changes'}
                  </span>
                )}
              </div>
              <p className="text-xs text-on-surface-variant">
                {lang === 'ru'
                  ? 'Одновременно управляет реальными параметрами settings.ini ([untested] + [picture]) и settings.xml (<advancedGraphics> + <graphics>) с автобэкапами .orig.bak / .bak.'
                  : 'Simultaneously edits real settings.ini ([untested] + [picture]) and settings.xml (<advancedGraphics> + <graphics>) with automatic .orig.bak / .bak backups.'}
              </p>
            </div>

            <div className="flex flex-wrap items-center gap-2">
              <button
                type="button"
                disabled={graphicsSaving}
                onClick={() => void handleRestoreUnifiedOriginal()}
                className="inline-flex items-center gap-1.5 px-3 py-1.5 rounded-lg border border-outline-variant bg-surface-container-low text-xs font-semibold text-on-surface hover:border-secondary transition-colors disabled:opacity-50"
              >
                <Icon name="history" size={15} />
                <span>{lang === 'ru' ? 'Сбросить к оригиналу' : 'Restore Original'}</span>
              </button>

              <button
                type="button"
                disabled={graphicsLoading}
                onClick={() => void loadUnifiedGraphics()}
                className="p-1.5 rounded-lg border border-outline-variant text-on-surface hover:bg-surface-container-low disabled:opacity-50"
                title={lang === 'ru' ? 'Перечитать XML и INI' : 'Reload XML & INI'}
              >
                <Icon name="refresh" size={17} />
              </button>

              <button
                type="button"
                disabled={graphicsSaving}
                onClick={() => void handleSaveUnifiedGraphics()}
                className="inline-flex items-center gap-1.5 px-4 py-1.5 rounded-lg bg-primary text-on-primary text-xs font-semibold hover:bg-primary-container disabled:opacity-50"
              >
                <Icon name="save" size={16} />
                <span>
                  {graphicsSaving
                    ? '...'
                    : lang === 'ru'
                      ? 'Сохранить графику (XML + INI)'
                      : 'Save Graphics (XML + INI)'}
                </span>
              </button>
            </div>
          </div>

          {/* 1-Click Graphics Profiles Bar */}
          <div className="bg-surface-container-lowest border border-outline-variant rounded-xl p-4 flex flex-col gap-3">
            <div className="flex flex-wrap items-center justify-between gap-2">
              <span className="font-headline text-sm font-semibold text-on-surface">
                {lang === 'ru'
                  ? 'Готовые профили графики в 1 клик'
                  : '1-Click Graphics Profiles'}
              </span>
              <span className="font-mono text-[11px] text-on-surface-variant">
                XML: {unifiedDoc?.xml.exists ? 'OK' : lang === 'ru' ? 'создастся авто' : 'auto-create'} • INI:{' '}
                {unifiedDoc?.ini.exists ? 'OK' : lang === 'ru' ? 'создастся авто' : 'auto-create'}
              </span>
            </div>
            <div className="grid grid-cols-2 sm:grid-cols-3 lg:grid-cols-6 gap-2">
              {UNIFIED_GRAPHICS_PROFILES.map((prof) => {
                const isActive = graphicsActiveProfile === prof.id;
                return (
                  <button
                    key={prof.id}
                    type="button"
                    disabled={graphicsSaving}
                    onClick={() => void handleApplyUnifiedProfile(prof.id)}
                    className={`p-2.5 rounded-xl border text-left transition-all disabled:opacity-50 ${
                      isActive
                        ? 'border-primary bg-surface-variant/35 shadow-xs'
                        : 'border-outline-variant bg-surface-container-low hover:border-primary/50 hover:bg-surface-container'
                    }`}
                  >
                    <div className="text-xs font-bold text-on-surface">
                      {lang === 'ru' ? prof.labelRu : prof.labelEn}
                    </div>
                    <div className="text-[10px] text-on-surface-variant mt-0.5 leading-snug">
                      {lang === 'ru' ? prof.subRu : prof.subEn}
                    </div>
                  </button>
                );
              })}
            </div>
          </div>

          {/* 5 Visual Categories */}
          {graphicsLoading ? (
            <div className="bg-surface-container-lowest border border-outline-variant rounded-xl p-8 text-center text-sm text-on-surface-variant">
              ...
            </div>
          ) : (
            <div className="flex flex-col gap-4">
              {GRAPHICS_EDITOR_CATEGORIES.map((cat) => (
                <div
                  key={cat.id}
                  className="bg-surface-container-lowest border border-outline-variant rounded-xl p-4 flex flex-col gap-3"
                >
                  <div className="flex flex-wrap items-center justify-between gap-2 pb-2 border-b border-outline-variant">
                    <div className="flex items-center gap-2">
                      <Icon name={cat.icon} size={18} className="text-primary" />
                      <div>
                        <h4 className="font-headline text-sm font-bold text-on-surface">
                          {lang === 'ru' ? cat.titleRu : cat.titleEn}
                        </h4>
                        <p className="text-[11px] text-on-surface-variant">
                          {lang === 'ru' ? cat.descRu : cat.descEn}
                        </p>
                      </div>
                    </div>
                    <span className="font-mono text-[10px] px-2 py-0.5 rounded bg-surface-container-low border border-outline-variant text-on-surface-variant">
                      {cat.fields.length} {lang === 'ru' ? 'парам.' : 'params'}
                    </span>
                  </div>

                  <div className="grid grid-cols-1 sm:grid-cols-2 lg:grid-cols-3 gap-2.5">
                    {cat.fields.map((field) => {
                      const val = getGraphicsFieldValue(field);
                      const label = lang === 'ru' ? field.labelRu : field.labelEn;
                      const tip = lang === 'ru' ? field.tipRu : field.tipEn;

                      if (field.control === 'toggle') {
                        const checked = val.toLowerCase() === 'true' || val.toLowerCase() === 'on';
                        return (
                          <Tooltip key={field.id} className="block" text={tip}>
                            <label className="p-3 rounded-lg bg-surface-container-low border border-outline-variant flex items-center justify-between gap-3 hover:border-primary/50 transition-colors cursor-pointer">
                              <div className="min-w-0">
                                <div className="text-xs font-semibold text-on-surface truncate">
                                  {label}
                                </div>
                                <div className="font-mono text-[10px] text-on-surface-variant truncate">
                                  {field.target.toUpperCase()} • {field.key}
                                </div>
                              </div>
                              <input
                                type="checkbox"
                                checked={checked}
                                onChange={(e) =>
                                  setGraphicsFieldValue(
                                    field,
                                    field.target === 'xml'
                                      ? e.target.checked
                                        ? 'true'
                                        : 'false'
                                      : e.target.checked
                                        ? 'on'
                                        : 'off'
                                  )
                                }
                                className="w-4 h-4 accent-primary shrink-0"
                              />
                            </label>
                          </Tooltip>
                        );
                      }

                      if (field.control === 'slider') {
                        const parsed = Number.parseFloat(val);
                        const numVal = Number.isFinite(parsed)
                          ? parsed
                          : Number.parseFloat(field.defaultValue) || 1;
                        const dec = field.decimals ?? 2;
                        return (
                          <Tooltip key={field.id} className="block" text={tip}>
                            <div className="p-3 rounded-lg bg-surface-container-low border border-outline-variant flex flex-col gap-1.5 hover:border-primary/50 transition-colors">
                              <div className="flex items-center justify-between gap-2">
                                <span className="text-xs font-semibold text-on-surface truncate">
                                  {label}
                                </span>
                                <span className="font-mono text-xs text-primary font-semibold tabular-nums">
                                  {dec === 0 ? Math.round(numVal) : numVal.toFixed(dec)}
                                </span>
                              </div>
                              <input
                                type="range"
                                min={field.min ?? 0}
                                max={field.max ?? 10}
                                step={field.step ?? 0.05}
                                value={numVal}
                                onChange={(e) => {
                                  const n = Number(e.target.value);
                                  setGraphicsFieldValue(
                                    field,
                                    dec === 0 ? String(Math.round(n)) : n.toFixed(6)
                                  );
                                }}
                                className="w-full rw-slider"
                              />
                              <div className="flex items-center justify-between font-mono text-[10px] text-on-surface-variant">
                                <span>{field.key}</span>
                                <span>
                                  {field.min}–{field.max}
                                </span>
                              </div>
                            </div>
                          </Tooltip>
                        );
                      }

                      // Select control
                      const opts = field.options ?? [];
                      const hasCurrent = opts.some((o) => o.value === val);
                      return (
                        <Tooltip key={field.id} className="block" text={tip}>
                          <label className="p-3 rounded-lg bg-surface-container-low border border-outline-variant flex flex-col gap-1.5 hover:border-primary/50 transition-colors">
                            <div className="flex items-center justify-between gap-2">
                              <span className="text-xs font-semibold text-on-surface truncate">
                                {label}
                              </span>
                              <span className="font-mono text-[10px] text-on-surface-variant">
                                {field.target === 'ini' ? `[${field.section}]` : 'XML'}
                              </span>
                            </div>
                            <select
                              value={val}
                              onChange={(e) => setGraphicsFieldValue(field, e.target.value)}
                              className="px-2.5 py-1.5 rounded-md border border-outline-variant bg-surface-container-lowest font-mono text-xs text-on-surface focus:outline-none focus:border-primary"
                            >
                              {!hasCurrent && <option value={val}>{val}</option>}
                              {opts.map((o) => (
                                <option key={o.value} value={o.value}>
                                  {lang === 'ru' ? o.labelRu : o.labelEn}
                                </option>
                              ))}
                            </select>
                          </label>
                        </Tooltip>
                      );
                    })}
                  </div>
                </div>
              ))}
            </div>
          )}
        </div>
      )}

      {/* =================================================================
          SUB-TAB 2: settings.xml (RAGE — Clean Real Visual Editor)
         ================================================================= */}
      {subTab === 'xml' && (
        <div key="xml" className="animate-panel-enter flex flex-col gap-4">
          <div className="bg-surface-container-lowest border border-outline-variant rounded-xl p-4 flex flex-wrap items-center justify-between gap-3">
            <div className="min-w-0">
              <div className="flex flex-wrap items-center gap-2">
                <span className="font-mono text-xs text-on-surface break-all">
                  {xmlDoc?.path || 'settings.xml'}
                </span>
                {xmlDoc?.originalBackupExists && (
                  <span className="px-2 py-0.5 rounded-full bg-secondary-container text-on-secondary-container text-[11px] font-semibold">
                    {t(lang, 'xmlOrigReady')}
                  </span>
                )}
                {xmlDoc?.backupExists && (
                  <span className="px-2 py-0.5 rounded-full bg-success-container text-on-success-container text-[11px] font-semibold">
                    {t(lang, 'xmlBakReady')}
                  </span>
                )}
              </div>
              {xmlDoc?.exists && (
                <div className="font-mono text-[11px] text-on-surface-variant mt-0.5 tabular-nums">
                  {formatBytes(xmlDoc.sizeBytes)} • {xmlParams.length}{' '}
                  {lang === 'ru' ? 'реальных параметров' : 'real parameters'} •{' '}
                  {formatDate(xmlDoc.modifiedAt, lang)}
                </div>
              )}
            </div>

            <div className="flex flex-wrap items-center gap-2">
              {xmlDoc?.originalBackupExists && (
                <Tooltip
                  text={
                    lang === 'ru'
                      ? 'Восстановить исходный оригинальный settings.xml из settings.xml.orig.bak'
                      : 'Restore the original untouched settings.xml from settings.xml.orig.bak'
                  }
                >
                  <button
                    type="button"
                    disabled={xmlSaving}
                    onClick={() => void handleRestoreXmlOriginal()}
                    className="inline-flex items-center gap-1 px-3 py-1.5 rounded-lg border border-secondary/50 bg-secondary-container/40 text-xs font-semibold text-on-secondary-container hover:bg-secondary hover:text-on-secondary transition-colors disabled:opacity-50"
                  >
                    <Icon name="history" size={15} />
                    <span>{t(lang, 'xmlRestoreOrig')}</span>
                  </button>
                </Tooltip>
              )}

              {xmlDoc?.backupExists && (
                <Tooltip
                  text={
                    lang === 'ru'
                      ? 'Отменить последнее изменение — восстановить settings.xml.bak'
                      : 'Undo last edit — restore settings.xml from settings.xml.bak'
                  }
                >
                  <button
                    type="button"
                    disabled={xmlSaving}
                    onClick={() => void handleRestoreXmlBak()}
                    className="px-3 py-1.5 rounded-lg border border-outline-variant text-xs font-semibold text-on-surface hover:bg-surface-container-low disabled:opacity-50"
                  >
                    {t(lang, 'xmlRestoreBak')}
                  </button>
                </Tooltip>
              )}

              <Tooltip
                text={lang === 'ru' ? 'Перечитать settings.xml с диска' : 'Reload settings.xml from disk'}
              >
                <button
                  type="button"
                  disabled={xmlLoading}
                  onClick={() => void loadXml()}
                  className="p-1.5 rounded-lg border border-outline-variant text-on-surface hover:bg-surface-container-low"
                >
                  <Icon name="refresh" size={17} />
                </button>
              </Tooltip>

              <Tooltip
                text={
                  lang === 'ru'
                    ? 'Сохранить изменения в settings.xml (автоматически обновляет settings.xml.bak и сохраняет .orig.bak)'
                    : 'Save changes to settings.xml (automatically updates .bak and preserves .orig.bak)'
                }
              >
                <button
                  type="button"
                  disabled={xmlSaving || !xmlDoc?.exists}
                  onClick={() => void handleSaveXml()}
                  className="inline-flex items-center gap-1.5 px-4 py-1.5 rounded-lg bg-primary text-on-primary text-xs font-semibold hover:bg-primary-container disabled:opacity-50"
                >
                  <Icon name="save" size={16} />
                  <span>{t(lang, 'xmlSave')}</span>
                </button>
              </Tooltip>
            </div>
          </div>

          {xmlLoading ? (
            <div className="bg-surface-container-lowest border border-outline-variant rounded-xl p-8 text-center text-sm text-on-surface-variant">
              ...
            </div>
          ) : !xmlDoc?.exists ? (
            <div className="bg-surface-container-lowest border border-outline-variant rounded-xl p-6 text-sm text-on-surface-variant">
              {t(lang, 'xmlMissing')}
            </div>
          ) : (
            <div className="flex flex-col gap-4">
              {/* Standalone Graphics Profile Bar */}
              <div className="bg-surface-container-lowest border border-outline-variant rounded-xl p-4 flex flex-wrap items-center justify-between gap-3">
                <div className="flex flex-col gap-0.5">
                  <span className="font-headline text-sm font-semibold text-on-surface">
                    {t(lang, 'xmlProfilesTitle')}
                  </span>
                  <span className="text-xs text-on-surface-variant">
                    {lang === 'ru'
                      ? 'Меняет только проверенные ключи <advancedGraphics> (не затрагивает видеорежим, HDR, аудио и Async Compute).'
                      : 'Modifies only verified <advancedGraphics> keys (never touches display mode, HDR, audio, or Async Compute).'}
                  </span>
                </div>
                <div className="flex flex-wrap items-center gap-1.5">
                  {XML_PROFILES.map((profile) => {
                    const labelMap: Record<(typeof XML_PROFILES)[number], string> = {
                      stock: t(lang, 'xmlProfileStock'),
                      low: t(lang, 'xmlProfileLow'),
                      medium: t(lang, 'xmlProfileMedium'),
                      high: t(lang, 'xmlProfileHigh'),
                      ultra: t(lang, 'xmlProfileUltra'),
                    };
                    return (
                      <button
                        key={profile}
                        type="button"
                        disabled={xmlSaving}
                        onClick={() => void handleApplyXmlProfile(profile)}
                        className="px-3.5 py-1.5 rounded-lg border border-outline-variant bg-surface-container-low text-xs font-semibold text-on-surface hover:border-primary hover:bg-surface-variant/40 hover:text-primary transition-colors disabled:opacity-50"
                      >
                        {labelMap[profile]}
                      </button>
                    );
                  })}
                </div>
              </div>

              <div className="bg-surface-container-lowest border border-outline-variant rounded-xl p-5 flex flex-col gap-3">
                <h3 className="font-headline text-sm font-semibold text-on-surface">
                  {t(lang, 'xmlKeyParams')}
                </h3>
                <div className="grid grid-cols-1 sm:grid-cols-2 lg:grid-cols-3 gap-2.5">
                  {keyXmlParams.map(renderXmlControl)}
                </div>

                <div className="pt-2 border-t border-outline-variant flex items-center justify-between">
                  <Tooltip
                    text={
                      lang === 'ru'
                        ? 'Показать все реальные параметры движка RAGE, считанные из вашего settings.xml'
                        : 'Show every real RAGE parameter parsed from your settings.xml'
                    }
                  >
                    <button
                      type="button"
                      onClick={() => setXmlAdvancedOpen((v) => !v)}
                      className="inline-flex items-center gap-1.5 px-3.5 py-2 rounded-lg border border-primary/40 bg-surface-variant/25 text-primary text-xs font-semibold hover:bg-surface-variant/45"
                    >
                      <Icon name={xmlAdvancedOpen ? 'expand_less' : 'expand_more'} size={18} />
                      <span>
                        {xmlAdvancedOpen ? t(lang, 'xmlCloseAdvanced') : t(lang, 'xmlOpenAdvanced')}{' '}
                        ({xmlParams.length})
                      </span>
                    </button>
                  </Tooltip>
                </div>
              </div>

              {xmlAdvancedOpen && (
                <div className="bg-surface-container-lowest border border-outline-variant rounded-xl p-5 flex flex-col gap-4 animate-panel-enter">
                  <input
                    type="text"
                    value={xmlSearch}
                    onChange={(e) => setXmlSearch(e.target.value)}
                    placeholder={t(lang, 'iniSearch')}
                    className="px-3 py-2 rounded-lg border border-outline-variant bg-surface-container-low text-sm text-on-surface focus:outline-none focus:border-primary"
                  />

                  {(
                    [
                      { id: 'render', title: t(lang, 'xmlGroupRender') },
                      { id: 'shadows_rt', title: t(lang, 'xmlGroupShadowsRt') },
                      { id: 'textures_lod', title: t(lang, 'xmlGroupTexturesLod') },
                      { id: 'video_misc', title: t(lang, 'xmlGroupVideoMisc') },
                    ] as const
                  ).map((grp) => {
                    const items = groupedXmlParams[grp.id];
                    if (!items || items.length === 0) return null;
                    return (
                      <div key={grp.id} className="flex flex-col gap-2.5">
                        <h4 className="font-headline text-sm font-semibold text-on-surface border-b border-outline-variant pb-1">
                          {grp.title} ({items.length})
                        </h4>
                        <div className="grid grid-cols-1 sm:grid-cols-2 lg:grid-cols-3 gap-2.5">
                          {items.map(renderXmlControl)}
                        </div>
                      </div>
                    );
                  })}
                </div>
              )}
            </div>
          )}
        </div>
      )}

      {/* =================================================================
          SUB-TAB 3: settings.ini (F10)
         ================================================================= */}
      {subTab === 'ini' && (
        <div key="ini" className="animate-panel-enter flex flex-col gap-4">
          <div className="bg-surface-container-lowest border border-outline-variant rounded-xl p-4 flex flex-wrap items-center justify-between gap-3">
            <div className="min-w-0">
              <div className="font-mono text-xs text-on-surface break-all">
                {iniDoc?.path || 'settings.ini'}
              </div>
              {iniDoc?.exists && (
                <div className="font-mono text-[11px] text-on-surface-variant mt-0.5 tabular-nums">
                  {formatBytes(iniDoc.sizeBytes)} • {iniEntries.length}{' '}
                  {lang === 'ru' ? 'ключей' : 'keys'} • {formatDate(iniDoc.modifiedAt, lang)}
                </div>
              )}
            </div>
            <div className="flex items-center gap-2">
              <Tooltip
                text={lang === 'ru' ? 'Перечитать settings.ini с диска' : 'Reload settings.ini from disk'}
              >
                <button
                  type="button"
                  onClick={() => void loadIni()}
                  disabled={iniLoading}
                  className="p-1.5 rounded-lg border border-outline-variant text-on-surface hover:bg-surface-container-low"
                >
                  <Icon name="refresh" size={17} />
                </button>
              </Tooltip>
              <Tooltip
                text={
                  lang === 'ru'
                    ? 'Сохранить settings.ini, не удаляя комментарии (создаёт settings.ini.bak)'
                    : 'Save settings.ini preserving all comments (creates settings.ini.bak)'
                }
              >
                <button
                  type="button"
                  disabled={iniSaving || !iniDoc?.exists}
                  onClick={() => void handleSaveIni()}
                  className="inline-flex items-center gap-1.5 px-4 py-1.5 rounded-lg bg-primary text-on-primary text-xs font-semibold hover:bg-primary-container disabled:opacity-50"
                >
                  <Icon name="save" size={16} />
                  <span>{t(lang, 'iniSave')}</span>
                </button>
              </Tooltip>
            </div>
          </div>

          {iniLoading ? (
            <div className="bg-surface-container-lowest border border-outline-variant rounded-xl p-8 text-center text-sm text-on-surface-variant">
              ...
            </div>
          ) : !iniDoc?.exists ? (
            <div className="bg-surface-container-lowest border border-outline-variant rounded-xl p-6 text-sm text-on-surface-variant">
              {t(lang, 'iniMissing')}
            </div>
          ) : (
            <div className="bg-surface-container-lowest border border-outline-variant rounded-xl p-5 flex flex-col gap-4">
              <input
                type="text"
                value={iniSearch}
                onChange={(e) => setIniSearch(e.target.value)}
                placeholder={t(lang, 'iniSearch')}
                className="px-3 py-2 rounded-lg border border-outline-variant bg-surface-container-low text-sm text-on-surface focus:outline-none focus:border-primary"
              />

              {groupedIni.map(([section, entries]) => (
                <div key={section} className="flex flex-col gap-2.5">
                  <h4 className="font-mono text-sm font-semibold text-primary border-b border-outline-variant pb-1">
                    [{section}] ({entries.length})
                  </h4>
                  <div className="grid grid-cols-1 md:grid-cols-2 gap-3">
                    {entries.map((entry) => (
                      <Tooltip
                        key={`${entry.section}.${entry.key}`}
                        className="block"
                        text={
                          entry.description ||
                          (lang === 'ru'
                            ? `Параметр [${entry.section}] ${entry.key} из меню F10`
                            : `F10 menu setting [${entry.section}] ${entry.key}`)
                        }
                      >
                        <div className="p-3 rounded-lg bg-surface-container-low border border-outline-variant flex flex-col gap-1.5 hover:border-primary/50 transition-colors">
                          <span className="font-mono text-xs font-semibold text-on-surface">
                            {entry.key}
                          </span>
                          {entry.allowedValues.length > 0 ? (
                            <select
                              value={entry.value}
                              onChange={(e) =>
                                updateIniEntry(entry.section, entry.key, e.target.value)
                              }
                              className="px-2.5 py-1.5 rounded-md border border-outline-variant bg-surface-container-lowest font-mono text-xs text-on-surface focus:outline-none focus:border-primary"
                            >
                              {!entry.allowedValues.includes(entry.value) && (
                                <option value={entry.value}>{entry.value}</option>
                              )}
                              {entry.allowedValues.map((val) => (
                                <option key={val} value={val}>
                                  {val}
                                </option>
                              ))}
                            </select>
                          ) : (
                            <input
                              type="text"
                              value={entry.value}
                              onChange={(e) =>
                                updateIniEntry(entry.section, entry.key, e.target.value)
                              }
                              className="px-2.5 py-1.5 rounded-md border border-outline-variant bg-surface-container-lowest font-mono text-xs text-on-surface focus:outline-none focus:border-primary"
                            />
                          )}
                          {entry.description && (
                            <p className="text-[11px] text-on-surface-variant leading-snug line-clamp-2">
                              {entry.description}
                            </p>
                          )}
                        </div>
                      </Tooltip>
                    ))}
                  </div>
                </div>
              ))}
            </div>
          )}
        </div>
      )}

      {/* =================================================================
          SUB-TAB 4: TOOLS & LOGS
         ================================================================= */}
      {subTab === 'tools' && (
        <div key="tools" className="animate-panel-enter grid grid-cols-12 gap-4 items-start">
          <div className="col-span-12 lg:col-span-5 flex flex-col gap-4">
            {/* Storage Folder */}
            <div className="bg-surface-container-lowest border border-outline-variant rounded-xl p-4 flex flex-col gap-2.5">
              <div className="flex items-center justify-between gap-2">
                <h3 className="font-headline text-sm font-semibold text-on-surface">
                  {t(lang, 'storageEffective')}
                </h3>
                {(config.storageDir.trim() || defaultStorageDir) && (
                  <button
                    type="button"
                    onClick={() =>
                      void api.openFolder(config.storageDir.trim() || defaultStorageDir)
                    }
                    className="text-xs font-semibold text-primary hover:underline"
                  >
                    {lang === 'ru' ? 'Открыть' : 'Open'}
                  </button>
                )}
              </div>
              <div className="p-2.5 rounded-lg bg-surface-container-low border border-outline-variant font-mono text-[11px] text-on-surface break-all">
                {config.storageDir.trim() || defaultStorageDir || '%LOCALAPPDATA%\\larp'}
              </div>
              <div className="flex flex-wrap items-center gap-2">
                <Tooltip
                  text={
                    lang === 'ru'
                      ? 'Выбрать другую папку для хранения сохранений, кэшей шейдеров и логов'
                      : 'Choose another folder for saves, shader caches, and logs'
                  }
                >
                  <button
                    type="button"
                    onClick={() => void handleBrowseStorage()}
                    className="inline-flex items-center gap-1.5 px-3 py-1.5 rounded-lg border border-outline-variant bg-surface-container-lowest text-xs font-semibold text-on-surface hover:bg-surface-container"
                  >
                    <Icon name="folder_open" size={15} />
                    <span>{t(lang, 'browse')}</span>
                  </button>
                </Tooltip>
                {config.storageDir.trim().length > 0 && (
                  <Tooltip
                    text={
                      lang === 'ru'
                        ? 'Вернуть стандартный путь Windows (%LOCALAPPDATA%\\larp)'
                        : 'Revert to default Windows folder (%LOCALAPPDATA%\\larp)'
                    }
                  >
                    <button
                      type="button"
                      onClick={() => void handleResetStorage()}
                      className="inline-flex items-center gap-1 px-2.5 py-1.5 rounded-lg border border-outline-variant bg-surface-container-low text-xs font-semibold text-on-surface-variant hover:text-on-surface"
                    >
                      <Icon name="restart_alt" size={15} />
                      <span>{t(lang, 'storageDefaultBtn')}</span>
                    </button>
                  </Tooltip>
                )}
              </div>
            </div>

            {/* Cache Status & Shader Compilation Tools */}
            <div className="bg-surface-container-lowest border border-outline-variant rounded-xl p-4 flex flex-col gap-3">
              <div className="flex items-center justify-between gap-2">
                <div className="flex items-center gap-2">
                  <h3 className="font-headline text-sm font-semibold text-on-surface">
                    {t(lang, 'toolsCacheTitle')}
                  </h3>
                  {effectiveCacheStatus && (
                    <span
                      className={`px-2 py-0.5 rounded-full text-[10px] font-mono font-semibold ${
                        effectiveCacheStatus.isWarmed
                          ? 'bg-success-container text-on-success-container'
                          : 'bg-warning-container text-on-warning-container'
                      }`}
                    >
                      {effectiveCacheStatus.isWarmed
                        ? t(lang, 'cacheWarmed')
                        : t(lang, 'cacheNotWarmed')}
                    </span>
                  )}
                </div>
                {effectiveCacheStatus?.cacheDir && (
                  <button
                    type="button"
                    onClick={() => void api.openFolder(effectiveCacheStatus.cacheDir)}
                    className="text-xs font-semibold text-primary hover:underline"
                  >
                    {lang === 'ru' ? 'Открыть' : 'Open'}
                  </button>
                )}
              </div>

              {effectiveCacheStatus && (
                <div className="grid grid-cols-2 gap-2 text-xs font-mono tabular-nums">
                  <div className="p-2 rounded-lg bg-surface-container-low border border-outline-variant">
                    <div className="text-[11px] text-on-surface-variant">shaders.pak</div>
                    <div className="text-on-surface">
                      {formatBytes(effectiveCacheStatus.shadersPakBytes)}
                    </div>
                    <div className="text-[10px] text-secondary">
                      {effectiveCacheStatus.packedShaderCount.toLocaleString(
                        lang === 'ru' ? 'ru-RU' : 'en-US'
                      )}{' '}
                      {lang === 'ru' ? 'шейдеров' : 'shaders'}
                    </div>
                  </div>
                  <div className="p-2 rounded-lg bg-surface-container-low border border-outline-variant">
                    <div className="text-[11px] text-on-surface-variant">blobs.pak</div>
                    <div className="text-on-surface">
                      {formatBytes(effectiveCacheStatus.blobsPakBytes)}
                    </div>
                    <div className="text-[10px] text-secondary">
                      {effectiveCacheStatus.packedBlobCount.toLocaleString(
                        lang === 'ru' ? 'ru-RU' : 'en-US'
                      )}{' '}
                      PSO
                    </div>
                  </div>
                  <div className="p-2 rounded-lg bg-surface-container-low border border-outline-variant">
                    <div className="text-[11px] text-on-surface-variant">Loose files</div>
                    <div className="text-on-surface">
                      {effectiveCacheStatus.looseShaderFiles} sh /{' '}
                      {effectiveCacheStatus.looseBlobFiles} bl
                    </div>
                  </div>
                  <div className="p-2 rounded-lg bg-surface-container-low border border-outline-variant">
                    <div className="text-[11px] text-on-surface-variant">Total cache</div>
                    <div className="text-on-surface">
                      {formatBytes(effectiveCacheStatus.totalCacheBytes)}
                    </div>
                  </div>
                </div>
              )}

              {effectiveCacheStatus?.activeBlobDir && (
                <div className="text-[10px] font-mono text-on-surface-variant break-all px-2 py-1 rounded bg-surface-container-low border border-outline-variant/60">
                  {effectiveCacheStatus.activeBlobDir}
                </div>
              )}

              {/* Live Compile Progress & Action inside Tools */}
              {compileProgress && (
                <div className="p-2.5 rounded-lg bg-surface-container-low border border-secondary/40 flex flex-col gap-1.5">
                  <div className="flex items-center justify-between gap-2 text-xs">
                    <span className="font-semibold text-secondary">
                      {getCompilePhaseLabel(compileProgress.phase, lang)}
                    </span>
                    <span className="font-mono tabular-nums text-on-surface">
                      {Math.round(compileProgress.percent)}%
                    </span>
                  </div>
                  <div className="font-mono text-[11px] text-on-surface-variant break-words">
                    {compileProgress.error || compileProgress.message}
                  </div>
                  <ProgressBar
                    percent={compileProgress.percent}
                    accent={compileProgress.phase === 'packing' ? 'primary' : 'secondary'}
                    compact
                  />
                </div>
              )}

              <div className="flex flex-col gap-2">
                {isCompiling ? (
                  <button
                    type="button"
                    onClick={onCancelShaderCompile}
                    className="w-full inline-flex items-center justify-center gap-1.5 px-3.5 py-2 rounded-lg bg-error text-white text-xs font-semibold hover:opacity-90"
                  >
                    <Icon name="cancel" size={16} />
                    <span>{t(lang, 'cancelCompile')}</span>
                  </button>
                ) : (
                  <Tooltip
                    className="block"
                    text={
                      lang === 'ru'
                        ? 'Предкомпилировать все стартовые шейдеры (Пакет 1 ~60k PSO) и автоматически упаковать в shaders.pak / blobs.pak'
                        : 'Pre-compile all startup shaders (Batch 1 ~60k PSOs) and automatically pack shaders.pak / blobs.pak'
                    }
                  >
                    <button
                      type="button"
                      disabled={toolBusy !== null || processStatus.running}
                      onClick={onCompileAllShaders}
                      className="w-full inline-flex items-center justify-center gap-1.5 px-3.5 py-2 rounded-lg bg-primary text-on-primary text-xs font-semibold hover:bg-primary-container disabled:opacity-50"
                    >
                      <Icon name="bolt" size={16} filled />
                      <span>{t(lang, 'compileAllShaders')}</span>
                    </button>
                  </Tooltip>
                )}

                <Tooltip
                  className="block"
                  text={
                    lang === 'ru'
                      ? 'Собрать сотни отдельных файлов шейдеров и пайплайнов в быстрые архивы shaders.pak и blobs.pak — сильно ускоряет запуск GTA 6'
                      : 'Merge loose shader & pipeline files into shaders.pak and blobs.pak for much faster GTA 6 startup'
                  }
                >
                  <button
                    type="button"
                    disabled={toolBusy !== null || isCompiling}
                    onClick={() => void handleRunPackCache()}
                    className="w-full inline-flex items-center justify-center gap-1.5 px-3.5 py-2 rounded-lg bg-secondary text-on-secondary text-xs font-semibold hover:opacity-90 disabled:opacity-50"
                  >
                    <Icon name="inventory_2" size={16} />
                    <span>{toolBusy === 'pack-cache' ? '...' : t(lang, 'packCacheBtn')}</span>
                  </button>
                </Tooltip>
              </div>

              <p className="text-[11px] text-on-surface-variant leading-snug">
                {t(lang, 'compileBatchNoteBody')}
              </p>
            </div>

            {/* NVIDIA Shader Heap */}
            {(() => {
              const recMb =
                nvStatus?.recommendedMb ??
                ((diagnostics?.primaryGpu?.vramMib ?? 0) >= 11264 ? 2048 : 1024);
              const isNotApplicable = nvStatus
                ? nvStatus.statusKind === 'not_applicable' || nvStatus.isNvidia === false
                : Boolean(
                    diagnostics?.primaryGpu && diagnostics.primaryGpu.vendorId !== 0x10de
                  );
              const isUnavailable = Boolean(nvStatus && !isNotApplicable && !nvStatus.available);
              const isOversized = nvStatus?.statusKind === 'oversized_for_vram';
              const isPartial = nvStatus?.statusKind === 'partial_exe';
              const isSuboptimal = nvStatus?.statusKind === 'suboptimal_low';
              const statusHint = isNotApplicable
                ? lang === 'ru'
                  ? 'Видеокарта не NVIDIA — профиль буфера шейдеров NVIDIA не требуется.'
                  : 'Non-NVIDIA GPU — NVIDIA shader heap profile is not required.'
                : nvStatus
                  ? isUnavailable
                    ? lang === 'ru'
                      ? 'Исполняемый файл порта не найден — укажите путь к бинарнику порта, чтобы проверить или настроить буфер шейдеров NVIDIA.'
                      : 'Port executable not found — configure the port binary path first to inspect or apply the NVIDIA shader heap profile.'
                    : nvStatus.ok
                      ? lang === 'ru'
                        ? `Оптимально для вашей видеокарты (${recMb} MiB).`
                        : `Optimal for your GPU (${recMb} MiB).`
                      : isOversized
                        ? lang === 'ru'
                          ? `Текущее значение ${nvStatus.currentMb ?? 2048} MiB избыточно для видеокарты 8–10 ГБ (лишний расход VRAM). Рекомендуется снизить до ${recMb} MiB.`
                          : `Current ${nvStatus.currentMb ?? 2048} MiB is oversized for an 8–10 GB GPU (wastes VRAM). Lowering to ${recMb} MiB is recommended.`
                        : isPartial
                          ? lang === 'ru'
                            ? `Профиль настроен только для другого exe, а активный бинарник порта работает с 512 MiB по умолчанию. Нажмите кнопку ниже, чтобы применить ${recMb} MiB.`
                            : `Profile is only set for another exe; the active port binary is still at the 512 MiB default. Click below to apply ${recMb} MiB.`
                          : isSuboptimal
                            ? lang === 'ru'
                              ? `Текущее значение ${nvStatus.currentMb ?? 1024} MiB меньше рекомендуемых ${recMb} MiB для видеокарт 12 ГБ+.`
                              : `Current ${nvStatus.currentMb ?? 1024} MiB is below the ${recMb} MiB recommended for 12 GB+ GPUs.`
                            : lang === 'ru'
                              ? `Буфер шейдеров драйвера на стандартных 512 MiB — рекомендуется ${recMb} MiB для защиты от вылетов Device Lost.`
                              : `Driver shader heap is at the 512 MiB default — ${recMb} MiB is recommended to prevent Device Lost crashes.`
                  : null;
              const applyLabel = isNotApplicable
                ? lang === 'ru'
                  ? 'Не требуется (не NVIDIA)'
                  : 'Not required (non-NVIDIA)'
                : isOversized
                  ? lang === 'ru'
                    ? `Снизить до ${recMb} MiB (Админ / UAC)`
                    : `Lower to ${recMb} MiB (Admin / UAC)`
                  : lang === 'ru'
                    ? `Настроить ${recMb} MiB (Админ / UAC)`
                    : `Apply ${recMb} MiB (Admin / UAC)`;
              return (
                <div className="bg-surface-container-lowest border border-outline-variant rounded-xl p-4 flex flex-col gap-3">
                  <div className="flex items-center justify-between gap-2">
                    <h3 className="font-headline text-sm font-semibold text-on-surface">
                      {t(lang, 'nvProfileTitle')}
                    </h3>
                    {(nvStatus || isNotApplicable) && (
                      <span
                        className={`px-2 py-0.5 rounded-full text-[11px] font-mono font-semibold ${
                          isNotApplicable
                            ? 'bg-surface-container border border-outline-variant text-on-surface-variant'
                            : nvStatus?.ok
                              ? 'bg-success-container text-on-success-container'
                              : 'bg-warning-container text-on-warning-container'
                        }`}
                      >
                        {isNotApplicable
                          ? 'N/A'
                          : nvStatus?.ok
                            ? `OK (${nvStatus.currentMb ?? recMb} MiB)`
                            : 'CHECK'}
                      </span>
                    )}
                  </div>
                  {statusHint && (
                    <div className="text-xs text-on-surface-variant">{statusHint}</div>
                  )}
                  {nvStatus && (
                    <pre className="p-2.5 rounded-lg bg-surface-container-low border border-outline-variant font-mono text-[11px] text-on-surface-variant whitespace-pre-wrap break-all">
                      {nvStatus.rawOutput}
                    </pre>
                  )}
                  <Tooltip
                    className="block"
                    text={
                      isNotApplicable
                        ? lang === 'ru'
                          ? 'Настройка буфера шейдеров NVIDIA (0x001ABC0F) применяется только к видеокартам NVIDIA и не требуется для вашей видеокарты.'
                          : 'NVIDIA shader heap setting (0x001ABC0F) only applies to NVIDIA GPUs and is not required for your GPU.'
                        : lang === 'ru'
                          ? `Настраивает буфер шейдеров драйвера NVIDIA (0x001ABC0F) на рекомендуемые ${recMb} MiB (1024 MiB для 8–10 ГБ, 2048 MiB для 12 ГБ+) через запрос прав администратора.`
                          : `Sets NVIDIA driver shader heap (0x001ABC0F) to the recommended ${recMb} MiB (1024 MiB for 8–10 GB GPUs, 2048 MiB for 12 GB+) via UAC.`
                    }
                  >
                    <button
                      type="button"
                      disabled={toolBusy !== null || isNotApplicable || isUnavailable}
                      onClick={() => void handleApplyNvProfile(recMb)}
                      className="w-full inline-flex items-center justify-center gap-1.5 px-3.5 py-2 rounded-lg border border-primary text-primary hover:bg-primary hover:text-on-primary text-xs font-semibold disabled:opacity-50"
                    >
                      <Icon name="admin_panel_settings" size={16} />
                      <span>{applyLabel}</span>
                    </button>
                  </Tooltip>
                </div>
              );
            })()}

            {/* Zip Logs */}
            <div className="bg-surface-container-lowest border border-outline-variant rounded-xl p-4 flex flex-col gap-2.5">
              <Tooltip
                className="block"
                text={
                  lang === 'ru'
                    ? 'Собрать свежие логи, settings.ini и краш-отчёты в один .zip архив для отправки разработчикам'
                    : 'Bundle recent logs, settings.ini, and crash reports into one .zip archive for troubleshooting'
                }
              >
                <button
                  type="button"
                  disabled={toolBusy !== null}
                  onClick={() => void handleRunZipLogs()}
                  className="w-full inline-flex items-center justify-center gap-1.5 px-3.5 py-2 rounded-lg border border-outline-variant bg-surface-container-low text-xs font-semibold text-on-surface hover:bg-surface-container disabled:opacity-50"
                >
                  <Icon name="archive" size={16} />
                  <span>{toolBusy === 'zip-logs' ? '...' : t(lang, 'zipLogsBtn')}</span>
                </button>
              </Tooltip>
              {toolOutput && (
                <pre className="p-2.5 rounded-lg bg-surface-container-low border border-outline-variant font-mono text-[11px] text-on-surface whitespace-pre-wrap break-all max-h-40 overflow-y-auto">
                  {toolOutput}
                </pre>
              )}
            </div>
          </div>

          {/* Right 7-col: Log Viewer */}
          <div className="col-span-12 lg:col-span-7 bg-surface-container-lowest border border-outline-variant rounded-xl p-4 flex flex-col gap-3">
            <div className="flex flex-wrap items-center justify-between gap-2">
              <div className="flex items-center gap-2">
                <h3 className="font-headline text-sm font-semibold text-on-surface">
                  {t(lang, 'liveLogTitle')}
                </h3>
                {config.launchOptions.devLog && (
                  <button
                    type="button"
                    onClick={() => onToggleDevLog(false)}
                    className="inline-flex items-center gap-1 px-2 py-0.5 rounded-full bg-surface-variant border border-primary/40 text-primary text-[11px] font-semibold hover:opacity-85"
                  >
                    <span>{t(lang, 'devLogOn')}</span>
                  </button>
                )}
              </div>

              <div className="flex items-center gap-2">
                <select
                  value={selectedLogPath}
                  onChange={(e) => setSelectedLogPath(e.target.value)}
                  className="max-w-[260px] px-2.5 py-1 rounded-lg border border-outline-variant bg-surface-container-low font-mono text-xs text-on-surface"
                >
                  <option value="__live__">{t(lang, 'liveStreamOption')}</option>
                  {recentLogs.map((lf) => (
                    <option key={lf.path} value={lf.path}>
                      {lf.name} ({formatBytes(lf.sizeBytes)})
                    </option>
                  ))}
                </select>
                {selectedLogPath === '__live__' && (
                  <button
                    type="button"
                    onClick={onClearLiveLogs}
                    className="px-2.5 py-1 rounded-lg border border-outline-variant text-xs font-semibold text-on-surface-variant hover:text-on-surface"
                  >
                    {lang === 'ru' ? 'Очистить' : 'Clear'}
                  </button>
                )}
                <Tooltip
                  text={
                    lang === 'ru'
                      ? 'Скопировать текущий лог в буфер обмена'
                      : 'Copy current log to clipboard'
                  }
                >
                  <button
                    type="button"
                    onClick={() => {
                      const text =
                        selectedLogPath === '__live__' ? liveLogs.join('\n') : fileLogContent;
                      void navigator.clipboard.writeText(text).then(() =>
                        onNotify('info', lang === 'ru' ? 'Лог скопирован' : 'Log copied')
                      );
                    }}
                    className="p-1 rounded-lg border border-outline-variant text-on-surface hover:bg-surface-container-low"
                  >
                    <Icon name="content_copy" size={16} />
                  </button>
                </Tooltip>
                <button
                  type="button"
                  onClick={() => void loadTools()}
                  className="p-1 rounded-lg border border-outline-variant text-on-surface hover:bg-surface-container-low"
                >
                  <Icon name="refresh" size={16} />
                </button>
              </div>
            </div>

            {/* Informational Banner when Dev Log is disabled */}
            {!config.launchOptions.devLog && (
              <div className="p-3.5 rounded-xl bg-surface-container-low border border-outline-variant flex flex-wrap items-center justify-between gap-3">
                <div className="flex items-start gap-2.5 min-w-0 flex-1">
                  <Icon
                    name="visibility_off"
                    size={18}
                    className="text-on-surface-variant mt-0.5 shrink-0"
                  />
                  <div className="flex flex-col gap-0.5">
                    <span className="text-xs font-semibold text-on-surface">
                      {t(lang, 'devLogDisabledBannerTitle')}
                    </span>
                    <span className="text-xs text-on-surface-variant leading-snug">
                      {t(lang, 'devLogDisabledBannerBody')}
                    </span>
                  </div>
                </div>
                <button
                  type="button"
                  onClick={() => onToggleDevLog(true)}
                  className="inline-flex items-center gap-1.5 px-3.5 py-1.5 rounded-lg bg-primary text-on-primary text-xs font-semibold hover:bg-primary-container shrink-0"
                >
                  <Icon name="terminal" size={15} />
                  <span>{t(lang, 'enableDevLogBtn')}</span>
                </button>
              </div>
            )}

            <pre className="p-3.5 rounded-lg bg-surface-container-low border border-outline-variant font-mono text-[11px] text-on-surface leading-relaxed h-[460px] overflow-auto whitespace-pre-wrap break-all">
              {selectedLogPath === '__live__'
                ? liveLogs.length > 0
                  ? liveLogs.join('\n')
                  : !config.launchOptions.devLog
                    ? lang === 'ru'
                      ? 'Dev Log выключен: живой поток логов не собирается (0 накладных расходов). Нажмите «Включить Dev Log» выше перед следующим запуском.'
                      : 'Dev Log is disabled: live process log streaming is off (0 overhead). Click "Enable Dev Log" above before your next launch.'
                    : lang === 'ru'
                      ? 'Живой вывод rage-workshop-port.exe появится здесь после запуска GTA 6.'
                      : 'Live rage-workshop-port.exe output will stream here once GTA 6 is launched.'
                : fileLogContent || '...'}
            </pre>
          </div>
        </div>
      )}
    </div>
  );
};
