<div align="center">

# RAGE Workshop — GTA 6 PC Port & Launcher (`v1.2.0`)

**🇬🇧 English** &nbsp;|&nbsp; **🇷🇺 [Русская версия (README.ru.md)](README.ru.md)**

*High-performance GTA VI PC compatibility port (`rage-workshop-port.exe`, portable `x86-64-v3` & Raptor Lake `native`, Agility SDK `1.621.0`) paired with a native Windows desktop launcher (`rage-workshop-launcher.exe`) built with Tauri v2, Rust, React 19, and Tailwind CSS v4.*

</div>

---

## Why RAGE Workshop Is Better Than Stock `larpcity/larp`

**RAGE Workshop v1.2.0** tracks upstream `larpcity/larp` through **`v1.3.1-rc.2` / `main`** (scoped shader cache keys, `v1.3.0` + `v1.3.1-rc.2` fixes, `#3758` CFG simplification, `#2811` RTX 20–50 black/flicker fix, `#432` 32-lane tiled shadows, `#4477` `WaitOnAddress` fence wait, `#4178` span cache) and layers **dedicated 8 GB VRAM, hybrid P/E-core CPU, DirectStorage, IDA-backed, and launcher UX optimizations** on top.

### Side-by-Side Comparison

| Capability | Stock `larpcity/larp` | **RAGE Workshop v1.2.0** |
| :--- | :--- | :--- |
| **8 GB VRAM Endurance & Stability** | Risk of minute-20+ WDDM eviction cliff (`~4–7 FPS`) or streaming thrash on 8 GB GPUs | **Zero-thrash 8 GB VRAM engine**: `AliasPool` `HIGH` residency (`Priority::Critical`), `texheap` `8/8/4 MiB`, `heaps` `16/32 MiB`, adaptive `pager`, `LARP_KEPT_MAX_MB=512`, `AUTO` `--stream-budget` |
| **CPU, Sync & Draw Overhead** | Base descriptor & fence handling | **`WaitOnAddress` fence wait (`+0x4FB0AD0`)**, clamped title `TIME_CRITICAL (15)` P-core preemption, high-res `precise_sleep` timer, zero-mutex `hudless`, `#4178` `heap_buffers` span cache, lock-free table/view fast-paths, 4 MB inline copy |
| **Shader Optimization & Quality** | Baseline shader pass | **Upstream `#3758` CFG simplification + `#3883` + `#4584` + `#3586` + `#432` + `#2811` (`USER_ZERO`)**, **144 audited HLSL/DXIL shader replacements** (+ optional `shader-replace-fast`), and Agility-scoped blob folders (`sdk621`) |
| **Shader Compilation & Clean Install** | Manual console prewarm + manual `pack-cache` | **1-click "Compile All Shaders"** preset & header button (`LARP_PRELOAD=1` + `LARP_PREWARM_COLD=all` + `LARP_SHADER_CACHE_SYNC=1`) with **cold-start `HOLD_EMPTY` guard, live progress bar, Cancel, and auto `pack-cache`** |
| **Ready-to-Play Presets & Configs** | Manual CLI env vars / editing `.ini` & `.xml` | **17+1 Categorized Presets** (Stock, Custom F10, Balanced/Max FPS, DLSS/MFG 2×–6× via **NGX**, FSR 3.1/MVFG, 1440p Series X, 6–8 GB Low VRAM) + optional `settings.xml` profiles (`Stock`–`Ultra` + `.orig.bak`) |
| **Zero-Overhead Dev Log Toggle** | Always logs to disk/stderr | **Master `Dev Log` switch (default OFF)**: zero disk logs, zero `HOSTMEM_LOG`, zero telemetry overhead during normal play; flip ON anytime for full forensics + `Hi-Res Sleep` A/B toggle |
| **Russian Voiceover Mod (`MGV Dub`)** | Manual `.bat` scripts & folder juggling | **Built-in Auto-Installer (`russiamod.zip` or local `.zip`/folder)**, **1-click Game File Backup**, live MB/s progress bars, and **Backup-Gated Safe Uninstall** |
| **Mods, Saves, Ports & Updates** | Manual file management | **1-click VISE installer**, `.asi`/`.dll` manager (`ViceHook`-aware), **100% Save + `.zip` backups**, dual isolated ports (`RAGE Workshop` ↔ `larpcity/larp`), and SHA-256 verified GitHub self-updates |

---

## Key Features in Detail

### 1. Russian Voiceover Mod Auto-Installer (`Mods → GTA 6 Russian Voiceover`)
- **Automated Download & Resume**: Downloads `russiamod.zip` (`https://files.slasher1337.ru/russiamod.zip`) with HTTP `Range` resume support, live MB/s progress bar, and Cancel — or installs directly from a local `.zip` (`russia mod.zip`) / extracted `DUB_PACK_for_friends` folder.
- **Game File Backup (`Backup Game Files`)**: Streams existing target archives (`data.rpf`, `story000_restofworld.rpf`, `shared_minigame000.rpf`, `story000.rpf`, `audio.rpf`) to a user-selectable backup folder with SHA-256 verification and free disk space checks.
- **Smart Stage-Safe Patching**: Uses the bundled `patcher.exe` + `_stage` workflow (automatically skipping stages whose `.rpf` is absent from your game build) and handles cross-drive swaps cleanly even when the game drive has limited free space.
- **Strict Backup-Gated Uninstall**: Removing the Russian dub and restoring original `.rpf` files is **strictly unlocked only when a verified backup manifest and intact backup files exist on disk**, preventing accidental game corruption.

### 2. Curated 17+1 Preset Catalog & `settings.xml` Profiles
- **Stock & Custom**: `Native 1080p (Stock)`, `Native 1080p Turbo` (`fast-sr`, Foveated VRS, `title_tune=turbo`), **`Custom F10 / INI`** (unlocks F10 in-game menu & `settings.ini`).
- **Balanced & FPS**: `Balanced FPS` (FSR Quality), `Ultra FPS` (FSR Perf, 2×2 VRS, Turbo, no DSP reverb).
- **NVIDIA DLSS & MFG (NGX default)**: `DLSS Quality (No FG)`, `DLSS Balanced + FG 2x`, `DLSS Quality + MFG 3x`, `DLSS Perf + MFG 4x Max`, `Blackwell MFG 6x (240Hz+)` (defaults to native **`ngx`** backend to avoid Streamline's ~650 MB VRAM overhead on 8 GB GPUs; `MFG Unlocker` toggle switches Ada RTX 40 to Streamline when enabled).
- **AMD / Intel / Universal**: `FSR 3.1 Turbo`, `FSR 3.1 + FG 2x`, `Universal MVFG 3x` (+ auto-detected `DittoSR + FG 2x`).
- **Visual 1440p (Series X) & Low VRAM**: `Visual 1440p (DLSS Q)`, `Series X Ultra 1440p + FG` (`1.5x` LOD), `Low-VRAM / Potato 6–8 GB` (`1664×936`, `2560 MB` safe budget).
- **Opt-In `settings.xml` Profiles**: Apply `Stock / Low / Medium / High / Ultra` `<advancedGraphics>` profiles on demand while preserving an immutable `settings.xml.orig.bak`.

### 3. One-Click "Compile All Shaders" & Clean First Launch
1. Open **`rage-workshop-launcher.exe`**, complete the 3-step Setup Wizard (locate GTA 6, install **RAGE Workshop (`-FULL.zip`)**, pick optional storage drive).
2. *(NVIDIA GPUs)* Click **Configure 1024/2048 MiB (Admin / UAC)** once in **Configs → Tools & Logs**.
3. Click **Compile Shaders** in the top bar (or select the `Compile All Shaders` preset). Batch 1 (`~60,000` startup PSOs) compiles unattended with a live progress bar (`%`, PSO/s, ETA) and auto-packs via `pack-cache`; Batch 2 (`~23,500` world PSOs) records on your first open-world entry and auto-packs when you exit (except when `Dev Log` isn't needed — packing always stays enabled!).

---

## Release Artifact Standard (`Mosno12/RAGE-WORKSHOP`)

Every official GitHub Release `vX.Y.Z` ships with verified checksums:

- `rage-workshop-launcher.exe` — standalone desktop launcher & auto-update target
- `rage-workshop-port-vX.Y.Z-windows-FULL.zip` — complete portable **`x86-64-v3`** port (`bin/rage-workshop-port.exe`, Agility SDK `1.621.0`, `dlss`, `fsr`, `shader-replace`, `shader-replace-fast`, `controls.ini`)
- `rage-workshop-port-vX.Y.Z-windows-UPDATE.zip` — lightweight patch (`bin/rage-workshop-port.exe`, `D3D12`, `shader-replace`, `shader-replace-fast`) preserving user configs
- `SHA256SUMS.txt` — SHA-256 checksums verified automatically by the launcher

Package locally (build portable `x86-64-v3` binary first via `D:\work\larp\scripts\build-release-rtx5060.ps1 -PortableOnly`):

```powershell
.\scripts\package-release.ps1 -Version v1.2.0
```

## Build From Source

- **Requirements**: Windows 10/11 (x64) with Edge WebView2 Runtime, Node.js 20+, Rust stable MSVC toolchain (`--locked`).

```powershell
# Build launcher
npm install
npm run build
cargo test --manifest-path src-tauri/Cargo.toml
npx tauri build --no-bundle

# Build RAGE Workshop port runtime (native or portable x86-64-v3 via build script)
D:\work\larp\scripts\build-release-rtx5060.ps1 -PortableOnly -LarpBuild "v1.3.1-rc2-rage-workshop-v1.2.0"
```

## Legal & License

- **RAGE Workshop** does not distribute copyrighted game files or third-party voiceover assets; you must own a legal copy of the game.
- Released under the **MIT License** — see [LICENSE](LICENSE).
