import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/auth_provider.dart';
import '../../providers/book_provider.dart';
import '../../providers/loan_provider.dart';
import '../../services/database_service.dart';
import '../../widgets/custom_button.dart';
import 'edit_profile_screen.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  @override
  Widget build(BuildContext context) {
    final authProvider = Provider.of<AuthProvider>(context);
    final userModel = authProvider.userModel;

    if (userModel == null) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Hồ sơ cá nhân'),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () => _showLogoutDialog(),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            // Avatar
            CircleAvatar(
              radius: 50,
              backgroundColor: const Color(0xFF2563EB),
              child: Text(
                userModel.name.isNotEmpty
                    ? userModel.name[0].toUpperCase()
                    : 'U',
                style: const TextStyle(
                  fontSize: 32,
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),

            const SizedBox(height: 16),

            // Name
            Text(
              userModel.name,
              style: Theme.of(
                context,
              ).textTheme.headlineMedium?.copyWith(fontWeight: FontWeight.bold),
            ),

            const SizedBox(height: 8),

            // Role
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: userModel.isLibrarian
                    ? Colors.orange.withOpacity(0.1)
                    : Colors.blue.withOpacity(0.1),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(
                  color: userModel.isLibrarian ? Colors.orange : Colors.blue,
                ),
              ),
              child: Text(
                userModel.isLibrarian ? 'Thủ thư' : 'Người dùng',
                style: TextStyle(
                  color: userModel.isLibrarian ? Colors.orange : Colors.blue,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),

            const SizedBox(height: 32),

            // Profile info
            _buildInfoCard('Email', userModel.email, Icons.email),
            const SizedBox(height: 12),
            if (userModel.phone != null && userModel.phone!.isNotEmpty)
              _buildInfoCard('Số điện thoại', userModel.phone!, Icons.phone),
            const SizedBox(height: 12),
            _buildInfoCard(
              'Ngày tham gia',
              '${userModel.createdAt.day}/${userModel.createdAt.month}/${userModel.createdAt.year}',
              Icons.calendar_today,
            ),

            const SizedBox(height: 32),

            // Actions
            CustomButton(
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const EditProfileScreen()),
                );
              },
              text: 'Chỉnh sửa hồ sơ',
              backgroundColor: Colors.grey,
            ),

            const SizedBox(height: 16),

            if (userModel.isLibrarian) ...[
              CustomButton(
                onPressed: () => _showResetDatabaseDialog(),
                text: 'Reset dữ liệu mẫu',
                backgroundColor: Colors.orange,
              ),
              const SizedBox(height: 16),
            ],

            CustomButton(
              onPressed: () => _showLogoutDialog(),
              text: 'Đăng xuất',
              backgroundColor: Colors.red,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoCard(String label, String value, IconData icon) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        children: [
          Icon(icon, color: const Color(0xFF2563EB)),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: TextStyle(color: Colors.grey[600], fontSize: 12),
                ),
                const SizedBox(height: 4),
                Text(
                  value,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  void _showLogoutDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Đăng xuất'),
        content: const Text('Bạn có chắc chắn muốn đăng xuất?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Hủy'),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              Provider.of<AuthProvider>(context, listen: false).signOut();
            },
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            child: const Text('Đăng xuất'),
          ),
        ],
      ),
    );
  }

  void _showResetDatabaseDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Reset dữ liệu'),
        content: const Text(
          'Thao tác này sẽ xóa toàn bộ dữ liệu và tạo lại dữ liệu mẫu với hình ảnh. Bạn có chắc chắn?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Hủy'),
          ),
          TextButton(
            onPressed: () async {
              Navigator.pop(context);
              try {
                final dbService = DatabaseService();
                await dbService.resetDatabase();

                // Reload providers
                if (mounted) {
                  Provider.of<BookProvider>(context, listen: false).loadBooks();
                  Provider.of<LoanProvider>(context, listen: false).loadLoans();

                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text(
                        'Reset dữ liệu thành công! Vui lòng đăng nhập lại.',
                      ),
                      backgroundColor: Colors.green,
                    ),
                  );

                  // Sign out to re-login
                  Provider.of<AuthProvider>(context, listen: false).signOut();
                }
              } catch (e) {
                if (mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text('Lỗi: ${e.toString()}'),
                      backgroundColor: Colors.red,
                    ),
                  );
                }
              }
            },
            style: TextButton.styleFrom(foregroundColor: Colors.orange),
            child: const Text('Reset'),
          ),
        ],
      ),
    );
  }
}
