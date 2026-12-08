import React, { useCallback, useEffect, useMemo, useState } from 'react';
import type {
  CacheStatus,
  IniEntry,
  LauncherConfig,
  LaunchOptions,
  LaunchPresetInfo,
  LogFileInfo,
  NvProfileStatus,
  SettingsIniDoc,
  SettingsXmlDoc,
  SystemDiagnostics,
  XmlParam,
} from '../types';
import { api, formatBytes, formatDate } from '../lib/api';
import { t } from '../i18n/translations';
import { Icon } from '../components/Icon';
import { Tooltip } from '../components/Tooltip';

interface ConfigsTabProps {
  config: LauncherConfig;
  presets: LaunchPresetInfo[];
  diagnostics: SystemDiagnostics | null;
  liveLogs: string[];
  onClearLiveLogs: () => void;
  onUpdateConfig: (next: LauncherConfig) => Promise<void>;
  onNotify: (kind: 'info' | 'success' | 'warning' | 'error', msg: string) => void;
}

type SubTab = 'launch' | 'xml' | 'ini' | 'tools';

const KEY_XML_KEYS = new Set([
  'lodScale',
  'grassLod',
  'rtDynamicShadows',
  'rtLODLightShadows',
  'rtAmbientOcclusion',
  'rtReflections',
  'rayTracedReflections',
  'asyncComputeEnabled',
  'vrsEnabled',
  'waterReflectionSSR',
  'manualMipBias',
  'maxTexUpgradesPerFrame',
  'trafficDensity',
  'pedDensity',
]);

const XML_META: Record<string, { ru: string; en: string; tipRu: string; tipEn: string }> = {
  lodScale: {
    ru: 'Масштаб детализации (LOD)',
    en: 'LOD Scale',
    tipRu: 'Дальность прорисовки геометрии зданий и объектов. Снижение (0.6–0.85) уменьшает нагрузку на CPU и число вызовов отрисовки.',
    tipEn: 'Geometry detail distance multiplier. Lowering (0.6–0.85) reduces CPU draw calls.',
  },
  grassLod: {
    ru: 'Дальность травы (Grass LOD)',
    en: 'Grass LOD',
    tipRu: 'Дальность и плотность растительности. Понижение ощутимо повышает FPS на природе и в парках.',
    tipEn: 'Foliage distance & density. Lowering boosts FPS around vegetation.',
  },
  rtDynamicShadows: {
    ru: 'RT динамические тени',
    en: 'RT Dynamic Shadows',
    tipRu: 'Трассировка лучей для динамических теней. Отключение значительно снижает нагрузку на GPU и VRAM.',
    tipEn: 'Ray-traced dynamic shadows. Disabling noticeably frees GPU & VRAM.',
  },
  rtLODLightShadows: {
    ru: 'RT тени дальних источников света',
    en: 'RT Distant Light Shadows',
    tipRu: 'Тени с трассировкой лучей от удалённых фонарей и фар. Отключение ускоряет ночные сцены.',
    tipEn: 'Ray-traced shadows from distant lights. Disabling improves night FPS.',
  },
  rtAmbientOcclusion: {
    ru: 'RT фоновое затенение (RTAO)',
    en: 'RT Ambient Occlusion',
    tipRu: 'Реалистичные контактные тени с трассировкой лучей. Высокая стоимость для GPU.',
    tipEn: 'Ray-traced contact ambient occlusion. Heavy GPU cost.',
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
  waterReflectionSSR: {
    ru: 'Отражения на воде (SSR)',
    en: 'Water SSR Reflections',
    tipRu: 'Экранные отражения на поверхности воды. Снижение/отключение экономит GPU в прибрежных зонах.',
    tipEn: 'Screen-space water reflections. Disabling helps near beaches and canals.',
  },
  manualMipBias: {
    ru: 'Сдвиг Mip-уровней текстур',
    en: 'Manual Mip Bias',
    tipRu: 'Отрицательные значения (-0.5) делают текстуры резче, положительные (+0.5..+1.0) экономят VRAM.',
    tipEn: 'Negative values sharpen textures; positive values reduce VRAM pressure.',
  },
  maxTexUpgradesPerFrame: {
    ru: 'Макс. подгрузок текстур за кадр',
    en: 'Max Texture Upgrades / Frame',
    tipRu: 'Лимит стриминга новых текстур за 1 кадр. Уменьшение сглаживает микрофризы при быстрой езде.',
    tipEn: 'Limits texture streaming uploads per frame. Lower values reduce driving stutters.',
  },
};

export const ConfigsTab: React.FC<ConfigsTabProps> = ({
  config,
  presets,
  diagnostics,
  liveLogs,
  onClearLiveLogs,
  onUpdateConfig,
  onNotify,
}) => {
  const lang = config.language;
  const [subTab, setSubTab] = useState<SubTab>('launch');

  const [launchDraft, setLaunchDraft] = useState<LaunchOptions>(config.launchOptions);
  const [savingLaunch, setSavingLaunch] = useState(false);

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
  const [cacheStatus, setCacheStatus] = useState<CacheStatus | null>(null);
  const [nvStatus, setNvStatus] = useState<NvProfileStatus | null>(
    diagnostics?.nvShaderHeapStatus ?? null
  );
  const [toolBusy, setToolBusy] = useState<string | null>(null);
  const [toolOutput, setToolOutput] = useState<string>('');
  const [recentLogs, setRecentLogs] = useState<LogFileInfo[]>([]);
  const [selectedLogPath, setSelectedLogPath] = useState<string>('__live__');
  const [fileLogContent, setFileLogContent] = useState<string>('');

  useEffect(() => {
    setLaunchDraft(config.launchOptions);
  }, [config.launchOptions]);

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
      setCacheStatus(cache);
      setRecentLogs(logs);
      setNvStatus(nv);
      setDefaultStorageDir(defStorage);
    } catch (err) {
      onNotify('error', String(err));
    }
  }, [onNotify]);

  useEffect(() => {
    if (subTab === 'xml' && !xmlDoc) void loadXml();
    if (subTab === 'ini' && !iniDoc) void loadIni();
    if (subTab === 'tools') void loadTools();
  }, [subTab, xmlDoc, iniDoc, loadXml, loadIni, loadTools]);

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

  const adjustBudgetForConsole = (
    budget: number | null,
    consoleModel: 'series-s' | 'series-x',
    frameGen: string,
    resolution: string
  ): number | null => {
    if (budget === null) return null;
    const heavy =
      (frameGen && frameGen !== 'off') ||
      resolution === '2560x1440' ||
      resolution === '3840x2160';
    if (consoleModel === 'series-x' && budget === 2816) {
      return heavy ? 3328 : 3456;
    }
    if (consoleModel === 'series-s' && (budget === 3328 || budget === 3456)) {
      return 2816;
    }
    return budget;
  };

  const applyPresetToDraft = (preset: LaunchPresetInfo) => {
    setLaunchDraft({
      ...preset.options,
      console: launchDraft.console,
      controls: launchDraft.controls,
      streamBudgetMb: adjustBudgetForConsole(
        preset.options.streamBudgetMb,
        launchDraft.console,
        preset.options.frameGen,
        preset.options.resolution
      ),
    });
  };

  const handleSaveLaunch = async () => {
    setSavingLaunch(true);
    try {
      await onUpdateConfig({ ...config, launchOptions: launchDraft });
      onNotify(
        'success',
        lang === 'ru' ? 'Параметры запуска сохранены' : 'Launch settings saved'
      );
    } catch (err) {
      onNotify('error', String(err));
    } finally {
      setSavingLaunch(false);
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
            (XML_META[p.key]?.ru.toLowerCase().includes(q) ?? false)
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

    if (
      isFloat &&
      (param.key.toLowerCase().includes('lod') ||
        param.key.toLowerCase().includes('density') ||
        param.key.toLowerCase().includes('bias'))
    ) {
      const num = Number.parseFloat(param.value);
      const min = param.key.toLowerCase().includes('bias') ? -2 : 0;
      const max = 2;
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
              step={0.05}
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
      tipRu: 'Пресеты FPS, разрешение, DLSS/FSR, генерация кадров, Reflex, VRS и управление',
      tipEn: 'FPS presets, resolution, DLSS/FSR, Frame Gen, Reflex, VRS, and controls',
    },
    {
      id: 'xml',
      icon: 'tune',
      label: t(lang, 'subXml'),
      tipRu: 'Реальные графические параметры движка RAGE (LOD, RT-тени, текстуры) из settings.xml',
      tipEn: 'Real RAGE engine graphics parameters (LOD, RT shadows, textures) from settings.xml',
    },
    {
      id: 'ini',
      icon: 'sliders',
      label: t(lang, 'subIni'),
      tipRu: 'Реальные настройки меню F10 порта из файла settings.ini с сохранением комментариев',
      tipEn: 'Real port F10 settings from settings.ini with comment preservation',
    },
    {
      id: 'tools',
      icon: 'build',
      label: t(lang, 'subTools'),
      tipRu: 'Папка хранилища, упаковка кэша шейдеров (pack-cache), профиль NVIDIA Shader Heap и просмотр логов',
      tipEn: 'Storage folder, shader cache packer (pack-cache), NVIDIA Shader Heap setup, and logs',
    },
  ];

  const vramMib = diagnostics?.primaryGpu?.vramMib ?? 0;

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
            <div className="flex flex-wrap items-center justify-between gap-2">
              <h3 className="font-headline text-base font-semibold text-on-surface">
                {t(lang, 'launchSettingsTitle')}
              </h3>
              <Tooltip
                text={
                  lang === 'ru'
                    ? 'Сохранить выбранные параметры запуска в launcher-config.json'
                    : 'Save launch parameters to launcher-config.json'
                }
              >
                <button
                  type="button"
                  disabled={savingLaunch}
                  onClick={() => void handleSaveLaunch()}
                  className="inline-flex items-center gap-1.5 px-4 py-2 rounded-lg bg-primary text-on-primary text-sm font-semibold hover:bg-primary-container disabled:opacity-50"
                >
                  <Icon name="save" size={17} />
                  <span>{t(lang, 'saveLaunchSettings')}</span>
                </button>
              </Tooltip>
            </div>

            <div className="grid grid-cols-1 md:grid-cols-2 xl:grid-cols-3 gap-2.5">
              {presets.map((p) => {
                const selected = launchDraft.presetId === p.id;
                return (
                  <Tooltip key={p.id} className="block" text={lang === 'ru' ? p.descRu : p.descEn}>
                    <button
                      type="button"
                      onClick={() => applyPresetToDraft(p)}
                      className={`rw-card-hover w-full text-left p-3.5 rounded-xl border flex flex-col gap-1.5 ${
                        selected
                          ? 'border-primary bg-surface-variant/30'
                          : 'border-outline-variant bg-surface-container-low hover:bg-surface-container'
                      }`}
                    >
                      <div className="flex items-center justify-between gap-2">
                        <span className="font-headline text-sm font-semibold text-on-surface">
                          {lang === 'ru' ? p.nameRu : p.nameEn}
                        </span>
                        <span className="font-mono text-[10px] px-1.5 py-0.5 rounded bg-surface-container-lowest border border-outline-variant text-secondary font-semibold shrink-0">
                          {p.badge}
                        </span>
                      </div>
                      <p className="text-xs text-on-surface-variant leading-snug">
                        {lang === 'ru' ? p.descRu : p.descEn}
                      </p>
                    </button>
                  </Tooltip>
                );
              })}
            </div>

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
                      setLaunchDraft({
                        ...launchDraft,
                        console: nextConsole,
                        streamBudgetMb: adjustBudgetForConsole(
                          launchDraft.streamBudgetMb,
                          nextConsole,
                          launchDraft.frameGen,
                          launchDraft.resolution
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
                    ? 'Итоговое разрешение окна игры (LARP_RESOLUTION). Для 8 ГБ видеокарт рекомендуется 1920×1080.'
                    : 'Final output resolution (LARP_RESOLUTION). 1920×1080 is recommended for 8 GB GPUs.'
                }
              >
                <label className="flex flex-col gap-1 text-xs font-semibold text-on-surface-variant">
                  <span>{t(lang, 'resolution')}</span>
                  <select
                    value={launchDraft.resolution}
                    onChange={(e) => setLaunchDraft({ ...launchDraft, resolution: e.target.value })}
                    className="px-3 py-2 rounded-lg border border-outline-variant bg-surface-container-low font-mono text-sm text-on-surface"
                  >
                    <option value="1280x720">1280×720</option>
                    <option value="1600x900">1600×900</option>
                    <option value="1920x1080">1920×1080</option>
                    <option value="2560x1440">2560×1440</option>
                    <option value="3840x2160">3840×2160</option>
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
                          setLaunchDraft({
                            ...launchDraft,
                            streamBudgetMb: e.target.checked
                              ? null
                              : adjustBudgetForConsole(
                                  2816,
                                  launchDraft.console,
                                  launchDraft.frameGen,
                                  launchDraft.resolution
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
                      setLaunchDraft({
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
                        setLaunchDraft({
                          ...launchDraft,
                          upscaler: 'off',
                          frameGen: 'off',
                        });
                      } else {
                        setLaunchDraft({ ...launchDraft, upscaler: nextUpscaler });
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
                      setLaunchDraft({ ...launchDraft, upscalerScale: e.target.value })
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
                      setLaunchDraft({ ...launchDraft, dlssPreset: e.target.value })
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
                    ? 'Генерация промежуточных кадров (LARP_FRAME_GENERATION): 2× для RTX 40+/FSR/Ditto, 3×–6× Multi-Frame Gen для RTX 50 Blackwell или MVFG. Если апскейлер был выключен, автоматически включит DLSS Native (DLAA), чтобы FG не простаивал с 0 кадров.'
                    : 'Frame Generation multiplier (LARP_FRAME_GENERATION): 2× for RTX 40+/FSR/Ditto, 3×–6× MFG for RTX 50 Blackwell or MVFG. Auto-enables DLSS Native (DLAA) if upscaler was Off so FG never generates 0 frames.'
                }
              >
                <label className="flex flex-col gap-1 text-xs font-semibold text-on-surface-variant">
                  <span>{t(lang, 'frameGen')}</span>
                  <select
                    value={launchDraft.frameGen}
                    onChange={(e) => {
                      const nextFg = e.target.value;
                      if (nextFg !== 'off' && launchDraft.upscaler === 'off') {
                        setLaunchDraft({
                          ...launchDraft,
                          frameGen: nextFg,
                          upscaler: 'dlss',
                          upscalerScale: 'native',
                        });
                      } else {
                        setLaunchDraft({ ...launchDraft, frameGen: nextFg });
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
                    onChange={(e) => setLaunchDraft({ ...launchDraft, reflex: e.target.value })}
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
                    onChange={(e) => setLaunchDraft({ ...launchDraft, vrs: e.target.value })}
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
                    onChange={(e) => setLaunchDraft({ ...launchDraft, titleProfile: e.target.value })}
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
                    ? 'Удержание дальности детализации мира (LARP_LOD_SCALE): 0.75 снижает число HD-объектов и экономит CPU/VRAM. При активном профиле Balanced/Turbo рекомендуется оставить Default во избежание двойного снижения (< 0.35).'
                    : 'World object detail distance hold (LARP_LOD_SCALE): 0.75 cuts HD drawables to save CPU/VRAM. Leave at Default when Scene Profile is Balanced/Turbo to avoid compounding below 0.35.'
                }
              >
                <label className="flex flex-col gap-1 text-xs font-semibold text-on-surface-variant">
                  <span>{t(lang, 'lodScale')}</span>
                  <select
                    value={launchDraft.lodScale}
                    onChange={(e) => setLaunchDraft({ ...launchDraft, lodScale: e.target.value })}
                    className="px-3 py-2 rounded-lg border border-outline-variant bg-surface-container-low text-sm text-on-surface"
                  >
                    <option value="default">Default ({lang === 'ru' ? 'По профилю' : 'Title / Profile'})</option>
                    <option value="0.5">0.5× ({lang === 'ru' ? 'Макс. FPS' : 'Max FPS'})</option>
                    <option value="0.75">0.75× ({lang === 'ru' ? 'Оптимум 8 ГБ' : '8 GB Balanced'})</option>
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
                      setLaunchDraft({ ...launchDraft, textureDetail: e.target.value })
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
                    onChange={(e) => setLaunchDraft({ ...launchDraft, controls: e.target.value })}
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
                      setLaunchDraft({ ...launchDraft, framePriority: e.target.value })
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
                      setLaunchDraft({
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
                      setLaunchDraft({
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
                    ? 'Движок генерации кадров (LARP_FRAME_GENERATOR: DLSS / FSR / MVFG / Ditto) и бэкенд Streamline / NGX (передаётся через LARP_FG_BACKEND только для DLSS FG).'
                    : 'Frame generator engine (LARP_FRAME_GENERATOR: DLSS / FSR / MVFG / Ditto) and Streamline / NGX backend (emitted via LARP_FG_BACKEND for DLSS FG only).'
                }
              >
                <label className="flex flex-col gap-1 text-xs font-semibold text-on-surface-variant">
                  <span>FG Generator / Backend</span>
                  <div className="grid grid-cols-2 gap-2">
                    <select
                      value={launchDraft.frameGenerator}
                      disabled={launchDraft.frameGen === 'off'}
                      onChange={(e) =>
                        setLaunchDraft({ ...launchDraft, frameGenerator: e.target.value })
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
                      onChange={(e) => setLaunchDraft({ ...launchDraft, fgBackend: e.target.value })}
                      className="px-2 py-2 rounded-lg border border-outline-variant bg-surface-container-low text-xs text-on-surface disabled:opacity-50"
                    >
                      <option value="streamline">Streamline</option>
                      <option value="ngx">NGX (Native)</option>
                    </select>
                  </div>
                </label>
              </Tooltip>
            </div>

            <div className="grid grid-cols-1 md:grid-cols-2 gap-2.5 pt-2">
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
                      setLaunchDraft({ ...launchDraft, trickleCompute: e.target.checked })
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
                      setLaunchDraft({ ...launchDraft, tricklePause3d: e.target.checked })
                    }
                    className="accent-primary w-4 h-4 shrink-0"
                  />
                </label>
              </Tooltip>

              <Tooltip
                className="block"
                text={
                  lang === 'ru'
                    ? 'Логирование фризов [SPIKE] (> 65 мс) уже включено всегда с 0% потери FPS. Эта галочка включает LARP_CPU_PROFILE=1 (подетальный QPC-профилировщик каждого draw-вызова: ~3–5 мс/кадр нагрузки на CPU — включайте только для глубокой диагностики CPU).'
                    : '[SPIKE] freeze logging (> 65 ms) is already enabled by default at 0% FPS cost. This toggle enables LARP_CPU_PROFILE=1 (per-draw QPC profiling: ~3–5 ms/frame CPU overhead — enable only for deep CPU profiling).'
                }
              >
                <label className="p-3 rounded-lg bg-surface-container-low border border-outline-variant flex items-center justify-between gap-2 text-xs">
                  <span className="text-on-surface font-medium">{t(lang, 'cpuProfile')}</span>
                  <input
                    type="checkbox"
                    checked={launchDraft.cpuProfile}
                    onChange={(e) => setLaunchDraft({ ...launchDraft, cpuProfile: e.target.checked })}
                    className="accent-primary w-4 h-4 shrink-0"
                  />
                </label>
              </Tooltip>

              <Tooltip
                className="block"
                text={
                  lang === 'ru'
                    ? 'После завершения пресета FirstLaunchCompile автоматически упаковывает разрозненные шейдеры в быстрые shaders.pak / blobs.pak.'
                    : 'Automatically runs pack-cache after FirstLaunchCompile exits to merge loose shaders into fast .pak archives.'
                }
              >
                <label className="p-3 rounded-lg bg-surface-container-low border border-outline-variant flex items-center justify-between gap-2 text-xs">
                  <span className="text-on-surface font-medium">{t(lang, 'autoPackCompile')}</span>
                  <input
                    type="checkbox"
                    checked={launchDraft.autoPackAfterCompile}
                    onChange={(e) =>
                      setLaunchDraft({ ...launchDraft, autoPackAfterCompile: e.target.checked })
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
                      setLaunchDraft({ ...launchDraft, dspReverb: e.target.checked })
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
                      setLaunchDraft({ ...launchDraft, noTearing: e.target.checked })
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
                  <span className="text-on-surface font-medium">{t(lang, 'fastReplaceShaders')}</span>
                  <input
                    type="checkbox"
                    checked={launchDraft.fastReplaceShaders}
                    onChange={(e) =>
                      setLaunchDraft({ ...launchDraft, fastReplaceShaders: e.target.checked })
                    }
                    className="accent-primary w-4 h-4 shrink-0"
                  />
                </label>
              </Tooltip>
            </div>
          </div>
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
              {xmlDoc?.backupExists && (
                <Tooltip
                  text={
                    lang === 'ru'
                      ? 'Восстановить предыдущую рабочую версию файла из settings.xml.bak'
                      : 'Restore previous settings.xml from settings.xml.bak backup'
                  }
                >
                  <button
                    type="button"
                    disabled={xmlSaving}
                    onClick={() => void handleRestoreXmlBak()}
                    className="px-3 py-1.5 rounded-lg border border-outline-variant text-xs font-semibold text-on-surface hover:bg-surface-container-low"
                  >
                    {t(lang, 'xmlRestoreBak')}
                  </button>
                </Tooltip>
              )}

              <Tooltip text={lang === 'ru' ? 'Перечитать settings.xml с диска' : 'Reload settings.xml from disk'}>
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
                    ? 'Сохранить изменения в settings.xml (автоматически обновляет settings.xml.bak)'
                    : 'Save changes to settings.xml (automatically updates settings.xml.bak)'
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
              <Tooltip text={lang === 'ru' ? 'Перечитать settings.ini с диска' : 'Reload settings.ini from disk'}>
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

            {/* Cache Status */}
            <div className="bg-surface-container-lowest border border-outline-variant rounded-xl p-4 flex flex-col gap-3">
              <div className="flex items-center justify-between">
                <h3 className="font-headline text-sm font-semibold text-on-surface">
                  {t(lang, 'toolsCacheTitle')}
                </h3>
                {cacheStatus?.cacheDir && (
                  <button
                    type="button"
                    onClick={() => void api.openFolder(cacheStatus.cacheDir)}
                    className="text-xs font-semibold text-primary hover:underline"
                  >
                    {lang === 'ru' ? 'Открыть' : 'Open'}
                  </button>
                )}
              </div>
              {cacheStatus && (
                <div className="grid grid-cols-2 gap-2 text-xs font-mono tabular-nums">
                  <div className="p-2 rounded-lg bg-surface-container-low border border-outline-variant">
                    <div className="text-[11px] text-on-surface-variant">shaders.pak</div>
                    <div className="text-on-surface">{formatBytes(cacheStatus.shadersPakBytes)}</div>
                  </div>
                  <div className="p-2 rounded-lg bg-surface-container-low border border-outline-variant">
                    <div className="text-[11px] text-on-surface-variant">blobs.pak</div>
                    <div className="text-on-surface">{formatBytes(cacheStatus.blobsPakBytes)}</div>
                  </div>
                  <div className="p-2 rounded-lg bg-surface-container-low border border-outline-variant">
                    <div className="text-[11px] text-on-surface-variant">Loose files</div>
                    <div className="text-on-surface">
                      {cacheStatus.looseShaderFiles} sh / {cacheStatus.looseBlobFiles} bl
                    </div>
                  </div>
                  <div className="p-2 rounded-lg bg-surface-container-low border border-outline-variant">
                    <div className="text-[11px] text-on-surface-variant">Total cache</div>
                    <div className="text-on-surface">{formatBytes(cacheStatus.totalCacheBytes)}</div>
                  </div>
                </div>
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
                  disabled={toolBusy !== null}
                  onClick={() => void handleRunPackCache()}
                  className="w-full inline-flex items-center justify-center gap-1.5 px-3.5 py-2 rounded-lg bg-secondary text-on-secondary text-xs font-semibold hover:opacity-90 disabled:opacity-50"
                >
                  <Icon name="inventory_2" size={16} />
                  <span>{toolBusy === 'pack-cache' ? '...' : t(lang, 'packCacheBtn')}</span>
                </button>
              </Tooltip>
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
              <h3 className="font-headline text-sm font-semibold text-on-surface">
                {t(lang, 'liveLogTitle')}
              </h3>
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
                <Tooltip text={lang === 'ru' ? 'Скопировать текущий лог в буфер обмена' : 'Copy current log to clipboard'}>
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

            <pre className="p-3.5 rounded-lg bg-surface-container-low border border-outline-variant font-mono text-[11px] text-on-surface leading-relaxed h-[460px] overflow-auto whitespace-pre-wrap break-all">
              {selectedLogPath === '__live__'
                ? liveLogs.length > 0
                  ? liveLogs.join('\n')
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
