import 'package:flutter/material.dart';
import '../models/loan_model.dart';
import '../models/book_model.dart';
import '../services/database_service.dart';

class LoanProvider with ChangeNotifier {
  final DatabaseService _db = DatabaseService();

  List<LoanModel> _loans = [];
  List<LoanModel> _activeLoans = [];
  bool _isLoading = false;

  List<LoanModel> get loans => _loans;
  List<LoanModel> get activeLoans => _activeLoans;
  bool get isLoading => _isLoading;

  LoanProvider() {
    loadLoans();
  }

  Future<void> loadLoans() async {
    _isLoading = true;
    notifyListeners();

    try {
      _loans = await _db.getAllLoans();
      _activeLoans = _loans.where((loan) => loan.isActive).toList();
    } catch (e) {
      print('Load loans error: $e');
    }

    _isLoading = false;
    notifyListeners();
  }

  Future<void> borrowBook(String userId, BookModel book) async {
    try {
      DateTime now = DateTime.now();
      DateTime dueDate = now.add(const Duration(days: 14)); // 14 days loan

      LoanModel loan = LoanModel(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        userId: userId,
        bookId: book.id,
        status: 'active',
        loanDate: now,
        dueDate: dueDate,
      );

      await _db.insertLoan(loan);

      // Update book availability
      BookModel updatedBook = book.copyWith(
        availableCopies: book.availableCopies - 1,
        status: book.availableCopies - 1 <= 0 ? 'borrowed' : 'available',
        updatedAt: DateTime.now(),
      );

      await _db.updateBook(updatedBook);

      _loans.add(loan);
      _activeLoans.add(loan);
      notifyListeners();
    } catch (e) {
      print('Borrow book error: $e');
      rethrow;
    }
  }

  Future<void> returnBook(String loanId, String bookId) async {
    try {
      await _db.returnBook(loanId);

      // Update book availability
      BookModel? book = await _db.getBookById(bookId);
      if (book != null) {
        BookModel updatedBook = book.copyWith(
          availableCopies: book.availableCopies + 1,
          status: 'available',
          updatedAt: DateTime.now(),
        );
        await _db.updateBook(updatedBook);
      }

      // Update local state
      final index = _loans.indexWhere((l) => l.id == loanId);
      if (index != -1) {
        _loans[index] = _loans[index].copyWith(
          status: 'returned',
          returnDate: DateTime.now(),
        );
      }
      _activeLoans.removeWhere((l) => l.id == loanId);

      notifyListeners();
    } catch (e) {
      print('Return book error: $e');
      rethrow;
    }
  }

  List<LoanModel> getUserLoans(String userId) {
    return _loans.where((loan) => loan.userId == userId).toList();
  }

  List<LoanModel> getUserActiveLoans(String userId) {
    return _activeLoans.where((loan) => loan.userId == userId).toList();
  }

  List<LoanModel> getOverdueLoans() {
    return _loans.where((loan) => loan.isDue && loan.isActive).toList();
  }

  Future<Map<String, int>> getLibraryStats() async {
    return await _db.getLibraryStats();
  }
}
