param([string]$ArchivePath = '')
$ErrorActionPreference = 'Stop'
Add-Type -AssemblyName System.IO.Compression
Add-Type -AssemblyName System.IO.Compression.FileSystem
$projectRoot = (Resolve-Path (Join-Path $PSScriptRoot '../..')).Path
if (!$ArchivePath) { $ArchivePath = Join-Path $projectRoot 'transfer/TarraChronicle_20261016_5stages.zip' }
$ArchivePath = [IO.Path]::GetFullPath($ArchivePath)
if (!$ArchivePath.StartsWith($projectRoot + [IO.Path]::DirectorySeparatorChar,[StringComparison]::OrdinalIgnoreCase)) { throw 'Transfer output must remain inside the project.' }
$sourceFiles = @()
foreach($folder in @('addons','assets','data','docs','scenes','scripts','tests')) {
 $sourceFiles += Get-ChildItem -LiteralPath (Join-Path $projectRoot $folder) -File -Recurse -Force | Where-Object {
  $relative = [IO.Path]::GetRelativePath($projectRoot,$_.FullName).Replace('\','/')
  $relative -notlike 'docs/previews/*' -and $_.Extension -notin @('.apk','.aab','.jks','.keystore','.p12','.pem','.key')
 }
}
foreach($name in @('.editorconfig','.gitignore','AGENTS.md','CONTINUE_HERE.md','project.godot','export_presets.cfg','README.md')) {
 $sourceFiles += Get-Item -LiteralPath (Join-Path $projectRoot $name)
}
$sourceFiles = @($sourceFiles | Sort-Object FullName -Unique)
$records = @($sourceFiles | ForEach-Object {
 [ordered]@{path=[IO.Path]::GetRelativePath($projectRoot,$_.FullName).Replace('\','/');bytes=$_.Length;sha256=(Get-FileHash -LiteralPath $_.FullName -Algorithm SHA256).Hash.ToLowerInvariant()}
})
$manifest = [ordered]@{snapshot='2026-10-16';root='tarra-like';godot='4.7.2 standard';status='Five authored stages, 23 waves, persistent growth, tactical bosses and original unit art';pending='Human difficulty feedback and Android/APK validation';excluded=@('.godot','android/build','transfer','docs/previews','local runtime data','signing material');files=$records}
$manifestPath = Join-Path $projectRoot 'TRANSFER_MANIFEST.json'
$manifest | ConvertTo-Json -Depth 8 | Set-Content -LiteralPath $manifestPath -Encoding utf8
$stream = [IO.File]::Open($ArchivePath,[IO.FileMode]::Create)
$zip = [IO.Compression.ZipArchive]::new($stream,[IO.Compression.ZipArchiveMode]::Create)
try {
 foreach($file in @($sourceFiles) + @(Get-Item -LiteralPath $manifestPath)) {
  $entryName='tarra-like/'+[IO.Path]::GetRelativePath($projectRoot,$file.FullName).Replace('\','/')
  [IO.Compression.ZipFileExtensions]::CreateEntryFromFile($zip,$file.FullName,$entryName,[IO.Compression.CompressionLevel]::Optimal) | Out-Null
 }
} finally { $zip.Dispose(); $stream.Dispose() }
Write-Output "Archive: $ArchivePath"
Write-Output "Source files: $($sourceFiles.Count); bytes: $((Get-Item -LiteralPath $ArchivePath).Length)"
