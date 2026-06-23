# One-command deploy: GitHub push + Render setup
# If Chrome shows "Verify Session", complete sign-in there, then re-run this script.
$ErrorActionPreference = "Continue"
$ProjectDir = Split-Path -Parent $MyInvocation.MyCommand.Path
Set-Location $ProjectDir

Write-Host "=== MyBuddy LeafLock Go Live ===" -ForegroundColor Cyan
Write-Host "GitHub repo: https://github.com/leaflock420-weedman/mybuddy-leaflock"
Write-Host ""

& "$ProjectDir\tools\device-auth-push.ps1"
if ($LASTEXITCODE -ne 0) {
  Write-Host ""
  Write-Host "Auth needs a quick manual step in Chrome:" -ForegroundColor Yellow
  Write-Host "1. Chrome opens github.com/login/device"
  Write-Host "2. Complete Verify Session / password if prompted"
  Write-Host "3. Click Continue as leaflock420-weedman"
  Write-Host "4. Click Authorize your device"
  Write-Host "5. Re-run: .\GO-LIVE.ps1"
  Write-Host ""
  Start-Process "https://github.com/login/device"
  exit 1
}

Write-Host ""
Write-Host "Site pushed. Connect Render:" -ForegroundColor Green
Write-Host "https://dashboard.render.com/blueprint/new?repo=https://github.com/leaflock420-weedman/mybuddy-leaflock"
Start-Process "https://dashboard.render.com/blueprint/new?repo=https://github.com/leaflock420-weedman/mybuddy-leaflock"