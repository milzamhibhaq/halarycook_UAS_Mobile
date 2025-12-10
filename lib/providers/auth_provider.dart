import 'package:flutter/material.dart';

class AuthProvider extends ChangeNotifier {
  bool _isLoggedIn = false;
  String _email = '';
  String _name = 'Milzam Maulana';
  String _phone = '+62 812-3456-7890';
  String _address = 'Jl. Contoh No.1, Kota Contoh';

  // Hardcoded credentials
  static const String _validEmail = 'milzam@gmail.com';
  static const String _validPassword = '123';

  bool get isLoggedIn => _isLoggedIn;
  String get email => _email;
  String get name => _name;
  String get phone => _phone;
  String get address => _address;

  // Login method
  Future<bool> login(String email, String password) async {
    // Simulate API call delay
    await Future.delayed(const Duration(milliseconds: 500));

    if (email == _validEmail && password == _validPassword) {
      _isLoggedIn = true;
      _email = email;
      notifyListeners();
      return true;
    }
    return false;
  }

  // Logout method
  void logout() {
    _isLoggedIn = false;
    _email = '';
    notifyListeners();
  }

  // Update profile
  void updateProfile({
    required String name,
    required String phone,
    required String address,
  }) {
    _name = name;
    _phone = phone;
    _address = address;
    notifyListeners();
  }
}
