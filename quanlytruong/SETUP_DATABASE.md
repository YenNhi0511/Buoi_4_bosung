# Hướng dẫn Setup Database Firestore

## Cấu trúc Database

Dự án sử dụng 5 collections chính trong Firestore:

### 1. Collection `users` - Thông tin tài khoản

### 2. Collection `students` - Thông tin học sinh

### 3. Collection `schedules` - Lịch học

### 4. Collection `grades` - Điểm số

### 5. Collection `notifications` - Thông báo

---

## Hướng dẫn tạo dữ liệu mẫu

### Bước 1: Vào Firestore Console

1. Mở https://console.firebase.google.com/
2. Chọn project của bạn
3. Menu bên trái → **Firestore Database**
4. Nếu chưa có database, click **Create database**
   - Chọn **Start in test mode** (để test, sau sẽ thêm security rules)
   - Chọn region gần nhất (ví dụ: asia-southeast1)

### Bước 2: Tạo Collection `users`

Click **Start collection** → nhập tên: `users`

#### Document 1: Tài khoản học sinh

- **Document ID**: `student001` (hoặc để Firebase tự tạo ID)
- **Fields**:

```
email: "student@test.com" (string)
name: "Nguyễn Văn A" (string)
role: "student" (string)
classId: "10A1" (string)
avatarUrl: "" (string)
fcmToken: "" (string)
createdAt: [timestamp hiện tại]
```

#### Document 2: Tài khoản giáo viên

- **Document ID**: `teacher001`
- **Fields**:

```
email: "teacher@test.com" (string)
name: "Trần Thị B" (string)
role: "teacher" (string)
classId: "10A1" (string)
subject: "Toán" (string)
avatarUrl: "" (string)
fcmToken: "" (string)
createdAt: [timestamp hiện tại]
```

#### Document 3: Tài khoản phụ huynh

- **Document ID**: `parent001`
- **Fields**:

```
email: "parent@test.com" (string)
name: "Lê Văn C" (string)
role: "parent" (string)
children: ["student001"] (array)
avatarUrl: "" (string)
fcmToken: "" (string)
createdAt: [timestamp hiện tại]
```

---

### Bước 3: Tạo Collection `students`

Click **Start collection** → nhập tên: `students`

#### Document 1: Học sinh

- **Document ID**: `student001` (trùng với user ID)
- **Fields**:

```
name: "Nguyễn Văn A" (string)
classId: "10A1" (string)
dateOfBirth: "2008-05-15" (string)
parentId: "parent001" (string)
avatarUrl: "" (string)
```

#### Document 2: Học sinh khác

- **Document ID**: `student002`
- **Fields**:

```
name: "Phạm Thị D" (string)
classId: "10A1" (string)
dateOfBirth: "2008-03-20" (string)
parentId: "" (string)
avatarUrl: "" (string)
```

---

### Bước 4: Tạo Collection `schedules`

Click **Start collection** → nhập tên: `schedules`

#### Document 1: Lịch học Thứ 2

- **Document ID**: Để Firebase tự tạo
- **Fields**:

```
studentId: "student001" (string)
classId: "10A1" (string)
day: "Thứ 2" (string)
subject: "Toán" (string)
startTime: "07:00" (string)
endTime: "08:30" (string)
room: "A101" (string)
teacherName: "Trần Thị B" (string)
```

#### Document 2: Lịch học Thứ 3

- **Document ID**: Để Firebase tự tạo
- **Fields**:

```
studentId: "student001" (string)
classId: "10A1" (string)
day: "Thứ 3" (string)
subject: "Văn" (string)
startTime: "07:00" (string)
endTime: "08:30" (string)
room: "A102" (string)
teacherName: "Nguyễn Văn E" (string)
```

#### Document 3: Lịch học Thứ 4

- **Document ID**: Để Firebase tự tạo
- **Fields**:

```
studentId: "student001" (string)
classId: "10A1" (string)
day: "Thứ 4" (string)
subject: "Anh" (string)
startTime: "09:00" (string)
endTime: "10:30" (string)
room: "B201" (string)
teacherName: "Lê Thị F" (string)
```

---

### Bước 5: Tạo Collection `grades`

Click **Start collection** → nhập tên: `grades`

#### Document 1: Điểm Toán

- **Document ID**: Để Firebase tự tạo
- **Fields**:

```
studentId: "student001" (string)
subject: "Toán" (string)
semester: "HK1" (string)
score: 8.5 (number)
maxScore: 10 (number)
date: [timestamp hiện tại]
teacherId: "teacher001" (string)
```

#### Document 2: Điểm Văn

- **Document ID**: Để Firebase tự tạo
- **Fields**:

```
studentId: "student001" (string)
subject: "Văn" (string)
semester: "HK1" (string)
score: 7.0 (number)
maxScore: 10 (number)
date: [timestamp hiện tại]
teacherId: "teacher001" (string)
```

#### Document 3: Điểm Anh

- **Document ID**: Để Firebase tự tạo
- **Fields**:

```
studentId: "student001" (string)
subject: "Anh" (string)
semester: "HK1" (string)
score: 9.0 (number)
maxScore: 10 (number)
date: [timestamp hiện tại]
teacherId: "teacher001" (string)
```

---

### Bước 6: Tạo Collection `notifications`

Click **Start collection** → nhập tên: `notifications`

#### Document 1: Thông báo chung

- **Document ID**: Để Firebase tự tạo
- **Fields**:

```
title: "Thông báo nghỉ học" (string)
body: "Trường nghỉ học ngày 10/12 do mưa bão" (string)
userId: "" (string) - để trống = gửi cho tất cả
timestamp: [timestamp hiện tại]
read: false (boolean)
```

#### Document 2: Thông báo cho học sinh

- **Document ID**: Để Firebase tự tạo
- **Fields**:

```
title: "Nộp bài tập" (string)
body: "Nhớ nộp bài tập Toán trước 17h hôm nay" (string)
userId: "student001" (string)
timestamp: [timestamp hiện tại]
read: false (boolean)
```

#### Document 3: Thông báo cho phụ huynh

- **Document ID**: Để Firebase tự tạo
- **Fields**:

```
title: "Họp phụ huynh" (string)
body: "Họp phụ huynh cuối kỳ vào 15/12, 14h tại phòng A101" (string)
userId: "parent001" (string)
timestamp: [timestamp hiện tại]
read: false (boolean)
```

---

## Bước 7: Setup Security Rules

Sau khi có dữ liệu, bạn nên thêm Security Rules:

1. Trong Firestore Console → tab **Rules**
2. Copy paste rules sau:

```javascript
rules_version = '2';
service cloud.firestore {
  match /databases/{database}/documents {
    // Helper function
    function isSignedIn() {
      return request.auth != null;
    }

    function getUserRole() {
      return get(/databases/$(database)/documents/users/$(request.auth.uid)).data.role;
    }

    // Users collection
    match /users/{userId} {
      allow read: if isSignedIn();
      allow write: if isSignedIn() && request.auth.uid == userId;
    }

    // Students collection
    match /students/{studentId} {
      allow read: if isSignedIn();
      allow write: if isSignedIn() && getUserRole() in ['teacher', 'admin'];
    }

    // Schedules collection
    match /schedules/{scheduleId} {
      allow read: if isSignedIn();
      allow write: if isSignedIn() && getUserRole() in ['teacher', 'admin'];
    }

    // Grades collection
    match /grades/{gradeId} {
      allow read: if isSignedIn();
      allow write: if isSignedIn() && getUserRole() in ['teacher', 'admin'];
    }

    // Notifications collection
    match /notifications/{notificationId} {
      allow read: if isSignedIn();
      allow write: if isSignedIn() && getUserRole() in ['teacher', 'admin'];
    }
  }
}
```

3. Click **Publish**

---

## Bước 8: Tạo tài khoản Authentication

1. Menu bên trái → **Authentication**
2. Tab **Sign-in method** → Enable **Email/Password**
3. Tab **Users** → **Add user**:

   - Email: `student@test.com`
   - Password: `123456`
   - User UID: **Copy UID này** và dùng làm Document ID trong collection `users`

4. Tạo thêm 2 user khác:
   - Email: `teacher@test.com`, Password: `123456`
   - Email: `parent@test.com`, Password: `123456`

**Lưu ý**: Đảm bảo User UID trong Authentication trùng với Document ID trong collection `users`!

---

## Kiểm tra

Sau khi setup xong, bạn có thể:

1. Chạy app: `flutter run`
2. Đăng nhập bằng:
   - Student: `student@test.com` / `123456`
   - Teacher: `teacher@test.com` / `123456`
   - Parent: `parent@test.com` / `123456`
3. Kiểm tra:
   - Xem lịch học (student001 có 3 lịch)
   - Xem điểm (student001 có 3 điểm)
   - Xem thông báo (có 3 thông báo)
   - Upload avatar (cần setup Cloudinary trước)

---

## Thêm nhiều dữ liệu hơn

Để app trông thực tế hơn, bạn nên:

1. Thêm nhiều học sinh (5-10 học sinh)
2. Thêm nhiều lịch học (mỗi học sinh 5-7 lịch/tuần)
3. Thêm nhiều điểm (mỗi môn có 3-5 điểm thành phần)
4. Thêm nhiều thông báo

Bạn có thể dùng Firebase Console để thêm thủ công, hoặc tôi có thể viết script Flutter để import dữ liệu hàng loạt.

---

## Troubleshooting

### Lỗi permission-denied

- Kiểm tra Security Rules đã publish chưa
- Kiểm tra user đã đăng nhập chưa
- Kiểm tra role của user có quyền không

### Không thấy dữ liệu

- Kiểm tra collection name đúng chưa (phân biệt chữ hoa/thường)
- Kiểm tra filter trong StreamBuilder (studentId, classId...)
- Xem log trong Flutter Debug Console

### Lỗi kết nối Firebase

- Kiểm tra `google-services.json` đã copy đúng chưa
- Chạy `flutter clean` và `flutter pub get`
- Rebuild app

---

## Liên hệ

Nếu cần hỗ trợ thêm, hãy hỏi tôi!
