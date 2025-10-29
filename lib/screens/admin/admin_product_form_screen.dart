import 'package:flutter/material.dart';
import 'package:toko_roti/helpers/database_helper.dart'; // Sesuaikan path

class AdminProductFormScreen extends StatefulWidget {
  // Kita buat variabel 'product'
  // Jika 'product' diisi, berarti ini mode EDIT
  // Jika 'product' null, berarti ini mode TAMBAH BARU
  final Map<String, dynamic>? product;

  AdminProductFormScreen({this.product});

  @override
  _AdminProductFormScreenState createState() => _AdminProductFormScreenState();
}

class _AdminProductFormScreenState extends State<AdminProductFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _priceController = TextEditingController();

  bool _isUpdateMode = false;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    // Cek apakah ini mode EDIT
    if (widget.product != null) {
      _isUpdateMode = true;
      // Isi form dengan data yang ada
      _nameController.text = widget.product!['name'];
      _descriptionController.text = widget.product!['description'] ?? '';
      _priceController.text = widget.product!['price'].toString();
    }
  }

  // Fungsi saat tombol Simpan ditekan
  void _saveProduct() async {
    // Validasi form
    if (!_formKey.currentState!.validate()) {
      return;
    }

    setState(() {
      _isLoading = true;
    });

    try {
      String name = _nameController.text;
      String description = _descriptionController.text;
      double price = double.parse(_priceController.text);

      if (_isUpdateMode) {
        // --- PROSES UPDATE ---
        int id = widget.product!['id'];
        await DatabaseHelper.instance.updateProduct(id, name, description, price);
      } else {
        // --- PROSES TAMBAH BARU ---
        await DatabaseHelper.instance.insertProduct(name, description, price);
      }

      // Kembali ke halaman list (kirim 'true' untuk sinyal refresh)
      Navigator.pop(context, true);

    } catch (e) {
      print("Error simpan produk: $e");
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Gagal menyimpan produk.')),
      );
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        // Judulnya ganti-ganti
        title: Text(_isUpdateMode ? 'Edit Produk' : 'Tambah Produk Baru'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              // 1. Form Nama
              TextFormField(
                controller: _nameController,
                decoration: InputDecoration(labelText: 'Nama Produk'),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Nama tidak boleh kosong';
                  }
                  return null;
                },
              ),
              // 2. Form Deskripsi
              TextFormField(
                controller: _descriptionController,
                decoration: InputDecoration(labelText: 'Deskripsi (Opsional)'),
              ),
              // 3. Form Harga
              TextFormField(
                controller: _priceController,
                decoration: InputDecoration(labelText: 'Harga'),
                keyboardType: TextInputType.number, // Keyboard angka
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Harga tidak boleh kosong';
                  }
                  if (double.tryParse(value) == null) {
                    return 'Harga harus berupa angka';
                  }
                  return null;
                },
              ),
              SizedBox(height: 24),
              // Tombol Simpan
              _isLoading
                  ? CircularProgressIndicator()
                  : ElevatedButton(
                onPressed: _saveProduct,
                child: Text('Simpan'),
                style: ElevatedButton.styleFrom(
                  minimumSize: Size(double.infinity, 50),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}