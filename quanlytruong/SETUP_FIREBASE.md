# Hướng dẫn cấu hình Firebase cho dự án "Quanlytruong" (Tiếng Việt)

Tệp này hướng dẫn chi tiết cách cấu hình Firebase cho ứng dụng Flutter Quản lý Trường (Android & iOS). Bao gồm Authentication, Cloud Firestore, Cloud Storage và Firebase Cloud Messaging (FCM).

---

## Yêu cầu trước

- Cài đặt Flutter SDK và thiết lập môi trường phát triển (Android Studio / VS Code).
- Tài khoản Google có quyền truy cập Firebase Console.
- (Tuỳ chọn) Biết thêm về Gradle (Android) và Xcode (iOS).

## Tổng quan các bước chính

1. Tạo Firebase Project.
2. Thêm Android app và tải `google-services.json`.
3. Thêm iOS app và tải `GoogleService-Info.plist`.
4. Kích hoạt Firestore, Authentication, Storage, FCM.
5. Cấu hình `android` và `ios` để tích hợp Firebase.
6. (Tuỳ chọn) Dùng FlutterFire CLI để tự động cấu hình.
7. Thử nghiệm và kiểm tra chức năng (Auth, Firestore, FCM, Storage).

---

## Bước 1 — Tạo project Firebase

1. Mở https://console.firebase.google.com/
2. Tạo project mới (khi tạo, bạn có thể tắt Google Analytics nếu không cần).

## Bước 2 — Thêm Android app vào project

1. Trong Firebase Console → Project settings → General → Your apps → Add app → Android.
2. Nhập Android package name (ví dụ `com.example.quanlytruong`) — **chính xác** như `applicationId` trong `android/app/build.gradle`.
3. Tải `google-services.json` và đặt file vào `android/app/` của dự án.
4. Cập nhật `android/build.gradle` (project-level) với classpath Google Services plugin:

```gradle
buildscript {
  dependencies {
    classpath 'com.google.gms:google-services:4.3.15' // hoặc phiên bản mới nhất
  }
}
```

5. Cập nhật `android/app/build.gradle` (module-level):

- Ở cuối file thêm dòng: `apply plugin: 'com.google.gms.google-services'`

6. Đảm bảo trong `android/app/src/main/AndroidManifest.xml` đã có quyền mạng (thông thường Flutter tạo sẵn):

```xml
<uses-permission android:name="android.permission.INTERNET" />
```

---

## Bước 3 — Thêm iOS app vào project

1. Trong Firebase Console → Add iOS app.
2. Nhập Bundle ID (ví dụ `com.example.quanlytruong`).
3. Tải `GoogleService-Info.plist` và kéo file vào `ios/Runner/` (Xcode: Add files to "Runner").
4. Trong Xcode, bật capabilities `Push Notifications` và `Background Modes` → `Remote notifications` cho FCM.

### Lưu ý iOS (FCM)

- Bạn cần thêm APNs key/certificate vào Firebase Console (Project settings → Cloud Messaging) để gửi push notification tới iOS.

---

## Bước 4 — Kích hoạt và cấu hình các dịch vụ Firebase

1. Cloud Firestore

- Mở Firestore Database → Create database → Chọn chế độ (production/native mode) → chọn region.
- Thêm một vài collection mẫu để test: `users`, `students`, `grades`, `schedules`, `notifications`.

2. Authentication

- Authentication → Sign-in method → bật `Email/Password` (hoặc các provider khác nếu cần).

3. Cloud Storage — Dùng dịch vụ bên thứ 3 (khuyến nghị: Cloudinary hoặc Amazon S3)

- Mặc định Firebase Storage hoạt động tốt, nhưng nếu bạn muốn dùng dịch vụ bên thứ 3 (ví dụ Cloudinary hoặc Amazon S3) — vì lý do tính năng nâng cao, hiệu năng CDN, hoặc vì bạn dùng các tính năng trả phí — bạn có thể chuyển sang dùng API bên thứ 3. Những dịch vụ này thường có mức phí theo mức sử dụng (storage / transfer / transformations).

Lợi ích khi dùng bên thứ 3:

- CDN quốc tế (tốc độ tải ảnh nhanh hơn)
- Chuyển đổi ảnh, nén tự động (Cloudinary có tính năng này)
- Quy mô, theo dõi và quản lý file tốt hơn

Hai lựa chọn phổ biến (ví dụ):

- Cloudinary (dễ thiết lập cho ảnh/avatar):

  1. Tạo tài khoản Cloudinary (https://cloudinary.com) — có gói miễn phí, nhưng gói lớn hơn sẽ tính phí.
  2. Tạo Upload Preset (unsigned) hoặc dùng upload API với signed requests (an toàn hơn khi upload trực tiếp từ máy chủ của bạn).
  3. Lấy `cloud_name` và `upload_preset` hoặc API Key/Secret nếu cần tạo request từ backend.
  4. Trong dự án, mở `lib/config/cloudinary_config.dart` và sửa `cloudName` cùng `uploadPreset` với giá trị nhận được từ Cloudinary. Nếu bạn muốn dùng Firebase Storage, chỉnh `useCloudinary` = false.
  5. Tại frontend (Flutter) bạn có thể dùng `http` hoặc `dio` để POST multipart tới: `https://api.cloudinary.com/v1_1/<cloud_name>/image/upload`.

  Ví dụ upload ảnh từ Flutter sử dụng `http` (unsigned preset):

  ```dart
  import 'dart:io';
  import 'dart:convert';
  import 'package:http/http.dart' as http;

  Future<String?> uploadToCloudinary(File file) async {
    final cloudName = '<your-cloud-name>';
    final preset = '<your-unsigned-preset>'; // or use signed upload via server
    final url = Uri.parse('https://api.cloudinary.com/v1_1/$cloudName/image/upload');
    final request = http.MultipartRequest('POST', url);
    request.fields['upload_preset'] = preset;
    request.files.add(await http.MultipartFile.fromPath('file', file.path));
    final response = await request.send();
    final body = await response.stream.bytesToString();
    final data = jsonDecode(body);
    return data['secure_url']; // lưu URL này vào Firestore
  }
  ```

  Lưu ý bảo mật: upload unsigned (upload_preset không yêu cầu secret) tiện cho testing nhưng dễ bị lạm dụng; khuyến nghị tạo endpoint backend để ký (signed upload) hoặc giới hạn preset.

- Amazon S3 (độ tùy biến cao, tính phí theo bạn lưu & transfer):

  1. Tạo tài khoản AWS và S3 bucket (vùng, quyền truy cập), cấu hình CORS cho phép upload từ ứng dụng (hoặc dùng pre-signed URLs).
  2. Tạo IAM user có quyền tạo pre-signed URLs hoặc quản lý bucket (khuyến nghị đặt quyền tối thiểu).
  3. Backend nên tạo pre-signed URL để ứng dụng upload trực tiếp (không truyền secret key ra client). Client PUT file đến pre-signed URL.

  Ví dụ workflow (S3 - pre-signed URL):

  - Client gửi request tới backend mong muốn lưu file (tên file, size, mime type).
  - Backend (được cấu hình IAM credentials) gọi AWS SDK tạo pre-signed URL (PUT) trả về cho client.
  - Client thực hiện PUT file lên pre-signed URL, sau đó lưu URL (public link hoặc tùy cấu hình ACL) vào Firestore.

  Mã Flutter ví dụ upload bằng `http` với pre-signed URL:

  ```dart
  import 'dart:io';
  import 'package:http/http.dart' as http;

  Future<bool> uploadToPresignedUrl(File file, String presignedUrl, String contentType) async {
    final bytes = await file.readAsBytes();
    final resp = await http.put(Uri.parse(presignedUrl), headers: {
      'Content-Type': contentType,
    }, body: bytes);
    return resp.statusCode == 200 || resp.statusCode == 201;
  }
  ```

  Bảo mật: Tuyệt đối **không** lưu AWS credentials trong app. Luôn tạo pre-signed URLs trên backend.

---

### Cách chọn

- Muốn nhanh và dễ dùng (tính năng xử lý ảnh): Cloudinary.
- Muốn quản lý linh hoạt, tích hợp sâu vào infra (kèm S3 + CloudFront): Amazon S3.

### Lưu ý chi phí

- Cloudinary: có gói miễn phí, nhưng dùng nhiều sẽ phát sinh phí theo storage/transform/requests.

### Cấu hình trong dự án

- Mở `lib/config/cloudinary_config.dart` và cập nhật các trường:

```
static const bool useCloudinary = true;
static const String cloudName = '<your-cloud-name>';
static const String uploadPreset = '<your-unsigned-preset>';
```

Lưu ý: không commit file config có thông tin nhạy cảm công khai.

- AWS S3: tính phí lưu trữ, transfer và requests (PUT/GET).
- Luôn bật giới hạn/quota và theo dõi billing để tránh chi phí bất ngờ.

---

## Kết luận

- Nếu bạn quyết định không dùng Firebase Storage, hãy cập nhật `lib/services/storage_service.dart` để dùng API tương ứng và lưu `avatarUrl` trong Firestore (thay vì sử dụng `firebase_storage`).
- Đảm bảo lưu trữ URL ảnh đã upload trong collection `users` hoặc `students` để app có thể hiển thị avatar.

4. Firebase Cloud Messaging (FCM)

- Bật dịch vụ, cấu hình APNs (iOS) và lấy Server key (bạn cần để gửi tin nhắn dạng HTTP).

---

## Bước 5 — Cài thư viện Flutter (cập nhật `pubspec.yaml`)

Trong `pubspec.yaml`, thêm các gói đã được dự án cập nhật (ví dụ):

```yaml
dependencies:
  flutter:
    sdk: flutter
  provider: ^6.0.5
  firebase_core: ^2.14.0
  firebase_auth: ^4.8.0
  cloud_firestore: ^4.8.0
  firebase_messaging: ^14.6.0
  firebase_storage: ^11.1.0
  image_picker: ^0.9.0+9
  fl_chart: ^0.55.0
```

Sau đó chạy:

```bash
flutter pub get
```

---

## Bước 6 — Khởi tạo Firebase trong `main.dart`

1. Bạn có thể dùng `flutterfire configure` để tự động sinh `lib/firebase_options.dart` (khuyến nghị). Nếu dùng flutterfire CLI, hệ thống sẽ đưa ra bước điều chỉnh `main.dart` để sử dụng `DefaultFirebaseOptions`.
2. Một ví dụ khởi tạo (đơn giản):

```dart
void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp();
  runApp(const MyApp());
}
```

3. Nếu dùng `firebase_options.dart` do `flutterfire` tạo, dùng:

```dart
import 'firebase_options.dart';
await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
```

---

## Bước 7 — Firestore rules (mẫu cơ bản)

Dưới đây là ví dụ Rules đơn giản để phân quyền đọc/ghi theo role, chỉ dùng để tham khảo — hãy điều chỉnh để đáp ứng yêu cầu bảo mật của ứng dụng:

```rules
rules_version = '2';
service cloud.firestore {
  match /databases/{database}/documents {
    match /users/{userId} {
      allow read, write: if request.auth != null && request.auth.uid == userId;
    }
    match /students/{doc} {
      allow read: if request.auth != null;
      allow write: if request.auth != null && get(/databases/$(database)/documents/users/$(request.auth.uid)).data.role == 'teacher';
    }
    match /schedules/{doc} {
      allow read: if request.auth != null;
      allow write: if request.auth != null && get(/databases/$(database)/documents/users/$(request.auth.uid)).data.role == 'teacher';
    }
    match /grades/{doc} {
      allow read: if request.auth != null && (get(/databases/$(database)/documents/users/$(request.auth.uid)).data.role == 'teacher' || resource.data.studentId == request.auth.uid);
      allow write: if request.auth != null && get(/databases/$(database)/documents/users/$(request.auth.uid)).data.role == 'teacher';
    }
    match /notifications/{doc} {
      allow read: if request.auth != null;
      allow write: if request.auth != null && get(/databases/$(database)/documents/users/$(request.auth.uid)).data.role == 'teacher';
    }
  }
}
```

> Lưu ý: Luật mẫu trên là ví dụ. Bạn cần rà soát và điều chỉnh để phù hợp yêu cầu nghiệp vụ thực tế của dự án.

---

## Bước 8 — Thiết lập FCM cho Android/iOS

- Android: plugin `firebase_messaging` sẽ thêm service và receiver. Đảm bảo `google-services.json` đã đặt đúng.
- iOS: cần bật `Push Notifications` và export APNs certificate/key vào Firebase Console để FCM gửi được tới iOS.

## Bước 9 — Dùng FlutterFire CLI (khuyến nghị)

1. Cài FlutterFire CLI:

```bash
dart pub global activate flutterfire_cli
```

2. Từ root project, cấu hình:

```bash
flutterfire configure
```

- CLI sẽ hướng dẫn đăng nhập và lựa chọn project/ứng dụng.
- CLI sẽ sinh `lib/firebase_options.dart` và hướng dẫn cách khởi tạo Firebase trong `main.dart`.

---

## Chạy và kiểm tra (kiểm thử nhanh)

1. Tải dependencies và chạy dự án:

```bash


flutter run
```

2. Đăng ký tài khoản test (Email/Password) → Kiểm tra đăng nhập.
3. Thử đọc/ghi tài liệu Firestore.
4. Thử upload avatar (Storage) nếu đã bật.

## Kiểm thử FCM

1. Trong ứng dụng, mở trang `Hồ sơ` (Profile) — ứng dụng sẽ hiển thị FCM token (nếu có) để phục vụ test.
2. Gửi tin test qua Firebase Console → Cloud Messaging, hoặc dùng curl:

```bash
curl -X POST -H "Authorization: key=SERVER_KEY" -H "Content-Type: application/json" -d '{"to":"DEVICE_FCM_TOKEN","notification":{"title":"Test","body":"FCM test"}}' https://fcm.googleapis.com/fcm/send
```

---

## Troubleshooting (vấn đề thường gặp)

- Lỗi `Firebase.initializeApp()`:
  - Kiểm tra `google-services.json` (Android) và `GoogleService-Info.plist` (iOS) đã đặt đúng chỗ.
  - Nếu dùng `flutterfire configure`, kiểm tra `firebase_options.dart` và code khởi tạo `Firebase.initializeApp(options: ...)`.
- Lỗi push notifications trên iOS:
  - Kiểm tra APNs key/certificate đã upload lên Firebase.
  - Kiểm tra `Push Notifications` capability và `Background modes` bật trong Xcode.
- Lỗi Security Rules:
  - Test bằng tài khoản khác nhau và điều chỉnh rules để cấp quyền phù hợp (đọc/ghi bằng role).

---

## Lưu ý bảo mật

- Không commit `google-services.json` hoặc `GoogleService-Info.plist` vào kho công khai.
- Kiểm tra kỹ Firestore/Storage Security Rules để tránh lộ dữ liệu.

---

Nếu bạn muốn, tôi có thể:

- Hướng dẫn chi tiết cách cập nhật Gradle/KTS (nếu dự án dùng Kotlin DSL),
- Hoàn thiện cấu hình FCM (local notifications),
- Viết mẫu Security Rules chi tiết theo role, hoặc
- Cân chỉnh code `main.dart` để dùng `firebase_options.dart` do `flutterfire configure` tạo.

Chỉ cần cho biết bạn muốn tôi tiếp tục với phần nào, tôi sẽ tiếp tục triển khai.

# Firebase Setup for Quanlytruong (Guide)

This guide helps you set up Firebase for this project. Follow steps below to enable Firebase Authentication, Firestore, Storage, and Messaging.

## Prerequisites

- Flutter and Dart installed
- `flutterfire_cli` (optional but recommended)
- Firebase account

## Steps

1. Create Firebase project

   - Go to https://console.firebase.google.com/ and create a new project.

2. Add Android app

   - Register your Android app package name (e.g., `com.example.quanlytruong`)
   - Download `google-services.json`
   - Place it under `android/app/` in your Flutter project

3. Add iOS app (optional but recommended)

   - Register with your iOS bundle ID (e.g. `com.example.quanlytruong`)
   - Download `GoogleService-Info.plist` and place it in `ios/Runner/`

4. Update Android Gradle

   - Add Google Services plugin in `android/build.gradle`:
     - classpath 'com.google.gms:google-services:4.3.15' (or latest)
   - In `android/app/build.gradle`, add `apply plugin: 'com.google.gms.google-services'` at the end

5. Enable Firestore in Firebase console

   - In Firestore Database, choose native mode and create the database

6. Add security rules (recommended)

   - Use the sample in README or tailor to your role-based requirements

7. Enable Firebase Authentication

   - Enable Email/Password provider (and others as needed)

8. Cloud Storage (for avatars)

   - Enable Cloud Storage and set storage bucket permissions

9. Enable Firebase Cloud Messaging (FCM)

   - For iOS, follow additional steps to set APNs

10. Local testing

- Run `flutter pub get`
- Run the app: `flutter run`

11. Optional: FlutterFire CLI

- Install: `dart pub global activate flutterfire_cli`
- Configure project: `flutterfire configure` (from repo root) and follow prompts. This will generate `firebase_options.dart` and update `main.dart` initialization.

## Notes

- If you use FlutterFire CLI, ensure you export PATH: `export PATH="$PATH":"$HOME/.pub-cache/bin"` on Mac/Unix
- For Android TV/desktop, follow FlutterFire docs

## Troubleshooting

- If Firebase.initializeApp fails, make sure the `google-services.json` (Android) and `GoogleService-Info.plist` (iOS) files are in place and configured correctly.
- Run `flutter clean` and `flutter pub get` if build errors appear after config changes.

## Testing Firebase Cloud Messaging (FCM)

1. In the app, open `Hồ sơ` (Profile) — the FCM token will be shown after the app initializes.
2. In the Firebase Console, go to Cloud Messaging and choose "Send your first message" or send a direct message to a token.
3. Use the device token shown in profile to target messages to this device.
4. Alternatively, use a POST request with your Server Key to send a message to the token:

```bash
curl -X POST -H "Authorization: key=SERVER_KEY" -H "Content-Type: application/json" -d '{"to":"DEVICE_FCM_TOKEN","notification":{"title":"Test","body":"FCM test"}}' https://fcm.googleapis.com/fcm/send
```

Remember: for iOS devices you may also need to configure APNs and upload credentials in Firebase Console.

## Security Tips

- Keep `google-services.json` and `GoogleService-Info.plist` files secure (do not commit to public repos)
- Use proper Firestore Rules to prevent unauthorized reads/writes

---

If you want, I can continue by wiring additional Firestore collections (students, grades, schedules) and add UI for teacher grade management, parent/teacher-specific views, or add FCM integration. Tell me which features you want prioritized for the next iteration.
