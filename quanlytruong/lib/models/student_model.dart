class Student {
  final String id;
  final String userId; // Reference to AppUser
  final String name;
  final String classRoom;
  final String studentId; // Student ID number
  final String? parentId; // Reference to parent user if applicable
  final DateTime dateOfBirth;
  final String? phone;
  final String? address;
  final DateTime enrollmentDate;

  Student({
    required this.id,
    required this.userId,
    required this.name,
    required this.classRoom,
    required this.studentId,
    this.parentId,
    required this.dateOfBirth,
    this.phone,
    this.address,
    required this.enrollmentDate,
  });

  factory Student.fromMap(Map<String, dynamic> map) => Student(
    id: map['id'] ?? '',
    userId: map['userId'] ?? '',
    name: map['name'] ?? '',
    classRoom: map['classRoom'] ?? '',
    studentId: map['studentId'] ?? '',
    parentId: map['parentId'],
    dateOfBirth: map['dateOfBirth'] != null
        ? DateTime.parse(map['dateOfBirth'])
        : DateTime.now(),
    phone: map['phone'],
    address: map['address'],
    enrollmentDate: map['enrollmentDate'] != null
        ? DateTime.parse(map['enrollmentDate'])
        : DateTime.now(),
  );

  Map<String, dynamic> toMap() => {
    'id': id,
    'userId': userId,
    'name': name,
    'classRoom': classRoom,
    'studentId': studentId,
    'parentId': parentId,
    'dateOfBirth': dateOfBirth.toIso8601String(),
    'phone': phone,
    'address': address,
    'enrollmentDate': enrollmentDate.toIso8601String(),
  };

  Student copyWith({
    String? id,
    String? userId,
    String? name,
    String? classRoom,
    String? studentId,
    String? parentId,
    DateTime? dateOfBirth,
    String? phone,
    String? address,
    DateTime? enrollmentDate,
  }) {
    return Student(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      name: name ?? this.name,
      classRoom: classRoom ?? this.classRoom,
      studentId: studentId ?? this.studentId,
      parentId: parentId ?? this.parentId,
      dateOfBirth: dateOfBirth ?? this.dateOfBirth,
      phone: phone ?? this.phone,
      address: address ?? this.address,
      enrollmentDate: enrollmentDate ?? this.enrollmentDate,
    );
  }
}
