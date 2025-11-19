# Script chay Appium tests - Kiem tra va huong dan
# Su dung: .\run-appium-tests.ps1

Write-Host "========================================" -ForegroundColor Cyan
Write-Host "  Kiem tra moi truong truoc khi test" -ForegroundColor Cyan
Write-Host "========================================" -ForegroundColor Cyan
Write-Host ""

$allReady = $true

# Kiem tra Backend
Write-Host "[1/5] Kiem tra Backend..." -ForegroundColor Yellow
try {
  $response = Invoke-WebRequest -Uri "http://localhost:3001" -TimeoutSec 2 -ErrorAction Stop
  Write-Host "  Backend dang chay" -ForegroundColor Green
}
catch {
  Write-Host "  Backend chua chay!" -ForegroundColor Red
  Write-Host "  Chay: .\run-backend.ps1 trong terminal khac" -ForegroundColor Yellow
  $allReady = $false
}
Write-Host ""

# Kiem tra Emulator/Device
Write-Host "[2/5] Kiem tra Emulator/Device..." -ForegroundColor Yellow
$devices = & adb devices 2>&1 | Select-String -Pattern "device$"
if ($devices) {
  Write-Host "  Tim thay device:" -ForegroundColor Green
  $devices | ForEach-Object { Write-Host "    $_" -ForegroundColor White }
}
else {
  Write-Host "  Khong tim thay device!" -ForegroundColor Red
  Write-Host "  Khoi dong emulator trong Android Studio" -ForegroundColor Yellow
  $allReady = $false
}
Write-Host ""

# Kiem tra Appium Server
Write-Host "[3/5] Kiem tra Appium Server..." -ForegroundColor Yellow
try {
  $appiumResponse = Invoke-WebRequest -Uri "http://localhost:4723" -TimeoutSec 2 -ErrorAction Stop
  Write-Host "  Appium Server dang chay" -ForegroundColor Green
}
catch {
  Write-Host "  Appium Server chua chay!" -ForegroundColor Red
  Write-Host "  Chay: appium trong terminal khac" -ForegroundColor Yellow
  $allReady = $false
}
Write-Host ""

# Kiem tra APK
Write-Host "[4/5] Kiem tra APK..." -ForegroundColor Yellow
$apkPath = "frontend\android\app\build\outputs\apk\debug\app-debug.apk"
if (Test-Path $apkPath) {
  Write-Host "  APK da duoc build" -ForegroundColor Green
}
else {
  Write-Host "  APK chua duoc build!" -ForegroundColor Red
  Write-Host "  Chay: .\build-and-open.ps1 de build APK" -ForegroundColor Yellow
  $allReady = $false
}
Write-Host ""

# Kiem tra Appium tests
Write-Host "[5/5] Kiem tra Appium tests..." -ForegroundColor Yellow
if (Test-Path "appium-tests") {
  Write-Host "  Thu muc tests ton tai" -ForegroundColor Green
  if (Test-Path "appium-tests\node_modules") {
    Write-Host "  Dependencies da duoc cai dat" -ForegroundColor Green
  }
  else {
    Write-Host "  Dependencies chua duoc cai dat!" -ForegroundColor Yellow
    Write-Host "  Chay: cd appium-tests && npm install" -ForegroundColor Yellow
  }
}
else {
  Write-Host "  Thu muc tests khong ton tai!" -ForegroundColor Red
  $allReady = $false
}
Write-Host ""

# Ket qua
Write-Host "========================================" -ForegroundColor Cyan
if ($allReady) {
  Write-Host "  Tat ca da san sang!" -ForegroundColor Green
  Write-Host "========================================" -ForegroundColor Cyan
  Write-Host ""
  Write-Host "Chay tests:" -ForegroundColor Cyan
  Write-Host "  cd appium-tests" -ForegroundColor White
  Write-Host "  npm test" -ForegroundColor White
  Write-Host ""
    
  $runNow = Read-Host "Ban co muon chay tests ngay bay gio? (Y/N)"
  if ($runNow -eq "Y" -or $runNow -eq "y") {
    Set-Location appium-tests
    npm test
    Set-Location ..
  }
}
else {
  Write-Host "  Co mot so van de can giai quyet!" -ForegroundColor Red
  Write-Host "========================================" -ForegroundColor Cyan
  Write-Host ""
  Write-Host "Thu tu can lam:" -ForegroundColor Yellow
  Write-Host "  1. Khoi dong MongoDB" -ForegroundColor White
  Write-Host "  2. Chay backend: .\run-backend.ps1" -ForegroundColor White
  Write-Host "  3. Khoi dong emulator trong Android Studio" -ForegroundColor White
  Write-Host "  4. Chay Appium server: appium" -ForegroundColor White
  Write-Host "  5. Chay tests: cd appium-tests && npm test" -ForegroundColor White
  Write-Host ""
}


