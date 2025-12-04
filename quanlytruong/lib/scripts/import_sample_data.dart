import 'package:flutter/material.dart';
import '../services/database_service.dart';
import '../models/user_model.dart';
import '../models/student_model.dart';
import '../models/schedule_model.dart';
import '../models/grade_model.dart';
import '../models/notification_model.dart';
import '../models/attendance_model.dart';

/// Script để import dữ liệu mẫu vào SQLite
///
/// Cách sử dụng:
/// 1. Chạy file này: flutter run -t lib/scripts/import_sample_data.dart
/// 2. Hoặc gọi ImportSampleData.importAll() từ màn hình admin

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const ImportDataApp());
}

class ImportDataApp extends StatelessWidget {
  const ImportDataApp({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Import Sample Data',
      home: const ImportDataScreen(),
    );
  }
}

class ImportDataScreen extends StatefulWidget {
  const ImportDataScreen({Key? key}) : super(key: key);

  @override
  State<ImportDataScreen> createState() => _ImportDataScreenState();
}

class _ImportDataScreenState extends State<ImportDataScreen> {
  bool _importing = false;
  String _status = 'Nhấn nút để import dữ liệu mẫu';
  List<String> _logs = [];

  void _addLog(String log) {
    setState(() {
      _logs.add('[${DateTime.now().toString().substring(11, 19)}] $log');
    });
  }

  Future<void> _importData() async {
    setState(() {
      _importing = true;
      _status = 'Đang import...';
      _logs.clear();
    });

    try {
      await ImportSampleData.importAll(onLog: _addLog);
      setState(() {
        _status = 'Import thành công!';
      });
    } catch (e) {
      setState(() {
        _status = 'Lỗi: $e';
      });
      _addLog('ERROR: $e');
    }

    setState(() {
      _importing = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Import Dữ Liệu Mẫu')),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  children: [
                    Text(
                      _status,
                      style: Theme.of(context).textTheme.titleLarge,
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 16),
                    if (_importing)
                      const CircularProgressIndicator()
                    else
                      ElevatedButton(
                        onPressed: _importData,
                        child: const Text('Bắt đầu Import'),
                      ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
            const Text('Log:', style: TextStyle(fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            Expanded(
              child: Container(
                decoration: BoxDecoration(
                  border: Border.all(color: Colors.grey),
                  borderRadius: BorderRadius.circular(4),
                ),
                child: ListView.builder(
                  itemCount: _logs.length,
                  itemBuilder: (context, index) {
                    return Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 2,
                      ),
                      child: Text(
                        _logs[index],
                        style: const TextStyle(fontSize: 12),
                      ),
                    );
                  },
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class ImportSampleData {
  static final DatabaseService _db = DatabaseService();

  /// Import tất cả dữ liệu mẫu
  static Future<void> importAll({Function(String)? onLog}) async {
    final log = onLog ?? (msg) => debugPrint(msg);

    log('Bắt đầu import dữ liệu mẫu...');

    // 1. Tạo users
    log('=== TẠO TÀI KHOẢN ===');
    final userIds = await _createUsers(log);

    // 2. Tạo students
    log('=== TẠO STUDENTS ===');
    await _createStudents(userIds, log);

    // 3. Tạo schedules
    log('=== TẠO SCHEDULES ===');
    await _createSchedules(userIds, log);

    // 4. Tạo grades
    log('=== TẠO GRADES ===');
    await _createGrades(userIds, log);

    // 5. Tạo notifications
    log('=== TẠO NOTIFICATIONS ===');
    await _createNotifications(userIds, log);

    // 6. Tạo attendance
    log('=== TẠO ATTENDANCE ===');
    await _createAttendance(userIds, log);

    log('✅ Hoàn thành import!');
  }

  /// Tạo tài khoản người dùng
  static Future<Map<String, String>> _createUsers(Function(String) log) async {
    final Map<String, String> userIds = {};

    final users = [
      AppUser(
        id: 'admin_001',
        email: 'admin@test.com',
        name: 'Quản trị viên',
        role: 'admin',
        password: '123456',
      ),
      AppUser(
        id: 'teacher_001',
        email: 'teacher@test.com',
        name: 'Nguyễn Văn Giáo',
        role: 'teacher',
        password: '123456',
      ),
      AppUser(
        id: 'teacher_002',
        email: 'teacher2@test.com',
        name: 'Trần Thị Hoa',
        role: 'teacher',
        password: '123456',
      ),
      AppUser(
        id: 'parent_001',
        email: 'parent@test.com',
        name: 'Nguyễn Văn Phụ',
        role: 'parent',
        password: '123456',
      ),
      AppUser(
        id: 'parent_002',
        email: 'parent2@test.com',
        name: 'Lê Thị Mẹ',
        role: 'parent',
        password: '123456',
      ),
      AppUser(
        id: 'student_001',
        email: 'student@test.com',
        name: 'Nguyễn Văn An',
        role: 'student',
        password: '123456',
      ),
      AppUser(
        id: 'student_002',
        email: 'student2@test.com',
        name: 'Trần Thị Bình',
        role: 'student',
        password: '123456',
      ),
      AppUser(
        id: 'student_003',
        email: 'student3@test.com',
        name: 'Lê Văn Cường',
        role: 'student',
        password: '123456',
      ),
    ];

    for (final user in users) {
      try {
        await _db.insertUser(user);
        userIds[user.id] = user.id;
        log('✓ Tạo user ${user.email}: ${user.id}');
      } catch (e) {
        log('! Lỗi tạo ${user.email}: $e');
      }
    }

    return userIds;
  }

  /// Tạo học sinh
  static Future<void> _createStudents(
    Map<String, String> userIds,
    Function(String) log,
  ) async {
    final students = [
      Student(
        id: 'stu_001',
        userId: 'student_001',
        name: 'Nguyễn Văn An',
        classRoom: '10A1',
        studentId: 'HS2024001',
        dateOfBirth: DateTime(2008, 5, 15),
        phone: '0901234567',
        address: '123 Đường ABC, Quận 1, TP.HCM',
        parentId: 'parent_001',
        enrollmentDate: DateTime(2024, 9, 1),
      ),
      Student(
        id: 'stu_002',
        userId: 'student_002',
        name: 'Trần Thị Bình',
        classRoom: '10A1',
        studentId: 'HS2024002',
        dateOfBirth: DateTime(2008, 8, 20),
        phone: '0901234568',
        address: '456 Đường XYZ, Quận 2, TP.HCM',
        parentId: 'parent_002',
        enrollmentDate: DateTime(2024, 9, 1),
      ),
      Student(
        id: 'stu_003',
        userId: 'student_003',
        name: 'Lê Văn Cường',
        classRoom: '10A2',
        studentId: 'HS2024003',
        dateOfBirth: DateTime(2008, 3, 10),
        phone: '0901234569',
        address: '789 Đường DEF, Quận 3, TP.HCM',
        parentId: 'parent_001',
        enrollmentDate: DateTime(2024, 9, 1),
      ),
    ];

    for (final student in students) {
      try {
        await _db.insertStudent(student);
        log('✓ Tạo học sinh ${student.name}');
      } catch (e) {
        log('! Lỗi tạo học sinh ${student.name}: $e');
      }
    }
  }

  /// Tạo thời khóa biểu
  static Future<void> _createSchedules(
    Map<String, String> userIds,
    Function(String) log,
  ) async {
    final schedules = [
      // Thứ 2
      Schedule(
        id: 'sch_001',
        classRoom: '10A1',
        subject: 'Toán học',
        teacherId: 'teacher_001',
        dayOfWeek: 'Thứ 2',
        startTime: '07:30',
        endTime: '08:15',
        room: 'P201',
      ),
      Schedule(
        id: 'sch_002',
        classRoom: '10A1',
        subject: 'Vật lý',
        teacherId: 'teacher_002',
        dayOfWeek: 'Thứ 2',
        startTime: '08:20',
        endTime: '09:05',
        room: 'P202',
      ),
      Schedule(
        id: 'sch_003',
        classRoom: '10A1',
        subject: 'Ngữ văn',
        teacherId: 'teacher_001',
        dayOfWeek: 'Thứ 2',
        startTime: '09:20',
        endTime: '10:05',
        room: 'P201',
      ),
      // Thứ 3
      Schedule(
        id: 'sch_004',
        classRoom: '10A1',
        subject: 'Hóa học',
        teacherId: 'teacher_002',
        dayOfWeek: 'Thứ 3',
        startTime: '07:30',
        endTime: '08:15',
        room: 'P203',
      ),
      Schedule(
        id: 'sch_005',
        classRoom: '10A1',
        subject: 'Tiếng Anh',
        teacherId: 'teacher_001',
        dayOfWeek: 'Thứ 3',
        startTime: '08:20',
        endTime: '09:05',
        room: 'P204',
      ),
      // Thứ 4
      Schedule(
        id: 'sch_006',
        classRoom: '10A1',
        subject: 'Sinh học',
        teacherId: 'teacher_002',
        dayOfWeek: 'Thứ 4',
        startTime: '07:30',
        endTime: '08:15',
        room: 'P205',
      ),
      Schedule(
        id: 'sch_007',
        classRoom: '10A1',
        subject: 'Lịch sử',
        teacherId: 'teacher_001',
        dayOfWeek: 'Thứ 4',
        startTime: '08:20',
        endTime: '09:05',
        room: 'P201',
      ),
      // Thứ 5
      Schedule(
        id: 'sch_008',
        classRoom: '10A1',
        subject: 'Địa lý',
        teacherId: 'teacher_002',
        dayOfWeek: 'Thứ 5',
        startTime: '07:30',
        endTime: '08:15',
        room: 'P206',
      ),
      Schedule(
        id: 'sch_009',
        classRoom: '10A1',
        subject: 'Toán học',
        teacherId: 'teacher_001',
        dayOfWeek: 'Thứ 5',
        startTime: '08:20',
        endTime: '09:05',
        room: 'P201',
      ),
      // Thứ 6
      Schedule(
        id: 'sch_010',
        classRoom: '10A1',
        subject: 'Thể dục',
        teacherId: 'teacher_002',
        dayOfWeek: 'Thứ 6',
        startTime: '07:30',
        endTime: '08:15',
        room: 'Sân vận động',
      ),
      Schedule(
        id: 'sch_011',
        classRoom: '10A1',
        subject: 'Tin học',
        teacherId: 'teacher_001',
        dayOfWeek: 'Thứ 6',
        startTime: '08:20',
        endTime: '09:05',
        room: 'P.Tin học',
      ),
      // Lớp 10A2
      Schedule(
        id: 'sch_012',
        classRoom: '10A2',
        subject: 'Toán học',
        teacherId: 'teacher_002',
        dayOfWeek: 'Thứ 2',
        startTime: '07:30',
        endTime: '08:15',
        room: 'P301',
      ),
      Schedule(
        id: 'sch_013',
        classRoom: '10A2',
        subject: 'Vật lý',
        teacherId: 'teacher_001',
        dayOfWeek: 'Thứ 2',
        startTime: '08:20',
        endTime: '09:05',
        room: 'P302',
      ),
    ];

    for (final schedule in schedules) {
      try {
        await _db.insertSchedule(schedule);
        log('✓ Tạo lịch ${schedule.subject} - ${schedule.dayOfWeek}');
      } catch (e) {
        log('! Lỗi tạo lịch: $e');
      }
    }
  }

  /// Tạo điểm
  static Future<void> _createGrades(
    Map<String, String> userIds,
    Function(String) log,
  ) async {
    final grades = [
      // Học sinh 1
      Grade(
        id: 'grade_001',
        studentId: 'stu_001',
        subject: 'Toán học',
        score: 8.5,
        semester: '1',
        schoolYear: 2024,
        teacherId: 'teacher_001',
        note: 'Tiến bộ tốt',
      ),
      Grade(
        id: 'grade_002',
        studentId: 'stu_001',
        subject: 'Vật lý',
        score: 7.0,
        semester: '1',
        schoolYear: 2024,
        teacherId: 'teacher_002',
      ),
      Grade(
        id: 'grade_003',
        studentId: 'stu_001',
        subject: 'Ngữ văn',
        score: 8.0,
        semester: '1',
        schoolYear: 2024,
        teacherId: 'teacher_001',
      ),
      Grade(
        id: 'grade_004',
        studentId: 'stu_001',
        subject: 'Tiếng Anh',
        score: 9.0,
        semester: '1',
        schoolYear: 2024,
        teacherId: 'teacher_001',
        note: 'Xuất sắc',
      ),
      // Học sinh 2
      Grade(
        id: 'grade_005',
        studentId: 'stu_002',
        subject: 'Toán học',
        score: 9.0,
        semester: '1',
        schoolYear: 2024,
        teacherId: 'teacher_001',
      ),
      Grade(
        id: 'grade_006',
        studentId: 'stu_002',
        subject: 'Vật lý',
        score: 8.5,
        semester: '1',
        schoolYear: 2024,
        teacherId: 'teacher_002',
      ),
      Grade(
        id: 'grade_007',
        studentId: 'stu_002',
        subject: 'Hóa học',
        score: 7.5,
        semester: '1',
        schoolYear: 2024,
        teacherId: 'teacher_002',
      ),
      // Học sinh 3
      Grade(
        id: 'grade_008',
        studentId: 'stu_003',
        subject: 'Toán học',
        score: 6.5,
        semester: '1',
        schoolYear: 2024,
        teacherId: 'teacher_002',
      ),
      Grade(
        id: 'grade_009',
        studentId: 'stu_003',
        subject: 'Ngữ văn',
        score: 7.0,
        semester: '1',
        schoolYear: 2024,
        teacherId: 'teacher_001',
      ),
    ];

    for (final grade in grades) {
      try {
        await _db.insertGrade(grade);
        log('✓ Tạo điểm ${grade.subject}: ${grade.score}');
      } catch (e) {
        log('! Lỗi tạo điểm: $e');
      }
    }
  }

  /// Tạo thông báo
  static Future<void> _createNotifications(
    Map<String, String> userIds,
    Function(String) log,
  ) async {
    final notifications = [
      AppNotification(
        id: 'noti_001',
        userId: 'student_001',
        title: 'Chào mừng năm học mới',
        message: 'Chúc em có một năm học thành công!',
        type: 'announcement',
      ),
      AppNotification(
        id: 'noti_002',
        userId: 'student_001',
        title: 'Thông báo kiểm tra',
        message: 'Lịch kiểm tra giữa kỳ môn Toán vào ngày 15/11/2024',
        type: 'exam',
      ),
      AppNotification(
        id: 'noti_003',
        userId: 'parent_001',
        title: 'Cập nhật điểm',
        message: 'Con bạn vừa có điểm mới môn Toán: 8.5',
        type: 'grade_update',
      ),
      AppNotification(
        id: 'noti_004',
        userId: 'student_002',
        title: 'Chào mừng năm học mới',
        message: 'Chúc em có một năm học thành công!',
        type: 'announcement',
      ),
      AppNotification(
        id: 'noti_005',
        userId: 'parent_002',
        title: 'Thông báo họp phụ huynh',
        message: 'Kính mời quý phụ huynh tham dự họp vào ngày 20/11/2024',
        type: 'event',
      ),
    ];

    for (final noti in notifications) {
      try {
        await _db.insertNotification(noti);
        log('✓ Tạo thông báo: ${noti.title}');
      } catch (e) {
        log('! Lỗi tạo thông báo: $e');
      }
    }
  }

  /// Tạo điểm danh
  static Future<void> _createAttendance(
    Map<String, String> userIds,
    Function(String) log,
  ) async {
    final today = DateTime.now();
    final yesterday = today.subtract(const Duration(days: 1));
    final twoDaysAgo = today.subtract(const Duration(days: 2));

    final attendances = [
      // Hôm nay
      Attendance(
        id: 'att_001',
        studentId: 'stu_001',
        classRoom: '10A1',
        date: today,
        status: 'present',
        recordedBy: 'teacher_001',
      ),
      Attendance(
        id: 'att_002',
        studentId: 'stu_002',
        classRoom: '10A1',
        date: today,
        status: 'present',
        recordedBy: 'teacher_001',
      ),
      Attendance(
        id: 'att_003',
        studentId: 'stu_003',
        classRoom: '10A2',
        date: today,
        status: 'late',
        note: 'Đến trễ 10 phút',
        recordedBy: 'teacher_002',
      ),
      // Hôm qua
      Attendance(
        id: 'att_004',
        studentId: 'stu_001',
        classRoom: '10A1',
        date: yesterday,
        status: 'present',
        recordedBy: 'teacher_001',
      ),
      Attendance(
        id: 'att_005',
        studentId: 'stu_002',
        classRoom: '10A1',
        date: yesterday,
        status: 'absent',
        note: 'Nghỉ ốm',
        recordedBy: 'teacher_001',
      ),
      Attendance(
        id: 'att_006',
        studentId: 'stu_003',
        classRoom: '10A2',
        date: yesterday,
        status: 'present',
        recordedBy: 'teacher_002',
      ),
      // Hai ngày trước
      Attendance(
        id: 'att_007',
        studentId: 'stu_001',
        classRoom: '10A1',
        date: twoDaysAgo,
        status: 'present',
        recordedBy: 'teacher_001',
      ),
      Attendance(
        id: 'att_008',
        studentId: 'stu_002',
        classRoom: '10A1',
        date: twoDaysAgo,
        status: 'present',
        recordedBy: 'teacher_001',
      ),
      Attendance(
        id: 'att_009',
        studentId: 'stu_003',
        classRoom: '10A2',
        date: twoDaysAgo,
        status: 'excused',
        note: 'Có phép',
        recordedBy: 'teacher_002',
      ),
    ];

    for (final att in attendances) {
      try {
        await _db.insertAttendance(att);
        log('✓ Tạo điểm danh: ${att.studentId} - ${att.status}');
      } catch (e) {
        log('! Lỗi tạo điểm danh: $e');
      }
    }
  }
}
