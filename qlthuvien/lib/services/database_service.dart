import 'dart:io';
import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import 'package:path_provider/path_provider.dart';
import '../models/user_model.dart';
import '../models/book_model.dart';
import '../models/loan_model.dart';

class DatabaseService {
  static final DatabaseService _instance = DatabaseService._internal();
  factory DatabaseService() => _instance;
  DatabaseService._internal();

  static Database? _database;

  Future<Database> get database async {
    _database ??= await _initDatabase();
    return _database!;
  }

  Future<Database> _initDatabase() async {
    final documentsDirectory = await getApplicationDocumentsDirectory();
    final path = join(documentsDirectory.path, 'qlthuvien.db');

    return openDatabase(path, version: 1, onCreate: _onCreate);
  }

  Future<void> _onCreate(Database db, int version) async {
    // Users table
    await db.execute('''
      CREATE TABLE users (
        id TEXT PRIMARY KEY,
        email TEXT UNIQUE NOT NULL,
        password TEXT NOT NULL,
        name TEXT NOT NULL,
        role TEXT NOT NULL DEFAULT 'user',
        phone TEXT,
        avatarUrl TEXT,
        createdAt TEXT NOT NULL,
        isActive INTEGER NOT NULL DEFAULT 1
      )
    ''');

    // Books table
    await db.execute('''
      CREATE TABLE books (
        id TEXT PRIMARY KEY,
        title TEXT NOT NULL,
        author TEXT NOT NULL,
        isbn TEXT NOT NULL,
        category TEXT NOT NULL,
        description TEXT,
        status TEXT NOT NULL DEFAULT 'available',
        imageUrl TEXT,
        publishedYear INTEGER NOT NULL,
        totalCopies INTEGER NOT NULL DEFAULT 1,
        availableCopies INTEGER NOT NULL DEFAULT 1,
        isApproved INTEGER NOT NULL DEFAULT 0,
        createdAt TEXT NOT NULL,
        updatedAt TEXT NOT NULL
      )
    ''');

    // Loans table
    await db.execute('''
      CREATE TABLE loans (
        id TEXT PRIMARY KEY,
        userId TEXT NOT NULL,
        bookId TEXT NOT NULL,
        status TEXT NOT NULL DEFAULT 'active',
        loanDate TEXT NOT NULL,
        dueDate TEXT NOT NULL,
        returnDate TEXT,
        fineAmount INTEGER,
        notes TEXT,
        FOREIGN KEY (userId) REFERENCES users(id),
        FOREIGN KEY (bookId) REFERENCES books(id)
      )
    ''');

    // Create default librarian account
    await db.insert('users', {
      'id': 'librarian_001',
      'email': 'admin@library.com',
      'password': 'admin123',
      'name': 'Thủ thư Admin',
      'role': 'librarian',
      'createdAt': DateTime.now().toIso8601String(),
      'isActive': 1,
    });

    // Create sample books with placeholder images (đã được duyệt sẵn)
    final sampleBooks = [
      {
        'id': 'book_001',
        'title': 'Đắc Nhân Tâm',
        'author': 'Dale Carnegie',
        'isbn': '978-604-0-00001-1',
        'category': 'Kỹ năng sống',
        'description': 'Cuốn sách kinh điển về nghệ thuật giao tiếp và ứng xử',
        'status': 'available',
        'imageUrl': 'https://picsum.photos/seed/book1/200/300',
        'publishedYear': 1936,
        'totalCopies': 5,
        'availableCopies': 5,
        'isApproved': 1,
        'createdAt': DateTime.now().toIso8601String(),
        'updatedAt': DateTime.now().toIso8601String(),
      },
      {
        'id': 'book_002',
        'title': 'Nhà Giả Kim',
        'author': 'Paulo Coelho',
        'isbn': '978-604-0-00002-2',
        'category': 'Văn học',
        'description':
            'Câu chuyện về chàng chăn cừu Santiago và hành trình tìm kiếm kho báu',
        'status': 'available',
        'imageUrl': 'https://picsum.photos/seed/book2/200/300',
        'publishedYear': 1988,
        'totalCopies': 3,
        'availableCopies': 3,
        'isApproved': 1,
        'createdAt': DateTime.now().toIso8601String(),
        'updatedAt': DateTime.now().toIso8601String(),
      },
      {
        'id': 'book_003',
        'title': 'Clean Code',
        'author': 'Robert C. Martin',
        'isbn': '978-604-0-00003-3',
        'category': 'Công nghệ',
        'description': 'Hướng dẫn viết code sạch và dễ bảo trì',
        'status': 'available',
        'imageUrl': 'https://picsum.photos/seed/book3/200/300',
        'publishedYear': 2008,
        'totalCopies': 2,
        'availableCopies': 2,
        'isApproved': 1,
        'createdAt': DateTime.now().toIso8601String(),
        'updatedAt': DateTime.now().toIso8601String(),
      },
      {
        'id': 'book_004',
        'title': 'Sapiens: Lược Sử Loài Người',
        'author': 'Yuval Noah Harari',
        'isbn': '978-604-0-00004-4',
        'category': 'Lịch sử',
        'description': 'Khám phá lịch sử phát triển của loài người',
        'status': 'available',
        'imageUrl': 'https://picsum.photos/seed/book4/200/300',
        'publishedYear': 2011,
        'totalCopies': 4,
        'availableCopies': 4,
        'isApproved': 1,
        'createdAt': DateTime.now().toIso8601String(),
        'updatedAt': DateTime.now().toIso8601String(),
      },
      {
        'id': 'book_005',
        'title': 'Tư Duy Nhanh Và Chậm',
        'author': 'Daniel Kahneman',
        'isbn': '978-604-0-00005-5',
        'category': 'Tâm lý học',
        'description': 'Khám phá hai hệ thống tư duy của con người',
        'status': 'available',
        'imageUrl': 'https://picsum.photos/seed/book5/200/300',
        'publishedYear': 2011,
        'totalCopies': 3,
        'availableCopies': 3,
        'isApproved': 1,
        'createdAt': DateTime.now().toIso8601String(),
        'updatedAt': DateTime.now().toIso8601String(),
      },
    ];

    for (var book in sampleBooks) {
      await db.insert('books', book);
    }
  }

  // ============= USER METHODS =============
  Future<void> insertUser(UserModel user) async {
    final db = await database;
    await db.insert(
      'users',
      user.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<UserModel?> getUserById(String id) async {
    final db = await database;
    final result = await db.query('users', where: 'id = ?', whereArgs: [id]);
    if (result.isEmpty) return null;
    return UserModel.fromMap(result.first);
  }

  Future<UserModel?> getUserByEmail(String email) async {
    final db = await database;
    final result = await db.query(
      'users',
      where: 'email = ?',
      whereArgs: [email],
    );
    if (result.isEmpty) return null;
    return UserModel.fromMap(result.first);
  }

  Future<UserModel?> authenticateUser(String email, String password) async {
    final db = await database;
    final result = await db.query(
      'users',
      where: 'email = ? AND password = ? AND isActive = 1',
      whereArgs: [email, password],
    );
    if (result.isEmpty) return null;
    return UserModel.fromMap(result.first);
  }

  Future<List<UserModel>> getAllUsers() async {
    final db = await database;
    final result = await db.query('users');
    return result.map((map) => UserModel.fromMap(map)).toList();
  }

  Future<void> updateUser(UserModel user) async {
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

  // ============= BOOK METHODS =============
  Future<void> insertBook(BookModel book) async {
    final db = await database;
    await db.insert(
      'books',
      book.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<BookModel?> getBookById(String id) async {
    final db = await database;
    final result = await db.query('books', where: 'id = ?', whereArgs: [id]);
    if (result.isEmpty) return null;
    return BookModel.fromMap(result.first);
  }

  Future<List<BookModel>> getAllBooks() async {
    final db = await database;
    final result = await db.query('books', orderBy: 'title ASC');
    return result.map((map) => BookModel.fromMap(map)).toList();
  }

  Future<List<BookModel>> searchBooks(String query) async {
    final db = await database;
    final result = await db.query(
      'books',
      where:
          '(title LIKE ? OR author LIKE ? OR isbn LIKE ?) AND isApproved = 1',
      whereArgs: ['%$query%', '%$query%', '%$query%'],
    );
    return result.map((map) => BookModel.fromMap(map)).toList();
  }

  Future<List<BookModel>> getBooksByCategory(String category) async {
    final db = await database;
    final result = await db.query(
      'books',
      where: 'category = ? AND isApproved = 1',
      whereArgs: [category],
    );
    return result.map((map) => BookModel.fromMap(map)).toList();
  }

  Future<List<String>> getAllCategories() async {
    final db = await database;
    final result = await db.rawQuery(
      'SELECT DISTINCT category FROM books WHERE isApproved = 1',
    );
    return result.map((map) => map['category'] as String).toList();
  }

  Future<void> updateBook(BookModel book) async {
    final db = await database;
    await db.update(
      'books',
      book.toMap(),
      where: 'id = ?',
      whereArgs: [book.id],
    );
  }

  Future<void> deleteBook(String id) async {
    final db = await database;
    await db.delete('books', where: 'id = ?', whereArgs: [id]);
  }

  // ============= BOOK APPROVAL METHODS =============
  // Lấy sách chưa duyệt (cho thủ thư)
  Future<List<BookModel>> getPendingBooks() async {
    final db = await database;
    final result = await db.query(
      'books',
      where: 'isApproved = 0',
      orderBy: 'createdAt DESC',
    );
    return result.map((map) => BookModel.fromMap(map)).toList();
  }

  // Lấy sách đã duyệt (cho người dùng)
  Future<List<BookModel>> getApprovedBooks() async {
    final db = await database;
    final result = await db.query(
      'books',
      where: 'isApproved = 1',
      orderBy: 'title ASC',
    );
    return result.map((map) => BookModel.fromMap(map)).toList();
  }

  // Lấy tất cả sách (cho thủ thư xem)
  Future<List<BookModel>> getAllBooksForLibrarian() async {
    final db = await database;
    final result = await db.query('books', orderBy: 'createdAt DESC');
    return result.map((map) => BookModel.fromMap(map)).toList();
  }

  // Duyệt sách
  Future<void> approveBook(String bookId) async {
    final db = await database;
    await db.update(
      'books',
      {'isApproved': 1, 'updatedAt': DateTime.now().toIso8601String()},
      where: 'id = ?',
      whereArgs: [bookId],
    );
  }

  // Từ chối sách (xóa)
  Future<void> rejectBook(String bookId) async {
    final db = await database;
    await db.delete('books', where: 'id = ?', whereArgs: [bookId]);
  }

  // ============= LOAN METHODS =============
  Future<void> insertLoan(LoanModel loan) async {
    final db = await database;
    await db.insert(
      'loans',
      loan.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<LoanModel?> getLoanById(String id) async {
    final db = await database;
    final result = await db.query('loans', where: 'id = ?', whereArgs: [id]);
    if (result.isEmpty) return null;
    return LoanModel.fromMap(result.first);
  }

  Future<List<LoanModel>> getAllLoans() async {
    final db = await database;
    final result = await db.query('loans', orderBy: 'loanDate DESC');
    return result.map((map) => LoanModel.fromMap(map)).toList();
  }

  Future<List<LoanModel>> getLoansByUser(String userId) async {
    final db = await database;
    final result = await db.query(
      'loans',
      where: 'userId = ?',
      whereArgs: [userId],
      orderBy: 'loanDate DESC',
    );
    return result.map((map) => LoanModel.fromMap(map)).toList();
  }

  Future<List<LoanModel>> getActiveLoans() async {
    final db = await database;
    final result = await db.query(
      'loans',
      where: 'status = ?',
      whereArgs: ['active'],
      orderBy: 'dueDate ASC',
    );
    return result.map((map) => LoanModel.fromMap(map)).toList();
  }

  Future<List<LoanModel>> getActiveLoansByUser(String userId) async {
    final db = await database;
    final result = await db.query(
      'loans',
      where: 'userId = ? AND status = ?',
      whereArgs: [userId, 'active'],
      orderBy: 'dueDate ASC',
    );
    return result.map((map) => LoanModel.fromMap(map)).toList();
  }

  Future<List<LoanModel>> getOverdueLoans() async {
    final db = await database;
    final now = DateTime.now().toIso8601String();
    final result = await db.query(
      'loans',
      where: 'status = ? AND dueDate < ?',
      whereArgs: ['active', now],
      orderBy: 'dueDate ASC',
    );
    return result.map((map) => LoanModel.fromMap(map)).toList();
  }

  Future<void> updateLoan(LoanModel loan) async {
    final db = await database;
    await db.update(
      'loans',
      loan.toMap(),
      where: 'id = ?',
      whereArgs: [loan.id],
    );
  }

  Future<void> returnBook(String loanId) async {
    final db = await database;
    await db.update(
      'loans',
      {'status': 'returned', 'returnDate': DateTime.now().toIso8601String()},
      where: 'id = ?',
      whereArgs: [loanId],
    );
  }

  Future<void> deleteLoan(String id) async {
    final db = await database;
    await db.delete('loans', where: 'id = ?', whereArgs: [id]);
  }

  // ============= USER STATUS =============
  Future<void> toggleUserStatus(String userId, bool isActive) async {
    final db = await database;
    await db.update(
      'users',
      {'isActive': isActive ? 1 : 0},
      where: 'id = ?',
      whereArgs: [userId],
    );
  }

  // ============= STATISTICS =============
  Future<Map<String, int>> getLibraryStats() async {
    final db = await database;

    final totalBooks = Sqflite.firstIntValue(
      await db.rawQuery('SELECT COUNT(*) FROM books'),
    );
    final totalUsers = Sqflite.firstIntValue(
      await db.rawQuery("SELECT COUNT(*) FROM users WHERE role = 'user'"),
    );
    final activeLoans = Sqflite.firstIntValue(
      await db.rawQuery("SELECT COUNT(*) FROM loans WHERE status = 'active'"),
    );
    final overdueLoans = Sqflite.firstIntValue(
      await db.rawQuery(
        "SELECT COUNT(*) FROM loans WHERE status = 'active' AND dueDate < '${DateTime.now().toIso8601String()}'",
      ),
    );

    return {
      'totalBooks': totalBooks ?? 0,
      'totalUsers': totalUsers ?? 0,
      'activeLoans': activeLoans ?? 0,
      'overdueLoans': overdueLoans ?? 0,
    };
  }

  Future<Map<String, dynamic>> getDetailedStats() async {
    final db = await database;

    // Total books
    final totalBooks =
        Sqflite.firstIntValue(
          await db.rawQuery('SELECT COUNT(*) FROM books'),
        ) ??
        0;

    // Total available copies
    final totalAvailableCopies =
        Sqflite.firstIntValue(
          await db.rawQuery('SELECT SUM(availableCopies) FROM books'),
        ) ??
        0;

    // Active loans
    final activeLoans =
        Sqflite.firstIntValue(
          await db.rawQuery(
            "SELECT COUNT(*) FROM loans WHERE status = 'active'",
          ),
        ) ??
        0;

    // Overdue loans
    final overdueLoans =
        Sqflite.firstIntValue(
          await db.rawQuery(
            "SELECT COUNT(*) FROM loans WHERE status = 'active' AND dueDate < '${DateTime.now().toIso8601String()}'",
          ),
        ) ??
        0;

    // Total users
    final totalUsers =
        Sqflite.firstIntValue(
          await db.rawQuery("SELECT COUNT(*) FROM users WHERE role = 'user'"),
        ) ??
        0;

    // Librarians
    final librarians =
        Sqflite.firstIntValue(
          await db.rawQuery(
            "SELECT COUNT(*) FROM users WHERE role = 'librarian'",
          ),
        ) ??
        0;

    // Books by category
    final categoryResult = await db.rawQuery(
      'SELECT category, COUNT(*) as count FROM books GROUP BY category',
    );
    final Map<String, int> booksByCategory = {};
    for (var row in categoryResult) {
      booksByCategory[row['category'] as String] = row['count'] as int;
    }

    // Loans status
    final loansStatusResult = await db.rawQuery(
      'SELECT status, COUNT(*) as count FROM loans GROUP BY status',
    );
    final Map<String, int> loansStatus = {};
    for (var row in loansStatusResult) {
      loansStatus[row['status'] as String] = row['count'] as int;
    }

    // Users by role
    final usersRoleResult = await db.rawQuery(
      'SELECT role, COUNT(*) as count FROM users GROUP BY role',
    );
    final Map<String, int> usersByRole = {};
    for (var row in usersRoleResult) {
      usersByRole[row['role'] as String] = row['count'] as int;
    }

    // Monthly loans (last 6 months)
    final List<Map<String, dynamic>> monthlyLoans = [];
    for (int i = 5; i >= 0; i--) {
      final date = DateTime.now().subtract(Duration(days: i * 30));
      final startOfMonth = DateTime(date.year, date.month, 1);
      final endOfMonth = DateTime(date.year, date.month + 1, 0, 23, 59, 59);

      final count =
          Sqflite.firstIntValue(
            await db.rawQuery(
              "SELECT COUNT(*) FROM loans WHERE loanDate >= ? AND loanDate <= ?",
              [startOfMonth.toIso8601String(), endOfMonth.toIso8601String()],
            ),
          ) ??
          0;

      monthlyLoans.add({'month': '${date.month}/${date.year}', 'count': count});
    }

    return {
      'totalBooks': totalBooks,
      'totalAvailableCopies': totalAvailableCopies,
      'activeLoans': activeLoans,
      'overdueLoans': overdueLoans,
      'totalUsers': totalUsers,
      'librarians': librarians,
      'booksByCategory': booksByCategory,
      'loansStatus': loansStatus,
      'usersByRole': usersByRole,
      'monthlyLoans': monthlyLoans,
    };
  }

  // ============= DATABASE MANAGEMENT =============
  Future<void> clearDatabase() async {
    final db = await database;
    await db.delete('loans');
    await db.delete('books');
    await db.delete('users');
  }

  Future<void> closeDatabase() async {
    final db = await database;
    await db.close();
    _database = null;
  }

  // Reset database - xóa và tạo lại với dữ liệu mẫu
  Future<void> resetDatabase() async {
    final documentsDirectory = await getApplicationDocumentsDirectory();
    final path = join(documentsDirectory.path, 'qlthuvien.db');

    // Close existing connection
    if (_database != null) {
      await _database!.close();
      _database = null;
    }

    // Delete database file
    final file = File(path);
    if (await file.exists()) {
      await file.delete();
    }

    // Reinitialize database (will recreate with sample data)
    await database;
  }
}
