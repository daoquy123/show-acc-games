# Script đơn giản để chạy backend sử dụng set-env.ps1
# Sử dụng: .\run-backend.ps1

Write-Host "========================================" -ForegroundColor Cyan
Write-Host "  Khởi động Backend Server" -ForegroundColor Cyan
Write-Host "========================================" -ForegroundColor Cyan
Write-Host ""

# Kiểm tra xem có trong thư mục gốc không
if (-not (Test-Path "backend")) {
    Write-Host "Lỗi: Không tìm thấy thư mục backend!" -ForegroundColor Red
    Write-Host "Vui lòng chạy script từ thư mục gốc của dự án." -ForegroundColor Yellow
    exit 1
}

# Unblock file set-env.ps1 nếu cần
$setEnvPath = "backend\set-env.ps1"
if (Test-Path $setEnvPath) {
    try {
        Unblock-File -Path $setEnvPath -ErrorAction SilentlyContinue
    } catch {
        # Ignore nếu đã unblock rồi
    }
}

# Chuyển đến thư mục backend
Set-Location backend

# Chạy set-env.ps1 (dot-source để giữ biến trong session)
Write-Host "Đang cấu hình environment variables..." -ForegroundColor Yellow
. .\set-env.ps1

Write-Host ""
Write-Host "Đang khởi động backend server..." -ForegroundColor Yellow
Write-Host ""

# Chạy backend
npm run dev

