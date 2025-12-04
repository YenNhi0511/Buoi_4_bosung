import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/auth_provider.dart';
import '../../providers/book_provider.dart';
import '../../providers/loan_provider.dart';
import '../books/books_list_screen.dart';
import '../loans/loan_history_screen.dart';
import '../admin/admin_dashboard_screen.dart';
import '../profile/profile_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _currentIndex = 0;

  @override
  Widget build(BuildContext context) {
    final authProvider = Provider.of<AuthProvider>(context);
    final isLibrarian = authProvider.isLibrarian;

    final List<Widget> screens = [
      const BooksListScreen(),
      const LoanHistoryScreen(),
      if (isLibrarian) const AdminDashboardScreen(),
      const ProfileScreen(),
    ];

    final List<BottomNavigationBarItem> items = [
      const BottomNavigationBarItem(
        icon: Icon(Icons.library_books),
        label: 'Sách',
      ),
      const BottomNavigationBarItem(
        icon: Icon(Icons.history),
        label: 'Lịch sử',
      ),
      if (isLibrarian)
        const BottomNavigationBarItem(
          icon: Icon(Icons.admin_panel_settings),
          label: 'Quản lý',
        ),
      const BottomNavigationBarItem(
        icon: Icon(Icons.person),
        label: 'Cá nhân',
      ),
    ];

    return Scaffold(
      body: IndexedStack(
        index: _currentIndex,
        children: screens,
      ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _currentIndex,
        onTap: (index) => setState(() => _currentIndex = index),
        items: items,
        type: BottomNavigationBarType.fixed,
        selectedItemColor: const Color(0xFF2563EB),
        unselectedItemColor: Colors.grey,
      ),
    );
  }
}



