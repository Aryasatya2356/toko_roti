import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:toko_roti/providers/auth_provider.dart'; // Sesuaikan path jika beda
import 'package:toko_roti/providers/cart_provider.dart'; // Sesuaikan path jika beda
import 'package:toko_roti/screens/login_screen.dart';
import 'package:toko_roti/screens/admin/admin_home_screen.dart';
import 'package:toko_roti/screens/buyer/buyer_home_screen.dart';

void main() {
  // Pastikan Flutter sudah siap sebelum menjalankan app
  WidgetsFlutterBinding.ensureInitialized();

  runApp(MyApp());
}

class MyApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    // 1. Bungkus aplikasi dengan MultiProvider
    // Ini agar AuthProvider & CartProvider bisa diakses dari mana saja
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (context) => AuthProvider()),
        ChangeNotifierProvider(create: (context) => CartProvider()),
      ],
      child: MaterialApp(
        title: 'Toko Roti',
        theme: ThemeData(
          primarySwatch: Colors.brown,
          visualDensity: VisualDensity.adaptivePlatformDensity,
        ),
        home: AuthWrapper(), // Halaman awal kita adalah AuthWrapper
      ),
    );
  }
}

// 2. Widget ini bertugas mengecek status login
class AuthWrapper extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    // 3. Kita "mendengarkan" perubahan di AuthProvider
    final authProvider = Provider.of<AuthProvider>(context);

    if (authProvider.isLoggedIn) {
      // 4. Jika SUDAH login, cek rolenya
      if (authProvider.user!['role'] == 'admin') {
        return AdminHomeScreen(); // Arahkan ke Halaman Admin
      } else {
        return BuyerHomeScreen(); // Arahkan ke Halaman Pembeli
      }
    } else {
      // 5. Jika BELUM login, tampilkan Halaman Login
      return LoginScreen();
    }
  }
}