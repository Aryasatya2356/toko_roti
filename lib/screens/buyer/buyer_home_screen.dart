import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:toko_roti/helpers/database_helper.dart'; // Sesuaikan path
import 'package:toko_roti/providers/auth_provider.dart';   // Sesuaikan path
import 'package:toko_roti/providers/cart_provider.dart';   // Sesuaikan path
import 'package:toko_roti/screens/buyer/cart_screen.dart';
import 'package:toko_roti/screens/buyer/order_history_screen.dart'; // Sesuaikan path

class BuyerHomeScreen extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Toko Roti'),
        actions: [
          // --- TOMBOL RIWAYAT PESANAN (BARU) ---
          IconButton(
            icon: Icon(Icons.receipt_long), // Icon struk/riwayat
            tooltip: 'Riwayat Pesanan',
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => OrderHistoryScreen()),
              );
            },
          ),

          // --- TOMBOL KERANJANG ---
          // Kita pakai Consumer agar angka di icon keranjang bisa update
          Consumer<CartProvider>(
            builder: (context, cart, child) {
              return Stack(
                children: [
                  IconButton(
                    icon: Icon(Icons.shopping_cart),
                    onPressed: () {
                      // Pindah ke Halaman Keranjang
                      Navigator.push(
                        context,
                        MaterialPageRoute(builder: (context) => CartScreen()),
                      );
                    },
                  ),
                  // "Badge" angka di atas icon
                  if (cart.items.isNotEmpty)
                    Positioned(
                      right: 5,
                      top: 5,
                      child: Container(
                        padding: EdgeInsets.all(2),
                        decoration: BoxDecoration(
                          color: Colors.red,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        constraints: BoxConstraints(
                          minWidth: 16,
                          minHeight: 16,
                        ),
                        child: Text(
                          cart.items.length.toString(), // Jumlah jenis barang
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 10,
                          ),
                          textAlign: TextAlign.center,
                        ),
                      ),
                    ),
                ],
              );
            },
          ),

          // --- TOMBOL LOGOUT ---
          IconButton(
            icon: Icon(Icons.logout),
            onPressed: () {
              Provider.of<AuthProvider>(context, listen: false).logout();
            },
          ),
        ],
      ),

      // --- ISI HALAMAN (DAFTAR KUE) ---
      // Kita pakai FutureBuilder untuk mengambil data dari Database
      body: FutureBuilder<List<Map<String, dynamic>>>(
        // 1. Panggil fungsi yang kita buat di DatabaseHelper
        future: DatabaseHelper.instance.getAllProducts(),
        builder: (context, snapshot) {
          // 2. Saat data sedang di-load, tampilkan loading
          if (snapshot.connectionState == ConnectionState.waiting) {
            return Center(child: CircularProgressIndicator());
          }

          // 3. Jika tidak ada data atau data kosong
          if (!snapshot.hasData || snapshot.data!.isEmpty) {
            return Center(child: Text('Tidak ada produk tersedia.'));
          }

          // 4. Jika data berhasil diambil
          final products = snapshot.data!;
          return ListView.builder(
            itemCount: products.length,
            itemBuilder: (context, index) {
              final product = products[index];
              return Card(
                margin: EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                child: ListTile(
                  title: Text(product['name']),
                  subtitle: Text('Rp ${product['price']}'),
                  // Tombol Tambah ke Keranjang
                  trailing: IconButton(
                    icon: Icon(Icons.add_shopping_cart, color: Colors.brown),
                    onPressed: () {
                      // 5. Panggil CartProvider untuk menambah barang
                      Provider.of<CartProvider>(context, listen: false)
                          .addItem(product);

                      // 6. Tampilkan notifikasi
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text('${product['name']} ditambahkan ke keranjang!'),
                          duration: Duration(seconds: 1),
                        ),
                      );
                    },
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}