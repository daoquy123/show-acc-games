# Script tu dong cau hinh IP va rebuild app
# Su dung: .\setup-app-connection.ps1

Write-Host "========================================" -ForegroundColor Cyan
Write-Host "  Cau hinh App ket noi Backend" -ForegroundColor Cyan
Write-Host "========================================" -ForegroundColor Cyan
Write-Host ""

Write-Host "Ban se test app tren:" -ForegroundColor Yellow
Write-Host "  [1] Android Emulator" -ForegroundColor White
Write-Host "  [2] Thiet bi Android that" -ForegroundColor White
Write-Host ""
$deviceType = Read-Host "Chon loai thiet bi (1 hoac 2, mac dinh la 2)"

if ([string]::IsNullOrWhiteSpace($deviceType)) {
    $deviceType = "2"
}

$backendURL = ""

if ($deviceType -eq "1") {
    $backendURL = "http://10.0.2.2:3001"
    Write-Host ""
    Write-Host "Da chon: Android Emulator (10.0.2.2)" -ForegroundColor Green
}
else {
    Write-Host ""
    Write-Host "Dang lay IP cua may tinh..." -ForegroundColor Yellow
    
    $ipAddresses = Get-NetIPAddress -AddressFamily IPv4 | Where-Object {
        $_.IPAddress -notlike "127.*" -and 
        $_.IPAddress -notlike "169.254.*" -and
        $_.IPAddress -notlike "192.168.46.*"
    } | Select-Object -ExpandProperty IPAddress
    
    if ($ipAddresses.Count -eq 0) {
        Write-Host "Loi: Khong tim thay IP address!" -ForegroundColor Red
        exit 1
    }
    
    Write-Host ""
    Write-Host "Tim thay cac IP addresses:" -ForegroundColor Cyan
    $index = 1
    $ipList = @()
    foreach ($ip in $ipAddresses) {
        Write-Host "  [$index] $ip" -ForegroundColor White
        $ipList += $ip
        $index++
    }
    
    Write-Host ""
    $selectedIndex = Read-Host "Chon IP de su dung (nhap so, mac dinh la 1)"
    
    if ([string]::IsNullOrWhiteSpace($selectedIndex)) {
        $selectedIndex = 1
    }
    else {
        $selectedIndex = [int]$selectedIndex
    }
    
    if ($selectedIndex -lt 1 -or $selectedIndex -gt $ipList.Count) {
        Write-Host "Loi: Lua chon khong hop le!" -ForegroundColor Red
        exit 1
    }
    
    $selectedIP = $ipList[$selectedIndex - 1]
    $backendURL = "http://$selectedIP:3001"
    Write-Host ""
    Write-Host "Da chon IP: $selectedIP" -ForegroundColor Green
}

Write-Host "  Backend URL: $backendURL" -ForegroundColor Cyan
Write-Host ""

# Tao file .env.production
Write-Host "Dang cap nhat cau hinh app..." -ForegroundColor Yellow
$envFile = "frontend\.env.production"
$envContent = "VUE_APP_URL=$backendURL`n"

try {
    Set-Content -Path $envFile -Value $envContent -Encoding UTF8
    Write-Host "Da cap nhat file: $envFile" -ForegroundColor Green
}
catch {
    Write-Host "Loi: Khong the tao file .env.production!" -ForegroundColor Red
    exit 1
}

Write-Host ""

# Build web app
Write-Host "Dang build web app..." -ForegroundColor Yellow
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

# Sync voi Capacitor
Write-Host "Dang sync voi Capacitor..." -ForegroundColor Yellow
npx cap sync

if ($LASTEXITCODE -ne 0) {
    Write-Host "Loi: Sync Capacitor that bai!" -ForegroundColor Red
    Set-Location ..
    exit 1
}

Write-Host "Sync Capacitor thanh cong!" -ForegroundColor Green
Write-Host ""

# Build APK
Write-Host "Dang build APK..." -ForegroundColor Yellow
Set-Location android

if (-not (Test-Path "gradlew.bat")) {
    Write-Host "Loi: Khong tim thay gradlew.bat!" -ForegroundColor Red
    Set-Location ..\..
    exit 1
}

.\gradlew.bat assembleDebug

if ($LASTEXITCODE -ne 0) {
    Write-Host "Loi: Build APK that bai!" -ForegroundColor Red
    Set-Location ..\..
    exit 1
}

Set-Location ..\..

# Kiem tra APK
$apkPath = "frontend\android\app\build\outputs\apk\debug\app-debug.apk"
if (Test-Path $apkPath) {
    $apkSize = (Get-Item $apkPath).Length / 1MB
    Write-Host ""
    Write-Host "========================================" -ForegroundColor Green
    Write-Host "  Hoan tat!" -ForegroundColor Green
    Write-Host "========================================" -ForegroundColor Green
    Write-Host ""
    Write-Host "APK location: $apkPath" -ForegroundColor Cyan
    Write-Host "Kich thuoc: $([math]::Round($apkSize, 2)) MB" -ForegroundColor Cyan
    Write-Host ""
}
else {
    Write-Host ""
    Write-Host "Canh bao: Khong tim thay APK!" -ForegroundColor Yellow
}

Write-Host ""
