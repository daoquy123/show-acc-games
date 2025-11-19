# Script cai dat va chay APK
# Su dung: .\install-and-run-apk.ps1

Write-Host "========================================" -ForegroundColor Cyan
Write-Host "  Cai dat va chay APK" -ForegroundColor Cyan
Write-Host "========================================" -ForegroundColor Cyan
Write-Host ""

# Duong dan APK
$apkPath = "frontend\android\app\build\outputs\apk\debug\app-debug.apk"

# Kiem tra APK co ton tai khong
if (-not (Test-Path $apkPath)) {
    Write-Host "Loi: Khong tim thay APK tai $apkPath" -ForegroundColor Red
    Write-Host ""
    Write-Host "Vui long build APK truoc:" -ForegroundColor Yellow
    Write-Host "  .\setup-app-connection.ps1" -ForegroundColor White
    exit 1
}

Write-Host "APK: $apkPath" -ForegroundColor Cyan
Write-Host ""

# Kiem tra thiet bi/emulator
Write-Host "Dang kiem tra thiet bi/emulator..." -ForegroundColor Yellow
$devices = & adb devices 2>&1 | Select-String -Pattern "device$"

if (-not $devices) {
    Write-Host "Khong tim thay thiet bi/emulator da ket noi!" -ForegroundColor Yellow
    Write-Host ""
    Write-Host "Vui long:" -ForegroundColor Cyan
    Write-Host "  1. Khoi dong Android Emulator trong Android Studio" -ForegroundColor White
    Write-Host "  2. Hoac ket noi thiet bi Android qua USB va bat USB Debugging" -ForegroundColor White
    Write-Host ""
    Write-Host "Sau do chay lai: adb devices" -ForegroundColor Yellow
    exit 1
}

Write-Host "Tim thay thiet bi/emulator:" -ForegroundColor Green
$devices | ForEach-Object { Write-Host "  $_" -ForegroundColor White }
Write-Host ""

# Cai dat APK
Write-Host "Dang cai dat APK..." -ForegroundColor Yellow
$apkFullPath = Resolve-Path $apkPath
& adb install -r $apkFullPath

if ($LASTEXITCODE -ne 0) {
    Write-Host "Loi: Khong the cai dat APK" -ForegroundColor Red
    Write-Host ""
    Write-Host "Thu cac cach sau:" -ForegroundColor Yellow
    Write-Host "  1. Go app cu: adb uninstall com.shopaccgame.app" -ForegroundColor White
    Write-Host "  2. Cai lai: adb install $apkPath" -ForegroundColor White
    exit 1
}

Write-Host "APK da duoc cai dat thanh cong" -ForegroundColor Green
Write-Host ""

# Mo app
Write-Host "Dang mo app..." -ForegroundColor Yellow
& adb shell monkey -p com.shopaccgame.app -c android.intent.category.LAUNCHER 1

if ($LASTEXITCODE -eq 0) {
    Write-Host "App da duoc mo" -ForegroundColor Green
} else {
    Write-Host "Khong the mo app tu dong" -ForegroundColor Yellow
    Write-Host "  Vui long mo app thu cong tu launcher" -ForegroundColor White
}

Write-Host ""
Write-Host "========================================" -ForegroundColor Cyan
Write-Host "  Hoan tat!" -ForegroundColor Green
Write-Host "========================================" -ForegroundColor Cyan
Write-Host ""
Write-Host "Luu y: Dam bao backend dang chay!" -ForegroundColor Yellow
Write-Host "  .\run-backend.ps1" -ForegroundColor White
Write-Host ""
