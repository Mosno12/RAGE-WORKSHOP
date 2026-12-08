# Launches larp tuned specifically for:
#   GPU: NVIDIA RTX 5060 (8 GB VRAM, Blackwell, ReBAR, VRS Tier 2, DLSS 3/4 + 2x-6x MFG)
#   CPU: Intel Core i5-13400F (6 P-cores / 12 threads + 4 E-cores / 4 threads, WAITPKG tpause)
#   RAM: 32 GB DDR4
#
# Preserves 100% of larp's native UX: F10 settings menu, F9 overlay, F7 1st-person, Russian/localized UI,
# controls.ini, mods\, dstorage cache, and existing %LOCALAPPDATA%\larp\cache (never wiped).
#
# Quick-start presets:
#   .\scripts\play-larp-rtx5060.ps1 -ListPresets
#   .\scripts\play-larp-rtx5060.ps1 -Preset Native1080Stock
#   .\scripts\play-larp-rtx5060.ps1 -Preset FSR1080Turbo
#   .\scripts\play-larp-rtx5060.ps1 -Preset Native1080Turbo
#   .\scripts\play-larp-rtx5060.ps1 -Preset DLSS3x
#   .\scripts\play-larp-rtx5060.ps1 -Preset DLSS4xMax
#   .\scripts\play-larp-rtx5060.ps1 -Preset QualityVisual
param(
    [string]$Game = '',
    [ValidateSet('', 'Native1080Stock', 'FSR1080Turbo', 'Native1080Turbo', 'DLSS3x', 'DLSS4xMax', 'QualityVisual')]
    [string]$Preset = 'FSR1080Turbo',
    [switch]$ListPresets,
    [ValidateSet('series-s', 'series-x')] [string]$Console = 'series-s',
    [ValidateSet('1280x720', '1664x936', '1920x1080', '2560x1440')] [string]$Res = '1920x1080',
    [int]$StreamBudgetMb = 3648,
    [int]$CardBudgetMb = 0,
    [string]$CardPhysReserveMb = '',
    [ValidateSet('', 'off', 'balanced', 'turbo')] [string]$TitleProfile = '',
    [ValidateSet('', 'off', 'foveated')] [string]$Vrs = '',
    [ValidateSet('', 'off', 'dlss', 'fsr', 'dittosr')] [string]$Upscaler = '',
    [ValidateSet('', 'native', 'ultra quality', 'quality', 'balanced', 'performance', 'ultra performance')] [string]$UpscalerScale = '',
    [ValidateSet('', 'off', '2x', '3x', '4x', '5x', '6x')] [string]$FrameGen = '',
    [ValidateSet('', 'dlss', 'fsr', 'mvfg', 'ditto')] [string]$FrameGenerator = '',
    [ValidateSet('', 'ngx', 'streamline')] [string]$FgBackend = '',
    [ValidateSet('', 'off', 'on', 'boost')] [string]$Reflex = '',
    [ValidateSet('', 'full', '1 level down', '2 levels down')] [string]$TextureDetail = '',
    [ValidateSet('', 'off', 'auto', 'all')] [string]$MeshLs32 = 'auto',
    [Alias('Stripes')]
    [ValidateSet('', '0', '1', '2')] [string]$DescriptorStripes = '0',
    [ValidateSet('', 'mnk', 'pad')] [string]$Controls = '',
    [ValidateSet('release', 'fast', 'diag')] [string]$BuildProfile = 'release',
    [ValidateSet('', '0', '1', 'off', 'on', 'false', 'true')] [string]$SubmitCoreAlone = '0',
    [switch]$NoSubmitCoreAlone,
    [int]$SubrenderWorkers = 5,
    [int]$KeptMaxMb = 512,
    [ValidateSet('0', '1', 'off', 'on')] [string]$TrickleCompute = '1',
    [ValidateSet('0', '1', 'off', 'on')] [string]$TricklePause3D = '0',
    [ValidateSet('0', '1', 'off', 'on')] [string]$PinDriverEcores = '1',
    [string]$DriverEcoreMask = '',
    [ValidateSet('0', '1', 'off', 'on')] [string]$LowPrioEcores = '1',
    [ValidateSet('0', '1', 'off', 'on')] [string]$FastTableBuild = '1',
    [ValidateSet('0', '1', 'off', 'on')] [string]$FastMakeFrom = '1',
    [ValidateSet('0', '1', 'off', 'on')] [string]$LockfreeViews = '1',
    [ValidateSet('', '0', '1', 'off', 'on')] [string]$SparseFastPending = '',
    [int]$InlineCopyMaxKb = 0,
    [ValidateSet('', '0', '1', 'off', 'on')] [string]$SkipEmptyLists = '',
    [ValidateSet('', '0', '1', 'off', 'on')] [string]$SkipUntouchedLists = '',
    [ValidateSet('', '0', '1', 'off', 'on')] [string]$StateDedup = '',
    [ValidateSet('', '0', '1', 'off', 'on')] [string]$ShadowCache = '',
    [ValidateSet('', '0', '1', 'off', 'on')] [string]$DrawFastpath = '',
    [int]$WaitSpinUs = 0,
    [ValidateSet('', 'normal', 'above_normal', 'highest')] [string]$FramePriority = '',
    [string]$TitleCores = '',
    [switch]$CpuProfile,
    [switch]$RipProfile,
    [switch]$NoReflexSleep,
    [switch]$CardTimes,
    [switch]$PackCache,
    [switch]$NoLogFile,
    [switch]$DryRun,
    [string[]]$TitleArgs = @()
)
$ErrorActionPreference = 'Stop'

if ($ListPresets) {
    $table = @(
        [pscustomobject]@{ Preset = 'Native1080Stock'; Console = 'series-s'; Res = '1920x1080'; Upscaler = 'Native TAA2 (No-DLSS, No-FG)';        TitleTune = 'off';      VRS = 'off';      BudgetMB = 3648; Focus = '100% stock Xbox Series S graphics (full textures, VRS off, zero cuts, Wave 9 zero-thrash 8GB)' }
        [pscustomobject]@{ Preset = 'FSR1080Turbo';    Console = 'series-s'; Res = '1920x1080'; Upscaler = 'PC FSR 3.1 Quality (No-DLSS, No-FG)'; TitleTune = 'turbo';    VRS = 'foveated'; BudgetMB = 2816; Focus = '30+ FPS 1080p No-DLSS smooth gameplay (warm lighting, zero artifacts)' }
        [pscustomobject]@{ Preset = 'Native1080Turbo'; Console = 'series-s'; Res = '1920x1080'; Upscaler = 'Native TAAU (No-DLSS, No-FG)';        TitleTune = 'turbo';    VRS = 'foveated'; BudgetMB = 2816; Focus = '30+ FPS 1080p pure native No-DLSS (sharp native + foveated VRS)' }
        [pscustomobject]@{ Preset = 'DLSS3x';          Console = 'series-s'; Res = '1920x1080'; Upscaler = 'DLSS Quality + MFG 3x (Streamline)';  TitleTune = 'turbo';    VRS = 'foveated'; BudgetMB = 2816; Focus = 'Flagship 80-100+ FG FPS showcase (30+ base FPS + DLSS Quality + Reflex + 3x MFG)' }
        [pscustomobject]@{ Preset = 'DLSS4xMax';       Console = 'series-s'; Res = '1920x1080'; Upscaler = 'DLSS Perf + MFG 4x (Streamline)';     TitleTune = 'turbo';    VRS = 'foveated'; BudgetMB = 2816; Focus = 'Maximum FG FPS ceiling (DLSS Perf + 4x MFG + turbo + foveated VRS)' }
        [pscustomobject]@{ Preset = 'QualityVisual';   Console = 'series-s'; Res = '1920x1080'; Upscaler = 'DLSS Quality (No-FG)';                TitleTune = 'balanced'; VRS = 'off';      BudgetMB = 3072; Focus = 'Maximum visual fidelity (full texture detail, VRS off, 3072 MiB pool)' }
    )
    Write-Host 'Available larp RTX 5060 (8 GB) + i5-13400F (6P+4E) Presets:' -ForegroundColor Cyan
    $table | Format-Table -AutoSize
    Write-Host 'Overrides: -Console <series-s|series-x> -Res <1280x720|1664x936|1920x1080|2560x1440> -StreamBudgetMb <MB> -CardBudgetMb <MB> -CardPhysReserveMb <MB> -KeptMaxMb <MB> -TitleProfile <off|balanced|turbo> -Vrs <off|foveated> -Upscaler <off|dlss|fsr|dittosr> -UpscalerScale <native|quality|balanced|performance> -FrameGen <off|2x..6x> -Reflex <off|on|boost> -MeshLs32 <off|auto|all> -Stripes <0|1|2> -SubmitCoreAlone <0|1> -SubrenderWorkers <N> -TrickleCompute <0|1> -TricklePause3D <0|1> -PinDriverEcores <0|1> -DriverEcoreMask <0x...> -LowPrioEcores <0|1> -FastTableBuild <0|1> -FastMakeFrom <0|1> -LockfreeViews <0|1> -SparseFastPending <0|1> -InlineCopyMaxKb <KB> -SkipEmptyLists <0|1> -SkipUntouchedLists <0|1> -StateDedup <0|1> -ShadowCache <0|1> -DrawFastpath <0|1> -WaitSpinUs <us> -FramePriority <normal|above_normal|highest> -TitleCores <all|pcores|mask> -CpuProfile -RipProfile -Controls <mnk|pad> -NoReflexSleep -CardTimes -PackCache -DryRun' -ForegroundColor Yellow
    exit 0
}

if ([string]::IsNullOrWhiteSpace($Game)) {
    if (Test-Path -LiteralPath 'E:\GTA6.Xbox.v1.0.2.1\game_scarlett_master.exe') {
        $Game = 'E:\GTA6.Xbox.v1.0.2.1'
    } else {
        throw "Missing -Game <path> (e.g. -Game 'E:\GTA6.Xbox.v1.0.2.1'). Pass -ListPresets to inspect presets."
    }
}

$root = Split-Path -Parent $PSScriptRoot
$profDir = Join-Path $root ("target\{0}" -f $BuildProfile)
$larpExe = Join-Path $profDir 'rage-workshop-port.exe'
$gameExe = Join-Path $Game 'game_scarlett_master.exe'

if (-not (Test-Path -LiteralPath $gameExe)) {
    throw "No game_scarlett_master.exe found in '$Game'."
}
if (-not $DryRun -and -not (Test-Path -LiteralPath $larpExe)) {
    throw "Not built yet: $larpExe. Run .\scripts\build-release-rtx5060.ps1 first."
}

# Clear session-scoped preset overrides so switching presets in the same shell never leaks stale flags.
$clearEnvNames = @(
    'LARP_RESOLUTION', 'LARP_FRAME_RATE', 'LARP_UPSCALER', 'LARP_UPSCALER_SCALE',
    'LARP_FRAME_GENERATION', 'LARP_FRAME_GENERATOR', 'LARP_FG_BACKEND', 'LARP_REFLEX', 'LARP_REFLEX_SLEEP',
    'LARP_TEXTURE_DETAIL', 'LARP_VRS', 'LARP_TITLE_PROFILE',
    'LARP_CORES', 'LARP_BG_ECORES', 'LARP_SUBMIT_CORE_ALONE', 'LARP_SUBRENDER_WORKERS', 'LARP_WAIT_SPIN_US',
    'LARP_FRAME_PRIORITY', 'LARP_TITLE_CORES', 'LARP_OPT_DRAW_FASTPATH',
    'LARP_KEPT_MAX_MB', 'LARP_CARD_PHYS_RESERVE_MB', 'LARP_TRICKLE_COMPUTE', 'LARP_TRICKLE_PAUSE_3D', 'LARP_PIN_DRIVER_ECORES', 'LARP_DRIVER_ECORE_MASK', 'LARP_LOWPRIO_ECORES',
    'LARP_OPT_FAST_TABLE_BUILD', 'LARP_OPT_FAST_MAKE_FROM', 'LARP_OPT_LOCKFREE_VIEWS',
    'LARP_DISPLAY_MODE', 'LARP_PRELOAD_THREADS', 'LARP_CARD_TIMES', 'LARP_HOSTMEM_LOG', 'LARP_CPU_PROFILE', 'LARP_RIP_PROFILE',
    'LARP_TEXTURE_AT_CACHE', 'LARP_COPY_MEMO', 'LARP_MESH_LS32', 'LARP_DESCRIPTOR_STRIPES',
    'LARP_FSR_PATH', 'LARP_DLSS_PATH', 'LARP_STREAMLINE_DIR', 'LARP_SHADER_REPLACE'
)
foreach ($name in $clearEnvNames) {
    Remove-Item ("Env:{0}" -f $name) -ErrorAction SilentlyContinue
}

# Resolve preset defaults (explicit CLI parameters always win via $PSBoundParameters).
$effConsole        = $Console
$effRes            = $Res
$effStreamBudget   = $StreamBudgetMb
$effTitleProfile   = $TitleProfile
$effVrs            = $Vrs
$effUpscaler       = $Upscaler
$effUpscalerScale  = $UpscalerScale
$effFrameGen       = $FrameGen
$effFrameGenerator = $FrameGenerator
$effFgBackend      = $FgBackend
$effReflex         = $Reflex
$effReflexSleep    = $true
$effTextureDetail  = $TextureDetail

switch ($Preset) {
    'Native1080Stock' {
        if (-not $PSBoundParameters.ContainsKey('Console'))        { $effConsole = 'series-s' }
        if (-not $PSBoundParameters.ContainsKey('Res'))            { $effRes = '1920x1080' }
        if (-not $PSBoundParameters.ContainsKey('StreamBudgetMb')) { $effStreamBudget = 3648 }
        if (-not $PSBoundParameters.ContainsKey('TitleProfile'))   { $effTitleProfile = 'off' }
        if (-not $PSBoundParameters.ContainsKey('Vrs'))            { $effVrs = 'off' }
        if (-not $PSBoundParameters.ContainsKey('Upscaler'))       { $effUpscaler = 'off' }
        if (-not $PSBoundParameters.ContainsKey('FrameGen'))       { $effFrameGen = 'off' }
        if (-not $PSBoundParameters.ContainsKey('Reflex'))         { $effReflex = 'off' }
        if (-not $PSBoundParameters.ContainsKey('TextureDetail'))  { $effTextureDetail = 'full' }
    }
    'FSR1080Turbo' {
        if (-not $PSBoundParameters.ContainsKey('Console'))        { $effConsole = 'series-s' }
        if (-not $PSBoundParameters.ContainsKey('Res'))            { $effRes = '1920x1080' }
        if (-not $PSBoundParameters.ContainsKey('StreamBudgetMb')) { $effStreamBudget = 2816 }
        if (-not $PSBoundParameters.ContainsKey('TitleProfile'))   { $effTitleProfile = 'turbo' }
        if (-not $PSBoundParameters.ContainsKey('Vrs'))            { $effVrs = 'foveated' }
        if (-not $PSBoundParameters.ContainsKey('Upscaler'))       { $effUpscaler = 'fsr' }
        if (-not $PSBoundParameters.ContainsKey('UpscalerScale'))  { $effUpscalerScale = 'quality' }
        if (-not $PSBoundParameters.ContainsKey('FrameGen'))       { $effFrameGen = 'off' }
        if (-not $PSBoundParameters.ContainsKey('Reflex'))         { $effReflex = 'off' }
        if (-not $PSBoundParameters.ContainsKey('TextureDetail'))  { $effTextureDetail = '1 level down' }
    }
    'Native1080Turbo' {
        if (-not $PSBoundParameters.ContainsKey('Console'))        { $effConsole = 'series-s' }
        if (-not $PSBoundParameters.ContainsKey('Res'))            { $effRes = '1920x1080' }
        if (-not $PSBoundParameters.ContainsKey('StreamBudgetMb')) { $effStreamBudget = 2816 }
        if (-not $PSBoundParameters.ContainsKey('TitleProfile'))   { $effTitleProfile = 'turbo' }
        if (-not $PSBoundParameters.ContainsKey('Vrs'))            { $effVrs = 'foveated' }
        if (-not $PSBoundParameters.ContainsKey('Upscaler'))       { $effUpscaler = 'off' }
        if (-not $PSBoundParameters.ContainsKey('FrameGen'))       { $effFrameGen = 'off' }
        if (-not $PSBoundParameters.ContainsKey('Reflex'))         { $effReflex = 'off' }
        if (-not $PSBoundParameters.ContainsKey('TextureDetail'))  { $effTextureDetail = '1 level down' }
    }
    'DLSS3x' {
        if (-not $PSBoundParameters.ContainsKey('Console'))        { $effConsole = 'series-s' }
        if (-not $PSBoundParameters.ContainsKey('Res'))            { $effRes = '1920x1080' }
        if (-not $PSBoundParameters.ContainsKey('StreamBudgetMb')) { $effStreamBudget = 2816 }
        if (-not $PSBoundParameters.ContainsKey('TitleProfile'))   { $effTitleProfile = 'turbo' }
        if (-not $PSBoundParameters.ContainsKey('Vrs'))            { $effVrs = 'foveated' }
        if (-not $PSBoundParameters.ContainsKey('Upscaler'))       { $effUpscaler = 'dlss' }
        if (-not $PSBoundParameters.ContainsKey('UpscalerScale'))  { $effUpscalerScale = 'quality' }
        if (-not $PSBoundParameters.ContainsKey('FrameGen'))       { $effFrameGen = '3x' }
        if (-not $PSBoundParameters.ContainsKey('FrameGenerator')) { $effFrameGenerator = 'dlss' }
        if (-not $PSBoundParameters.ContainsKey('FgBackend'))      { $effFgBackend = 'streamline' }
        if (-not $PSBoundParameters.ContainsKey('Reflex'))         { $effReflex = 'boost' }
        if (-not $PSBoundParameters.ContainsKey('TextureDetail'))  { $effTextureDetail = '1 level down' }
    }
    'DLSS4xMax' {
        if (-not $PSBoundParameters.ContainsKey('Console'))        { $effConsole = 'series-s' }
        if (-not $PSBoundParameters.ContainsKey('Res'))            { $effRes = '1920x1080' }
        if (-not $PSBoundParameters.ContainsKey('StreamBudgetMb')) { $effStreamBudget = 2816 }
        if (-not $PSBoundParameters.ContainsKey('TitleProfile'))   { $effTitleProfile = 'turbo' }
        if (-not $PSBoundParameters.ContainsKey('Vrs'))            { $effVrs = 'foveated' }
        if (-not $PSBoundParameters.ContainsKey('Upscaler'))       { $effUpscaler = 'dlss' }
        if (-not $PSBoundParameters.ContainsKey('UpscalerScale'))  { $effUpscalerScale = 'performance' }
        if (-not $PSBoundParameters.ContainsKey('FrameGen'))       { $effFrameGen = '4x' }
        if (-not $PSBoundParameters.ContainsKey('FrameGenerator')) { $effFrameGenerator = 'dlss' }
        if (-not $PSBoundParameters.ContainsKey('FgBackend'))      { $effFgBackend = 'streamline' }
        if (-not $PSBoundParameters.ContainsKey('Reflex'))         { $effReflex = 'boost' }
        if (-not $PSBoundParameters.ContainsKey('TextureDetail'))  { $effTextureDetail = '1 level down' }
    }
    'QualityVisual' {
        if (-not $PSBoundParameters.ContainsKey('Console'))        { $effConsole = 'series-s' }
        if (-not $PSBoundParameters.ContainsKey('Res'))            { $effRes = '1920x1080' }
        if (-not $PSBoundParameters.ContainsKey('StreamBudgetMb')) { $effStreamBudget = 3072 }
        if (-not $PSBoundParameters.ContainsKey('TitleProfile'))   { $effTitleProfile = 'turbo' }
        if (-not $PSBoundParameters.ContainsKey('Vrs'))            { $effVrs = 'foveated' }
        if (-not $PSBoundParameters.ContainsKey('Upscaler'))       { $effUpscaler = 'dlss' }
        if (-not $PSBoundParameters.ContainsKey('UpscalerScale'))  { $effUpscalerScale = 'quality' }
        if (-not $PSBoundParameters.ContainsKey('FrameGen'))       { $effFrameGen = 'off' }
        if (-not $PSBoundParameters.ContainsKey('Reflex'))         { $effReflex = 'off' }
        if (-not $PSBoundParameters.ContainsKey('TextureDetail'))  { $effTextureDetail = 'full' }
    }
}
if ($NoReflexSleep) {
    $effReflexSleep = $false
}

# Safety guardrail: never let default Series S stream budget fall into the <=2048 MiB TileHeap crash cliff.
if ($effConsole -eq 'series-s' -and $effStreamBudget -gt 0 -and $effStreamBudget -lt 2816 -and -not $PSBoundParameters.ContainsKey('StreamBudgetMb')) {
    $effStreamBudget = 2816
}

# 1) Hybrid i5-13400F (6P+4E) + RTX 5060 (8 GB) core environment
$env:LARP_CORES           = 'fast'
$env:LARP_BG_ECORES       = '1'
$env:LARP_RESOLUTION      = $effRes
$env:LARP_FRAME_RATE      = '60'
$env:LARP_DISPLAY_MODE     = 'borderless'
$env:LARP_PRELOAD_THREADS  = 'high'
$env:LARP_TEXTURE_AT_CACHE = '1'
$env:LARP_COPY_MEMO        = '1'
$env:LARP_HOSTMEM_LOG      = '1'
if (-not [string]::IsNullOrWhiteSpace($MeshLs32) -and $MeshLs32 -ne 'off') {
    $env:LARP_MESH_LS32 = $MeshLs32
}
if (-not [string]::IsNullOrWhiteSpace($DescriptorStripes)) {
    $env:LARP_DESCRIPTOR_STRIPES = $DescriptorStripes
}

if (-not [string]::IsNullOrWhiteSpace($effTitleProfile))   { $env:LARP_TITLE_PROFILE    = $effTitleProfile }
if (-not [string]::IsNullOrWhiteSpace($effVrs))            { $env:LARP_VRS              = $effVrs }
if (-not [string]::IsNullOrWhiteSpace($effUpscaler))       { $env:LARP_UPSCALER         = $effUpscaler }
if (-not [string]::IsNullOrWhiteSpace($effUpscalerScale))  { $env:LARP_UPSCALER_SCALE   = $effUpscalerScale }
if (-not [string]::IsNullOrWhiteSpace($effFrameGen))       { $env:LARP_FRAME_GENERATION = $effFrameGen }
if (-not [string]::IsNullOrWhiteSpace($effFrameGenerator)) { $env:LARP_FRAME_GENERATOR  = $effFrameGenerator }
if (-not [string]::IsNullOrWhiteSpace($effFgBackend))      { $env:LARP_FG_BACKEND       = $effFgBackend }
if (-not [string]::IsNullOrWhiteSpace($effReflex))         { $env:LARP_REFLEX           = $effReflex }
if (-not $effReflexSleep)                                  { $env:LARP_REFLEX_SLEEP     = '0' }
if (-not [string]::IsNullOrWhiteSpace($effTextureDetail))  { $env:LARP_TEXTURE_DETAIL   = $effTextureDetail }
# i5-13400F (6P+4E) + RTX 5060 (8 GB) Wave 9 tuning defaults:
# - SCA=0 (`title="0-11"`, all 6 P-cores for title) + LARP_FRAME_PRIORITY=highest (matches prio=2 title workers; preserved in relay_worker)
# - SUB=5 (keeps native Async Compute ON; pass -SubrenderWorkers 6 for A/B)
# - TRICKLE_COMPUTE=1 + TRICKLE_PAUSE_3D=0 (blob-only E-core compute PSO warming with internal 750ms 3D pacing, 0 extra VRAM)
# - PIN_DRIVER_ECORES=1 + auto DRIVER_ECORE_MASK (Rust defaults to upper 2 E-cores 0xc000 on 6P+4E; override via -DriverEcoreMask)
# - STRIPES=0 (4 KiB descriptor lock array fits in Raptor Cove 48 KiB L1d)
# - KeptMaxMb=512 + StreamBudgetMb=3648 + physical-VRAM-clamped card budget (override reserve via -CardPhysReserveMb)
# - SparseFastPending=1 + InlineCopyMaxKb=4096 (defaults when not already overridden in env)
# - LockfreeViews=1 + Layer 1/2/4 runtime switches ON by default (each toggleable via CLI for instant 1s A/B).
$env:LARP_SUBRENDER_WORKERS = [string]$SubrenderWorkers
if ($NoSubmitCoreAlone) {
    $env:LARP_SUBMIT_CORE_ALONE = '0'
} elseif (-not [string]::IsNullOrWhiteSpace($SubmitCoreAlone)) {
    if ($SubmitCoreAlone -in @('0', 'off', 'false')) {
        $env:LARP_SUBMIT_CORE_ALONE = '0'
    } else {
        $env:LARP_SUBMIT_CORE_ALONE = '1'
    }
} else {
    $env:LARP_SUBMIT_CORE_ALONE = '0'
}
if ($KeptMaxMb -gt 0) {
    $env:LARP_KEPT_MAX_MB = [string]$KeptMaxMb
}
if (-not [string]::IsNullOrWhiteSpace($CardPhysReserveMb)) {
    $env:LARP_CARD_PHYS_RESERVE_MB = $CardPhysReserveMb
}
$env:LARP_TRICKLE_COMPUTE      = if ($TrickleCompute -in @('0', 'off'))  { '0' } else { '1' }
$env:LARP_TRICKLE_PAUSE_3D     = if ($TricklePause3D -in @('0', 'off'))  { '0' } else { '1' }
$env:LARP_PIN_DRIVER_ECORES    = if ($PinDriverEcores -in @('0', 'off')) { '0' } else { '1' }
if (-not [string]::IsNullOrWhiteSpace($DriverEcoreMask)) {
    $env:LARP_DRIVER_ECORE_MASK = $DriverEcoreMask
}
$env:LARP_LOWPRIO_ECORES       = if ($LowPrioEcores -in @('0', 'off'))   { '0' } else { '1' }
$env:LARP_OPT_FAST_TABLE_BUILD = if ($FastTableBuild -in @('0', 'off'))  { '0' } else { '1' }
$env:LARP_OPT_FAST_MAKE_FROM   = if ($FastMakeFrom -in @('0', 'off'))    { '0' } else { '1' }
$env:LARP_OPT_LOCKFREE_VIEWS   = if ($LockfreeViews -in @('0', 'off'))   { '0' } else { '1' }
if (-not [string]::IsNullOrWhiteSpace($SparseFastPending)) {
    $env:LARP_OPT_SPARSE_FAST_PENDING = if ($SparseFastPending -in @('0', 'off')) { '0' } else { '1' }
} elseif ([string]::IsNullOrWhiteSpace($env:LARP_OPT_SPARSE_FAST_PENDING)) {
    $env:LARP_OPT_SPARSE_FAST_PENDING = '1'
}
if ($InlineCopyMaxKb -gt 0) {
    $env:LARP_INLINE_COPY_MAX_KB = [string]$InlineCopyMaxKb
} elseif ([string]::IsNullOrWhiteSpace($env:LARP_INLINE_COPY_MAX_KB)) {
    $env:LARP_INLINE_COPY_MAX_KB = '4096'
}
if (-not [string]::IsNullOrWhiteSpace($SkipEmptyLists)) {
    $env:LARP_OPT_SKIP_EMPTY_LISTS = if ($SkipEmptyLists -in @('0', 'off')) { '0' } else { '1' }
} elseif ([string]::IsNullOrWhiteSpace($env:LARP_OPT_SKIP_EMPTY_LISTS)) {
    $env:LARP_OPT_SKIP_EMPTY_LISTS = '1'
}
if (-not [string]::IsNullOrWhiteSpace($SkipUntouchedLists)) {
    $env:LARP_OPT_SKIP_UNTOUCHED_LISTS = if ($SkipUntouchedLists -in @('0', 'off')) { '0' } else { '1' }
} elseif ([string]::IsNullOrWhiteSpace($env:LARP_OPT_SKIP_UNTOUCHED_LISTS)) {
    $env:LARP_OPT_SKIP_UNTOUCHED_LISTS = '1'
}
if (-not [string]::IsNullOrWhiteSpace($StateDedup)) {
    $env:LARP_OPT_STATE_DEDUP = if ($StateDedup -in @('0', 'off')) { '0' } else { '1' }
} elseif ([string]::IsNullOrWhiteSpace($env:LARP_OPT_STATE_DEDUP)) {
    $env:LARP_OPT_STATE_DEDUP = '1'
}
if (-not [string]::IsNullOrWhiteSpace($ShadowCache)) {
    $env:LARP_OPT_SHADOW_CACHE = if ($ShadowCache -in @('0', 'off')) { '0' } else { '1' }
} elseif ([string]::IsNullOrWhiteSpace($env:LARP_OPT_SHADOW_CACHE)) {
    $env:LARP_OPT_SHADOW_CACHE = '1'
}
if (-not [string]::IsNullOrWhiteSpace($DrawFastpath)) {
    if ($DrawFastpath -in @('0', 'off')) {
        $env:LARP_OPT_DRAW_FASTPATH = '0'
    } else {
        $env:LARP_OPT_DRAW_FASTPATH = '1'
    }
}
if ($WaitSpinUs -gt 0) {
    $env:LARP_WAIT_SPIN_US = [string]$WaitSpinUs
}
$defaultFramePriority = if ($env:LARP_SUBMIT_CORE_ALONE -eq '0') { 'highest' } else { '' }
$effFramePriority = if (-not [string]::IsNullOrWhiteSpace($FramePriority)) { $FramePriority } else { $defaultFramePriority }
if (-not [string]::IsNullOrWhiteSpace($effFramePriority)) {
    $env:LARP_FRAME_PRIORITY = $effFramePriority
}
if (-not [string]::IsNullOrWhiteSpace($TitleCores)) {
    $env:LARP_TITLE_CORES = $TitleCores
}
if ($CpuProfile) {
    $env:LARP_CPU_PROFILE = '1'
}
if ($RipProfile) {
    $env:LARP_RIP_PROFILE = '1'
}
if ($CardTimes) {
    $env:LARP_CARD_TIMES = '1'
}

if ($Controls -eq 'mnk') {
    $env:LARP_CONTROLS            = 'mnk'
    $env:LARP_PROMPTS             = 'keys'
    $env:LARP_MOUSE_CAMERA        = 'direct'
    $env:LARP_KEYBOARD_DRIVING    = '1'
    $env:LARP_VEHICLE_AUTO_CENTER = '0'
} elseif ($Controls -eq 'pad') {
    $env:LARP_CONTROLS = 'pad'
}

# 2) Runtime DLL & shader-replace directories beside target\<profile>\rage-workshop-port.exe
$fsrDir     = Join-Path $profDir 'fsr'
$dlssDir    = Join-Path $profDir 'dlss'
$replaceDir = Join-Path $root 'target\shader-replace'
if (Test-Path -LiteralPath $fsrDir)     { $env:LARP_FSR_PATH       = $fsrDir }
if (Test-Path -LiteralPath $dlssDir)    { $env:LARP_DLSS_PATH      = $dlssDir; $env:LARP_STREAMLINE_DIR = $dlssDir }
if (Test-Path -LiteralPath $replaceDir) { $env:LARP_SHADER_REPLACE = $replaceDir }

# 3) Optional cache packing (consolidates loose shaders/pipelines without wiping existing cache)
if ($PackCache -and -not $DryRun) {
    Write-Host '==> Packing larp shader & pipeline caches (larp pack-cache)...' -ForegroundColor Cyan
    & $larpExe pack-cache
    if ($LASTEXITCODE -ne 0) {
        Write-Warning "larp pack-cache returned exit $LASTEXITCODE; continuing with loose fallback."
    }
}

# 4) Build exact larp CLI arguments
$cliArgs = @('run', $gameExe, '--console', $effConsole)
if ($effStreamBudget -gt 0) {
    $cliArgs += @('--stream-budget', "$effStreamBudget")
}
if ($CardBudgetMb -gt 0) {
    $cliArgs += @('--card-budget', "$CardBudgetMb")
}
$cliArgs += '--execute'
if ($TitleArgs.Count -gt 0) {
    $cliArgs += '--'
    foreach ($t in $TitleArgs) {
        if (-not [string]::IsNullOrWhiteSpace($t)) {
            $cliArgs += $t
        }
    }
}

$label = if ($Preset) { $Preset } else { 'CUSTOM' }

# Build concise A/B override tags for the log filename and startup banner (empty when defaults are unchanged).
$abTags = @()
if ($CardTimes)                                       { $abTags += 'ct' }
if ($CpuProfile)                                      { $abTags += 'cpuprof' }
if ($RipProfile)                                      { $abTags += 'rip' }
if ($DescriptorStripes -ne '0')                       { $abTags += ("stripes{0}" -f $DescriptorStripes) }
if ($env:LARP_SUBMIT_CORE_ALONE -ne '0')              { $abTags += 'sca1' }
if ($SubrenderWorkers -ne 5)                          { $abTags += ("sub{0}" -f $SubrenderWorkers) }
if ($PSBoundParameters.ContainsKey('StreamBudgetMb')) { $abTags += ("sb{0}" -f $effStreamBudget) }
if ($KeptMaxMb -ne 512)                               { $abTags += ("kept{0}" -f $KeptMaxMb) }
if (-not [string]::IsNullOrWhiteSpace($CardPhysReserveMb)) { $abTags += ("physres-{0}" -f ($CardPhysReserveMb -replace '[^a-zA-Z0-9_-]', '')) }
if ($env:LARP_TRICKLE_COMPUTE -ne '1')                { $abTags += 'tc0' }
if ($env:LARP_TRICKLE_PAUSE_3D -ne '0')               { $abTags += 'tp1' }
if ($env:LARP_PIN_DRIVER_ECORES -ne '1')              { $abTags += 'pindrv0' }
if (-not [string]::IsNullOrWhiteSpace($DriverEcoreMask)) { $abTags += ("drvmask-{0}" -f ($DriverEcoreMask -replace '[^a-zA-Z0-9_-]', '')) }
if ($env:LARP_LOWPRIO_ECORES -ne '1')                 { $abTags += 'lowp0' }
if ($env:LARP_OPT_FAST_TABLE_BUILD -ne '1')           { $abTags += 'ftb0' }
if ($env:LARP_OPT_FAST_MAKE_FROM -ne '1')             { $abTags += 'fmf0' }
if ($env:LARP_OPT_LOCKFREE_VIEWS -ne '1')             { $abTags += 'lfv0' }
if ($env:LARP_OPT_SPARSE_FAST_PENDING -ne '1')        { $abTags += 'sfp0' }
if ($env:LARP_INLINE_COPY_MAX_KB -ne '4096')          { $abTags += ("ic{0}" -f $env:LARP_INLINE_COPY_MAX_KB) }
if ($env:LARP_OPT_SKIP_EMPTY_LISTS -ne '1')           { $abTags += 'sel0' }
if ($env:LARP_OPT_SKIP_UNTOUCHED_LISTS -ne '1')       { $abTags += 'sul0' }
if ($env:LARP_OPT_STATE_DEDUP -ne '1')                { $abTags += 'sd0' }
if ($env:LARP_OPT_SHADOW_CACHE -ne '1')               { $abTags += 'sc0' }
if (-not [string]::IsNullOrWhiteSpace($DrawFastpath)) { $abTags += ("dfp{0}" -f $env:LARP_OPT_DRAW_FASTPATH) }
if ($WaitSpinUs -gt 0)                                { $abTags += ("spin{0}" -f $WaitSpinUs) }
if ($effFramePriority -ne $defaultFramePriority)      { $abTags += ("fprio-{0}" -f $effFramePriority) }
if (-not [string]::IsNullOrWhiteSpace($TitleCores))  { $abTags += ("tcores-{0}" -f ($TitleCores -replace '[^a-zA-Z0-9_-]', '')) }
$abSuffix = if ($abTags.Count -gt 0) { '-' + ($abTags -join '-') } else { '' }

if ($DryRun) {
    Write-Output ("DRY_RUN|BUILD=v1.2.4-rtx5060|PRESET={0}|CONSOLE={1}|RES={2}|BUDGET={3}|KEPT_MAX={4}|PHYSRES={5}|PROFILE={6}|VRS={7}|UP={8}|SCALE={9}|FG={10}|FGEN={11}|FGB={12}|REFLEX={13}|TEX={14}|CORES={15}|BG_ECORES={16}|SCA={17}|SUB={18}|HOSTMEM={19}|TEX_CACHE={20}|COPY_MEMO={21}|MESH_LS32={22}|STRIPES={23}|TC={24}|TP3D={25}|PINDRV={26}|DRVMASK={27}|LOWPRIO={28}|FTB={29}|FMF={30}|LFV={31}|SFP={32}|ICMAX={33}|SEL={34}|SUL={35}|SD={36}|SC={37}|CPUPROF={38}|RIP={39}|CT={40}|DFP={41}|SPIN={42}|FPRIO={43}|TCORES={44}|LOGTAG={45}|FSR_PATH={46}|DLSS_PATH={47}|ARGS={48}" -f `
        $label, $effConsole, $env:LARP_RESOLUTION, $effStreamBudget, $env:LARP_KEPT_MAX_MB, $env:LARP_CARD_PHYS_RESERVE_MB, $env:LARP_TITLE_PROFILE, $env:LARP_VRS, `
        $env:LARP_UPSCALER, $env:LARP_UPSCALER_SCALE, $env:LARP_FRAME_GENERATION, $env:LARP_FRAME_GENERATOR, `
        $env:LARP_FG_BACKEND, $env:LARP_REFLEX, $env:LARP_TEXTURE_DETAIL, $env:LARP_CORES, $env:LARP_BG_ECORES, `
        $env:LARP_SUBMIT_CORE_ALONE, $env:LARP_SUBRENDER_WORKERS, $env:LARP_HOSTMEM_LOG, $env:LARP_TEXTURE_AT_CACHE, $env:LARP_COPY_MEMO, `
        $env:LARP_MESH_LS32, $env:LARP_DESCRIPTOR_STRIPES, $env:LARP_TRICKLE_COMPUTE, $env:LARP_TRICKLE_PAUSE_3D, $env:LARP_PIN_DRIVER_ECORES, `
        $env:LARP_DRIVER_ECORE_MASK, $env:LARP_LOWPRIO_ECORES, $env:LARP_OPT_FAST_TABLE_BUILD, $env:LARP_OPT_FAST_MAKE_FROM, $env:LARP_OPT_LOCKFREE_VIEWS, `
        $env:LARP_OPT_SPARSE_FAST_PENDING, $env:LARP_INLINE_COPY_MAX_KB, $env:LARP_OPT_SKIP_EMPTY_LISTS, $env:LARP_OPT_SKIP_UNTOUCHED_LISTS, `
        $env:LARP_OPT_STATE_DEDUP, $env:LARP_OPT_SHADOW_CACHE, `
        $env:LARP_CPU_PROFILE, $env:LARP_RIP_PROFILE, $env:LARP_CARD_TIMES, $env:LARP_OPT_DRAW_FASTPATH, `
        $env:LARP_WAIT_SPIN_US, $env:LARP_FRAME_PRIORITY, $env:LARP_TITLE_CORES, $abSuffix, `
        $env:LARP_FSR_PATH, $env:LARP_DLSS_PATH, ($cliArgs -join ' '))
    exit 0
}

Write-Host ("Launching larp v1.2.4-rtx5060 [{0}{1}] (RTX 5060 8GB + i5-13400F 6P+4E): {2} {3}" -f $label, $abSuffix, $larpExe, ($cliArgs -join ' ')) -ForegroundColor Green
if ($abTags.Count -gt 0) {
    Write-Host ("A/B overrides: {0} (SCA={1} SUB={2} STRIPES={3} KEPT={4} PHYSRES={5} TC={6} TP3D={7} PINDRV={8} DRVMASK={9} LOWPRIO={10} FTB={11} FMF={12} LFV={13} SFP={14} ICMAX={15} SEL={16} SUL={17} SD={18} SC={19} DFP={20} SPIN={21} FPRIO={22} TCORES={23} CPUPROF={24} RIP={25} CT={26})" -f `
        ($abTags -join ', '), $env:LARP_SUBMIT_CORE_ALONE, $env:LARP_SUBRENDER_WORKERS, $env:LARP_DESCRIPTOR_STRIPES, `
        $env:LARP_KEPT_MAX_MB, $env:LARP_CARD_PHYS_RESERVE_MB, $env:LARP_TRICKLE_COMPUTE, $env:LARP_TRICKLE_PAUSE_3D, $env:LARP_PIN_DRIVER_ECORES, $env:LARP_DRIVER_ECORE_MASK, $env:LARP_LOWPRIO_ECORES, `
        $env:LARP_OPT_FAST_TABLE_BUILD, $env:LARP_OPT_FAST_MAKE_FROM, $env:LARP_OPT_LOCKFREE_VIEWS, $env:LARP_OPT_SPARSE_FAST_PENDING, `
        $env:LARP_INLINE_COPY_MAX_KB, $env:LARP_OPT_SKIP_EMPTY_LISTS, $env:LARP_OPT_SKIP_UNTOUCHED_LISTS, $env:LARP_OPT_STATE_DEDUP, $env:LARP_OPT_SHADOW_CACHE, `
        $env:LARP_OPT_DRAW_FASTPATH, $env:LARP_WAIT_SPIN_US, `
        $env:LARP_FRAME_PRIORITY, $env:LARP_TITLE_CORES, $env:LARP_CPU_PROFILE, $env:LARP_RIP_PROFILE, $env:LARP_CARD_TIMES) -ForegroundColor Yellow
}
Write-Host 'In-game hotkeys: F10 = Settings, F9 = Overlay, F7 = 1st-Person, Alt+Enter = Fullscreen' -ForegroundColor DarkCyan

$ErrorActionPreference = 'Continue'
if ($NoLogFile) {
    & $larpExe @cliArgs
    exit $LASTEXITCODE
}

$logDir = Join-Path $root 'logs'
New-Item -ItemType Directory -Force -Path $logDir | Out-Null
$logFile = Join-Path $logDir ("larp-{0}{1}-{2:yyyyMMdd-HHmmss}.log" -f $label.ToLowerInvariant(), $abSuffix, (Get-Date))
Write-Host ("Log: {0}" -f $logFile) -ForegroundColor DarkGray
& $larpExe @cliArgs 2>&1 | Tee-Object -FilePath $logFile
exit $LASTEXITCODE
