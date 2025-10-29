import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:toko_roti/providers/cart_provider.dart';
import 'package:toko_roti/screens/buyer/checkout_screen.dart'; // Sesuaikan path

class CartScreen extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    // 1. Kita "mendengarkan" CartProvider
    // Kita pakai Consumer agar widget ini otomatis di-build ulang
    // setiap kali ada perubahan di keranjang.
    return Scaffold(
      appBar: AppBar(
        title: Text('Keranjang Belanja'),
      ),
      body: Consumer<CartProvider>(
        builder: (context, cart, child) {
          // 2. Cek apakah keranjang kosong
          if (cart.items.isEmpty) {
            return Center(
              child: Text('Keranjang Anda masih kosong.'),
            );
          }

          // 3. Jika ada isi, tampilkan pakai ListView
          return Column(
            children: [
              // 3a. Daftar Barang
              Expanded(
                child: ListView.builder(
                  itemCount: cart.items.length,
                  itemBuilder: (context, index) {
                    final cartItem = cart.items[index];
                    return ListTile(
                      title: Text(cartItem.product['name']),
                      subtitle: Text(
                          '${cartItem.quantity} x Rp ${cartItem.product['price']}'),
                      trailing: Text(
                          'Rp ${cartItem.quantity * cartItem.product['price']}'),
                      // (Nanti kita bisa tambahkan tombol Hapus di sini)
                    );
                  },
                ),
              ),

              // 3b. Tampilkan Total Harga di Bawah
              Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text('Total Harga:',
                            style: TextStyle(
                                fontSize: 20, fontWeight: FontWeight.bold)),
                        Text('Rp ${cart.totalPrice}',
                            style: TextStyle(
                                fontSize: 20, fontWeight: FontWeight.bold)),
                      ],
                    ),
                    SizedBox(height: 16),
                    ElevatedButton(
                      onPressed: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => CheckoutScreen(),
                          ),
                        );
                      },
                      child: Text('Lanjut ke Checkout'),
                      style: ElevatedButton.styleFrom(
                        minimumSize: Size(double.infinity, 50),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}