import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import 'package:path_provider/path_provider.dart';
import '../models/user_model.dart';
import '../models/student_model.dart';
import '../models/schedule_model.dart';
import '../models/grade_model.dart';
import '../models/notification_model.dart';
import '../models/attendance_model.dart';
import '../models/classroom_model.dart';

class DatabaseService {
  static final DatabaseService _instance = DatabaseService._internal();

  factory DatabaseService() {
    return _instance;
  }

  DatabaseService._internal();

  static Database? _database;

  Future<Database> get database async {
    _database ??= await _initDatabase();
    return _database!;
  }

  Future<Database> _initDatabase() async {
    final documentsDirectory = await getApplicationDocumentsDirectory();
    final path = join(documentsDirectory.path, 'quanlytruong.db');

    return openDatabase(
      path,
      version: 2,
      onCreate: _onCreate,
      onUpgrade: _onUpgrade,
    );
  }

  Future<void> _onUpgrade(Database db, int oldVersion, int newVersion) async {
    if (oldVersion < 2) {
      // Add classrooms table in version 2
      await db.execute('''
        CREATE TABLE IF NOT EXISTS classrooms (
          id TEXT PRIMARY KEY,
          name TEXT NOT NULL,
          subject TEXT NOT NULL,
          teacherId TEXT NOT NULL,
          teacherName TEXT NOT NULL,
          joinCode TEXT UNIQUE NOT NULL,
          studentIds TEXT,
          description TEXT,
          createdAt TEXT NOT NULL,
          FOREIGN KEY (teacherId) REFERENCES users(id)
        )
      ''');
    }
  }

  Future<void> _onCreate(Database db, int version) async {
    // Users table
    await db.execute('''
      CREATE TABLE users (
        id TEXT PRIMARY KEY,
        name TEXT NOT NULL,
        email TEXT UNIQUE NOT NULL,
        password TEXT NOT NULL,
        role TEXT NOT NULL,
        avatarUrl TEXT,
        createdAt TEXT NOT NULL
      )
    ''');

    // Students table
    await db.execute('''
      CREATE TABLE students (
        id TEXT PRIMARY KEY,
        userId TEXT NOT NULL,
        name TEXT NOT NULL,
        classRoom TEXT NOT NULL,
        studentId TEXT UNIQUE NOT NULL,
        parentId TEXT,
        dateOfBirth TEXT NOT NULL,
        phone TEXT,
        address TEXT,
        enrollmentDate TEXT NOT NULL,
        FOREIGN KEY (userId) REFERENCES users(id),
        FOREIGN KEY (parentId) REFERENCES users(id)
      )
    ''');

    // Schedules table
    await db.execute('''
      CREATE TABLE schedules (
        id TEXT PRIMARY KEY,
        classRoom TEXT NOT NULL,
        subject TEXT NOT NULL,
        teacherId TEXT NOT NULL,
        dayOfWeek TEXT NOT NULL,
        startTime TEXT NOT NULL,
        endTime TEXT NOT NULL,
        room TEXT,
        createdAt TEXT NOT NULL,
        FOREIGN KEY (teacherId) REFERENCES users(id)
      )
    ''');

    // Grades table
    await db.execute('''
      CREATE TABLE grades (
        id TEXT PRIMARY KEY,
        studentId TEXT NOT NULL,
        subject TEXT NOT NULL,
        score REAL NOT NULL,
        semester TEXT NOT NULL,
        schoolYear INTEGER NOT NULL,
        note TEXT,
        teacherId TEXT NOT NULL,
        createdAt TEXT NOT NULL,
        updatedAt TEXT,
        FOREIGN KEY (studentId) REFERENCES students(id),
        FOREIGN KEY (teacherId) REFERENCES users(id)
      )
    ''');

    // Notifications table
    await db.execute('''
      CREATE TABLE notifications (
        id TEXT PRIMARY KEY,
        userId TEXT NOT NULL,
        title TEXT NOT NULL,
        message TEXT NOT NULL,
        imageUrl TEXT,
        type TEXT NOT NULL,
        relatedId TEXT,
        isRead INTEGER NOT NULL DEFAULT 0,
        createdAt TEXT NOT NULL,
        FOREIGN KEY (userId) REFERENCES users(id)
      )
    ''');

    // Attendance table
    await db.execute('''
      CREATE TABLE attendance (
        id TEXT PRIMARY KEY,
        studentId TEXT NOT NULL,
        classRoom TEXT NOT NULL,
        date TEXT NOT NULL,
        status TEXT NOT NULL,
        note TEXT,
        recordedBy TEXT NOT NULL,
        createdAt TEXT NOT NULL,
        FOREIGN KEY (studentId) REFERENCES students(id),
        FOREIGN KEY (recordedBy) REFERENCES users(id)
      )
    ''');

    // Classrooms table
    await db.execute('''
      CREATE TABLE classrooms (
        id TEXT PRIMARY KEY,
        name TEXT NOT NULL,
        subject TEXT NOT NULL,
        teacherId TEXT NOT NULL,
        teacherName TEXT NOT NULL,
        joinCode TEXT UNIQUE NOT NULL,
        studentIds TEXT,
        description TEXT,
        createdAt TEXT NOT NULL,
        FOREIGN KEY (teacherId) REFERENCES users(id)
      )
    ''');
  }

  // ============= USERS =============
  Future<void> insertUser(AppUser user) async {
    final db = await database;
    await db.insert(
      'users',
      user.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<AppUser?> getUserById(String id) async {
    final db = await database;
    final result = await db.query('users', where: 'id = ?', whereArgs: [id]);
    if (result.isEmpty) return null;
    return AppUser.fromMap(result.first);
  }

  Future<AppUser?> getUserByEmail(String email) async {
    final db = await database;
    final result = await db.query(
      'users',
      where: 'email = ?',
      whereArgs: [email],
    );
    if (result.isEmpty) return null;
    return AppUser.fromMap(result.first);
  }

  Future<List<AppUser>> getAllUsers() async {
    final db = await database;
    final result = await db.query('users');
    return result.map((map) => AppUser.fromMap(map)).toList();
  }

  Future<void> updateUser(AppUser user) async {
    final db = await database;
    await db.update(
      'users',
      user.toMap(),
      where: 'id = ?',
      whereArgs: [user.id],
    );
  }

  Future<void> deleteUser(String id) async {
    final db = await database;
    await db.delete('users', where: 'id = ?', whereArgs: [id]);
  }

  Future<List<AppUser>> getUsersByIds(List<String> ids) async {
    if (ids.isEmpty) return [];
    final db = await database;
    final placeholders = List.generate(ids.length, (_) => '?').join(',');
    final result = await db.query(
      'users',
      where: 'id IN ($placeholders)',
      whereArgs: ids,
    );
    return result.map((map) => AppUser.fromMap(map)).toList();
  }

  Future<List<AppUser>> getUsersByRole(String role) async {
    final db = await database;
    final result = await db.query(
      'users',
      where: 'role = ?',
      whereArgs: [role],
    );
    return result.map((map) => AppUser.fromMap(map)).toList();
  }

  // ============= STUDENTS =============
  Future<void> insertStudent(Student student) async {
    final db = await database;
    await db.insert(
      'students',
      student.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<Student?> getStudentById(String id) async {
    final db = await database;
    final result = await db.query('students', where: 'id = ?', whereArgs: [id]);
    if (result.isEmpty) return null;
    return Student.fromMap(result.first);
  }

  Future<Student?> getStudentByUserId(String userId) async {
    final db = await database;
    final result = await db.query(
      'students',
      where: 'userId = ?',
      whereArgs: [userId],
    );
    if (result.isEmpty) return null;
    return Student.fromMap(result.first);
  }

  Future<List<Student>> getStudentsByClassRoom(String classRoom) async {
    final db = await database;
    final result = await db.query(
      'students',
      where: 'classRoom = ?',
      whereArgs: [classRoom],
    );
    return result.map((map) => Student.fromMap(map)).toList();
  }

  Future<List<Student>> getStudentsByParentId(String parentId) async {
    final db = await database;
    final result = await db.query(
      'students',
      where: 'parentId = ?',
      whereArgs: [parentId],
    );
    return result.map((map) => Student.fromMap(map)).toList();
  }

  Future<List<Student>> getAllStudents() async {
    final db = await database;
    final result = await db.query('students');
    return result.map((map) => Student.fromMap(map)).toList();
  }

  Future<void> updateStudent(Student student) async {
    final db = await database;
    await db.update(
      'students',
      student.toMap(),
      where: 'id = ?',
      whereArgs: [student.id],
    );
  }

  Future<void> deleteStudent(String id) async {
    final db = await database;
    await db.delete('students', where: 'id = ?', whereArgs: [id]);
  }

  // ============= SCHEDULES =============
  Future<void> insertSchedule(Schedule schedule) async {
    final db = await database;
    await db.insert(
      'schedules',
      schedule.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<Schedule?> getScheduleById(String id) async {
    final db = await database;
    final result = await db.query(
      'schedules',
      where: 'id = ?',
      whereArgs: [id],
    );
    if (result.isEmpty) return null;
    return Schedule.fromMap(result.first);
  }

  Future<List<Schedule>> getSchedulesByClassRoom(String classRoom) async {
    final db = await database;
    final result = await db.query(
      'schedules',
      where: 'classRoom = ?',
      whereArgs: [classRoom],
      orderBy: 'dayOfWeek, startTime',
    );
    return result.map((map) => Schedule.fromMap(map)).toList();
  }

  Future<List<Schedule>> getSchedulesByTeacher(String teacherId) async {
    final db = await database;
    final result = await db.query(
      'schedules',
      where: 'teacherId = ?',
      whereArgs: [teacherId],
      orderBy: 'dayOfWeek, startTime',
    );
    return result.map((map) => Schedule.fromMap(map)).toList();
  }

  Future<List<Schedule>> getAllSchedules() async {
    final db = await database;
    final result = await db.query('schedules');
    return result.map((map) => Schedule.fromMap(map)).toList();
  }

  Future<void> updateSchedule(Schedule schedule) async {
    final db = await database;
    await db.update(
      'schedules',
      schedule.toMap(),
      where: 'id = ?',
      whereArgs: [schedule.id],
    );
  }

  Future<void> deleteSchedule(String id) async {
    final db = await database;
    await db.delete('schedules', where: 'id = ?', whereArgs: [id]);
  }

  // ============= GRADES =============
  Future<void> insertGrade(Grade grade) async {
    final db = await database;
    await db.insert(
      'grades',
      grade.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<Grade?> getGradeById(String id) async {
    final db = await database;
    final result = await db.query('grades', where: 'id = ?', whereArgs: [id]);
    if (result.isEmpty) return null;
    return Grade.fromMap(result.first);
  }

  Future<List<Grade>> getGradesByStudent(String studentId) async {
    final db = await database;
    final result = await db.query(
      'grades',
      where: 'studentId = ?',
      whereArgs: [studentId],
      orderBy: 'subject, semester',
    );
    return result.map((map) => Grade.fromMap(map)).toList();
  }

  Future<List<Grade>> getGradesByStudentAndSubject(
    String studentId,
    String subject,
  ) async {
    final db = await database;
    final result = await db.query(
      'grades',
      where: 'studentId = ? AND subject = ?',
      whereArgs: [studentId, subject],
      orderBy: 'semester, schoolYear DESC',
    );
    return result.map((map) => Grade.fromMap(map)).toList();
  }

  Future<List<Grade>> getAllGrades() async {
    final db = await database;
    final result = await db.query('grades');
    return result.map((map) => Grade.fromMap(map)).toList();
  }

  Future<void> updateGrade(Grade grade) async {
    final db = await database;
    await db.update(
      'grades',
      grade.toMap(),
      where: 'id = ?',
      whereArgs: [grade.id],
    );
  }

  Future<void> deleteGrade(String id) async {
    final db = await database;
    await db.delete('grades', where: 'id = ?', whereArgs: [id]);
  }

  // ============= NOTIFICATIONS =============
  Future<void> insertNotification(AppNotification notification) async {
    final db = await database;
    await db.insert('notifications', {
      ...notification.toMap(),
      'isRead': notification.isRead ? 1 : 0,
    }, conflictAlgorithm: ConflictAlgorithm.replace);
  }

  Future<AppNotification?> getNotificationById(String id) async {
    final db = await database;
    final result = await db.query(
      'notifications',
      where: 'id = ?',
      whereArgs: [id],
    );
    if (result.isEmpty) return null;
    final map = result.first;
    return AppNotification.fromMap({
      ...map,
      'isRead': (map['isRead'] as int) == 1,
    });
  }

  Future<List<AppNotification>> getNotificationsByUser(String userId) async {
    final db = await database;
    final result = await db.query(
      'notifications',
      where: 'userId = ?',
      whereArgs: [userId],
      orderBy: 'createdAt DESC',
    );
    return result
        .map(
          (map) => AppNotification.fromMap({
            ...map,
            'isRead': (map['isRead'] as int) == 1,
          }),
        )
        .toList();
  }

  Future<List<AppNotification>> getUnreadNotificationsByUser(
    String userId,
  ) async {
    final db = await database;
    final result = await db.query(
      'notifications',
      where: 'userId = ? AND isRead = 0',
      whereArgs: [userId],
      orderBy: 'createdAt DESC',
    );
    return result
        .map(
          (map) => AppNotification.fromMap({
            ...map,
            'isRead': (map['isRead'] as int) == 1,
          }),
        )
        .toList();
  }

  Future<List<AppNotification>> getAllNotifications() async {
    final db = await database;
    final result = await db.query('notifications');
    return result
        .map(
          (map) => AppNotification.fromMap({
            ...map,
            'isRead': (map['isRead'] as int) == 1,
          }),
        )
        .toList();
  }

  Future<void> updateNotification(AppNotification notification) async {
    final db = await database;
    await db.update(
      'notifications',
      {...notification.toMap(), 'isRead': notification.isRead ? 1 : 0},
      where: 'id = ?',
      whereArgs: [notification.id],
    );
  }

  Future<void> markNotificationAsRead(String id) async {
    final db = await database;
    await db.update(
      'notifications',
      {'isRead': 1},
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<void> deleteNotification(String id) async {
    final db = await database;
    await db.delete('notifications', where: 'id = ?', whereArgs: [id]);
  }

  // ============= ATTENDANCE =============
  Future<void> insertAttendance(Attendance attendance) async {
    final db = await database;
    await db.insert(
      'attendance',
      attendance.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<Attendance?> getAttendanceById(String id) async {
    final db = await database;
    final result = await db.query(
      'attendance',
      where: 'id = ?',
      whereArgs: [id],
    );
    if (result.isEmpty) return null;
    return Attendance.fromMap(result.first);
  }

  Future<List<Attendance>> getAttendanceByStudent(String studentId) async {
    final db = await database;
    final result = await db.query(
      'attendance',
      where: 'studentId = ?',
      whereArgs: [studentId],
      orderBy: 'date DESC',
    );
    return result.map((map) => Attendance.fromMap(map)).toList();
  }

  Future<List<Attendance>> getAttendanceByClassRoom(String classRoom) async {
    final db = await database;
    final result = await db.query(
      'attendance',
      where: 'classRoom = ?',
      whereArgs: [classRoom],
      orderBy: 'date DESC',
    );
    return result.map((map) => Attendance.fromMap(map)).toList();
  }

  Future<List<Attendance>> getAttendanceByDate(DateTime date) async {
    final db = await database;
    final dateStr = date.toIso8601String().split('T')[0];
    final result = await db.query(
      'attendance',
      where: "date LIKE ?",
      whereArgs: ['$dateStr%'],
    );
    return result.map((map) => Attendance.fromMap(map)).toList();
  }

  Future<List<Attendance>> getAllAttendance() async {
    final db = await database;
    final result = await db.query('attendance');
    return result.map((map) => Attendance.fromMap(map)).toList();
  }

  Future<void> updateAttendance(Attendance attendance) async {
    final db = await database;
    await db.update(
      'attendance',
      attendance.toMap(),
      where: 'id = ?',
      whereArgs: [attendance.id],
    );
  }

  Future<void> deleteAttendance(String id) async {
    final db = await database;
    await db.delete('attendance', where: 'id = ?', whereArgs: [id]);
  }

  // ============= CLASSROOMS =============
  Future<void> insertClassroom(Classroom classroom) async {
    final db = await database;
    await db.insert(
      'classrooms',
      classroom.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<Classroom?> getClassroomById(String id) async {
    final db = await database;
    final result = await db.query(
      'classrooms',
      where: 'id = ?',
      whereArgs: [id],
    );
    if (result.isEmpty) return null;
    return Classroom.fromMap(result.first);
  }

  Future<Classroom?> getClassroomByJoinCode(String joinCode) async {
    final db = await database;
    final result = await db.query(
      'classrooms',
      where: 'joinCode = ?',
      whereArgs: [joinCode.toUpperCase()],
    );
    if (result.isEmpty) return null;
    return Classroom.fromMap(result.first);
  }

  Future<List<Classroom>> getClassroomsByTeacher(String teacherId) async {
    final db = await database;
    final result = await db.query(
      'classrooms',
      where: 'teacherId = ?',
      whereArgs: [teacherId],
      orderBy: 'createdAt DESC',
    );
    return result.map((map) => Classroom.fromMap(map)).toList();
  }

  Future<List<Classroom>> getClassroomsByStudent(String studentId) async {
    final db = await database;
    final result = await db.query(
      'classrooms',
      where: "studentIds LIKE ?",
      whereArgs: ['%$studentId%'],
      orderBy: 'createdAt DESC',
    );
    return result.map((map) => Classroom.fromMap(map)).toList();
  }

  Future<List<Classroom>> getAllClassrooms() async {
    final db = await database;
    final result = await db.query('classrooms', orderBy: 'createdAt DESC');
    return result.map((map) => Classroom.fromMap(map)).toList();
  }

  Future<void> updateClassroom(Classroom classroom) async {
    final db = await database;
    await db.update(
      'classrooms',
      classroom.toMap(),
      where: 'id = ?',
      whereArgs: [classroom.id],
    );
  }

  Future<void> deleteClassroom(String id) async {
    final db = await database;
    await db.delete('classrooms', where: 'id = ?', whereArgs: [id]);
  }

  Future<bool> joinClassroom(String joinCode, String studentId) async {
    final classroom = await getClassroomByJoinCode(joinCode);
    if (classroom == null) return false;

    if (classroom.hasStudent(studentId)) return true; // Already joined

    final updatedClassroom = classroom.addStudent(studentId);
    await updateClassroom(updatedClassroom);
    return true;
  }

  Future<bool> leaveClassroom(String classroomId, String studentId) async {
    final classroom = await getClassroomById(classroomId);
    if (classroom == null) return false;

    final updatedClassroom = classroom.removeStudent(studentId);
    await updateClassroom(updatedClassroom);
    return true;
  }

  // ============= DATABASE MANAGEMENT =============
  Future<void> clearDatabase() async {
    final db = await database;
    await db.delete('attendance');
    await db.delete('notifications');
    await db.delete('grades');
    await db.delete('schedules');
    await db.delete('students');
    await db.delete('users');
  }

  Future<void> closeDatabase() async {
    final db = await database;
    await db.close();
    _database = null;
  }
}
