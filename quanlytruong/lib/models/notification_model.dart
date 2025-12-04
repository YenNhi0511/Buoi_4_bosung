class AppNotification {
  final String id;
  final String userId; // Reference to recipient user
  final String title;
  final String message;
  final String? imageUrl;
  final String type; // announcement, grade_update, attendance, event
  final String? relatedId; // ID of related entity (grade, schedule, etc.)
  final bool isRead;
  final DateTime createdAt;

  AppNotification({
    required this.id,
    required this.userId,
    required this.title,
    required this.message,
    this.imageUrl,
    required this.type,
    this.relatedId,
    this.isRead = false,
    DateTime? createdAt,
  }) : createdAt = createdAt ?? DateTime.now();

  factory AppNotification.fromMap(Map<String, dynamic> map) => AppNotification(
    id: map['id'] ?? '',
    userId: map['userId'] ?? '',
    title: map['title'] ?? '',
    message: map['message'] ?? '',
    imageUrl: map['imageUrl'],
    type: map['type'] ?? 'announcement',
    relatedId: map['relatedId'],
    isRead: map['isRead'] ?? false,
    createdAt: map['createdAt'] != null
        ? DateTime.parse(map['createdAt'])
        : DateTime.now(),
  );

  Map<String, dynamic> toMap() => {
    'id': id,
    'userId': userId,
    'title': title,
    'message': message,
    'imageUrl': imageUrl,
    'type': type,
    'relatedId': relatedId,
    'isRead': isRead,
    'createdAt': createdAt.toIso8601String(),
  };

  AppNotification copyWith({
    String? id,
    String? userId,
    String? title,
    String? message,
    String? imageUrl,
    String? type,
    String? relatedId,
    bool? isRead,
    DateTime? createdAt,
  }) {
    return AppNotification(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      title: title ?? this.title,
      message: message ?? this.message,
      imageUrl: imageUrl ?? this.imageUrl,
      type: type ?? this.type,
      relatedId: relatedId ?? this.relatedId,
      isRead: isRead ?? this.isRead,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}
