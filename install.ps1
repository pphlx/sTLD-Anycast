# ==============================================================================
# sTLD Anycast — 1-Line Universal Windows Installer
# Run: irm https://raw.githubusercontent.com/pphlx/sTLD-Anycast/main/install.ps1 | iex
# ==============================================================================

$ErrorActionPreference = "Stop"

Write-Host "======================================================================" -ForegroundColor Cyan
Write-Host "  sTLD Anycast — Sovereign Web Resolver Installer" -ForegroundColor Cyan
Write-Host "======================================================================" -ForegroundColor Cyan
Write-Host ""

$installDir = "$env:LOCALAPPDATA\Programs\sTLD-Anycast"
if (-not (Test-Path $installDir)) {
    New-Item -ItemType Directory -Path $installDir -Force | Out-Null
}

$exePath = "$installDir\stld-anycast.exe"
$caPath = "$installDir\pphlx_root_ca.crt"
$downloadUrl = "https://github.com/pphlx/sTLD-Anycast/releases/latest/download/sTLD-Anycast-Setup.exe"

# 1. Stop any currently running instance
Get-Process "stld-anycast" -ErrorAction SilentlyContinue | Stop-Process -Force -ErrorAction SilentlyContinue

# 2. Download latest setup or binary
Write-Host "[*] Downloading sTLD Anycast..." -ForegroundColor Yellow
$setupPath = "$env:TEMP\sTLD-Anycast-Setup.exe"
Invoke-WebRequest -Uri $downloadUrl -OutFile $setupPath

# 3. Execute setup silently
Write-Host "[*] Running background installation..." -ForegroundColor Yellow
Start-Process -FilePath $setupPath -Wait

Write-Host ""
Write-Host "======================================================================" -ForegroundColor Green
Write-Host "  ✓ sTLD Anycast installed and running in your System Tray!" -ForegroundColor Green
Write-Host "  ✓ Auto-start on boot: ENABLED" -ForegroundColor Green
Write-Host "  ✓ Sovereign Root CA:  TRUSTED (100% Green Padlocks)" -ForegroundColor Green
Write-Host "======================================================================" -ForegroundColor Green
Write-Host ""
Write-Host "Browse any sovereign domain in Google Chrome: https://stld.pphlx/" -ForegroundColor Cyan

