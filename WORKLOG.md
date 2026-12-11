# WORKLOG

Updated: 2026-12-11 04:40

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

## Bench baseline (native 1080p stock, real run)
- `C:\Users\user\Pictures\GTA6\logs\rage-workshop-native1080stock-20261211-020040.log`: 43 fps lines, mean 27.3 fps / median 23.7 fps, frame median 42 ms, CPU preparing only 3.6 ms of it, card ~75% busy median (~90%+ in steady lines), 6.6-13k draws/frame.
- Conclusion: at 1080p the GPU is the main limiter in steady scenes; CPU draw-path work pays off in lighter scenes and at high fps.

## Applied 2026-12-11 (this session)
- Restore point commit `ea06be6` (whole dirty tree).
- `larp-gpu/src/draw.rs` input assembly elision: `State::input_views` (list id, part, vertex views, index view) - `input_buffers` sets IA only when the views differ; rect expansion invalidates it.
- `larp-gpu/src/draw.rs` `Built::owe_start`/`owe_add`: the owed mask is accumulated in the build loop instead of a second pass over all entries (`owe()` remains for the moved/counts branches).
- `larp-gpu/src/draw.rs` `at[k]` is only rewritten after the first changed word (entries keep the list-before order until then).
- `larp-gpu/src/descriptor.rs` `VIEW_PAYLOAD_WORDS` 18 -> 16 (max used index is 15, `View::Placed`).
- All 637 larp-gpu lib tests pass.
- A/B run (scripted pad input `LARP_INPUT_SCRIPT`, data root Pictures\GTA6\rage-workshop): prep per 1000 draws 0.60 -> 0.32 ms (-47%), fps median 22.0 -> 26.8, card busy 77% -> 91% (scene not identical; the CPU ratio is the reliable part).
- CPU profile (LARP_CPU_PROFILE=1, new sub-spans): stages dominate (draw_total 69-73 ms/frame), of it st_tables ~31-36 ms, stand ~25-29 ms; build_list ~16-20 ms.
- stand fast path (a standing list, no counts moved, nothing owed, every entry this stage reads already read by the list's last bind): stand 29.3 -> 24.9 ms/frame, st_tables 35.8 -> 31.0, build_list 19.8 -> 15.9 (-15%). 637 larp-gpu tests pass.

## Open work
- stand is still ~25 ms/frame: the remaining cost is the from-before walk over all entries and the full builds (~2.3k/frame). Next: extend the fast path to entries a stage newly reads (work them individually instead of the whole walk), and cut the full-build cost (record reads, entries_in).
- More GPU-side headroom at 1080p (draw submission batching, pipeline switches, render-target bandwidth, frame generation); a GPU-focused analysis batch is running (deleg_6604fd52).
- GPU-side work has the most FPS headroom at 1080p (draw submission batching, pipeline switches, render-target bandwidth, frame generation).

## Environment notes
- `hermes` config.yaml had a YAML error (misindented `verify_guidance` / `max_verify_nudges` outside `agent:`); fixed, `hermes config check` passes.
- On this host prefer `execute_code` (subprocess shell=True -> cmd.exe) for file I/O and commands; POSIX redirects do not work in cmd.

### 2026-12-11 (later): analysis batch landed (deleg_fc20c192)
- Landed, tested (larp-gpu 637, larp-hle 346), committed:
  - `fix(dstorage)`: `fits` no longer holds a zero-staging request behind an oversized one (a memory source could wait forever while `staged > staging`).
  - `perf(draw)`: `constant_span` memcmp fast path (nothing changed is the common case).
  - `perf(mips)`: `Hosted::sub_footprint` caches `GetCopyableFootprints` per subresource (was a device call per piece per read).
- Ranked next from the 9 analyses (all in D:\work\rage-workshop-study + delegation transcripts):
  1. warm-manifest identity: exe hash -> translator hash + description version (keeps ~84k entries across rebuilds) [task 2 P1a]
  2. sibling-scope blob packs (2.7GB / 74k blobs invisible after SDK switch) [task 2 P1b]
  3. present pacing on back buffers (`Host::present`, latency ~80ms -> 2-3 frames) [task 7 P1]
  4. descriptor slots: SINGLES/STAGED 2^17/2^18 -> 2^16/2^17 (+32% title slots) [task 4 P1]
  5. dstorage workers: E-core count -> max(E, logical/2) (4 -> 8 here) [task 5 P2]
  6. prepare sub-buckets (bind/input/targets) for finer profiling [task 1 P1]

### 2026-12-11 (later still): second analysis batch (deleg_c894ba86, deleg_6604fd52)
- Landed: `perf(draw)`: `Sent::forget_tables` - a descriptor-heap change no longer throws away the root-signature and root-argument shadows (D3D12 keeps them across SetDescriptorHeaps); only tables are re-sent. heap_of range test; constant_span 32-byte steps. 637 larp-gpu tests pass.
- Top findings not yet landed:
  1. Present pacing on back buffers (Host::present): depth is uncapped (12-13 presents ahead, 78-83 ms landing). [task 7 of previous batch]
  2. set_again eagerly re-emits up to 7 fixed-function sets per cut/foreign pass -> make lazy with a dirty mask.
  3. Barrier churn: texture barrier entries passed 1:1 (no dedupe of same-layout/duplicate entries); consecutive title Barrier calls never batched; same-buffer copy has a redundant global CopyBetween.
  4. Descriptor dynamic slots (SINGLES=2^17) exhausted at ~3 slots/draw with 3 frames outstanding -> tables/draws silently dropped; raise or release at ExecuteCommandLists.
  5. Pressure trimming gated on physical VRAM <10GiB, so on the 16 GB card spare heaps (256 MiB VRAM + 384 MiB host) are never shed when the DXGI budget is exceeded.
  6. MVFG 6x + FSR ultra-performance + VRS foveated is already implemented but off by default (dlssfg.rs:249-258 fallback prefers DLSS even when it cannot run).
