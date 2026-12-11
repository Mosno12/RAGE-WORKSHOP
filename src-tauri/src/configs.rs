use std::collections::HashMap;
use std::fs;
use std::path::{Path, PathBuf};

use chrono::{DateTime, Utc};
use quick_xml::events::Event;
use quick_xml::Reader;

use crate::config::resolve_larp_title_data_dir;
use crate::models::{
    IniEntry, LauncherConfig, SettingsIniDoc, SettingsXmlDoc, UnifiedGraphicsDoc, XmlParam,
};

pub fn resolve_settings_xml_path(cfg: &LauncherConfig) -> PathBuf {
    let data_override = cfg
        .ports
        .iter()
        .find(|p| p.id == cfg.active_port_id)
        .map(|p| p.data_dir.as_str())
        .unwrap_or("");
    let (_, title_dir) = resolve_larp_title_data_dir(cfg, data_override);
    title_dir.join("storage").join("settings").join("settings.xml")
}

pub fn resolve_settings_ini_path(cfg: &LauncherConfig) -> PathBuf {
    let data_override = cfg
        .ports
        .iter()
        .find(|p| p.id == cfg.active_port_id)
        .map(|p| p.data_dir.as_str())
        .unwrap_or("");
    let (_, title_dir) = resolve_larp_title_data_dir(cfg, data_override);
    title_dir.join("settings.ini")
}

fn classify_xml_group(section: &str, key: &str) -> &'static str {
    let k = key.to_ascii_lowercase();
    if section == "video" || section == "audio" {
        return "video_misc";
    }
    if k.contains("shadow") || k.starts_with("rt") || k.contains("ssro") {
        return "shadows_rt";
    }
    if k.contains("tex") || k.contains("lod") || k.contains("mip") || k.contains("cull") || k.contains("vehicle") || k.contains("grass") {
        return "textures_lod";
    }
    "render"
}

fn infer_value_type(val: &str) -> &'static str {
    let t = val.trim();
    if t == "true" || t == "false" {
        "bool"
    } else if t.parse::<i64>().is_ok() {
        "int"
    } else if t.parse::<f64>().is_ok() {
        "float"
    } else {
        "string"
    }
}

pub fn parse_settings_xml_str(raw: &str) -> Result<Vec<XmlParam>, String> {
    let mut reader = Reader::from_str(raw);
    reader.config_mut().trim_text(true);
    let mut buf = Vec::new();
    let mut stack: Vec<String> = Vec::new();
    let mut params = Vec::new();

    loop {
        match reader.read_event_into(&mut buf) {
            Ok(Event::Start(ref e)) => {
                let name = String::from_utf8_lossy(e.name().as_ref()).to_string();
                stack.push(name);
            }
            Ok(Event::End(_)) => {
                stack.pop();
            }
            Ok(Event::Empty(ref e)) => {
                let tag = String::from_utf8_lossy(e.name().as_ref()).to_string();
                if tag == "versionMajor" || tag == "versionMinor" {
                    buf.clear();
                    continue;
                }
                let section = stack
                    .last()
                    .cloned()
                    .unwrap_or_else(|| "root".to_string());
                if !matches!(
                    section.as_str(),
                    "graphics" | "advancedGraphics" | "video" | "audio" | "population"
                ) {
                    buf.clear();
                    continue;
                }
                for attr in e.attributes().flatten() {
                    if attr.key.as_ref() == b"value" {
                        let val = attr
                            .unescape_value()
                            .map(|c| c.into_owned())
                            .unwrap_or_default();
                        params.push(XmlParam {
                            group: classify_xml_group(&section, &tag).into(),
                            value_type: infer_value_type(&val).into(),
                            section: section.clone(),
                            key: tag.clone(),
                            value: val,
                        });
                    }
                }
            }
            Ok(Event::Eof) => break,
            Err(e) => return Err(format!("XML parse error at {}: {e}", reader.error_position())),
            _ => {}
        }
        buf.clear();
    }
    Ok(params)
}

pub fn original_backup_path(path: &Path) -> PathBuf {
    path.with_extension("xml.orig.bak")
}

pub fn load_settings_xml(path: &Path) -> Result<SettingsXmlDoc, String> {
    let path_str = path.to_string_lossy().to_string();
    let bak = path.with_extension("xml.bak");
    let orig_bak = original_backup_path(path);
    if !path.is_file() {
        return Ok(SettingsXmlDoc {
            path: path_str,
            exists: false,
            backup_exists: bak.is_file(),
            original_backup_exists: orig_bak.is_file(),
            modified_at: None,
            size_bytes: 0,
            raw_xml: String::new(),
            params: Vec::new(),
        });
    }
    let raw_xml = fs::read_to_string(path).map_err(|e| format!("Read settings.xml: {e}"))?;
    let meta = fs::metadata(path).ok();
    let size_bytes = meta.as_ref().map(|m| m.len()).unwrap_or(0);
    let modified_at = meta
        .and_then(|m| m.modified().ok())
        .map(|t| DateTime::<Utc>::from(t).to_rfc3339());
    let params = parse_settings_xml_str(&raw_xml)?;
    Ok(SettingsXmlDoc {
        path: path_str,
        exists: true,
        backup_exists: bak.is_file(),
        original_backup_exists: orig_bak.is_file(),
        modified_at,
        size_bytes,
        raw_xml,
        params,
    })
}

pub fn default_baseline_settings_xml() -> String {
    r#"<?xml version="1.0" encoding="UTF-8"?>

<rage__fwSystemSettingsCollection>
  <versionMajor value="6" />
  <versionMinor value="0" />
  <graphics>
    <versionMajor value="6" />
    <versionMinor value="0" />
    <gamma value="19" />
    <cityDensity value="1.000000" />
    <pedVarietyMultiplier value="1.000000" />
    <vehicleVarietyMultiplier value="1.000000" />
  </graphics>
  <advancedGraphics>
    <versionMajor value="6" />
    <versionMinor value="0" />
    <asyncComputeEnabled value="true" />
    <damageModelsEnabled value="true" />
    <decorationResolutionShift value="1" />
    <directionalScreenSpaceShadowQuality value="0.000000" />
    <grassLod value="0.800000" />
    <lodScale value="1.000000" />
    <texLodScale_SLOD1 value="4.000000" />
    <texLodScale_SLOD2 value="8.000000" />
    <texLodScale_SLOD3 value="16.000000" />
    <texLodScale_SLOD4 value="32.000000" />
    <smallCullThreshold value="1.000000" />
    <maxTexUpgradesPerFrame value="5" />
    <lensFlaresScreenResDivExponent value="2" />
    <motionBlur value="true" />
    <rtLODLightShadows value="false" />
    <rtDynamicShadows value="true" />
    <shadowAlphaTintedShadows value="false" />
    <shadowLongShadows value="false" />
    <shadowParticleShadows value="true" />
    <ssroSampleCount value="2" />
    <transferQueuesEnabled value="true" />
    <treeTessellationEnabled value="false" />
    <vehicleHDCount value="0" />
    <volumetricsRaymarchResolutionUnclamped value="false" />
    <waterReflectionResX value="512" />
    <waterReflectionResY value="256" />
    <waterReflectionSSR value="true" />
    <worldHeightShadowQuality value="0.000000" />
    <vrsEnabled value="false" />
  </advancedGraphics>
  <video>
    <versionMajor value="6" />
    <versionMinor value="0" />
    <vSync value="2" />
  </video>
  <audio>
    <versionMajor value="6" />
    <versionMinor value="0" />
    <lowFrequencySoundUpdate value="false" />
  </audio>
</rage__fwSystemSettingsCollection>
"#
    .to_string()
}

fn escape_xml_attr(val: &str) -> String {
    val.replace('&', "&amp;")
        .replace('"', "&quot;")
        .replace('<', "&lt;")
        .replace('>', "&gt;")
}

/// Applies typed parameter updates in-place inside `raw_xml`, preserving formatting,
/// section nesting, and untouched tags like `<uiResolution>` and `<videoCardDescription>`.
/// Also inserts any missing keys before the closing tag of their section (and creates
/// missing sections before `</rage__fwSystemSettingsCollection>`).
pub fn apply_xml_updates(raw_xml: &str, updates: &[XmlParam]) -> Result<String, String> {
    let mut map: HashMap<(String, String), String> = HashMap::new();
    let mut ordered_updates: Vec<(String, String, String)> = Vec::new();
    for u in updates {
        let key = (u.section.clone(), u.key.clone());
        if !map.contains_key(&key) {
            ordered_updates.push((u.section.clone(), u.key.clone(), u.value.clone()));
        } else if let Some(slot) = ordered_updates
            .iter_mut()
            .find(|(s, k, _)| s == &u.section && k == &u.key)
        {
            slot.2 = u.value.clone();
        }
        map.insert(key, u.value.clone());
    }

    let line_ending = if raw_xml.contains("\r\n") { "\r\n" } else { "\n" };
    let mut current_section = String::new();
    let mut current_indent = "    ".to_string();
    let mut applied: std::collections::HashSet<(String, String)> = std::collections::HashSet::new();
    let mut out_lines: Vec<String> = Vec::new();

    for line in raw_xml.lines() {
        let trimmed = line.trim();
        let mut closed_section: Option<String> = None;
        for sec in ["graphics", "advancedGraphics", "video", "audio", "population"] {
            if trimmed == format!("<{sec}>") {
                current_section = sec.to_string();
                let sec_indent_len = line.len() - line.trim_start().len();
                current_indent = format!("{}  ", &line[..sec_indent_len]);
            } else if trimmed == format!("</{sec}>") && current_section == sec {
                closed_section = Some(sec.to_string());
            }
        }

        if let Some(sec) = closed_section {
            // Insert any missing keys belonging to `sec` right before `</sec>`
            for (u_sec, u_key, u_val) in &ordered_updates {
                if u_sec == &sec && !applied.contains(&(u_sec.clone(), u_key.clone())) {
                    let escaped = escape_xml_attr(u_val);
                    out_lines.push(format!("{current_indent}<{u_key} value=\"{escaped}\" />"));
                    applied.insert((u_sec.clone(), u_key.clone()));
                }
            }
            current_section.clear();
            out_lines.push(line.to_string());
            continue;
        }

        // Before root closing tag, create any completely missing sections that have pending updates
        if trimmed == "</rage__fwSystemSettingsCollection>" {
            let mut missing_secs: Vec<String> = Vec::new();
            for (u_sec, u_key, _) in &ordered_updates {
                if !applied.contains(&(u_sec.clone(), u_key.clone()))
                    && !missing_secs.contains(u_sec)
                {
                    missing_secs.push(u_sec.clone());
                }
            }
            for sec in missing_secs {
                out_lines.push(format!("  <{sec}>"));
                for (u_sec, u_key, u_val) in &ordered_updates {
                    if u_sec == &sec && !applied.contains(&(u_sec.clone(), u_key.clone())) {
                        let escaped = escape_xml_attr(u_val);
                        out_lines.push(format!("    <{u_key} value=\"{escaped}\" />"));
                        applied.insert((u_sec.clone(), u_key.clone()));
                    }
                }
                out_lines.push(format!("  </{sec}>"));
            }
            out_lines.push(line.to_string());
            continue;
        }

        let mut replaced = None;
        if !current_section.is_empty() && trimmed.starts_with('<') && trimmed.ends_with("/>") {
            let inner = trimmed.trim_start_matches('<').trim_end_matches("/>").trim();
            if let Some((tag, rest)) = inner.split_once(char::is_whitespace) {
                let indent_len = line.len() - line.trim_start().len();
                current_indent = line[..indent_len].to_string();
                let lookup = (current_section.clone(), tag.to_string());
                if let Some(new_val) = map.get(&lookup) {
                    if rest.contains("value=\"") {
                        let indent = &line[..indent_len];
                        let escaped = escape_xml_attr(new_val);
                        replaced = Some(format!("{indent}<{tag} value=\"{escaped}\" />"));
                        applied.insert(lookup);
                    }
                }
            }
        }
        out_lines.push(replaced.unwrap_or_else(|| line.to_string()));
    }

    let updated = out_lines.join(line_ending);
    // Validate well-formedness before returning.
    parse_settings_xml_str(&updated)?;
    Ok(updated)
}

pub fn save_settings_xml_params(
    path: &Path,
    updates: &[XmlParam],
    auto_backup: bool,
) -> Result<SettingsXmlDoc, String> {
    let raw = if path.is_file() {
        fs::read_to_string(path).map_err(|e| format!("Read settings.xml: {e}"))?
    } else {
        default_baseline_settings_xml()
    };
    let updated = apply_xml_updates(&raw, updates)?;
    save_settings_xml_raw(path, &updated, auto_backup)
}

pub fn save_settings_xml_raw(
    path: &Path,
    raw_xml: &str,
    auto_backup: bool,
) -> Result<SettingsXmlDoc, String> {
    parse_settings_xml_str(raw_xml)?;
    if let Some(parent) = path.parent() {
        fs::create_dir_all(parent).map_err(|e| format!("Create settings dir: {e}"))?;
    }
    if path.is_file() {
        // Immutable one-time original backup created before the very first modification.
        let orig_bak = original_backup_path(path);
        if !orig_bak.is_file() {
            fs::copy(path, &orig_bak)
                .map_err(|e| format!("Backup settings.xml.orig.bak failed: {e}"))?;
        }
        if auto_backup {
            let bak = path.with_extension("xml.bak");
            fs::copy(path, &bak).map_err(|e| format!("Backup settings.xml.bak failed: {e}"))?;
        }
    }
    let tmp = path.with_extension("xml.tmp");
    fs::write(&tmp, raw_xml).map_err(|e| format!("Write settings.xml.tmp: {e}"))?;
    fs::rename(&tmp, path).map_err(|e| format!("Replace settings.xml: {e}"))?;
    load_settings_xml(path)
}

pub fn restore_settings_xml_backup(path: &Path) -> Result<SettingsXmlDoc, String> {
    let bak = path.with_extension("xml.bak");
    if !bak.is_file() {
        return Err("settings.xml.bak backup not found".into());
    }
    fs::copy(&bak, path).map_err(|e| format!("Restore settings.xml.bak failed: {e}"))?;
    load_settings_xml(path)
}

pub fn restore_settings_xml_original_at(path: &Path) -> Result<SettingsXmlDoc, String> {
    let orig_bak = original_backup_path(path);
    if orig_bak.is_file() {
        fs::copy(&orig_bak, path)
            .map_err(|e| format!("Restore settings.xml.orig.bak failed: {e}"))?;
        return load_settings_xml(path);
    }
    let bak = path.with_extension("xml.bak");
    if bak.is_file() {
        fs::copy(&bak, path).map_err(|e| format!("Restore settings.xml.bak failed: {e}"))?;
        return load_settings_xml(path);
    }
    Err("Original settings.xml backup (.orig.bak / .bak) not found".into())
}

pub fn restore_settings_xml_original(cfg: &LauncherConfig) -> Result<SettingsXmlDoc, String> {
    let path = resolve_settings_xml_path(cfg);
    restore_settings_xml_original_at(&path)
}

/// Returns the verified `<advancedGraphics>` key/value overrides for a named
/// graphics quality profile (`"stock" | "potato" | "low" | "medium" | "high" | "ultra"`).
/// Never touches `lodScale`, `asyncComputeEnabled`, `transferQueuesEnabled`,
/// `vrsEnabled`, `hdr*`, `gamma`, `<video>`, or `<audio>`.
pub fn xml_graphics_profile_params(profile: &str) -> Result<Vec<XmlParam>, String> {
    // Columns: [0=stock, 1=potato, 2=low, 3=medium, 4=high, 5=ultra]
    let tier = match profile.trim().to_ascii_lowercase().as_str() {
        "stock" => 0usize,
        "potato" => 1,
        "low" => 2,
        "medium" => 3,
        "high" => 4,
        "ultra" => 5,
        other => {
            return Err(format!(
                "Unknown graphics profile '{other}' (expected stock, potato, low, medium, high, or ultra)"
            ));
        }
    };

    const PROFILE_TABLE: &[(&str, [&str; 6])] = &[
        ("grassLod", ["0.800000", "0.250000", "0.450000", "0.650000", "1.000000", "1.200000"]),
        ("smallCullThreshold", ["1.000000", "2.000000", "1.500000", "1.200000", "0.850000", "0.700000"]),
        ("maxTexUpgradesPerFrame", ["5", "2", "3", "5", "8", "12"]),
        ("decorationResolutionShift", ["1", "2", "2", "1", "0", "0"]),
        ("lensFlaresScreenResDivExponent", ["2", "3", "3", "2", "1", "1"]),
        ("rtDynamicShadows", ["true", "false", "false", "true", "true", "true"]),
        ("rtLODLightShadows", ["false", "false", "false", "false", "true", "true"]),
        ("shadowLongShadows", ["false", "false", "false", "false", "true", "true"]),
        ("shadowParticleShadows", ["true", "false", "false", "false", "true", "true"]),
        ("shadowAlphaTintedShadows", ["false", "false", "false", "false", "false", "true"]),
        ("ssroSampleCount", ["2", "1", "1", "1", "3", "4"]),
        ("treeTessellationEnabled", ["false", "false", "false", "false", "true", "true"]),
        ("volumetricsRaymarchResolutionUnclamped", ["false", "false", "false", "false", "false", "true"]),
        ("waterReflectionResX", ["512", "256", "256", "512", "1024", "1024"]),
        ("waterReflectionResY", ["256", "128", "128", "256", "512", "512"]),
        ("waterReflectionSSR", ["true", "false", "false", "true", "true", "true"]),
        ("directionalScreenSpaceShadowQuality", ["0.000000", "0.000000", "0.000000", "0.000000", "1.000000", "2.000000"]),
        ("worldHeightShadowQuality", ["0.000000", "0.000000", "0.000000", "0.000000", "1.000000", "2.000000"]),
        ("vehicleHDCount", ["0", "0", "0", "0", "4", "8"]),
    ];

    Ok(PROFILE_TABLE
        .iter()
        .map(|(key, vals)| {
            let val = vals[tier];
            XmlParam {
                section: "advancedGraphics".into(),
                key: (*key).into(),
                value: val.into(),
                value_type: infer_value_type(val).into(),
                group: classify_xml_group("advancedGraphics", key).into(),
            }
        })
        .collect())
}

/// Returns the verified `settings.ini` `[untested]` + `[picture]` graphics overrides
/// for a named unified graphics profile (`"stock" | "potato" | "low" | "medium" | "high" | "ultra"`).
pub fn ini_graphics_profile_entries(profile: &str) -> Result<Vec<IniEntry>, String> {
    // Columns: [0=stock, 1=potato, 2=low, 3=medium, 4=high, 5=ultra]
    let tier = match profile.trim().to_ascii_lowercase().as_str() {
        "stock" => 0usize,
        "potato" => 1,
        "low" => 2,
        "medium" => 3,
        "high" => 4,
        "ultra" => 5,
        other => {
            return Err(format!(
                "Unknown graphics profile '{other}' (expected stock, potato, low, medium, high, or ultra)"
            ));
        }
    };

    const INI_TABLE: &[(&str, &str, [&str; 6])] = &[
        // 1. Shadows & Ray Tracing
        // Note: on Xbox Series S, local_shadow/rt_*/bvh/reflection/tessellation/tree/hair/timecycle
        // already default to `low`; "medium" (Balanced) MUST NOT upgrade them above console stock.
        ("untested", "directional_shadow_quality", ["default", "low", "low", "default", "high", "ultra"]),
        ("untested", "local_shadow_quality", ["default", "low", "low", "default", "high", "ultra"]),
        ("untested", "shadow_soft_shadows", ["default", "low", "low", "medium", "high", "ultra"]),
        ("untested", "rt_directional_shadows", ["default", "low", "low", "default", "high", "ultra"]),
        ("untested", "rt_local_shadows", ["default", "low", "low", "default", "high", "ultra"]),
        ("untested", "bvh_quality", ["default", "low", "low", "default", "high", "ultra"]),
        // 2. Lighting, GI & Volumetrics
        ("untested", "global_illumination_quality", ["default", "low", "low", "default", "high", "ultra"]),
        ("untested", "lighting_quality", ["default", "low", "low", "default", "high", "ultra"]),
        ("untested", "volumetrics_quality", ["default", "low", "low", "default", "high", "ultra"]),
        ("untested", "subsurface_scatter_quality", ["default", "low", "low", "default", "high", "ultra"]),
        ("untested", "timecycle_quality", ["default", "low", "low", "default", "high", "ultra"]),
        ("picture", "exposure", ["default", "default", "default", "default", "default", "default"]),
        // 3. Water & Reflections
        ("untested", "reflection_quality", ["default", "low", "low", "default", "high", "ultra"]),
        ("untested", "mirror_quality", ["default", "low", "low", "medium", "high", "ultra"]),
        ("untested", "water_quality", ["default", "low", "low", "default", "high", "ultra"]),
        ("untested", "water_simulation_quality", ["default", "low", "low", "default", "high", "ultra"]),
        // 4. World, Geometry, Foliage & Hair
        ("untested", "tessellation", ["default", "low", "low", "default", "high", "ultra"]),
        ("untested", "particle_quality", ["default", "low", "low", "default", "high", "ultra"]),
        ("untested", "decal_quality", ["default", "low", "low", "medium", "high", "ultra"]),
        ("untested", "deepsurface_quality", ["default", "low", "low", "medium", "high", "ultra"]),
        ("untested", "pom_quality", ["default", "low", "low", "default", "high", "ultra"]),
        ("untested", "tree_quality", ["default", "low", "low", "default", "high", "ultra"]),
        ("untested", "fur_display_quality", ["default", "low", "low", "default", "high", "ultra"]),
        ("untested", "hair_simulation_quality", ["default", "low", "low", "default", "high", "ultra"]),
        // 5. Post-processing & Sharpness
        ("picture", "upscaler_sharpening", ["default", "0.2", "0.3", "0.4", "0.5", "0.5"]),
        ("picture", "motion_blur", ["default", "off", "off", "off", "default", "on"]),
    ];

    Ok(INI_TABLE
        .iter()
        .map(|(sec, key, vals)| IniEntry {
            section: (*sec).into(),
            key: (*key).into(),
            value: vals[tier].into(),
            description: String::new(),
            allowed_values: Vec::new(),
        })
        .collect())
}

pub fn apply_xml_graphics_profile_at(
    path: &Path,
    profile: &str,
    auto_backup: bool,
) -> Result<SettingsXmlDoc, String> {
    let updates = xml_graphics_profile_params(profile)?;
    save_settings_xml_params(path, &updates, auto_backup)
}

pub fn apply_xml_graphics_profile(
    cfg: &LauncherConfig,
    profile: &str,
) -> Result<SettingsXmlDoc, String> {
    let path = resolve_settings_xml_path(cfg);
    apply_xml_graphics_profile_at(&path, profile, cfg.auto_backup)
}

// =========================================================================
// Real larp F10 settings.ini comment-preserving parser & writer
// =========================================================================

fn parse_allowed_values(comment_lines: &[String]) -> Vec<String> {
    for line in comment_lines {
        if let Some(idx) = line.find("Values:") {
            let after = &line[idx + "Values:".len()..];
            let list_part = after.split('.').next().unwrap_or(after).trim();
            if list_part.contains(" to ") || list_part.contains("a folder's path") {
                return Vec::new();
            }
            let vals: Vec<String> = list_part
                .split(',')
                .map(|v| {
                    let s = v.trim();
                    // Strip trailing parenthetical notes like "default (off)"
                    if let Some(p) = s.find(" (") {
                        s[..p].trim().to_string()
                    } else {
                        s.to_string()
                    }
                })
                .filter(|v| !v.is_empty())
                .collect();
            if vals.len() >= 2 {
                return vals;
            }
        }
    }
    Vec::new()
}

pub fn parse_settings_ini_str(raw: &str) -> Vec<IniEntry> {
    let mut entries = Vec::new();
    let mut section = String::new();
    let mut pending_comments: Vec<String> = Vec::new();

    for line in raw.lines() {
        let trimmed = line.trim();
        if trimmed.is_empty() {
            pending_comments.clear();
            continue;
        }
        if trimmed.starts_with(';') || trimmed.starts_with('#') {
            pending_comments.push(trimmed.trim_start_matches([';', '#']).trim().to_string());
            continue;
        }
        if trimmed.starts_with('[') && trimmed.ends_with(']') {
            section = trimmed[1..trimmed.len() - 1].trim().to_string();
            pending_comments.clear();
            continue;
        }
        if let Some((k, v)) = trimmed.split_once('=') {
            let key = k.trim().to_string();
            let value = v.trim().to_string();
            let allowed_values = parse_allowed_values(&pending_comments);
            let description = pending_comments
                .iter()
                .filter(|c| !c.starts_with("Values:"))
                .cloned()
                .collect::<Vec<_>>()
                .join(" ");
            entries.push(IniEntry {
                section: section.clone(),
                key,
                value,
                description,
                allowed_values,
            });
            pending_comments.clear();
        }
    }
    entries
}

pub fn ini_original_backup_path(path: &Path) -> PathBuf {
    path.with_extension("ini.orig.bak")
}

pub fn load_settings_ini(path: &Path) -> Result<SettingsIniDoc, String> {
    let path_str = path.to_string_lossy().to_string();
    let bak = path.with_extension("ini.bak");
    let orig_bak = ini_original_backup_path(path);
    if !path.is_file() {
        return Ok(SettingsIniDoc {
            path: path_str,
            exists: false,
            backup_exists: bak.is_file(),
            original_backup_exists: orig_bak.is_file(),
            modified_at: None,
            size_bytes: 0,
            entries: Vec::new(),
        });
    }
    let raw = fs::read_to_string(path).map_err(|e| format!("Read settings.ini: {e}"))?;
    let meta = fs::metadata(path).ok();
    let size_bytes = meta.as_ref().map(|m| m.len()).unwrap_or(0);
    let modified_at = meta
        .and_then(|m| m.modified().ok())
        .map(|t| DateTime::<Utc>::from(t).to_rfc3339());
    let entries = parse_settings_ini_str(&raw);
    Ok(SettingsIniDoc {
        path: path_str,
        exists: true,
        backup_exists: bak.is_file(),
        original_backup_exists: orig_bak.is_file(),
        modified_at,
        size_bytes,
        entries,
    })
}

/// Applies section/key updates to `settings.ini`, preserving all comments and formatting,
/// and inserting any missing keys into their matching section (or appending missing sections).
pub fn apply_ini_updates(raw: &str, updates: &[IniEntry]) -> String {
    let mut map: HashMap<(String, String), String> = HashMap::new();
    let mut ordered_updates: Vec<(String, String, String)> = Vec::new();
    for u in updates {
        let key = (u.section.clone(), u.key.clone());
        if !map.contains_key(&key) {
            ordered_updates.push((u.section.clone(), u.key.clone(), u.value.clone()));
        } else if let Some(slot) = ordered_updates
            .iter_mut()
            .find(|(s, k, _)| s == &u.section && k == &u.key)
        {
            slot.2 = u.value.clone();
        }
        map.insert(key, u.value.clone());
    }

    let line_ending = if raw.contains("\r\n") { "\r\n" } else { "\n" };
    let mut section = String::new();
    let mut applied: std::collections::HashSet<(String, String)> = std::collections::HashSet::new();
    let mut out_lines: Vec<String> = Vec::new();

    for line in raw.lines() {
        let trimmed = line.trim();
        if trimmed.starts_with('[') && trimmed.ends_with(']') {
            // Flush any missing keys for the outgoing section before switching sections
            if !section.is_empty() {
                for (u_sec, u_key, u_val) in &ordered_updates {
                    if u_sec == &section && !applied.contains(&(u_sec.clone(), u_key.clone())) {
                        out_lines.push(format!("{u_key} = {u_val}"));
                        applied.insert((u_sec.clone(), u_key.clone()));
                    }
                }
            }
            section = trimmed[1..trimmed.len() - 1].trim().to_string();
            out_lines.push(line.to_string());
            continue;
        }
        if !trimmed.is_empty() && !trimmed.starts_with(';') && !trimmed.starts_with('#') {
            if let Some((k, _)) = trimmed.split_once('=') {
                let key = k.trim().to_string();
                let lookup = (section.clone(), key.clone());
                if let Some(new_val) = map.get(&lookup) {
                    out_lines.push(format!("{key} = {new_val}"));
                    applied.insert(lookup);
                    continue;
                }
            }
        }
        out_lines.push(line.to_string());
    }

    // Flush remaining keys for the last section
    if !section.is_empty() {
        for (u_sec, u_key, u_val) in &ordered_updates {
            if u_sec == &section && !applied.contains(&(u_sec.clone(), u_key.clone())) {
                out_lines.push(format!("{u_key} = {u_val}"));
                applied.insert((u_sec.clone(), u_key.clone()));
            }
        }
    }

    // Append any completely missing sections
    let mut missing_secs: Vec<String> = Vec::new();
    for (u_sec, u_key, _) in &ordered_updates {
        if !applied.contains(&(u_sec.clone(), u_key.clone())) && !missing_secs.contains(u_sec) {
            missing_secs.push(u_sec.clone());
        }
    }
    for sec in missing_secs {
        if !out_lines.is_empty() && !out_lines.last().is_some_and(|l| l.trim().is_empty()) {
            out_lines.push(String::new());
        }
        out_lines.push(format!("[{sec}]"));
        for (u_sec, u_key, u_val) in &ordered_updates {
            if u_sec == &sec && !applied.contains(&(u_sec.clone(), u_key.clone())) {
                out_lines.push(format!("{u_key} = {u_val}"));
                applied.insert((u_sec.clone(), u_key.clone()));
            }
        }
    }

    let mut result = out_lines.join(line_ending);
    if !result.ends_with(line_ending) {
        result.push_str(line_ending);
    }
    result
}

pub fn save_settings_ini(
    path: &Path,
    updates: &[IniEntry],
    auto_backup: bool,
) -> Result<SettingsIniDoc, String> {
    if let Some(parent) = path.parent() {
        fs::create_dir_all(parent).map_err(|e| format!("Create settings.ini dir: {e}"))?;
    }
    let raw = if path.is_file() {
        fs::read_to_string(path).map_err(|e| format!("Read settings.ini: {e}"))?
    } else {
        "; Generated by RAGE Workshop Graphics Editor\n[picture]\n\n[untested]\n".to_string()
    };
    let updated = apply_ini_updates(&raw, updates);
    if path.is_file() {
        let orig_bak = ini_original_backup_path(path);
        if !orig_bak.is_file() {
            fs::copy(path, &orig_bak)
                .map_err(|e| format!("Backup settings.ini.orig.bak failed: {e}"))?;
        }
        if auto_backup {
            let bak = path.with_extension("ini.bak");
            fs::copy(path, &bak).map_err(|e| format!("Backup settings.ini.bak failed: {e}"))?;
        }
    }
    let tmp = path.with_extension("ini.tmp");
    fs::write(&tmp, updated).map_err(|e| format!("Write settings.ini.tmp: {e}"))?;
    fs::rename(&tmp, path).map_err(|e| format!("Replace settings.ini: {e}"))?;
    load_settings_ini(path)
}

pub fn restore_settings_ini_original_at(path: &Path) -> Result<SettingsIniDoc, String> {
    let orig_bak = ini_original_backup_path(path);
    if orig_bak.is_file() {
        fs::copy(&orig_bak, path)
            .map_err(|e| format!("Restore settings.ini.orig.bak failed: {e}"))?;
        return load_settings_ini(path);
    }
    let bak = path.with_extension("ini.bak");
    if bak.is_file() {
        fs::copy(&bak, path).map_err(|e| format!("Restore settings.ini.bak failed: {e}"))?;
        return load_settings_ini(path);
    }
    Err("Original settings.ini backup (.orig.bak / .bak) not found".into())
}

// =========================================================================
// Unified Graphics Editor (operates cleanly on BOTH settings.xml & settings.ini)
// =========================================================================

pub fn load_unified_graphics_at(xml_path: &Path, ini_path: &Path) -> Result<UnifiedGraphicsDoc, String> {
    Ok(UnifiedGraphicsDoc {
        xml: load_settings_xml(xml_path)?,
        ini: load_settings_ini(ini_path)?,
    })
}

pub fn load_unified_graphics(cfg: &LauncherConfig) -> Result<UnifiedGraphicsDoc, String> {
    let xml_path = resolve_settings_xml_path(cfg);
    let ini_path = resolve_settings_ini_path(cfg);
    load_unified_graphics_at(&xml_path, &ini_path)
}

pub fn save_unified_graphics_at(
    xml_path: &Path,
    ini_path: &Path,
    xml_params: &[XmlParam],
    ini_entries: &[IniEntry],
    auto_backup: bool,
) -> Result<UnifiedGraphicsDoc, String> {
    let xml = if !xml_params.is_empty() {
        save_settings_xml_params(xml_path, xml_params, auto_backup)?
    } else {
        load_settings_xml(xml_path)?
    };
    let ini = if !ini_entries.is_empty() {
        save_settings_ini(ini_path, ini_entries, auto_backup)?
    } else {
        load_settings_ini(ini_path)?
    };
    Ok(UnifiedGraphicsDoc { xml, ini })
}

pub fn save_unified_graphics(
    cfg: &LauncherConfig,
    xml_params: &[XmlParam],
    ini_entries: &[IniEntry],
) -> Result<UnifiedGraphicsDoc, String> {
    let xml_path = resolve_settings_xml_path(cfg);
    let ini_path = resolve_settings_ini_path(cfg);
    save_unified_graphics_at(&xml_path, &ini_path, xml_params, ini_entries, cfg.auto_backup)
}

pub fn apply_unified_graphics_profile_at(
    xml_path: &Path,
    ini_path: &Path,
    profile: &str,
    auto_backup: bool,
) -> Result<UnifiedGraphicsDoc, String> {
    let xml_updates = xml_graphics_profile_params(profile)?;
    let ini_updates = ini_graphics_profile_entries(profile)?;
    save_unified_graphics_at(xml_path, ini_path, &xml_updates, &ini_updates, auto_backup)
}

pub fn apply_unified_graphics_profile(
    cfg: &LauncherConfig,
    profile: &str,
) -> Result<UnifiedGraphicsDoc, String> {
    let xml_path = resolve_settings_xml_path(cfg);
    let ini_path = resolve_settings_ini_path(cfg);
    apply_unified_graphics_profile_at(&xml_path, &ini_path, profile, cfg.auto_backup)
}

pub fn restore_unified_graphics_original(cfg: &LauncherConfig) -> Result<UnifiedGraphicsDoc, String> {
    let xml_path = resolve_settings_xml_path(cfg);
    let ini_path = resolve_settings_ini_path(cfg);
    let xml = if original_backup_path(&xml_path).is_file()
        || xml_path.with_extension("xml.bak").is_file()
    {
        restore_settings_xml_original_at(&xml_path)?
    } else {
        apply_xml_graphics_profile_at(&xml_path, "stock", cfg.auto_backup)?
    };
    let ini = if ini_original_backup_path(&ini_path).is_file()
        || ini_path.with_extension("ini.bak").is_file()
    {
        restore_settings_ini_original_at(&ini_path)?
    } else {
        let stock_ini = ini_graphics_profile_entries("stock")?;
        save_settings_ini(&ini_path, &stock_ini, cfg.auto_backup)?
    };
    Ok(UnifiedGraphicsDoc { xml, ini })
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn settings_xml_round_trip_and_backup() {
        let sample = r#"<?xml version="1.0" encoding="UTF-8"?>
<rage__fwSystemSettingsCollection>
  <graphics>
    <gamma value="15" />
  </graphics>
  <advancedGraphics>
    <lodScale value="1.000000" />
    <rtDynamicShadows value="true" />
  </advancedGraphics>
  <videoCardDescription>Xbox Series S</videoCardDescription>
</rage__fwSystemSettingsCollection>"#;

        let dir = tempfile::tempdir().unwrap();
        let path = dir.path().join("settings.xml");
        fs::write(&path, sample).unwrap();

        let doc = load_settings_xml(&path).unwrap();
        assert_eq!(doc.params.len(), 3);
        let mut edited = doc.params.clone();
        edited[1].value = "1.250000".into();
        edited[2].value = "false".into();

        let saved = save_settings_xml_params(&path, &edited, true).unwrap();
        assert!(saved.backup_exists);
        assert!(saved.original_backup_exists);
        assert!(saved.raw_xml.contains("<lodScale value=\"1.250000\" />"));
        assert!(saved.raw_xml.contains("<rtDynamicShadows value=\"false\" />"));
        assert!(saved.raw_xml.contains("<videoCardDescription>Xbox Series S</videoCardDescription>"));
    }

    #[test]
    fn xml_graphics_profiles_and_immutable_orig_backup() {
        let real_like = r#"<?xml version="1.0" encoding="UTF-8"?>
<rage__fwSystemSettingsCollection>
  <graphics>
    <hdr value="true" />
    <gamma value="19" />
  </graphics>
  <advancedGraphics>
    <asyncComputeEnabled value="true" />
    <decorationResolutionShift value="1" />
    <directionalScreenSpaceShadowQuality value="0.000000" />
    <grassLod value="0.800000" />
    <lodScale value="1.000000" />
    <smallCullThreshold value="1.000000" />
    <maxTexUpgradesPerFrame value="5" />
    <lensFlaresScreenResDivExponent value="2" />
    <rtLODLightShadows value="false" />
    <rtDynamicShadows value="true" />
    <shadowAlphaTintedShadows value="false" />
    <shadowLongShadows value="false" />
    <shadowParticleShadows value="true" />
    <ssroSampleCount value="2" />
    <transferQueuesEnabled value="true" />
    <treeTessellationEnabled value="false" />
    <vehicleHDCount value="0" />
    <volumetricsRaymarchResolutionUnclamped value="false" />
    <waterReflectionResX value="512" />
    <waterReflectionResY value="256" />
    <waterReflectionSSR value="true" />
    <worldHeightShadowQuality value="0.000000" />
    <vrsEnabled value="false" />
  </advancedGraphics>
  <video>
    <vSync value="2" />
  </video>
  <audio>
    <lowFrequencySoundUpdate value="false" />
  </audio>
</rage__fwSystemSettingsCollection>"#;

        let dir = tempfile::tempdir().unwrap();
        let path = dir.path().join("settings.xml");
        fs::write(&path, real_like).unwrap();

        let initial = load_settings_xml(&path).unwrap();
        assert!(!initial.original_backup_exists);
        assert!(!initial.backup_exists);

        // Apply "low" -> creates immutable .orig.bak with original values AND rolling .bak
        let low = apply_xml_graphics_profile_at(&path, "low", true).unwrap();
        assert!(low.original_backup_exists);
        assert!(low.backup_exists);
        assert!(low.raw_xml.contains("<grassLod value=\"0.450000\" />"));
        assert!(low.raw_xml.contains("<smallCullThreshold value=\"1.500000\" />"));
        assert!(low.raw_xml.contains("<maxTexUpgradesPerFrame value=\"3\" />"));
        assert!(low.raw_xml.contains("<rtDynamicShadows value=\"false\" />"));
        assert!(low.raw_xml.contains("<waterReflectionResX value=\"256\" />"));
        assert!(low.raw_xml.contains("<waterReflectionResY value=\"128\" />"));
        assert!(low.raw_xml.contains("<waterReflectionSSR value=\"false\" />"));

        // Apply "ultra" -> updates rolling .bak to "low", while .orig.bak remains UNCHANGED original!
        let ultra = apply_xml_graphics_profile_at(&path, "ultra", true).unwrap();
        assert!(ultra.raw_xml.contains("<grassLod value=\"1.200000\" />"));
        assert!(ultra.raw_xml.contains("<smallCullThreshold value=\"0.700000\" />"));
        assert!(ultra.raw_xml.contains("<maxTexUpgradesPerFrame value=\"12\" />"));
        assert!(ultra.raw_xml.contains("<shadowAlphaTintedShadows value=\"true\" />"));
        assert!(ultra.raw_xml.contains("<ssroSampleCount value=\"4\" />"));
        assert!(ultra.raw_xml.contains("<volumetricsRaymarchResolutionUnclamped value=\"true\" />"));
        assert!(ultra.raw_xml.contains("<directionalScreenSpaceShadowQuality value=\"2.000000\" />"));
        assert!(ultra.raw_xml.contains("<worldHeightShadowQuality value=\"2.000000\" />"));
        assert!(ultra.raw_xml.contains("<vehicleHDCount value=\"8\" />"));

        // Verify forbidden keys were NEVER modified
        assert!(ultra.raw_xml.contains("<lodScale value=\"1.000000\" />"));
        assert!(ultra.raw_xml.contains("<asyncComputeEnabled value=\"true\" />"));
        assert!(ultra.raw_xml.contains("<transferQueuesEnabled value=\"true\" />"));
        assert!(ultra.raw_xml.contains("<vrsEnabled value=\"false\" />"));
        assert!(ultra.raw_xml.contains("<hdr value=\"true\" />"));
        assert!(ultra.raw_xml.contains("<gamma value=\"19\" />"));
        assert!(ultra.raw_xml.contains("<vSync value=\"2\" />"));
        assert!(ultra.raw_xml.contains("<lowFrequencySoundUpdate value=\"false\" />"));

        // Check all 5 valid profiles work and invalid profile errors
        for p in ["stock", "low", "medium", "high", "ultra"] {
            assert!(apply_xml_graphics_profile_at(&path, p, true).is_ok());
        }
        assert!(apply_xml_graphics_profile_at(&path, "nonexistent", true).is_err());

        // Restore original -> must match untouched real_like, NOT intermediate rolling backup!
        let restored = restore_settings_xml_original_at(&path).unwrap();
        assert_eq!(restored.raw_xml, real_like);

        // Fallback to .bak if .orig.bak is absent
        fs::remove_file(original_backup_path(&path)).unwrap();
        let low_again = apply_xml_graphics_profile_at(&path, "low", true).unwrap();
        assert!(low_again.raw_xml.contains("<grassLod value=\"0.450000\" />"));
        fs::remove_file(original_backup_path(&path)).unwrap();
        let fallback_restored = restore_settings_xml_original_at(&path).unwrap();
        assert_eq!(fallback_restored.raw_xml, real_like);
    }

    #[test]
    fn settings_ini_preserves_comments() {
        let sample = "; Header comment\n[picture]\n; Resolution help.\n; Values: default, 1920x1080, 2560x1440. Takes effect next start.\nresolution = default\n";
        let dir = tempfile::tempdir().unwrap();
        let path = dir.path().join("settings.ini");
        fs::write(&path, sample).unwrap();

        let doc = load_settings_ini(&path).unwrap();
        assert_eq!(doc.entries.len(), 1);
        assert_eq!(doc.entries[0].allowed_values, vec!["default", "1920x1080", "2560x1440"]);

        let mut edited = doc.entries.clone();
        edited[0].value = "1920x1080".into();
        let saved = save_settings_ini(&path, &edited, true).unwrap();
        assert!(saved.backup_exists);
        let on_disk = fs::read_to_string(&path).unwrap();
        assert!(on_disk.contains("; Header comment"));
        assert!(on_disk.contains("resolution = 1920x1080"));
    }

    #[test]
    fn unified_graphics_profile_creates_missing_files_and_inserts_missing_keys() {
        let dir = tempfile::tempdir().unwrap();
        let xml_path = dir.path().join("storage").join("settings").join("settings.xml");
        let ini_path = dir.path().join("settings.ini");

        // Works even when neither settings.xml nor settings.ini exist yet!
        let doc = apply_unified_graphics_profile_at(&xml_path, &ini_path, "potato", true).unwrap();
        assert!(doc.xml.exists);
        assert!(doc.ini.exists);
        assert!(doc.xml.raw_xml.contains("<grassLod value=\"0.250000\" />"));
        assert!(doc.xml.raw_xml.contains("<smallCullThreshold value=\"2.000000\" />"));
        assert!(doc
            .ini
            .entries
            .iter()
            .any(|e| e.section == "untested" && e.key == "directional_shadow_quality" && e.value == "low"));
        assert!(doc
            .ini
            .entries
            .iter()
            .any(|e| e.section == "picture" && e.key == "motion_blur" && e.value == "off"));

        // Inserting custom missing XML key (`cityDensity`) & INI key (`film_grain`) works cleanly
        let custom_xml = vec![
            XmlParam {
                section: "graphics".into(),
                key: "cityDensity".into(),
                value: "0.750000".into(),
                value_type: "float".into(),
                group: "textures_lod".into(),
            },
            XmlParam {
                section: "advancedGraphics".into(),
                key: "texLodScale_SLOD1".into(),
                value: "12.000000".into(),
                value_type: "float".into(),
                group: "textures_lod".into(),
            },
        ];
        let custom_ini = vec![IniEntry {
            section: "untested".into(),
            key: "film_grain".into(),
            value: "off".into(),
            description: String::new(),
            allowed_values: Vec::new(),
        }];
        let saved = save_unified_graphics_at(&xml_path, &ini_path, &custom_xml, &custom_ini, true).unwrap();
        assert!(saved.xml.original_backup_exists);
        assert!(saved.ini.original_backup_exists);
        assert!(saved.xml.raw_xml.contains("<cityDensity value=\"0.750000\" />"));
        assert!(saved.xml.raw_xml.contains("<texLodScale_SLOD1 value=\"12.000000\" />"));
        assert!(saved
            .ini
            .entries
            .iter()
            .any(|e| e.section == "untested" && e.key == "film_grain" && e.value == "off"));

        // All 6 profiles succeed
        for p in ["stock", "potato", "low", "medium", "high", "ultra"] {
            assert!(apply_unified_graphics_profile_at(&xml_path, &ini_path, p, true).is_ok());
        }
    }
}
