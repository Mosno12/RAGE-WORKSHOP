# Two-stage Profile-Guided Optimization (PGO) driver for larp on RTX 5060 + i5-13400F.
# Uses rust-toolchain.toml's installed llvm-profdata.exe (1.98.1-x86_64-pc-windows-msvc).
#
# Stages:
#   generate : Builds instrumented larp.exe (-Cprofile-generate=target\pgo-data) and stages DLLs.
#              With -TrainOffline, runs `larp.exe translate <Game>` to collect offline translator PGO data.
#              With -TrainLive, launches play-larp-rtx5060.ps1 for interactive/live PGO capture.
#   merge    : Merges target\pgo-data\*.profraw -> target\pgo-data\merged.profdata and removes *.profraw.
#   use      : Builds final PGO + Fat-LTO + DFA larp.exe via scripts\build-release-rtx5060.ps1 -PgoProfile.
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

if ([string]::IsNullOrWhiteSpace($Game) -and (Test-Path -LiteralPath 'E:\GTA6.Xbox.v1.0.2.1\game_scarlett_master.exe')) {
    $Game = 'E:\GTA6.Xbox.v1.0.2.1'
}

function Find-LlvmProfdata {
    $sysroots = @()
    Push-Location $root
    try {
        $sr = (& rustc --print sysroot 2>$null)
        if ($sr) { $sysroots += $sr.Trim() }
    } finally {
        Pop-Location
    }
    $tcRoot = Join-Path $env:USERPROFILE '.rustup\toolchains'
    if (Test-Path -LiteralPath $tcRoot) {
        $sysroots += (Get-ChildItem -LiteralPath $tcRoot -Directory | ForEach-Object { $_.FullName })
    }
    foreach ($sr in ($sysroots | Select-Object -Unique)) {
        $cand = Join-Path $sr 'lib\rustlib\x86_64-pc-windows-msvc\bin\llvm-profdata.exe'
        if (Test-Path -LiteralPath $cand) {
            return $cand
        }
    }
    $onPath = Get-Command llvm-profdata.exe -ErrorAction SilentlyContinue
    if ($onPath) { return $onPath.Source }
    throw "llvm-profdata.exe not found. Run: rustup component add llvm-tools-preview"
}

if ($ReuseMerged) {
    if (-not (Test-Path -LiteralPath $merged)) {
        throw "Cannot -ReuseMerged: $merged does not exist."
    }
    Write-Host ("Reusing existing PGO profile: {0} ({1:N0} B)" -f $merged, (Get-Item -LiteralPath $merged).Length) -ForegroundColor Cyan
    & $buildScript -TargetCpu $TargetCpu -PgoProfile $merged
    exit $LASTEXITCODE
}

if ($Stage -eq 'generate' -or $Stage -eq 'all') {
    $running = @(Get-Process larp* -ErrorAction SilentlyContinue)
    if ($running.Count -gt 0) {
        throw "ABORT: Running larp process(es) detected. Close them before PGO instrumentation build."
    }
    New-Item -ItemType Directory -Force -Path $ProfDir | Out-Null
    Get-ChildItem -LiteralPath $ProfDir -Filter '*.profraw' -ErrorAction SilentlyContinue | Remove-Item -Force -ErrorAction SilentlyContinue

    $rustflags = "-C target-cpu=$TargetCpu -Cprofile-generate=$ProfDir"
    Write-Host ("==> [PGO 1/3] Building instrumented larp.exe (RUSTFLAGS={0})..." -f $rustflags) -ForegroundColor Cyan
    $prevFlags = $env:RUSTFLAGS
    $env:RUSTFLAGS = $rustflags
    Push-Location $root
    try {
        & cargo build --release --locked -p larp
        if ($LASTEXITCODE -ne 0) {
            throw "PGO instrumented cargo build failed (exit $LASTEXITCODE)."
        }
    } finally {
        Pop-Location
        if ($null -eq $prevFlags) { Remove-Item Env:RUSTFLAGS -ErrorAction SilentlyContinue } else { $env:RUSTFLAGS = $prevFlags }
    }

    if (Test-Path -LiteralPath $stageScript) {
        & $stageScript -Profiles @('release')
        if ($LASTEXITCODE -ne 0) { throw "stage-rtx5060-deps.ps1 failed." }
    }

    $exe = Join-Path $root 'target\release\larp.exe'
    if ($TrainOffline) {
        if ([string]::IsNullOrWhiteSpace($Game)) {
            throw "Specify -Game <path> for -TrainOffline."
        }
        Write-Host ("==> [PGO 1b/3] Running offline translator training on {0}..." -f $Game) -ForegroundColor Cyan
        $prevProfileFile = $env:LLVM_PROFILE_FILE
        $env:LLVM_PROFILE_FILE = Join-Path $ProfDir 'larp-offline-%p-%m.profraw'
        try {
            & $exe translate $Game
            if ($LASTEXITCODE -ne 0) { throw "Offline translate training failed (exit $LASTEXITCODE)." }
        } finally {
            if ($null -eq $prevProfileFile) { Remove-Item Env:LLVM_PROFILE_FILE -ErrorAction SilentlyContinue } else { $env:LLVM_PROFILE_FILE = $prevProfileFile }
        }
    } elseif ($TrainLive) {
        Write-Host ("==> [PGO 1b/3] Launching live PGO training session (Preset={0})..." -f $LivePreset) -ForegroundColor Cyan
        $prevProfileFile = $env:LLVM_PROFILE_FILE
        $env:LLVM_PROFILE_FILE = Join-Path $ProfDir 'larp-live-%p-%m.profraw'
        try {
            & $playScript -Game $Game -Preset $LivePreset
        } finally {
            if ($null -eq $prevProfileFile) { Remove-Item Env:LLVM_PROFILE_FILE -ErrorAction SilentlyContinue } else { $env:LLVM_PROFILE_FILE = $prevProfileFile }
        }
    } else {
        Write-Host ''
        Write-Host 'Instrumented larp.exe is ready. Collect .profraw data by running a 60-90s play session with:' -ForegroundColor Yellow
        Write-Host ("  `$env:LLVM_PROFILE_FILE = '{0}\larp-%p-%m.profraw'" -f $ProfDir) -ForegroundColor White
        Write-Host ("  .\scripts\play-larp-rtx5060.ps1 -Preset {0}" -f $LivePreset) -ForegroundColor White
        Write-Host 'Then finish PGO merge + final build with:' -ForegroundColor Yellow
        Write-Host '  .\scripts\pgo-rtx5060.ps1 -Stage merge' -ForegroundColor White
        Write-Host '  .\scripts\pgo-rtx5060.ps1 -Stage use' -ForegroundColor White
        if ($Stage -eq 'generate') { exit 0 }
    }
}

if ($Stage -eq 'merge' -or $Stage -eq 'all') {
    $profdataExe = Find-LlvmProfdata
    $raws = @(Get-ChildItem -LiteralPath $ProfDir -Filter '*.profraw' -ErrorAction SilentlyContinue)
    if ($raws.Count -eq 0) {
        throw "No *.profraw files found in $ProfDir. Run training first (pass -TrainOffline or -TrainLive, or run instrumented larp.exe)."
    }
    Write-Host ("==> [PGO 2/3] Merging {0} .profraw file(s) with {1}..." -f $raws.Count, $profdataExe) -ForegroundColor Cyan
    $rawPaths = @($raws | ForEach-Object { $_.FullName })
    & $profdataExe merge -o $merged @rawPaths
    if ($LASTEXITCODE -ne 0) {
        throw "llvm-profdata merge failed (exit $LASTEXITCODE)."
    }
    foreach ($r in $raws) {
        Remove-Item -LiteralPath $r.FullName -Force -ErrorAction SilentlyContinue
    }
    Write-Host ("Merged PGO profile: {0} ({1:N0} B); cleaned {2} .profraw file(s)." -f $merged, (Get-Item -LiteralPath $merged).Length, $raws.Count) -ForegroundColor Green
    if ($Stage -eq 'merge') { exit 0 }
}

if ($Stage -eq 'use' -or $Stage -eq 'all') {
    Write-Host '==> [PGO 3/3] Building final PGO + Fat-LTO + DFA larp.exe...' -ForegroundColor Cyan
    & $buildScript -TargetCpu $TargetCpu -PgoProfile $merged
    exit $LASTEXITCODE
}
