# Script setup Appium cho testing
# Su dung: .\setup-appium.ps1

Write-Host "========================================" -ForegroundColor Cyan
Write-Host "  Setup Appium Testing Environment" -ForegroundColor Cyan
Write-Host "========================================" -ForegroundColor Cyan
Write-Host ""

# Kiem tra Node.js
Write-Host "[1/5] Kiem tra Node.js..." -ForegroundColor Yellow
$nodeVersion = node --version 2>&1
if ($LASTEXITCODE -ne 0) {
  Write-Host "Loi: Node.js chua duoc cai dat!" -ForegroundColor Red
  Write-Host "Vui long cai dat Node.js tu: https://nodejs.org" -ForegroundColor Yellow
  exit 1
}
Write-Host "Node.js version: $nodeVersion" -ForegroundColor Green
Write-Host ""

# Kiem tra Appium
Write-Host "[2/5] Kiem tra Appium..." -ForegroundColor Yellow
$appiumVersion = appium --version 2>&1
if ($LASTEXITCODE -ne 0) {
  Write-Host "Appium chua duoc cai dat. Dang cai dat..." -ForegroundColor Yellow
  npm install -g appium
  npm install -g @appium/uiautomator2-driver
}
else {
  Write-Host "Appium version: $appiumVersion" -ForegroundColor Green
}
Write-Host ""

# Kiem tra Android SDK
Write-Host "[3/5] Kiem tra Android SDK..." -ForegroundColor Yellow
$adbPath = Get-Command adb -ErrorAction SilentlyContinue
if (-not $adbPath) {
  Write-Host "Canh bao: Khong tim thay adb trong PATH" -ForegroundColor Yellow
  Write-Host "Vui long them Android SDK platform-tools vao PATH" -ForegroundColor Yellow
}
else {
  Write-Host "ADB found: $($adbPath.Source)" -ForegroundColor Green
}
Write-Host ""

# Kiem tra emulator/device
Write-Host "[4/5] Kiem tra emulator/device..." -ForegroundColor Yellow
$devices = & adb devices 2>&1 | Select-String -Pattern "device$"
if (-not $devices) {
  Write-Host "Canh bao: Khong tim thay emulator hoac device!" -ForegroundColor Yellow
  Write-Host "Vui long khoi dong emulator hoac ket noi device" -ForegroundColor Yellow
}
else {
  Write-Host "Tim thay device:" -ForegroundColor Green
  $devices | ForEach-Object { Write-Host "  $_" -ForegroundColor White }
}
Write-Host ""

# Kiem tra APK
Write-Host "[5/5] Kiem tra APK..." -ForegroundColor Yellow
$apkPath = "..\frontend\android\app\build\outputs\apk\debug\app-debug.apk"
if (-not (Test-Path $apkPath)) {
  Write-Host "Canh bao: APK chua duoc build!" -ForegroundColor Yellow
  Write-Host "Chay: ..\build-and-open.ps1 de build APK" -ForegroundColor Yellow
}
else {
  Write-Host "APK found: $apkPath" -ForegroundColor Green
}
Write-Host ""

# Cai dat dependencies
Write-Host "Dang cai dat dependencies..." -ForegroundColor Yellow
npm install

if ($LASTEXITCODE -eq 0) {
  Write-Host ""
  Write-Host "========================================" -ForegroundColor Green
  Write-Host "  Setup hoan tat!" -ForegroundColor Green
  Write-Host "========================================" -ForegroundColor Green
  Write-Host ""
  Write-Host "Buoc tiep theo:" -ForegroundColor Cyan
  Write-Host "  1. Khoi dong Appium server: appium" -ForegroundColor White
  Write-Host "  2. Chay tests: npm test" -ForegroundColor White
  Write-Host ""
}
else {
  Write-Host "Loi: Cai dat dependencies that bai!" -ForegroundColor Red
  exit 1
}


