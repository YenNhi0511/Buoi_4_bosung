import 'package:flutter/material.dart';
import '../models/book_model.dart';
import '../services/database_service.dart';
import '../services/open_library_service.dart';

class BookProvider with ChangeNotifier {
  final DatabaseService _db = DatabaseService();
  final OpenLibraryService _apiService = OpenLibraryService();

  List<BookModel> _books = [];
  List<BookModel> _filteredBooks = [];
  List<BookModel> _pendingBooks = []; // Sách chờ duyệt
  List<BookModel> _apiBooks = []; // Sách từ API
  bool _isLoading = false;
  bool _isLoadingApi = false;
  String _searchQuery = '';
  String _selectedCategory = 'Tất cả';

  List<BookModel> get books => _filteredBooks;
  List<BookModel> get allBooks => _books;
  List<BookModel> get pendingBooks => _pendingBooks;
  List<BookModel> get apiBooks => _apiBooks;
  bool get isLoading => _isLoading;
  bool get isLoadingApi => _isLoadingApi;
  List<String> get categories => _getCategories();
  String get selectedCategory => _selectedCategory;

  BookProvider() {
    loadBooks();
  }

  // Load sách đã duyệt (cho người dùng)
  Future<void> loadBooks() async {
    _isLoading = true;
    notifyListeners();

    try {
      _books = await _db.getApprovedBooks();
      _filterBooks();
    } catch (e) {
      print('Load books error: $e');
    }

    _isLoading = false;
    notifyListeners();
  }

  // Load sách chờ duyệt (cho thủ thư)
  Future<void> loadPendingBooks() async {
    _isLoading = true;
    notifyListeners();

    try {
      _pendingBooks = await _db.getPendingBooks();
    } catch (e) {
      print('Load pending books error: $e');
    }

    _isLoading = false;
    notifyListeners();
  }

  // Load tất cả sách (cho thủ thư)
  Future<void> loadAllBooksForLibrarian() async {
    _isLoading = true;
    notifyListeners();

    try {
      _books = await _db.getAllBooksForLibrarian();
      _filterBooks();
    } catch (e) {
      print('Load all books error: $e');
    }

    _isLoading = false;
    notifyListeners();
  }

  void _filterBooks() {
    _filteredBooks = _books.where((book) {
      bool matchesSearch =
          book.title.toLowerCase().contains(_searchQuery.toLowerCase()) ||
          book.author.toLowerCase().contains(_searchQuery.toLowerCase());
      bool matchesCategory =
          _selectedCategory == 'Tất cả' || book.category == _selectedCategory;
      return matchesSearch && matchesCategory;
    }).toList();
  }

  void searchBooks(String query) {
    _searchQuery = query;
    _filterBooks();
    notifyListeners();
  }

  void filterByCategory(String category) {
    _selectedCategory = category;
    _filterBooks();
    notifyListeners();
  }

  Future<void> addBook(BookModel book) async {
    try {
      await _db.insertBook(book);
      _books.add(book);
      _filterBooks();
      notifyListeners();
    } catch (e) {
      print('Add book error: $e');
      rethrow;
    }
  }

  Future<void> updateBook(BookModel book) async {
    try {
      await _db.updateBook(book);
      final index = _books.indexWhere((b) => b.id == book.id);
      if (index != -1) {
        _books[index] = book;
        _filterBooks();
        notifyListeners();
      }
    } catch (e) {
      print('Update book error: $e');
      rethrow;
    }
  }

  Future<void> deleteBook(String bookId) async {
    try {
      await _db.deleteBook(bookId);
      _books.removeWhere((b) => b.id == bookId);
      _filterBooks();
      notifyListeners();
    } catch (e) {
      print('Delete book error: $e');
      rethrow;
    }
  }

  // Duyệt sách
  Future<void> approveBook(String bookId) async {
    try {
      await _db.approveBook(bookId);
      _pendingBooks.removeWhere((b) => b.id == bookId);
      await loadBooks(); // Reload sách đã duyệt
      notifyListeners();
    } catch (e) {
      print('Approve book error: $e');
      rethrow;
    }
  }

  // Từ chối sách
  Future<void> rejectBook(String bookId) async {
    try {
      await _db.rejectBook(bookId);
      _pendingBooks.removeWhere((b) => b.id == bookId);
      _apiBooks.removeWhere((b) => b.id == bookId);
      notifyListeners();
    } catch (e) {
      print('Reject book error: $e');
      rethrow;
    }
  }

  // ============= API METHODS =============
  // Tìm kiếm sách từ Open Library API
  Future<void> searchBooksFromApi(String query) async {
    _isLoadingApi = true;
    notifyListeners();

    try {
      _apiBooks = await _apiService.searchBooks(query);
    } catch (e) {
      print('Search API error: $e');
    }

    _isLoadingApi = false;
    notifyListeners();
  }

  // Lấy sách trending từ API
  Future<void> loadTrendingBooksFromApi() async {
    _isLoadingApi = true;
    notifyListeners();

    try {
      _apiBooks = await _apiService.getTrendingBooks();
    } catch (e) {
      print('Load trending error: $e');
    }

    _isLoadingApi = false;
    notifyListeners();
  }

  // Lấy sách theo chủ đề từ API
  Future<void> loadBooksBySubjectFromApi(String subject) async {
    _isLoadingApi = true;
    notifyListeners();

    try {
      _apiBooks = await _apiService.getBooksBySubject(subject);
    } catch (e) {
      print('Load by subject error: $e');
    }

    _isLoadingApi = false;
    notifyListeners();
  }

  // Thêm sách từ API vào database (chờ duyệt)
  Future<void> importBookFromApi(BookModel book) async {
    try {
      await _db.insertBook(book);
      _pendingBooks.add(book);
      notifyListeners();
    } catch (e) {
      print('Import book error: $e');
      rethrow;
    }
  }

  BookModel? getBookById(String bookId) {
    try {
      return _books.firstWhere((book) => book.id == bookId);
    } catch (e) {
      return null;
    }
  }

  List<String> _getCategories() {
    Set<String> categoriesSet = {'Tất cả'};
    for (var book in _books) {
      categoriesSet.add(book.category);
    }
    return categoriesSet.toList();
  }

  Future<List<BookModel>> searchBooksOnline(String query) async {
    return await _db.searchBooks(query);
  }
}
