# Install-TextFlipper.ps1
# Installs TextFlipper so it starts automatically with Windows on this user account.
# Run once: right-click → "Run with PowerShell"

Set-StrictMode -Version Latest
$ErrorActionPreference = "Stop"

# ── Paths ──────────────────────────────────────────────────────────────────
$installDir  = Join-Path $env:APPDATA "TextFlipper"
$scriptSrc   = Join-Path $PSScriptRoot "TextFlipper.ahk"
$scriptDest  = Join-Path $installDir  "TextFlipper.ahk"
$startupDir  = [Environment]::GetFolderPath("Startup")  # %APPDATA%\...\Start Menu\Programs\Startup
$shortcut    = Join-Path $startupDir "TextFlipper.lnk"

# ── Ensure AHK v2 is installed (auto-download if missing) ─────────────────
function Find-AHK {
    foreach ($name in @("AutoHotkey64.exe","AutoHotkey.exe","AutoHotkey32.exe")) {
        $cmd = Get-Command $name -ErrorAction SilentlyContinue
        if ($cmd) { return $cmd.Source }
    }
    # Common install locations
    foreach ($base in @($env:ProgramFiles, ${env:ProgramFiles(x86)}, $env:LOCALAPPDATA)) {
        $p = Join-Path $base "AutoHotkey\v2\AutoHotkey64.exe"
        if (Test-Path $p) { return $p }
        $p = Join-Path $base "AutoHotkey\AutoHotkey64.exe"
        if (Test-Path $p) { return $p }
        $p = Join-Path $base "AutoHotkey\AutoHotkey.exe"
        if (Test-Path $p) { return $p }
    }
    return $null
}

$ahkPath = Find-AHK
if (-not $ahkPath) {
    Write-Host "AutoHotkey v2 not found. Downloading installer..." -ForegroundColor Yellow
    $ahkInstaller = Join-Path $env:TEMP "ahk-setup.exe"
    $ahkUrl = "https://www.autohotkey.com/download/ahk-v2.exe"
    try {
        Invoke-WebRequest -Uri $ahkUrl -OutFile $ahkInstaller -UseBasicParsing
    } catch {
        Write-Host "Download failed: $_" -ForegroundColor Red
        Write-Host "Please install AutoHotkey v2 manually from https://www.autohotkey.com/" -ForegroundColor Yellow
        Read-Host "Press Enter to exit"
        exit 1
    }
    Write-Host "Running AutoHotkey installer (follow the prompts)..." -ForegroundColor Cyan
    Start-Process -FilePath $ahkInstaller -Wait
    Remove-Item $ahkInstaller -Force -ErrorAction SilentlyContinue
    $ahkPath = Find-AHK
    if (-not $ahkPath) {
        Write-Host "AutoHotkey still not found after install. Please re-run this script." -ForegroundColor Red
        Read-Host "Press Enter to exit"
        exit 1
    }
}
Write-Host "Found AHK: $ahkPath" -ForegroundColor Cyan

# ── Copy script to permanent location ─────────────────────────────────────
if (-not (Test-Path $installDir)) {
    New-Item -ItemType Directory -Path $installDir | Out-Null
}
Copy-Item -Path $scriptSrc -Destination $scriptDest -Force
Write-Host "Script installed to: $scriptDest" -ForegroundColor Cyan

# ── Create / overwrite startup shortcut ───────────────────────────────────
$wsh      = New-Object -ComObject WScript.Shell
$lnk      = $wsh.CreateShortcut($shortcut)
$lnk.TargetPath       = $ahkPath
$lnk.Arguments        = "`"$scriptDest`""
$lnk.WorkingDirectory = $installDir
$lnk.Description      = "TextFlipper - Hebrew/English keyboard flipper (Ctrl+T)"
$lnk.IconLocation     = "$ahkPath,0"
$lnk.Save()
Write-Host "Startup shortcut created: $shortcut" -ForegroundColor Cyan

# ── Launch it now without waiting for reboot ──────────────────────────────
# Kill any existing instance first
Get-Process | Where-Object {
    $_.MainWindowTitle -eq "" -and $_.Name -match "AutoHotkey"
} | ForEach-Object {
    # Check if it's running our script via command-line
    $cmdline = (Get-CimInstance Win32_Process -Filter "ProcessId=$($_.Id)").CommandLine
    if ($cmdline -like "*TextFlipper*") {
        Stop-Process -Id $_.Id -Force
        Write-Host "Stopped previous TextFlipper instance." -ForegroundColor Gray
    }
}

Start-Process -FilePath $ahkPath -ArgumentList "`"$scriptDest`"" -WindowStyle Hidden
Write-Host ""
Write-Host "TextFlipper is now running!" -ForegroundColor Green
Write-Host "Usage  : Right-click the tray icon -> Flip Selected Text" -ForegroundColor Green
Write-Host "Tray   : Right-click the tray icon for options or to exit." -ForegroundColor Green
Write-Host ""
Write-Host "It will start automatically every time you log in." -ForegroundColor Green
Write-Host ""
Read-Host "Press Enter to close this window"
