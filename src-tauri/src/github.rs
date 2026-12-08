use std::fs::{self, File};
use std::io::{self, Write};
use std::path::{Component, Path, PathBuf};
use std::time::{Duration, Instant};

use chrono::Utc;
use futures_util::StreamExt;
use serde::Deserialize;
use sha2::{Digest, Sha256};
use tauri::{AppHandle, Emitter};

use crate::models::{
    GithubAsset, GithubCheckResponse, GithubCommitInfo, GithubInstallResult, GithubReleaseInfo,
    TaskProgressEvent,
};

#[derive(Debug, Deserialize)]
struct ApiRelease {
    tag_name: String,
    name: Option<String>,
    body: Option<String>,
    published_at: Option<String>,
    html_url: String,
    prerelease: bool,
    draft: bool,
    assets: Vec<ApiAsset>,
}

#[derive(Debug, Deserialize)]
struct ApiAsset {
    name: String,
    browser_download_url: String,
    size: u64,
    content_type: Option<String>,
}

#[derive(Debug, Deserialize)]
struct ApiCommit {
    sha: String,
    html_url: String,
    commit: ApiCommitInner,
}

#[derive(Debug, Deserialize)]
struct ApiCommitInner {
    message: String,
    author: Option<ApiCommitAuthor>,
}

#[derive(Debug, Deserialize)]
struct ApiCommitAuthor {
    name: Option<String>,
    date: Option<String>,
}

fn normalize_repo(repo: &str) -> String {
    let trimmed = repo.trim().trim_end_matches('/').trim_end_matches(".git");
    if let Some(idx) = trimmed.find("github.com/") {
        trimmed[idx + "github.com/".len()..].to_string()
    } else {
        trimmed.to_string()
    }
}

fn build_client(token: &str) -> Result<reqwest::Client, String> {
    let mut headers = reqwest::header::HeaderMap::new();
    headers.insert(
        reqwest::header::ACCEPT,
        reqwest::header::HeaderValue::from_static("application/vnd.github+json"),
    );
    if !token.trim().is_empty() {
        let val = format!("Bearer {}", token.trim());
        if let Ok(hv) = reqwest::header::HeaderValue::from_str(&val) {
            headers.insert(reqwest::header::AUTHORIZATION, hv);
        }
    }
    reqwest::Client::builder()
        .user_agent("RAGE-Workshop/1.0")
        .default_headers(headers)
        .timeout(Duration::from_secs(20))
        .build()
        .map_err(|e| format!("HTTP client error: {e}"))
}

fn is_launcher_exe_asset(name: &str) -> bool {
    let l = name.to_ascii_lowercase();
    l.ends_with(".exe") && (l.contains("launcher") || l == "rage-workshop.exe")
}

/// Picks the proper Windows `.zip` port package:
/// - Fresh install (`!already_installed`) -> prefers `*-FULL.zip`
/// - Updating an existing install (`already_installed`) -> prefers `*-UPDATE.zip`, falling back to `*-FULL.zip`.
pub fn pick_release_asset(assets: &[GithubAsset], already_installed: bool) -> (String, Option<GithubAsset>) {
    let zips: Vec<&GithubAsset> = assets
        .iter()
        .filter(|a| {
            let l = a.name.to_ascii_lowercase();
            l.ends_with(".zip") && !l.contains("linux") && !l.contains("sha256")
        })
        .collect();

    let find_matching = |needle: &str| -> Option<GithubAsset> {
        // Prefer standard Windows zip (non-amd-specific first)
        zips.iter()
            .find(|a| {
                let l = a.name.to_ascii_lowercase();
                l.contains(needle) && !l.contains("-amd")
            })
            .or_else(|| {
                zips.iter()
                    .find(|a| a.name.to_ascii_lowercase().contains(needle))
            })
            .map(|a| (*a).clone())
    };

    if already_installed {
        if let Some(upd) = find_matching("-update") {
            return ("update".into(), Some(upd));
        }
        if let Some(full) = find_matching("-full") {
            return ("full".into(), Some(full));
        }
        return ("update".into(), zips.first().map(|a| (*a).clone()));
    } else {
        if let Some(full) = find_matching("-full") {
            return ("full".into(), Some(full));
        }
        return ("full".into(), zips.first().map(|a| (*a).clone()));
    }
}

pub async fn check_github_updates(
    repo_raw: &str,
    installed_version: &str,
    port_installed_on_disk: bool,
    current_launcher_version: &str,
    token: &str,
) -> GithubCheckResponse {
    let repo = normalize_repo(repo_raw);
    let now = Utc::now().to_rfc3339();
    let empty_err = |msg: String| GithubCheckResponse {
        repo: repo.clone(),
        channel: "main".into(),
        reachable: false,
        status_message: msg,
        has_update: false,
        recommended_asset_mode: if port_installed_on_disk { "update" } else { "full" }.into(),
        recommended_asset: None,
        launcher_update_available: false,
        launcher_asset_name: None,
        launcher_asset_url: None,
        latest_release: None,
        releases: Vec::new(),
        commits: Vec::new(),
        checked_at: now.clone(),
    };

    if repo.is_empty() || !repo.contains('/') {
        return empty_err("Repository is not configured".into());
    }

    let client = match build_client(token) {
        Ok(c) => c,
        Err(e) => return empty_err(e),
    };

    let rel_url = format!("https://api.github.com/repos/{repo}/releases?per_page=15");
    let mut releases_vec: Vec<GithubReleaseInfo> = Vec::new();
    let mut reachable = false;
    let mut status_message = String::new();

    match client.get(&rel_url).send().await {
        Ok(resp) => {
            let status = resp.status();
            if status.is_success() {
                reachable = true;
                if let Ok(api_rels) = resp.json::<Vec<ApiRelease>>().await {
                    for r in api_rels.into_iter().filter(|r| !r.draft) {
                        let sha_url = r
                            .assets
                            .iter()
                            .find(|a| {
                                let l = a.name.to_ascii_lowercase();
                                l.ends_with(".sha256") || l.contains("sha256")
                            })
                            .map(|a| a.browser_download_url.clone());

                        let assets = r
                            .assets
                            .into_iter()
                            .map(|a| GithubAsset {
                                name: a.name,
                                download_url: a.browser_download_url,
                                size_bytes: a.size,
                                content_type: a.content_type.unwrap_or_default(),
                            })
                            .collect();

                        releases_vec.push(GithubReleaseInfo {
                            tag_name: r.tag_name.clone(),
                            name: r.name.filter(|s| !s.is_empty()).unwrap_or(r.tag_name),
                            body: r.body.unwrap_or_default(),
                            published_at: r.published_at.unwrap_or_default(),
                            html_url: r.html_url,
                            prerelease: r.prerelease,
                            assets,
                            sha256_asset_url: sha_url,
                        });
                    }
                }
            } else if status.as_u16() == 404 {
                status_message = format!("Repository '{repo}' not found (HTTP 404)");
            } else if status.as_u16() == 403 {
                // Fallback to GitHub `/releases/latest` HTML redirect (no REST API rate limit!)
                if let Ok(web_resp) = client
                    .get(format!("https://github.com/{repo}/releases/latest"))
                    .send()
                    .await
                {
                    reachable = true;
                    let final_url = web_resp.url().as_str().to_string();
                    if let Some(tag) = final_url.rsplit("/tag/").next() {
                        let tag = tag.trim();
                        if !tag.is_empty()
                            && !tag.contains('/')
                            && !tag.contains('?')
                            && final_url.contains("/releases/tag/")
                        {
                            let mut assets = Vec::new();
                            let mut sha_url = None;
                            if let Ok(a_resp) = client
                                .get(format!(
                                    "https://github.com/{repo}/releases/expanded_assets/{tag}"
                                ))
                                .send()
                                .await
                            {
                                if let Ok(html) = a_resp.text().await {
                                    let prefix = format!("/{repo}/releases/download/{tag}/");
                                    for chunk in html.split(&prefix).skip(1) {
                                        if let Some(end) = chunk.find('"') {
                                            let fname = chunk[..end].to_string();
                                            let dl = format!(
                                                "https://github.com/{repo}/releases/download/{tag}/{fname}"
                                            );
                                            if fname.to_ascii_lowercase().contains("sha256") {
                                                sha_url = Some(dl.clone());
                                            }
                                            if !assets.iter().any(|a: &GithubAsset| a.name == fname) {
                                                assets.push(GithubAsset {
                                                    name: fname,
                                                    download_url: dl,
                                                    size_bytes: 0,
                                                    content_type: String::new(),
                                                });
                                            }
                                        }
                                    }
                                }
                            }
                            releases_vec.push(GithubReleaseInfo {
                                tag_name: tag.to_string(),
                                name: tag.to_string(),
                                body: String::new(),
                                published_at: String::new(),
                                html_url: final_url,
                                prerelease: false,
                                assets,
                                sha256_asset_url: sha_url,
                            });
                        }
                    }
                    status_message = "Connected via GitHub releases web endpoint".into();
                } else {
                    status_message = "GitHub API rate limit reached (HTTP 403)".into();
                }
            } else {
                status_message = format!("GitHub API returned HTTP {}", status.as_u16());
            }
        }
        Err(e) => {
            status_message = format!("Network error contacting GitHub: {e}");
        }
    }

    let latest_release = releases_vec
        .iter()
        .find(|r| !r.prerelease)
        .or_else(|| releases_vec.first())
        .cloned();

    // Fetch recent commits on `main`
    let mut commits: Vec<GithubCommitInfo> = Vec::new();
    for curl in [
        format!("https://api.github.com/repos/{repo}/commits?sha=main&per_page=12"),
        format!("https://api.github.com/repos/{repo}/commits?per_page=12"),
    ] {
        if let Ok(resp) = client.get(&curl).send().await {
            if resp.status().is_success() {
                reachable = true;
                if let Ok(api_commits) = resp.json::<Vec<ApiCommit>>().await {
                    commits = api_commits
                        .into_iter()
                        .map(|c| {
                            let short_sha = c.sha.chars().take(7).collect();
                            let first_line = c
                                .commit
                                .message
                                .lines()
                                .next()
                                .unwrap_or("")
                                .trim()
                                .to_string();
                            let author = c
                                .commit
                                .author
                                .as_ref()
                                .and_then(|a| a.name.clone())
                                .unwrap_or_default();
                            let date = c
                                .commit
                                .author
                                .as_ref()
                                .and_then(|a| a.date.clone())
                                .unwrap_or_default();
                            GithubCommitInfo {
                                sha: c.sha,
                                short_sha,
                                message: first_line,
                                author,
                                date,
                                html_url: c.html_url,
                            }
                        })
                        .collect();
                    break;
                }
            }
        }
    }

    let (recommended_asset_mode, recommended_asset) = match latest_release {
        Some(ref rel) => pick_release_asset(&rel.assets, port_installed_on_disk),
        None => (
            if port_installed_on_disk { "update" } else { "full" }.into(),
            None,
        ),
    };

    // Detect launcher self-update from our own repo `Mosno12/RAGE-WORKSHOP`
    let mut launcher_update_available = false;
    let mut launcher_asset_name = None;
    let mut launcher_asset_url = None;
    if repo.eq_ignore_ascii_case("Mosno12/RAGE-WORKSHOP") {
        if let Some(ref rel) = latest_release {
            let tag_ver = rel.tag_name.trim().trim_start_matches('v');
            let cur_ver = current_launcher_version.trim().trim_start_matches('v');
            if !tag_ver.is_empty() && !tag_ver.eq_ignore_ascii_case(cur_ver) {
                if let Some(la) = rel.assets.iter().find(|a| is_launcher_exe_asset(&a.name)) {
                    launcher_update_available = true;
                    launcher_asset_name = Some(la.name.clone());
                    launcher_asset_url = Some(la.download_url.clone());
                }
            }
        }
    }

    // Trigger mandatory update ONLY when installed port is outdated (never trap uninstalled port!)
    // or when a newer launcher binary is available.
    let port_update_needed = port_installed_on_disk
        && !installed_version.eq_ignore_ascii_case("local")
        && !installed_version.eq_ignore_ascii_case("not-installed")
        && latest_release.as_ref().is_some_and(|rel| {
            let cur = installed_version.trim().trim_start_matches('v');
            let tag = rel.tag_name.trim().trim_start_matches('v');
            !tag.is_empty() && !cur.eq_ignore_ascii_case(tag) && recommended_asset.is_some()
        });
    let has_update = port_update_needed || launcher_update_available;

    if status_message.is_empty() {
        if let Some(ref rel) = latest_release {
            status_message = if !port_installed_on_disk {
                format!("Ready to install {} (FULL)", rel.tag_name)
            } else if has_update {
                format!("Update {} available", rel.tag_name)
            } else {
                format!("Up to date ({})", rel.tag_name)
            };
        } else if reachable {
            status_message = format!("Connected to {repo} — no published releases yet");
        }
    }

    GithubCheckResponse {
        repo,
        channel: "main".into(),
        reachable,
        status_message,
        has_update,
        recommended_asset_mode,
        recommended_asset,
        launcher_update_available,
        launcher_asset_name,
        launcher_asset_url,
        latest_release,
        releases: releases_vec,
        commits,
        checked_at: now,
    }
}

fn sanitize_zip_member(name: &str) -> Option<PathBuf> {
    let mut clean = PathBuf::new();
    for c in Path::new(name).components() {
        match c {
            Component::Normal(seg) => clean.push(seg),
            Component::CurDir => {}
            _ => return None,
        }
    }
    if clean.as_os_str().is_empty() {
        None
    } else {
        Some(clean)
    }
}

fn locate_port_exe_in_dir(root: &Path) -> Option<String> {
    let mut fallback_larp: Option<String> = None;
    for entry in walkdir::WalkDir::new(root).max_depth(3).into_iter().flatten() {
        if !entry.file_type().is_file() {
            continue;
        }
        let fname = entry.file_name().to_string_lossy();
        if fname.eq_ignore_ascii_case("rage-workshop-port.exe") {
            return Some(entry.path().to_string_lossy().to_string());
        }
        if fname.eq_ignore_ascii_case("larp.exe") && fallback_larp.is_none() {
            fallback_larp = Some(entry.path().to_string_lossy().to_string());
        }
    }
    fallback_larp
}

async fn fetch_expected_sha256(
    client: &reqwest::Client,
    sha256_asset_url: Option<&str>,
    asset_name: &str,
    token: &str,
) -> Option<String> {
    let sha_url = sha256_asset_url?;
    let mut req = client.get(sha_url);
    if !token.trim().is_empty() {
        req = req.bearer_auth(token.trim());
    }
    let resp = req.send().await.ok()?;
    if !resp.status().is_success() {
        return None;
    }
    let txt = resp.text().await.ok()?;
    let mut fallback = None;
    for line in txt.lines() {
        let token_part = line.split_whitespace().next().unwrap_or("").trim();
        if token_part.len() == 64 && token_part.chars().all(|c| c.is_ascii_hexdigit()) {
            if line.contains(asset_name) {
                return Some(token_part.to_ascii_lowercase());
            }
            if fallback.is_none() {
                fallback = Some(token_part.to_ascii_lowercase());
            }
        }
    }
    fallback
}

pub async fn download_and_install_release(
    app: &AppHandle,
    install_dir: &Path,
    downloads_dir: &Path,
    tag_name: &str,
    asset_url: &str,
    asset_name: &str,
    sha256_asset_url: Option<&str>,
    is_update_overlay: bool,
    token: &str,
    task_id: &str,
) -> Result<GithubInstallResult, String> {
    let client = reqwest::Client::builder()
        .user_agent("RAGE-Workshop/1.0")
        .timeout(Duration::from_secs(600))
        .build()
        .map_err(|e| format!("HTTP client error: {e}"))?;

    let emit = |phase: &str, pct: f64, msg: String, speed: Option<f64>, done: bool, err: Option<String>| {
        let _ = app.emit(
            "task-progress",
            TaskProgressEvent {
                task_id: task_id.to_string(),
                phase: phase.into(),
                percent: pct.clamp(0.0, 100.0),
                message: msg,
                speed_mb_s: speed,
                done,
                error: err,
            },
        );
    };

    let mode_tag = if is_update_overlay { "UPDATE" } else { "FULL" };
    emit(
        "downloading",
        1.0,
        format!("[{mode_tag}] Downloading {asset_name}..."),
        Some(0.0),
        false,
        None,
    );

    let expected_sha = fetch_expected_sha256(&client, sha256_asset_url, asset_name, token).await;

    let safe_tag: String = tag_name
        .chars()
        .map(|c| if c.is_ascii_alphanumeric() || c == '.' || c == '-' || c == '_' { c } else { '_' })
        .collect();
    fs::create_dir_all(downloads_dir).map_err(|e| format!("Create downloads dir: {e}"))?;
    let archive_path = downloads_dir.join(format!("{safe_tag}_{asset_name}"));

    let mut req = client.get(asset_url);
    if !token.trim().is_empty() {
        req = req.bearer_auth(token.trim());
    }
    let resp = req
        .send()
        .await
        .map_err(|e| format!("Download request failed: {e}"))?;
    if !resp.status().is_success() {
        return Err(format!("Download failed with HTTP {}", resp.status().as_u16()));
    }

    let total_bytes = resp.content_length().unwrap_or(0);
    let mut file = File::create(&archive_path).map_err(|e| format!("Create temp file: {e}"))?;
    let mut hasher = Sha256::new();
    let mut stream = resp.bytes_stream();
    let mut downloaded = 0u64;
    let started = Instant::now();
    let mut last_emit = Instant::now();

    while let Some(chunk_res) = stream.next().await {
        let chunk = chunk_res.map_err(|e| format!("Stream error: {e}"))?;
        file.write_all(&chunk).map_err(|e| format!("Write chunk: {e}"))?;
        hasher.update(&chunk);
        downloaded += chunk.len() as u64;

        if last_emit.elapsed() >= Duration::from_millis(100) {
            let elapsed = started.elapsed().as_secs_f64().max(0.001);
            let speed_mb = (downloaded as f64 / 1_048_576.0) / elapsed;
            let pct = if total_bytes > 0 {
                (downloaded as f64 / total_bytes as f64) * 75.0
            } else {
                35.0
            };
            emit(
                "downloading",
                pct,
                format!(
                    "[{mode_tag}] {:.1} / {:.1} MB ({:.1} MB/s)",
                    downloaded as f64 / 1_048_576.0,
                    total_bytes as f64 / 1_048_576.0,
                    speed_mb
                ),
                Some((speed_mb * 10.0).round() / 10.0),
                false,
                None,
            );
            last_emit = Instant::now();
        }
    }
    file.flush().ok();
    drop(file);

    emit("verifying_sha256", 80.0, "Verifying SHA-256 checksum...".into(), None, false, None);
    let actual_sha = hex::encode(hasher.finalize());
    let sha256_verified = expected_sha.as_ref().map(|exp| exp == &actual_sha);
    if sha256_verified == Some(false) {
        let _ = fs::remove_file(&archive_path);
        let msg = format!(
            "SHA-256 mismatch! Expected {}, got {}",
            expected_sha.unwrap_or_default(),
            actual_sha
        );
        emit("error", 100.0, msg.clone(), None, true, Some(msg.clone()));
        return Err(msg);
    }

    fs::create_dir_all(install_dir).map_err(|e| format!("Create port install dir: {e}"))?;
    let mut extracted = 0u64;

    if asset_name.to_ascii_lowercase().ends_with(".zip") {
        emit("extracting", 85.0, "Extracting release archive...".into(), None, false, None);
        let f = File::open(&archive_path).map_err(|e| format!("Open archive: {e}"))?;
        let mut zip_arch = zip::ZipArchive::new(f).map_err(|e| format!("Invalid zip: {e}"))?;

        // Detect single top-level wrapper folder (e.g. `larp-v1.2.4-windows-FULL/`)
        let mut top_roots: Vec<String> = Vec::new();
        for i in 0..zip_arch.len() {
            if let Ok(entry) = zip_arch.by_index(i) {
                if !entry.is_dir() {
                    if let Some(rel) = sanitize_zip_member(entry.name()) {
                        if let Some(first) = rel.components().next() {
                            let s = first.as_os_str().to_string_lossy().to_string();
                            if !top_roots.contains(&s) {
                                top_roots.push(s);
                            }
                        }
                    }
                }
            }
        }
        let strip_prefix = if top_roots.len() == 1
            && !matches!(
                top_roots[0].to_ascii_lowercase().as_str(),
                "bin" | "dlss" | "fsr" | "d3d12" | "shader-replace" | "mods" | "data" | "cache"
            )
            && zip_arch.len() > 1
        {
            Some(top_roots[0].clone())
        } else {
            None
        };

        let total = zip_arch.len().max(1);
        for i in 0..zip_arch.len() {
            let mut entry = zip_arch.by_index(i).map_err(|e| format!("Zip entry: {e}"))?;
            if entry.is_dir() {
                continue;
            }
            let Some(mut rel) = sanitize_zip_member(entry.name()) else {
                continue;
            };
            if let Some(ref pref) = strip_prefix {
                if let Ok(stripped) = rel.strip_prefix(pref) {
                    rel = stripped.to_path_buf();
                }
            }
            if rel.as_os_str().is_empty() {
                continue;
            }
            let dest = install_dir.join(&rel);
            // Preserve user configuration files on UPDATE overlays
            if is_update_overlay && dest.is_file() {
                let fname = rel
                    .file_name()
                    .and_then(|s| s.to_str())
                    .unwrap_or("")
                    .to_ascii_lowercase();
                if matches!(fname.as_str(), "game-dir.txt" | "controls.ini" | "vise.ini") {
                    continue;
                }
            }
            if let Some(p) = dest.parent() {
                fs::create_dir_all(p).map_err(|e| format!("Create dir: {e}"))?;
            }
            let mut out = File::create(&dest).map_err(|e| format!("Create file: {e}"))?;
            io::copy(&mut entry, &mut out).map_err(|e| format!("Extract file: {e}"))?;
            extracted += 1;
            let pct = 85.0 + ((i + 1) as f64 / total as f64) * 14.0;
            if i % 8 == 0 {
                emit("extracting", pct, format!("Extracting ({}/{})...", i + 1, total), None, false, None);
            }
        }
    } else {
        let dest = install_dir.join(asset_name);
        fs::copy(&archive_path, &dest).map_err(|e| format!("Copy downloaded file: {e}"))?;
        extracted = 1;
    }

    let _ = fs::remove_file(&archive_path);
    let exe_path = locate_port_exe_in_dir(install_dir);

    emit(
        "done",
        100.0,
        format!("Installed {tag_name} ({mode_tag}, {extracted} files)"),
        None,
        true,
        None,
    );

    Ok(GithubInstallResult {
        install_dir: install_dir.to_string_lossy().to_string(),
        exe_path,
        sha256: actual_sha,
        sha256_verified,
        files_extracted: extracted,
    })
}

/// Downloads a newer `rage-workshop-launcher.exe`, verifies SHA-256, and swaps the running binary cleanly on Windows.
pub async fn self_update_launcher(
    app: &AppHandle,
    asset_url: &str,
    asset_name: &str,
    sha256_asset_url: Option<&str>,
    token: &str,
    task_id: &str,
) -> Result<(), String> {
    let current_exe = std::env::current_exe().map_err(|e| format!("Resolve current exe: {e}"))?;
    let client = reqwest::Client::builder()
        .user_agent("RAGE-Workshop/1.0")
        .timeout(Duration::from_secs(300))
        .build()
        .map_err(|e| format!("HTTP client error: {e}"))?;

    let emit = |phase: &str, pct: f64, msg: String, speed: Option<f64>, done: bool| {
        let _ = app.emit(
            "task-progress",
            TaskProgressEvent {
                task_id: task_id.to_string(),
                phase: phase.into(),
                percent: pct.clamp(0.0, 100.0),
                message: msg,
                speed_mb_s: speed,
                done,
                error: None,
            },
        );
    };

    emit("downloading", 5.0, format!("Downloading {asset_name}..."), Some(0.0), false);
    let expected_sha = fetch_expected_sha256(&client, sha256_asset_url, asset_name, token).await;

    let tmp_dir = std::env::temp_dir().join("rage-workshop-selfupdate");
    fs::create_dir_all(&tmp_dir).map_err(|e| format!("Create temp dir: {e}"))?;
    let new_exe = tmp_dir.join("rage-workshop-new.exe");

    let resp = client
        .get(asset_url)
        .send()
        .await
        .map_err(|e| format!("Launcher download failed: {e}"))?;
    if !resp.status().is_success() {
        return Err(format!("Launcher download HTTP {}", resp.status().as_u16()));
    }
    let total = resp.content_length().unwrap_or(0);
    let mut f = File::create(&new_exe).map_err(|e| format!("Create new exe: {e}"))?;
    let mut hasher = Sha256::new();
    let mut stream = resp.bytes_stream();
    let mut got = 0u64;
    let started = Instant::now();
    let mut last_emit = Instant::now();

    while let Some(chunk_res) = stream.next().await {
        let chunk = chunk_res.map_err(|e| format!("Stream error: {e}"))?;
        f.write_all(&chunk).map_err(|e| format!("Write chunk: {e}"))?;
        hasher.update(&chunk);
        got += chunk.len() as u64;
        if last_emit.elapsed() >= Duration::from_millis(100) {
            let speed = (got as f64 / 1_048_576.0) / started.elapsed().as_secs_f64().max(0.001);
            let pct = if total > 0 { 5.0 + (got as f64 / total as f64) * 80.0 } else { 50.0 };
            emit("downloading", pct, format!("Downloading launcher ({:.1} MB/s)...", speed), Some((speed * 10.0).round() / 10.0), false);
            last_emit = Instant::now();
        }
    }
    f.flush().ok();
    drop(f);

    emit("verifying_sha256", 90.0, "Verifying launcher SHA-256...".into(), None, false);
    let actual_sha = hex::encode(hasher.finalize());
    if let Some(exp) = expected_sha {
        if exp != actual_sha {
            let _ = fs::remove_file(&new_exe);
            return Err(format!("Launcher SHA-256 mismatch: expected {exp}, got {actual_sha}"));
        }
    }

    emit("restarting", 98.0, "Applying update and restarting RAGE Workshop...".into(), None, true);

    #[cfg(windows)]
    {
        use std::os::windows::process::CommandExt;
        const CREATE_NO_WINDOW: u32 = 0x0800_0000;
        let cmd_path = tmp_dir.join("apply-update.cmd");
        let cur_str = current_exe.to_string_lossy();
        let new_str = new_exe.to_string_lossy();
        let script = format!(
            "@echo off\r\nping 127.0.0.1 -n 2 > nul\r\nmove /Y \"{new_str}\" \"{cur_str}\" > nul\r\nstart \"\" \"{cur_str}\"\r\ndel \"%~f0\"\r\n"
        );
        fs::write(&cmd_path, script).map_err(|e| format!("Write update script: {e}"))?;
        std::process::Command::new("cmd.exe")
            .args(["/C", &cmd_path.to_string_lossy()])
            .creation_flags(CREATE_NO_WINDOW)
            .spawn()
            .map_err(|e| format!("Spawn updater: {e}"))?;
        app.exit(0);
    }

    Ok(())
}

#[cfg(test)]
mod tests {
    use super::*;

    fn mk_asset(name: &str) -> GithubAsset {
        GithubAsset {
            name: name.into(),
            download_url: format!("https://example.invalid/{name}"),
            size_bytes: 100,
            content_type: String::new(),
        }
    }

    #[test]
    fn pick_release_asset_prefers_full_then_update() {
        let assets = vec![
            mk_asset("SHA256SUMS.txt"),
            mk_asset("rage-workshop-launcher.exe"),
            mk_asset("larp-v1.2.4-linux-FULL.tar.gz"),
            mk_asset("larp-v1.2.4-windows-UPDATE.zip"),
            mk_asset("larp-v1.2.4-windows-FULL.zip"),
        ];

        let (mode_fresh, asset_fresh) = pick_release_asset(&assets, false);
        assert_eq!(mode_fresh, "full");
        assert_eq!(asset_fresh.unwrap().name, "larp-v1.2.4-windows-FULL.zip");

        let (mode_upd, asset_upd) = pick_release_asset(&assets, true);
        assert_eq!(mode_upd, "update");
        assert_eq!(asset_upd.unwrap().name, "larp-v1.2.4-windows-UPDATE.zip");
    }
}
