import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:toko_roti/helpers/database_helper.dart'; // Sesuaikan path
import 'package:toko_roti/providers/auth_provider.dart';   // Sesuaikan path
import 'package:intl/intl.dart'; // Untuk format tanggal

class OrderHistoryScreen extends StatefulWidget {
  @override
  _OrderHistoryScreenState createState() => _OrderHistoryScreenState();
}

class _OrderHistoryScreenState extends State<OrderHistoryScreen> {
  late Future<List<Map<String, dynamic>>> _ordersFuture;

  @override
  void initState() {
    super.initState();
    // Panggil fungsi pengambilan data saat halaman pertama kali dibuka
    _loadOrders();
  }

  // Fungsi untuk mengambil data dan menyimpannya di state
  void _loadOrders() {
    // Ambil ID user yang sedang login dari AuthProvider
    final userId = Provider.of<AuthProvider>(context, listen: false).user!['id'];
    setState(() {
      _ordersFuture = DatabaseHelper.instance.getTransactionsByUserId(userId);
    });
  }

  // Fungsi untuk format tanggal agar lebih cantik
  String _formatDate(String isoDate) {
    try {
      final dateTime = DateTime.parse(isoDate);
      // Format: 17 Okt 2025, 10:30
      return DateFormat('d MMM yyyy, HH:mm').format(dateTime);
    } catch (e) {
      return isoDate; // Kembalikan apa adanya jika format salah
    }
  }

  // Fungsi untuk memberi warna pada status
  Color _getStatusColor(String status) {
    switch (status) {
      case 'pending':
        return Colors.orange;
      case 'diterima':
        return Colors.blue;
      case 'dikirim':
        return Colors.green;
      default:
        return Colors.grey;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Riwayat Pesanan (Struk)'),
      ),
      // Kita pakai RefreshIndicator agar bisa di-swipe ke bawah untuk refresh
      body: RefreshIndicator(
        onRefresh: () async {
          _loadOrders(); // Panggil ulang fungsi load data
        },
        child: FutureBuilder<List<Map<String, dynamic>>>(
          future: _ordersFuture,
          builder: (context, snapshot) {
            // Saat loading
            if (snapshot.connectionState == ConnectionState.waiting) {
              return Center(child: CircularProgressIndicator());
            }

            // Jika error
            if (snapshot.hasError) {
              return Center(child: Text('Error: ${snapshot.error}'));
            }

            // Jika tidak ada data atau data kosong
            if (!snapshot.hasData || snapshot.data!.isEmpty) {
              return Center(
                child: Text('Anda belum memiliki riwayat pesanan.'),
              );
            }

            // Jika data ada
            final orders = snapshot.data!;

            return ListView.builder(
              itemCount: orders.length,
              itemBuilder: (context, index) {
                final order = orders[index];
                return Card(
                  margin: EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                  child: ListTile(
                    // (Nanti kita bisa buat halaman detail di sini)
                    // onTap: () { print('Lihat detail pesanan ${order['id']}'); },

                    // ID Pesanan
                    leading: CircleAvatar(
                      backgroundColor: Colors.brown[100],
                      child: Text(
                        order['id'].toString(),
                        style: TextStyle(color: Colors.brown[800]),
                      ),
                    ),

                    // Total Harga
                    title: Text(
                      'Total: Rp ${order['total_price']}',
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),

                    // Tanggal Pesan
                    subtitle: Text(_formatDate(order['created_at'])),

                    // STATUS (Ini bagian penting!)
                    trailing: Chip(
                      label: Text(
                        order['status'],
                        style: TextStyle(color: Colors.white),
                      ),
                      backgroundColor: _getStatusColor(order['status']),
                    ),
                  ),
                );
              },
            );
          },
        ),
      ),
    );
  }
}