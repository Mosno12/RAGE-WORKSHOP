<div align="center">

# RAGE Workshop — GTA 6 PC Port & Launcher

**🇬🇧 English** &nbsp;|&nbsp; **🇷🇺 [Русская версия (README.ru.md)](README.ru.md)**

*An optimized GTA VI PC compatibility port (`rage-workshop-port.exe`) paired with a locked-down native Windows desktop launcher (`rage-workshop-launcher.exe`) built with Tauri v2, Rust, React 19, and Tailwind CSS v4.*

</div>

---

## Why RAGE Workshop Is Better Than Stock `larpcity/larp`

**RAGE Workshop** builds on the open-source `larp` foundation (synced up to `v1.2.6-rc.2` / `main`) and adds **80+ targeted engine, memory, CPU, GPU, shader, and UX upgrades** across `larp-gpu`, `larp-hle`, `larp-shader`, replacement shaders, and a dedicated native Windows launcher.

### Side-by-Side Comparison

| Capability | Stock `larpcity/larp` | **RAGE Workshop** |
| :--- | :--- | :--- |
| **8 GB VRAM Stability (Driving / Police)** | Prone to VRAM overcommit death-spirals (~7 FPS / 160 ms stalls) on 8 GB GPUs | **Zero-thrash VRAM engine** (`cardmem`, `heaps`, `texheap`, `ownedslab`, `pager`, `residency`) + VRAM-adaptive `--stream-budget` |
| **CPU / GPU Submission Overhead** | Standard single-path descriptor & list submission | **Lock-free view/table fast-paths**, draw fast-path, state dedup, empty/untouched list skipping, tiled shadow cache, 4 MB inline upload path |
| **Hybrid CPU Scheduling (P-cores + E-cores)** | Basic thread scheduling | **Hybrid-aware pinning**: simulation & GPU submit (`highest`) on P-cores; driver, low-prio & Compute PSO warm-up on E-cores |
| **Shader & Visual Artifacts** | Black-square NaN/sky/volumetric glitches on specific shaders | **58 audited HLSL/DXIL shader replacements** + `larp-shader` compiler fixes eliminating black squares |
| **First-Launch Shader Compilation** | Manual multi-step console launch + manual `larp pack-cache` | **Automatic First-Launch detection** + background blob-only Compute PSO trickle + **automatic `pack-cache` on exit** (safe-guarded against empty packs) |
| **NVIDIA 2048 MiB Shader Heap Fix** | Manual Administrator terminal command | **1-click UAC setup** (`nv-profile --mb 2048`) directly inside the launcher |
| **User Interface** | `.bat` scripts + manual `game-dir.txt` & `.ini` editing | **Native frameless desktop app** (no browser menus/selection), 3 themes, RU/EN i18n, hover tooltips on every option |
| **Port Switching (`RAGE Workshop` ↔ `larp`)** | Manual folder juggling & cache conflicts | **Strictly 2 official ports** with **100% isolated `data\` & `cache\`**, auto `game-dir.txt`, `-FULL` / `-UPDATE` GitHub installs & 1-click complete uninstall |
| **Mods (VISE & `.asi`/`.dll`)** | Manual zip extraction & `xinput1_4.dll` backups | **1-click VISE (`letilav0/VISE`) install/update/uninstall** + `.asi`/`.dll` manager with `.disabled` toggle & SHA-256 inspector |
| **Saves & 100% Save** | Manual folder copying | **1-click 100% Story Save installer** + full `.zip` backup/restore with mandatory pre-overwrite safety backup |
| **Updates** | Manual GitHub download & extraction | **Mandatory SHA-256 verified updates**, fast `-UPDATE.zip` patches, and `rage-workshop-launcher.exe` self-update (offline play allowed) |

---

### Deep Dive: Engine Improvements in `rage-workshop-port.exe`

1. **Zero-Thrash 8 GB VRAM & Texture Streaming (`cardmem.rs`, `heaps.rs`, `texheap.rs`, `ownedslab.rs`, `pager.rs`, `residency.rs`, `mips.rs`)**
   - Hardened physical VRAM residency budgets, mip clamping, and kept-RAM texture pooling (`LARP_KEPT_MAX_MB=512`) so fast high-speed driving and police chases no longer push 8 GB GPUs into PCIe paging death-spirals (`7 FPS / 160 ms`).
   - Automatic GPU VRAM detection in the launcher picks safe `--stream-budget` ceilings per hardware tier (e.g. `3648 MB` native / `3520 MB` with Frame Gen on 8 GB cards; unrestricted on 12 GB+ GPUs).
2. **CPU & DX12 Command Submission Fast-Paths (`host.rs`, `list.rs`, `shadow.rs`, `barriers.rs`, `sparse.rs`)**
   - Enabled by default through the launcher:
     - `LARP_OPT_FAST_TABLE_BUILD=1`, `LARP_OPT_FAST_MAKE_FROM=1`, `LARP_OPT_LOCKFREE_VIEWS=1`, `LARP_OPT_SPARSE_FAST_PENDING=1`
     - `LARP_OPT_DRAW_FASTPATH=1`, `LARP_OPT_STATE_DEDUP=1`, `LARP_OPT_SKIP_EMPTY_LISTS=1`, `LARP_OPT_SKIP_UNTOUCHED_LISTS=1`
     - `LARP_OPT_SHADOW_CACHE=1` (tiled shadow caching) and `LARP_INLINE_COPY_MAX_KB=4096`
     - `LARP_CORES=fast`, `LARP_BG_ECORES=1`, `LARP_PIN_DRIVER_ECORES=1`, `LARP_LOWPRIO_ECORES=1`, `LARP_FRAME_PRIORITY=highest`, `LARP_SUBRENDER_WORKERS=5`
3. **Background Compute PSO Warm-Up & Shader Fixes (`pipeline/created.rs`, `pipeline/make.rs`, `larp-shader`, `shaders/replace`)**
   - `LARP_TRICKLE_COMPUTE=1` warms Compute PSOs in the background on E-cores without stalling 3D rendering frames.
   - 58 audited HLSL/DXIL shader replacements and `larp-shader` bitcode/LDS fixes eliminate black-square sky and volumetric corruption while preserving 100% stock console visuals in `Native1080Stock`.
4. **Curated Ready-to-Play Presets**
   - **Native 1080p (Stock)** — 100% original console visuals, zero cuts, zero-thrash VRAM
   - **DLSS Quality (No FG)** — crisp upscaling + Reflex (`+35–55%` base FPS headroom)
   - **FSR 3.1 Turbo (Universal)** — smooth gameplay on NVIDIA, AMD, and Intel GPUs with Foveated VRS
   - **Native 1080p Turbo** — sharp native TAA + Foveated VRS + Turbo scene pass profile
   - **DLSS Quality + MFG 3×** / **DLSS Perf + MFG 4× Max** — Streamline Multi-Frame Generation + Reflex Boost for RTX 40/50
   - **Xbox Series S / Xbox Series X** instant switcher in the top launch bar

---

## First-Launch Experience (Automatic Shader Compilation)

When a new user launches GTA 6 for the first time with an empty cache:

1. Open **`rage-workshop-launcher.exe`** and complete the 3-step Setup Wizard (pick your GTA 6 folder, download **RAGE Workshop (`-FULL.zip`)** in 1 click if not installed, and optionally choose a custom storage drive for saves & caches).
2. *(NVIDIA GPUs)* Click **Configure 2048 MiB (Admin / UAC)** once in **Configs → Tools & Logs** to eliminate driver shader-heap `Device Lost` crashes.
3. Click **Launch GTA 6**. The launcher detects that `shaders.pak` is not packed yet, enables **First-Launch Shader Compilation**, compiles all shaders/pipelines on the first run, and **automatically executes `pack-cache` when you exit the game** (packing loose files into fast `shaders.pak` and `blobs.pak` — safely skipping packing if the game closed before compiling).
4. Every subsequent launch starts in seconds with zero manual terminal commands.

---

## Release Artifact Standard (`Mosno12/RAGE-WORKSHOP`)

Every official GitHub Release `vX.Y.Z` ships with verified checksums:

- `rage-workshop-launcher.exe` — standalone launcher & automatic self-update target
- `rage-workshop-port-vX.Y.Z-windows-FULL.zip` — complete first-install port bundle (`bin/rage-workshop-port.exe`, `D3D12`, `dlss`, `fsr`, `shader-replace`, `controls.ini`)
- `rage-workshop-port-vX.Y.Z-windows-UPDATE.zip` — lightweight patch (`bin/rage-workshop-port.exe`, `shader-replace`) preserving user configs
- `SHA256SUMS.txt` — SHA-256 digests verified automatically by the launcher

Package locally:

```powershell
.\scripts\package-release.ps1 -Version v1.1.0
```

You can also trigger `.github/workflows/release.yml` manually (`workflow_dispatch`) to build `rage-workshop-launcher.exe` in GitHub Actions.

## Build From Source (Launcher & Port)

This repository contains both the **RAGE Workshop Launcher** (repository root) and the full **RAGE Workshop Port** Rust/HLSL source code in [`port/`](port/).

- **Requirements**: Windows 10/11 (x64) with Edge WebView2 Runtime, Node.js 20+, Rust stable MSVC toolchain.

```bash
# Build launcher
npm install
npm run build
cargo test --manifest-path src-tauri/Cargo.toml
npx tauri build --no-bundle

# Build RAGE Workshop port runtime (rage-workshop-port.exe)
cargo build --release --manifest-path port/Cargo.toml --bin rage-workshop-port
```

## Legal & License

- **RAGE Workshop** does not distribute copyrighted game files or assets. You must own a legal copy of the game.
- Released under the **MIT License** — see [LICENSE](LICENSE).
