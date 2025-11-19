# Script build app va mo Android Studio
# Su dung: .\build-and-open.ps1

Write-Host "========================================" -ForegroundColor Cyan
Write-Host "  Build App va Mo Android Studio" -ForegroundColor Cyan
Write-Host "========================================" -ForegroundColor Cyan
Write-Host ""

# Kiem tra xem co trong thu muc goc khong
if (-not (Test-Path "frontend")) {
    Write-Host "Loi: Khong tim thay thu muc frontend!" -ForegroundColor Red
    Write-Host "Vui long chay script tu thu muc goc cua du an." -ForegroundColor Yellow
    exit 1
}

# Buoc 1: Build web app
Write-Host "[1/3] Dang build web app..." -ForegroundColor Yellow
Set-Location frontend

$env:NODE_OPTIONS = "--openssl-legacy-provider"
npm run build

if ($LASTEXITCODE -ne 0) {
    Write-Host "Loi: Build web app that bai!" -ForegroundColor Red
    Set-Location ..
    exit 1
}

Write-Host "Build web app thanh cong!" -ForegroundColor Green
Write-Host ""

# Buoc 2: Sync voi Capacitor
Write-Host "[2/3] Dang sync voi Capacitor..." -ForegroundColor Yellow
npx cap sync

if ($LASTEXITCODE -ne 0) {
    Write-Host "Loi: Sync Capacitor that bai!" -ForegroundColor Red
    Set-Location ..
    exit 1
}

Write-Host "Sync Capacitor thanh cong!" -ForegroundColor Green
Write-Host ""

# Buoc 3: Mo Android Studio
Write-Host "[3/3] Dang mo Android Studio..." -ForegroundColor Yellow
Write-Host ""
Write-Host "Android Studio se mo du an Android" -ForegroundColor Cyan
Write-Host "De build APK: Build > Build Bundle(s) / APK(s) > Build APK(s)" -ForegroundColor White
Write-Host "Hoac su dung Gradle panel: app > Tasks > build > assembleDebug" -ForegroundColor White
Write-Host ""

npx cap open android

if ($LASTEXITCODE -ne 0) {
    Write-Host "Canh bao: Khong the mo Android Studio tu dong." -ForegroundColor Yellow
    Write-Host "Vui long mo thu cong: frontend/android trong Android Studio" -ForegroundColor Yellow
} else {
    Write-Host "Android Studio da duoc mo" -ForegroundColor Green
}

Set-Location ..

Write-Host ""
Write-Host "========================================" -ForegroundColor Cyan
Write-Host "  Hoan tat!" -ForegroundColor Green
Write-Host "========================================" -ForegroundColor Cyan
Write-Host ""
