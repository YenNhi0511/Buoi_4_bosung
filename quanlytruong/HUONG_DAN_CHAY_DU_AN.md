# 🎓 Hướng dẫn chạy dự án QUẢN LÝ TRƯỜNG HỌC

## 📋 Tổng quan tình trạng dự án

### ✅ Đã hoàn thành (100% chức năng cơ bản)

**Giai đoạn 1: Giao diện** ✅

- Màn hình đăng nhập/đăng ký
- Màn hình chính với navigation
- Màn hình lịch học (filter theo học sinh)
- Màn hình điểm số (hiển thị theo môn, tính điểm TB)
- Màn hình thông báo
- Màn hình profile (upload avatar)
- Màn hình theo vai trò (teacher/parent/student)

**Giai đoạn 2: Backend** ✅

- Firebase Authentication
- Cloud Firestore
- Cloudinary cho upload ảnh
- Provider state management
- Firestore Security Rules (có sẵn trong SETUP_FIREBASE.md)

**Giai đoạn 3: Tính năng nâng cao** ✅

- Firebase Cloud Messaging (FCM)
- Upload ảnh đại diện
- Biểu đồ điểm với fl_chart
- Role-based UI
- Realtime updates

---

## 🚀 HƯỚNG DẪN CHẠY DỰ ÁN

### Bước 1: Cài đặt dependencies

```cmd
cd d:\TH_Flutter\Buoi4\quanlytruong
flutter pub get
```

### Bước 2: Setup Cloudinary (cho upload avatar)

1. Tạo file `.env` từ `.env.example`:

```cmd
copy .env.example .env
```

2. Mở file `.env` và điền thông tin Cloudinary:

```
CLOUDINARY_CLOUD_NAME=dcpfzg46o
CLOUDINARY_UPLOAD_PRESET=<your-unsigned-preset>
USE_CLOUDINARY=true
```

**Cách lấy upload_preset:**

- Đăng nhập vào [Cloudinary Dashboard](https://cloudinary.com/console)
- Settings → Upload → Upload presets
- Tạo preset mới (hoặc dùng preset có sẵn)
- Copy tên preset vào `.env`

### Bước 3: Setup Firebase Database

Có 2 cách:

#### Cách 1: Import tự động (Khuyến nghị ⭐)

```cmd
flutter run -t lib/scripts/import_sample_data.dart
```

Nhấn nút "Bắt đầu Import" trong app → Tự động tạo:

- 3 tài khoản (student, teacher, parent)
- Dữ liệu học sinh
- Lịch học
- Điểm số
- Thông báo

#### Cách 2: Tạo thủ công

Xem hướng dẫn chi tiết trong file: **`SETUP_DATABASE.md`**

### Bước 4: Chạy app

```cmd
flutter run
```

Hoặc nhấn F5 trong VS Code.

### Bước 5: Đăng nhập

Dùng các tài khoản sau (sau khi import):

**Học sinh:**

- Email: `student@test.com`
- Password: `123456`

**Giáo viên:**

- Email: `teacher@test.com`
- Password: `123456`

**Phụ huynh:**

- Email: `parent@test.com`
- Password: `123456`

---

## 📂 Cấu trúc dự án

```
lib/
├── config/
│   └── cloudinary_config.dart    # Cấu hình Cloudinary
├── models/
│   └── user_model.dart           # Model người dùng
├── providers/
│   ├── auth_provider.dart        # Quản lý authentication
│   └── data_provider.dart        # Quản lý dữ liệu
├── screens/
│   ├── login_screen.dart         # Màn hình đăng nhập
│   ├── home_screen.dart          # Màn hình chính
│   ├── schedule_screen.dart      # Lịch học
│   ├── grades_screen.dart        # Điểm số
│   ├── notifications_screen.dart # Thông báo
│   ├── profile_screen.dart       # Profile
│   ├── students_screen.dart      # Danh sách con (phụ huynh)
│   ├── class_roster_screen.dart  # Danh sách lớp (giáo viên)
│   └── child_details_screen.dart # Chi tiết học sinh
├── services/
│   ├── cloudinary_service.dart   # Upload ảnh
│   ├── storage_service.dart      # Quản lý storage
│   ├── firestore_service.dart    # Tương tác Firestore
│   └── notification_service.dart # FCM
├── scripts/
│   └── import_sample_data.dart   # Script import dữ liệu
└── main.dart                      # Entry point
```

---

## 🎯 Tính năng theo vai trò

### 👨‍🎓 Học sinh

- ✅ Xem lịch học theo tuần
- ✅ Xem điểm số (theo môn, tính điểm TB)
- ✅ Xem thông báo
- ✅ Cập nhật profile và avatar

### 👨‍🏫 Giáo viên

- ✅ Xem danh sách học sinh trong lớp
- ✅ Thêm điểm cho học sinh
- ✅ Gửi thông báo
- ✅ Cập nhật profile

### 👨‍👩‍👧 Phụ huynh

- ✅ Xem danh sách con
- ✅ Xem điểm của con
- ✅ Nhận thông báo từ trường
- ✅ Cập nhật profile

---

## 🗄️ Cấu trúc Database Firestore

### Collection `users`

```javascript
{
  email: string,
  name: string,
  role: string,        // 'student', 'teacher', 'parent', 'admin'
  classId: string,     // (optional)
  avatarUrl: string,
  fcmToken: string,
  createdAt: timestamp
}
```

### Collection `students`

```javascript
{
  name: string,
  classId: string,
  dateOfBirth: string,
  parentId: string,
  avatarUrl: string
}
```

### Collection `schedules`

```javascript
{
  studentId: string,
  classId: string,
  day: string,         // 'Thứ 2', 'Thứ 3'...
  subject: string,
  startTime: string,
  endTime: string,
  room: string,
  teacherName: string
}
```

### Collection `grades`

```javascript
{
  studentId: string,
  subject: string,
  semester: string,    // 'HK1', 'HK2'
  score: number,
  maxScore: number,
  date: timestamp,
  teacherId: string
}
```

### Collection `notifications`

```javascript
{
  title: string,
  body: string,
  userId: string,      // '' = gửi cho tất cả
  timestamp: timestamp,
  read: boolean
}
```

---

## 🔒 Security Rules

Security rules đã được viết sẵn trong **`SETUP_FIREBASE.md`**. Bạn cần:

1. Vào [Firebase Console](https://console.firebase.google.com/)
2. Chọn project → Firestore Database → Rules
3. Copy rules từ `SETUP_FIREBASE.md` → Publish

---

## ❗ Troubleshooting

### Lỗi "Target of URI doesn't exist: 'package:flutter_dotenv'"

```cmd
flutter pub get
flutter clean
flutter run
```

### Lỗi "google-services.json not found"

- File `google-services.json` đã có trong `android/app/`
- Nếu thiếu, tải lại từ Firebase Console

### Không thấy dữ liệu trong app

- Chạy script import: `flutter run -t lib/scripts/import_sample_data.dart`
- Hoặc tạo thủ công theo `SETUP_DATABASE.md`

### Upload avatar không hoạt động

- Kiểm tra file `.env` đã tồn tại
- Kiểm tra `CLOUDINARY_UPLOAD_PRESET` đã điền đúng
- Xem log: `flutter logs`

### Lỗi permission-denied ở Firestore

- Deploy Security Rules từ `SETUP_FIREBASE.md`
- Kiểm tra user đã đăng nhập
- Kiểm tra role của user

---

## 📚 Tài liệu tham khảo

- **SETUP_FIREBASE.md**: Hướng dẫn setup Firebase chi tiết (Tiếng Việt)
- **SETUP_DATABASE.md**: Hướng dẫn tạo dữ liệu Firestore thủ công
- **README.md**: File này

---

## 🎨 Cải tiến trong tương lai

- [ ] Thêm tính năng điểm danh
- [ ] Thêm chat giữa phụ huynh và giáo viên
- [ ] Thêm báo cáo tiến độ học tập
- [ ] Thêm quản lý học phí
- [ ] Thêm tính năng xuất PDF báo cáo
- [ ] Thêm dark mode
- [ ] Thêm đa ngôn ngữ (Tiếng Việt/English)
- [ ] Unit tests và Integration tests

---

## 👨‍💻 Hỗ trợ

Nếu gặp vấn đề, hãy:

1. Kiểm tra section Troubleshooting ở trên
2. Xem log: `flutter logs`
3. Kiểm tra Firebase Console (Authentication, Firestore, Storage)

---

## 📝 License

Dự án học tập - Sử dụng tự do.

---

Chúc bạn thành công! 🎉
