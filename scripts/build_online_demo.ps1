$ErrorActionPreference = "Stop"

$root = Split-Path -Parent $PSScriptRoot
$python = Join-Path $root "venv\Scripts\python.exe"
if (-not (Test-Path $python)) {
    $python = "python"
}

& $python -m pip install pyinstaller requests

$distDir = Join-Path $root "dist\WhisperwoodOnlineDemo"
$buildDir = Join-Path $root "build\WhisperwoodOnlineDemo"
$outputDir = Join-Path $root "_build\whisperwood_online_demo"
Remove-Item -LiteralPath $distDir, $buildDir -Recurse -Force -ErrorAction SilentlyContinue
New-Item -ItemType Directory -Force -Path $outputDir | Out-Null

& $python -m PyInstaller --noconfirm --clean --windowed --onedir `
    --name WhisperwoodOnlineDemo `
    --icon (Join-Path $root "assets\enhanced_living_whisperwood_icon.ico") `
    --add-data "$(Join-Path $root 'assets');assets" `
    --hidden-import serial `
    --hidden-import serial.tools.list_ports `
    (Join-Path $root "main.py")

$iscc = (Get-Command ISCC.exe -ErrorAction SilentlyContinue).Source
if (-not $iscc) {
    foreach ($candidate in @(
        "C:\Program Files (x86)\Inno Setup 6\ISCC.exe",
        "C:\Program Files\Inno Setup 6\ISCC.exe",
        (Join-Path $env:LOCALAPPDATA "Programs\Inno Setup 6\ISCC.exe")
    )) {
        if (Test-Path $candidate) { $iscc = $candidate; break }
    }
}

if ($iscc) {
    & $iscc (Join-Path $root "installer.iss")
    $installer = Join-Path $root "dist_installer\WhisperwoodOnlineDemoSetup.exe"
    Copy-Item -LiteralPath $installer -Destination (Join-Path $outputDir "WhisperwoodOnlineDemoSetup.exe") -Force
    Write-Host "Installer: $installer"
} else {
    $portable = Join-Path $outputDir "WhisperwoodOnlineDemo-portable.zip"
    if (Test-Path $portable) { Remove-Item -LiteralPath $portable -Force }
    Compress-Archive -Path (Join-Path $root "dist\WhisperwoodOnlineDemo\*") -DestinationPath $portable
    Write-Warning "Inno Setup was not found. Built portable package instead: $portable"
}

$readme = Join-Path $root "docs\WHISPERWOOD_ONLINE_DEMO.md"
Copy-Item -LiteralPath $readme -Destination (Join-Path $outputDir "README.md") -Force
Write-Host "Package directory: $outputDir"
