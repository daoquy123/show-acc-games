# Script để bật animations trên Android Emulator
# Giúp thấy rõ các thao tác khi chạy Appium tests
# Sử dụng: .\enable-animations.ps1

Write-Host "========================================" -ForegroundColor Cyan
Write-Host "  Bật Animations trên Android Emulator" -ForegroundColor Cyan
Write-Host "========================================" -ForegroundColor Cyan
Write-Host ""

# Kiểm tra device có đang kết nối không
Write-Host "Đang kiểm tra device/emulator..." -ForegroundColor Yellow
$devices = & adb devices 2>&1 | Select-String -Pattern "device$"

if (-not $devices) {
  Write-Host "❌ Không tìm thấy device/emulator!" -ForegroundColor Red
  Write-Host ""
  Write-Host "Vui lòng:" -ForegroundColor Yellow
  Write-Host "  1. Khởi động Android Emulator trong Android Studio" -ForegroundColor White
  Write-Host "  2. Hoặc kết nối thiết bị Android qua USB" -ForegroundColor White
  Write-Host ""
  Write-Host "Sau đó chạy lại: adb devices" -ForegroundColor Yellow
  exit 1
}

Write-Host "✅ Tìm thấy device:" -ForegroundColor Green
$devices | ForEach-Object { Write-Host "  $_" -ForegroundColor White }
Write-Host ""

# Kiểm tra trạng thái hiện tại
Write-Host "Trạng thái animations hiện tại:" -ForegroundColor Cyan
$windowScale = & adb shell settings get global window_animation_scale 2>&1 | Out-String
$transitionScale = & adb shell settings get global transition_animation_scale 2>&1 | Out-String
$animatorScale = & adb shell settings get global animator_duration_scale 2>&1 | Out-String

Write-Host "  Window animation scale: $($windowScale.Trim())" -ForegroundColor White
Write-Host "  Transition animation scale: $($transitionScale.Trim())" -ForegroundColor White
Write-Host "  Animator duration scale: $($animatorScale.Trim())" -ForegroundColor White
Write-Host ""

# Bật animations
Write-Host "Đang bật animations..." -ForegroundColor Yellow

$result1 = & adb shell settings put global window_animation_scale 1 2>&1
$result2 = & adb shell settings put global transition_animation_scale 1 2>&1
$result3 = & adb shell settings put global animator_duration_scale 1 2>&1

# Kiểm tra lại
Write-Host ""
Write-Host "Trạng thái animations sau khi bật:" -ForegroundColor Cyan
$windowScaleAfter = & adb shell settings get global window_animation_scale 2>&1 | Out-String
$transitionScaleAfter = & adb shell settings get global transition_animation_scale 2>&1 | Out-String
$animatorScaleAfter = & adb shell settings get global animator_duration_scale 2>&1 | Out-String

Write-Host "  Window animation scale: $($windowScaleAfter.Trim())" -ForegroundColor White
Write-Host "  Transition animation scale: $($transitionScaleAfter.Trim())" -ForegroundColor White
Write-Host "  Animator duration scale: $($animatorScaleAfter.Trim())" -ForegroundColor White
Write-Host ""

if ($windowScaleAfter.Trim() -eq "1.0" -or $windowScaleAfter.Trim() -eq "1") {
  Write-Host "✅ Đã bật animations thành công!" -ForegroundColor Green
  Write-Host ""
  Write-Host "Bây giờ bạn có thể chạy Appium tests và sẽ thấy rõ các thao tác:" -ForegroundColor Cyan
  Write-Host "  cd appium-tests" -ForegroundColor White
  Write-Host "  npm test" -ForegroundColor White
}
else {
  Write-Host "⚠️  Có thể đã có lỗi khi bật animations" -ForegroundColor Yellow
  Write-Host "Thử bật thủ công qua Settings trong emulator" -ForegroundColor Yellow
}

Write-Host ""




