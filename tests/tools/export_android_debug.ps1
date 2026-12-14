param([Parameter(Mandatory=$true)][string]$GodotPath, [Parameter(Mandatory=$true)][string]$JavaPath, [Parameter(Mandatory=$true)][string]$ApkSignerJar)
$ErrorActionPreference = 'Stop'
$projectRoot = (Resolve-Path (Join-Path $PSScriptRoot '../..')).Path
$enginePath = (Resolve-Path -LiteralPath $GodotPath).Path
$outputFolder = Join-Path $projectRoot 'builds'
New-Item -ItemType Directory -Force -Path $outputFolder | Out-Null
# Use a unique output so a failed build never masquerades as an older success.
$outputPath = Join-Path $outputFolder ('TarraChronicle-test-' + (Get-Date -Format 'yyyyMMdd-HHmmss') + '.apk')
& $enginePath --headless --path $projectRoot --export-debug Android $outputPath
if ($LASTEXITCODE -ne 0 -or !(Test-Path -LiteralPath $outputPath)) {
 throw 'Android debug export failed. Do not install a partially generated APK.'
}
& $JavaPath -jar $ApkSignerJar verify --verbose $outputPath
if ($LASTEXITCODE -ne 0) { throw 'APK signature verification failed; do not install this file.' }
Write-Output ('Verified debug APK: ' + $outputPath)
Write-Output ('SHA256: ' + (Get-FileHash -LiteralPath $outputPath -Algorithm SHA256).Hash)

