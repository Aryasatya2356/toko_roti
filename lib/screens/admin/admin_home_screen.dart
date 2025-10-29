import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:toko_roti/providers/auth_provider.dart';
import 'package:toko_roti/screens/admin/admin_transaction_list_screen.dart';
import 'package:toko_roti/screens/admin/admin_product_list_screen.dart';


class AdminHomeScreen extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final authProvider = Provider.of<AuthProvider>(context);
    final username = authProvider.user?['username'] ?? 'Admin';

    return Scaffold(
      appBar: AppBar(
        title: Text('Admin Dashboard'),
        actions: [
          IconButton(
            icon: Icon(Icons.logout),
            onPressed: () {
              Provider.of<AuthProvider>(context, listen: false).logout();
            },
          ),
        ],
      ),
      // Kita ganti body-nya jadi menu
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              'Selamat datang, $username!',
              style: Theme.of(context).textTheme.headlineSmall,
              textAlign: TextAlign.center,
            ),
            SizedBox(height: 24),

            // 1. Tombol Menu Kelola Transaksi
            ElevatedButton.icon(
              icon: Icon(Icons.receipt_long),
              label: Text('Kelola Transaksi'),
              style: ElevatedButton.styleFrom(
                padding: EdgeInsets.symmetric(vertical: 20),
                textStyle: TextStyle(fontSize: 18),
              ),
              onPressed: () {
                // Pindah ke halaman daftar transaksi
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => AdminTransactionListScreen(),
                  ),
                );
              },
            ),
            SizedBox(height: 16),

            // 2. Tombol Menu Kelola Produk
            ElevatedButton.icon(
              icon: Icon(Icons.bakery_dining),
              label: Text('Kelola Produk & Harga'),
              style: ElevatedButton.styleFrom(
                padding: EdgeInsets.symmetric(vertical: 20),
                textStyle: TextStyle(fontSize: 18),
                backgroundColor: Colors.blueGrey, // Warna beda
              ),
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => AdminProductListScreen(),
                  ),
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}