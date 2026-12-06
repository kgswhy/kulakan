import 'package:sqflite/sqflite.dart';

/// Opens the Kulakan SQLite database and creates + seeds it on first run.
class AppDatabase {
  static const int version = 1;

  static Future<Database> open(DatabaseFactory factory, String path) {
    return factory.openDatabase(
      path,
      options: OpenDatabaseOptions(
        version: version,
        onConfigure: (db) => db.execute('PRAGMA foreign_keys = ON'),
        onCreate: (db, _) async {
          final batch = db.batch();
          for (final sql in _schema) {
            batch.execute(sql);
          }
          await batch.commit(noResult: true);
          await _seed(db);
        },
      ),
    );
  }

  static const _schema = [
    '''CREATE TABLE users (
      id INTEGER PRIMARY KEY AUTOINCREMENT,
      identifier TEXT NOT NULL UNIQUE,
      name TEXT NOT NULL,
      password_hash TEXT NOT NULL,
      salt TEXT NOT NULL,
      created_at INTEGER NOT NULL
    )''',
    '''CREATE TABLE session (
      id INTEGER PRIMARY KEY CHECK (id = 1),
      user_id INTEGER NOT NULL REFERENCES users(id) ON DELETE CASCADE
    )''',
    '''CREATE TABLE categories (
      id INTEGER PRIMARY KEY AUTOINCREMENT,
      group_name TEXT NOT NULL,
      name TEXT NOT NULL,
      sort INTEGER NOT NULL
    )''',
    '''CREATE TABLE products (
      id INTEGER PRIMARY KEY AUTOINCREMENT,
      category_id INTEGER NOT NULL REFERENCES categories(id),
      name TEXT NOT NULL,
      image TEXT,
      rating REAL NOT NULL DEFAULT 0,
      sold INTEGER NOT NULL DEFAULT 0,
      free_shipping INTEGER NOT NULL DEFAULT 0,
      description TEXT NOT NULL DEFAULT ''
    )''',
    '''CREATE TABLE product_variants (
      id INTEGER PRIMARY KEY AUTOINCREMENT,
      product_id INTEGER NOT NULL REFERENCES products(id) ON DELETE CASCADE,
      label TEXT NOT NULL,
      price INTEGER NOT NULL,
      original_price INTEGER,
      sort INTEGER NOT NULL
    )''',
    '''CREATE TABLE reviews (
      id INTEGER PRIMARY KEY AUTOINCREMENT,
      product_id INTEGER NOT NULL REFERENCES products(id) ON DELETE CASCADE,
      user_name TEXT NOT NULL,
      rating INTEGER NOT NULL,
      body TEXT NOT NULL
    )''',
    '''CREATE TABLE cart_items (
      id INTEGER PRIMARY KEY AUTOINCREMENT,
      user_id INTEGER NOT NULL REFERENCES users(id) ON DELETE CASCADE,
      product_id INTEGER NOT NULL REFERENCES products(id),
      variant_id INTEGER NOT NULL REFERENCES product_variants(id),
      qty INTEGER NOT NULL CHECK (qty > 0),
      selected INTEGER NOT NULL DEFAULT 1,
      UNIQUE (user_id, variant_id)
    )''',
    '''CREATE TABLE addresses (
      user_id INTEGER PRIMARY KEY REFERENCES users(id) ON DELETE CASCADE,
      recipient TEXT NOT NULL,
      phone TEXT NOT NULL,
      street TEXT NOT NULL,
      city TEXT NOT NULL
    )''',
    '''CREATE TABLE orders (
      id INTEGER PRIMARY KEY AUTOINCREMENT,
      user_id INTEGER NOT NULL REFERENCES users(id) ON DELETE CASCADE,
      subtotal INTEGER NOT NULL,
      shipping_fee INTEGER NOT NULL,
      service_fee INTEGER NOT NULL,
      total INTEGER NOT NULL,
      shipping_method TEXT NOT NULL,
      payment_method TEXT NOT NULL,
      status TEXT NOT NULL,
      recipient TEXT NOT NULL,
      phone TEXT NOT NULL,
      street TEXT NOT NULL,
      city TEXT NOT NULL,
      created_at INTEGER NOT NULL
    )''',
    '''CREATE TABLE order_items (
      id INTEGER PRIMARY KEY AUTOINCREMENT,
      order_id INTEGER NOT NULL REFERENCES orders(id) ON DELETE CASCADE,
      product_id INTEGER NOT NULL,
      name TEXT NOT NULL,
      variant_label TEXT NOT NULL,
      price INTEGER NOT NULL,
      qty INTEGER NOT NULL,
      image TEXT
    )''',
    '''CREATE TABLE notifications (
      id INTEGER PRIMARY KEY AUTOINCREMENT,
      user_id INTEGER NOT NULL REFERENCES users(id) ON DELETE CASCADE,
      order_id INTEGER REFERENCES orders(id) ON DELETE CASCADE,
      title TEXT NOT NULL,
      image TEXT,
      created_at INTEGER NOT NULL
    )''',
    'CREATE INDEX idx_orders_user ON orders(user_id, created_at)',
    'CREATE INDEX idx_notifications_user ON notifications(user_id, created_at)',
  ];

  static const _categories = {
    'Sembako': [
      'Beras', 'Minyak', 'Daging', 'Telur', 'Susu', //
      'Bawang', 'Gas', 'Garam', 'Gula',
    ],
    'Rumah Tangga': [
      'Sabun Mandi', 'Deterjen', 'Sabun Cuci piring', 'Popok', //
      'Sabun Pembersih', 'Sampo',
    ],
    'Lainnya': ['Rokok'],
  };

  static Future<void> _seed(Database db) async {
    final categoryIds = <String, int>{};
    var sort = 0;
    for (final entry in _categories.entries) {
      for (final name in entry.value) {
        categoryIds[name] = await db.insert('categories', {
          'group_name': entry.key,
          'name': name,
          'sort': sort++,
        });
      }
    }

    for (final p in _products) {
      final productId = await db.insert('products', {
        'category_id': categoryIds[p.category]!,
        'name': p.name,
        'image': p.image,
        'rating': p.rating,
        'sold': p.sold,
        'free_shipping': p.freeShipping ? 1 : 0,
        'description': p.description,
      });
      for (var i = 0; i < p.variants.length; i++) {
        final v = p.variants[i];
        await db.insert('product_variants', {
          'product_id': productId,
          'label': v.$1,
          'price': v.$2,
          'original_price': v.$3,
          'sort': i,
        });
      }
      for (final r in p.reviews) {
        await db.insert('reviews', {
          'product_id': productId,
          'user_name': r.$1,
          'rating': r.$2,
          'body': r.$3,
        });
      }
    }
  }

  static const _products = [
    _SeedProduct(
      category: 'Daging',
      name: 'Ayam Potong Broiler 1 Ekor, Beli potong atau kilogram',
      image: 'assets/images/ayam.png',
      rating: 4.7,
      sold: 126,
      freeShipping: true,
      description:
          'Ayam broiler segar, dikirim dalam keadaan bersih. '
          'Bisa beli utuh 1 ekor atau per kilogram, gratis potong.',
      variants: [('1 Ekor', 32000, 40000), ('1 Kg', 38000, null)],
      reviews: [('rina_k', 5, 'Ayamnya segar, dipotong rapi sesuai pesanan.')],
    ),
    _SeedProduct(
      category: 'Rokok',
      name: 'Rokok 76 Apel Satu Slop',
      image: 'assets/images/rokok76.png',
      rating: 4.8,
      sold: 54,
      description: 'Satu slop isi 10 bungkus. Khusus pembeli 21 tahun ke atas.',
      variants: [('1 Slop', 245000, null)],
    ),
    _SeedProduct(
      category: 'Garam',
      name: 'Garam halus beryodium dan anti caking Cap Kapal',
      image: 'assets/images/garam_detail.png',
      rating: 4.6,
      sold: 312,
      description:
          'Garam konsumsi beryodium Cap Kapal, anti caking, '
          'tersedia kemasan 100gr dan 250gr.',
      variants: [
        ('100g', 2000, null),
        ('250g', 4500, null),
        ('20pcs x 100g', 32000, 40000),
      ],
      reviews: [
        (
          'agusssss',
          5,
          'Barang sesuai, tidak ada yang pecah, pengiriman cepat.',
        ),
        ('yank wes yank', 5, 'Kemasan rapi dan sampai dengan aman.'),
      ],
    ),
    _SeedProduct(
      category: 'Minyak',
      name: 'Minyak Goreng SunCo',
      image: 'assets/images/sunco.png',
      rating: 4.9,
      sold: 870,
      freeShipping: true,
      description: 'Minyak goreng jernih, tidak mudah beku.',
      variants: [('1 Liter', 21000, null), ('2 Liter', 40000, 42000)],
    ),
    _SeedProduct(
      category: 'Beras',
      name: 'Beras Premium Pulen',
      rating: 4.8,
      sold: 430,
      description: 'Beras premium pulen, bersih tanpa kutu.',
      variants: [('5 Kg', 72000, null), ('10 Kg', 140000, null)],
    ),
    _SeedProduct(
      category: 'Telur',
      name: 'Telur Ayam Negeri',
      rating: 4.7,
      sold: 289,
      description: 'Telur ayam negeri segar dari peternak lokal.',
      variants: [('1 Kg', 28000, null), ('1 Tray (30 butir)', 52000, null)],
    ),
    _SeedProduct(
      category: 'Gula',
      name: 'Gula Pasir Putih 1 Kg',
      rating: 4.6,
      sold: 512,
      description: 'Gula pasir putih kristal, kemasan 1 kg.',
      variants: [('1 Kg', 17500, null)],
    ),
    _SeedProduct(
      category: 'Deterjen',
      name: 'Deterjen Bubuk 800g',
      rating: 4.5,
      sold: 198,
      description: 'Deterjen bubuk untuk cuci tangan dan mesin.',
      variants: [('800g', 21000, null)],
    ),
    _SeedProduct(
      category: 'Sabun Mandi',
      name: 'Sabun Mandi Batang isi 4',
      rating: 4.6,
      sold: 143,
      description: 'Sabun mandi batang wangi segar, isi 4.',
      variants: [('Isi 4', 14000, null)],
    ),
    _SeedProduct(
      category: 'Sampo',
      name: 'Sampo Sachet isi 12',
      rating: 4.4,
      sold: 97,
      description: 'Sampo sachet praktis, isi 12.',
      variants: [('Isi 12', 12000, null)],
    ),
  ];
}

class _SeedProduct {
  const _SeedProduct({
    required this.category,
    required this.name,
    this.image,
    required this.rating,
    required this.sold,
    this.freeShipping = false,
    required this.description,
    required this.variants,
    this.reviews = const [],
  });

  final String category;
  final String name;
  final String? image;
  final double rating;
  final int sold;
  final bool freeShipping;
  final String description;

  /// (label, price, originalPrice)
  final List<(String, int, int?)> variants;

  /// (userName, rating, body)
  final List<(String, int, String)> reviews;
}
