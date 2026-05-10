import 'package:flutter/material.dart';
import '../services/database_service.dart';

/// Provider for authentication state.
class AuthProvider extends ChangeNotifier {
  final DatabaseService _db = DatabaseService();

  String _username = '';
  bool _isLoggedIn = false;

  String get username => _username;
  bool get isLoggedIn => _isLoggedIn;

  Future<bool> login(String username, String password) async {
    final success = await _db.login(username, password);
    if (success) {
      _username = username;
      _isLoggedIn = true;
      notifyListeners();
    }
    return success;
  }

  void logout() {
    _username = '';
    _isLoggedIn = false;
    notifyListeners();
  }

  Future<bool> updateUsername(String newUsername) async {
    final success = await _db.updateUsername(_username, newUsername);
    if (success) {
      _username = newUsername;
      notifyListeners();
    }
    return success;
  }

  Future<bool> updatePassword(String oldPassword, String newPassword) async {
    return await _db.updatePassword(_username, oldPassword, newPassword);
  }
}
