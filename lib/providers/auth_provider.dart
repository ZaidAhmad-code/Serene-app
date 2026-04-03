import 'package:flutter/foundation.dart';
import '../models/user.dart';
import '../services/api_service.dart';

class AuthProvider extends ChangeNotifier {
  User? _user;
  bool _loading = true;

  User? get user => _user;
  bool get loading => _loading;
  bool get isAuthenticated => _user != null;

  final _api = ApiService();

  AuthProvider() {
    _checkSession();
  }

  Future<void> _checkSession() async {
    _loading = true;
    notifyListeners();
    _user = await _api.getProfile();
    _loading = false;
    notifyListeners();
  }

  Future<String?> login(String username, String password) async {
    try {
      final result = await _api.login(username, password);
      if (result.success && result.user != null) {
        _user = result.user;
        notifyListeners();
        return null; // success
      }
      return result.message ?? 'Login failed';
    } catch (e) {
      return e.toString();
    }
  }

  Future<String?> register(String username, String email, String password) async {
    try {
      final result = await _api.register(username, email, password);
      if (result.success) {
        // Auto-login after register if user is returned
        if (result.user != null) {
          _user = result.user;
          notifyListeners();
        }
        return null;
      }
      return result.message ?? 'Registration failed';
    } catch (e) {
      return e.toString();
    }
  }

  Future<void> logout() async {
    await _api.logout();
    _user = null;
    notifyListeners();
  }

  Future<void> refreshProfile() async {
    _user = await _api.getProfile();
    notifyListeners();
  }
}
