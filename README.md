<div align="center">

# RAGE Workshop (`v1.3.1`)

**🇬🇧 English** &nbsp;|&nbsp; **🇷🇺 [Русский (README.ru.md)](README.ru.md)**

*Optimized GTA VI PC port (`rage-workshop-port.exe`, DX12 Agility SDK `1.621.0`) + native desktop launcher (`rage-workshop-launcher.exe`) built with Tauri v2, Rust, and React 19.*

![RAGE Workshop Launcher](assets/launcher-preview.jpg)

</div>

---

## Key Features

- **OptiScaler + Streamline + DLSS + Intel XeFG**: 1-click installer & GitHub updater for `dxgi.dll` + `libxess_fg.dll` and Streamline/DLSS/DLSS-G archives (`bin\streamline\`). Automatically stays parked as `.disabled` on Stock/standard DLSS/FSR presets and activates **only** for OptiScaler presets (`Insert` overlay).
- **Russian Voiceover Auto-Installer (`MGV Dub`)**: Full `.rpf` backup (`data.rpf`, `audio.rpf`, nested `pack\*\*.rpf`), Server 1 / Server 2 download picker with resume support, local `.zip`/folder install, and backup-gated safe uninstall.
- **24+1 Presets & Boosts**: `OptiScaler + XeFG 2x/3x`, `Boosts` (CPU/Latency, Stutter-Free Streamline 2x, DLAA Clarity, Max FPS 936p), `DLSS/MFG 2x–6x`, `FSR 3.1/MVFG`, `1440p Series X`, `Low VRAM 6–8 GB`, `Custom F10`.
- **2 Shader Compile Modes**: **`Precompile all`** *(Recommended — smooth, zero PSO stutters)* or **`On-the-fly`** *(instant launch)*, plus 1-click **Compile All Shaders**.
- **Background `.pak` / `.bak` Finalizer**: Closing the launcher hides it until the game exits, automatically runs `pack-cache` (`shaders.pak` / `blobs.pak`), creates incremental save/config `.bak` backups, saves `workshop-state.json`, then exits cleanly.
- **Mods, Saves, Configs & Updates**: 1-click **VISE** trainer, `.asi`/`.dll` manager, built-in **100%** & **Prologue** story saves + `.zip` auto-backups, `settings.xml` / `settings.ini` editors, zero-overhead **Dev Log** toggle, and SHA-256 self-updates.

---

## Quick Start

1. Download **`rage-workshop-launcher.exe`** from [Releases](https://github.com/Mosno12/RAGE-WORKSHOP/releases).
2. Run the 3-step Setup Wizard (pick GTA 6 folder → install **RAGE Workshop (`-FULL.zip`)** → optional storage path).
3. *(NVIDIA)* Click **Configure Driver Profile (Admin / UAC)** once under **Configs → Tools & Logs**.
4. Run **Compile Shaders** once, pick a preset, and click **Launch GTA 6**.

---

## Patch Notes (`v1.3.1`)

**Fixed**
- **Fixed `os error 32` (`file in use`) during updates**: detects running port/game processes before extraction, offers a 1-click **"Stop GTA 6 & Update"** action, safely renames/retries locked binaries, and cleanly stops port processes on full uninstall.
- **Fixed Forced Update modal hanging at `100%` (`v1.3.0 -> v1.3.0`)**: closes immediately once installation finishes, prevents stale version loops and out-of-order GitHub check races, adds an offline skip fallback on errors, and runs ZIP extraction off the async runtime (`spawn_blocking`).
- **Faster GitHub update checks & error handling**: added tight connect/read timeouts, concurrent HTML asset fallback, skipped redundant rate-limited `/commits` fetches, and ensured every failed task emits `done: true` so progress bars never stay frozen.

---

<details>
<summary>Previous Release: v1.3.0</summary>

### Patch Notes (`v1.3.0`)

**Added**
- **OptiScaler + Streamline + DLSS + Intel XeFG manager** in **Mods** (GitHub install, `.7z`/`.zip` picker, Downloads auto-detection, conditional GitHub update check, uninstall, `Insert` hotkey).
- **Prologue Completed** save (`GTA6_saves_prologue.zip`) in **Saves** + nested `saves/` zip path support.
- **Presets & Boosts**: `OptiStreamlineXeFG2x`, `OptiStreamlineXeFG3x`, `OptiUltraClarity1440p`, `CpuLatencyBoost`, `GpuStutterFreeBoost`, `MaxClarity1080p`, `EsportsMaxFPSBoost`.
- **2-mode Shader Compilation toggle** in **Configs** (`precompile_all` / `on_the_fly`).
- **Server 1 / Server 2 modal** for Russian dub downloads.
- **Persistent state (`workshop-state.json`)** + header status badges & expanded Integrity modal.
- **Background `.pak` / `.bak` exit finalizer** (finishes `pack-cache` & backups after game exit even if launcher window was closed).

**Changed**
- Presets drawer in **Configs** is now collapsible by default (modes stay visible).
- Compacted **OptiScaler**, **VISE**, and **Russian Dub** cards in **Mods**; removed raw download links from UI text.
- Replaced scary multi-hour cold shader compile ETA with `"Compiling heavy shaders — speed will pick up shortly..."`.

**Fixed**
- Eliminated UI freezes/lags: moved heavy disk/port/mod/cache/save IPC commands off the UI thread (`spawn_blocking`), switched DLL version scanning to PE `.rsrc`-only reads, skipped SHA-256 on >16 MB DLLs during listing, debounced refreshes.
- **OptiScaler isolation**: parks `dxgi.dll` → `.disabled` whenever a non-OptiScaler preset is launched.
- **Russian Dub nested `.rpf` discovery**: finds files inside `pack\<stem>\*.rpf` (`story000.rpf`, `story000_restofworld.rpf`, `shared_minigame000.rpf`).
- Fixed `plugin:opener|open_path` ACL errors via native `open_folder_cmd`.
- Fixed launcher self-update restart race and `.exe.old` swap retry on Windows.

</details>

---

## Build From Source

```powershell
npm install
npm run build
cargo test --manifest-path src-tauri/Cargo.toml
npx tauri build --no-bundle
```

MIT License — [LICENSE](LICENSE). Does not include copyrighted game files.
