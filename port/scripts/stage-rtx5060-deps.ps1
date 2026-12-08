# Stages runtime DLL dependencies beside larp.exe for RTX 5060 + i5-13400F:
#   - target\<profile>\D3D12\  : Microsoft Direct3D 12 Agility SDK 1.621.0 (D3D12Core.dll, d3d12SDKLayers.dll)
#   - target\<profile>\fsr\    : AMD FidelityFX SDK v2.4.0 (loader, upscaler, framegeneration)
#   - target\<profile>\dlss\   : NVIDIA DLSS + Streamline runtime (nvngx_dlss*, sl.*)
#
# Read-only on external source directories; verifies every staged DLL is present and non-empty.
param(
    [string[]]$Profiles = @('release', 'fast'),
    [string]$AgilityVersion = '1.621.0',
    [string]$FsrSource = 'D:\work\ScarlettPort\engine\target\release\fidelityfx',
    [string]$DlssSource = ''
)
$ErrorActionPreference = 'Stop'
$ProgressPreference = 'SilentlyContinue'
[Net.ServicePointManager]::SecurityProtocol = [Net.ServicePointManager]::SecurityProtocol -bor [Net.SecurityProtocolType]::Tls12

$root = Split-Path -Parent $PSScriptRoot
if ([string]::IsNullOrWhiteSpace($DlssSource)) {
    $DlssSource = Join-Path $env:LOCALAPPDATA 'scarlett\nvidia-sdk\Streamline\bin\x64'
}

# 1) Fetch/cache official NuGet Microsoft.Direct3D.D3D12 Agility SDK
$cacheDir = Join-Path $root ("target\deps-cache\d3d12-{0}" -f $AgilityVersion)
$agilityDlls = @('D3D12Core.dll', 'd3d12SDKLayers.dll')
$needAgility = $false
foreach ($dll in $agilityDlls) {
    $p = Join-Path $cacheDir $dll
    if (-not (Test-Path -LiteralPath $p) -or (Get-Item -LiteralPath $p).Length -eq 0) {
        $needAgility = $true
        break
    }
}

if ($needAgility) {
    New-Item -ItemType Directory -Force -Path $cacheDir | Out-Null
    $verLower = $AgilityVersion.ToLowerInvariant()
    $url = "https://api.nuget.org/v3-flatcontainer/microsoft.direct3d.d3d12/$verLower/microsoft.direct3d.d3d12.$verLower.nupkg"
    $nupkg = Join-Path $cacheDir "d3d12-$verLower.zip"
    Write-Host ("Fetching NuGet Microsoft.Direct3D.D3D12 {0}..." -f $AgilityVersion) -ForegroundColor Cyan
    if (Get-Command curl.exe -ErrorAction SilentlyContinue) {
        & curl.exe --location --fail --silent --show-error --output $nupkg $url
        if ($LASTEXITCODE -ne 0) {
            Remove-Item -LiteralPath $nupkg -Force -ErrorAction SilentlyContinue
            throw "Failed to download $url (curl exit $LASTEXITCODE)"
        }
    } else {
        Invoke-WebRequest -Uri $url -OutFile $nupkg -UseBasicParsing
    }

    Add-Type -AssemblyName System.IO.Compression.FileSystem
    $zip = [System.IO.Compression.ZipFile]::OpenRead($nupkg)
    try {
        foreach ($dll in $agilityDlls) {
            $entryName = "build/native/bin/x64/$dll"
            $entry = $zip.Entries | Where-Object { $_.FullName -ieq $entryName } | Select-Object -First 1
            if (-not $entry) {
                throw "NuGet package missing expected entry: $entryName"
            }
            $dest = Join-Path $cacheDir $dll
            [System.IO.Compression.ZipFileExtensions]::ExtractToFile($entry, $dest, $true)
        }
    } finally {
        $zip.Dispose()
        Remove-Item -LiteralPath $nupkg -Force -ErrorAction SilentlyContinue
    }
}

$coreVer = (Get-Item -LiteralPath (Join-Path $cacheDir 'D3D12Core.dll')).VersionInfo.FileVersion
Write-Host ("Agility SDK cached: D3D12Core.dll version {0}" -f $coreVer) -ForegroundColor Green

# 2) Verify AMD FidelityFX v2.4.0 source DLLs
$fsrDlls = @(
    'amd_fidelityfx_loader_dx12.dll',
    'amd_fidelityfx_upscaler_dx12.dll',
    'amd_fidelityfx_framegeneration_dx12.dll'
)
foreach ($dll in $fsrDlls) {
    $src = Join-Path $FsrSource $dll
    if (-not (Test-Path -LiteralPath $src) -or (Get-Item -LiteralPath $src).Length -eq 0) {
        throw "Missing AMD FidelityFX DLL: $src"
    }
}

# 3) Verify NVIDIA Streamline / DLSS source DLLs
$dlssDlls = @(
    'nvngx_dlss.dll',
    'nvngx_dlssg.dll',
    'sl.interposer.dll',
    'sl.common.dll',
    'sl.dlss.dll',
    'sl.dlss_g.dll',
    'sl.pcl.dll',
    'sl.reflex.dll'
)
foreach ($dll in $dlssDlls) {
    $src = Join-Path $DlssSource $dll
    if (-not (Test-Path -LiteralPath $src) -or (Get-Item -LiteralPath $src).Length -eq 0) {
        throw "Missing NVIDIA Streamline/DLSS DLL: $src"
    }
}

# 4) Stage into each requested profile directory
function Copy-IfNeeded([string]$Src, [string]$Dst) {
    $srcItem = Get-Item -LiteralPath $Src
    if (Test-Path -LiteralPath $Dst) {
        $dstItem = Get-Item -LiteralPath $Dst
        if ($dstItem.Length -eq $srcItem.Length -and $dstItem.LastWriteTimeUtc -eq $srcItem.LastWriteTimeUtc) {
            return
        }
    }
    Copy-Item -LiteralPath $Src -Destination $Dst -Force
}

$expandedProfiles = @($Profiles | ForEach-Object { $_ -split ',' } | ForEach-Object { $_.Trim() } | Where-Object { -not [string]::IsNullOrWhiteSpace($_) })
foreach ($prof in $expandedProfiles) {
    $profDir = Join-Path $root ("target\{0}" -f $prof)
    $d3dDir  = Join-Path $profDir 'D3D12'
    $fsrDir  = Join-Path $profDir 'fsr'
    $dlssDir = Join-Path $profDir 'dlss'
    New-Item -ItemType Directory -Force -Path $d3dDir, $fsrDir, $dlssDir | Out-Null

    foreach ($dll in $agilityDlls) {
        $dst = Join-Path $d3dDir $dll
        Copy-IfNeeded (Join-Path $cacheDir $dll) $dst
        if ((Get-Item -LiteralPath $dst).Length -le 0) { throw "Empty staged file: $dst" }
    }
    foreach ($dll in $fsrDlls) {
        $dst = Join-Path $fsrDir $dll
        Copy-IfNeeded (Join-Path $FsrSource $dll) $dst
        if ((Get-Item -LiteralPath $dst).Length -le 0) { throw "Empty staged file: $dst" }
    }
    $fsrLic = Join-Path $FsrSource 'amd-fidelityfx-license.md'
    if (Test-Path -LiteralPath $fsrLic) {
        Copy-IfNeeded $fsrLic (Join-Path $fsrDir 'amd-fidelityfx-license.md')
    }
    foreach ($dll in $dlssDlls) {
        $dst = Join-Path $dlssDir $dll
        Copy-IfNeeded (Join-Path $DlssSource $dll) $dst
        if ((Get-Item -LiteralPath $dst).Length -le 0) { throw "Empty staged file: $dst" }
    }

    Write-Host ("Staged target\{0}: D3D12 ({1}), fsr ({2}), dlss ({3})" -f $prof, $agilityDlls.Count, $fsrDlls.Count, $dlssDlls.Count) -ForegroundColor Green
}

Write-Host 'All RTX 5060 runtime DLL dependencies staged and verified.' -ForegroundColor Cyan
exit 0
