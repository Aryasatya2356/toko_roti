import 'package:flutter/material.dart';

// Kita pakai Map saja agar sederhana, tidak perlu model
// Map<String, dynamic> akan berisi: {'id': 1, 'username': 'admin', 'role': 'admin'}

class AuthProvider extends ChangeNotifier {
  Map<String, dynamic>? _user;

  // Getter untuk mengambil data user
  Map<String, dynamic>? get user => _user;

  // Cek apakah user sudah login
  bool get isLoggedIn => _user != null;

  // Fungsi untuk login
  void login(Map<String, dynamic> userData) {
    _user = userData;
    notifyListeners(); // Beri tahu widget lain bahwa data telah berubah
  }

  // Fungsi untuk logout
  void logout() {
    _user = null;
    notifyListeners(); // Beri tahu widget lain
  }
}