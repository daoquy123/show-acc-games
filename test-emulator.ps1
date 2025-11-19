# Script nhanh để test trên Android Emulator
# Sử dụng: .\test-emulator.ps1

Write-Host "========================================" -ForegroundColor Cyan
Write-Host "  Test App trên Android Emulator" -ForegroundColor Cyan
Write-Host "========================================" -ForegroundColor Cyan
Write-Host ""

# Kiểm tra APK đã được build chưa
$apkPath = "frontend\android\app\build\outputs\apk\debug\app-debug.apk"
$envFile = "frontend\.env.production"

# Kiểm tra cấu hình
if (Test-Path $envFile) {
    $envContent = Get-Content $envFile -Raw
    if ($envContent -match "10.0.2.2") {
        Write-Host "✓ App đã được cấu hình cho Emulator (10.0.2.2)" -ForegroundColor Green
    } else {
        Write-Host "⚠ App chưa được cấu hình cho Emulator!" -ForegroundColor Yellow
        Write-Host "  Chạy: .\setup-app-connection.ps1 và chọn [1] Emulator" -ForegroundColor Yellow
        Write-Host ""
        $continue = Read-Host "Bạn có muốn tiếp tục không? (Y/N)"
        if ($continue -ne "Y" -and $continue -ne "y") {
            exit 0
        }
    }
} else {
    Write-Host "⚠ Chưa có file cấu hình!" -ForegroundColor Yellow
    Write-Host "  Chạy: .\setup-app-connection.ps1 trước" -ForegroundColor Yellow
    exit 1
}

# Kiểm tra APK
if (-not (Test-Path $apkPath)) {
    Write-Host "⚠ APK chưa được build!" -ForegroundColor Yellow
    Write-Host "  Chạy: .\setup-app-connection.ps1 để build APK" -ForegroundColor Yellow
    exit 1
}

Write-Host "✓ APK đã được build" -ForegroundColor Green
Write-Host ""

# Kiểm tra emulator có đang chạy không
Write-Host "Đang kiểm tra Android Emulator..." -ForegroundColor Yellow
$emulatorRunning = & adb devices 2>&1 | Select-String -Pattern "emulator" -Quiet

if (-not $emulatorRunning) {
    Write-Host "⚠ Emulator chưa được khởi động!" -ForegroundColor Yellow
    Write-Host ""
    Write-Host "Vui lòng:" -ForegroundColor Cyan
    Write-Host "  1. Mở Android Studio" -ForegroundColor White
    Write-Host "  2. Vào: Tools > Device Manager" -ForegroundColor White
    Write-Host "  3. Khởi động một emulator" -ForegroundColor White
    Write-Host ""
    $continue = Read-Host "Bạn đã khởi động emulator chưa? (Y/N)"
    if ($continue -ne "Y" -and $continue -ne "y") {
        exit 0
    }
} else {
    Write-Host "✓ Emulator đang chạy" -ForegroundColor Green
}

Write-Host ""

# Kiểm tra backend
Write-Host "Đang kiểm tra backend server..." -ForegroundColor Yellow
try {
    $response = Invoke-WebRequest -Uri "http://localhost:3001" -TimeoutSec 2 -ErrorAction Stop
    Write-Host "✓ Backend đang chạy" -ForegroundColor Green
} catch {
    Write-Host "⚠ Backend chưa chạy!" -ForegroundColor Yellow
    Write-Host ""
    Write-Host "Vui lòng khởi động backend trong terminal khác:" -ForegroundColor Cyan
    Write-Host "  .\start-backend.ps1" -ForegroundColor White
    Write-Host "  (hoặc: cd backend && . .\set-env.ps1 && npm run dev)" -ForegroundColor White
    Write-Host ""
    $continue = Read-Host "Bạn có muốn tiếp tục cài APK không? (Y/N)"
    if ($continue -ne "Y" -and $continue -ne "y") {
        exit 0
    }
}

Write-Host ""

# Cài APK
Write-Host "Đang cài APK vào emulator..." -ForegroundColor Yellow
Write-Host ""

$apkFullPath = Resolve-Path $apkPath
& adb install -r $apkFullPath

if ($LASTEXITCODE -eq 0) {
    Write-Host ""
    Write-Host "========================================" -ForegroundColor Green
    Write-Host "  ✓ APK đã được cài đặt thành công!" -ForegroundColor Green
    Write-Host "========================================" -ForegroundColor Green
    Write-Host ""
    Write-Host "Bây giờ bạn có thể:" -ForegroundColor Cyan
    Write-Host "  1. Mở app trên emulator" -ForegroundColor White
    Write-Host "  2. Test các chức năng" -ForegroundColor White
    Write-Host ""
    Write-Host "Lưu ý: Đảm bảo backend đang chạy!" -ForegroundColor Yellow
} else {
    Write-Host ""
    Write-Host "⚠ Có lỗi khi cài APK!" -ForegroundColor Yellow
    Write-Host "  Thử cách khác: Kéo thả APK vào cửa sổ emulator" -ForegroundColor Yellow
}

Write-Host ""

