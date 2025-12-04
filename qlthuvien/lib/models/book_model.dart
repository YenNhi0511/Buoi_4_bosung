class BookModel {
  final String id;
  final String title;
  final String author;
  final String isbn;
  final String category;
  final String description;
  final String status;
  final String? imageUrl;
  final int publishedYear;
  final int totalCopies;
  final int availableCopies;
  final bool isApproved; // Thủ thư duyệt cho phép mượn
  final DateTime createdAt;
  final DateTime updatedAt;

  BookModel({
    required this.id,
    required this.title,
    required this.author,
    required this.isbn,
    required this.category,
    required this.description,
    required this.status,
    this.imageUrl,
    required this.publishedYear,
    required this.totalCopies,
    this.availableCopies = 0,
    this.isApproved = false,
    required this.createdAt,
    required this.updatedAt,
  });

  factory BookModel.fromMap(Map<String, dynamic> map) {
    return BookModel(
      id: map['id'] ?? '',
      title: map['title'] ?? '',
      author: map['author'] ?? '',
      isbn: map['isbn'] ?? '',
      category: map['category'] ?? '',
      description: map['description'] ?? '',
      status: map['status'] ?? 'available',
      imageUrl: map['imageUrl'],
      publishedYear: map['publishedYear'] ?? 2023,
      totalCopies: map['totalCopies'] ?? 1,
      availableCopies: map['availableCopies'] ?? 0,
      isApproved: map['isApproved'] == 1 || map['isApproved'] == true,
      createdAt: map['createdAt'] != null
          ? DateTime.parse(map['createdAt'])
          : DateTime.now(),
      updatedAt: map['updatedAt'] != null
          ? DateTime.parse(map['updatedAt'])
          : DateTime.now(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'title': title,
      'author': author,
      'isbn': isbn,
      'category': category,
      'description': description,
      'status': status,
      'imageUrl': imageUrl,
      'publishedYear': publishedYear,
      'totalCopies': totalCopies,
      'availableCopies': availableCopies,
      'isApproved': isApproved ? 1 : 0,
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt.toIso8601String(),
    };
  }

  BookModel copyWith({
    String? id,
    String? title,
    String? author,
    String? isbn,
    String? category,
    String? description,
    String? status,
    String? imageUrl,
    int? publishedYear,
    int? totalCopies,
    int? availableCopies,
    bool? isApproved,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return BookModel(
      id: id ?? this.id,
      title: title ?? this.title,
      author: author ?? this.author,
      isbn: isbn ?? this.isbn,
      category: category ?? this.category,
      description: description ?? this.description,
      status: status ?? this.status,
      imageUrl: imageUrl ?? this.imageUrl,
      publishedYear: publishedYear ?? this.publishedYear,
      totalCopies: totalCopies ?? this.totalCopies,
      availableCopies: availableCopies ?? this.availableCopies,
      isApproved: isApproved ?? this.isApproved,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  bool get isAvailable =>
      status == 'available' && availableCopies > 0 && isApproved;
}
