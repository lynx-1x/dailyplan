import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../data/models/user.dart';
import '../data/repositories/auth_repository.dart';

class AuthProvider extends ChangeNotifier {
  final AuthRepository _repo = AuthRepository();
  User? _user;
  bool _loading = false;

  User? get user => _user;
  bool get isLoggedIn => _user != null;
  bool get loading => _loading;

  Future<void> restore() async {
    final prefs = await SharedPreferences.getInstance();
    final username = prefs.getString('username');
    if (username == null) return;
    final u = await _repo.findByUsername(username);
    if (u != null) {
      _user = u;
      notifyListeners();
    }
  }

  Future<String?> login(String username, String password) async {
    _loading = true;
    notifyListeners();
    final u = await _repo.login(username, password);
    _loading = false;
    if (u == null) {
      notifyListeners();
      return 'Username atau password salah';
    }
    _user = u;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('username', username);
    notifyListeners();
    return null;
  }

  Future<String?> register(String username, String password) async {
    _loading = true;
    notifyListeners();
    if (username.trim().isEmpty || password.length < 4) {
      _loading = false;
      notifyListeners();
      return 'Username wajib diisi, password minimal 4 karakter';
    }
    final u = await _repo.register(username.trim(), password);
    _loading = false;
    if (u == null) {
      notifyListeners();
      return 'Username sudah dipakai';
    }
    _user = u;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('username', username.trim());
    notifyListeners();
    return null;
  }

  Future<void> logout() async {
    _user = null;
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('username');
    notifyListeners();
  }
}
