import 'package:flutter/material.dart';
import '../models/user_model.dart';
import '../services/api_service.dart';
import '../services/database_service.dart';

class AuthProvider extends ChangeNotifier {
  UserModel? _currentUser;
  bool _isLoading = false;
  String? _error;

  UserModel? get currentUser => _currentUser;
  bool get isLoading => _isLoading;
  String? get error => _error;
  bool get isAuthenticated => _currentUser != null;
  UserRole? get role => _currentUser?.role;

  // ── Login ─────────────────────────────────────────────────────
  Future<bool> login(String email, String password) async {
    _setLoading(true);
    try {
      _currentUser = await ApiService.login(email, password);
      _error = null;
      notifyListeners();
      return true;
    } catch (e) {
      _error = e.toString().replaceFirst('Exception: ', '');
      notifyListeners();
      return false;
    } finally {
      _setLoading(false);
    }
  }

  // ── Register ──────────────────────────────────────────────────
  Future<bool> register(
      String name, String email, String password, UserRole role) async {
    _setLoading(true);
    try {
      _currentUser = await ApiService.register(name, email, password, role);
      _error = null;
      notifyListeners();
      return true;
    } catch (e) {
      _error = e.toString().replaceFirst('Exception: ', '');
      notifyListeners();
      return false;
    } finally {
      _setLoading(false);
    }
  }

  // ── Logout ────────────────────────────────────────────────────
  Future<void> logout() async {
    await DatabaseService.clearAll();
    _currentUser = null;
    _error = null;
    notifyListeners();
  }

  // ── Change password ───────────────────────────────────────────
  Future<bool> changePassword(String currentPass, String newPass) async {
    _setLoading(true);
    try {
      // Mock: known demo passwords for validation
      const knownPasswords = ['student123', 'organizer123', 'admin123'];
      await Future.delayed(const Duration(milliseconds: 800));
      if (!knownPasswords.contains(currentPass)) {
        _error = 'Current password is incorrect';
        notifyListeners();
        return false;
      }
      // In production: call ApiService.changePassword(currentPass, newPass)
      _error = null;
      notifyListeners();
      return true;
    } catch (e) {
      _error = e.toString().replaceFirst('Exception: ', '');
      notifyListeners();
      return false;
    } finally {
      _setLoading(false);
    }
  }

  void clearError() {
    _error = null;
    notifyListeners();
  }

  void _setLoading(bool value) {
    _isLoading = value;
    notifyListeners();
  }
}
