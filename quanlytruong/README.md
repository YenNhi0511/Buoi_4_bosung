# quanlytruong

A new Flutter project.

## Getting Started

This project is a starting point for a Flutter application.

A few resources to get you started if this is your first Flutter project:

- [Lab: Write your first Flutter app](https://docs.flutter.dev/get-started/codelab)
- [Cookbook: Useful Flutter samples](https://docs.flutter.dev/cookbook)

For help getting started with Flutter development, view the
[online documentation](https://docs.flutter.dev/), which offers tutorials,
samples, guidance on mobile development, and a full API reference.

## Project: Quản lý trường

Giai đoạn 1: Mục tiêu

- Xây dựng giao diện cơ bản: Đăng nhập/Đăng ký, Trang chủ với BottomNavigationBar, Lịch học, Điểm số, Thông báo.
- Thiết lập skeleton cho tích hợp Firebase (Auth, Firestore, Storage, Messaging) và Provider để quản lý trạng thái.

### Thiết lập Firebase

1. Tạo một project trên https://console.firebase.google.com/
2. Thêm Android/iOS app. Tải `google-services.json` (Android) và `GoogleService-Info.plist` (iOS) vào dự án:
   - Android: d/android/app/
   - iOS: d/ios/Runner/
3. Trong Android, cập nhật `android/build.gradle` và `android/app/build.gradle` như tài liệu Firebase hướng dẫn (apply plugin, classpath, etc.).
4. Chạy:

```
flutter pub get
flutter run
```

### Rules đề xuất cho Firestore (ví dụ)

```
rules_version = '2';
service cloud.firestore {
	match /databases/{database}/documents {
		match /users/{userId} {
			allow read, write: if request.auth != null && request.auth.uid == userId;
		}
		match /students/{doc} {
			allow read: if request.auth != null; // adjust by role
			allow write: if request.auth != null && (get(/databases/$(database)/documents/users/$(request.auth.uid)).data.role == 'teacher' || request.auth.uid == resource.data.ownerId);
		}
		match /schedules/{doc} {
			allow read: if request.auth != null;
			allow write: if request.auth != null && get(/databases/$(database)/documents/users/$(request.auth.uid)).data.role == 'teacher';
		}
		match /grades/{doc} {
			allow read: if request.auth != null && ((get(/databases/$(database)/documents/users/$(request.auth.uid)).data.role == 'teacher') || (resource.data.studentId == request.auth.uid));
			allow write: if request.auth != null && get(/databases/$(database)/documents/users/$(request.auth.uid)).data.role == 'teacher';
		}
	}
}
```

### Chạy và phát triển

- Cài đặt packages: `flutter pub get`
- Chạy app: `flutter run` hoặc mở trong Android Studio/VS Code và chạy.

### Ghi chú

- Mã hiện tại cung cấp giao diện và scaffold logic. Để có chức năng đầy đủ, cần: cấu hình Firebase, luồng đăng nhập, và cập nhật UI với StreamBuilder/Firestore calls.
- Nếu bạn muốn, tôi có thể hoàn thiện phần tích hợp Firebase (bảo mật, token FCM, upload hình ảnh) — cần `google-services.json` và `GoogleService-Info.plist` để thử nghiệm thực tế.
- Đã thêm các tính năng mới trong giai đoạn tiếp theo:
  - Hồ sơ người dùng (profile) với upload ảnh đại diện (image_picker + firebase_storage)
  - Tùy chỉnh giao diện theo role (teacher/parent/student/admin), màn hình danh sách lớp cho giáo viên
  - Skeleton FCM: `NotificationService` để đăng ký token và lắng nghe tin nhắn
  - Các file hướng dẫn: `SETUP_FIREBASE.md` và `DEVELOPMENT.md` để hỗ trợ cấu hình dev
- Storage: Hỗ trợ Cloudinary/Amazon S3 (sử dụng Cloudinary mặc định) — Xem `SETUP_FIREBASE.md` để biết cấu hình.
  - Đã thêm Cloudinary upload support: sử dụng `.env` để lưu `CLOUDINARY_CLOUD_NAME` và `CLOUDINARY_UPLOAD_PRESET`.
    - Tạo file `.env` từ `.env.example` và cập nhật:
      ```env
      CLOUDINARY_CLOUD_NAME=<cloud_name>
      CLOUDINARY_UPLOAD_PRESET=<your_unsigned_preset>
      USE_CLOUDINARY=true
      ```
    - Lưu ý: không commit file `.env` vào Git, thêm `.env` vào `.gitignore`.
