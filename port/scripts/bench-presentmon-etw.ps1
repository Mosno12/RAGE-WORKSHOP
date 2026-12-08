# Zero-overhead PresentMon v2.6.1 + optional WPT (wpr.exe / xperf.exe) ETW benchmark harness
# for rage-workshop-port.exe (Windows PowerShell 5.1 compatible).
#
# Usage examples:
#   .\scripts\bench-presentmon-etw.ps1 -Label baseline -DurationSec 60 -DelaySec 15
#   .\scripts\bench-presentmon-etw.ps1 -Label pgo-v23 -DurationSec 60 -DelaySec 15 -WithEtw
#   .\scripts\bench-presentmon-etw.ps1 -AnalyzeCsv D:\work\larp\logs\bench\run.presentmon.csv
#   .\scripts\bench-presentmon-etw.ps1 -DryRun -WithEtw
param(
    [ValidateRange(1, 86400)]
    [int]$DurationSec = 60,
    [ValidateRange(0, 3600)]
    [int]$DelaySec = 15,
    [string]$ProcessName = 'rage-workshop-port.exe',
    [string]$Label = 'run',
    [switch]$WithEtw,
    [string]$OutputDir = '',
    [string]$PresentMonPath = '',
    [string]$LogPath = '',
    [string]$SceneId = '',
    [string]$AnalyzeCsv = '',
    [switch]$RunAnalyze,
    [switch]$DryRun
)

Set-StrictMode -Version Latest
$ErrorActionPreference = 'Stop'

$root = Split-Path -Parent $PSScriptRoot
$releaseDir = Join-Path $root 'target\release'
$defaultPresentMon = Join-Path $root 'target\deps-cache\tools\PresentMon.exe'
$presentMonExe = if ([string]::IsNullOrWhiteSpace($PresentMonPath)) { $defaultPresentMon } else { $PresentMonPath }
$analyzePy = Join-Path $root 'tools\measure\analyze.py'

if ([string]::IsNullOrWhiteSpace($OutputDir)) {
    $OutputDir = Join-Path $root 'logs\bench'
}

$safeLabel = ($Label -replace '[^a-zA-Z0-9._-]', '_')
if ([string]::IsNullOrWhiteSpace($safeLabel)) {
    $safeLabel = 'run'
}

function Test-IsAdministrator {
    $identity = [Security.Principal.WindowsIdentity]::GetCurrent()
    $principal = New-Object Security.Principal.WindowsPrincipal($identity)
    return $principal.IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)
}

function Test-CanCapturePresentMon {
    if (Test-IsAdministrator) {
        return $true
    }
    $identity = [Security.Principal.WindowsIdentity]::GetCurrent()
    $perfLogUsersSid = New-Object Security.Principal.SecurityIdentifier('S-1-5-32-559')
    if ($identity.Groups) {
        foreach ($group in $identity.Groups) {
            if ($group -eq $perfLogUsersSid) {
                return $true
            }
        }
    }
    return $false
}

function Resolve-ToolPath {
    param(
        [string]$CommandName,
        [string[]]$FallbackPaths
    )
    $cmd = Get-Command $CommandName -ErrorAction SilentlyContinue
    if ($cmd -and -not [string]::IsNullOrWhiteSpace($cmd.Source)) {
        return $cmd.Source
    }
    foreach ($candidate in $FallbackPaths) {
        if (-not [string]::IsNullOrWhiteSpace($candidate) -and (Test-Path -LiteralPath $candidate)) {
            return $candidate
        }
    }
    return $null
}

function Format-NativeArg {
    param([string]$Value)
    if ($null -eq $Value -or $Value.Length -eq 0) {
        return '""'
    }
    if ($Value -notmatch '[\s"]') {
        return $Value
    }
    $escaped = $Value -replace '(\\*)"', '$1$1\"'
    $escaped = $escaped -replace '(\\+)$', '$1$1'
    return '"' + $escaped + '"'
}

function Write-Utf8NoBom {
    param(
        [string]$Path,
        [string]$Content
    )
    $encoding = New-Object System.Text.UTF8Encoding($false)
    [System.IO.File]::WriteAllText($Path, $Content, $encoding)
}

function Get-Percentile {
    param(
        [double[]]$SortedValues,
        [double]$Percent
    )
    if ($null -eq $SortedValues -or $SortedValues.Length -eq 0) {
        return $null
    }
    $index = [int][Math]::Round(($Percent / 100.0) * ($SortedValues.Length - 1))
    if ($index -lt 0) { $index = 0 }
    if ($index -ge $SortedValues.Length) { $index = $SortedValues.Length - 1 }
    return $SortedValues[$index]
}

function Try-ParseInvariantDouble {
    param(
        [string]$Text,
        [ref]$Result
    )
    if ([string]::IsNullOrWhiteSpace($Text)) {
        return $false
    }
    $trimmed = $Text.Trim()
    if ($trimmed.Equals('NA', [System.StringComparison]::OrdinalIgnoreCase)) {
        return $false
    }
    $parsed = 0.0
    $ok = [double]::TryParse(
        $trimmed,
        [System.Globalization.NumberStyles]::Float,
        [System.Globalization.CultureInfo]::InvariantCulture,
        [ref]$parsed
    )
    if (-not $ok -or [double]::IsNaN($parsed) -or [double]::IsInfinity($parsed)) {
        return $false
    }
    $Result.Value = $parsed
    return $true
}

function Get-SeriesStats {
    param(
        [System.Collections.Generic.List[double]]$Values,
        [switch]$IncludeMean
    )
    if ($null -eq $Values -or $Values.Count -eq 0) {
        return $null
    }
    $arr = $Values.ToArray()
    [Array]::Sort($arr)
    $sum = 0.0
    for ($i = 0; $i -lt $arr.Length; $i++) {
        $sum += $arr[$i]
    }
    $obj = [ordered]@{
        count     = $arr.Length
        median_ms = [Math]::Round((Get-Percentile -SortedValues $arr -Percent 50.0), 3)
        p95_ms    = [Math]::Round((Get-Percentile -SortedValues $arr -Percent 95.0), 3)
        p99_ms    = [Math]::Round((Get-Percentile -SortedValues $arr -Percent 99.0), 3)
        p99_9_ms  = [Math]::Round((Get-Percentile -SortedValues $arr -Percent 99.9), 3)
        max_ms    = [Math]::Round($arr[$arr.Length - 1], 3)
    }
    if ($IncludeMean) {
        $obj['mean_ms'] = [Math]::Round(($sum / $arr.Length), 3)
    }
    return [pscustomobject]$obj
}

function Find-ColumnName {
    param(
        [hashtable]$HeaderMap,
        [string[]]$Candidates
    )
    foreach ($cand in $Candidates) {
        $key = $cand.ToLowerInvariant()
        if ($HeaderMap.ContainsKey($key)) {
            return $HeaderMap[$key]
        }
    }
    return $null
}

function Summarize-PresentMonCsv {
    param([string]$CsvFilePath)

    if (-not (Test-Path -LiteralPath $CsvFilePath)) {
        throw "PresentMon CSV not found: $CsvFilePath"
    }

    $rows = @(Import-Csv -LiteralPath $CsvFilePath)
    if ($rows.Count -eq 0) {
        throw "PresentMon CSV contains no data rows: $CsvFilePath"
    }

    $headerMap = @{}
    foreach ($prop in $rows[0].PSObject.Properties) {
        $headerMap[$prop.Name.Trim().ToLowerInvariant()] = $prop.Name
    }

    $colPresent = Find-ColumnName -HeaderMap $headerMap -Candidates @('MsBetweenPresents', 'FrameTime')
    if (-not $colPresent) {
        throw "PresentMon CSV is missing MsBetweenPresents/FrameTime column: $CsvFilePath"
    }

    $colCpuBusy = Find-ColumnName -HeaderMap $headerMap -Candidates @('MsCPUBusy', 'CPUBusy')
    $colGpuBusy = Find-ColumnName -HeaderMap $headerMap -Candidates @('MsGPUBusy', 'GPUBusy')
    $colGpuLatency = Find-ColumnName -HeaderMap $headerMap -Candidates @('MsGPULatency', 'GPULatency')
    $colDisplayChange = Find-ColumnName -HeaderMap $headerMap -Candidates @('MsBetweenDisplayChange')
    $colFrameType = Find-ColumnName -HeaderMap $headerMap -Candidates @('FrameType')

    $colTime = $null
    $timeScale = 1.0
    foreach ($spec in @(
        @{ Name = 'TimeInSeconds'; Scale = 1.0 },
        @{ Name = 'CPUStartTimeInMs'; Scale = 0.001 },
        @{ Name = 'CPUStartTime'; Scale = 0.001 },
        @{ Name = 'TimeInMs'; Scale = 0.001 }
    )) {
        $found = Find-ColumnName -HeaderMap $headerMap -Candidates @($spec.Name)
        if ($found) {
            $colTime = $found
            $timeScale = $spec.Scale
            break
        }
    }

    $presents = New-Object 'System.Collections.Generic.List[double]'
    $cpuBusy = New-Object 'System.Collections.Generic.List[double]'
    $gpuBusy = New-Object 'System.Collections.Generic.List[double]'
    $gpuLatency = New-Object 'System.Collections.Generic.List[double]'
    $displayChange = New-Object 'System.Collections.Generic.List[double]'
    $frameTypes = @{}

    $firstTimeSec = $null
    $lastTimeSec = $null
    $timesOk = ($null -ne $colTime)
    $over250 = 0
    $over500 = 0
    $over1000 = 0
    $presentSumMs = 0.0
    $tmp = 0.0

    foreach ($row in $rows) {
        if ($timesOk) {
            if (Try-ParseInvariantDouble -Text ([string]$row.$colTime) -Result ([ref]$tmp)) {
                $tSec = $tmp * $timeScale
                if ($null -eq $firstTimeSec) { $firstTimeSec = $tSec }
                $lastTimeSec = $tSec
            } else {
                $timesOk = $false
            }
        }

        if ($colFrameType) {
            $ft = ([string]$row.$colFrameType).Trim()
            if ([string]::IsNullOrWhiteSpace($ft)) { $ft = 'Unknown' }
            if ($frameTypes.ContainsKey($ft)) {
                $frameTypes[$ft] = $frameTypes[$ft] + 1
            } else {
                $frameTypes[$ft] = 1
            }
        }

        if (Try-ParseInvariantDouble -Text ([string]$row.$colPresent) -Result ([ref]$tmp)) {
            if ($tmp -gt 0.0) {
                $presents.Add($tmp)
                $presentSumMs += $tmp
                if ($tmp -gt 250.0) { $over250++ }
                if ($tmp -gt 500.0) { $over500++ }
                if ($tmp -gt 1000.0) { $over1000++ }
            }
        }

        if ($colCpuBusy -and (Try-ParseInvariantDouble -Text ([string]$row.$colCpuBusy) -Result ([ref]$tmp))) {
            if ($tmp -ge 0.0) { $cpuBusy.Add($tmp) }
        }
        if ($colGpuBusy -and (Try-ParseInvariantDouble -Text ([string]$row.$colGpuBusy) -Result ([ref]$tmp))) {
            if ($tmp -ge 0.0) { $gpuBusy.Add($tmp) }
        }
        if ($colGpuLatency -and (Try-ParseInvariantDouble -Text ([string]$row.$colGpuLatency) -Result ([ref]$tmp))) {
            if ($tmp -ge 0.0) { $gpuLatency.Add($tmp) }
        }
        if ($colDisplayChange -and (Try-ParseInvariantDouble -Text ([string]$row.$colDisplayChange) -Result ([ref]$tmp))) {
            if ($tmp -gt 0.0) { $displayChange.Add($tmp) }
        }
    }

    if ($presents.Count -eq 0) {
        throw "PresentMon CSV has 0 positive $colPresent samples: $CsvFilePath"
    }

    $presentStats = Get-SeriesStats -Values $presents -IncludeMean
    $cpuStats = Get-SeriesStats -Values $cpuBusy -IncludeMean
    $gpuStats = Get-SeriesStats -Values $gpuBusy -IncludeMean
    $gpuLatStats = Get-SeriesStats -Values $gpuLatency -IncludeMean
    $dispStats = Get-SeriesStats -Values $displayChange -IncludeMean

    $spanSec = $null
    if ($timesOk -and $null -ne $firstTimeSec -and $null -ne $lastTimeSec -and ($lastTimeSec -gt $firstTimeSec)) {
        $spanSec = [Math]::Round(($lastTimeSec - $firstTimeSec), 3)
    } else {
        $spanSec = [Math]::Round(($presentSumMs / 1000.0), 3)
    }

    $avgFps = [Math]::Round((1000.0 * $presents.Count / $presentSumMs), 2)
    $medianFps = if ($presentStats.median_ms -gt 0) { [Math]::Round((1000.0 / $presentStats.median_ms), 2) } else { $null }
    $low1Fps = if ($presentStats.p99_ms -gt 0) { [Math]::Round((1000.0 / $presentStats.p99_ms), 2) } else { $null }
    $low01Fps = if ($presentStats.p99_9_ms -gt 0) { [Math]::Round((1000.0 / $presentStats.p99_9_ms), 2) } else { $null }

    $bottleneck = 'unknown'
    if ($cpuStats -and $gpuStats -and $cpuStats.median_ms -gt 0 -and $gpuStats.median_ms -gt 0) {
        $ratio = $gpuStats.median_ms / $cpuStats.median_ms
        if ($ratio -ge 1.15) {
            $bottleneck = 'GPU-bound'
        } elseif ($ratio -le 0.85) {
            $bottleneck = 'CPU-bound'
        } else {
            $bottleneck = 'Balanced'
        }
    }

    return [pscustomobject][ordered]@{
        csv_rows                 = $rows.Count
        frames                   = $presents.Count
        seconds                  = $spanSec
        avg_fps                  = $avgFps
        median_fps               = $medianFps
        low_1pct_fps             = $low1Fps
        low_0_1pct_fps           = $low01Fps
        bottleneck               = $bottleneck
        ms_between_presents      = $presentStats
        frames_over_250ms        = $over250
        frames_over_500ms        = $over500
        frames_over_1000ms       = $over1000
        ms_cpu_busy              = $cpuStats
        ms_gpu_busy              = $gpuStats
        ms_gpu_latency           = $gpuLatStats
        ms_between_display_change = $dispStats
        frame_types              = if ($frameTypes.Count -gt 0) { $frameTypes } else { $null }
        columns_used             = [ordered]@{
            present        = $colPresent
            cpu_busy       = $colCpuBusy
            gpu_busy       = $colGpuBusy
            gpu_latency    = $colGpuLatency
            display_change = $colDisplayChange
            frame_type     = $colFrameType
            time           = $colTime
        }
    }
}

function Invoke-MeasureAnalyze {
    param(
        [string]$StemPath,
        [string]$CsvFilePath,
        [string]$LarpLogPath,
        [int]$MeasureSec,
        [int]$PresentMonExit,
        [string]$PresentMonBinary,
        [string]$PresentMonVer,
        [string]$TargetProcess,
        [string]$RunLabel,
        [string]$Scene,
        [object]$Metrics
    )

    if (-not (Test-Path -LiteralPath $analyzePy)) {
        Write-Warning "tools\measure\analyze.py not found at $analyzePy; skipping analyze.py report."
        return $null
    }
    $pythonCmd = Get-Command python -ErrorAction SilentlyContinue
    if (-not $pythonCmd) {
        Write-Warning 'python was not found on PATH; skipping tools\measure\analyze.py.'
        return $null
    }

    $summaryJsonPath = $StemPath + '.summary.json'
    $reportJsonPath = $StemPath + '.report.json'
    $summaryMdPath = $StemPath + '.summary.md'

    $summaryPayload = [ordered]@{
        tag                = $RunLabel
        larp               = (Join-Path $releaseDir $TargetProcess)
        console            = 'series-s'
        env                = @{}
        extra_args         = ''
        measure_sec        = $MeasureSec
        presentmon_version = $PresentMonVer
        presentmon_exit    = $PresentMonExit
        valid              = $true
        reason             = ''
        seconds            = $Metrics.seconds
        presents           = $Metrics.csv_rows
        fps                = $Metrics.avg_fps
        median_ms          = $Metrics.ms_between_presents.median_ms
        p95_ms             = $Metrics.ms_between_presents.p95_ms
        p99_ms             = $Metrics.ms_between_presents.p99_ms
        max_ms             = $Metrics.ms_between_presents.max_ms
        frames_over_250ms  = $Metrics.frames_over_250ms
        frames_over_500ms  = $Metrics.frames_over_500ms
        frames_over_1000ms = $Metrics.frames_over_1000ms
    }
    Write-Utf8NoBom -Path $summaryJsonPath -Content (($summaryPayload | ConvertTo-Json -Depth 6) + "`n")

    $pyArgs = @(
        $analyzePy,
        '--summary', $summaryJsonPath,
        '--csv', $CsvFilePath,
        '--report', $reportJsonPath,
        '--summary-md', $summaryMdPath,
        '--measure-sec', [string]$MeasureSec,
        '--presentmon-exit', [string]$PresentMonExit
    )
    if (-not [string]::IsNullOrWhiteSpace($LarpLogPath)) {
        $pyArgs += @('--log', $LarpLogPath)
    }
    if (-not [string]::IsNullOrWhiteSpace($Scene)) {
        $pyArgs += @('--scene-id', $Scene)
    }
    if (-not [string]::IsNullOrWhiteSpace($PresentMonBinary) -and (Test-Path -LiteralPath $PresentMonBinary)) {
        $pyArgs += @('--presentmon', $PresentMonBinary)
    }
    if (-not [string]::IsNullOrWhiteSpace($PresentMonVer)) {
        $pyArgs += @('--presentmon-version', $PresentMonVer)
    }

    $prevErrPref = $ErrorActionPreference
    $ErrorActionPreference = 'Continue'
    try {
        & $pythonCmd.Source @pyArgs
        $analyzeExit = $LASTEXITCODE
    } finally {
        $ErrorActionPreference = $prevErrPref
    }

    return [pscustomobject][ordered]@{
        exit_code    = $analyzeExit
        summary_json = $summaryJsonPath
        report_json  = $reportJsonPath
        summary_md   = $summaryMdPath
    }
}

$wprExe = Resolve-ToolPath -CommandName 'wpr.exe' -FallbackPaths @(
    'C:\Windows\System32\wpr.exe',
    'C:\Program Files (x86)\Windows Kits\10\Windows Performance Toolkit\wpr.exe'
)
$xperfExe = Resolve-ToolPath -CommandName 'xperf.exe' -FallbackPaths @(
    'C:\Program Files (x86)\Windows Kits\10\Windows Performance Toolkit\xperf.exe',
    'C:\Program Files\Windows Kits\10\Windows Performance Toolkit\xperf.exe'
)

$timestamp = Get-Date -Format 'yyyyMMdd-HHmmss'
$runStem = Join-Path $OutputDir ("{0}-{1}" -f $timestamp, $safeLabel)
$csvPath = if (-not [string]::IsNullOrWhiteSpace($AnalyzeCsv)) { $AnalyzeCsv } else { $runStem + '.presentmon.csv' }
$benchJsonPath = $runStem + '.bench.json'
$etlPath = $runStem + '.etw-cpu.etl'
$etwProfilePath = $runStem + '.etw-profile.txt'
$etwStacksPath = $runStem + '.etw-stacks.txt'
$symbolPath = "{0};srv*C:\Symbols*https://msdl.microsoft.com/download/symbols" -f $releaseDir
$symCachePath = 'C:\SymCache'

# Note: omit --v2_metrics / --v1_metrics on PresentMon v2.6.1 so default modern columns
# (MsBetweenPresents, MsCPUBusy, MsGPUBusy, MsGPULatency, CPUStartTimeInMs) are written.
$pmArgs = @(
    '--process_name', $ProcessName,
    '--output_file', $csvPath,
    '--delay', [string]$DelaySec,
    '--timed', [string]$DurationSec,
    '--terminate_after_timed',
    '--terminate_on_proc_exit',
    '--stop_existing_session',
    '--no_console_stats',
    '--track_frame_type'
)

if ($DryRun) {
    Write-Output ("DRY_RUN|PRESENTMON={0}|EXISTS={1}|ARGS={2}" -f $presentMonExe, (Test-Path -LiteralPath $presentMonExe), ($pmArgs -join ' '))
    Write-Output ("DRY_RUN|WITH_ETW={0}|WPR={1}|XPERF={2}|SYMBOL_PATH={3}|ETL={4}|PROFILE={5}" -f $WithEtw.IsPresent, $wprExe, $xperfExe, $symbolPath, $etlPath, $etwProfilePath)
    exit 0
}

New-Item -ItemType Directory -Force -Path $OutputDir | Out-Null

$pmExitCode = 0
$pmVersion = '2.6.1'
if (Test-Path -LiteralPath $presentMonExe) {
    $fv = (Get-Item -LiteralPath $presentMonExe).VersionInfo.ProductVersion
    if (-not [string]::IsNullOrWhiteSpace($fv)) {
        $pmVersion = $fv.Trim()
    }
}

$etwArtifacts = $null

if ([string]::IsNullOrWhiteSpace($AnalyzeCsv)) {
    if (-not (Test-Path -LiteralPath $presentMonExe)) {
        throw "PresentMon.exe not found at '$presentMonExe'. Stage PresentMon v2.6.1 into target\deps-cache\tools\PresentMon.exe first."
    }

    if ($WithEtw) {
        if (-not (Test-IsAdministrator)) {
            throw '-WithEtw requires an elevated (Administrator) PowerShell session for wpr.exe kernel CPU ETW capture.'
        }
        if (-not $wprExe) {
            throw 'wpr.exe was not found. Install Windows Performance Toolkit or verify C:\Windows\System32\wpr.exe.'
        }
        if (-not $xperfExe) {
            throw 'xperf.exe was not found. Install Windows Performance Toolkit (Windows Kits\10\Windows Performance Toolkit).'
        }
        $prevErrPref = $ErrorActionPreference
        $ErrorActionPreference = 'Continue'
        try {
            $wprStatusText = (& $wprExe -status 2>&1) -join "`n"
        } finally {
            $ErrorActionPreference = $prevErrPref
        }
        if ($wprStatusText -match 'WPR recording is in progress') {
            throw 'A WPR ETW recording is already active. Stop or cancel it first (`wpr.exe -cancel`) before running -WithEtw.'
        }
    } elseif (-not (Test-CanCapturePresentMon)) {
        throw 'PresentMon real-time ETW requires Administrator elevation or membership in the Performance Log Users group (re-run from an elevated PowerShell prompt).'
    }

    $procBase = [System.IO.Path]::GetFileNameWithoutExtension($ProcessName)
    $running = @(Get-Process -Name $procBase -ErrorAction SilentlyContinue)
    if ($running.Count -eq 0) {
        Write-Warning ("Process '{0}' is not currently running; PresentMon will wait for it to start (delay={1}s, duration={2}s)." -f $ProcessName, $DelaySec, $DurationSec)
    } else {
        Write-Host ("Found target process '{0}' (PID: {1})." -f $ProcessName, (($running | ForEach-Object { $_.Id }) -join ', ')) -ForegroundColor Green
    }

    Write-Host ("PresentMon v{0}: capturing '{1}' (delay={2}s, timed={3}s) -> {4}" -f $pmVersion, $ProcessName, $DelaySec, $DurationSec, $csvPath) -ForegroundColor Cyan

    if ($WithEtw) {
        $pmArgLine = (($pmArgs | ForEach-Object { Format-NativeArg $_ }) -join ' ')
        $pmProc = Start-Process -FilePath $presentMonExe -ArgumentList $pmArgLine -NoNewWindow -PassThru
        $null = $pmProc.Handle
        $etwStopped = $false
        $etwStarted = $false
        try {
            if ($DelaySec -gt 0) {
                Write-Host ("Waiting {0}s warmup delay before starting WPR ETW CPU capture..." -f $DelaySec) -ForegroundColor DarkCyan
                $deadline = (Get-Date).AddSeconds($DelaySec)
                while (-not $pmProc.HasExited -and (Get-Date) -lt $deadline) {
                    Start-Sleep -Milliseconds 250
                }
            }
            if (-not $pmProc.HasExited) {
                Write-Host 'Starting WPR ETW CPU capture (wpr.exe -start CPU -filemode)...' -ForegroundColor Cyan
                $etwStarted = $true
                $prevErrPref = $ErrorActionPreference
                $ErrorActionPreference = 'Continue'
                try {
                    & $wprExe -start CPU -filemode
                    $wprStartExit = $LASTEXITCODE
                } finally {
                    $ErrorActionPreference = $prevErrPref
                }
                if ($wprStartExit -ne 0) {
                    throw "wpr.exe -start CPU -filemode failed with exit code $wprStartExit."
                }
                $pmProc.WaitForExit()
                Write-Host ("Stopping WPR ETW capture -> {0}" -f $etlPath) -ForegroundColor Cyan
                $prevErrPref = $ErrorActionPreference
                $ErrorActionPreference = 'Continue'
                try {
                    & $wprExe -stop $etlPath
                    $wprStopExit = $LASTEXITCODE
                } finally {
                    $ErrorActionPreference = $prevErrPref
                }
                if ($wprStopExit -ne 0) {
                    throw "wpr.exe -stop failed with exit code $wprStopExit."
                }
                $etwStopped = $true
            } else {
                Write-Warning 'PresentMon exited before the warmup delay elapsed; skipping WPR ETW capture.'
            }
        } finally {
            if ($etwStarted -and -not $etwStopped) {
                $prevCancelErr = $ErrorActionPreference
                $ErrorActionPreference = 'SilentlyContinue'
                try {
                    & $wprExe -cancel 2>$null | Out-Null
                } finally {
                    $ErrorActionPreference = $prevCancelErr
                }
            }
            if ($pmProc -and -not $pmProc.HasExited) {
                try { $pmProc.Kill() } catch {}
            }
        }
        $pmExitCode = if ($null -ne $pmProc.ExitCode) { [int]$pmProc.ExitCode } else { 1 }

        if ($etwStopped -and (Test-Path -LiteralPath $etlPath)) {
            New-Item -ItemType Directory -Force -Path 'C:\Symbols', $symCachePath | Out-Null
            $prevSymPath = $env:_NT_SYMBOL_PATH
            $prevSymCache = $env:_NT_SYMCACHE_PATH
            try {
                $env:_NT_SYMBOL_PATH = $symbolPath
                $env:_NT_SYMCACHE_PATH = $symCachePath
                Write-Host ("Decoding ETW CPU symbols with xperf.exe -> {0}" -f $etwProfilePath) -ForegroundColor Cyan
                $prevErrPref = $ErrorActionPreference
                $ErrorActionPreference = 'Continue'
                try {
                    & $xperfExe -i $etlPath -o $etwProfilePath -symbols -a profile -detail
                    $profileExit = $LASTEXITCODE
                } finally {
                    $ErrorActionPreference = $prevErrPref
                }
                if ($profileExit -ne 0) {
                    Write-Warning ("xperf.exe -a profile -detail exited with code {0}." -f $profileExit)
                }
                $procRegex = [regex]::Escape($ProcessName)
                $prevErrPref = $ErrorActionPreference
                $ErrorActionPreference = 'Continue'
                try {
                    & $xperfExe -i $etlPath -o $etwStacksPath -symbols -a stack -process $procRegex -butterfly 25 2>$null
                    $stackExit = $LASTEXITCODE
                } finally {
                    $ErrorActionPreference = $prevErrPref
                }
                if ($stackExit -ne 0) {
                    Write-Warning ("xperf.exe -a stack exited with code {0} (profile report still available)." -f $stackExit)
                }
            } finally {
                if ($null -eq $prevSymPath) {
                    Remove-Item Env:_NT_SYMBOL_PATH -ErrorAction SilentlyContinue
                } else {
                    $env:_NT_SYMBOL_PATH = $prevSymPath
                }
                if ($null -eq $prevSymCache) {
                    Remove-Item Env:_NT_SYMCACHE_PATH -ErrorAction SilentlyContinue
                } else {
                    $env:_NT_SYMCACHE_PATH = $prevSymCache
                }
            }
            $etwArtifacts = [pscustomobject][ordered]@{
                etl_path     = $etlPath
                profile_path = if (Test-Path -LiteralPath $etwProfilePath) { $etwProfilePath } else { $null }
                stacks_path  = if (Test-Path -LiteralPath $etwStacksPath) { $etwStacksPath } else { $null }
                symbol_path  = $symbolPath
            }
        }
    } else {
        $prevErrPref = $ErrorActionPreference
        $ErrorActionPreference = 'Continue'
        try {
            & $presentMonExe @pmArgs
            $pmExitCode = $LASTEXITCODE
        } finally {
            $ErrorActionPreference = $prevErrPref
        }
    }

    if ($pmExitCode -ne 0) {
        Write-Warning ("PresentMon exited with code {0}." -f $pmExitCode)
    }
}

$metrics = Summarize-PresentMonCsv -CsvFilePath $csvPath

$analyzeResult = $null
if ($RunAnalyze -or -not [string]::IsNullOrWhiteSpace($LogPath)) {
    $analyzeStem = if (-not [string]::IsNullOrWhiteSpace($AnalyzeCsv)) {
        $csvDir = Split-Path -Parent (Resolve-Path -LiteralPath $csvPath).Path
        $csvLeaf = [System.IO.Path]::GetFileName($csvPath)
        if ($csvLeaf.EndsWith('.presentmon.csv', [System.StringComparison]::OrdinalIgnoreCase)) {
            Join-Path $csvDir $csvLeaf.Substring(0, $csvLeaf.Length - '.presentmon.csv'.Length)
        } else {
            Join-Path $csvDir ([System.IO.Path]::GetFileNameWithoutExtension($csvLeaf))
        }
    } else {
        $runStem
    }
    $analyzeResult = Invoke-MeasureAnalyze `
        -StemPath $analyzeStem `
        -CsvFilePath $csvPath `
        -LarpLogPath $LogPath `
        -MeasureSec $DurationSec `
        -PresentMonExit $pmExitCode `
        -PresentMonBinary $presentMonExe `
        -PresentMonVer $pmVersion `
        -TargetProcess $ProcessName `
        -RunLabel $safeLabel `
        -Scene $SceneId `
        -Metrics $metrics
}

$benchSummary = [pscustomobject][ordered]@{
    label           = $safeLabel
    utc             = (Get-Date).ToUniversalTime().ToString('yyyy-MM-ddTHH:mm:ssZ', [System.Globalization.CultureInfo]::InvariantCulture)
    process_name    = $ProcessName
    duration_sec    = $DurationSec
    delay_sec       = $DelaySec
    presentmon_exit = $pmExitCode
    csv_path        = $csvPath
    metrics         = $metrics
    etw             = $etwArtifacts
    analyze         = $analyzeResult
}

if ([string]::IsNullOrWhiteSpace($AnalyzeCsv)) {
    Write-Utf8NoBom -Path $benchJsonPath -Content (($benchSummary | ConvertTo-Json -Depth 8) + "`n")
} else {
    $benchJsonPath = $null
}

function Format-Inv {
    param(
        [string]$Format,
        [object[]]$Values
    )
    return [string]::Format([System.Globalization.CultureInfo]::InvariantCulture, $Format, $Values)
}

Write-Host ''
Write-Host (Format-Inv '=== PresentMon Benchmark Summary [{0}] ===' @($safeLabel)) -ForegroundColor Green
Write-Host (Format-Inv 'Process        : {0} | Frames: {1} | Span: {2} s | Bottleneck: {3}' @($ProcessName, $metrics.frames, $metrics.seconds, $metrics.bottleneck))
Write-Host (Format-Inv 'FPS            : Avg {0} | Median {1} | 1% Low {2} | 0.1% Low {3}' @($metrics.avg_fps, $metrics.median_fps, $metrics.low_1pct_fps, $metrics.low_0_1pct_fps)) -ForegroundColor Cyan
Write-Host (Format-Inv 'MsBetweenPres. : Med {0} ms | P95 {1} ms | P99 {2} ms | P99.9 {3} ms | Max {4} ms | >250/500/1000ms: {5}/{6}/{7}' @(
    $metrics.ms_between_presents.median_ms, $metrics.ms_between_presents.p95_ms, $metrics.ms_between_presents.p99_ms,
    $metrics.ms_between_presents.p99_9_ms, $metrics.ms_between_presents.max_ms,
    $metrics.frames_over_250ms, $metrics.frames_over_500ms, $metrics.frames_over_1000ms
))
if ($metrics.ms_cpu_busy) {
    Write-Host (Format-Inv 'MsCPUBusy      : Med {0} ms | Mean {1} ms | P95 {2} ms | P99 {3} ms' @(
        $metrics.ms_cpu_busy.median_ms, $metrics.ms_cpu_busy.mean_ms, $metrics.ms_cpu_busy.p95_ms, $metrics.ms_cpu_busy.p99_ms
    ))
}
if ($metrics.ms_gpu_busy) {
    Write-Host (Format-Inv 'MsGPUBusy      : Med {0} ms | Mean {1} ms | P95 {2} ms | P99 {3} ms' @(
        $metrics.ms_gpu_busy.median_ms, $metrics.ms_gpu_busy.mean_ms, $metrics.ms_gpu_busy.p95_ms, $metrics.ms_gpu_busy.p99_ms
    ))
}
if ($metrics.ms_gpu_latency) {
    Write-Host (Format-Inv 'MsGPULatency   : Med {0} ms | Mean {1} ms | P95 {2} ms' @(
        $metrics.ms_gpu_latency.median_ms, $metrics.ms_gpu_latency.mean_ms, $metrics.ms_gpu_latency.p95_ms
    ))
}
if ($metrics.ms_between_display_change) {
    Write-Host (Format-Inv 'MsDisplayChg   : Med {0} ms | P95 {1} ms | P99 {2} ms' @(
        $metrics.ms_between_display_change.median_ms, $metrics.ms_between_display_change.p95_ms, $metrics.ms_between_display_change.p99_ms
    ))
}
if ($metrics.frame_types) {
    $ftParts = @()
    foreach ($k in ($metrics.frame_types.Keys | Sort-Object)) {
        $ftParts += ("{0}={1}" -f $k, $metrics.frame_types[$k])
    }
    Write-Host ("FrameType      : {0}" -f ($ftParts -join ', '))
}
Write-Host ("CSV            : {0}" -f $csvPath) -ForegroundColor DarkGray
if ($benchJsonPath) {
    Write-Host ("Bench JSON     : {0}" -f $benchJsonPath) -ForegroundColor DarkGray
}
if ($etwArtifacts) {
    Write-Host ("ETW ETL        : {0}" -f $etwArtifacts.etl_path) -ForegroundColor DarkGray
    if ($etwArtifacts.profile_path) {
        Write-Host ("ETW Profile    : {0}" -f $etwArtifacts.profile_path) -ForegroundColor DarkGray
    }
    if ($etwArtifacts.stacks_path) {
        Write-Host ("ETW Stacks     : {0}" -f $etwArtifacts.stacks_path) -ForegroundColor DarkGray
    }
}
if ($analyzeResult) {
    Write-Host ("Analyze Report : {0} (exit={1})" -f $analyzeResult.report_json, $analyzeResult.exit_code) -ForegroundColor DarkGray
    Write-Host ("Analyze MD     : {0}" -f $analyzeResult.summary_md) -ForegroundColor DarkGray
}

exit $pmExitCode
