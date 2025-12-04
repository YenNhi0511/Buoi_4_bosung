import 'dart:math';

class Classroom {
  final String id;
  final String name;
  final String subject;
  final String teacherId;
  final String teacherName;
  final String joinCode; // Mã gia nhập 6 ký tự
  final List<String> studentIds; // Danh sách ID học sinh
  final String? description;
  final DateTime createdAt;

  Classroom({
    required this.id,
    required this.name,
    required this.subject,
    required this.teacherId,
    required this.teacherName,
    String? joinCode,
    List<String>? studentIds,
    this.description,
    DateTime? createdAt,
  }) : joinCode = joinCode ?? _generateJoinCode(),
       studentIds = studentIds ?? [],
       createdAt = createdAt ?? DateTime.now();

  // Tạo mã gia nhập ngẫu nhiên 6 ký tự
  static String _generateJoinCode() {
    const chars = 'ABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789';
    final random = Random();
    return List.generate(
      6,
      (index) => chars[random.nextInt(chars.length)],
    ).join();
  }

  factory Classroom.fromMap(Map<String, dynamic> map) => Classroom(
    id: map['id'] ?? '',
    name: map['name'] ?? '',
    subject: map['subject'] ?? '',
    teacherId: map['teacherId'] ?? '',
    teacherName: map['teacherName'] ?? '',
    joinCode: map['joinCode'] ?? '',
    studentIds: map['studentIds'] != null
        ? List<String>.from(
            map['studentIds'].toString().split(',').where((s) => s.isNotEmpty),
          )
        : [],
    description: map['description'],
    createdAt: map['createdAt'] != null
        ? DateTime.parse(map['createdAt'])
        : DateTime.now(),
  );

  Map<String, dynamic> toMap() => {
    'id': id,
    'name': name,
    'subject': subject,
    'teacherId': teacherId,
    'teacherName': teacherName,
    'joinCode': joinCode,
    'studentIds': studentIds.join(','),
    'description': description,
    'createdAt': createdAt.toIso8601String(),
  };

  Classroom copyWith({
    String? id,
    String? name,
    String? subject,
    String? teacherId,
    String? teacherName,
    String? joinCode,
    List<String>? studentIds,
    String? description,
    DateTime? createdAt,
  }) {
    return Classroom(
      id: id ?? this.id,
      name: name ?? this.name,
      subject: subject ?? this.subject,
      teacherId: teacherId ?? this.teacherId,
      teacherName: teacherName ?? this.teacherName,
      joinCode: joinCode ?? this.joinCode,
      studentIds: studentIds ?? this.studentIds,
      description: description ?? this.description,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  // Thêm học sinh vào lớp
  Classroom addStudent(String studentId) {
    if (!studentIds.contains(studentId)) {
      return copyWith(studentIds: [...studentIds, studentId]);
    }
    return this;
  }

  // Xóa học sinh khỏi lớp
  Classroom removeStudent(String studentId) {
    return copyWith(
      studentIds: studentIds.where((id) => id != studentId).toList(),
    );
  }

  // Kiểm tra học sinh có trong lớp không
  bool hasStudent(String studentId) => studentIds.contains(studentId);

  // Số lượng học sinh
  int get studentCount => studentIds.length;
}
