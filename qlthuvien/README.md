# Ứng dụng Quản lý Thư viện

Một ứng dụng Flutter hoàn chỉnh cho việc quản lý thư viện với tính năng mượn/trả sách, quản lý người dùng và thống kê.

## Tính năng chính

### Người dùng thông thường:
- ✅ Đăng nhập/đăng ký
- ✅ Tìm kiếm và xem danh sách sách
- ✅ Xem chi tiết sách
- ✅ Mượn sách
- ✅ Xem lịch sử mượn/trả sách

### Thủ thư/Quản trị viên:
- ✅ Tất cả tính năng của người dùng
- ✅ Thêm/sửa/xóa sách
- ✅ Quản lý người dùng
- ✅ Xem thống kê và báo cáo
- ✅ Upload ảnh bìa sách

## Công nghệ sử dụng

- **Flutter**: Framework phát triển ứng dụng đa nền tảng
- **Firebase Authentication**: Xác thực người dùng
- **Cloud Firestore**: Cơ sở dữ liệu thời gian thực
- **Firebase Cloud Storage**: Lưu trữ ảnh
- **Firebase Cloud Messaging**: Push notifications
- **Provider**: Quản lý trạng thái
- **Image Picker**: Chọn ảnh từ thiết bị
- **Cached Network Image**: Hiển thị ảnh với cache
- **FL Chart**: Biểu đồ thống kê

## Cài đặt và chạy

### 1. Cài đặt dependencies:
```bash
flutter pub get
```

### 2. Cấu hình Firebase:

#### Tạo dự án Firebase:
1. Truy cập [Firebase Console](https://console.firebase.google.com/)
2. Tạo dự án mới
3. Thêm ứng dụng Flutter vào dự án

#### Cấu hình Authentication:
1. Trong Firebase Console, chọn "Authentication"
2. Chọn tab "Sign-in method"
3. Bật "Email/Password"

#### Cấu hình Firestore:
1. Chọn "Firestore Database"
2. Tạo database với chế độ "Start in test mode" (có thể thay đổi sau)

#### Cấu hình Cloud Storage (tùy chọn):
1. Chọn "Storage"
2. Bắt đầu với chế độ test mode

#### Cấu hình Cloud Messaging (tùy chọn):
1. Chọn "Cloud Messaging"
2. Tạo server key và cấu hình cho notifications

### 3. Cấu hình Firestore Security Rules:

Trong Firebase Console > Firestore Database > Rules, cập nhật:

```javascript
rules_version = '2';
service cloud.firestore {
  match /databases/{database}/documents {
    // Users can read and write their own data
    match /users/{userId} {
      allow read, write: if request.auth != null && request.auth.uid == userId;
    }

    // Librarians can read all user data
    match /users/{userId} {
      allow read: if request.auth != null &&
        get(/databases/$(database)/documents/users/$(request.auth.uid)).data.role == 'librarian';
    }

    // Books are readable by all authenticated users
    match /books/{bookId} {
      allow read: if request.auth != null;
      allow write: if request.auth != null &&
        get(/databases/$(database)/documents/users/$(request.auth.uid)).data.role == 'librarian';
    }

    // Loans can be created by users, updated by librarians
    match /loans/{loanId} {
      allow read: if request.auth != null;
      allow create: if request.auth != null && request.auth.uid == resource.data.userId;
      allow update: if request.auth != null &&
        (request.auth.uid == resource.data.userId ||
         get(/databases/$(database)/documents/users/$(request.auth.uid)).data.role == 'librarian');
    }
  }
}
```

### 4. Download Firebase config:

1. Trong Firebase Console, chọn Project Settings
2. Scroll xuống phần "Your apps"
3. Chọn Flutter app và download `google-services.json`
4. Đặt file vào thư mục `android/app/`

### 5. Chạy ứng dụng:
```bash
flutter run
```

## Cấu trúc dự án

```
lib/
├── main.dart                 # Điểm vào ứng dụng
├── utils/
│   ├── constants.dart        # Hằng số và cấu hình
│   └── theme.dart           # Theme và styling
├── models/
│   ├── user_model.dart      # Model người dùng
│   ├── book_model.dart      # Model sách
│   └── loan_model.dart      # Model mượn sách
├── services/
│   ├── firebase_service.dart # Firebase operations
│   └── notification_service.dart # Push notifications
├── providers/
│   ├── auth_provider.dart   # Authentication state
│   ├── book_provider.dart   # Book management
│   └── loan_provider.dart   # Loan management
├── screens/
│   ├── auth/
│   │   └── login_screen.dart # Đăng nhập/đăng ký
│   ├── home/
│   │   └── home_screen.dart  # Màn hình chính
│   ├── books/
│   │   ├── books_list_screen.dart # Danh sách sách
│   │   ├── book_detail_screen.dart # Chi tiết sách
│   │   └── add_book_screen.dart    # Thêm sách
│   ├── loans/
│   │   └── loan_history_screen.dart # Lịch sử mượn
│   ├── admin/
│   │   └── admin_dashboard_screen.dart # Dashboard quản trị
│   └── profile/
│       └── profile_screen.dart # Hồ sơ cá nhân
└── widgets/
    ├── book_card.dart        # Card hiển thị sách
    ├── loan_card.dart        # Card hiển thị mượn sách
    ├── custom_text_field.dart # Text field tùy chỉnh
    └── custom_button.dart     # Button tùy chỉnh
```

## Tính năng nâng cao

- **Push Notifications**: Nhắc nhở trả sách, thông báo mới
- **Real-time Updates**: Cập nhật tức thời khi có thay đổi
- **Search & Filter**: Tìm kiếm sách theo tên, tác giả, thể loại
- **Statistics Dashboard**: Biểu đồ thống kê cho thủ thư
- **Image Upload**: Upload ảnh bìa sách lên Cloud Storage
- **Responsive Design**: Giao diện đẹp trên nhiều thiết bị

## Bảo mật

- Xác thực người dùng với Firebase Authentication
- Phân quyền dựa trên vai trò (user/librarian)
- Security Rules cho Firestore
- Validation dữ liệu đầu vào

## Hướng dẫn sử dụng

### Đăng ký tài khoản:
1. Mở ứng dụng
2. Chọn "Đăng ký"
3. Nhập thông tin: email, mật khẩu, họ tên
4. Chọn vai trò (Người dùng hoặc Thủ thư)
5. Nhấn "Đăng ký"

### Đăng nhập:
1. Chọn "Đăng nhập"
2. Nhập email và mật khẩu
3. Nhấn "Đăng nhập"

### Mượn sách (Người dùng):
1. Chọn tab "Sách"
2. Tìm kiếm sách hoặc duyệt danh sách
3. Nhấn vào sách để xem chi tiết
4. Nhấn "Mượn sách" nếu sách còn trống

### Quản lý sách (Thủ thư):
1. Chọn tab "Quản lý"
2. Nhấn "Thêm sách" để thêm sách mới
3. Upload ảnh bìa (tùy chọn)
4. Điền thông tin sách
5. Nhấn "Thêm sách"

### Xem lịch sử:
1. Chọn tab "Lịch sử"
2. Xem các tab: "Đang mượn", "Đã trả", "Quá hạn"
3. Nhấn "Trả sách" để trả sách đã mượn

## Phát triển thêm

Ứng dụng có thể được mở rộng với:
- ✅ QR code scanning cho mượn/trả sách nhanh
- ✅ Offline mode với local storage
- ✅ Integration với external APIs
- ✅ Advanced reporting và analytics
- ✅ Multi-language support
- ✅ Dark mode hoàn chỉnh

## Đóng góp

1. Fork repository
2. Tạo feature branch (`git checkout -b feature/AmazingFeature`)
3. Commit changes (`git commit -m 'Add some AmazingFeature'`)
4. Push to branch (`git push origin feature/AmazingFeature`)
5. Tạo Pull Request

## License

Dự án này sử dụng license MIT. Xem file `LICENSE` để biết thêm chi tiết.