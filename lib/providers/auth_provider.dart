import 'package:flutter/foundation.dart';

enum UserRole {
  player,
  admin,
}

class AuthProvider with ChangeNotifier {
  UserRole _selectedRole = UserRole.player;
  bool _isAuthenticated = false;
  String _userName = 'Player Name';
  String _userEmail = 'player@example.com';
  String _userPhone = '01700000000';

  UserRole get selectedRole => _selectedRole;
  bool get isAuthenticated => _isAuthenticated;
  String get userName => _userName;
  String get userEmail => _userEmail;
  String get userPhone => _userPhone;
  bool get isAdmin => _selectedRole == UserRole.admin;

  void setRole(UserRole role) {
    if (_selectedRole != role) {
      _selectedRole = role;
      if (role == UserRole.admin) {
        _userName = 'Ground Admin';
        _userEmail = 'admin@goalarena.com';
      } else {
        _userName = 'Player Name';
        _userEmail = 'player@example.com';
      }
      notifyListeners();
    }
  }

  Future<bool> login({required String email, required String password}) async {
    // Phase 1 static simulation
    _isAuthenticated = true;
    _userEmail = email;
    if (email.toLowerCase().contains('admin') || _selectedRole == UserRole.admin) {
      _selectedRole = UserRole.admin;
      _userName = 'Ground Admin';
    } else {
      _selectedRole = UserRole.player;
      _userName = email.split('@').first;
    }
    notifyListeners();
    return true;
  }

  Future<bool> signup({
    required String name,
    required String phone,
    required String email,
    required String password,
  }) async {
    _isAuthenticated = true;
    _userName = name;
    _userPhone = phone;
    _userEmail = email;
    _selectedRole = UserRole.player;
    notifyListeners();
    return true;
  }

  void logout() {
    _isAuthenticated = false;
    _selectedRole = UserRole.player;
    _userName = 'Player Name';
    _userEmail = 'player@example.com';
    notifyListeners();
  }
}

