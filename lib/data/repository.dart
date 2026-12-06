import 'dart:convert';
import 'dart:math';

import 'package:crypto/crypto.dart';
import 'package:sqflite/sqflite.dart';

import 'models.dart';

class AuthException implements Exception {
  const AuthException(this.message);
  final String message;
  @override
  String toString() => message;
}

/// All reads and writes the app does against SQLite.
class Repository {
  Repository(this.db, {DateTime Function()? clock})
    : _clock = clock ?? DateTime.now;

  final Database db;
  final DateTime Function() _clock;

  static const int shippingFeeReguler = 8000;
  static const int serviceFee = 0;
  static const String shippingReguler = 'Reguler';
  static const String paymentCod = 'Bayar di tempat (COD)';

  // ---------- Auth ----------

  static String normalizeIdentifier(String raw) {
    final v = raw.trim();
    return v.contains('@')
        ? v.toLowerCase()
        : v.replaceAll(RegExp(r'[\s-]'), '');
  }

  static bool isValidIdentifier(String raw) {
    final v = normalizeIdentifier(raw);
    final email = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');
    final phone = RegExp(r'^\+?\d{9,15}$');
    return email.hasMatch(v) || phone.hasMatch(v);
  }

  static String _hash(String salt, String password) =>
      sha256.convert(utf8.encode('$salt:$password')).toString();

  static String _newSalt() {
    final r = Random.secure();
    return base64Url.encode(List<int>.generate(16, (_) => r.nextInt(256)));
  }

  Future<User> register(String identifier, String password) async {
    final id = normalizeIdentifier(identifier);
    final existing = await db.query(
      'users',
      where: 'identifier = ?',
      whereArgs: [id],
    );
    if (existing.isNotEmpty) {
      throw const AuthException('Akun dengan nomor/email ini sudah terdaftar.');
    }
    final salt = _newSalt();
    final name = id.contains('@') ? id.split('@').first : id;
    final userId = await db.insert('users', {
      'identifier': id,
      'name': name,
      'password_hash': _hash(salt, password),
      'salt': salt,
      'created_at': _clock().millisecondsSinceEpoch,
    });
    await _setSession(userId);
    return User(id: userId, identifier: id, name: name);
  }

  Future<User> login(String identifier, String password) async {
    final id = normalizeIdentifier(identifier);
    final rows = await db.query(
      'users',
      where: 'identifier = ?',
      whereArgs: [id],
    );
    if (rows.isEmpty ||
        _hash(rows.first['salt'] as String, password) !=
            rows.first['password_hash']) {
      throw const AuthException('Nomor/email atau password salah.');
    }
    final user = User.fromRow(rows.first);
    await _setSession(user.id);
    return user;
  }

  Future<void> _setSession(int userId) => db.insert('session', {
    'id': 1,
    'user_id': userId,
  }, conflictAlgorithm: ConflictAlgorithm.replace);

  Future<User?> currentUser() async {
    final rows = await db.rawQuery(
      'SELECT u.* FROM session s JOIN users u ON u.id = s.user_id WHERE s.id = 1',
    );
    return rows.isEmpty ? null : User.fromRow(rows.first);
  }

  Future<void> logout() => db.delete('session');

  Future<User> updateName(int userId, String name) async {
    await db.update(
      'users',
      {'name': name.trim()},
      where: 'id = ?',
      whereArgs: [userId],
    );
    final rows = await db.query('users', where: 'id = ?', whereArgs: [userId]);
    return User.fromRow(rows.first);
  }

  // ---------- Catalog ----------

  static const _productSelect = '''
    SELECT p.*, v.price AS price, v.original_price AS original_price
    FROM products p
    JOIN product_variants v ON v.id = (
      SELECT id FROM product_variants WHERE product_id = p.id ORDER BY price, sort LIMIT 1
    )''';

  Future<List<Product>> products({String? query, int? categoryId}) async {
    final where = <String>[];
    final args = <Object>[];
    final q = query?.trim() ?? '';
    if (q.isNotEmpty) {
      where.add('p.name LIKE ?');
      args.add('%$q%');
    }
    if (categoryId != null) {
      where.add('p.category_id = ?');
      args.add(categoryId);
    }
    final sql =
        '$_productSelect ${where.isEmpty ? '' : 'WHERE ${where.join(' AND ')}'} '
        'ORDER BY p.id';
    final rows = await db.rawQuery(sql, args);
    return rows.map(Product.fromRow).toList();
  }

  Future<Product> product(int id) async {
    final rows = await db.rawQuery('$_productSelect WHERE p.id = ?', [id]);
    return Product.fromRow(rows.first);
  }

  Future<List<Variant>> variants(int productId) async {
    final rows = await db.query(
      'product_variants',
      where: 'product_id = ?',
      whereArgs: [productId],
      orderBy: 'sort',
    );
    return rows.map(Variant.fromRow).toList();
  }

  Future<List<Review>> reviews(int productId) async {
    final rows = await db.query(
      'reviews',
      where: 'product_id = ?',
      whereArgs: [productId],
      orderBy: 'id',
    );
    return rows.map(Review.fromRow).toList();
  }

  Future<List<Category>> categories() async {
    final rows = await db.query('categories', orderBy: 'sort');
    return rows.map(Category.fromRow).toList();
  }

  // ---------- Cart ----------

  Future<void> addToCart(
    int userId,
    int productId,
    int variantId,
    int qty,
  ) async {
    await db.transaction((txn) async {
      final rows = await txn.query(
        'cart_items',
        where: 'user_id = ? AND variant_id = ?',
        whereArgs: [userId, variantId],
      );
      if (rows.isEmpty) {
        await txn.insert('cart_items', {
          'user_id': userId,
          'product_id': productId,
          'variant_id': variantId,
          'qty': qty,
          'selected': 1,
        });
      } else {
        await txn.update(
          'cart_items',
          {'qty': (rows.first['qty'] as int) + qty, 'selected': 1},
          where: 'id = ?',
          whereArgs: [rows.first['id']],
        );
      }
    });
  }

  Future<List<CartLine>> cart(int userId) async {
    final rows = await db.rawQuery(
      '''
      SELECT c.*, p.name AS product_name, p.image AS image,
             v.label AS variant_label, v.price AS price
      FROM cart_items c
      JOIN products p ON p.id = c.product_id
      JOIN product_variants v ON v.id = c.variant_id
      WHERE c.user_id = ?
      ORDER BY c.id DESC''',
      [userId],
    );
    return rows.map(CartLine.fromRow).toList();
  }

  Future<int> cartCount(int userId) async {
    final rows = await db.rawQuery(
      'SELECT COALESCE(SUM(qty), 0) AS n FROM cart_items WHERE user_id = ?',
      [userId],
    );
    return rows.first['n'] as int;
  }

  Future<void> setCartQty(int cartItemId, int qty) async {
    if (qty <= 0) {
      await db.delete('cart_items', where: 'id = ?', whereArgs: [cartItemId]);
    } else {
      await db.update(
        'cart_items',
        {'qty': qty},
        where: 'id = ?',
        whereArgs: [cartItemId],
      );
    }
  }

  Future<void> setCartSelected(int cartItemId, bool selected) => db.update(
    'cart_items',
    {'selected': selected ? 1 : 0},
    where: 'id = ?',
    whereArgs: [cartItemId],
  );

  Future<void> setAllCartSelected(int userId, bool selected) => db.update(
    'cart_items',
    {'selected': selected ? 1 : 0},
    where: 'user_id = ?',
    whereArgs: [userId],
  );

  /// Switches a cart line to another variant; merges into an existing line for it.
  Future<void> changeCartVariant(int cartItemId, int newVariantId) async {
    await db.transaction((txn) async {
      final line = (await txn.query(
        'cart_items',
        where: 'id = ?',
        whereArgs: [cartItemId],
      )).first;
      if (line['variant_id'] == newVariantId) return;
      final other = await txn.query(
        'cart_items',
        where: 'user_id = ? AND variant_id = ?',
        whereArgs: [line['user_id'], newVariantId],
      );
      if (other.isEmpty) {
        await txn.update(
          'cart_items',
          {'variant_id': newVariantId},
          where: 'id = ?',
          whereArgs: [cartItemId],
        );
      } else {
        await txn.update(
          'cart_items',
          {'qty': (other.first['qty'] as int) + (line['qty'] as int)},
          where: 'id = ?',
          whereArgs: [other.first['id']],
        );
        await txn.delete(
          'cart_items',
          where: 'id = ?',
          whereArgs: [cartItemId],
        );
      }
    });
  }

  // ---------- Address ----------

  Future<Address?> address(int userId) async {
    final rows = await db.query(
      'addresses',
      where: 'user_id = ?',
      whereArgs: [userId],
    );
    return rows.isEmpty ? null : Address.fromRow(rows.first);
  }

  Future<void> saveAddress(int userId, Address a) => db.insert('addresses', {
    'user_id': userId,
    'recipient': a.recipient.trim(),
    'phone': a.phone.trim(),
    'street': a.street.trim(),
    'city': a.city.trim(),
  }, conflictAlgorithm: ConflictAlgorithm.replace);

  // ---------- Orders ----------

  /// Creates the order, removes the bought cart lines and adds a notification,
  /// all in one transaction. Returns the new order id.
  Future<int> placeOrder(
    int userId,
    List<CheckoutLine> lines,
    Address address,
  ) async {
    if (lines.isEmpty) throw ArgumentError('Tidak ada produk untuk dipesan.');
    final subtotal = lines.fold(0, (s, l) => s + l.lineTotal);
    final now = _clock().millisecondsSinceEpoch;
    return db.transaction((txn) async {
      final orderId = await txn.insert('orders', {
        'user_id': userId,
        'subtotal': subtotal,
        'shipping_fee': shippingFeeReguler,
        'service_fee': serviceFee,
        'total': subtotal + shippingFeeReguler + serviceFee,
        'shipping_method': shippingReguler,
        'payment_method': paymentCod,
        'status': 'Selesai',
        'recipient': address.recipient,
        'phone': address.phone,
        'street': address.street,
        'city': address.city,
        'created_at': now,
      });
      for (final l in lines) {
        await txn.insert('order_items', {
          'order_id': orderId,
          'product_id': l.productId,
          'name': l.productName,
          'variant_label': l.variantLabel,
          'price': l.price,
          'qty': l.qty,
          'image': l.image,
        });
        if (l.cartItemId != null) {
          await txn.delete(
            'cart_items',
            where: 'id = ? AND user_id = ?',
            whereArgs: [l.cartItemId, userId],
          );
        }
      }
      await txn.insert('notifications', {
        'user_id': userId,
        'order_id': orderId,
        'title': lines.length == 1
            ? lines.first.productName
            : '${lines.first.productName} dan ${lines.length - 1} produk lain',
        'image': lines.first.image,
        'created_at': now,
      });
      return orderId;
    });
  }

  Future<List<Order>> orders(int userId, {String? query}) async {
    final q = query?.trim() ?? '';
    final rows = await db.rawQuery(
      q.isEmpty
          ? 'SELECT * FROM orders WHERE user_id = ? ORDER BY created_at DESC, id DESC'
          : 'SELECT * FROM orders WHERE user_id = ? AND id IN '
                '(SELECT order_id FROM order_items WHERE name LIKE ?) '
                'ORDER BY created_at DESC, id DESC',
      q.isEmpty ? [userId] : [userId, '%$q%'],
    );
    final result = <Order>[];
    for (final r in rows) {
      result.add(await _orderFromRow(r));
    }
    return result;
  }

  Future<Order> order(int orderId) async {
    final rows = await db.query(
      'orders',
      where: 'id = ?',
      whereArgs: [orderId],
    );
    return _orderFromRow(rows.first);
  }

  Future<Order> _orderFromRow(Map<String, Object?> r) async {
    final items = await db.query(
      'order_items',
      where: 'order_id = ?',
      whereArgs: [r['id']],
      orderBy: 'id',
    );
    return Order(
      id: r['id'] as int,
      subtotal: r['subtotal'] as int,
      shippingFee: r['shipping_fee'] as int,
      serviceFee: r['service_fee'] as int,
      total: r['total'] as int,
      shippingMethod: r['shipping_method'] as String,
      paymentMethod: r['payment_method'] as String,
      status: r['status'] as String,
      address: Address.fromRow(r),
      createdAt: DateTime.fromMillisecondsSinceEpoch(r['created_at'] as int),
      items: items.map(OrderItem.fromRow).toList(),
    );
  }

  Future<List<AppNotification>> notifications(int userId) async {
    final rows = await db.query(
      'notifications',
      where: 'user_id = ?',
      whereArgs: [userId],
      orderBy: 'created_at DESC, id DESC',
    );
    return rows.map(AppNotification.fromRow).toList();
  }
}
