import 'package:flutter/material.dart';

// Kelas sederhana untuk menyimpan item di keranjang
class CartItem {
  final Map<String, dynamic> product; // Data produk
  int quantity; // Jumlah

  CartItem({required this.product, this.quantity = 1});
}

class CartProvider extends ChangeNotifier {
  final List<CartItem> _items = [];

  // Getter untuk mengambil list keranjang
  List<CartItem> get items => _items;

  // Getter untuk menghitung total harga
  double get totalPrice {
    double total = 0.0;
    for (var item in _items) {
      total += (item.product['price'] * item.quantity);
    }
    return total;
  }

  // Fungsi menambah barang ke keranjang
  void addItem(Map<String, dynamic> product) {
    // Cek apakah produk sudah ada di keranjang
    for (var item in _items) {
      if (item.product['id'] == product['id']) {
        item.quantity++; // Jika ada, tambah jumlahnya
        notifyListeners();
        return;
      }
    }
    // Jika tidak ada, tambahkan sebagai item baru
    _items.add(CartItem(product: product));
    notifyListeners();
  }

  // Fungsi menghapus barang dari keranjang (Nanti kita buat)
  void removeItem(int productId) {
    _items.removeWhere((item) => item.product['id'] == productId);
    notifyListeners();
  }

  // Fungsi mengosongkan keranjang (setelah checkout)
  void clearCart() {
    _items.clear();
    notifyListeners();
  }
}