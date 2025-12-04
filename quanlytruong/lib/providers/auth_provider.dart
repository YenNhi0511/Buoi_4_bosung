import 'package:flutter/material.dart';
import '../models/user_model.dart';
import '../services/database_service.dart';

class AuthProvider extends ChangeNotifier {
  final DatabaseService _db = DatabaseService();

  AppUser? _userModel;
  AppUser? get user => _userModel;

  bool get isAuthenticated => _userModel != null;

  // ============= AUTHENTICATION =============
  Future<void> signInWithEmail(String email, String password) async {
    try {
      final user = await _db.getUserByEmail(email);
      if (user == null) {
        throw Exception('Người dùng không tồn tại');
      }
      // In production, use proper password hashing (bcrypt, argon2, etc.)
      // For now, using simple comparison (NOT SECURE - for development only)
      if (user.password != password) {
        throw Exception('Mật khẩu không chính xác');
      }
      _userModel = user;
      notifyListeners();
    } catch (e) {
      rethrow;
    }
  }

  Future<void> registerWithEmail({
    required String name,
    required String email,
    required String password,
    required String role,
  }) async {
    try {
      // Check if email already exists
      final existingUser = await _db.getUserByEmail(email);
      if (existingUser != null) {
        throw Exception('Email đã được đăng ký');
      }

      final newUser = AppUser(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        name: name,
        email: email,
        password: password, // In production, hash this!
        role: role,
      );

      await _db.insertUser(newUser);
      _userModel = newUser;
      notifyListeners();
    } catch (e) {
      rethrow;
    }
  }

  Future<void> signOut() async {
    _userModel = null;
    notifyListeners();
  }

  // ============= PROFILE MANAGEMENT =============
  Future<void> updateProfile({
    String? name,
    String? role,
    String? avatarUrl,
  }) async {
    if (_userModel == null) return;

    try {
      final updatedUser = _userModel!.copyWith(
        name: name,
        role: role,
        avatarUrl: avatarUrl,
      );
      await _db.updateUser(updatedUser);
      _userModel = updatedUser;
      notifyListeners();
    } catch (e) {
      rethrow;
    }
  }

  Future<void> changePassword({
    required String currentPassword,
    required String newPassword,
  }) async {
    if (_userModel == null) return;

    try {
      if (_userModel!.password != currentPassword) {
        throw Exception('Mật khẩu hiện tại không chính xác');
      }
      final updatedUser = _userModel!.copyWith(password: newPassword);
      await _db.updateUser(updatedUser);
      _userModel = updatedUser;
      notifyListeners();
    } catch (e) {
      rethrow;
    }
  }
}
