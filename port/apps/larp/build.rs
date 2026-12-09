//! Exports the two data symbols the D3D12 loader reads to pick the Agility
//! SDK's runtime (`src/agility.rs`), and compiles the replacement shaders.
//!
//! The replacement shaders (`shaders/replace/`, its `README.md`) are loaded
//! by the layer from `target/shader-replace/`, compiled. They are compiled
//! here so that no build of the program leaves them out or behind their
//! sources: each `<16 hex>.<stage>.hlsl` into `<16 hex>.<stage>.dxil` when
//! that is missing or older than the source, any include (`*.hlsli`, `*.h`
//! under `shaders/`), or the compiler; and a `.views` or `.interface` file
//! beside a source of the same name is copied beside the output. A file that fails,
//! is misnamed, or names no source, and a subdirectory under
//! `shaders/replace`, fails the build.
//!
//! The compiler is dxc: the one `DXC` names, else on a Windows host the
//! newest of the Windows Kits, else `dxc` on the path: the file `PATH` (with
//! `PATHEXT` on Windows) gives for it, as for a bare name in `DXC`
//! (`build_support/dxc_path.rs`). Flags: `-O3` (dxc's
//! default, stated); validation on, which also writes the container's hash
//! (native D3D12 refuses a container without one outside developer mode);
//! `-Qstrip_reflect` drops the reflection part, which no runtime reads;
//! `-Qstrip_debug` defensively ensures no debug container section is emitted
//! (without `-Zi`/`-Zs`, current SDK 10.0.26100 emits none, keeping `.dxil`
//! outputs byte-for-byte identical).
//!
//! The script runs again when anything under `shaders/` changes, when the
//! resolved dxc.exe does (with `DXC`, and `PATH` and `PATHEXT` when the
//! compiler is found by them; one that is no file cannot be watched, and the
//! build warns), and when the output folder does: a compiled file
//! taken out of it (to see a fault go with a replacement) is put back by the
//! next build. A build that wrote into that folder is therefore followed by
//! one more run of the script, which writes nothing.

use std::path::{Path, PathBuf};
use std::process::Command;
use std::sync::Mutex;
use std::sync::atomic::{AtomicUsize, Ordering};
use std::time::SystemTime;

#[path = "build_support/shader_sources.rs"]
mod shader_sources;
#[path = "build_support/dxc_path.rs"]
mod dxc_path;
use shader_sources::source_files;

fn main() {
    println!("cargo:rerun-if-changed=build.rs");
    println!("cargo:rerun-if-changed=larp.manifest");
    println!("cargo:rerun-if-changed=larp.manifest.rc");
    if std::env::var("CARGO_CFG_TARGET_ENV").as_deref() == Ok("msvc") {
        println!("cargo:rustc-link-arg-bins=/EXPORT:D3D12SDKVersion,DATA");
        println!("cargo:rustc-link-arg-bins=/EXPORT:D3D12SDKPath,DATA");
        // A `winmm.dll` proxy beside the program is loaded by `mods::load_all`,
        // not while Windows starts the process: mods that read the host's
        // name then see `LARP_HOST_NAME` (`src/host_name.rs`).
        println!("cargo:rustc-link-arg-bins=/DELAYLOAD:winmm.dll");
        // Windows reads `D3D12SDKVersion` when `d3d12.dll` is loaded: on
        // its first use, after `agility::choose` set it in `main`.
        println!("cargo:rustc-link-arg-bins=/DELAYLOAD:d3d12.dll");
        println!("cargo:rustc-link-arg-bins=delayimp.lib");
        if std::env::var("CARGO_CFG_TARGET_OS").as_deref() == Ok("windows") {
            embed_manifest();
        }
    }
    replacements();
}

/// A replacement's stage names and dxc's target profiles.
const STAGES: [(&str, &str); 4] = [("compute", "cs_6_6"), ("pixel", "ps_6_6"), ("vertex", "vs_6_6"), ("mesh", "ms_6_6")];

/// The target profile of a file named `<16 hex>.<stage>` (without its
/// extension); `None` for any other name.
fn profile(name: &str) -> Option<&'static str> {
    let (hash, stage) = name.split_once('.')?;
    if hash.len() != 16 || !hash.bytes().all(|b| b.is_ascii_digit() || (b'a'..=b'f').contains(&b)) {
        return None;
    }
    STAGES.iter().find(|(s, _)| *s == stage).map(|(_, p)| *p)
}

fn modified(path: &Path) -> Option<SystemTime> {
    std::fs::metadata(path).and_then(|m| m.modified()).ok()
}

/// Walks `dir` for the shaders' inputs: a rerun line for every file the
/// compile reads (sources, includes, and the `.views`/`.interface` copies),
/// and the newest include's modification time, since every `.hlsl` output
/// depends on any include.
fn shader_inputs(dir: &Path, newest: &mut Option<SystemTime>) {
    for entry in std::fs::read_dir(dir).into_iter().flatten().flatten() {
        let path = entry.path();
        if path.is_dir() {
            shader_inputs(&path, newest);
            continue;
        }
        let Some(kind) = path.extension().and_then(|e| e.to_str()) else {
            continue;
        };
        if !matches!(kind, "hlsl" | "hlsli" | "h" | "views" | "interface") {
            continue;
        }
        println!("cargo:rerun-if-changed={}", path.display());
        if matches!(kind, "hlsli" | "h") {
            *newest = (*newest).max(modified(&path));
        }
    }
}

fn find_windows_kit_tool(exe: &str) -> Option<PathBuf> {
    #[cfg(windows)]
    {
        let kits = Path::new(r"C:\Program Files (x86)\Windows Kits\10\bin");
        let mut found: Vec<PathBuf> = std::fs::read_dir(kits)
            .into_iter()
            .flatten()
            .flatten()
            .map(|version| version.path().join("x64").join(exe))
            .filter(|tool| tool.is_file())
            .collect();
        found.sort();
        if let Some(newest) = found.pop() {
            return Some(newest);
        }
    }
    #[cfg(not(windows))]
    let _ = exe;
    None
}

/// Compiles `larp.manifest.rc` (`1 24 "larp.manifest"`) via Windows Kit `rc.exe`
/// into `$OUT_DIR\larp_manifest.res` and links it with `/MANIFEST:NO` so
/// `link.exe` embeds the `SegmentHeap` + PerMonitorV2 manifest without requiring
/// `mt.exe` on `PATH` (which `/MANIFEST:EMBED` would fail on).
fn embed_manifest() {
    let Some(rc) = find_windows_kit_tool("rc.exe") else {
        println!("cargo:warning=Windows Kit rc.exe not found; skipping larp.manifest embedding");
        return;
    };
    let manifest_dir = PathBuf::from(env!("CARGO_MANIFEST_DIR"));
    let rc_file = manifest_dir.join("larp.manifest.rc");
    let manifest_file = manifest_dir.join("larp.manifest");
    if !rc_file.is_file() || !manifest_file.is_file() {
        println!("cargo:warning=larp.manifest or larp.manifest.rc missing; skipping manifest embedding");
        return;
    }
    let out_dir = PathBuf::from(std::env::var_os("OUT_DIR").expect("OUT_DIR set by Cargo"));
    let res = out_dir.join("larp_manifest.res");
    let output = Command::new(&rc)
        .current_dir(&manifest_dir)
        .arg("/nologo")
        .arg("/fo")
        .arg(&res)
        .arg("larp.manifest.rc")
        .output()
        .unwrap_or_else(|e| panic!("rc.exe ({}) did not start: {e}", rc.display()));
    assert!(
        output.status.success(),
        "rc.exe ({}) failed compiling {}:\n{}{}",
        rc.display(),
        rc_file.display(),
        String::from_utf8_lossy(&output.stdout),
        String::from_utf8_lossy(&output.stderr)
    );
    println!("cargo:rustc-link-arg-bins={}", res.display());
    println!("cargo:rustc-link-arg-bins=/MANIFEST:NO");
}

/// The compiler: a file's path wherever one can be told, so that it is
/// watched (`replacements`) and the file watched is the file run.
fn dxc() -> PathBuf {
    let named = std::env::var_os("DXC").filter(|d| !d.is_empty());
    if let Some(named) = &named
        && !dxc_path::is_bare(named)
    {
        return named.into();
    }
    if named.is_none()
        && let Some(newest) = find_windows_kit_tool("dxc.exe")
    {
        return newest;
    }
    // A bare name (`DXC=dxc`, or no `DXC` and no Windows Kits) is looked for
    // on the path here, not left to the system when dxc is started: cargo
    // watches files, so only a file found now can be watched, and a path
    // that changes gives another one.
    println!("cargo:rerun-if-env-changed=PATH");
    println!("cargo:rerun-if-env-changed=PATHEXT");
    let name = named.unwrap_or_else(|| "dxc".into());
    let path = std::env::var_os("PATH").unwrap_or_default();
    let pathext = cfg!(windows).then(|| std::env::var("PATHEXT").unwrap_or_default());
    dxc_path::on_path(&name, &path, pathext.as_deref(), Path::is_file).unwrap_or_else(|| name.into())
}

/// Compiler used for opt-in `LARP_BUILD_FAST_REPLACE=1` fast-math replacement
/// shaders: honors explicit `DXC`, else prefers cached DXC `1.10.2611` if
/// staged under `target/deps-cache/tools/dxc-1.10.2611/bin/x64/dxc.exe`, else
/// falls back to the default Windows Kit `dxc()`.
fn fast_dxc(repo: &Path) -> PathBuf {
    if let Some(named) = std::env::var_os("DXC").filter(|d| !d.is_empty()) {
        if !dxc_path::is_bare(&named) {
            return named.into();
        }
        return dxc();
    }
    let cached = repo
        .join("target")
        .join("deps-cache")
        .join("tools")
        .join("dxc-1.10.2611")
        .join("bin")
        .join("x64")
        .join("dxc.exe");
    if cached.is_file() {
        return cached;
    }
    dxc()
}

/// Shaders that MUST keep `-Gis` (strict IEEE) even in the opt-in
/// `target/shader-replace-fast/` build:
/// - 5 `GIS_STRICT` G-buffer pixel shaders
/// - 3 un-clamped HEAD mesh shaders
/// All other 51 unlocked shaders compile without `-Gis` (restoring FMA/fast-math
/// while preserving source-level `precise` on the 85 legacy non-lifted shaders).
const FAST_GIS_STRICT_HASHES: [&str; 8] = [
    "fb93cb23cbe58dc0",
    "3b8e20bfbc47af72",
    "d20282109da0cc14",
    "b3d05023ed08e15e",
    "4479187af47f2660",
    "dbbc6ccc56963935",
    "674e860f9713b8ce",
    "99daf52a34e3b6a4",
];

fn fast_replace_enabled() -> bool {
    std::env::var("LARP_BUILD_FAST_REPLACE")
        .ok()
        .is_some_and(|v| matches!(v.trim().to_ascii_lowercase().as_str(), "1" | "on" | "true" | "yes"))
}

fn fast_fingerprint(compiler: &Path) -> String {
    let version = Command::new(compiler)
        .arg("--version")
        .output()
        .ok()
        .map(|out| {
            let stdout = String::from_utf8_lossy(&out.stdout).trim().to_owned();
            if !stdout.is_empty() {
                stdout
            } else {
                String::from_utf8_lossy(&out.stderr).trim().to_owned()
            }
        })
        .unwrap_or_default();
    let diag = std::env::var_os("CARGO_FEATURE_DIAGNOSTICS").is_some();
    format!(
        "schema=gvs14-fast-replace-v1\ncompiler={}\nversion={}\ndiag={}\ngis_strict={}\n",
        compiler.display(),
        version,
        diag,
        FAST_GIS_STRICT_HASHES.join(","),
    )
}

/// One file compiled; written beside the output and renamed, so a reader
/// never sees half a file, and on failure the old output stays.
fn compile(
    dxc: &Path,
    from: &Path,
    to: &Path,
    profile: &str,
    heap_size: Option<u32>,
    opt_flag: &str,
    enable_16bit: bool,
    strict_ieee: bool,
) -> Result<(), String> {
    let part = to.with_extension("dxil.part");
    let mut command = Command::new(dxc);
    command.args(["-nologo", "-T", profile, "-E", "main", "-HV", "2021", opt_flag, "-Qstrip_reflect", "-Qstrip_debug"]);
    if enable_16bit {
        command.arg("-enable-16bit-types");
    }
    if strict_ieee {
        command.arg("-Gis");
    }
    if let Some(size) = heap_size {
        // No -validator-version pin: dxc 1.8 (the current Windows SDK) rejects
        // 1.9, and the DXIL it emits is what every existing replacement uses.
        command.arg(format!("-DLARP_VIEW_HEAP_SIZE={size}u"));
    }
    if std::env::var_os("CARGO_FEATURE_DIAGNOSTICS").is_some() {
        command.arg("-DLARP_RT_COUNTS");
    }
    let run = command
        .arg(from)
        .arg("-Fo")
        .arg(&part)
        .output()
        .map_err(|e| format!("dxc ({}) did not start: {e}; name the compiler in DXC", dxc.display()))?;
    if !run.status.success() {
        return Err(format!("{}:\n{}", from.display(), String::from_utf8_lossy(&run.stderr)));
    }
    std::fs::rename(&part, to).map_err(|e| format!("{}: {e}", to.display()))
}

/// How many dxc runs go at once. Large sources need no serial pass: dxc peaks
/// near 260 MB on the largest (3 MiB) source and near 110 MB on
/// `191ecaed66eea3b1`, so the default four workers stay near 1 GB. (#249 is the
/// driver's compiler at runtime, not dxc.)
fn parallel_jobs() -> usize {
    if let Ok(val) = std::env::var("LARP_DXC_JOBS")
        && let Ok(n) = val.trim().parse::<usize>()
    {
        return n.clamp(1, 16);
    }
    std::thread::available_parallelism().map_or(2, |n| n.get().min(4))
}

type CompileJob<'a> = (&'a Path, PathBuf, &'static str, Option<u32>, &'static str, bool, bool);

fn run_compile_jobs(compiler: &Path, jobs: &mut [CompileJob<'_>], failed: &mut Vec<String>) {
    if jobs.is_empty() {
        return;
    }
    // Every job runs in the pool (see `parallel_jobs`), largest first, so
    // the longest compiles never start last and run alone.
    jobs.sort_by_cached_key(|(from, ..)| std::cmp::Reverse(std::fs::metadata(from).map_or(0, |m| m.len())));
    let workers = parallel_jobs().min(jobs.len());
    let next = AtomicUsize::new(0);
    let compile_failed = Mutex::new(Vec::new());
    std::thread::scope(|scope| {
        for _ in 0..workers {
            scope.spawn(|| {
                loop {
                    let index = next.fetch_add(1, Ordering::Relaxed);
                    let Some(&(from, ref to, profile, heap_size, opt_flag, enable_16bit, strict_ieee)) = jobs.get(index) else {
                        break;
                    };
                    if let Err(e) = compile(compiler, from, to, profile, heap_size, opt_flag, enable_16bit, strict_ieee) {
                        compile_failed.lock().unwrap().push((index, e));
                    }
                }
            });
        }
    });
    let mut compile_failed = compile_failed.into_inner().unwrap();
    compile_failed.sort_by_key(|(index, _)| *index);
    failed.extend(compile_failed.into_iter().map(|(_, e)| e));
}

fn variants_for(out: &Path, uses_layout: bool, needs_nvidia_od: bool) -> Vec<(PathBuf, Option<u32>, &'static str)> {
    [(out.to_path_buf(), uses_layout.then_some(1_000_000), "-O3")]
        .into_iter()
        .chain(uses_layout.then(|| (out.join("heap-2097152"), Some(2_097_152), "-O3")))
        .chain(needs_nvidia_od.then(|| (out.join("nvidia-od"), uses_layout.then_some(1_000_000), "-Od")))
        .chain((needs_nvidia_od && uses_layout).then(|| {
            (out.join("nvidia-od").join("heap-2097152"), Some(2_097_152), "-Od")
        }))
        .collect()
}

fn replacements() {
    let repo = Path::new(env!("CARGO_MANIFEST_DIR")).join("..").join("..");
    let shaders = repo.join("shaders");
    let sources = shaders.join("replace");
    let out = repo.join("target").join("shader-replace");
    let build_fast = fast_replace_enabled();
    let fast_out = repo.join("target").join("shader-replace-fast");
    let fast_fp_path = repo.join("target").join("shader-replace-fast.fingerprint");
    let build_rs_mtime = modified(&Path::new(env!("CARGO_MANIFEST_DIR")).join("build.rs"));
    println!("cargo:rerun-if-changed={}", shaders.display());
    println!("cargo:rerun-if-changed={}", out.display());
    println!("cargo:rerun-if-env-changed=DXC");
    println!("cargo:rerun-if-env-changed=LARP_DXC_JOBS");
    println!("cargo:rerun-if-env-changed=LARP_BUILD_FAST_REPLACE");
    // The compiler is an input too: a newer dxc can emit different DXIL, and
    // an output kept from the old one would never be rebuilt. The compiler's
    // file is watched (`dxc` finds the one a bare name has on the path, and
    // watches `PATH` then); `DXC` itself is watched above. One that is no
    // file cannot be watched: say so, since its outputs are not rebuilt when
    // it is replaced.
    let compiler = dxc();
    if compiler.is_file() {
        println!("cargo:rerun-if-changed={}", compiler.display());
    } else {
        println!(
            "cargo:warning=dxc ({}) is not a file found by DXC, the Windows Kits or PATH: the compiler is not \
             cache-tracked, so replacing it does not rebuild target/shader-replace; name its file in DXC",
            compiler.display()
        );
    }
    let mut files = source_files(&sources).unwrap_or_else(|e| {
        panic!(
            "{e}; include `shaders/replace` (also in sparse checkouts); refusing incomplete build"
        )
    });
    // `source_files` lists one directory: a subdirectory under it would be
    // skipped without a word, so refuse it instead of building a smaller set.
    for path in &files {
        if path.is_dir() {
            panic!(
                "{}: subdirectories under shaders/replace are not compiled; move its files up",
                path.display()
            );
        }
    }
    files.sort();
    std::fs::create_dir_all(&out).unwrap_or_else(|e| panic!("{}: {e}", out.display()));
    let (fast_compiler, fast_fp_value, force_fast_rebuild) = if build_fast {
        println!("cargo:rerun-if-changed={}", fast_out.display());
        let cached_dxc = repo
            .join("target")
            .join("deps-cache")
            .join("tools")
            .join("dxc-1.10.2611")
            .join("bin")
            .join("x64")
            .join("dxc.exe");
        println!("cargo:rerun-if-changed={}", cached_dxc.display());
        std::fs::create_dir_all(&fast_out).unwrap_or_else(|e| panic!("{}: {e}", fast_out.display()));
        let compiler = fast_dxc(&repo);
        let fp = fast_fingerprint(&compiler);
        let unchanged = std::fs::read_to_string(&fast_fp_path).ok().as_deref() == Some(fp.as_str());
        (Some(compiler), Some(fp), !unchanged)
    } else {
        (None, None, false)
    };
    let mut include = None;
    shader_inputs(&shaders, &mut include);
    // The compiler is an input like an include: an output older than the
    // compiler is rebuilt, so a dxc update does not keep stale DXIL.
    if compiler.is_file() {
        include = include.max(modified(&compiler));
    }
    let mut failed: Vec<String> = Vec::new();
    let mut jobs: Vec<CompileJob<'_>> = Vec::new();
    let mut fast_jobs: Vec<CompileJob<'_>> = Vec::new();
    for path in &files {
        let (Some(name), Some(kind)) =
            (path.file_stem().and_then(|s| s.to_str()), path.extension().and_then(|e| e.to_str()))
        else {
            continue;
        };
        if !matches!(kind, "hlsl" | "views" | "interface") {
            continue;
        }
        let Some(profile) = profile(name) else {
            failed.push(format!("{}: not named <16 hex digits>.<compute|pixel|vertex|mesh>.{kind}", path.display()));
            continue;
        };
        let from = modified(path);
        if kind != "hlsl" {
            // A `.views`/`.interface` is data for the `.hlsl` of the same
            // name (the stem): one without it would be copied for nothing.
            let source = sources.join(format!("{name}.hlsl"));
            if !source.is_file() {
                failed.push(format!(
                    "{}: no source named {}",
                    path.display(),
                    source.display()
                ));
                continue;
            }
            let to = out.join(format!("{name}.{kind}"));
            if modified(&to) < from
                && let Err(e) = std::fs::copy(path, &to)
            {
                failed.push(format!("{}: {e}", to.display()));
            }
            if build_fast {
                let fast_to = fast_out.join(format!("{name}.{kind}"));
                if (force_fast_rebuild || modified(&fast_to) < from)
                    && let Err(e) = std::fs::copy(path, &fast_to)
                {
                    failed.push(format!("{}: {e}", fast_to.display()));
                }
            }
            continue;
        }
        let source = std::fs::read_to_string(path).unwrap_or_else(|e| panic!("{}: {e}", path.display()));
        let uses_layout = source.lines().any(|line| {
            line.trim_start().starts_with("#include") && line.contains("view_heap_layout.hlsli")
        });
        let uses_16bit = source.contains("float16_t") || source.contains("uint16_t") || source.contains("int16_t");
        // Default `target/shader-replace/` keeps Wave 12.1 flags byte-for-byte
        // identical so `blobs.pak` stays Cache: NONE by default.
        let uses_gis = source.contains("larp-dxc: -Gis")
            || (!source.contains("precise") && !source.contains("larp-dxc: no-Gis"));
        let needs_nvidia_od = name == "191ecaed66eea3b1.compute";
        for (dir, heap_size, opt_flag) in variants_for(&out, uses_layout, needs_nvidia_od) {
            std::fs::create_dir_all(&dir).unwrap_or_else(|e| panic!("{}: {e}", dir.display()));
            let to = dir.join(format!("{name}.dxil"));
            if modified(&to).is_some_and(|made| Some(made) >= from && Some(made) >= include) {
                continue;
            }
            jobs.push((path.as_path(), to, profile, heap_size, opt_flag, uses_16bit, uses_gis));
        }
        if build_fast {
            // Opt-in `target/shader-replace-fast/`: apply `-Gis` ONLY to the 5
            // `GIS_STRICT` pixel shaders + 3 un-clamped HEAD mesh shaders,
            // unlocking fast-math on the other 51 shaders while preserving
            // source-level `precise` on the 85 legacy shaders.
            let hash = name.split_once('.').map_or(name, |(h, _)| h);
            let fast_uses_gis = FAST_GIS_STRICT_HASHES.contains(&hash);
            for (dir, heap_size, opt_flag) in variants_for(&fast_out, uses_layout, needs_nvidia_od) {
                std::fs::create_dir_all(&dir).unwrap_or_else(|e| panic!("{}: {e}", dir.display()));
                let to = dir.join(format!("{name}.dxil"));
                if !force_fast_rebuild
                    && modified(&to).is_some_and(|made| {
                        Some(made) >= from && Some(made) >= include && Some(made) >= build_rs_mtime
                    })
                {
                    continue;
                }
                fast_jobs.push((path.as_path(), to, profile, heap_size, opt_flag, uses_16bit, fast_uses_gis));
            }
        }
    }
    if !jobs.is_empty() {
        run_compile_jobs(&compiler, &mut jobs, &mut failed);
    }
    if let Some(compiler) = fast_compiler.as_deref() {
        let ran_fast = !fast_jobs.is_empty();
        run_compile_jobs(compiler, &mut fast_jobs, &mut failed);
        if failed.is_empty()
            && (force_fast_rebuild || ran_fast)
            && let Some(fp) = fast_fp_value.as_deref()
            && let Err(e) = std::fs::write(&fast_fp_path, fp)
        {
            failed.push(format!("{}: {e}", fast_fp_path.display()));
        }
    }
    assert!(failed.is_empty(), "replacement shaders:\n{}", failed.join("\n"));
}
