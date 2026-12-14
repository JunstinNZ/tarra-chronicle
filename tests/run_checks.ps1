#requires -Version 7.0
[CmdletBinding()]
param(
    [string[]]$Tests = @('content_test'),
    [string]$GodotPath = '',
    [ValidateRange(5, 600)][int]$TimeoutSeconds = 120
)
$ErrorActionPreference = 'Stop'
if (-not $IsWindows) { throw 'This runner currently isolates Windows APPDATA paths; use a platform-specific isolated runner elsewhere.' }
$Tests = @($Tests | ForEach-Object { $_ -split ',' } | Where-Object { $_ })
$root = Split-Path $PSScriptRoot -Parent
if (-not $GodotPath) {
    $candidate = Join-Path (Split-Path $root -Parent) 'Godot_v4.7.2-stable_win64_console.exe'
    if (Test-Path -LiteralPath $candidate) { $GodotPath = $candidate }
    else { $GodotPath = (Get-Command godot -ErrorAction Stop).Source }
}
$GodotPath = (Resolve-Path -LiteralPath $GodotPath).Path
foreach ($test in $Tests) {
    if ($test -notmatch '^[a-z0-9_]+$' -or -not (Test-Path -LiteralPath "$PSScriptRoot/regression/$test.gd")) {
        throw "Unknown regression script: $test"
    }
}
$runRoot = Join-Path $root ('.godot/validation/checks-' + (Get-Date -Format 'yyyyMMdd-HHmmss-fff'))
New-Item -ItemType Directory -Path $runRoot -Force | Out-Null
$originalAppData = $env:APPDATA
$originalLocalData = $env:LOCALAPPDATA
$results = @()
try {
    foreach ($test in $Tests) {
        $directory = Join-Path $runRoot $test
        New-Item -ItemType Directory -Path "$directory/appdata", "$directory/localdata" -Force | Out-Null
        $env:APPDATA = "$directory/appdata"
        $env:LOCALAPPDATA = "$directory/localdata"
        $clock = [Diagnostics.Stopwatch]::StartNew()
        $arguments = @('--headless', '--path', ('"' + $root + '"'), '--script', "res://tests/regression/$test.gd")
        $process = Start-Process -FilePath $GodotPath -ArgumentList $arguments -WindowStyle Hidden -PassThru -RedirectStandardOutput "$directory/stdout.log" -RedirectStandardError "$directory/stderr.log"
        $timedOut = -not $process.WaitForExit($TimeoutSeconds * 1000)
        if ($timedOut) { $process.Kill($true); $process.WaitForExit() }
        $clock.Stop()
        $lines = @(Get-Content -LiteralPath "$directory/stdout.log", "$directory/stderr.log")
        $diagnostics = @($lines | Where-Object { $_ -match '^\s*(SCRIPT ERROR:|ERROR:|WARNING:)' })
        $environmentNotes = @($diagnostics | Where-Object { $_ -match '^\s*ERROR: Failed to read the root certificate store\.$' })
        $problems = @($diagnostics | Where-Object { $_ -notmatch '^\s*ERROR: Failed to read the root certificate store\.$' })
        $ok = -not $timedOut -and $process.ExitCode -eq 0 -and $problems.Count -eq 0
        $results += [pscustomobject]@{ test=$test; passed=$ok; exit_code=$process.ExitCode; timed_out=$timedOut; seconds=[math]::Round($clock.Elapsed.TotalSeconds,3); diagnostics=$problems; environment_notes=$environmentNotes; log_directory=$directory }
        $results | ConvertTo-Json -Depth 5 -AsArray | Set-Content -LiteralPath "$runRoot/results.json" -Encoding utf8
        $status = if ($ok) { 'PASS' } else { 'FAIL' }
        Write-Output "$status $test (exit=$($process.ExitCode), diagnostics=$($problems.Count), timeout=$timedOut)"
    }
}
finally {
    $env:APPDATA = $originalAppData
    $env:LOCALAPPDATA = $originalLocalData
}
Write-Output "Evidence: $runRoot/results.json"
if (@($results | Where-Object { -not $_.passed }).Count) { exit 1 }
exit 0
