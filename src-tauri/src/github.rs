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
    #[serde(default)]
    name: Option<String>,
    #[serde(default)]
    body: Option<String>,
    #[serde(default)]
    published_at: Option<String>,
    #[serde(default)]
    created_at: Option<String>,
    #[serde(default)]
    html_url: Option<String>,
    #[serde(default)]
    prerelease: bool,
    #[serde(default)]
    draft: bool,
    #[serde(default)]
    assets: Vec<ApiAsset>,
}

#[derive(Debug, Deserialize)]
struct ApiAsset {
    name: String,
    browser_download_url: String,
    #[serde(default)]
    size: u64,
    #[serde(default)]
    content_type: Option<String>,
}

#[derive(Debug, Deserialize)]
struct ApiCommit {
    sha: String,
    #[serde(default)]
    html_url: Option<String>,
    #[serde(default)]
    created: Option<String>,
    commit: ApiCommitInner,
}

#[derive(Debug, Deserialize)]
struct ApiCommitInner {
    #[serde(default)]
    message: String,
    #[serde(default)]
    author: Option<ApiCommitAuthor>,
}

#[derive(Debug, Deserialize)]
struct ApiCommitAuthor {
    #[serde(default)]
    name: Option<String>,
    #[serde(default)]
    date: Option<String>,
}

#[derive(Debug, Clone, Copy, PartialEq, Eq)]
pub enum ForgeKind {
    GitHub,
    Gitea,
}

#[derive(Debug, Clone, PartialEq, Eq)]
pub struct RepoSpec {
    pub kind: ForgeKind,
    pub base_url: String,
    pub slug: String,
}

impl RepoSpec {
    pub fn display_repo(&self) -> String {
        match self.kind {
            ForgeKind::GitHub => self.slug.clone(),
            ForgeKind::Gitea => format!("{}/{}", self.base_url, self.slug),
        }
    }

    pub fn web_url(&self) -> String {
        format!("{}/{}", self.base_url, self.slug)
    }

    pub fn releases_api_url(&self) -> String {
        match self.kind {
            ForgeKind::GitHub => format!("https://api.github.com/repos/{}/releases?per_page=25", self.slug),
            ForgeKind::Gitea => format!("{}/api/v1/repos/{}/releases?limit=25", self.base_url, self.slug),
        }
    }

    pub fn release_by_tag_api_url(&self, tag: &str) -> String {
        match self.kind {
            ForgeKind::GitHub => format!("https://api.github.com/repos/{}/releases/tags/{tag}", self.slug),
            ForgeKind::Gitea => format!("{}/api/v1/repos/{}/releases/tags/{tag}", self.base_url, self.slug),
        }
    }

    pub fn commits_api_url(&self) -> String {
        match self.kind {
            ForgeKind::GitHub => format!("https://api.github.com/repos/{}/commits?sha=main&per_page=15", self.slug),
            ForgeKind::Gitea => format!("{}/api/v1/repos/{}/commits?limit=15", self.base_url, self.slug),
        }
    }
}

pub fn parse_repo_spec(repo_raw: &str) -> RepoSpec {
    let trimmed = repo_raw.trim().trim_end_matches('/').trim_end_matches(".git");
    if let Some((scheme, rest)) = trimmed.split_once("://") {
        if let Some((host, path)) = rest.split_once('/') {
            let slug = path.trim_matches('/').to_string();
            if host.eq_ignore_ascii_case("github.com") {
                return RepoSpec {
                    kind: ForgeKind::GitHub,
                    base_url: "https://github.com".into(),
                    slug,
                };
            }
            return RepoSpec {
                kind: ForgeKind::Gitea,
                base_url: format!("{scheme}://{host}"),
                slug,
            };
        }
    }
    let lower = trimmed.to_ascii_lowercase();
    if let Some(idx) = lower.find("github.com/") {
        return RepoSpec {
            kind: ForgeKind::GitHub,
            base_url: "https://github.com".into(),
            slug: trimmed[idx + "github.com/".len()..].trim_matches('/').to_string(),
        };
    }
    if let Some(idx) = lower.find("git.larpcity.xyz/") {
        return RepoSpec {
            kind: ForgeKind::Gitea,
            base_url: "https://git.larpcity.xyz".into(),
            slug: trimmed[idx + "git.larpcity.xyz/".len()..].trim_matches('/').to_string(),
        };
    }
    RepoSpec {
        kind: ForgeKind::GitHub,
        base_url: "https://github.com".into(),
        slug: trimmed.to_string(),
    }
}

fn api_release_to_info(spec: &RepoSpec, r: ApiRelease) -> GithubReleaseInfo {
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

    let fallback_html = format!("{}/releases/tag/{}", spec.web_url(), r.tag_name);
    let published = r
        .published_at
        .filter(|s| !s.is_empty())
        .or_else(|| r.created_at.filter(|s| !s.is_empty()))
        .unwrap_or_default();

    GithubReleaseInfo {
        tag_name: r.tag_name.clone(),
        name: r.name.filter(|s| !s.is_empty()).unwrap_or(r.tag_name),
        body: r.body.unwrap_or_default(),
        published_at: published,
        html_url: r.html_url.filter(|s| !s.is_empty()).unwrap_or(fallback_html),
        prerelease: r.prerelease,
        assets,
        sha256_asset_url: sha_url,
    }
}

pub fn parse_api_releases_json(spec: &RepoSpec, raw_json: &str) -> Result<Vec<GithubReleaseInfo>, String> {
    let api_rels: Vec<ApiRelease> =
        serde_json::from_str(raw_json).map_err(|e| format!("Parse releases JSON: {e}"))?;
    Ok(api_rels
        .into_iter()
        .filter(|r| !r.draft)
        .map(|r| api_release_to_info(spec, r))
        .collect())
}

fn build_client(spec: &RepoSpec, token: &str) -> Result<reqwest::Client, String> {
    let mut headers = reqwest::header::HeaderMap::new();
    let accept = match spec.kind {
        ForgeKind::GitHub => "application/vnd.github+json",
        ForgeKind::Gitea => "application/json",
    };
    headers.insert(
        reqwest::header::ACCEPT,
        reqwest::header::HeaderValue::from_static(accept),
    );
    // Only send GitHub token to GitHub hosts (avoid 401 from Gitea on foreign GitHub PATs).
    if spec.kind == ForgeKind::GitHub && !token.trim().is_empty() {
        let val = format!("Bearer {}", token.trim());
        if let Ok(hv) = reqwest::header::HeaderValue::from_str(&val) {
            headers.insert(reqwest::header::AUTHORIZATION, hv);
        }
    }
    reqwest::Client::builder()
        .user_agent("RAGE-Workshop/1.4")
        .default_headers(headers)
        .connect_timeout(Duration::from_secs(6))
        .timeout(Duration::from_secs(12))
        .build()
        .map_err(|e| format!("HTTP client error: {e}"))
}

fn normalize_release_tag(tag: &str) -> &str {
    tag.trim().trim_start_matches(['v', 'V'])
}

/// Returns `true` when two release tags refer to the same semantic tag (ignoring leading `v`/`V`).
pub fn is_same_release_tag(a: &str, b: &str) -> bool {
    let na = normalize_release_tag(a);
    let nb = normalize_release_tag(b);
    !na.is_empty() && na.eq_ignore_ascii_case(nb)
}

/// Scans running processes whose executable lives inside `target_dir` (excluding self).
pub fn find_running_processes_in_dir(target_dir: &Path) -> Vec<(u32, String)> {
    let Ok(dir_norm) = target_dir.canonicalize().or_else(|_| Ok::<PathBuf, std::io::Error>(target_dir.to_path_buf())) else {
        return Vec::new();
    };
    let dir_str = dir_norm
        .to_string_lossy()
        .trim_start_matches(r"\\?\")
        .to_ascii_lowercase();
    if dir_str.is_empty() {
        return Vec::new();
    }
    let self_pid = std::process::id();
    let mut sys = sysinfo::System::new();
    sys.refresh_processes(sysinfo::ProcessesToUpdate::All, true);
    let mut matches = Vec::new();
    for (pid, proc_info) in sys.processes() {
        let pid_u32 = pid.as_u32();
        if pid_u32 == self_pid {
            continue;
        }
        if let Some(exe_path) = proc_info.exe() {
            let exe_norm = exe_path
                .canonicalize()
                .unwrap_or_else(|_| exe_path.to_path_buf())
                .to_string_lossy()
                .trim_start_matches(r"\\?\")
                .to_ascii_lowercase();
            let dir_prefix = if dir_str.ends_with('\\') || dir_str.ends_with('/') {
                dir_str.clone()
            } else {
                format!("{dir_str}\\")
            };
            if exe_norm.starts_with(&dir_prefix) || exe_norm == dir_str {
                let name = proc_info.name().to_string_lossy().to_string();
                matches.push((pid_u32, name));
            }
        }
    }
    matches
}

/// Terminates any running processes inside `target_dir` cleanly (exact PIDs only) and waits up to ~3.5s
/// for OS file handles to unlock before overwriting/deleting files.
pub fn stop_processes_in_dir(target_dir: &Path) -> usize {
    let procs = find_running_processes_in_dir(target_dir);
    if procs.is_empty() {
        return 0;
    }
    let mut sys = sysinfo::System::new();
    sys.refresh_processes(sysinfo::ProcessesToUpdate::All, true);
    let mut killed = 0usize;
    for (pid_u32, _) in &procs {
        if let Some(p) = sys.process(sysinfo::Pid::from_u32(*pid_u32)) {
            if p.kill() {
                killed += 1;
            }
        }
    }
    // Poll briefly until handles release
    let deadline = Instant::now() + Duration::from_millis(3500);
    while Instant::now() < deadline {
        if find_running_processes_in_dir(target_dir).is_empty() {
            break;
        }
        std::thread::sleep(Duration::from_millis(120));
    }
    killed
}

pub fn format_port_running_error(install_dir: &Path, procs: &[(u32, String)]) -> String {
    let first_name = procs
        .first()
        .map(|(_, n)| n.as_str())
        .unwrap_or("rage-workshop-port.exe");
    let pids: Vec<String> = procs.iter().map(|(p, _)| p.to_string()).collect();
    format!(
        "PORT_RUNNING:{first_name}:{}:{} — Закройте игру ({first_name}, PID {}) перед обновлением или удалением порта.",
        pids.join(","),
        install_dir.display(),
        pids.join(", ")
    )
}

fn is_sharing_or_lock_error(e: &io::Error) -> bool {
    matches!(e.raw_os_error(), Some(32) | Some(33) | Some(5))
        || e.kind() == io::ErrorKind::PermissionDenied
}

/// Removes stale `.rw-old-*` backup files left over from locked-file swaps on previous runs.
pub fn cleanup_old_files_in_dir(root: &Path) {
    if !root.is_dir() {
        return;
    }
    for entry in walkdir::WalkDir::new(root).max_depth(5).into_iter().flatten() {
        if !entry.file_type().is_file() {
            continue;
        }
        let name = entry.file_name().to_string_lossy();
        if name.contains(".rw-old-") {
            let _ = fs::remove_file(entry.path());
        }
    }
}

/// Writes an extracted archive stream to `dest`, retrying transient AV locks and renaming an
/// existing sharing-locked binary (`os error 32`) aside to `.rw-old-<pid>` when possible.
fn write_extracted_file_safe<R: io::Read>(
    dest: &Path,
    reader: &mut R,
    install_dir: &Path,
) -> Result<(), String> {
    if let Some(p) = dest.parent() {
        fs::create_dir_all(p).map_err(|e| format!("Create dir {}: {e}", p.display()))?;
    }

    let mut staged_data: Option<Vec<u8>> = None;

    for attempt in 0..5 {
        match File::create(dest) {
            Ok(mut out) => {
                if let Some(ref buf) = staged_data {
                    out.write_all(buf)
                        .map_err(|e| format!("Write {}: {e}", dest.display()))?;
                } else {
                    io::copy(reader, &mut out)
                        .map_err(|e| format!("Extract {}: {e}", dest.display()))?;
                }
                let _ = out.flush();
                return Ok(());
            }
            Err(e) if is_sharing_or_lock_error(&e) => {
                if staged_data.is_none() {
                    let mut buf = Vec::new();
                    reader
                        .read_to_end(&mut buf)
                        .map_err(|re| format!("Read zip entry for {}: {re}", dest.display()))?;
                    staged_data = Some(buf);
                }
                // Try renaming existing locked file aside on attempt >= 1 (works on Windows for loaded DLL/EXE if share-delete allowed)
                if attempt >= 1 && dest.exists() {
                    let old_name = format!(
                        "{}.rw-old-{}",
                        dest.file_name().and_then(|s| s.to_str()).unwrap_or("file"),
                        std::process::id()
                    );
                    let old_path = dest.with_file_name(old_name);
                    let _ = fs::remove_file(&old_path);
                    if fs::rename(dest, &old_path).is_ok() {
                        if let Ok(mut out) = File::create(dest) {
                            if let Some(ref buf) = staged_data {
                                out.write_all(buf)
                                    .map_err(|we| format!("Write {}: {we}", dest.display()))?;
                            }
                            let _ = fs::remove_file(&old_path);
                            return Ok(());
                        }
                    }
                }
                if attempt < 4 {
                    std::thread::sleep(Duration::from_millis(90 * (attempt as u64 + 1)));
                    continue;
                }
                let running = find_running_processes_in_dir(install_dir);
                if !running.is_empty() {
                    return Err(format_port_running_error(install_dir, &running));
                }
                return Err(format!(
                    "Файл {} занят другим процессом ({e}). Закройте игру/программы в папке порта и повторите.",
                    dest.display()
                ));
            }
            Err(e) => return Err(format!("Create file {}: {e}", dest.display())),
        }
    }

    unreachable!()
}
fn is_launcher_exe_asset(name: &str) -> bool {
    let l = name.to_ascii_lowercase();
    l.ends_with(".exe") && (l.contains("launcher") || l == "rage-workshop.exe")
}

#[derive(Debug, Clone, PartialEq, Eq)]
enum PreIdent {
    Num(u64),
    Alpha(String),
}

fn tokenize_prerelease(pre: &str) -> Vec<PreIdent> {
    let mut out = Vec::new();
    for seg in pre
        .split(|c: char| matches!(c, '.' | '-' | '_' | '+'))
        .filter(|s| !s.is_empty())
    {
        if let Ok(n) = seg.parse::<u64>() {
            out.push(PreIdent::Num(n));
            continue;
        }
        // Split trailing digits (e.g. `test1` -> `[Alpha("test"), Num(1)]`, `rc3` -> `[Alpha("rc"), Num(3)]`)
        let digit_start = seg
            .char_indices()
            .rev()
            .take_while(|(_, c)| c.is_ascii_digit())
            .last()
            .map(|(i, _)| i);
        if let Some(idx) = digit_start {
            if idx > 0 {
                if let Ok(n) = seg[idx..].parse::<u64>() {
                    out.push(PreIdent::Alpha(seg[..idx].to_ascii_lowercase()));
                    out.push(PreIdent::Num(n));
                    continue;
                }
            }
        }
        out.push(PreIdent::Alpha(seg.to_ascii_lowercase()));
    }
    out
}

fn compare_prerelease(a: &[PreIdent], b: &[PreIdent]) -> std::cmp::Ordering {
    use std::cmp::Ordering;
    for (x, y) in a.iter().zip(b.iter()) {
        let ord = match (x, y) {
            (PreIdent::Num(nx), PreIdent::Num(ny)) => nx.cmp(ny),
            (PreIdent::Num(_), PreIdent::Alpha(_)) => Ordering::Less,
            (PreIdent::Alpha(_), PreIdent::Num(_)) => Ordering::Greater,
            (PreIdent::Alpha(sx), PreIdent::Alpha(sy)) => sx.cmp(sy),
        };
        if ord != Ordering::Equal {
            return ord;
        }
    }
    a.len().cmp(&b.len())
}

/// Compares two semantic version tags (`v1.2.0`, `v1.3.1-rc.2`, `v1.3.1-rc.3-test1`, `v1.3.1`).
/// Returns `true` when `candidate` is strictly newer than `current`.
pub fn is_version_newer(current: &str, candidate: &str) -> bool {
    let parse_ver = |s: &str| -> Option<(Vec<u32>, Option<Vec<PreIdent>>)> {
        let trimmed = s.trim().trim_start_matches(['v', 'V']);
        if trimmed.is_empty() {
            return None;
        }
        let (core, pre_opt) = match trimmed.split_once('-') {
            Some((c, pre)) => (c, Some(tokenize_prerelease(pre))),
            None => (trimmed, None),
        };
        let parts: Vec<u32> = core
            .split('.')
            .filter_map(|p| p.parse::<u32>().ok())
            .collect();
        if parts.is_empty() {
            None
        } else {
            Some((parts, pre_opt))
        }
    };

    match (parse_ver(current), parse_ver(candidate)) {
        (Some((mut a, a_pre)), Some((mut b, b_pre))) => {
            let len = a.len().max(b.len());
            a.resize(len, 0);
            b.resize(len, 0);
            if b != a {
                return b > a;
            }
            match (a_pre, b_pre) {
                (None, None) => false,
                (Some(_), None) => true,  // stable > pre-release
                (None, Some(_)) => false, // pre-release < stable
                (Some(ap), Some(bp)) => compare_prerelease(&bp, &ap) == std::cmp::Ordering::Greater,
            }
        }
        _ => {
            let a = current.trim().trim_start_matches(['v', 'V']);
            let b = candidate.trim().trim_start_matches(['v', 'V']);
            !b.is_empty() && !a.eq_ignore_ascii_case(b)
        }
    }
}

/// Removes leftover `.old` and temp updater directories after a clean self-update restart.
pub fn cleanup_self_update_artifacts() {
    if let Ok(cur) = std::env::current_exe() {
        let old_sibling = cur.with_extension("exe.old");
        if old_sibling.is_file() {
            let _ = fs::remove_file(&old_sibling);
        }
        if let Some(parent) = cur.parent() {
            if let Ok(rd) = fs::read_dir(parent) {
                for entry in rd.flatten() {
                    let name = entry.file_name().to_string_lossy().to_ascii_lowercase();
                    if name.starts_with("rage-workshop") && name.ends_with(".old") {
                        let _ = fs::remove_file(entry.path());
                    }
                }
            }
        }
    }
    let tmp_dir = std::env::temp_dir().join("rage-workshop-selfupdate");
    if tmp_dir.is_dir() {
        let _ = fs::remove_dir_all(&tmp_dir);
    }
}

pub fn is_launcher_self_repo(repo: &str) -> bool {
    let spec = parse_repo_spec(repo);
    spec.kind == ForgeKind::GitHub && spec.slug.eq_ignore_ascii_case("Mosno12/RAGE-WORKSHOP")
}

fn tag_tokens(tag: &str) -> Vec<String> {
    tag.to_ascii_lowercase()
        .split(|c: char| matches!(c, '-' | '_' | '.' | '/' | '+'))
        .filter(|s| !s.is_empty())
        .map(String::from)
        .collect()
}

pub fn is_linux_release_tag(tag: &str) -> bool {
    tag_tokens(tag).iter().any(|t| t == "linux")
}

pub fn is_amd_release_tag(tag: &str) -> bool {
    tag_tokens(tag).iter().any(|t| t == "amd")
}

pub fn is_arc_release_tag(tag: &str) -> bool {
    tag_tokens(tag).iter().any(|t| t == "arc")
}

/// Returns true for non-Windows-NVIDIA platform-specific tags (`-linux`, `-amd`, `-arc`).
pub fn is_non_windows_nvidia_tag(tag: &str) -> bool {
    is_linux_release_tag(tag) || is_amd_release_tag(tag) || is_arc_release_tag(tag)
}

/// Returns true when the tag name itself denotes a pre-release (`-rc`, `-alpha`, `-beta`, `-pre`, `-nightly`).
/// Tags like `v1.2.5` (even if marked `prerelease: true` on GitHub) return `false` so they are
/// eligible on the `"main"` stable channel.
pub fn is_prerelease_tag_name(tag: &str) -> bool {
    let lower = tag.trim().to_ascii_lowercase();
    let Some((_, suffix)) = lower.split_once('-') else {
        return false;
    };
    suffix
        .split(|c: char| matches!(c, '-' | '_' | '.' | '+'))
        .any(|seg| {
            seg == "rc"
                || (seg.starts_with("rc")
                    && seg.len() > 2
                    && seg[2..].chars().all(|c| c.is_ascii_digit()))
                || seg == "alpha"
                || (seg.starts_with("alpha")
                    && seg.len() > 5
                    && seg[5..].chars().all(|c| c.is_ascii_digit()))
                || seg == "beta"
                || (seg.starts_with("beta")
                    && seg.len() > 4
                    && seg[4..].chars().all(|c| c.is_ascii_digit()))
                || seg == "pre"
                || seg == "nightly"
                || seg == "canary"
        })
}

/// Filters out Linux-only tags from the Windows UI release list while keeping all Windows
/// releases (including RC builds and any Windows `-amd` builds) selectable.
pub fn filter_selectable_windows_releases(releases: Vec<GithubReleaseInfo>) -> Vec<GithubReleaseInfo> {
    releases
        .into_iter()
        .filter(|r| !is_linux_release_tag(&r.tag_name))
        .collect()
}

/// Selects the default release for a repo/channel:
/// - `Mosno12/RAGE-WORKSHOP` (launcher self-update): strictly stable `!r.prerelease` & non-RC tags.
/// - Other repos (e.g. `larpcity/larp`): filters out `-linux` / `-amd` tags for default Windows NVIDIA pick;
///   treats non-`-rc`/`-alpha`/`-beta` tags (e.g. `v1.2.5` marked `prerelease: true`) as eligible on `"main"`,
///   and includes `-rc.*` (e.g. `v1.2.6-rc.2`) when `channel == "release-candidate"`/`"nightly"` or `include_prereleases`.
pub fn select_latest_release(
    releases: &[GithubReleaseInfo],
    repo: &str,
    channel: &str,
    include_prereleases: bool,
) -> Option<GithubReleaseInfo> {
    if is_launcher_self_repo(repo) {
        return releases
            .iter()
            .find(|r| {
                !r.prerelease
                    && !is_prerelease_tag_name(&r.tag_name)
                    && !is_non_windows_nvidia_tag(&r.tag_name)
            })
            .cloned();
    }

    let win_nvidia: Vec<&GithubReleaseInfo> = releases
        .iter()
        .filter(|r| !is_non_windows_nvidia_tag(&r.tag_name))
        .collect();
    let win_any: Vec<&GithubReleaseInfo> = if win_nvidia.is_empty() {
        releases
            .iter()
            .filter(|r| !is_linux_release_tag(&r.tag_name))
            .collect()
    } else {
        Vec::new()
    };
    let pool = if !win_nvidia.is_empty() {
        &win_nvidia
    } else {
        &win_any
    };
    if pool.is_empty() {
        return None;
    }

    let allow_rc = include_prereleases
        || channel.eq_ignore_ascii_case("release-candidate")
        || channel.eq_ignore_ascii_case("nightly");
    if allow_rc {
        pool.first().copied().cloned()
    } else {
        pool.iter()
            .find(|r| !is_prerelease_tag_name(&r.tag_name))
            .or_else(|| pool.iter().find(|r| !r.prerelease))
            .or_else(|| pool.first())
            .copied()
            .cloned()
    }
}

/// Extracts unique release tag names (in page order, newest first) from GitHub's
/// `https://github.com/{repo}/releases` HTML page (used on HTTP 403 API rate-limit fallback).
pub fn parse_release_tags_from_html(repo: &str, html: &str) -> Vec<String> {
    let needle = format!("/{}/releases/tag/", repo.to_ascii_lowercase());
    let lower_html = html.to_ascii_lowercase();
    let mut tags = Vec::new();
    let mut search_from = 0usize;

    while let Some(rel_idx) = lower_html[search_from..].find(&needle) {
        let start = search_from + rel_idx + needle.len();
        let rest = &html[start..];
        let end = rest
            .find(|c: char| matches!(c, '"' | '\'' | '?' | '#' | '<' | '>' | ' ' | '\r' | '\n' | '\t'))
            .unwrap_or(rest.len());
        let candidate = rest[..end].trim();
        if !candidate.is_empty()
            && !candidate.contains('/')
            && !tags.iter().any(|t: &String| t.eq_ignore_ascii_case(candidate))
        {
            tags.push(candidate.to_string());
            if tags.len() >= 15 {
                break;
            }
        }
        search_from = start + end;
    }

    tags
}

async fn fetch_expanded_assets(
    client: &reqwest::Client,
    repo: &str,
    tag: &str,
) -> (Vec<GithubAsset>, Option<String>) {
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
            let prefix_lower = format!("/{}/releases/download/{}/", repo.to_ascii_lowercase(), tag.to_ascii_lowercase());
            let lower_html = html.to_ascii_lowercase();
            let mut search_from = 0usize;
            while let Some(rel_idx) = lower_html[search_from..].find(&prefix_lower) {
                let start = search_from + rel_idx + prefix_lower.len();
                let rest = &html[start..];
                if let Some(end) = rest.find('"') {
                    let fname = rest[..end].to_string();
                    if !fname.is_empty() && !fname.contains('/') {
                        let dl = format!("https://github.com/{repo}/releases/download/{tag}/{fname}");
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
                    search_from = start + end;
                } else {
                    break;
                }
            }
        }
    }
    (assets, sha_url)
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
        // Prefer standard Windows zip (non-amd/non-arc-specific first)
        zips.iter()
            .find(|a| {
                let l = a.name.to_ascii_lowercase();
                l.contains(needle) && !l.contains("-amd") && !l.contains("-arc")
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

/// Fetches a single release by exact tag name from either GitHub or Gitea/Forgejo.
/// Allows installing any historical release even if it's older than the top-25 page.
pub async fn fetch_release_by_tag(
    repo_raw: &str,
    tag: &str,
    token: &str,
) -> Result<GithubReleaseInfo, String> {
    let spec = parse_repo_spec(repo_raw);
    let tag_clean = tag.trim();
    if spec.slug.is_empty() || !spec.slug.contains('/') {
        return Err("Repository is not configured".into());
    }
    if tag_clean.is_empty() {
        return Err("Release tag is empty".into());
    }
    let client = build_client(&spec, token)?;
    let url = spec.release_by_tag_api_url(tag_clean);
    match client.get(&url).send().await {
        Ok(resp) if resp.status().is_success() => {
            let api_rel = resp
                .json::<ApiRelease>()
                .await
                .map_err(|e| format!("Invalid release JSON for tag {tag_clean}: {e}"))?;
            Ok(api_release_to_info(&spec, api_rel))
        }
        Ok(resp) if resp.status().as_u16() == 403 && spec.kind == ForgeKind::GitHub => {
            // Rate-limited GitHub fallback via expanded_assets web endpoint
            let (assets, sha_url) = fetch_expanded_assets(&client, &spec.slug, tag_clean).await;
            if assets.is_empty() {
                return Err(format!(
                    "Release '{tag_clean}' not accessible on github.com/{} (HTTP 403)",
                    spec.slug
                ));
            }
            Ok(GithubReleaseInfo {
                tag_name: tag_clean.to_string(),
                name: tag_clean.to_string(),
                body: String::new(),
                published_at: String::new(),
                html_url: format!("https://github.com/{}/releases/tag/{tag_clean}", spec.slug),
                prerelease: is_prerelease_tag_name(tag_clean),
                assets,
                sha256_asset_url: sha_url,
            })
        }
        Ok(resp) => Err(format!(
            "Release '{tag_clean}' was not found on {} (HTTP {}).",
            spec.web_url(),
            resp.status().as_u16()
        )),
        Err(e) => Err(format!(
            "Network error fetching release '{tag_clean}' from {}: {e}",
            spec.web_url()
        )),
    }
}

#[allow(clippy::too_many_arguments)]
pub async fn check_github_updates(
    repo_raw: &str,
    channel: &str,
    include_prereleases: bool,
    installed_version: &str,
    pinned_version: Option<&str>,
    port_installed_on_disk: bool,
    current_launcher_version: &str,
    token: &str,
) -> GithubCheckResponse {
    let spec = parse_repo_spec(repo_raw);
    let repo = spec.display_repo();
    let is_self = is_launcher_self_repo(&repo);
    let normalized_channel = if is_self {
        "main".to_string()
    } else if channel.eq_ignore_ascii_case("release-candidate") {
        "release-candidate".to_string()
    } else if channel.eq_ignore_ascii_case("nightly") {
        "nightly".to_string()
    } else {
        "main".to_string()
    };
    let eff_include_pre = !is_self
        && (include_prereleases
            || normalized_channel == "release-candidate"
            || normalized_channel == "nightly");
    let now = Utc::now().to_rfc3339();
    let empty_err = |msg: String| GithubCheckResponse {
        repo: repo.clone(),
        channel: normalized_channel.clone(),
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

    if spec.slug.is_empty() || !spec.slug.contains('/') {
        return empty_err("Repository is not configured".into());
    }

    let client = match build_client(&spec, token) {
        Ok(c) => c,
        Err(e) => return empty_err(e),
    };

    let rel_url = spec.releases_api_url();
    let mut releases_vec: Vec<GithubReleaseInfo> = Vec::new();
    let mut reachable = false;
    let mut status_message = String::new();

    let mut api_rate_limited = false;

    match client.get(&rel_url).send().await {
        Ok(resp) => {
            let status = resp.status();
            if status.is_success() {
                reachable = true;
                if let Ok(raw_body) = resp.text().await {
                    if let Ok(parsed) = parse_api_releases_json(&spec, &raw_body) {
                        releases_vec = parsed;
                    }
                }
            } else if status.as_u16() == 404 {
                status_message = format!("Repository '{repo}' not found (HTTP 404)");
            } else if status.as_u16() == 403 && spec.kind == ForgeKind::GitHub {
                api_rate_limited = true;
                // Fallback to GitHub web releases HTML (no REST API rate limit!).
                let mut web_ok = false;
                if !is_self || eff_include_pre {
                    if let Ok(list_resp) = client
                        .get(format!("https://github.com/{}/releases", spec.slug))
                        .send()
                        .await
                    {
                        if list_resp.status().is_success() {
                            if let Ok(html) = list_resp.text().await {
                                let tags = parse_release_tags_from_html(&spec.slug, &html);
                                let win_tags: Vec<String> = tags
                                    .into_iter()
                                    .filter(|t| !is_linux_release_tag(t))
                                    .take(6)
                                    .collect();
                                if !win_tags.is_empty() {
                                    reachable = true;
                                    web_ok = true;
                                    let futs = win_tags.iter().map(|tag| {
                                        fetch_expanded_assets(&client, &spec.slug, tag)
                                    });
                                    let results = futures_util::future::join_all(futs).await;
                                    for (tag, (assets, sha_url)) in
                                        win_tags.into_iter().zip(results.into_iter())
                                    {
                                        let is_pre = is_prerelease_tag_name(&tag);
                                        releases_vec.push(GithubReleaseInfo {
                                            tag_name: tag.clone(),
                                            name: tag.clone(),
                                            body: String::new(),
                                            published_at: String::new(),
                                            html_url: format!(
                                                "https://github.com/{}/releases/tag/{tag}",
                                                spec.slug
                                            ),
                                            prerelease: is_pre,
                                            assets,
                                            sha256_asset_url: sha_url,
                                        });
                                    }
                                    status_message =
                                        "Connected via GitHub releases web endpoint".into();
                                }
                            }
                        }
                    }
                }
                if !web_ok {
                    if let Ok(web_resp) = client
                        .get(format!("https://github.com/{}/releases/latest", spec.slug))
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
                                let (assets, sha_url) =
                                    fetch_expanded_assets(&client, &spec.slug, tag).await;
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
                }
            } else {
                status_message = format!("Forge API returned HTTP {}", status.as_u16());
            }
        }
        Err(e) => {
            status_message = format!("Network error contacting {}: {e}", spec.base_url);
        }
    }

    let selectable_releases = filter_selectable_windows_releases(releases_vec);
    let latest_release = select_latest_release(
        &selectable_releases,
        &repo,
        &normalized_channel,
        eff_include_pre,
    );

    // Fetch recent commits (skip redundant REST calls when already rate-limited with 403)
    let mut commits: Vec<GithubCommitInfo> = Vec::new();
    if !api_rate_limited {
        let curl = spec.commits_api_url();
        if let Ok(resp) = client.get(&curl).send().await {
            if resp.status().is_success() {
                reachable = true;
                if let Ok(api_commits) = resp.json::<Vec<ApiCommit>>().await {
                    commits = api_commits
                        .into_iter()
                        .map(|c| {
                            let short_sha: String = c.sha.chars().take(7).collect();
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
                                .filter(|s| !s.is_empty())
                                .or_else(|| c.created.filter(|s| !s.is_empty()))
                                .unwrap_or_default();
                            let html_url = c
                                .html_url
                                .filter(|s| !s.is_empty())
                                .unwrap_or_else(|| format!("{}/commit/{}", spec.web_url(), c.sha));
                            GithubCommitInfo {
                                sha: c.sha,
                                short_sha,
                                message: first_line,
                                author,
                                date,
                                html_url,
                            }
                        })
                        .collect();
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

    // Detect launcher self-update from our own repo `Mosno12/RAGE-WORKSHOP` (strictly stable `!r.prerelease`)
    let mut launcher_update_available = false;
    let mut launcher_asset_name = None;
    let mut launcher_asset_url = None;
    if is_self {
        let stable_launcher_rel = selectable_releases.iter().find(|r| {
            !r.prerelease
                && !is_prerelease_tag_name(&r.tag_name)
                && !is_non_windows_nvidia_tag(&r.tag_name)
        });
        if let Some(rel) = stable_launcher_rel {
            if !is_same_release_tag(current_launcher_version, &rel.tag_name)
                && is_version_newer(current_launcher_version, &rel.tag_name)
            {
                if let Some(la) = rel.assets.iter().find(|a| is_launcher_exe_asset(&a.name)) {
                    launcher_update_available = true;
                    launcher_asset_name = Some(la.name.clone());
                    launcher_asset_url = Some(la.download_url.clone());
                }
            }
        }
    }

    // Respect user's explicitly pinned version so older versions never trap in an update loop.
    let is_pinned = pinned_version
        .map(str::trim)
        .filter(|s| !s.is_empty())
        .is_some_and(|pin| is_same_release_tag(installed_version, pin));

    // Trigger update ONLY when installed port is strictly outdated, NOT pinned, and has a downloadable asset.
    let port_update_needed = port_installed_on_disk
        && !is_pinned
        && !installed_version.eq_ignore_ascii_case("local")
        && !installed_version.eq_ignore_ascii_case("not-installed")
        && latest_release.as_ref().is_some_and(|rel| {
            !is_same_release_tag(installed_version, &rel.tag_name)
                && is_version_newer(installed_version, &rel.tag_name)
                && recommended_asset.is_some()
        });
    let has_update = port_update_needed || launcher_update_available;

    if status_message.is_empty() {
        if let Some(ref rel) = latest_release {
            status_message = if !port_installed_on_disk {
                format!("Ready to install {} (FULL)", rel.tag_name)
            } else if is_pinned {
                format!("Pinned at {} (latest {})", installed_version, rel.tag_name)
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
        channel: normalized_channel,
        reachable,
        status_message,
        has_update,
        recommended_asset_mode,
        recommended_asset,
        launcher_update_available,
        launcher_asset_name,
        launcher_asset_url,
        latest_release,
        releases: selectable_releases,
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

#[allow(clippy::too_many_arguments)]
pub async fn download_and_install_release(
    app: &AppHandle,
    install_dir: &Path,
    downloads_dir: &Path,
    tag_name: &str,
    asset_url: &str,
    asset_name: &str,
    sha256_asset_url: Option<&str>,
    is_update_overlay: bool,
    stop_running: bool,
    token: &str,
    task_id: &str,
) -> Result<GithubInstallResult, String> {
    let emit_progress = |phase: &str, pct: f64, msg: String, speed: Option<f64>, done: bool, err: Option<String>| {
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

    let fail_with = |msg: String| -> Result<GithubInstallResult, String> {
        emit_progress("error", 100.0, msg.clone(), None, true, Some(msg.clone()));
        Err(msg)
    };

    // Pre-flight check: ensure no running port/game binary locks `install_dir` before downloading or extracting.
    if install_dir.is_dir() {
        let running = find_running_processes_in_dir(install_dir);
        if !running.is_empty() {
            if stop_running {
                emit_progress(
                    "preparing",
                    0.5,
                    "Stopping running GTA 6 / port process before update...".into(),
                    None,
                    false,
                    None,
                );
                let dir_clone = install_dir.to_path_buf();
                let _ = tauri::async_runtime::spawn_blocking(move || stop_processes_in_dir(&dir_clone)).await;
                let still_running = find_running_processes_in_dir(install_dir);
                if !still_running.is_empty() {
                    return fail_with(format_port_running_error(install_dir, &still_running));
                }
            } else {
                return fail_with(format_port_running_error(install_dir, &running));
            }
        }
        let dir_clean = install_dir.to_path_buf();
        let _ = tauri::async_runtime::spawn_blocking(move || cleanup_old_files_in_dir(&dir_clean)).await;
    }

    let client = match reqwest::Client::builder()
        .user_agent("RAGE-Workshop/1.0")
        .connect_timeout(Duration::from_secs(8))
        .timeout(Duration::from_secs(600))
        .build()
    {
        Ok(c) => c,
        Err(e) => return fail_with(format!("HTTP client error: {e}")),
    };

    let mode_tag = if is_update_overlay { "UPDATE" } else { "FULL" };
    emit_progress(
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
    if let Err(e) = fs::create_dir_all(downloads_dir) {
        return fail_with(format!("Create downloads dir: {e}"));
    }
    let archive_path = downloads_dir.join(format!("{safe_tag}_{asset_name}"));

    let mut req = client.get(asset_url);
    if !token.trim().is_empty() {
        req = req.bearer_auth(token.trim());
    }
    let resp = match req.send().await {
        Ok(r) => r,
        Err(e) => return fail_with(format!("Download request failed: {e}")),
    };
    if !resp.status().is_success() {
        return fail_with(format!("Download failed with HTTP {}", resp.status().as_u16()));
    }

    let total_bytes = resp.content_length().unwrap_or(0);
    let mut file = match File::create(&archive_path) {
        Ok(f) => f,
        Err(e) => return fail_with(format!("Create temp file: {e}")),
    };
    let mut hasher = Sha256::new();
    let mut stream = resp.bytes_stream();
    let mut downloaded = 0u64;
    let started = Instant::now();
    let mut last_emit = Instant::now();

    while let Some(chunk_res) = stream.next().await {
        let chunk = match chunk_res {
            Ok(c) => c,
            Err(e) => {
                drop(file);
                let _ = fs::remove_file(&archive_path);
                return fail_with(format!("Stream error: {e}"));
            }
        };
        if let Err(e) = file.write_all(&chunk) {
            drop(file);
            let _ = fs::remove_file(&archive_path);
            return fail_with(format!("Write chunk: {e}"));
        }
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
            emit_progress(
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

    emit_progress(
        "verifying_sha256",
        80.0,
        "Verifying SHA-256 checksum...".into(),
        None,
        false,
        None,
    );
    let actual_sha = hex::encode(hasher.finalize());
    let sha256_verified = expected_sha.as_ref().map(|exp| exp == &actual_sha);
    if sha256_verified == Some(false) {
        let _ = fs::remove_file(&archive_path);
        return fail_with(format!(
            "SHA-256 mismatch! Expected {}, got {}",
            expected_sha.unwrap_or_default(),
            actual_sha
        ));
    }

    if let Err(e) = fs::create_dir_all(install_dir) {
        return fail_with(format!("Create port install dir: {e}"));
    }

    // Re-check for running game processes right before extracting (in case game started during download)
    let running_now = find_running_processes_in_dir(install_dir);
    if !running_now.is_empty() {
        if stop_running {
            let dir_clone = install_dir.to_path_buf();
            let _ = tauri::async_runtime::spawn_blocking(move || stop_processes_in_dir(&dir_clone)).await;
        }
        let still = find_running_processes_in_dir(install_dir);
        if !still.is_empty() {
            let _ = fs::remove_file(&archive_path);
            return fail_with(format_port_running_error(install_dir, &still));
        }
    }

    let archive_clone = archive_path.clone();
    let install_clone = install_dir.to_path_buf();
    let asset_name_clone = asset_name.to_string();
    let task_id_clone = task_id.to_string();
    let app_clone = app.clone();

    emit_progress(
        "extracting",
        85.0,
        "Extracting release archive...".into(),
        None,
        false,
        None,
    );

    let extract_res = tauri::async_runtime::spawn_blocking(move || -> Result<(u64, Option<String>), String> {
        let emit_sync = |pct: f64, msg: String| {
            let _ = app_clone.emit(
                "task-progress",
                TaskProgressEvent {
                    task_id: task_id_clone.clone(),
                    phase: "extracting".into(),
                    percent: pct.clamp(0.0, 100.0),
                    message: msg,
                    speed_mb_s: None,
                    done: false,
                    error: None,
                },
            );
        };

        let mut extracted = 0u64;
        if asset_name_clone.to_ascii_lowercase().ends_with(".zip") {
            let f = File::open(&archive_clone).map_err(|e| format!("Open archive: {e}"))?;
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
                let dest = install_clone.join(&rel);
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
                write_extracted_file_safe(&dest, &mut entry, &install_clone)?;
                extracted += 1;
                if i % 16 == 0 || i + 1 == total {
                    let pct = 85.0 + ((i + 1) as f64 / total as f64) * 14.0;
                    emit_sync(pct, format!("Extracting ({}/{})...", i + 1, total));
                }
            }
        } else {
            let dest = install_clone.join(&asset_name_clone);
            fs::copy(&archive_clone, &dest).map_err(|e| format!("Copy downloaded file: {e}"))?;
            extracted = 1;
        }

        cleanup_old_files_in_dir(&install_clone);
        let exe_path = locate_port_exe_in_dir(&install_clone);
        Ok((extracted, exe_path))
    })
    .await;

    let _ = fs::remove_file(&archive_path);

    let (extracted, exe_path) = match extract_res {
        Ok(Ok(tuple)) => tuple,
        Ok(Err(e)) => return fail_with(e),
        Err(e) => return fail_with(format!("Extraction task failed: {e}")),
    };

    emit_progress(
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

/// Generates a UTF-8 safe Windows `.cmd` self-update swap script that:
/// - Sets `chcp 65001 >nul` so Cyrillic/Unicode user profile paths work reliably.
/// - Explicitly checks `errorlevel 1` on BOTH `move /Y` and `copy /Y`.
/// - Verifies that `{cur_str}` exists AND matches `{new_str}` byte size before deleting `{new_str}` or exiting 0.
/// - Cleanly retries inside `:do_swap` if the old binary is briefly locked by Windows/AV.
pub fn build_self_update_cmd_script(
    pid: u32,
    cur_str: &str,
    old_str: &str,
    new_str: &str,
    cur_dir: &str,
) -> String {
    format!(
        "@echo off\r\n\
         chcp 65001 >nul\r\n\
         setlocal EnableExtensions\r\n\
         set \"PID={pid}\"\r\n\
         set \"NEW_SIZE=\"\r\n\
         for %%A in (\"{new_str}\") do set \"NEW_SIZE=%%~zA\"\r\n\
         set /a TRIES=0\r\n\
         :wait_pid\r\n\
         tasklist /FI \"PID eq %PID%\" /FO CSV /NH 2>nul | find \",\"\"%PID%\"\",\" >nul\r\n\
         if not errorlevel 1 (\r\n\
           set /a TRIES+=1\r\n\
           if %TRIES% LSS 30 (\r\n\
             ping -n 1 -w 350 127.0.0.1 >nul 2>&1\r\n\
             goto wait_pid\r\n\
           )\r\n\
         )\r\n\
         set /a SWAPS=0\r\n\
         :do_swap\r\n\
         if exist \"{old_str}\" (\r\n\
           del /F /Q \"{old_str}\" >nul 2>&1\r\n\
         )\r\n\
         if exist \"{cur_str}\" (\r\n\
           move /Y \"{cur_str}\" \"{old_str}\" >nul 2>&1\r\n\
           if errorlevel 1 goto swap_retry\r\n\
         )\r\n\
         copy /Y \"{new_str}\" \"{cur_str}\" >nul 2>&1\r\n\
         if errorlevel 1 goto swap_retry\r\n\
         if not exist \"{cur_str}\" goto swap_retry\r\n\
         set \"CUR_SIZE=\"\r\n\
         for %%B in (\"{cur_str}\") do set \"CUR_SIZE=%%~zB\"\r\n\
         if \"%NEW_SIZE%\"==\"\" goto swap_retry\r\n\
         if not \"%CUR_SIZE%\"==\"%NEW_SIZE%\" goto swap_retry\r\n\
         del /F /Q \"{new_str}\" >nul 2>&1\r\n\
         del /F /Q \"{old_str}\" >nul 2>&1\r\n\
         start \"\" /D \"{cur_dir}\" \"{cur_str}\"\r\n\
         del \"%~f0\" >nul 2>&1\r\n\
         exit /b 0\r\n\
         :swap_retry\r\n\
         set /a SWAPS+=1\r\n\
         if %SWAPS% LSS 20 (\r\n\
           ping -n 1 -w 400 127.0.0.1 >nul 2>&1\r\n\
           goto do_swap\r\n\
         )\r\n\
         if not exist \"{cur_str}\" (\r\n\
           if exist \"{old_str}\" move /Y \"{old_str}\" \"{cur_str}\" >nul 2>&1\r\n\
         )\r\n\
         del \"%~f0\" >nul 2>&1\r\n\
         exit /b 1\r\n"
    )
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
    let emit_full = |phase: &str, pct: f64, msg: String, speed: Option<f64>, done: bool, err: Option<String>| {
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
    let fail = |msg: String| -> Result<(), String> {
        emit_full("error", 100.0, msg.clone(), None, true, Some(msg.clone()));
        Err(msg)
    };

    let current_exe = match std::env::current_exe() {
        Ok(p) => p,
        Err(e) => return fail(format!("Resolve current exe: {e}")),
    };
    let client = match reqwest::Client::builder()
        .user_agent("RAGE-Workshop/1.0")
        .connect_timeout(Duration::from_secs(8))
        .timeout(Duration::from_secs(300))
        .build()
    {
        Ok(c) => c,
        Err(e) => return fail(format!("HTTP client error: {e}")),
    };

    emit_full("downloading", 5.0, format!("Downloading {asset_name}..."), Some(0.0), false, None);
    let expected_sha = fetch_expected_sha256(&client, sha256_asset_url, asset_name, token).await;

    let tmp_dir = std::env::temp_dir().join("rage-workshop-selfupdate");
    if let Err(e) = fs::create_dir_all(&tmp_dir) {
        return fail(format!("Create temp dir: {e}"));
    }
    let new_exe = tmp_dir.join("rage-workshop-new.exe");

    let resp = match client.get(asset_url).send().await {
        Ok(r) => r,
        Err(e) => return fail(format!("Launcher download failed: {e}")),
    };
    if !resp.status().is_success() {
        return fail(format!("Launcher download HTTP {}", resp.status().as_u16()));
    }
    let total = resp.content_length().unwrap_or(0);
    let mut f = match File::create(&new_exe) {
        Ok(file) => file,
        Err(e) => return fail(format!("Create new exe: {e}")),
    };
    let mut hasher = Sha256::new();
    let mut stream = resp.bytes_stream();
    let mut got = 0u64;
    let started = Instant::now();
    let mut last_emit = Instant::now();

    while let Some(chunk_res) = stream.next().await {
        let chunk = match chunk_res {
            Ok(c) => c,
            Err(e) => {
                drop(f);
                let _ = fs::remove_file(&new_exe);
                return fail(format!("Stream error: {e}"));
            }
        };
        if let Err(e) = f.write_all(&chunk) {
            drop(f);
            let _ = fs::remove_file(&new_exe);
            return fail(format!("Write chunk: {e}"));
        }
        hasher.update(&chunk);
        got += chunk.len() as u64;
        if last_emit.elapsed() >= Duration::from_millis(100) {
            let speed = (got as f64 / 1_048_576.0) / started.elapsed().as_secs_f64().max(0.001);
            let pct = if total > 0 { 5.0 + (got as f64 / total as f64) * 80.0 } else { 50.0 };
            emit_full(
                "downloading",
                pct,
                format!("Downloading launcher ({:.1} MB/s)...", speed),
                Some((speed * 10.0).round() / 10.0),
                false,
                None,
            );
            last_emit = Instant::now();
        }
    }
    f.flush().ok();
    drop(f);

    emit_full("verifying_sha256", 90.0, "Verifying launcher SHA-256...".into(), None, false, None);
    let actual_sha = hex::encode(hasher.finalize());
    if let Some(exp) = expected_sha {
        if exp != actual_sha {
            let _ = fs::remove_file(&new_exe);
            return fail(format!("Launcher SHA-256 mismatch: expected {exp}, got {actual_sha}"));
        }
    }

    emit_full(
        "restarting",
        98.0,
        "Applying update and restarting RAGE Workshop...".into(),
        None,
        true,
        None,
    );

    #[cfg(windows)]
    {
        use std::os::windows::process::CommandExt;
        const CREATE_NO_WINDOW: u32 = 0x0800_0000;
        let pid = std::process::id();
        let cmd_path = tmp_dir.join("apply-update.cmd");
        let cur_str = current_exe.to_string_lossy();
        let old_str = current_exe.with_extension("exe.old");
        let old_str = old_str.to_string_lossy();
        let new_str = new_exe.to_string_lossy();
        let cur_dir = current_exe
            .parent()
            .map(|p| p.to_string_lossy().to_string())
            .unwrap_or_else(|| ".".to_string());

        let script = build_self_update_cmd_script(pid, &cur_str, &old_str, &new_str, &cur_dir);
        if let Err(e) = fs::write(&cmd_path, script) {
            return fail(format!("Write update script: {e}"));
        }
        if let Err(e) = std::process::Command::new("cmd.exe")
            .args(["/C", &cmd_path.to_string_lossy()])
            .creation_flags(CREATE_NO_WINDOW)
            .spawn()
        {
            return fail(format!("Spawn updater: {e}"));
        }

        let app_handle = app.clone();
        std::thread::spawn(move || {
            std::thread::sleep(Duration::from_millis(260));
            app_handle.exit(0);
        });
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

    fn mk_release(tag: &str, prerelease: bool) -> GithubReleaseInfo {
        GithubReleaseInfo {
            tag_name: tag.into(),
            name: tag.into(),
            body: String::new(),
            published_at: String::new(),
            html_url: format!("https://github.com/larpcity/larp/releases/tag/{tag}"),
            prerelease,
            assets: vec![mk_asset(&format!("larp-{tag}-windows-FULL.zip"))],
            sha256_asset_url: None,
        }
    }

    #[test]
    fn select_latest_release_handles_larp_channels_and_platform_filters() {
        let releases = vec![
            mk_release("v1.2.6-linux-rc.2", true),
            mk_release("v1.2.6-rc.2", true),
            mk_release("v1.2.5", true),
            mk_release("v1.2.4", false),
        ];

        // On `"main"` (stable): skips `-linux` and `-rc.2`, treats `v1.2.5` (even though prerelease=true) as stable.
        let main_pick = select_latest_release(&releases, "larpcity/larp", "main", false).unwrap();
        assert_eq!(main_pick.tag_name, "v1.2.5");

        // On `"release-candidate"`: skips `-linux`, selects `v1.2.6-rc.2`.
        let rc_pick =
            select_latest_release(&releases, "larpcity/larp", "release-candidate", false).unwrap();
        assert_eq!(rc_pick.tag_name, "v1.2.6-rc.2");

        // With explicit `include_prereleases = true` on `"main"`: selects `v1.2.6-rc.2`.
        let pre_pick = select_latest_release(&releases, "larpcity/larp", "main", true).unwrap();
        assert_eq!(pre_pick.tag_name, "v1.2.6-rc.2");

        // `-amd` tags are skipped for default Windows NVIDIA pick while remaining selectable in Windows list.
        let with_amd = vec![
            mk_release("v1.2.6-linux-rc.2", true),
            mk_release("v1.2.6-amd-rc.2", true),
            mk_release("v1.2.6-rc.2", true),
            mk_release("v1.2.5-amd", true),
            mk_release("v1.2.5", true),
            mk_release("v1.2.4", false),
        ];
        assert_eq!(
            select_latest_release(&with_amd, "larpcity/larp", "main", false)
                .unwrap()
                .tag_name,
            "v1.2.5"
        );
        assert_eq!(
            select_latest_release(&with_amd, "larpcity/larp", "release-candidate", false)
                .unwrap()
                .tag_name,
            "v1.2.6-rc.2"
        );
        let selectable = filter_selectable_windows_releases(with_amd);
        assert!(!selectable.iter().any(|r| r.tag_name == "v1.2.6-linux-rc.2"));
        assert!(selectable.iter().any(|r| r.tag_name == "v1.2.6-amd-rc.2"));
        assert!(selectable.iter().any(|r| r.tag_name == "v1.2.5-amd"));
        assert!(selectable.iter().any(|r| r.tag_name == "v1.2.5"));
        assert!(selectable.iter().any(|r| r.tag_name == "v1.2.6-rc.2"));

        // Ensure `-amd64` is NOT falsely classified as `-amd`.
        assert!(is_non_windows_nvidia_tag("v1.2.6-linux-rc.2"));
        assert!(is_non_windows_nvidia_tag("v1.2.5-amd"));
        assert!(!is_non_windows_nvidia_tag("v1.2.5-amd64"));
        assert!(!is_non_windows_nvidia_tag("v1.2.6-rc.2"));
    }

    #[test]
    fn launcher_self_update_repo_stays_strictly_on_stable_non_prerelease() {
        let releases = vec![
            mk_release("v2.0.0-rc.1", true),
            mk_release("v1.9.0", true),
            mk_release("v1.8.0", false),
        ];
        let picked_main =
            select_latest_release(&releases, "Mosno12/RAGE-WORKSHOP", "main", false).unwrap();
        assert_eq!(picked_main.tag_name, "v1.8.0");

        let picked_rc =
            select_latest_release(&releases, "Mosno12/RAGE-WORKSHOP", "release-candidate", true)
                .unwrap();
        assert_eq!(picked_rc.tag_name, "v1.8.0");
    }

    #[test]
    fn parse_release_tags_from_html_extracts_ordered_unique_tags() {
        let html = r#"
            <a href="/larpcity/larp/releases/tag/v1.2.6-linux-rc.2">v1.2.6-linux-rc.2</a>
            <a href="/larpcity/larp/releases/tag/v1.2.6-rc.2">v1.2.6-rc.2</a>
            <a href="/larpcity/larp/releases/tag/v1.2.6-rc.2">duplicate</a>
            <a href="/larpcity/larp/releases/tag/v1.2.5">v1.2.5</a>
            <a href="/larpcity/larp/releases/tag/v1.2.4">v1.2.4</a>
        "#;
        let tags = parse_release_tags_from_html("larpcity/larp", html);
        assert_eq!(
            tags,
            vec!["v1.2.6-linux-rc.2", "v1.2.6-rc.2", "v1.2.5", "v1.2.4"]
        );
    }

    #[test]
    fn write_extracted_file_safe_overwrites_and_cleans_old_files() {
        let tmp = tempfile::tempdir().unwrap();
        let target = tmp.path().join("bin").join("test.dll");
        fs::create_dir_all(target.parent().unwrap()).unwrap();
        fs::write(&target, b"old-bytes").unwrap();
        fs::write(target.with_file_name("test.dll.rw-old-999"), b"stale").unwrap();

        let mut reader = io::Cursor::new(b"new-bytes-v2".to_vec());
        write_extracted_file_safe(&target, &mut reader, tmp.path()).unwrap();
        assert_eq!(fs::read(&target).unwrap(), b"new-bytes-v2");

        cleanup_old_files_in_dir(tmp.path());
        assert!(!target.with_file_name("test.dll.rw-old-999").exists());
    }

    #[test]
    fn same_release_tag_comparison_prevents_self_loop() {
        assert!(is_same_release_tag("v1.3.0", "1.3.0"));
        assert!(is_same_release_tag("V1.3.0", "v1.3.0"));
        assert!(!is_same_release_tag("v1.2.0", "v1.3.0"));
        assert!(!is_version_newer("v1.3.0", "v1.3.0"));
        assert!(is_version_newer("v1.3.0", "v1.3.1"));
    }

    #[test]
    fn is_version_newer_compares_rc_and_prerelease_identifiers() {
        assert!(is_version_newer("v1.3.1-rc.2", "v1.3.1-rc.3"));
        assert!(is_version_newer("v1.3.1-rc.3", "v1.3.1-rc.4"));
        assert!(is_version_newer("v1.3.1-rc.4", "v1.3.1"));
        assert!(is_version_newer("v1.3.1-rc.2", "v1.3.1-rc.10"));
        assert!(!is_version_newer("v1.3.1-rc.4", "v1.3.1-rc.3"));
        assert!(!is_version_newer("v1.3.1", "v1.3.1-rc.4"));
        assert!(!is_version_newer("v1.3.1-rc.3", "v1.3.1-rc.3"));
        assert!(is_version_newer("v1.3.1-rc.3", "v1.3.1-rc.3-test1"));
        assert!(!is_version_newer("v1.3.1-rc.3-test1", "v1.3.1-rc.3"));
        assert!(is_version_newer("v1.3.1-rc.3-test1", "v1.3.1-rc.4"));
        assert!(is_version_newer("v1.3.1-rc.3-test1", "v1.3.1"));
    }

    #[test]
    fn gitea_repo_spec_and_release_json_parsing_and_arc_filtering() {
        let gitea = parse_repo_spec("https://git.larpcity.xyz/larpcity/larp");
        assert_eq!(gitea.kind, ForgeKind::Gitea);
        assert_eq!(gitea.base_url, "https://git.larpcity.xyz");
        assert_eq!(gitea.slug, "larpcity/larp");
        assert_eq!(
            gitea.releases_api_url(),
            "https://git.larpcity.xyz/api/v1/repos/larpcity/larp/releases?limit=25"
        );
        assert_eq!(
            gitea.commits_api_url(),
            "https://git.larpcity.xyz/api/v1/repos/larpcity/larp/commits?limit=15"
        );
        assert_eq!(
            gitea.release_by_tag_api_url("v1.3.1-rc.3"),
            "https://git.larpcity.xyz/api/v1/repos/larpcity/larp/releases/tags/v1.3.1-rc.3"
        );

        let gh = parse_repo_spec("Mosno12/RAGE-WORKSHOP");
        assert_eq!(gh.kind, ForgeKind::GitHub);
        assert!(is_launcher_self_repo("Mosno12/RAGE-WORKSHOP"));
        assert!(!is_launcher_self_repo("https://git.larpcity.xyz/larpcity/larp"));

        let gitea_json = r#"[
            {
                "tag_name": "v1.3.1-arc-rc.3",
                "name": "v1.3.1-arc-rc.3",
                "body": "Intel Arc test build",
                "created_at": "2026-12-09T10:00:00Z",
                "prerelease": true,
                "draft": false,
                "assets": [
                    {"name": "larp-v1.3.1-arc-rc.3-windows-FULL.zip", "browser_download_url": "https://git.larpcity.xyz/larpcity/larp/releases/download/v1.3.1-arc-rc.3/larp-v1.3.1-arc-rc.3-windows-FULL.zip", "size": 12345}
                ]
            },
            {
                "tag_name": "v1.3.1-rc.3",
                "name": "v1.3.1-rc.3",
                "body": "Windows NVIDIA RC3",
                "published_at": "2026-12-09T11:00:00Z",
                "prerelease": true,
                "draft": false,
                "assets": [
                    {"name": "larp-v1.3.1-rc.3-windows-FULL.zip", "browser_download_url": "https://git.larpcity.xyz/larpcity/larp/releases/download/v1.3.1-rc.3/larp-v1.3.1-rc.3-windows-FULL.zip", "size": 54321}
                ]
            },
            {
                "tag_name": "v1.3.1-linux-rc.3",
                "name": "Linux RC3",
                "prerelease": true,
                "draft": false,
                "assets": []
            }
        ]"#;
        let parsed = parse_api_releases_json(&gitea, gitea_json).unwrap();
        assert_eq!(parsed.len(), 3);
        assert_eq!(
            parsed[0].html_url,
            "https://git.larpcity.xyz/larpcity/larp/releases/tag/v1.3.1-arc-rc.3"
        );
        assert_eq!(parsed[0].published_at, "2026-12-09T10:00:00Z");

        // `-arc` filtered from default Windows NVIDIA pick, but still selectable in Windows UI list
        assert!(is_non_windows_nvidia_tag("v1.3.1-arc-rc.3"));
        let selectable = filter_selectable_windows_releases(parsed);
        assert_eq!(selectable.len(), 2);
        assert!(selectable.iter().any(|r| r.tag_name == "v1.3.1-arc-rc.3"));
        assert!(!selectable.iter().any(|r| r.tag_name == "v1.3.1-linux-rc.3"));
        let picked = select_latest_release(
            &selectable,
            "https://git.larpcity.xyz/larpcity/larp",
            "release-candidate",
            true,
        )
        .unwrap();
        assert_eq!(picked.tag_name, "v1.3.1-rc.3");
    }

    #[test]
    fn self_update_cmd_script_uses_utf8_errorlevel_and_size_verification() {
        let script = build_self_update_cmd_script(
            4242,
            r"C:\Пользователи\Иван\rage-workshop.exe",
            r"C:\Пользователи\Иван\rage-workshop.exe.old",
            r"C:\Temp\rage-workshop-new.exe",
            r"C:\Пользователи\Иван",
        );
        assert!(script.contains("chcp 65001 >nul"));
        assert!(script.contains("move /Y"));
        assert!(script.contains("copy /Y"));
        // Must check errorlevel 1 after BOTH move /Y and copy /Y
        assert!(script.matches("if errorlevel 1 goto swap_retry").count() >= 2);
        // Must verify matching byte size before deleting new_exe or exiting 0
        assert!(script.contains("NEW_SIZE=%%~zA"));
        assert!(script.contains("CUR_SIZE=%%~zB"));
        assert!(script.contains("if not \"%CUR_SIZE%\"==\"%NEW_SIZE%\" goto swap_retry"));
        assert!(script.contains(r"C:\Пользователи\Иван\rage-workshop.exe"));
    }
}
