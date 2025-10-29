import 'package:flutter/material.dart';
import 'package:toko_roti/helpers/database_helper.dart'; // Sesuaikan path
import 'package:toko_roti/screens/admin/admin_product_form_screen.dart'; // Sesuaikan path

class AdminProductListScreen extends StatefulWidget {
  @override
  _AdminProductListScreenState createState() => _AdminProductListScreenState();
}

class _AdminProductListScreenState extends State<AdminProductListScreen> {
  late Future<List<Map<String, dynamic>>> _productsFuture;

  @override
  void initState() {
    super.initState();
    _loadProducts();
  }

  // Fungsi untuk load data
  void _loadProducts() {
    setState(() {
      _productsFuture = DatabaseHelper.instance.getAllProducts();
    });
  }

  // Fungsi untuk pindah ke halaman form (bisa untuk 'Tambah' atau 'Edit')
  void _navigateToForm({Map<String, dynamic>? product}) async {
    // 'await' di sini agar kita bisa tahu saat user kembali dari form
    final result = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => AdminProductFormScreen(product: product),
      ),
    );

    // Jika user kembali dan mengirim sinyal 'true' (artinya ada data baru)
    if (result == true) {
      _loadProducts(); // Muat ulang list produk
    }
  }

  // Fungsi untuk hapus produk
  void _deleteProduct(int id) async {
    // Tampilkan dialog konfirmasi dulu
    bool? confirm = await showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Hapus Produk?'),
        content: Text('Apakah Anda yakin ingin menghapus produk ini?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: Text('Batal')),
          TextButton(onPressed: () => Navigator.pop(context, true), child: Text('Ya, Hapus')),
        ],
      ),
    );

    // Jika user menekan 'Ya, Hapus'
    if (confirm == true) {
      await DatabaseHelper.instance.deleteProduct(id);
      _loadProducts(); // Muat ulang list
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Kelola Produk & Harga'),
      ),
      body: FutureBuilder<List<Map<String, dynamic>>>(
        future: _productsFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return Center(child: CircularProgressIndicator());
          }
          if (!snapshot.hasData || snapshot.data!.isEmpty) {
            return Center(child: Text('Belum ada produk.'));
          }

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
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      // Tombol EDIT
                      IconButton(
                        icon: Icon(Icons.edit, color: Colors.blue),
                        onPressed: () => _navigateToForm(product: product),
                      ),
                      // Tombol HAPUS
                      IconButton(
                        icon: Icon(Icons.delete, color: Colors.red),
                        onPressed: () => _deleteProduct(product['id']),
                      ),
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
      // Tombol 'TAMBAH' (+), panggil form dengan 'product: null'
      floatingActionButton: FloatingActionButton(
        child: Icon(Icons.add),
        onPressed: () => _navigateToForm(), // Mode Tambah Baru
        tooltip: 'Tambah Produk Baru',
      ),
    );
  }
}