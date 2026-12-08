# Builds rage-workshop-port.exe with Fat-LTO, codegen-units=1, -C target-cpu=native, -enable-dfa-jump-thread,
# and optional PGO (-PgoProfile / -UsePgo), then stages Agility SDK 1.621.0 + FSR + DLSS DLLs
# and verifies Agility SDK PE exports (D3D12SDKVersion, D3D12SDKPath).
#
# Usage:
#   .\scripts\build-release-rtx5060.ps1
#   .\scripts\build-release-rtx5060.ps1 -UsePgo
#   .\scripts\build-release-rtx5060.ps1 -PgoProfile D:\work\larp\target\pgo-data\merged.profdata
#   .\scripts\build-release-rtx5060.ps1 -PortableOut D:\work\larp\target\dist\larp-v1.2.4-friend-pack\rage-workshop-port.exe
#   .\scripts\build-release-rtx5060.ps1 -PortableOnly
#   .\scripts\build-release-rtx5060.ps1 -VerifyOnly
param(
    [string]$TargetCpu = 'native',
    [string]$LarpBuild = 'v1.2.4-rtx5060',
    [int]$DxcJobs = 12,
    [switch]$UsePgo,
    [string]$PgoProfile = '',
    [switch]$NoDfaJumpThread,
    [switch]$SkipStage,
    [switch]$VerifyOnly,
    [string]$TargetDir = '',
    [string]$PortableOut = '',
    [switch]$PortableOnly,
    [switch]$AllowNonNativeInDefaultTarget
)
$ErrorActionPreference = 'Stop'

# Guardrail: prevent accidentally overwriting target\release\rage-workshop-port.exe with a portable/non-native binary.
if ([string]::IsNullOrWhiteSpace($TargetDir) -and -not $PortableOnly -and $TargetCpu -ne 'native' -and -not $AllowNonNativeInDefaultTarget) {
    throw "REFUSED: Non-native TargetCpu ('$TargetCpu') cannot target default target\release\rage-workshop-port.exe without -TargetDir, -PortableOut, -PortableOnly, or -AllowNonNativeInDefaultTarget."
}

$root = Split-Path -Parent $PSScriptRoot
$defaultExePath = if ([string]::IsNullOrWhiteSpace($TargetDir)) {
    Join-Path $root 'target\release\rage-workshop-port.exe'
} else {
    Join-Path $TargetDir 'release\rage-workshop-port.exe'
}
$portableTargetDir = if ($PortableOnly -and -not [string]::IsNullOrWhiteSpace($TargetDir)) {
    $TargetDir
} else {
    Join-Path $root 'target\portable-release'
}
$portableExePath = Join-Path $portableTargetDir 'release\rage-workshop-port.exe'
$effPortableOut = if (-not [string]::IsNullOrWhiteSpace($PortableOut)) {
    $PortableOut
} elseif ($PortableOnly) {
    Join-Path $root 'target\dist\larp-v1.2.4-friend-pack\rage-workshop-port.exe'
} else {
    ''
}
$stageScript = Join-Path $PSScriptRoot 'stage-rtx5060-deps.ps1'

function Test-AgilityExports([string]$BinaryPath) {
    if (-not (Test-Path -LiteralPath $BinaryPath)) {
        throw "Binary not found: $BinaryPath"
    }
    $bytes = [System.IO.File]::ReadAllBytes($BinaryPath)
    if ($bytes.Length -lt 0x100 -or $bytes[0] -ne 0x4D -or $bytes[1] -ne 0x5A) {
        throw "Not a valid PE binary: $BinaryPath"
    }
    $peOff = [BitConverter]::ToInt32($bytes, 0x3C)
    if ([System.Text.Encoding]::ASCII.GetString($bytes, $peOff, 4) -ne "PE`0`0") {
        throw "Missing PE signature in $BinaryPath"
    }
    $numSections = [BitConverter]::ToUInt16($bytes, $peOff + 6)
    $optSize = [BitConverter]::ToUInt16($bytes, $peOff + 20)
    $optOff = $peOff + 24
    $magic = [BitConverter]::ToUInt16($bytes, $optOff)
    if ($magic -ne 0x20B) {
        throw "Expected PE32+ (0x20B), got 0x$($magic.ToString('X'))"
    }
    $secTableOff = $optOff + $optSize
    $sections = for ($i = 0; $i -lt $numSections; $i++) {
        $s = $secTableOff + ($i * 40)
        [pscustomobject]@{
            VA   = [BitConverter]::ToUInt32($bytes, $s + 12)
            Size = [Math]::Max([BitConverter]::ToUInt32($bytes, $s + 8), [BitConverter]::ToUInt32($bytes, $s + 16))
            Raw  = [BitConverter]::ToUInt32($bytes, $s + 20)
        }
    }
    $rvaToOff = {
        param([uint32]$rva)
        foreach ($sec in $sections) {
            if ($rva -ge $sec.VA -and $rva -lt ($sec.VA + $sec.Size)) {
                return [int]($rva - $sec.VA + $sec.Raw)
            }
        }
        return -1
    }
    $expRva = [BitConverter]::ToUInt32($bytes, $optOff + 112)
    if ($expRva -eq 0) {
        throw "PE export directory is empty (missing D3D12SDKVersion / D3D12SDKPath)"
    }
    $expOff = & $rvaToOff $expRva
    $numNames = [BitConverter]::ToUInt32($bytes, $expOff + 24)
    $funcsOff = & $rvaToOff ([BitConverter]::ToUInt32($bytes, $expOff + 28))
    $namesOff = & $rvaToOff ([BitConverter]::ToUInt32($bytes, $expOff + 32))
    $ordsOff  = & $rvaToOff ([BitConverter]::ToUInt32($bytes, $expOff + 36))

    $found = @{}
    for ($i = 0; $i -lt $numNames; $i++) {
        $nOff = & $rvaToOff ([BitConverter]::ToUInt32($bytes, $namesOff + 4 * $i))
        $end = $nOff
        while ($end -lt $bytes.Length -and $bytes[$end] -ne 0) { $end++ }
        $name = [System.Text.Encoding]::ASCII.GetString($bytes, $nOff, $end - $nOff)
        if ($name -eq 'D3D12SDKVersion' -or $name -eq 'D3D12SDKPath') {
            $ord = [BitConverter]::ToUInt16($bytes, $ordsOff + 2 * $i)
            $symRva = [BitConverter]::ToUInt32($bytes, $funcsOff + 4 * $ord)
            $found[$name] = $symRva
        }
    }
    if (-not $found.ContainsKey('D3D12SDKVersion') -or -not $found.ContainsKey('D3D12SDKPath')) {
        throw "Missing Agility SDK exports (found: $($found.Keys -join ', '))"
    }
    $verOff = & $rvaToOff $found['D3D12SDKVersion']
    $sdkVer = [BitConverter]::ToUInt32($bytes, $verOff)
    $item = Get-Item -LiteralPath $BinaryPath
    Write-Host ("Verified Agility SDK exports: D3D12SDKVersion={0} (RVA 0x{1:X}), D3D12SDKPath (RVA 0x{2:X})" -f $sdkVer, $found['D3D12SDKVersion'], $found['D3D12SDKPath']) -ForegroundColor Green
    Write-Host ("Binary: {0} ({1:N0} bytes, {2:yyyy-MM-dd HH:mm:ss})" -f $item.FullName, $item.Length, $item.LastWriteTime) -ForegroundColor Cyan
}

function Invoke-LarpCargoBuild {
    param(
        [Parameter(Mandatory = $true)][string]$Cpu,
        [string]$OutTargetDir = '',
        [string]$BuildLabel = '',
        [string]$DxcJobsStr = '12',
        [string]$ResolvedPgoPath = '',
        [string]$PgoSummary = 'off',
        [bool]$DisableDfaJumpThread = $false
    )

    $flags = @("-C target-cpu=$Cpu")
    if (-not $DisableDfaJumpThread) {
        $flags += '-C llvm-args=-enable-dfa-jump-thread'
    }
    if (-not [string]::IsNullOrWhiteSpace($ResolvedPgoPath)) {
        $flags += "-Cprofile-use=$ResolvedPgoPath"
    }

    $rustflags = $flags -join ' '
    $displayTargetDir = if ([string]::IsNullOrWhiteSpace($OutTargetDir)) { Join-Path $root 'target' } else { $OutTargetDir }
    $cargoArgs = @('build', '--release', '--locked', '-p', 'larp')
    if (-not [string]::IsNullOrWhiteSpace($OutTargetDir)) {
        $cargoArgs += @('--target-dir', $OutTargetDir)
    }

    Write-Host ("==> Building larp [{0}] (release, Fat-LTO, codegen-units=1, --locked, no diagnostics, DXC_JOBS={1}, PGO={2})..." -f $BuildLabel, $DxcJobsStr, $PgoSummary) -ForegroundColor Cyan
    Write-Host ("    TARGET_CPU={0} TARGET_DIR={1}" -f $Cpu, $displayTargetDir) -ForegroundColor Yellow
    Write-Host ("    RUSTFLAGS={0}" -f $rustflags) -ForegroundColor DarkGray

    $prevRustflags = $env:RUSTFLAGS
    $prevLarpBuild = $env:LARP_BUILD
    $prevDxcJobs   = $env:LARP_DXC_JOBS
    $env:RUSTFLAGS     = $rustflags
    $env:LARP_BUILD    = $BuildLabel
    $env:LARP_DXC_JOBS = $DxcJobsStr
    Push-Location $root
    try {
        $sw = [System.Diagnostics.Stopwatch]::StartNew()
        & cargo @cargoArgs
        $code = $LASTEXITCODE
        $sw.Stop()
        if ($code -ne 0) {
            throw ("cargo {0} failed (exit {1})." -f ($cargoArgs -join ' '), $code)
        }
        Write-Host ("Build succeeded in {0:N1}s (TARGET_CPU={1}, TARGET_DIR={2})." -f $sw.Elapsed.TotalSeconds, $Cpu, $displayTargetDir) -ForegroundColor Green
    } finally {
        Pop-Location
        if ($null -eq $prevRustflags) {
            Remove-Item Env:RUSTFLAGS -ErrorAction SilentlyContinue
        } else {
            $env:RUSTFLAGS = $prevRustflags
        }
        if ($null -eq $prevLarpBuild) {
            Remove-Item Env:LARP_BUILD -ErrorAction SilentlyContinue
        } else {
            $env:LARP_BUILD = $prevLarpBuild
        }
        if ($null -eq $prevDxcJobs) {
            Remove-Item Env:LARP_DXC_JOBS -ErrorAction SilentlyContinue
        } else {
            $env:LARP_DXC_JOBS = $prevDxcJobs
        }
    }
}

if (-not $VerifyOnly) {
    $running = @(Get-Process -Name 'larp*','rage-workshop-port*' -ErrorAction SilentlyContinue)
    if ($running.Count -gt 0) {
        $pids = ($running | ForEach-Object { $_.Id }) -join ', '
        throw "ABORT: Running port process(es) detected (PID: $pids). Close them before building."
    }

    if ($UsePgo -and [string]::IsNullOrWhiteSpace($PgoProfile)) {
        $PgoProfile = Join-Path $root 'target\pgo-data\merged.profdata'
    }
    $resolvedPgo = ''
    $pgoLabel = 'off'
    if (-not [string]::IsNullOrWhiteSpace($PgoProfile)) {
        if (-not (Test-Path -LiteralPath $PgoProfile)) {
            throw "PGO profile not found: $PgoProfile (run .\scripts\pgo-rtx5060.ps1 first)."
        }
        $resolvedPgo = (Resolve-Path -LiteralPath $PgoProfile).Path
        $pgoLabel = "$resolvedPgo ($((Get-Item -LiteralPath $resolvedPgo).Length) B)"
    }

    $effLarpBuild = if (-not $PSBoundParameters.ContainsKey('LarpBuild') -and -not [string]::IsNullOrWhiteSpace($env:LARP_BUILD)) { $env:LARP_BUILD } else { $LarpBuild }
    $effDxcJobs = if (-not $PSBoundParameters.ContainsKey('DxcJobs') -and -not [string]::IsNullOrWhiteSpace($env:LARP_DXC_JOBS)) { $env:LARP_DXC_JOBS } else { [string]$DxcJobs }

    if (-not $PortableOnly) {
        Invoke-LarpCargoBuild -Cpu $TargetCpu -OutTargetDir $TargetDir -BuildLabel $effLarpBuild -DxcJobsStr $effDxcJobs `
            -ResolvedPgoPath $resolvedPgo -PgoSummary $pgoLabel -DisableDfaJumpThread ([bool]$NoDfaJumpThread)

        if (-not $SkipStage -and [string]::IsNullOrWhiteSpace($TargetDir) -and (Test-Path -LiteralPath $stageScript)) {
            & $stageScript -Profiles @('release')
            if ($LASTEXITCODE -ne 0) {
                throw "stage-rtx5060-deps.ps1 failed (exit $LASTEXITCODE)."
            }
        }
    }

    if ($PortableOnly -or -not [string]::IsNullOrWhiteSpace($effPortableOut)) {
        Invoke-LarpCargoBuild -Cpu 'x86-64-v3' -OutTargetDir $portableTargetDir -BuildLabel $effLarpBuild -DxcJobsStr $effDxcJobs `
            -ResolvedPgoPath $resolvedPgo -PgoSummary $pgoLabel -DisableDfaJumpThread ([bool]$NoDfaJumpThread)

        Write-Host ("==> Verifying Agility SDK exports on portable build {0}..." -f $portableExePath) -ForegroundColor Cyan
        Test-AgilityExports $portableExePath

        if (-not [string]::IsNullOrWhiteSpace($effPortableOut)) {
            $dstFull = [System.IO.Path]::GetFullPath($effPortableOut)
            $srcFull = [System.IO.Path]::GetFullPath($portableExePath)
            if ($dstFull -ne $srcFull) {
                $dstDir = Split-Path -Parent $dstFull
                if (-not [string]::IsNullOrWhiteSpace($dstDir)) {
                    New-Item -ItemType Directory -Force -Path $dstDir | Out-Null
                }
                Copy-Item -LiteralPath $portableExePath -Destination $dstFull -Force
                Write-Host ("Copied portable x86-64-v3 binary -> {0}" -f $dstFull) -ForegroundColor Green
            }
        }
    }
}

if (-not $PortableOnly) {
    Write-Host ("==> Verifying Agility SDK exports on {0}..." -f $defaultExePath) -ForegroundColor Cyan
    Test-AgilityExports $defaultExePath
}

if ($PortableOnly -or -not [string]::IsNullOrWhiteSpace($effPortableOut)) {
    if ($VerifyOnly -and (Test-Path -LiteralPath $portableExePath)) {
        Write-Host ("==> Verifying Agility SDK exports on portable build {0}..." -f $portableExePath) -ForegroundColor Cyan
        Test-AgilityExports $portableExePath
    }
    if (-not [string]::IsNullOrWhiteSpace($effPortableOut)) {
        Write-Host ("==> Verifying Agility SDK exports on portable output {0}..." -f $effPortableOut) -ForegroundColor Cyan
        Test-AgilityExports $effPortableOut
    }
}

$replaceDir = Join-Path $root 'target\shader-replace'
if (Test-Path -LiteralPath $replaceDir) {
    $dxilCount = @(Get-ChildItem -LiteralPath $replaceDir -Filter '*.dxil' -ErrorAction SilentlyContinue).Count
    Write-Host ("Verified target\shader-replace\: {0} compiled .dxil files" -f $dxilCount) -ForegroundColor Green
} else {
    Write-Warning "target\shader-replace\ not found yet (created automatically on first build)."
}

exit 0
