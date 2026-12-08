# RAGE Workshop — GTA 6 PC Launcher

**RAGE Workshop** is a native, locked-down Windows desktop launcher for GTA VI PC compatibility ports, built with **Tauri v2 (Rust)**, **React 19**, **TypeScript**, and **Tailwind CSS v4**.

Repository: <https://github.com/Mosno12/RAGE-WORKSHOP>

---

## Features / Возможности

- **Native Frameless Desktop App / Нативное окно лаунчера**
  - Custom draggable titlebar with Minimize / Maximize / Close controls; Edge WebView2 context menu, browser hotkeys (`F5`, `Ctrl+R`, `Ctrl+P`, `F12`, zoom), drag-navigation, and UI text selection are completely locked down.
  - Three themes (`Vice Light`, `Oceanic Teal`, `Night Studio` dark mode), instant **RU / EN** switch, and hover tooltips explaining every parameter.
- **Strictly 2 Official Ports with Isolated Storage / 2 официальных порта с раздельным хранилищем**
  - **RAGE Workshop** (`Mosno12/RAGE-WORKSHOP`, `rage-workshop-port.exe`, DX12) and **LarpCity (`larpcity/larp`)**.
  - Each port keeps completely isolated `data\` (saves, `settings.xml`, `settings.ini`), `cache\` (shaders & pipelines), `logs\`, and `mods\`.
  - **Smart `-FULL` / `-UPDATE` Lifecycle**: first install automatically downloads `*-windows-FULL.zip` (with DLLs/DLSS/FSR/shaders) and auto-configures `game-dir.txt`; subsequent updates overlay lightweight `*-windows-UPDATE.zip` preserving user configs.
  - **1-Click Complete Uninstall**: wipe a managed port (`ports\larp\` or `ports\rage-workshop\`) cleanly in one confirmation.
  - **Mandatory Updates & Launcher Self-Update**: enforces GitHub release updates with SHA-256 verification and automatic `rage-workshop-launcher.exe` self-replacement (offline launch allowed when GitHub is unreachable).
- **Mods & 1-Click VISE Installer / Моды и установка VISE**
  - Featured **VISE (VI Script Extender — `letilav0/VISE`)** 1-click install, update, and clean uninstall beside the active port binary (preserving `vise.ini`, backing up `xinput1_4.dll`).
  - `.asi` / `.dll` mod manager with `.disabled` toggle, SHA-256 inspector, and `.zip` installation.
- **Configs, Presets & Maintenance / Конфиги, пресеты и утилиты**
  - Xbox Series S / Series X switcher, 7 launch presets, VRAM-adaptive `--stream-budget`, DLSS/FSR/XeSS, Frame Generation, Reflex, VRS, `mnk`/`pad`.
  - Real `settings.xml` visual editor (with `.bak` backup & restore), comment-preserving `settings.ini` (F10) editor, `pack-cache`, NVIDIA 2048 MiB (`nv-profile --mb 2048` UAC), `zip-logs`, and live log viewer.
- **Saves & 1-Click 100% Save / Сохранения и 100% сейв**
  - 1-click **100% Story Save** installer (`assets/GTA6_saves_100.zip`) with automatic pre-install safety backup, plus full `.zip` backup/restore/import.

---

## Release Artifact Standard (`Mosno12/RAGE-WORKSHOP`)

Every GitHub Release `vX.Y.Z` follows the unified **FULL / UPDATE** convention:

1. `rage-workshop-launcher.exe` — standalone launcher & self-update target
2. `rage-workshop-port-vX.Y.Z-windows-FULL.zip` — complete first-install port bundle (`bin/rage-workshop-port.exe`, `D3D12`, `dlss`, `fsr`, `shader-replace`, `controls.ini`)
3. `rage-workshop-port-vX.Y.Z-windows-UPDATE.zip` — lightweight patch (`bin/rage-workshop-port.exe`, `shader-replace`)
4. `SHA256SUMS.txt` — SHA-256 checksums verified automatically by the launcher

Package a full release locally:

```powershell
.\scripts\package-release.ps1 -Version v1.0.0 -PortRoot D:\work\larp
```

Pushing a Git tag `v*` automatically builds and publishes `rage-workshop-launcher.exe` via `.github/workflows/release.yml`.

## Build from Source / Сборка из исходников

```bash
npm install
npm run build
cargo test --manifest-path src-tauri/Cargo.toml
npx tauri build --no-bundle
```

## License

MIT — see [LICENSE](LICENSE).
