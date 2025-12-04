import 'package:flutter/material.dart';
import '../models/user_model.dart';
import '../services/database_service.dart';

class AuthProvider with ChangeNotifier {
  final DatabaseService _db = DatabaseService();

  UserModel? _user;
  bool _isLoading = false;

  UserModel? get user => _user;
  UserModel? get userModel => _user;
  bool get isLoading => _isLoading;
  bool get isAuthenticated => _user != null;
  bool get isLibrarian => _user?.isLibrarian ?? false;

  Future<bool> signIn(String email, String password) async {
    try {
      _isLoading = true;
      notifyListeners();

      final user = await _db.authenticateUser(email, password);

      if (user != null) {
        _user = user;
        _isLoading = false;
        notifyListeners();
        return true;
      }

      _isLoading = false;
      notifyListeners();
      return false;
    } catch (e) {
      _isLoading = false;
      notifyListeners();
      print('Sign in error: $e');
      return false;
    }
  }

  Future<bool> signUp(
    String email,
    String password,
    String name,
    String role,
  ) async {
    try {
      _isLoading = true;
      notifyListeners();

      // Check if email already exists
      final existingUser = await _db.getUserByEmail(email);
      if (existingUser != null) {
        _isLoading = false;
        notifyListeners();
        return false;
      }

      final newUser = UserModel(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        email: email,
        password: password,
        name: name,
        role: role,
        createdAt: DateTime.now(),
      );

      await _db.insertUser(newUser);
      _user = newUser;

      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _isLoading = false;
      notifyListeners();
      print('Sign up error: $e');
      return false;
    }
  }

  Future<bool> signUpWithPhone(
    String email,
    String password,
    String name,
    String role,
    String? phone,
  ) async {
    try {
      _isLoading = true;
      notifyListeners();

      // Check if email already exists
      final existingUser = await _db.getUserByEmail(email);
      if (existingUser != null) {
        _isLoading = false;
        notifyListeners();
        return false;
      }

      final newUser = UserModel(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        email: email,
        password: password,
        name: name,
        role: role,
        phone: phone,
        createdAt: DateTime.now(),
      );

      await _db.insertUser(newUser);
      _user = newUser;

      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _isLoading = false;
      notifyListeners();
      print('Sign up error: $e');
      return false;
    }
  }

  Future<void> signOut() async {
    _user = null;
    notifyListeners();
  }

  Future<void> updateProfile(UserModel updatedUser) async {
    try {
      await _db.updateUser(updatedUser);
      _user = updatedUser;
      notifyListeners();
    } catch (e) {
      print('Update profile error: $e');
    }
  }
}
