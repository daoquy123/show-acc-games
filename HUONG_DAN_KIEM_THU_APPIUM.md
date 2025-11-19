# Hướng dẫn Kiểm thử Appium - Thứ tự các bước

## Thứ tự các bước chạy Appium Testing

### Bước 1: Khởi động MongoDB
- Đảm bảo MongoDB đang chạy
- Nếu chưa chạy, khởi động MongoDB service

---

### Bước 2: Khởi động Backend Server
Mở **Terminal 1**:
```powershell
.\run-backend.ps1
```
Hoặc:
```powershell
cd backend
. .\set-env.ps1
npm run dev
```
netstat -ano | findstr :3001
taskkill /PID 716 /F
**Đợi backend khởi động xong** (sẽ hiển thị "Server listening on...")

---

### Bước 3: Khởi động Android Emulator
- Mở **Android Studio**
- Vào: **Tools > Device Manager**
- Chọn emulator và nhấn **▶ Play** để khởi động
- **Đợi emulator khởi động hoàn toàn**

---

### Bước 4: Cài APK vào Emulator (TÙY CHỌN - Appium sẽ tự động cài)
**Lưu ý:** Appium sẽ tự động cài đặt và mở app khi chạy test. Bước này chỉ cần thiết nếu bạn muốn test app thủ công trước.

Nếu muốn cài APK trước (tùy chọn):
Mở **Terminal 2**:
```powershell
.\install-and-run-apk.ps1
```
Hoặc:
```powershell
adb install -r frontend\android\app\build\outputs\apk\debug\app-debug.apk
```

**Quan trọng:** 
- ✅ **KHÔNG CẦN** mở app thủ công trên emulator
- ✅ Appium sẽ **TỰ ĐỘNG** cài đặt và mở app khi chạy `npm test`
- ✅ Chỉ cần đảm bảo emulator đã khởi động và APK đã được build

---

### Bước 5: Setup Appium (chỉ làm 1 lần đầu)
Mở **Terminal 3**:
```powershell
cd appium-tests
.\setup-appium.ps1
```

Script này sẽ:
- Kiểm tra Node.js
- Cài đặt Appium (nếu chưa có)
- Cài đặt dependencies
- Kiểm tra emulator/device

**Lưu ý:** Chỉ cần setup 1 lần đầu, các lần sau bỏ qua bước này.

---

### Bước 6: Khởi động Appium Server
Trong **Terminal 3** (sau khi setup xong, hoặc bỏ qua setup nếu đã làm rồi):
```powershell
appium
```

**Đợi Appium khởi động xong** (sẽ hiển thị "Appium REST http interface listener started on 0.0.0.0:4723")

**Kiểm tra Appium đã chạy:**
- Mở browser: `http://localhost:4723`
- Nếu truy cập được = Appium đang chạy

**Lưu ý:** 
- Nếu gặp lỗi "address already in use" = Appium đã chạy rồi, không cần chạy lại
- Kiểm tra: Mở browser `http://localhost:4723` - nếu truy cập được = Appium đang chạy
- Giữ terminal này chạy liên tục, không đóng
- Xem phần Troubleshooting bên dưới để xử lý lỗi port

---

### Bước 7: Chạy Tests
Mở **Terminal 4** (mới):
```powershell
cd appium-tests
npm test
```

Hoặc chạy một test case cụ thể:
```powershell
node test-register.js --test=TC_REG_001
```

**Khi chạy `npm test`, Appium sẽ:**
1. ✅ Tự động cài đặt APK (nếu chưa có)
2. ✅ Tự động mở app
3. ✅ Bắt đầu chạy tests
4. ✅ Chụp screenshots và lưu logs

**Bạn KHÔNG CẦN:**
- ❌ Mở app thủ công trên emulator
- ❌ Cài APK trước (trừ khi muốn test thủ công)
- ❌ Làm gì khác, chỉ cần chạy `npm test`

---

## Tóm tắt nhanh - Thứ tự mở Terminal

### Bước 1: MongoDB
- Đảm bảo MongoDB đang chạy (service hoặc manual)

### Terminal 1: Backend Server
```powershell
.\run-backend.ps1
```
**Giữ terminal này chạy liên tục**

### Bước 2: Android Emulator
- Mở Android Studio
- Tools > Device Manager
- Khởi động emulator

### Terminal 2: Cài APK (TÙY CHỌN - Appium tự động cài)
```powershell
.\install-and-run-apk.ps1
```
**Lưu ý:** Bước này là tùy chọn. Appium sẽ tự động cài APK khi chạy test. Chỉ cần chạy nếu muốn test app thủ công trước.

### Terminal 3: Appium Server
```powershell
appium
```
**Giữ terminal này chạy liên tục**

**Kiểm tra Appium đã chạy:**
- Mở browser: `http://localhost:4723`
- Hoặc xem terminal hiển thị "listener started"

### Terminal 4: Chạy Tests
```powershell
cd appium-tests
npm test
```
**Chạy tests, có thể đóng sau khi xong**

---

## Kiểm tra trước khi chạy Tests

### 1. Kiểm tra Backend đang chạy
```powershell
curl http://localhost:3001
```
Hoặc mở browser: `http://localhost:3001`

### 2. Kiểm tra Emulator/Device
```powershell
adb devices
```
Phải thấy device trong danh sách

### 3. Kiểm tra Appium Server
Mở browser: `http://localhost:4723`
Hoặc kiểm tra terminal Appium có hiển thị "listener started"

### 4. Kiểm tra APK đã cài (TÙY CHỌN)
```powershell
adb shell pm list packages | Select-String shopaccgame
```
**Lưu ý:** Không cần kiểm tra này vì Appium sẽ tự động cài APK khi chạy test.

---

## Lưu ý quan trọng

1. **Thứ tự bắt buộc:**
   ```
   MongoDB → Backend → Emulator → (Cài APK - TÙY CHỌN) → Appium Server → Tests
   ```
   
   **Lưu ý:** Appium sẽ tự động cài đặt và mở app, không cần mở app thủ công!

2. **Không đóng các terminal:**
   - **Terminal 1 (Backend)** - Phải chạy liên tục
   - **Terminal 3 (Appium Server)** - Phải chạy liên tục
   - **Terminal 2 (Cài APK)** - Tùy chọn, Appium tự động cài
   - **Terminal 4 (Tests)** - Chạy xong có thể đóng

3. **Kiểm tra trước khi chạy tests:**
   - ✅ MongoDB đang chạy
   - ✅ Backend đang chạy (http://localhost:3001)
   - ✅ Emulator đã khởi động hoàn toàn
   - ✅ APK đã được build (file `app-debug.apk` tồn tại)
   - ✅ Appium server đang chạy (http://localhost:4723)
   
   **Lưu ý:** Không cần cài APK trước, Appium sẽ tự động cài và mở app!

4. **Nếu có lỗi:**
   - Kiểm tra từng bước một
   - Xem log trong terminal để biết lỗi cụ thể
   - Xem phần Troubleshooting bên dưới

---

## Script tự động (Tùy chọn)

Nếu muốn tự động hóa, có thể tạo script để:
1. Khởi động MongoDB
2. Khởi động Backend
3. Khởi động Emulator
4. Khởi động Appium
5. Chạy Tests

Nhưng khuyến nghị chạy thủ công để dễ debug khi có lỗi.

---

## Troubleshooting

### Lỗi: "address already in use 0.0.0.0:4723"
**Nguyên nhân:** Port 4723 đã được sử dụng (Appium đã chạy ở đâu đó)

**Giải pháp:**
1. Kiểm tra Appium đã chạy chưa:
   ```powershell
   # Mở browser
   http://localhost:4723
   ```
   Nếu truy cập được = Appium đang chạy, không cần chạy lại

2. Tìm và dừng process Appium cũ:
   ```powershell
   # Tìm process
   Get-Process | Where-Object {$_.ProcessName -like "*node*"} | Select-Object Id, ProcessName
   
   # Hoặc dùng Task Manager:
   # Ctrl+Shift+Esc > Tìm "node" hoặc "Appium" > End Task
   ```

3. Dùng port khác (nếu cần):
   ```powershell
   appium -p 4724
   ```
   Sau đó cập nhật port trong `test-register.js`:
   ```javascript
   hostname: 'localhost',
   port: 4724,  // Thay đổi từ 4723
   ```

### Lỗi: "Cannot connect to Appium"
- Đảm bảo Appium server đang chạy (Terminal 3)
- Kiểm tra port 4723 có bị chiếm không
- Kiểm tra firewall có chặn không

### Lỗi: "No devices found" hoặc "Unable to find device with OS X.X"
- Đảm bảo emulator đã khởi động hoàn toàn
- Chạy `adb devices` để kiểm tra
- Phải thấy device trong danh sách (không phải "offline")
- **Lỗi version không khớp:** File `test-register.js` đã được cấu hình để tự động detect version, không cần chỉ định `platformVersion`

### Lỗi: "Unable to find an active device or emulator with OS 11.0"
**Nguyên nhân:** Test đang yêu cầu Android 11.0 nhưng emulator đang chạy version khác (ví dụ: Android 16)

**Giải pháp:** 
- File `test-register.js` đã được cập nhật để tự động detect version
- Không cần chỉ định `platformVersion` trong capabilities
- Appium sẽ tự động sử dụng version của emulator đang chạy

### Lỗi: "Cannot find APK"
- Đảm bảo APK đã được build: `.\build-apk.ps1`
- Kiểm tra đường dẫn trong `test-register.js`
- Đường dẫn mặc định: `../frontend/android/app/build/outputs/apk/debug/app-debug.apk`

### Lỗi: "Cannot connect to backend"
- Đảm bảo backend đang chạy (Terminal 1)
- Kiểm tra `http://localhost:3001`
- Đảm bảo MongoDB đang chạy

### Lỗi: "Appium is not recognized"
- Cài đặt Appium:
  ```powershell
  npm install -g appium
  npm install -g @appium/uiautomator2-driver
  ```
- Hoặc chạy: `cd appium-tests && .\setup-appium.ps1`


