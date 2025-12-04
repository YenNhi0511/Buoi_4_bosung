class AppConstants {
  // User Roles
  static const String roleUser = 'user';
  static const String roleLibrarian = 'librarian';

  // Book Status
  static const String bookStatusAvailable = 'available';
  static const String bookStatusBorrowed = 'borrowed';
  static const String bookStatusReserved = 'reserved';

  // Loan Status
  static const String loanStatusActive = 'active';
  static const String loanStatusReturned = 'returned';
  static const String loanStatusOverdue = 'overdue';

  // Collections
  static const String collectionUsers = 'users';
  static const String collectionBooks = 'books';
  static const String collectionLoans = 'loans';
  static const String collectionCategories = 'categories';

  // Default loan duration (days)
  static const int defaultLoanDuration = 14;

  // Max books per user
  static const int maxBooksPerUser = 5;

  // Fine per day (VND)
  static const int finePerDay = 2000;
}



