import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:toko_roti/helpers/database_helper.dart'; // Sesuaikan path
import 'package:toko_roti/providers/auth_provider.dart';  // Sesuaikan path

class LoginScreen extends StatefulWidget {
  @override
  _LoginScreenState createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  // Controller untuk mengambil teks dari form
  final _usernameController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _isLoading = false; // Untuk menampilkan loading spinner

  // Fungsi yang dipanggil saat tombol Login ditekan
  void _login() async {
    setState(() {
      _isLoading = true; // Mulai loading
    });

    String username = _usernameController.text;
    String password = _passwordController.text;

    // 1. Panggil fungsi login dari database
    final db = DatabaseHelper.instance;
    final userData = await db.login(username, password);

    setState(() {
      _isLoading = false; // Selesai loading
    });

    if (userData != null) {
      // 2. Jika login SUKSES (userData tidak null)
      // Panggil AuthProvider untuk menyimpan data user
      // listen: false karena kita ada di dalam fungsi
      Provider.of<AuthProvider>(context, listen: false).login(userData);

      // Navigasi tidak perlu di sini, karena AuthWrapper di main.dart
      // akan otomatis mendeteksi perubahan dan pindah halaman.

    } else {
      // 3. Jika login GAGAL (userData null)
      // Tampilkan pesan error
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Login Gagal! Username atau password salah.'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Login Toko Roti'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // Form Username
            TextField(
              controller: _usernameController,
              decoration: InputDecoration(
                labelText: 'Username',
                border: OutlineInputBorder(),
              ),
            ),
            SizedBox(height: 16),
            // Form Password
            TextField(
              controller: _passwordController,
              obscureText: true, // Untuk menyembunyikan password
              decoration: InputDecoration(
                labelText: 'Password',
                border: OutlineInputBorder(),
              ),
            ),
            SizedBox(height: 24),

            // Tombol Login
            _isLoading
                ? CircularProgressIndicator() // Tampilkan loading
                : ElevatedButton(
              onPressed: _login, // Panggil fungsi _login
              child: Text('Login'),
              style: ElevatedButton.styleFrom(
                minimumSize: Size(double.infinity, 50), // Buat tombol lebar
              ),
            ),
          ],
        ),
      ),
    );
  }
}