class LoanModel {
  final String id;
  final String userId;
  final String bookId;
  final String status; // 'active', 'returned', 'overdue'
  final DateTime loanDate;
  final DateTime dueDate;
  final DateTime? returnDate;
  final int? fineAmount;
  final String? notes;

  LoanModel({
    required this.id,
    required this.userId,
    required this.bookId,
    required this.status,
    required this.loanDate,
    required this.dueDate,
    this.returnDate,
    this.fineAmount,
    this.notes,
  });

  factory LoanModel.fromMap(Map<String, dynamic> map) {
    return LoanModel(
      id: map['id'] ?? '',
      userId: map['userId'] ?? '',
      bookId: map['bookId'] ?? '',
      status: map['status'] ?? 'active',
      loanDate: map['loanDate'] != null
          ? DateTime.parse(map['loanDate'])
          : DateTime.now(),
      dueDate: map['dueDate'] != null
          ? DateTime.parse(map['dueDate'])
          : DateTime.now().add(const Duration(days: 14)),
      returnDate: map['returnDate'] != null
          ? DateTime.parse(map['returnDate'])
          : null,
      fineAmount: map['fineAmount'],
      notes: map['notes'],
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'userId': userId,
      'bookId': bookId,
      'status': status,
      'loanDate': loanDate.toIso8601String(),
      'dueDate': dueDate.toIso8601String(),
      'returnDate': returnDate?.toIso8601String(),
      'fineAmount': fineAmount,
      'notes': notes,
    };
  }

  LoanModel copyWith({
    String? id,
    String? userId,
    String? bookId,
    String? status,
    DateTime? loanDate,
    DateTime? dueDate,
    DateTime? returnDate,
    int? fineAmount,
    String? notes,
  }) {
    return LoanModel(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      bookId: bookId ?? this.bookId,
      status: status ?? this.status,
      loanDate: loanDate ?? this.loanDate,
      dueDate: dueDate ?? this.dueDate,
      returnDate: returnDate ?? this.returnDate,
      fineAmount: fineAmount ?? this.fineAmount,
      notes: notes ?? this.notes,
    );
  }

  bool get isActive => status == 'active';
  bool get isReturned => status == 'returned';
  bool get isOverdue => status == 'overdue';

  bool get isDue => DateTime.now().isAfter(dueDate) && !isReturned;

  int get daysOverdue {
    if (!isDue) return 0;
    return DateTime.now().difference(dueDate).inDays;
  }
}
