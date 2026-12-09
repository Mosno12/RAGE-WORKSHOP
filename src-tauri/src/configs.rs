use std::collections::HashMap;
use std::fs;
use std::path::{Path, PathBuf};

use chrono::{DateTime, Utc};
use quick_xml::events::Event;
use quick_xml::Reader;

use crate::config::resolve_larp_title_data_dir;
use crate::models::{IniEntry, LauncherConfig, SettingsIniDoc, SettingsXmlDoc, XmlParam};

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
                    "graphics" | "advancedGraphics" | "video" | "audio"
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

/// Applies typed parameter updates in-place inside `raw_xml`, preserving formatting,
/// section nesting, and untouched tags like `<uiResolution>` and `<videoCardDescription>`.
pub fn apply_xml_updates(raw_xml: &str, updates: &[XmlParam]) -> Result<String, String> {
    let mut map: HashMap<(String, String), String> = HashMap::new();
    for u in updates {
        map.insert((u.section.clone(), u.key.clone()), u.value.clone());
    }

    let line_ending = if raw_xml.contains("\r\n") { "\r\n" } else { "\n" };
    let mut current_section = String::new();
    let mut out_lines: Vec<String> = Vec::new();

    for line in raw_xml.lines() {
        let trimmed = line.trim();
        for sec in ["graphics", "advancedGraphics", "video", "audio"] {
            if trimmed == format!("<{sec}>") {
                current_section = sec.to_string();
            } else if trimmed == format!("</{sec}>") && current_section == sec {
                current_section.clear();
            }
        }

        let mut replaced = None;
        if !current_section.is_empty() && trimmed.starts_with('<') && trimmed.ends_with("/>") {
            let inner = trimmed.trim_start_matches('<').trim_end_matches("/>").trim();
            if let Some((tag, rest)) = inner.split_once(char::is_whitespace) {
                if let Some(new_val) = map.get(&(current_section.clone(), tag.to_string())) {
                    if rest.contains("value=\"") {
                        let indent_len = line.len() - line.trim_start().len();
                        let indent = &line[..indent_len];
                        let escaped = new_val
                            .replace('&', "&amp;")
                            .replace('"', "&quot;")
                            .replace('<', "&lt;")
                            .replace('>', "&gt;");
                        replaced = Some(format!("{indent}<{tag} value=\"{escaped}\" />"));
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
    if !path.is_file() {
        return Err(format!(
            "settings.xml does not exist yet at {}. Launch the game once to generate it.",
            path.display()
        ));
    }
    let raw = fs::read_to_string(path).map_err(|e| format!("Read settings.xml: {e}"))?;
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
/// graphics quality profile (`"stock" | "low" | "medium" | "high" | "ultra"`).
/// Never touches `lodScale`, `asyncComputeEnabled`, `transferQueuesEnabled`,
/// `vrsEnabled`, `hdr*`, `gamma`, `<video>`, or `<audio>`.
pub fn xml_graphics_profile_params(profile: &str) -> Result<Vec<XmlParam>, String> {
    let tier = match profile.trim().to_ascii_lowercase().as_str() {
        "stock" => 0usize,
        "low" => 1,
        "medium" => 2,
        "high" => 3,
        "ultra" => 4,
        other => {
            return Err(format!(
                "Unknown XML graphics profile '{other}' (expected stock, low, medium, high, or ultra)"
            ));
        }
    };

    const PROFILE_TABLE: &[(&str, [&str; 5])] = &[
        ("grassLod", ["0.800000", "0.450000", "0.650000", "1.000000", "1.200000"]),
        ("smallCullThreshold", ["1.000000", "1.500000", "1.200000", "0.850000", "0.700000"]),
        ("maxTexUpgradesPerFrame", ["5", "3", "5", "8", "12"]),
        ("decorationResolutionShift", ["1", "2", "1", "0", "0"]),
        ("lensFlaresScreenResDivExponent", ["2", "3", "2", "1", "1"]),
        ("rtDynamicShadows", ["true", "false", "true", "true", "true"]),
        ("rtLODLightShadows", ["false", "false", "false", "true", "true"]),
        ("shadowLongShadows", ["false", "false", "false", "true", "true"]),
        ("shadowParticleShadows", ["true", "false", "false", "true", "true"]),
        ("shadowAlphaTintedShadows", ["false", "false", "false", "false", "true"]),
        ("ssroSampleCount", ["2", "1", "1", "3", "4"]),
        ("treeTessellationEnabled", ["false", "false", "false", "true", "true"]),
        ("volumetricsRaymarchResolutionUnclamped", ["false", "false", "false", "false", "true"]),
        ("waterReflectionResX", ["512", "256", "512", "1024", "1024"]),
        ("waterReflectionResY", ["256", "128", "256", "512", "512"]),
        ("waterReflectionSSR", ["true", "false", "true", "true", "true"]),
        ("directionalScreenSpaceShadowQuality", ["0.000000", "0.000000", "0.000000", "1.000000", "2.000000"]),
        ("worldHeightShadowQuality", ["0.000000", "0.000000", "0.000000", "1.000000", "2.000000"]),
        ("vehicleHDCount", ["0", "0", "0", "4", "8"]),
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

pub fn load_settings_ini(path: &Path) -> Result<SettingsIniDoc, String> {
    let path_str = path.to_string_lossy().to_string();
    let bak = path.with_extension("ini.bak");
    if !path.is_file() {
        return Ok(SettingsIniDoc {
            path: path_str,
            exists: false,
            backup_exists: bak.is_file(),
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
        modified_at,
        size_bytes,
        entries,
    })
}

pub fn apply_ini_updates(raw: &str, updates: &[IniEntry]) -> String {
    let mut map: HashMap<(String, String), String> = HashMap::new();
    for u in updates {
        map.insert((u.section.clone(), u.key.clone()), u.value.clone());
    }

    let line_ending = if raw.contains("\r\n") { "\r\n" } else { "\n" };
    let mut section = String::new();
    let mut out_lines = Vec::new();

    for line in raw.lines() {
        let trimmed = line.trim();
        if trimmed.starts_with('[') && trimmed.ends_with(']') {
            section = trimmed[1..trimmed.len() - 1].trim().to_string();
            out_lines.push(line.to_string());
            continue;
        }
        if !trimmed.is_empty() && !trimmed.starts_with(';') && !trimmed.starts_with('#') {
            if let Some((k, _)) = trimmed.split_once('=') {
                let key = k.trim().to_string();
                if let Some(new_val) = map.get(&(section.clone(), key.clone())) {
                    out_lines.push(format!("{key} = {new_val}"));
                    continue;
                }
            }
        }
        out_lines.push(line.to_string());
    }

    out_lines.join(line_ending)
}

pub fn save_settings_ini(
    path: &Path,
    updates: &[IniEntry],
    auto_backup: bool,
) -> Result<SettingsIniDoc, String> {
    if !path.is_file() {
        return Err(format!(
            "settings.ini does not exist yet at {}. Launch larp once to generate it.",
            path.display()
        ));
    }
    let raw = fs::read_to_string(path).map_err(|e| format!("Read settings.ini: {e}"))?;
    let updated = apply_ini_updates(&raw, updates);
    if auto_backup {
        let bak = path.with_extension("ini.bak");
        fs::copy(path, &bak).map_err(|e| format!("Backup settings.ini.bak failed: {e}"))?;
    }
    let tmp = path.with_extension("ini.tmp");
    fs::write(&tmp, updated).map_err(|e| format!("Write settings.ini.tmp: {e}"))?;
    fs::rename(&tmp, path).map_err(|e| format!("Replace settings.ini: {e}"))?;
    load_settings_ini(path)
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
}
