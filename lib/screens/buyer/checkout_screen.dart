import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:geolocator/geolocator.dart'; // Import geolocator
import 'package:toko_roti/providers/auth_provider.dart';
import 'package:toko_roti/providers/cart_provider.dart';
import 'package:toko_roti/services/location_service.dart'; // Import servis lokasi
import 'package:toko_roti/helpers/database_helper.dart'; // Import database helper

class CheckoutScreen extends StatefulWidget {
  @override
  _CheckoutScreenState createState() => _CheckoutScreenState();
}

class _CheckoutScreenState extends State<CheckoutScreen> {
  // Variabel untuk menyimpan status
  bool _isLoadingLocation = false;
  bool _isPlacingOrder = false;
  Position? _currentPosition; // Untuk menyimpan data GPS
  final LocationService _locationService = LocationService(); // Panggil servis

  // Fungsi untuk mengambil lokasi
  void _getLocation() async {
    setState(() {
      _isLoadingLocation = true; // Mulai loading GPS
      _currentPosition = null;
    });

    final position = await _locationService.getCurrentLocation();

    if (position != null) {
      setState(() {
        _currentPosition = position; // Sukses! Simpan posisi
      });
    } else {
      // Gagal (izin ditolak atau error)
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Gagal mendapatkan lokasi. Pastikan GPS aktif dan izin diberikan.')),
      );
    }

    setState(() {
      _isLoadingLocation = false; // Selesai loading GPS
    });
  }

  // Fungsi untuk konfirmasi pesanan
  void _placeOrder() async {
    // 1. Validasi: Pastikan lokasi sudah diambil
    if (_currentPosition == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Harap ambil lokasi GPS Anda terlebih dahulu.')),
      );
      return;
    }

    setState(() {
      _isPlacingOrder = true; // Mulai loading simpan
    });

    // 2. Ambil data dari Provider
    final cart = Provider.of<CartProvider>(context, listen: false);
    final auth = Provider.of<AuthProvider>(context, listen: false);

    // 3. Ubah format keranjang untuk database
    List<Map<String, dynamic>> itemsForDb = cart.items.map((cartItem) {
      return {
        'product': cartItem.product,
        'quantity': cartItem.quantity,
      };
    }).toList();

    // 4. Panggil fungsi DatabaseHelper
    try {
      await DatabaseHelper.instance.createTransaction(
        auth.user!['id'],           // ID Pembeli
        cart.totalPrice,           // Total Harga
        _currentPosition!.latitude,  // Latitude
        _currentPosition!.longitude, // Longitude
        itemsForDb,                // Daftar barang
      );

      // 5. Jika SUKSES
      cart.clearCart(); // Kosongkan keranjang

      // Tampilkan notifikasi
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Pesanan berhasil dibuat!'), backgroundColor: Colors.green),
      );

      // Kembali ke halaman awal (BuyerHomeScreen)
      Navigator.popUntil(context, (route) => route.isFirst);

    } catch (e) {
      // 6. Jika GAGAL
      print("Error saat menyimpan transaksi: $e");
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Gagal menyimpan pesanan. Coba lagi.'), backgroundColor: Colors.red),
      );
    }

    setState(() {
      _isPlacingOrder = false; // Selesai loading simpan
    });
  }


  @override
  Widget build(BuildContext context) {
    // Ambil total harga dari CartProvider
    final cart = Provider.of<CartProvider>(context);

    return Scaffold(
      appBar: AppBar(
        title: Text('Checkout'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // 1. Ringkasan Total Harga
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text('Total Bayar:', style: TextStyle(fontSize: 20)),
                    Text(
                      'Rp ${cart.totalPrice}',
                      style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                    ),
                  ],
                ),
              ),
            ),
            SizedBox(height: 24),

            // 2. Bagian Lokasi GPS
            Text('Alamat Pengiriman (GPS):', style: TextStyle(fontSize: 16)),
            SizedBox(height: 8),
            Container(
              padding: EdgeInsets.all(12),
              decoration: BoxDecoration(
                border: Border.all(color: Colors.grey),
                borderRadius: BorderRadius.circular(5),
              ),
              child: _isLoadingLocation
                  ? Center(child: CircularProgressIndicator())
                  : Text(
                _currentPosition == null
                    ? 'Lokasi belum diambil.'
                    : 'Lat: ${_currentPosition!.latitude.toStringAsFixed(5)}, Lng: ${_currentPosition!.longitude.toStringAsFixed(5)}',
              ),
            ),
            SizedBox(height: 8),
            ElevatedButton.icon(
              icon: Icon(Icons.gps_fixed),
              label: Text('Dapatkan Lokasi GPS Saya'),
              onPressed: _getLocation, // Panggil fungsi ambil lokasi
            ),

            Spacer(), // Mendorong tombol konfirmasi ke bawah

            // 3. Tombol Konfirmasi Pesanan
            _isPlacingOrder
                ? Center(child: CircularProgressIndicator())
                : ElevatedButton(
              onPressed: _placeOrder, // Panggil fungsi simpan pesanan
              child: Text('Konfirmasi Pesanan'),
              style: ElevatedButton.styleFrom(
                padding: EdgeInsets.symmetric(vertical: 16),
                textStyle: TextStyle(fontSize: 18),
              ),
            ),
          ],
        ),
      ),
    );
  }
}