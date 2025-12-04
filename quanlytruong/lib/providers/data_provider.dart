import 'package:flutter/material.dart';
import '../models/student_model.dart';
import '../models/schedule_model.dart';
import '../models/grade_model.dart';
import '../models/notification_model.dart';
import '../models/attendance_model.dart';
import '../models/classroom_model.dart';
import '../models/user_model.dart';
import '../services/database_service.dart';

class DataProvider extends ChangeNotifier {
  final DatabaseService _db = DatabaseService();

  // Students
  List<Student> _students = [];
  List<Student> get students => _students;

  // Schedules
  List<Schedule> _schedules = [];
  List<Schedule> get schedules => _schedules;

  // Grades
  List<Grade> _grades = [];
  List<Grade> get grades => _grades;

  // Notifications
  List<AppNotification> _notifications = [];
  List<AppNotification> get notifications => _notifications;

  // Attendance
  List<Attendance> _attendance = [];
  List<Attendance> get attendance => _attendance;

  // Classrooms
  List<Classroom> _classrooms = [];
  List<Classroom> get classrooms => _classrooms;

  // ============= STUDENTS =============
  Future<void> loadStudents() async {
    try {
      _students = await _db.getAllStudents();
      notifyListeners();
    } catch (e) {
      rethrow;
    }
  }

  Future<void> addStudent(Student student) async {
    try {
      await _db.insertStudent(student);
      _students.add(student);
      notifyListeners();
    } catch (e) {
      rethrow;
    }
  }

  Future<void> updateStudent(Student student) async {
    try {
      await _db.updateStudent(student);
      final index = _students.indexWhere((s) => s.id == student.id);
      if (index != -1) {
        _students[index] = student;
        notifyListeners();
      }
    } catch (e) {
      rethrow;
    }
  }

  Future<void> deleteStudent(String studentId) async {
    try {
      await _db.deleteStudent(studentId);
      _students.removeWhere((s) => s.id == studentId);
      notifyListeners();
    } catch (e) {
      rethrow;
    }
  }

  Future<Student?> getStudentByUserId(String userId) async {
    try {
      return await _db.getStudentByUserId(userId);
    } catch (e) {
      rethrow;
    }
  }

  Future<List<Student>> getStudentsByClassRoom(String classRoom) async {
    try {
      return await _db.getStudentsByClassRoom(classRoom);
    } catch (e) {
      rethrow;
    }
  }

  Future<List<Student>> getStudentsByParentId(String parentId) async {
    try {
      return await _db.getStudentsByParentId(parentId);
    } catch (e) {
      rethrow;
    }
  }

  // ============= SCHEDULES =============
  Future<void> loadSchedules() async {
    try {
      _schedules = await _db.getAllSchedules();
      notifyListeners();
    } catch (e) {
      rethrow;
    }
  }

  Future<void> addSchedule(Schedule schedule) async {
    try {
      await _db.insertSchedule(schedule);
      _schedules.add(schedule);
      notifyListeners();
    } catch (e) {
      rethrow;
    }
  }

  Future<void> updateSchedule(Schedule schedule) async {
    try {
      await _db.updateSchedule(schedule);
      final index = _schedules.indexWhere((s) => s.id == schedule.id);
      if (index != -1) {
        _schedules[index] = schedule;
        notifyListeners();
      }
    } catch (e) {
      rethrow;
    }
  }

  Future<void> deleteSchedule(String scheduleId) async {
    try {
      await _db.deleteSchedule(scheduleId);
      _schedules.removeWhere((s) => s.id == scheduleId);
      notifyListeners();
    } catch (e) {
      rethrow;
    }
  }

  Future<List<Schedule>> getSchedulesByClassRoom(String classRoom) async {
    try {
      return await _db.getSchedulesByClassRoom(classRoom);
    } catch (e) {
      rethrow;
    }
  }

  Future<List<Schedule>> getSchedulesByTeacher(String teacherId) async {
    try {
      return await _db.getSchedulesByTeacher(teacherId);
    } catch (e) {
      rethrow;
    }
  }

  // ============= GRADES =============
  Future<void> loadGrades() async {
    try {
      _grades = await _db.getAllGrades();
      notifyListeners();
    } catch (e) {
      rethrow;
    }
  }

  Future<void> addGrade(Grade grade) async {
    try {
      await _db.insertGrade(grade);
      _grades.add(grade);
      notifyListeners();
    } catch (e) {
      rethrow;
    }
  }

  Future<void> updateGrade(Grade grade) async {
    try {
      await _db.updateGrade(grade);
      final index = _grades.indexWhere((g) => g.id == grade.id);
      if (index != -1) {
        _grades[index] = grade;
        notifyListeners();
      }
    } catch (e) {
      rethrow;
    }
  }

  Future<void> deleteGrade(String gradeId) async {
    try {
      await _db.deleteGrade(gradeId);
      _grades.removeWhere((g) => g.id == gradeId);
      notifyListeners();
    } catch (e) {
      rethrow;
    }
  }

  Future<List<Grade>> getGradesByStudent(String studentId) async {
    try {
      return await _db.getGradesByStudent(studentId);
    } catch (e) {
      rethrow;
    }
  }

  Future<List<Grade>> getGradesByStudentAndSubject(
    String studentId,
    String subject,
  ) async {
    try {
      return await _db.getGradesByStudentAndSubject(studentId, subject);
    } catch (e) {
      rethrow;
    }
  }

  // ============= NOTIFICATIONS =============
  Future<void> loadNotifications(String userId) async {
    try {
      _notifications = await _db.getNotificationsByUser(userId);
      notifyListeners();
    } catch (e) {
      rethrow;
    }
  }

  Future<void> addNotification(AppNotification notification) async {
    try {
      await _db.insertNotification(notification);
      _notifications.insert(0, notification);
      notifyListeners();
    } catch (e) {
      rethrow;
    }
  }

  Future<void> markNotificationAsRead(String notificationId) async {
    try {
      await _db.markNotificationAsRead(notificationId);
      final index = _notifications.indexWhere((n) => n.id == notificationId);
      if (index != -1) {
        final notification = _notifications[index];
        _notifications[index] = notification.copyWith(isRead: true);
        notifyListeners();
      }
    } catch (e) {
      rethrow;
    }
  }

  Future<void> deleteNotification(String notificationId) async {
    try {
      await _db.deleteNotification(notificationId);
      _notifications.removeWhere((n) => n.id == notificationId);
      notifyListeners();
    } catch (e) {
      rethrow;
    }
  }

  Future<List<AppNotification>> getUnreadNotifications(String userId) async {
    try {
      return await _db.getUnreadNotificationsByUser(userId);
    } catch (e) {
      rethrow;
    }
  }

  // ============= ATTENDANCE =============
  Future<void> loadAttendance() async {
    try {
      _attendance = await _db.getAllAttendance();
      notifyListeners();
    } catch (e) {
      rethrow;
    }
  }

  Future<void> addAttendance(Attendance att) async {
    try {
      await _db.insertAttendance(att);
      _attendance.add(att);
      notifyListeners();
    } catch (e) {
      rethrow;
    }
  }

  Future<void> updateAttendance(Attendance att) async {
    try {
      await _db.updateAttendance(att);
      final index = _attendance.indexWhere((a) => a.id == att.id);
      if (index != -1) {
        _attendance[index] = att;
        notifyListeners();
      }
    } catch (e) {
      rethrow;
    }
  }

  Future<void> deleteAttendance(String attendanceId) async {
    try {
      await _db.deleteAttendance(attendanceId);
      _attendance.removeWhere((a) => a.id == attendanceId);
      notifyListeners();
    } catch (e) {
      rethrow;
    }
  }

  Future<List<Attendance>> getAttendanceByStudent(String studentId) async {
    try {
      return await _db.getAttendanceByStudent(studentId);
    } catch (e) {
      rethrow;
    }
  }

  Future<List<Attendance>> getAttendanceByClassRoom(String classRoom) async {
    try {
      return await _db.getAttendanceByClassRoom(classRoom);
    } catch (e) {
      rethrow;
    }
  }

  Future<List<Attendance>> getAttendanceByDate(DateTime date) async {
    try {
      return await _db.getAttendanceByDate(date);
    } catch (e) {
      rethrow;
    }
  }

  // ============= CLASSROOMS =============
  Future<void> loadClassrooms() async {
    try {
      _classrooms = await _db.getAllClassrooms();
      notifyListeners();
    } catch (e) {
      rethrow;
    }
  }

  Future<void> loadClassroomsByTeacher(String teacherId) async {
    try {
      _classrooms = await _db.getClassroomsByTeacher(teacherId);
      notifyListeners();
    } catch (e) {
      rethrow;
    }
  }

  Future<void> loadClassroomsByStudent(String studentId) async {
    try {
      _classrooms = await _db.getClassroomsByStudent(studentId);
      notifyListeners();
    } catch (e) {
      rethrow;
    }
  }

  Future<void> addClassroom(Classroom classroom) async {
    try {
      await _db.insertClassroom(classroom);
      _classrooms.insert(0, classroom);
      notifyListeners();
    } catch (e) {
      rethrow;
    }
  }

  Future<void> updateClassroom(Classroom classroom) async {
    try {
      await _db.updateClassroom(classroom);
      final index = _classrooms.indexWhere((c) => c.id == classroom.id);
      if (index != -1) {
        _classrooms[index] = classroom;
        notifyListeners();
      }
    } catch (e) {
      rethrow;
    }
  }

  Future<void> deleteClassroom(String classroomId) async {
    try {
      await _db.deleteClassroom(classroomId);
      _classrooms.removeWhere((c) => c.id == classroomId);
      notifyListeners();
    } catch (e) {
      rethrow;
    }
  }

  Future<Classroom?> getClassroomByJoinCode(String joinCode) async {
    try {
      return await _db.getClassroomByJoinCode(joinCode);
    } catch (e) {
      rethrow;
    }
  }

  Future<bool> joinClassroom(String joinCode, String studentId) async {
    try {
      final success = await _db.joinClassroom(joinCode, studentId);
      if (success) {
        // Reload classrooms for student
        await loadClassroomsByStudent(studentId);
      }
      return success;
    } catch (e) {
      rethrow;
    }
  }

  Future<bool> leaveClassroom(String classroomId, String studentId) async {
    try {
      final success = await _db.leaveClassroom(classroomId, studentId);
      if (success) {
        _classrooms.removeWhere((c) => c.id == classroomId);
        notifyListeners();
      }
      return success;
    } catch (e) {
      rethrow;
    }
  }

  Future<List<Classroom>> getClassroomsByTeacher(String teacherId) async {
    try {
      return await _db.getClassroomsByTeacher(teacherId);
    } catch (e) {
      rethrow;
    }
  }

  Future<List<Classroom>> getClassroomsByStudent(String studentId) async {
    try {
      return await _db.getClassroomsByStudent(studentId);
    } catch (e) {
      rethrow;
    }
  }

  /// Lấy danh sách học sinh (users) từ các lớp học của giảng viên
  Future<List<AppUser>> getStudentsFromTeacherClassrooms(
    String teacherId,
  ) async {
    try {
      // Lấy tất cả lớp học của giảng viên
      final teacherClassrooms = await _db.getClassroomsByTeacher(teacherId);

      // Thu thập tất cả studentIds từ các lớp
      final Set<String> allStudentIds = {};
      for (final classroom in teacherClassrooms) {
        allStudentIds.addAll(classroom.studentIds);
      }

      if (allStudentIds.isEmpty) return [];

      // Lấy thông tin users theo ids
      return await _db.getUsersByIds(allStudentIds.toList());
    } catch (e) {
      rethrow;
    }
  }

  /// Lấy danh sách học sinh từ một lớp học cụ thể
  Future<List<AppUser>> getStudentsFromClassroom(String classroomId) async {
    try {
      final classroom = await _db.getClassroomById(classroomId);
      if (classroom == null || classroom.studentIds.isEmpty) return [];

      return await _db.getUsersByIds(classroom.studentIds);
    } catch (e) {
      rethrow;
    }
  }
}
