# Script khởi động backend với cấu hình đúng
# Sử dụng: .\start-backend.ps1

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

# Set environment variables
Write-Host "Đang cấu hình environment variables..." -ForegroundColor Yellow

$env:PORT = '3001'
$env:HOST = 'localhost'
$env:CLIENT_URL = 'localhost:8080'
$env:DB_CONNECTION = 'mongodb'
$env:DB_HOST = 'localhost'
$env:DB_PORT = '27017'
$env:DB_NAME = 'shopgame'
$env:SESSION_SECRET = 'test'
$env:JWT_SECRET = 'dev-secret-key'
$env:NODE_ENV = 'development'

Write-Host "✓ Environment variables đã được cấu hình" -ForegroundColor Green
Write-Host ""
Write-Host "Cấu hình:" -ForegroundColor Cyan
Write-Host "  PORT: $env:PORT" -ForegroundColor White
Write-Host "  HOST: $env:HOST (sẽ bind vào 0.0.0.0 để cho phép kết nối từ mạng)" -ForegroundColor White
Write-Host "  DB: $env:DB_HOST`:$env:DB_PORT/$env:DB_NAME" -ForegroundColor White
Write-Host "  NODE_ENV: $env:NODE_ENV" -ForegroundColor White
Write-Host ""

# Lấy IP để hiển thị
$ipAddresses = Get-NetIPAddress -AddressFamily IPv4 | Where-Object {
    $_.IPAddress -notlike "127.*" -and 
    $_.IPAddress -notlike "169.254.*" -and
    $_.IPAddress -notlike "192.168.46.*"
} | Select-Object -First 1 -ExpandProperty IPAddress

if ($ipAddresses) {
    Write-Host "App có thể kết nối qua:" -ForegroundColor Cyan
    Write-Host "  http://$ipAddresses`:3001" -ForegroundColor White
    Write-Host ""
}

Write-Host "Đang khởi động server..." -ForegroundColor Yellow
Write-Host ""

# Khởi động server
npm run dev

