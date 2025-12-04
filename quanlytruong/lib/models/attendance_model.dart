class Attendance {
  final String id;
  final String studentId; // Reference to student
  final String classRoom;
  final DateTime date;
  final String status; // present, absent, late, excused
  final String? note;
  final String recordedBy; // Teacher ID
  final DateTime createdAt;

  Attendance({
    required this.id,
    required this.studentId,
    required this.classRoom,
    required this.date,
    required this.status,
    this.note,
    required this.recordedBy,
    DateTime? createdAt,
  }) : createdAt = createdAt ?? DateTime.now();

  factory Attendance.fromMap(Map<String, dynamic> map) => Attendance(
    id: map['id'] ?? '',
    studentId: map['studentId'] ?? '',
    classRoom: map['classRoom'] ?? '',
    date: map['date'] != null ? DateTime.parse(map['date']) : DateTime.now(),
    status: map['status'] ?? 'present',
    note: map['note'],
    recordedBy: map['recordedBy'] ?? '',
    createdAt: map['createdAt'] != null
        ? DateTime.parse(map['createdAt'])
        : DateTime.now(),
  );

  Map<String, dynamic> toMap() => {
    'id': id,
    'studentId': studentId,
    'classRoom': classRoom,
    'date': date.toIso8601String(),
    'status': status,
    'note': note,
    'recordedBy': recordedBy,
    'createdAt': createdAt.toIso8601String(),
  };

  Attendance copyWith({
    String? id,
    String? studentId,
    String? classRoom,
    DateTime? date,
    String? status,
    String? note,
    String? recordedBy,
    DateTime? createdAt,
  }) {
    return Attendance(
      id: id ?? this.id,
      studentId: studentId ?? this.studentId,
      classRoom: classRoom ?? this.classRoom,
      date: date ?? this.date,
      status: status ?? this.status,
      note: note ?? this.note,
      recordedBy: recordedBy ?? this.recordedBy,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}
