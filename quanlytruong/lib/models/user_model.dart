class AppUser {
  final String id;
  final String name;
  final String email;
  final String password; // Local: stored securely (should hash in production)
  final String role; // student, parent, teacher, admin
  final String? avatarUrl;
  final DateTime createdAt;

  AppUser({
    required this.id,
    required this.name,
    required this.email,
    required this.password,
    required this.role,
    this.avatarUrl,
    DateTime? createdAt,
  }) : createdAt = createdAt ?? DateTime.now();

  factory AppUser.fromMap(Map<String, dynamic> map) => AppUser(
    id: map['id'] ?? '',
    name: map['name'] ?? '',
    email: map['email'] ?? '',
    password: map['password'] ?? '',
    role: map['role'] ?? 'student',
    avatarUrl: map['avatarUrl'],
    createdAt: map['createdAt'] != null
        ? DateTime.parse(map['createdAt'])
        : DateTime.now(),
  );

  Map<String, dynamic> toMap() => {
    'id': id,
    'name': name,
    'email': email,
    'password': password,
    'role': role,
    'avatarUrl': avatarUrl,
    'createdAt': createdAt.toIso8601String(),
  };

  AppUser copyWith({
    String? id,
    String? name,
    String? email,
    String? password,
    String? role,
    String? avatarUrl,
    DateTime? createdAt,
  }) {
    return AppUser(
      id: id ?? this.id,
      name: name ?? this.name,
      email: email ?? this.email,
      password: password ?? this.password,
      role: role ?? this.role,
      avatarUrl: avatarUrl ?? this.avatarUrl,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}
