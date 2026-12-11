<div align="center">

# RAGE Workshop (`v1.5.0`)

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

## Patch Notes (`v1.5.0`)

**Fixed — Corrupted faces/textures (descriptor list fast path)**
- **Removed the `stand` fast-return in the draw path**: a just-built optimization skipped re-reading descriptor records and the owed-work pass whenever stage counts hadn't moved, so tables rewritten in place by a new fill kept showing the previous fill's descriptors (black faces, smeared geometry). The walk again re-reads records, carries unchanged entries, and re-resolves changed ones.
- **Texture stability verified in-game**: faces, skin and clothing now render correctly with shader replacements and all upscalers.

---

<details>
<summary>Previous Release: v1.4.1</summary>

## Patch Notes (`v1.4.1`)

**Fixed — Fast Cache Packing (`.pak` / `.idx`)**
- **Incremental `O(delta)` `blobs.pak` append**: new post-session PSO blobs are appended to `blobs.pak` with a 4 MiB write buffer and only `blobs.idx` is atomically replaced instead of rewriting >1 GB from scratch every exit.
- **Parallel read/validate & cleanup**: `pack-cache` validates new loose shader/pipeline entries across 4–12 threads, skips rewriting on `0` new entries (instant no-op), and cleans up already-packed loose files after atomic commit (`LARP_KEEP_LOOSE_CACHE=1` to keep).
- **Single-pass launcher cache scan**: removed duplicate `WalkDir` traversal over 60k+ pipeline files in `get_cache_status_at` and skipped `pack-cache` when `loose == 0`.
---

<details>
<summary>Previous Release: v1.4.0</summary>

### Patch Notes (`v1.4.0`)

**Added**
- **PR `#2` integrated** (`rdj415`): 2,818 verified Series X starter pipelines, batched in-play `drawn-pipelines.txt` persistence, 2 GiB live commit headroom for compute trickle, and worker pause during synchronous PSO compiles.
- **Upstream `git.larpcity.xyz/larpcity/larp` (`v1.3.1-rc.4` + post-`rc.4`) synced**: `#4581` in-place `MWAITX` patching for Intel CPUs, `#4426` NVIDIA sun shadow 1-texel mip fix, `#2335` RT counts in DEFAULT VRAM, `#2577` 4x FG frame deadline fix, `#3169` small copy heap packing (`<10 GB`), `#3899` path-invariant warm manifest, plus native **Gitea API** support in the launcher.
- **Top-bar Port Version Switcher**: switch/install any release directly from the title/header bar without forced-update loops (`pinnedVersion` support).
- **Unified Visual Graphics Editor**: 6 one-click profiles (`Potato` / `Low` / `Medium` / `High` / `Ultra` / `Stock`) + 5 visual categories controlling both `settings.xml` and 60+ live `settings.ini [untested]` parameters.
- **`OptiStreamlineMFG3x` preset**: real **3× Multi-Frame Generation** via OptiScaler upscaling/overlay + native NVIDIA Streamline DLSS-G 3× (`HookOriginalNvngxOnly=true`).

**Changed / Optimized**
- **8 GB VRAM anti-cliff**: automatic dynamic mip-band pressure hysteresis (`LARP_AUTO_MIP_DROP=1`), D3D12MA pool residency priorities + empty-block trimming + 4 MiB compact overflow pool, `Pool::Copies` isolated & capped (`512 MiB` on `<10 GB`), dynamic PSO LRU tightening under critical VRAM, and 8 GB `--stream-budget` raised to `3840 MB`.
- **CPU & DX12 throughput**: fixed async compute `sends_at` post-graphics fence stall, pre-created `Hosted::texture` off `larp-submit`, merged prelude uploads into one command list, recording-thread `Step::Refresh` dedup, deferred idle `sparse` unmaps, resolution-gated `OVER` indirect clamp, fixed `xmem` E-core trap, added Win11 Soft Affinity (`SetThreadSelectedCpuSets`) + P-core ideal-processor spreading, removed `bcpack` 8 MiB zero-fill, single-lock `dstorage`, and no-device audio/DSP fast-skip.

**Fixed**
- **VISE Trainer**: added runtime `vise_core.dll` TLS Slot 0 -> title TLS slot patcher (+ `LdrRegisterDllNotification` watcher) so trainer actions (godmode, spawn, teleport, weapons) work inside `rage-workshop-port.exe`; removed static `xinput1_4.dll` import so `pack-cache` never wipes `vise.log`; added full VISE integrity check, 1-click Repair, safe uninstall, and restored `enable_luau_watch=true`.
- **OptiScaler Hotkey**: default switched to **`Home (0x24)`** (no collision with VISE `F4/Insert` or `FGShortcutKey=End`), interactive Key Capture, `ManualInputPolling=true`, and dedicated shortcut patching without overwriting `[FrameGen]`/`[XeFG]`.
- **Launcher Updater & Presets**: fixed `.cmd` self-update `errorlevel` + byte-size verification (`chcp 65001`), fixed SemVer `-rc.*` comparison, broke `App.tsx` `useEffect` reload cycle, fixed sticky `mfgUnlocker`, `MaxClarity1080p`/`EsportsMaxFPSBoost`/`CustomF10`, and `texLodScale_SLOD1..4` slider clamping.

</details>

---

<details>
<summary>Previous Release: v1.3.1</summary>

### Patch Notes (`v1.3.1`)

**Fixed**
- **Fixed `os error 32` (`file in use`) during updates**: detects running port/game processes before extraction, offers a 1-click **"Stop GTA 6 & Update"** action, safely renames/retries locked binaries, and cleanly stops port processes on full uninstall.
- **Fixed Forced Update modal hanging at `100%` (`v1.3.0 -> v1.3.0`)**: closes immediately once installation finishes, prevents stale version loops and out-of-order GitHub check races, adds an offline skip fallback on errors, and runs ZIP extraction off the async runtime (`spawn_blocking`).
- **Faster GitHub update checks & error handling**: added tight connect/read timeouts, concurrent HTML asset fallback, skipped redundant rate-limited `/commits` fetches, and ensured every failed task emits `done: true` so progress bars never stay frozen.

</details>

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
