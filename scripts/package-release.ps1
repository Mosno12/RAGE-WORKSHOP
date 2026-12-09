param(
    [string]$Version = "v1.3.0",
    [string]$PortRoot = "",
    [string]$PortExePath = "",
    [string]$OutDir = "D:\work\rage-workshop\dist-release"
)

$ErrorActionPreference = "Stop"

if ([string]::IsNullOrWhiteSpace($PortRoot)) {
    $LocalPort = Join-Path (Split-Path -Parent $PSScriptRoot) "port"
    if (Test-Path -LiteralPath (Join-Path $LocalPort "target\release\rage-workshop-port.exe")) {
        $PortRoot = $LocalPort
    } else {
        $PortRoot = "D:\work\larp"
    }
}

$LauncherExe = "D:\work\rage-workshop\src-tauri\target\release\rage-workshop.exe"
$PortExe = if (-not [string]::IsNullOrWhiteSpace($PortExePath)) {
    $PortExePath
} elseif (Test-Path -LiteralPath (Join-Path $PortRoot "target\portable-release\release\rage-workshop-port.exe")) {
    Join-Path $PortRoot "target\portable-release\release\rage-workshop-port.exe"
} else {
    Join-Path $PortRoot "target\release\rage-workshop-port.exe"
}

if (-not (Test-Path -LiteralPath $LauncherExe)) {
    throw "Launcher release binary not found: $LauncherExe. Run 'npx tauri build --no-bundle' first."
}
if (-not (Test-Path -LiteralPath $PortExe)) {
    throw "Port release binary not found: $PortExe. Build rage-workshop-port.exe in $PortRoot first."
}

# Locate companion runtime directories (D3D12, dlss, fsr, shader-replace, shader-replace-fast, controls.ini)
$ReleaseDir = Join-Path $PortRoot "target\release"
$TargetDir = Join-Path $PortRoot "target"
$FriendDir = Join-Path $PortRoot "target\dist\larp-v1.2.4-friend-pack"

function Resolve-Companion([string]$Name) {
    $c1 = Join-Path $ReleaseDir $Name
    if (Test-Path -LiteralPath $c1) { return $c1 }
    $c2 = Join-Path $TargetDir $Name
    if (Test-Path -LiteralPath $c2) { return $c2 }
    $c3 = Join-Path $FriendDir $Name
    if (Test-Path -LiteralPath $c3) { return $c3 }
    return $null
}

$D3D12Dir = Resolve-Companion "D3D12"
$DlssDir = Resolve-Companion "dlss"
$FsrDir = Resolve-Companion "fsr"
$ShaderReplaceDir = Resolve-Companion "shader-replace"
$ShaderReplaceFastDir = Resolve-Companion "shader-replace-fast"
$ControlsIni = Resolve-Companion "controls.ini"

New-Item -ItemType Directory -Path $OutDir -Force | Out-Null

# 1. Copy standalone launcher binary for self-update & direct download
$OutLauncher = Join-Path $OutDir "rage-workshop-launcher.exe"
Copy-Item -LiteralPath $LauncherExe -Destination $OutLauncher -Force

function New-ZipFromDir([string]$SourceDir, [string]$ZipPath) {
    if (Test-Path -LiteralPath $ZipPath) { Remove-Item -LiteralPath $ZipPath -Force }
    python -c "import os, zipfile, sys; src, dst = sys.argv[1], sys.argv[2]; zf = zipfile.ZipFile(dst, 'w', zipfile.ZIP_DEFLATED, compresslevel=6); [zf.write(os.path.join(r, f), os.path.relpath(os.path.join(r, f), src).replace(os.sep, '/')) for r, _, fs in os.walk(src) for f in fs]; zf.close()" $SourceDir $ZipPath
    if ($LASTEXITCODE -ne 0) { throw "Python zip creation failed for $ZipPath" }
}

$StageRoot = Join-Path $env:TEMP ("rw-release-stage-" + [guid]::NewGuid().ToString("N"))
$FullStage = Join-Path $StageRoot "full"
$UpdateStage = Join-Path $StageRoot "update"

try {
    # 2. Stage FULL package (first install: bin/rage-workshop-port.exe + DLLs + DLSS/FSR + shader-replace + shader-replace-fast + controls.ini)
    New-Item -ItemType Directory -Path (Join-Path $FullStage "bin") -Force | Out-Null
    Copy-Item -LiteralPath $PortExe -Destination (Join-Path $FullStage "bin\rage-workshop-port.exe") -Force
    if ($D3D12Dir) { Copy-Item -LiteralPath $D3D12Dir -Destination (Join-Path $FullStage "bin\D3D12") -Recurse -Force }
    if ($DlssDir) { Copy-Item -LiteralPath $DlssDir -Destination (Join-Path $FullStage "bin\dlss") -Recurse -Force }
    if ($FsrDir) { Copy-Item -LiteralPath $FsrDir -Destination (Join-Path $FullStage "bin\fsr") -Recurse -Force }
    if ($ShaderReplaceDir) { Copy-Item -LiteralPath $ShaderReplaceDir -Destination (Join-Path $FullStage "bin\shader-replace") -Recurse -Force }
    if ($ShaderReplaceFastDir) { Copy-Item -LiteralPath $ShaderReplaceFastDir -Destination (Join-Path $FullStage "bin\shader-replace-fast") -Recurse -Force }
    if ($ControlsIni) { Copy-Item -LiteralPath $ControlsIni -Destination (Join-Path $FullStage "controls.ini") -Force }

    $OutFullZip = Join-Path $OutDir ("rage-workshop-port-" + $Version + "-windows-FULL.zip")
    New-ZipFromDir $FullStage $OutFullZip

    # 3. Stage UPDATE package (lightweight patch: bin/rage-workshop-port.exe + bin/D3D12 Agility 1.621.0 + bin/shader-replace + bin/shader-replace-fast)
    New-Item -ItemType Directory -Path (Join-Path $UpdateStage "bin") -Force | Out-Null
    Copy-Item -LiteralPath $PortExe -Destination (Join-Path $UpdateStage "bin\rage-workshop-port.exe") -Force
    if ($D3D12Dir) { Copy-Item -LiteralPath $D3D12Dir -Destination (Join-Path $UpdateStage "bin\D3D12") -Recurse -Force }
    if ($ShaderReplaceDir) { Copy-Item -LiteralPath $ShaderReplaceDir -Destination (Join-Path $UpdateStage "bin\shader-replace") -Recurse -Force }
    if ($ShaderReplaceFastDir) { Copy-Item -LiteralPath $ShaderReplaceFastDir -Destination (Join-Path $UpdateStage "bin\shader-replace-fast") -Recurse -Force }

    $OutUpdateZip = Join-Path $OutDir ("rage-workshop-port-" + $Version + "-windows-UPDATE.zip")
    New-ZipFromDir $UpdateStage $OutUpdateZip

    # 4. Generate SHA256SUMS.txt
    $Artifacts = @($OutLauncher, $OutFullZip, $OutUpdateZip)
    $Lines = foreach ($f in $Artifacts) {
        $hash = (Get-FileHash -LiteralPath $f -Algorithm SHA256).Hash.ToLowerInvariant()
        "$hash  $(Split-Path -Leaf $f)"
    }
    $OutSha = Join-Path $OutDir "SHA256SUMS.txt"
    [System.IO.File]::WriteAllText($OutSha, ($Lines -join "`n") + "`n", [System.Text.UTF8Encoding]::new($false))

    Write-Output "=== Release $Version packaged cleanly in $OutDir (PortExe=$PortExe) ==="
    foreach ($f in @($OutLauncher, $OutFullZip, $OutUpdateZip, $OutSha)) {
        $item = Get-Item -LiteralPath $f
        Write-Output ("  " + $item.Name + "  (" + [math]::Round($item.Length / 1MB, 2) + " MB)")
    }
} finally {
    if (Test-Path -LiteralPath $StageRoot) {
        Remove-Item -LiteralPath $StageRoot -Recurse -Force -ErrorAction SilentlyContinue
    }
}
