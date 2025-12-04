import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/auth_provider.dart';
import '../constants/app_colors.dart';
import '../constants/app_text_styles.dart';
import '../constants/app_spacing.dart';

class NewLoginScreen extends StatefulWidget {
  const NewLoginScreen({Key? key}) : super(key: key);

  @override
  State<NewLoginScreen> createState() => _NewLoginScreenState();
}

class _NewLoginScreenState extends State<NewLoginScreen>
    with SingleTickerProviderStateMixin {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _nameController = TextEditingController();

  String _email = '';
  String _password = '';
  String _name = '';
  String _role = 'student';
  bool _isRegister = false;
  bool _loading = false;
  bool _obscurePassword = true;

  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    _tabController.addListener(() {
      setState(() {
        _isRegister = _tabController.index == 1;
      });
    });
  }

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    _nameController.dispose();
    _tabController.dispose();
    super.dispose();
  }

  void _submit() async {
    final auth = Provider.of<AuthProvider>(context, listen: false);
    if (!_formKey.currentState!.validate()) return;
    _formKey.currentState!.save();

    setState(() => _loading = true);
    try {
      if (_isRegister) {
        await auth.registerWithEmail(
          name: _name,
          email: _email,
          password: _password,
          role: _role,
        );
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Đăng ký thành công!'),
              backgroundColor: AppColors.success,
            ),
          );
        }
      } else {
        await auth.signInWithEmail(_email, _password);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(_getErrorMessage(e.toString())),
            backgroundColor: AppColors.error,
          ),
        );
      }
    }
    if (mounted) {
      setState(() => _loading = false);
    }
  }

  String _getErrorMessage(String error) {
    if (error.contains('user-not-found')) {
      return 'Tài khoản không tồn tại';
    } else if (error.contains('wrong-password')) {
      return 'Mật khẩu không đúng';
    } else if (error.contains('email-already-in-use')) {
      return 'Email đã được sử dụng';
    } else if (error.contains('weak-password')) {
      return 'Mật khẩu quá yếu';
    } else if (error.contains('invalid-email')) {
      return 'Email không hợp lệ';
    }
    return 'Đã xảy ra lỗi. Vui lòng thử lại';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(AppSpacing.paddingLg),
            child: Column(
              children: [
                // Logo and title
                _buildHeader(),
                const SizedBox(height: AppSpacing.xl),
                // Tab bar (Login / Register)
                _buildTabBar(),
                const SizedBox(height: AppSpacing.lg),
                // Form
                _buildForm(),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Column(
      children: [
        Container(
          width: 100,
          height: 100,
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [AppColors.primary, AppColors.primaryLight],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(AppSpacing.radiusXl),
            boxShadow: [
              BoxShadow(
                color: AppColors.primary.withOpacity(0.3),
                blurRadius: 20,
                offset: const Offset(0, 10),
              ),
            ],
          ),
          child: const Icon(Icons.school, size: 50, color: Colors.white),
        ),
        const SizedBox(height: AppSpacing.md),
        Text(
          'Quản Lý Trường Học',
          style: AppTextStyles.h3.copyWith(color: AppColors.primary),
        ),
        const SizedBox(height: AppSpacing.sm),
        Text(
          'Kết nối giáo dục - Chia sẻ tri thức',
          style: AppTextStyles.bodyMedium.copyWith(
            color: AppColors.textSecondary,
          ),
        ),
      ],
    );
  }

  Widget _buildTabBar() {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
        border: Border.all(color: AppColors.divider),
      ),
      child: TabBar(
        controller: _tabController,
        indicator: BoxDecoration(
          color: AppColors.primary,
          borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
        ),
        labelColor: Colors.white,
        unselectedLabelColor: AppColors.textSecondary,
        labelStyle: AppTextStyles.button,
        tabs: const [
          Tab(text: 'Đăng Nhập'),
          Tab(text: 'Đăng Ký'),
        ],
      ),
    );
  }

  Widget _buildForm() {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.paddingLg),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
        border: Border.all(color: AppColors.divider),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (_isRegister) ...[
              _buildNameField(),
              const SizedBox(height: AppSpacing.md),
            ],
            _buildEmailField(),
            const SizedBox(height: AppSpacing.md),
            _buildPasswordField(),
            if (_isRegister) ...[
              const SizedBox(height: AppSpacing.md),
              _buildRoleDropdown(),
            ],
            if (!_isRegister) ...[
              const SizedBox(height: AppSpacing.sm),
              _buildForgotPassword(),
            ],
            const SizedBox(height: AppSpacing.lg),
            _buildSubmitButton(),
            if (!_isRegister) ...[
              const SizedBox(height: AppSpacing.lg),
              _buildDemoAccounts(),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildNameField() {
    return TextFormField(
      controller: _nameController,
      decoration: InputDecoration(
        labelText: 'Họ và tên',
        hintText: 'Nhập họ và tên',
        prefixIcon: const Icon(Icons.person_outline),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
        ),
      ),
      validator: (v) {
        if (v == null || v.isEmpty) return 'Vui lòng nhập họ tên';
        if (v.length < 3) return 'Họ tên phải có ít nhất 3 ký tự';
        return null;
      },
      onSaved: (v) => _name = v ?? '',
    );
  }

  Widget _buildEmailField() {
    return TextFormField(
      controller: _emailController,
      keyboardType: TextInputType.emailAddress,
      decoration: InputDecoration(
        labelText: 'Email',
        hintText: 'example@domain.com',
        prefixIcon: const Icon(Icons.email_outlined),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
        ),
      ),
      validator: (v) {
        if (v == null || v.isEmpty) return 'Vui lòng nhập email';
        if (!v.contains('@') || !v.contains('.')) {
          return 'Email không hợp lệ';
        }
        return null;
      },
      onSaved: (v) => _email = v ?? '',
    );
  }

  Widget _buildPasswordField() {
    return TextFormField(
      controller: _passwordController,
      obscureText: _obscurePassword,
      decoration: InputDecoration(
        labelText: 'Mật khẩu',
        hintText: 'Nhập mật khẩu',
        prefixIcon: const Icon(Icons.lock_outline),
        suffixIcon: IconButton(
          icon: Icon(
            _obscurePassword ? Icons.visibility_off : Icons.visibility,
          ),
          onPressed: () {
            setState(() {
              _obscurePassword = !_obscurePassword;
            });
          },
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
        ),
      ),
      validator: (v) {
        if (v == null || v.isEmpty) return 'Vui lòng nhập mật khẩu';
        if (v.length < 6) return 'Mật khẩu phải có ít nhất 6 ký tự';
        return null;
      },
      onSaved: (v) => _password = v ?? '',
    );
  }

  Widget _buildRoleDropdown() {
    return DropdownButtonFormField<String>(
      value: _role,
      decoration: InputDecoration(
        labelText: 'Vai trò',
        prefixIcon: const Icon(Icons.badge_outlined),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
        ),
      ),
      items: const [
        DropdownMenuItem(
          value: 'student',
          child: Row(
            children: [
              Icon(Icons.school, color: AppColors.studentColor, size: 20),
              SizedBox(width: 8),
              Text('Học sinh'),
            ],
          ),
        ),
        DropdownMenuItem(
          value: 'parent',
          child: Row(
            children: [
              Icon(
                Icons.family_restroom,
                color: AppColors.parentColor,
                size: 20,
              ),
              SizedBox(width: 8),
              Text('Phụ huynh'),
            ],
          ),
        ),
        DropdownMenuItem(
          value: 'teacher',
          child: Row(
            children: [
              Icon(Icons.person, color: AppColors.teacherColor, size: 20),
              SizedBox(width: 8),
              Text('Giáo viên'),
            ],
          ),
        ),
        DropdownMenuItem(
          value: 'admin',
          child: Row(
            children: [
              Icon(
                Icons.admin_panel_settings,
                color: AppColors.adminColor,
                size: 20,
              ),
              SizedBox(width: 8),
              Text('Quản trị viên'),
            ],
          ),
        ),
      ],
      onChanged: (v) => setState(() => _role = v ?? 'student'),
    );
  }

  Widget _buildForgotPassword() {
    return Align(
      alignment: Alignment.centerRight,
      child: TextButton(
        onPressed: () {
          // TODO: Implement forgot password
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Tính năng đang phát triển')),
          );
        },
        child: Text(
          'Quên mật khẩu?',
          style: AppTextStyles.bodySmall.copyWith(color: AppColors.primary),
        ),
      ),
    );
  }

  Widget _buildSubmitButton() {
    return SizedBox(
      height: 56,
      child: ElevatedButton(
        onPressed: _loading ? null : _submit,
        style: ElevatedButton.styleFrom(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
          ),
        ),
        child: _loading
            ? const SizedBox(
                width: 24,
                height: 24,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                ),
              )
            : Text(
                _isRegister ? 'Đăng Ký' : 'Đăng Nhập',
                style: AppTextStyles.button,
              ),
      ),
    );
  }

  Widget _buildDemoAccounts() {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.paddingMd),
      decoration: BoxDecoration(
        color: AppColors.background,
        borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
        border: Border.all(color: AppColors.divider),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '🎓 Tài khoản demo:',
            style: AppTextStyles.bodySmall.copyWith(
              fontWeight: FontWeight.bold,
              color: AppColors.textSecondary,
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
          _buildDemoAccount('Học sinh', 'student@test.com', '123456'),
          _buildDemoAccount('Giáo viên', 'teacher@test.com', '123456'),
          _buildDemoAccount('Phụ huynh', 'parent@test.com', '123456'),
        ],
      ),
    );
  }

  Widget _buildDemoAccount(String role, String email, String password) {
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.paddingXs),
      child: Row(
        children: [
          Expanded(
            child: Text(
              '$role: $email / $password',
              style: AppTextStyles.bodySmall,
            ),
          ),
          IconButton(
            icon: const Icon(Icons.copy, size: 16),
            onPressed: () {
              _emailController.text = email;
              _passwordController.text = password;
              ScaffoldMessenger.of(
                context,
              ).showSnackBar(SnackBar(content: Text('Đã điền $role')));
            },
            padding: EdgeInsets.zero,
            constraints: const BoxConstraints(),
          ),
        ],
      ),
    );
  }
}
