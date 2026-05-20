$ErrorActionPreference = "Stop"

$root = Split-Path -Parent $PSScriptRoot
$sourceServer = Join-Path $root "distribution\proxy-server-0.1"
$sourceInstall = Join-Path $root "deploy\linux-lite\install.sh"
$sourceReadme = Join-Path $root "deploy\linux-lite\README.md"
$outDir = Join-Path $root "deploy\out\lanproxy-server-bundle"

if (-not (Test-Path $sourceServer)) {
    throw "Missing built server distribution: $sourceServer"
}

if (Test-Path $outDir) {
    Remove-Item -Recurse -Force $outDir
}

New-Item -ItemType Directory -Path $outDir | Out-Null
Copy-Item -Recurse -Force $sourceServer (Join-Path $outDir "proxy-server-0.1")
Copy-Item -Force $sourceInstall $outDir
Copy-Item -Force $sourceReadme $outDir

Write-Host "Bundle prepared at: $outDir"
Write-Host "Upload the whole directory to your server, then run: chmod +x install.sh && ./install.sh"
