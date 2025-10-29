import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';

class DatabaseHelper {
  // 1. Membuat satu instance saja untuk seluruh aplikasi (Singleton)
  static final DatabaseHelper instance = DatabaseHelper._init();
  static Database? _database;
  DatabaseHelper._init();

  // 2. Fungsi untuk mengambil koneksi database
  // Jika database belum ada, panggil _initDB
  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDB('bakery.db');
    return _database!;
  }

  // 3. Inisialisasi: Menentukan lokasi & membuat file database
  Future<Database> _initDB(String filePath) async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, filePath);
    return await openDatabase(path, version: 1, onCreate: _createDB);
  }

  // 4. Perintah SQL untuk BUAT TABEL
  // Ini hanya dijalankan SATU KALI saat aplikasi pertama kali di-install
  Future _createDB(Database db, int version) async {
    // Perintah SQL harus dalam satu baris string atau pakai triple quote '''
    await db.execute('''
    CREATE TABLE users (
      id INTEGER PRIMARY KEY AUTOINCREMENT,
      username TEXT UNIQUE NOT NULL,
      password TEXT NOT NULL,
      role TEXT NOT NULL
    )
    ''');

    await db.execute('''
    CREATE TABLE products (
      id INTEGER PRIMARY KEY AUTOINCREMENT,
      name TEXT NOT NULL,
      description TEXT,
      price REAL NOT NULL
    )
    ''');

    await db.execute('''
    CREATE TABLE transactions (
      id INTEGER PRIMARY KEY AUTOINCREMENT,
      user_id INTEGER NOT NULL,
      total_price REAL NOT NULL,
      latitude REAL NOT NULL,
      longitude REAL NOT NULL,
      status TEXT NOT NULL,
      created_at TEXT NOT NULL,
      FOREIGN KEY (user_id) REFERENCES users (id) ON DELETE CASCADE
    )
    ''');

    await db.execute('''
    CREATE TABLE transaction_items (
      id INTEGER PRIMARY KEY AUTOINCREMENT,
      transaction_id INTEGER NOT NULL,
      product_id INTEGER NOT NULL,
      quantity INTEGER NOT NULL,
      price_at_purchase REAL NOT NULL,
      FOREIGN KEY (transaction_id) REFERENCES transactions (id) ON DELETE CASCADE,
      FOREIGN KEY (product_id) REFERENCES products (id) ON DELETE SET NULL
    )
    ''');

    // 5. MASUKKAN DATA AWAL (PENTING!)
    // Agar kita bisa login
    await db.insert('users',
        {'username': 'admin', 'password': 'admin', 'role': 'admin'}
    );
    await db.insert('users',
        {'username': 'pembeli', 'password': 'pembeli', 'role': 'buyer'}
    );

    // Masukkan data kue
    await db.insert('products',
        {'name': 'Roti Coklat', 'description': 'Roti isi coklat', 'price': 5000}
    );
    await db.insert('products',
        {'name': 'Kue Keju', 'description': 'Kue dengan topping keju', 'price': 10000}
    );
  }

  // --- FUNGSI UNTUK LOGIN ---
  Future<Map<String, dynamic>?> login(String username, String password) async {
    final db = await instance.database;
    final res = await db.query(
      'users',
      where: 'username = ? AND password = ?',
      whereArgs: [username, password],
      limit: 1, // Hanya ambil 1 data
    );

    if (res.isNotEmpty) {
      return res.first; // Sukses, kembalikan data user
    }
    return null; // Gagal, kembalikan null
  }

// --- NANTI KITA TAMBAH FUNGSI LAIN DI SINI ---
// (seperti getProducts, createTransaction, dll)

  // --- FUNGSI UNTUK PRODUK (PEMBELI & ADMIN) ---
  Future<List<Map<String, dynamic>>> getAllProducts() async {
    final db = await instance.database;
    // Ambil semua data dari tabel 'products'
    return db.query('products', orderBy: 'name');
  }

  // --- FUNGSI UNTUK TRANSAKSI (PEMBELI) ---
  Future<int> createTransaction(
      int userId,
      double totalPrice,
      double lat,
      double lng,
      List<Map<String, dynamic>> cartItems // List barang dari keranjang
      ) async {
    final db = await instance.database;

    // 1. Siapkan data untuk "kepala struk" (tabel transactions)
    final transactionData = {
      'user_id': userId,
      'total_price': totalPrice,
      'latitude': lat,
      'longitude': lng,
      'status': 'pending', // Status awal selalu 'pending'
      'created_at': DateTime.now().toIso8601String(), // Waktu sekarang
    };

    // 2. Masukkan ke tabel transactions dan dapatkan ID-nya
    final transactionId = await db.insert('transactions', transactionData);

    // 3. Gunakan 'batch' untuk memasukkan banyak data sekaligus (lebih cepat)
    final batch = db.batch();

    for (var item in cartItems) {
      // 4. Siapkan data untuk 'detail struk' (tabel transaction_items)
      batch.insert('transaction_items', {
        'transaction_id': transactionId, // Hubungkan ke ID struk
        'product_id': item['product']['id'],
        'quantity': item['quantity'],
        'price_at_purchase': item['product']['price'], // Simpan harga saat beli
      });
    }

    // 5. Eksekusi semua perintah insert barang
    await batch.commit(noResult: true);

    return transactionId; // Kembalikan ID struk
  }

  // Fungsi untuk mengambil riwayat struk milik 1 user
  Future<List<Map<String, dynamic>>> getTransactionsByUserId(int userId) async {
    final db = await instance.database;
    return db.query(
      'transactions', // Ambil dari tabel transactions
      where: 'user_id = ?', // Filter berdasarkan ID user
      whereArgs: [userId],
      orderBy: 'created_at DESC', // Tampilkan yang paling baru di atas
    );
  }

  // --- FUNGSI UNTUK ADMIN ---

  // 1. Mengambil SEMUA transaksi dari SEMUA user
  Future<List<Map<String, dynamic>>> getAllTransactions() async {
    final db = await instance.database;
    // Kita pakai rawQuery untuk menggabungkan (JOIN) 2 tabel
    // Kita perlu nama 'username' dari tabel 'users'
    final res = await db.rawQuery('''
      SELECT t.*, u.username 
      FROM transactions t 
      JOIN users u ON t.user_id = u.id
      ORDER BY t.created_at DESC
    ''');
    return res;
  }

  // 2. Mengupdate status sebuah transaksi
  Future<int> updateTransactionStatus(int transactionId, String newStatus) async {
    final db = await instance.database;
    return db.update(
      'transactions', // Nama tabel
      {'status': newStatus}, // Data yang di-update
      where: 'id = ?', // Di mana ID-nya...
      whereArgs: [transactionId], // ...adalah ID ini
    );
  }

  // 1. Menambah produk baru
  Future<int> insertProduct(String name, String description, double price) async {
    final db = await instance.database;
    return db.insert('products', {
      'name': name,
      'description': description,
      'price': price,
    });
  }

  // 2. Mengupdate produk yang ada
  Future<int> updateProduct(int id, String name, String description, double price) async {
    final db = await instance.database;
    return db.update(
      'products',
      {
        'name': name,
        'description': description,
        'price': price,
      },
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  // 3. Menghapus produk
  Future<int> deleteProduct(int id) async {
    final db = await instance.database;
    return db.delete(
      'products',
      where: 'id = ?',
      whereArgs: [id],
    );
  }
}