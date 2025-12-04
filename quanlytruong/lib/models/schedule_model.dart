class Schedule {
  final String id;
  final String classRoom;
  final String subject;
  final String teacherId; // Reference to teacher user
  final String dayOfWeek; // Monday, Tuesday, ...
  final String startTime; // HH:mm format
  final String endTime;
  final String? room;
  final DateTime createdAt;

  Schedule({
    required this.id,
    required this.classRoom,
    required this.subject,
    required this.teacherId,
    required this.dayOfWeek,
    required this.startTime,
    required this.endTime,
    this.room,
    DateTime? createdAt,
  }) : createdAt = createdAt ?? DateTime.now();

  factory Schedule.fromMap(Map<String, dynamic> map) => Schedule(
    id: map['id'] ?? '',
    classRoom: map['classRoom'] ?? '',
    subject: map['subject'] ?? '',
    teacherId: map['teacherId'] ?? '',
    dayOfWeek: map['dayOfWeek'] ?? 'Monday',
    startTime: map['startTime'] ?? '08:00',
    endTime: map['endTime'] ?? '09:00',
    room: map['room'],
    createdAt: map['createdAt'] != null
        ? DateTime.parse(map['createdAt'])
        : DateTime.now(),
  );

  Map<String, dynamic> toMap() => {
    'id': id,
    'classRoom': classRoom,
    'subject': subject,
    'teacherId': teacherId,
    'dayOfWeek': dayOfWeek,
    'startTime': startTime,
    'endTime': endTime,
    'room': room,
    'createdAt': createdAt.toIso8601String(),
  };

  Schedule copyWith({
    String? id,
    String? classRoom,
    String? subject,
    String? teacherId,
    String? dayOfWeek,
    String? startTime,
    String? endTime,
    String? room,
    DateTime? createdAt,
  }) {
    return Schedule(
      id: id ?? this.id,
      classRoom: classRoom ?? this.classRoom,
      subject: subject ?? this.subject,
      teacherId: teacherId ?? this.teacherId,
      dayOfWeek: dayOfWeek ?? this.dayOfWeek,
      startTime: startTime ?? this.startTime,
      endTime: endTime ?? this.endTime,
      room: room ?? this.room,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}
