# Telegram Drive - Flutter App

Cross-platform Flutter app for Telegram Drive personal cloud storage.

## Features

- **User Authentication:** Login/register, JWT token storage
- **File Management:** Upload, download, delete files
- **Folder Management:** Create, rename, delete folders
- **Storage Statistics:** View storage usage, file counts, space consumption
- **Download Manager:** Progress tracking via modal bottom sheet
- **Search & Filter:** Search files, filter by folder
- **Dark/Light Theme:** Adaptive theme support

## Platforms

- Android (API 21+, 10+)
- Windows
- macOS
- Linux
- Web

## Getting Started

```bash
cd App_Flutter
flutter pub get

# Android
flutter run -d android

# Windows
flutter run -d windows

# Web
flutter run -d chrome
```

## App URLs

### Android Emulator

- http://10.0.2.2:8000

### Real device

- Use your computer's IP, e.g., http://192.168.1.100:8000

## Download Feature

- Tải xuống file chỉ cần nhấn icon download (🡄) trong chi tiết file hoặc menu 3 chấm
- Khi có file đang tải, nút download sẽ xuất hiện bên dưới nút "Tải lên"
- Nhấn vào nút download để xem danh sách file đang tải với tiến độ chi tiết
- File được lưu trong thư mục download của thiết bị

## Permissions

- Internet: Yêu cầu để kết nối với Backend API
- Access Network State: Kiểm tra kết nối mạng

## Build Configuration (Android)

Thêm vào `android/app/src/main/AndroidManifest.xml`:

```xml
<application
    android:usesCleartextTraffic="true" <!-- Cho phép HTTP nếu backend không dùng HTTPS -->
    ... >
```