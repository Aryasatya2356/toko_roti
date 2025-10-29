import 'package:flutter/material.dart';
import 'package:toko_roti/helpers/database_helper.dart'; // Sesuaikan path
import 'package:intl/intl.dart'; // Untuk format tanggal

class AdminTransactionListScreen extends StatefulWidget {
  @override
  _AdminTransactionListScreenState createState() =>
      _AdminTransactionListScreenState();
}

class _AdminTransactionListScreenState
    extends State<AdminTransactionListScreen> {
  late Future<List<Map<String, dynamic>>> _transactionsFuture;

  @override
  void initState() {
    super.initState();
    _loadTransactions();
  }

  // Fungsi untuk load data
  void _loadTransactions() {
    setState(() {
      _transactionsFuture = DatabaseHelper.instance.getAllTransactions();
    });
  }

  // Fungsi format tanggal (copy dari order_history_screen)
  String _formatDate(String isoDate) {
    try {
      final dateTime = DateTime.parse(isoDate);
      return DateFormat('d MMM yyyy, HH:mm').format(dateTime);
    } catch (e) {
      return isoDate;
    }
  }

  // Fungsi warna status (copy dari order_history_screen)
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

  // Fungsi untuk menampilkan dialog update status
  void _showUpdateStatusDialog(Map<String, dynamic> transaction) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Text('Update Status Pesanan #${transaction['id']}'),
          content: Text('Pilih status baru untuk pesanan oleh "${transaction['username']}".'),
          actions: [
            // Tombol "Terima"
            TextButton(
              child: Text('Diterima', style: TextStyle(color: Colors.blue)),
              onPressed: () {
                _updateStatus(transaction['id'], 'diterima');
              },
            ),
            // Tombol "Kirim"
            TextButton(
              child: Text('Dikirim', style: TextStyle(color: Colors.green)),
              onPressed: () {
                _updateStatus(transaction['id'], 'dikirim');
              },
            ),
            // Tombol Batal
            TextButton(
              child: Text('Batal'),
              onPressed: () {
                Navigator.of(context).pop(); // Tutup dialog
              },
            ),
          ],
        );
      },
    );
  }

  // Fungsi untuk update status di database
  void _updateStatus(int id, String status) async {
    Navigator.of(context).pop(); // Tutup dialog dulu

    await DatabaseHelper.instance.updateTransactionStatus(id, status);

    // Tampilkan notifikasi
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Status pesanan #${id} diubah menjadi $status')),
    );

    // Muat ulang daftar transaksi
    _loadTransactions();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Daftar Semua Transaksi'),
      ),
      body: RefreshIndicator(
        onRefresh: () async {
          _loadTransactions();
        },
        child: FutureBuilder<List<Map<String, dynamic>>>(
          future: _transactionsFuture,
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return Center(child: CircularProgressIndicator());
            }
            if (!snapshot.hasData || snapshot.data!.isEmpty) {
              return Center(child: Text('Belum ada transaksi masuk.'));
            }

            final transactions = snapshot.data!;

            return ListView.builder(
              itemCount: transactions.length,
              itemBuilder: (context, index) {
                final transaction = transactions[index];
                return Card(
                  margin: EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                  child: ListTile(
                    // Saat di-klik, tampilkan dialog
                    onTap: () {
                      _showUpdateStatusDialog(transaction);
                    },
                    leading: CircleAvatar(
                      backgroundColor: Colors.brown[100],
                      child: Text(
                        transaction['id'].toString(),
                        style: TextStyle(color: Colors.brown[800]),
                      ),
                    ),
                    // Tampilkan nama pemesan (dari JOIN)
                    title: Text('Pemesan: ${transaction['username']}'),
                    subtitle: Text('Total: Rp ${transaction['total_price']}\n${_formatDate(transaction['created_at'])}'),
                    isThreeLine: true, // Agar muat 3 baris
                    trailing: Chip(
                      label: Text(
                        transaction['status'],
                        style: TextStyle(color: Colors.white),
                      ),
                      backgroundColor: _getStatusColor(transaction['status']),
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