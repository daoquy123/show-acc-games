# Script build APK tu dong
# Su dung: .\build-apk.ps1

Write-Host "========================================" -ForegroundColor Cyan
Write-Host "  Build APK tu dong" -ForegroundColor Cyan
Write-Host "========================================" -ForegroundColor Cyan
Write-Host ""

# Kiem tra xem co trong thu muc goc khong
if (-not (Test-Path "frontend")) {
    Write-Host "Loi: Khong tim thay thu muc frontend!" -ForegroundColor Red
    Write-Host "Vui long chay script tu thu muc goc cua du an." -ForegroundColor Yellow
    exit 1
}

# Buoc 1: Build web app
Write-Host "[1/4] Dang build web app..." -ForegroundColor Yellow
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
Write-Host "[2/4] Dang sync voi Capacitor..." -ForegroundColor Yellow
npx cap sync

if ($LASTEXITCODE -ne 0) {
    Write-Host "Loi: Sync Capacitor that bai!" -ForegroundColor Red
    Set-Location ..
    exit 1
}

Write-Host "Sync Capacitor thanh cong!" -ForegroundColor Green
Write-Host ""

# Buoc 3: Build APK bang Gradle
Write-Host "[3/4] Dang build APK bang Gradle..." -ForegroundColor Yellow
Set-Location android

if (-not (Test-Path "gradlew.bat")) {
    Write-Host "Loi: Khong tim thay gradlew.bat!" -ForegroundColor Red
    Write-Host "Vui long dam bao Android platform da duoc them vao du an." -ForegroundColor Yellow
    Set-Location ..\..
    exit 1
}

Write-Host "Dang chay: .\gradlew.bat assembleDebug" -ForegroundColor Cyan
.\gradlew.bat assembleDebug

if ($LASTEXITCODE -ne 0) {
    Write-Host "Loi: Build APK that bai!" -ForegroundColor Red
    Set-Location ..\..
    exit 1
}

Set-Location ..\..

# Buoc 4: Kiem tra APK
Write-Host "[4/4] Dang kiem tra APK..." -ForegroundColor Yellow
$apkPath = "frontend\android\app\build\outputs\apk\debug\app-debug.apk"

if (Test-Path $apkPath) {
    $apkSize = (Get-Item $apkPath).Length / 1MB
    Write-Host ""
    Write-Host "========================================" -ForegroundColor Green
    Write-Host "  Build APK thanh cong!" -ForegroundColor Green
    Write-Host "========================================" -ForegroundColor Green
    Write-Host ""
    Write-Host "APK location:" -ForegroundColor Cyan
    Write-Host "  $apkPath" -ForegroundColor White
    Write-Host "  Kich thuoc: $([math]::Round($apkSize, 2)) MB" -ForegroundColor White
    Write-Host ""
    
    # Hoi xem co muon mo thu muc khong
    $openFolder = Read-Host "Ban co muon mo thu muc chua APK khong? (Y/N)"
    if ($openFolder -eq "Y" -or $openFolder -eq "y") {
        $apkDir = Split-Path -Parent $apkPath
        Invoke-Item $apkDir
    }
} else {
    Write-Host ""
    Write-Host "Canh bao: Khong tim thay APK tai vi tri mong doi." -ForegroundColor Yellow
    Write-Host "Vui long kiem tra thu muc: frontend\android\app\build\outputs\apk\" -ForegroundColor Yellow
}

Write-Host ""
