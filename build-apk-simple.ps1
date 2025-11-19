# Script build APK đơn giản bằng Gradle (không cần Android Studio)
# Sử dụng: .\build-apk-simple.ps1

Write-Host "========================================" -ForegroundColor Cyan
Write-Host "  Build APK - Shop Acc Game" -ForegroundColor Cyan
Write-Host "  (Sử dụng Gradle Command Line)" -ForegroundColor Cyan
Write-Host "========================================" -ForegroundColor Cyan
Write-Host ""

# Kiểm tra xem có trong thư mục gốc không
if (-not (Test-Path "frontend")) {
    Write-Host "Lỗi: Không tìm thấy thư mục frontend!" -ForegroundColor Red
    Write-Host "Vui lòng chạy script từ thư mục gốc của dự án." -ForegroundColor Yellow
    exit 1
}

# Bước 1: Build web app
Write-Host "[1/3] Đang build web app..." -ForegroundColor Yellow
Set-Location frontend
$env:NODE_OPTIONS = "--openssl-legacy-provider"
npm run build

if ($LASTEXITCODE -ne 0) {
    Write-Host "Lỗi: Build web app thất bại!" -ForegroundColor Red
    Set-Location ..
    exit 1
}

Write-Host "✓ Build web app thành công!" -ForegroundColor Green
Write-Host ""

# Bước 2: Sync với Capacitor
Write-Host "[2/3] Đang sync với Capacitor..." -ForegroundColor Yellow
npx cap sync

if ($LASTEXITCODE -ne 0) {
    Write-Host "Lỗi: Sync Capacitor thất bại!" -ForegroundColor Red
    Set-Location ..
    exit 1
}

Write-Host "✓ Sync Capacitor thành công!" -ForegroundColor Green
Write-Host ""

# Bước 3: Build APK bằng Gradle
Write-Host "[3/3] Đang build APK bằng Gradle..." -ForegroundColor Yellow
Set-Location android

# Kiểm tra xem có gradlew không
if (-not (Test-Path "gradlew.bat")) {
    Write-Host "Lỗi: Không tìm thấy gradlew.bat!" -ForegroundColor Red
    Write-Host "Vui lòng đảm bảo Android platform đã được thêm vào dự án." -ForegroundColor Yellow
    Set-Location ..\..
    exit 1
}

# Build APK debug
Write-Host "Đang chạy: .\gradlew.bat assembleDebug" -ForegroundColor Cyan
.\gradlew.bat assembleDebug

if ($LASTEXITCODE -ne 0) {
    Write-Host "Lỗi: Build APK thất bại!" -ForegroundColor Red
    Set-Location ..\..
    exit 1
}

Set-Location ..

# Kiểm tra xem APK đã được tạo chưa
$apkPath = "frontend\android\app\build\outputs\apk\debug\app-debug.apk"
if (Test-Path $apkPath) {
    $apkSize = (Get-Item $apkPath).Length / 1MB
    Write-Host ""
    Write-Host "========================================" -ForegroundColor Green
    Write-Host "  ✓ Build APK thành công!" -ForegroundColor Green
    Write-Host "========================================" -ForegroundColor Green
    Write-Host ""
    Write-Host "APK đã được tạo tại:" -ForegroundColor Cyan
    Write-Host "  $apkPath" -ForegroundColor White
    Write-Host ""
    Write-Host "Kích thước: $([math]::Round($apkSize, 2)) MB" -ForegroundColor Cyan
    Write-Host ""
    Write-Host "Bạn có thể cài đặt APK này vào thiết bị Android hoặc emulator." -ForegroundColor Yellow
    Write-Host ""
    
    # Hỏi xem có muốn mở thư mục không
    $openFolder = Read-Host "Bạn có muốn mở thư mục chứa APK không? (Y/N)"
    if ($openFolder -eq "Y" -or $openFolder -eq "y") {
        $apkDir = Split-Path -Parent $apkPath
        Invoke-Item $apkDir
    }
} else {
    Write-Host ""
    Write-Host "Cảnh báo: Không tìm thấy APK tại vị trí mong đợi." -ForegroundColor Yellow
    Write-Host "Vui lòng kiểm tra thư mục: frontend\android\app\build\outputs\apk\" -ForegroundColor Yellow
}

Set-Location ..

