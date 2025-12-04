class Grade {
  final String id;
  final String studentId; // Reference to student
  final String subject;
  final double score; // 0-10 or 0-100
  final String semester; // 1, 2
  final int schoolYear; // 2024
  final String? note;
  final String teacherId; // Reference to teacher who entered
  final DateTime createdAt;
  final DateTime? updatedAt;

  Grade({
    required this.id,
    required this.studentId,
    required this.subject,
    required this.score,
    required this.semester,
    required this.schoolYear,
    this.note,
    required this.teacherId,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) : createdAt = createdAt ?? DateTime.now(),
       updatedAt = updatedAt;

  factory Grade.fromMap(Map<String, dynamic> map) => Grade(
    id: map['id'] ?? '',
    studentId: map['studentId'] ?? '',
    subject: map['subject'] ?? '',
    score: (map['score'] ?? 0).toDouble(),
    semester: map['semester'] ?? '1',
    schoolYear: map['schoolYear'] ?? DateTime.now().year,
    note: map['note'],
    teacherId: map['teacherId'] ?? '',
    createdAt: map['createdAt'] != null
        ? DateTime.parse(map['createdAt'])
        : DateTime.now(),
    updatedAt: map['updatedAt'] != null
        ? DateTime.parse(map['updatedAt'])
        : null,
  );

  Map<String, dynamic> toMap() => {
    'id': id,
    'studentId': studentId,
    'subject': subject,
    'score': score,
    'semester': semester,
    'schoolYear': schoolYear,
    'note': note,
    'teacherId': teacherId,
    'createdAt': createdAt.toIso8601String(),
    'updatedAt': updatedAt?.toIso8601String(),
  };

  Grade copyWith({
    String? id,
    String? studentId,
    String? subject,
    double? score,
    String? semester,
    int? schoolYear,
    String? note,
    String? teacherId,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return Grade(
      id: id ?? this.id,
      studentId: studentId ?? this.studentId,
      subject: subject ?? this.subject,
      score: score ?? this.score,
      semester: semester ?? this.semester,
      schoolYear: schoolYear ?? this.schoolYear,
      note: note ?? this.note,
      teacherId: teacherId ?? this.teacherId,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}
