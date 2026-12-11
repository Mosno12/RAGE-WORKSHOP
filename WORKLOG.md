# WORKLOG

Updated: 2026-12-11 03:29

## Goal
Xbox -> Windows PC port of GTA VI (RAGE engine), maximum performance and stability.
Main port workspace: `D:\work\rage-workshop\port` (Rust workspace: larp-core, larp-gpu, larp-hle, larp-shader, larp-loader, larp-pe, larp-pipeline, larp-formats, larp-game, larp-tracy).
Launcher (secondary): `D:\work\rage-workshop` (Tauri + React).
IDA database for research: `F:\gta6\game_scarlett_master.exe.i64`.

## Current state
- Port binary built: `port/target/release/rage-workshop-port.exe`.
- Working tree has 19 uncommitted modified files (port crates + launcher src/src-tauri).
- Known reviewed edits in working tree:
  - `larp-gpu/src/mips.rs`, `larp-gpu/src/texevents.rs` - removed background texture pre-creation (`Hosted::texture(Maker::Thread)`) so placed-texture creation is not racing the submit thread.
  - `larp-hle/src/modules/dstorage.rs` - release source staging budget before synchronous mip landing; `release_staging` no longer test-only.
  - `larp-hle/src/modules/gameinput.rs` - under `LARP_NO_MODS`, load xinput from System32 (`LoadLibraryExW` + `LOAD_LIBRARY_SEARCH_SYSTEM32`) instead of app-local VISE proxy.

## Measurements (real, from `measure/measure_run.log`)
- Late window of a saturated scene: card ~100% busy; submitting thread waits on the card 14-20 ms; compute queue waits 55-62 ms behind graphics; Present -> frame landing 78-83 ms with 12-13 presents in flight.
- Lighter scenes: CPU submission path is the bottleneck instead.

## Open work
- 5 subagent analyses running (deleg_df6dacbc): draw.rs command-list hot path, descriptor view fast path, graphics/compute queue scheduling, draw submission CPU cost, VRAM/descriptor pressure.
- Release build in progress; A/B measurement on the bench after it lands.

## Environment notes
- `hermes` config.yaml had a YAML error (misindented `verify_guidance` / `max_verify_nudges` outside `agent:`); fixed, `hermes config check` passes.
- On this host prefer `execute_code` (subprocess shell=True -> cmd.exe) for file I/O and commands; POSIX redirects do not work in cmd.
