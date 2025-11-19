# Appium Tests cho Chức năng Đăng ký

## Yêu cầu

1. **Node.js** (v14 trở lên)
2. **Appium Server**
   ```bash
   npm install -g appium
   npm install -g @appium/uiautomator2-driver
   ```
3. **Android SDK** và **Android Emulator** hoặc thiết bị thật
4. **APK đã được build**: `frontend/android/app/build/outputs/apk/debug/app-debug.apk`

## Cài đặt

1. Cài đặt dependencies:
   ```powershell
   cd appium-tests
   npm install
   ```

2. Đảm bảo Appium server đang chạy:
   ```powershell
   appium
   ```

3. Đảm bảo emulator/thiết bị đã kết nối:
   ```powershell
   adb devices
   ```

## Cấu hình

Chỉnh sửa file `test-register.js` nếu cần:
- Đường dẫn APK (mặc định: `../frontend/android/app/build/outputs/apk/debug/app-debug.apk`)
- Platform version
- Device name

## Chạy Tests

### Chạy tất cả test cases:
```powershell
npm test
```

### Chạy một test case cụ thể:
```powershell
node test-register.js --test=TC_REG_001
```

### Chạy với flag --all:
```powershell
node test-register.js --all
```

## Cấu trúc Test Cases

Test cases được đọc từ file `test_cases_register.csv` ở thư mục gốc.

Mỗi test case bao gồm:
- **Test Case ID**: Mã định danh
- **Test Case Name**: Tên test case
- **Input Data**: Dữ liệu đầu vào (name_account, phone_number, password, re_password)
- **Expected Result**: Kết quả mong đợi
- **Test Type**: Positive hoặc Negative

## Locator Strategy

Script sử dụng các locator sau để tìm elements:

1. **XPath dựa trên hint/placeholder**:
   - `//android.widget.EditText[@hint="Nhập tên tài khoản"]`
   - `//android.widget.EditText[@hint="Nhập số điện thoại"]`
   - etc.

2. **XPath dựa trên index** (fallback):
   - `//android.widget.EditText[1]` (tên tài khoản)
   - `//android.widget.EditText[2]` (số điện thoại)
   - etc.

3. **Text-based locator**:
   - `//*[@text="Đăng ký"]` (nút đăng ký)

## Làm thế nào để thấy rõ thao tác trên Emulator?

Để quan sát các thao tác rõ ràng trên emulator, hãy làm theo các bước sau:

### 1. Bật Animations trên Emulator

**Cách 1: Qua Settings trong Emulator**
1. Mở emulator
2. Vào **Settings** > **About phone**
3. Tap vào **Build number** 7 lần để bật Developer options
4. Quay lại **Settings** > **Developer options**
5. Tìm và bật:
   - **Window animation scale**: 1x
   - **Transition animation scale**: 1x
   - **Animator duration scale**: 1x

**Cách 2: Qua ADB Command (nhanh hơn)**
```powershell
# Bật tất cả animations
adb shell settings put global window_animation_scale 1
adb shell settings put global transition_animation_scale 1
adb shell settings put global animator_duration_scale 1

# Kiểm tra đã bật chưa
adb shell settings get global window_animation_scale
adb shell settings get global transition_animation_scale
adb shell settings get global animator_duration_scale
```

### 2. Script đã được tối ưu

Script test đã được cải thiện để:
- ✅ Tăng delay giữa các thao tác (từ 300-500ms lên 1000-2000ms)
- ✅ Hiển thị thông báo rõ ràng ở mỗi bước (`pauseWithMessage`)
- ✅ Chụp screenshot ở các bước quan trọng

Khi chạy test, bạn sẽ thấy các thông báo như:
```
⏸️  Đang điền: username123 (đợi 1500ms để quan sát...)
⏸️  Đã click nút Đăng ký - đang đợi kết quả (đợi 3000ms để quan sát...)
```

### 3. Chạy emulator ở chế độ hiển thị đầy đủ

Đảm bảo emulator đang chạy với giao diện đầy đủ (không phải headless mode):
- Mở Android Studio
- Vào **Tools** > **Device Manager**
- Khởi động emulator từ đây (không dùng `-no-window` flag)

## Troubleshooting

### Lỗi: "Cannot find APK"
- Đảm bảo APK đã được build
- Kiểm tra đường dẫn trong `test-register.js`

### Lỗi: "Cannot connect to Appium"
- Đảm bảo Appium server đang chạy: `appium`
- Kiểm tra port 4723 có bị chiếm không

### Lỗi: "No devices found"
- Chạy `adb devices` để kiểm tra
- Đảm bảo emulator/thiết bị đã được khởi động

### Không thấy thao tác trên emulator
- **Kiểm tra animations đã bật chưa** (xem phần trên)
- Tăng delay trong code nếu cần (tìm `pauseWithMessage` và tăng thời gian)
- Đảm bảo emulator đang hiển thị (không phải headless)
- Kiểm tra console log để xem test đang ở bước nào

### Không tìm thấy elements
- Sử dụng `adb shell uiautomator dump` để xem cấu trúc UI
- Hoặc dùng Appium Inspector để tìm locator chính xác
- Có thể cần điều chỉnh locator trong code

## Cải thiện Locator

Để tìm locator chính xác hơn:

1. **Sử dụng Appium Inspector**:
   ```powershell
   appium inspector
   ```

2. **Hoặc sử dụng uiautomatorviewer**:
   ```powershell
   # Trong Android SDK
   tools\bin\uiautomatorviewer.bat
   ```

3. **Thêm accessibility IDs vào app** (khuyến nghị):
   - Thêm `accessibilityLabel` hoặc `contentDescription` vào các input fields
   - Sử dụng `appium:accessibilityId` locator

## Kết quả

Sau khi chạy, script sẽ hiển thị:
- Tổng số test cases
- Số lượng passed/failed
- Tỷ lệ thành công
- Chi tiết từng test case


