# Two-stage Profile-Guided Optimization (PGO) driver for larp on RTX 5060 + i5-13400F.
# Uses the active rustup toolchain's llvm-profdata.exe (rustc 1.100.0 / LLVM 23.1.5).
#
# Stages:
#   generate : Builds instrumented rage-workshop-port.exe via --target x86_64-pc-windows-msvc
#              (so host proc-macro DLLs are NEVER instrumented), copies .exe + .pdb into
#              target\release\, and stages DLLs.
#              With -TrainOffline, runs `rage-workshop-port.exe translate <Game>` for offline PGO.
#              With -TrainLive, launches play-larp-rtx5060.ps1 for interactive/live PGO capture.
#   merge    : Merges target\pgo-data\*.profraw -> target\pgo-data\merged.profdata, runs the
#              symbol verification gate (larp_gpu/larp_hle present, 0 proc_macro2), and cleans *.profraw.
#   use      : Verifies merged.profdata and builds final PGO + Fat-LTO + DFA rage-workshop-port.exe
#              via scripts\build-release-rtx5060.ps1 -UsePgo.
#   all      : Runs generate -> merge -> use (use -ReuseMerged to skip directly to `use`).
param(
    [ValidateSet('all', 'generate', 'merge', 'use')]
    [string]$Stage = 'all',
    [string]$Game = '',
    [string]$ProfDir = '',
    [string]$TargetCpu = 'native',
    [switch]$TrainOffline,
    [switch]$TrainLive,
    [string]$LivePreset = 'FSR1080Turbo',
    [switch]$ReuseMerged
)
$ErrorActionPreference = 'Stop'

$root = Split-Path -Parent $PSScriptRoot
if ([string]::IsNullOrWhiteSpace($ProfDir)) {
    $ProfDir = Join-Path $root 'target\pgo-data'
}
$merged = Join-Path $ProfDir 'merged.profdata'
$buildScript = Join-Path $PSScriptRoot 'build-release-rtx5060.ps1'
$stageScript = Join-Path $PSScriptRoot 'stage-rtx5060-deps.ps1'
$playScript  = Join-Path $PSScriptRoot 'play-larp-rtx5060.ps1'
$targetTriple = 'x86_64-pc-windows-msvc'

if ([string]::IsNullOrWhiteSpace($Game) -and (Test-Path -LiteralPath 'E:\GTA6.Xbox.v1.0.2.1\game_scarlett_master.exe')) {
    $Game = 'E:\GTA6.Xbox.v1.0.2.1'
}

function Assert-NoRunningPort {
    $running = @(Get-Process -Name 'larp*','rage-workshop-port*' -ErrorAction SilentlyContinue)
    if ($running.Count -gt 0) {
        $pids = ($running | ForEach-Object { $_.Id }) -join ', '
        throw "ABORT: Running port process(es) detected (PID: $pids). Close them before building."
    }
}

function Find-LlvmProfdata {
    $activeSysroot = ''
    Push-Location $root
    try {
        $sr = (& rustc --print sysroot 2>$null)
        if ($LASTEXITCODE -eq 0 -and $sr) {
            $activeSysroot = $sr.Trim()
        }
    } finally {
        Pop-Location
    }
    if (-not [string]::IsNullOrWhiteSpace($activeSysroot)) {
        $cand = Join-Path $activeSysroot 'lib\rustlib\x86_64-pc-windows-msvc\bin\llvm-profdata.exe'
        if (Test-Path -LiteralPath $cand) {
            return $cand
        }
        throw "llvm-profdata.exe not found in active rustc sysroot ($activeSysroot). Run: rustup component add llvm-tools"
    }
    $onPath = Get-Command llvm-profdata.exe -ErrorAction SilentlyContinue
    if ($onPath) { return $onPath.Source }
    throw "llvm-profdata.exe not found. Run: rustup component add llvm-tools"
}

function Test-PgoProfile {
    param(
        [Parameter(Mandatory = $true)][string]$ProfdataExe,
        [Parameter(Mandatory = $true)][string]$MergedPath
    )
    if (-not (Test-Path -LiteralPath $MergedPath)) {
        throw "PGO verification failed: $MergedPath does not exist."
    }
    $topLines = @(& $ProfdataExe show --topn=25 $MergedPath 2>&1)
    if ($LASTEXITCODE -ne 0) {
        throw "PGO verification failed: llvm-profdata show --topn=25 exited with $LASTEXITCODE.`n$($topLines -join "`n")"
    }
    $topText = ($topLines | ForEach-Object { [string]$_ }) -join "`n"
    $hasLarp = ($topText -match 'larp_gpu') -or ($topText -match 'larp_hle')
    $topProcMacro = @($topLines | Where-Object { [string]$_ -match 'proc_macro2' }).Count

    $allLines = @(& $ProfdataExe show --all-functions $MergedPath 2>&1)
    if ($LASTEXITCODE -ne 0) {
        throw "PGO verification failed: llvm-profdata show --all-functions exited with $LASTEXITCODE."
    }
    $allProcMacro = @($allLines | Where-Object { [string]$_ -match 'proc_macro2' }).Count

    Write-Host '==> [PGO Gate] Top-25 merged profile summary:' -ForegroundColor Cyan
    foreach ($line in ($topLines | Select-Object -First 12)) {
        Write-Host ("    {0}" -f $line) -ForegroundColor DarkGray
    }
    if ($topProcMacro -gt 0 -or $allProcMacro -gt 0) {
        throw "PGO GATE FAILED: Found $allProcMacro proc_macro2 symbol(s) ($topProcMacro in top-25) in $MergedPath. Host proc-macro pollution detected; refusing Step 2 build."
    }
    if (-not $hasLarp) {
        throw "PGO GATE FAILED: Neither larp_gpu nor larp_hle symbols appeared in llvm-profdata show --topn=25 for $MergedPath. Ensure live gameplay ran and flushed before TerminateProcess."
    }
    Write-Host 'PGO gate PASSED: larp_gpu/larp_hle symbols present in top-25 and 0 proc_macro2 symbols.' -ForegroundColor Green
}

if ($ReuseMerged) {
    Assert-NoRunningPort
    $profdataExe = Find-LlvmProfdata
    Test-PgoProfile -ProfdataExe $profdataExe -MergedPath $merged
    Write-Host ("Reusing verified PGO profile: {0} ({1:N0} B)" -f $merged, (Get-Item -LiteralPath $merged).Length) -ForegroundColor Cyan
    & $buildScript -TargetCpu $TargetCpu -UsePgo -PgoProfile $merged
    exit $LASTEXITCODE
}

if ($Stage -eq 'generate' -or $Stage -eq 'all') {
    Assert-NoRunningPort
    New-Item -ItemType Directory -Force -Path $ProfDir | Out-Null
    Get-ChildItem -LiteralPath $ProfDir -Filter '*.profraw' -ErrorAction SilentlyContinue | Remove-Item -Force -ErrorAction SilentlyContinue

    $targetRustflags = "-C target-cpu=$TargetCpu -Cprofile-generate=$ProfDir -C llvm-args=-vp-counters-per-site=4 --cfg pgo_instrument"
    Write-Host ("==> [PGO 1/3] Building instrumented rage-workshop-port.exe (--target {0})..." -f $targetTriple) -ForegroundColor Cyan
    Write-Host ("    CARGO_TARGET_X86_64_PC_WINDOWS_MSVC_RUSTFLAGS={0}" -f $targetRustflags) -ForegroundColor DarkGray

    $prevRustflags = $env:RUSTFLAGS
    $prevTargetRustflags = $env:CARGO_TARGET_X86_64_PC_WINDOWS_MSVC_RUSTFLAGS
    # Clear global RUSTFLAGS so Cargo applies CARGO_TARGET_X86_64_PC_WINDOWS_MSVC_RUSTFLAGS
    # exclusively to target crates and NEVER instruments host proc-macro DLLs.
    Remove-Item Env:RUSTFLAGS -ErrorAction SilentlyContinue
    $env:CARGO_TARGET_X86_64_PC_WINDOWS_MSVC_RUSTFLAGS = $targetRustflags
    Push-Location $root
    try {
        & cargo build --release --locked --target $targetTriple -p larp
        if ($LASTEXITCODE -ne 0) {
            throw "PGO instrumented cargo build failed (exit $LASTEXITCODE)."
        }
    } finally {
        Pop-Location
        if ($null -eq $prevRustflags) {
            Remove-Item Env:RUSTFLAGS -ErrorAction SilentlyContinue
        } else {
            $env:RUSTFLAGS = $prevRustflags
        }
        if ($null -eq $prevTargetRustflags) {
            Remove-Item Env:CARGO_TARGET_X86_64_PC_WINDOWS_MSVC_RUSTFLAGS -ErrorAction SilentlyContinue
        } else {
            $env:CARGO_TARGET_X86_64_PC_WINDOWS_MSVC_RUSTFLAGS = $prevTargetRustflags
        }
    }

    $buildProfraws = @(Get-ChildItem -LiteralPath $ProfDir -Filter '*.profraw' -ErrorAction SilentlyContinue)
    if ($buildProfraws.Count -gt 0) {
        Write-Warning ("Removing {0} unexpected build-time .profraw file(s) from {1}." -f $buildProfraws.Count, $ProfDir)
        $buildProfraws | Remove-Item -Force -ErrorAction SilentlyContinue
    }

    $builtExe = Join-Path $root ("target\{0}\release\rage-workshop-port.exe" -f $targetTriple)
    $builtPdb = Join-Path $root ("target\{0}\release\rage_workshop_port.pdb" -f $targetTriple)
    if (-not (Test-Path -LiteralPath $builtExe)) {
        throw "Expected instrumented binary not found: $builtExe"
    }
    $releaseDir = Join-Path $root 'target\release'
    New-Item -ItemType Directory -Force -Path $releaseDir | Out-Null
    Copy-Item -LiteralPath $builtExe -Destination (Join-Path $releaseDir 'rage-workshop-port.exe') -Force
    if (Test-Path -LiteralPath $builtPdb) {
        Copy-Item -LiteralPath $builtPdb -Destination (Join-Path $releaseDir 'rage_workshop_port.pdb') -Force
    }
    Write-Host ("Staged instrumented rage-workshop-port.exe (+ .pdb) -> {0}" -f $releaseDir) -ForegroundColor Green

    if (Test-Path -LiteralPath $stageScript) {
        & $stageScript -Profiles @('release')
        if ($LASTEXITCODE -ne 0) { throw "stage-rtx5060-deps.ps1 failed." }
    }

    $exe = Join-Path $releaseDir 'rage-workshop-port.exe'
    if ($TrainOffline) {
        if ([string]::IsNullOrWhiteSpace($Game)) {
            throw "Specify -Game <path> for -TrainOffline."
        }
        Write-Host ("==> [PGO 1b/3] Running offline translator training on {0}..." -f $Game) -ForegroundColor Cyan
        $prevProfileFile = $env:LLVM_PROFILE_FILE
        $env:LLVM_PROFILE_FILE = Join-Path $ProfDir 'rage-port-offline-%p-%m.profraw'
        try {
            & $exe translate $Game
            if ($LASTEXITCODE -ne 0) { throw "Offline translate training failed (exit $LASTEXITCODE)." }
        } finally {
            if ($null -eq $prevProfileFile) { Remove-Item Env:LLVM_PROFILE_FILE -ErrorAction SilentlyContinue } else { $env:LLVM_PROFILE_FILE = $prevProfileFile }
        }
    } elseif ($TrainLive) {
        Write-Host ("==> [PGO 1b/3] Launching live PGO training session (Preset={0})..." -f $LivePreset) -ForegroundColor Cyan
        $prevProfileFile = $env:LLVM_PROFILE_FILE
        $env:LLVM_PROFILE_FILE = Join-Path $ProfDir 'rage-port-live-%p-%m.profraw'
        try {
            & $playScript -Game $Game -Preset $LivePreset
        } finally {
            if ($null -eq $prevProfileFile) { Remove-Item Env:LLVM_PROFILE_FILE -ErrorAction SilentlyContinue } else { $env:LLVM_PROFILE_FILE = $prevProfileFile }
        }
    } else {
        Write-Host ''
        Write-Host 'Instrumented rage-workshop-port.exe is ready. Collect .profraw data by running a 60-90s play session with:' -ForegroundColor Yellow
        Write-Host ("  `$env:LLVM_PROFILE_FILE = '{0}\rage-port-%p-%m.profraw'" -f $ProfDir) -ForegroundColor White
        Write-Host ("  .\scripts\play-larp-rtx5060.ps1 -Preset {0}" -f $LivePreset) -ForegroundColor White
        Write-Host 'Close the game cleanly (Alt+F4) so pre-TerminateProcess PGO flush writes .profraw, then run:' -ForegroundColor Yellow
        Write-Host '  .\scripts\pgo-rtx5060.ps1 -Stage merge' -ForegroundColor White
        Write-Host '  .\scripts\pgo-rtx5060.ps1 -Stage use' -ForegroundColor White
        if ($Stage -eq 'generate') { exit 0 }
    }
}

if ($Stage -eq 'merge' -or $Stage -eq 'all') {
    $profdataExe = Find-LlvmProfdata
    $raws = @(Get-ChildItem -LiteralPath $ProfDir -Filter '*.profraw' -ErrorAction SilentlyContinue)
    if ($raws.Count -eq 0) {
        throw "No *.profraw files found in $ProfDir. Run training first (pass -TrainOffline or -TrainLive, or run instrumented rage-workshop-port.exe)."
    }
    Write-Host ("==> [PGO 2/3] Merging {0} .profraw file(s) with {1}..." -f $raws.Count, $profdataExe) -ForegroundColor Cyan
    $rawPaths = @($raws | ForEach-Object { $_.FullName })
    & $profdataExe merge -o $merged @rawPaths
    if ($LASTEXITCODE -ne 0) {
        throw "llvm-profdata merge failed (exit $LASTEXITCODE)."
    }
    Test-PgoProfile -ProfdataExe $profdataExe -MergedPath $merged
    foreach ($r in $raws) {
        Remove-Item -LiteralPath $r.FullName -Force -ErrorAction SilentlyContinue
    }
    Write-Host ("Merged PGO profile: {0} ({1:N0} B); cleaned {2} .profraw file(s)." -f $merged, (Get-Item -LiteralPath $merged).Length, $raws.Count) -ForegroundColor Green
    if ($Stage -eq 'merge') { exit 0 }
}

if ($Stage -eq 'use' -or $Stage -eq 'all') {
    Assert-NoRunningPort
    $profdataExe = Find-LlvmProfdata
    Test-PgoProfile -ProfdataExe $profdataExe -MergedPath $merged
    Write-Host '==> [PGO 3/3] Building final PGO + Fat-LTO + DFA rage-workshop-port.exe...' -ForegroundColor Cyan
    & $buildScript -TargetCpu $TargetCpu -UsePgo -PgoProfile $merged
    exit $LASTEXITCODE
}
