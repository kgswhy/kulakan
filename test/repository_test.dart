import 'package:flutter_test/flutter_test.dart';
import 'package:kulakan/data/app_database.dart';
import 'package:kulakan/data/models.dart';
import 'package:kulakan/data/repository.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

void main() {
  sqfliteFfiInit();

  late Database db;
  late Repository repo;
  var now = DateTime(2026, 8, 7, 13, 3);

  setUp(() async {
    db = await AppDatabase.open(databaseFactoryFfi, inMemoryDatabasePath);
    repo = Repository(db, clock: () => now);
  });

  tearDown(() => db.close());

  const address = Address(
    recipient: 'Fajar Kurniawan',
    phone: '0812-3456-7890',
    street: 'Jl. Melati No. 12, RT 02/RW 04',
    city: 'Sukamaju, Bandung, Jawa Barat 40123',
  );

  Future<Product> garam() async =>
      (await repo.products(query: 'Cap Kapal')).single;

  group('auth', () {
    test(
      'register logs in, stores a hashed password, and keeps the session',
      () async {
        final user = await repo.register(' Fajar@Mail.com ', 'rahasia1');
        expect(user.identifier, 'fajar@mail.com');
        expect(user.name, 'fajar');

        final row = (await db.query('users')).single;
        expect(row['password_hash'], isNot('rahasia1'));
        expect((await repo.currentUser())!.id, user.id);
      },
    );

    test('rejects duplicate registration and a wrong password', () async {
      await repo.register('081234567890', 'rahasia1');
      expect(
        () => repo.register('0812-3456-7890', 'x12345'),
        throwsA(isA<AuthException>()),
      );
      await repo.logout();
      expect(await repo.currentUser(), isNull);
      expect(
        () => repo.login('081234567890', 'salah'),
        throwsA(isA<AuthException>()),
      );
      final user = await repo.login('0812 3456 7890', 'rahasia1');
      expect(user.identifier, '081234567890');
    });

    test('validates email or phone identifiers', () {
      expect(Repository.isValidIdentifier('a@b.co'), isTrue);
      expect(Repository.isValidIdentifier('0812-3456-7890'), isTrue);
      expect(Repository.isValidIdentifier('fajar'), isFalse);
      expect(Repository.isValidIdentifier('12345'), isFalse);
    });
  });

  group('catalog', () {
    test(
      'seeds categories and shows the cheapest variant price on products',
      () async {
        final cats = await repo.categories();
        expect(
          cats.where((c) => c.groupName == 'Sembako').map((c) => c.name),
          containsAll(['Beras', 'Minyak', 'Garam', 'Gula']),
        );

        final g = await garam();
        expect(g.price, 2000);
        final variants = await repo.variants(g.id);
        expect(variants.map((v) => v.label), ['100g', '250g', '20pcs x 100g']);
        expect(variants.last.discountPercent, 20);
      },
    );

    test('filters by category', () async {
      final garamCat = (await repo.categories()).firstWhere(
        (c) => c.name == 'Garam',
      );
      final list = await repo.products(categoryId: garamCat.id);
      expect(list.map((p) => p.name), [contains('Cap Kapal')]);
    });
  });

  group('cart and orders', () {
    late User user;
    setUp(() async => user = await repo.register('fajar@mail.com', 'rahasia1'));

    test('adding the same variant twice merges quantities', () async {
      final g = await garam();
      final v = (await repo.variants(g.id)).first;
      await repo.addToCart(user.id, g.id, v.id, 1);
      await repo.addToCart(user.id, g.id, v.id, 2);
      final cart = await repo.cart(user.id);
      expect(cart.single.qty, 3);
      expect(await repo.cartCount(user.id), 3);
    });

    test(
      'changing a line to a variant already in the cart merges them',
      () async {
        final g = await garam();
        final vs = await repo.variants(g.id);
        await repo.addToCart(user.id, g.id, vs[0].id, 1);
        await repo.addToCart(user.id, g.id, vs[1].id, 2);
        final line100 = (await repo.cart(user.id))
            .firstWhere((c) => c.variantId == vs[0].id);
        await repo.changeCartVariant(line100.id, vs[1].id);
        final cart = await repo.cart(user.id);
        expect(cart.single.variantId, vs[1].id);
        expect(cart.single.qty, 3);
      },
    );

    test('qty 0 removes the line', () async {
      final g = await garam();
      final v = (await repo.variants(g.id)).first;
      await repo.addToCart(user.id, g.id, v.id, 1);
      await repo.setCartQty((await repo.cart(user.id)).single.id, 0);
      expect(await repo.cart(user.id), isEmpty);
    });

    test('placing an order snapshots items, removes only bought lines, and notifies', () async {
      final g = await garam();
      final vs = await repo.variants(g.id);
      await repo.addToCart(user.id, g.id, vs[0].id, 1);
      await repo.addToCart(user.id, g.id, vs[1].id, 1);
      final cart = await repo.cart(user.id);
      final bought = cart.firstWhere((c) => c.variantId == vs[0].id);

      final orderId = await repo.placeOrder(user.id, [
        CheckoutLine.fromCart(bought),
      ], address);

      final order = await repo.order(orderId);
      expect(order.code, 'PSN-${orderId.toString().padLeft(6, '0')}');
      expect(order.subtotal, 2000);
      expect(order.shippingFee, 8000);
      expect(order.total, 10000);
      expect(order.paymentMethod, Repository.paymentCod);
      expect(order.address.recipient, 'Fajar Kurniawan');
      expect(order.items.single.variantLabel, '100g');
      expect(order.createdAt, now);

      final remaining = await repo.cart(user.id);
      expect(remaining.single.variantId, vs[1].id);

      final notifs = await repo.notifications(user.id);
      expect(notifs.single.orderId, orderId);
      expect(notifs.single.title, contains('Cap Kapal'));
    });

    test(
      'order snapshot keeps the old price after the variant price changes',
      () async {
        final g = await garam();
        final v = (await repo.variants(g.id)).first;
        final orderId = await repo.placeOrder(user.id, [
          CheckoutLine(
            productId: g.id,
            variantId: v.id,
            qty: 2,
            productName: g.name,
            image: g.image,
            variantLabel: v.label,
            price: v.price,
          ),
        ], address);
        await db.update(
          'product_variants',
          {'price': 9999},
          where: 'id = ?',
          whereArgs: [v.id],
        );
        expect((await repo.order(orderId)).items.single.price, 2000);
      },
    );

    test('orders list newest first and search by product name', () async {
      final products = await repo.products();
      for (final p in products.take(2)) {
        final v = (await repo.variants(p.id)).first;
        await repo.placeOrder(user.id, [
          CheckoutLine(
            productId: p.id,
            variantId: v.id,
            qty: 1,
            productName: p.name,
            image: p.image,
            variantLabel: v.label,
            price: v.price,
          ),
        ], address);
        now = now.add(const Duration(hours: 1));
      }
      final all = await repo.orders(user.id);
      expect(all.first.items.single.name, products[1].name);
      final found = await repo.orders(user.id, query: 'ayam');
      expect(found.single.items.single.name, contains('Ayam'));
    });
  });

  test('address is saved per user and replaced on edit', () async {
    final user = await repo.register('fajar@mail.com', 'rahasia1');
    expect(await repo.address(user.id), isNull);
    await repo.saveAddress(user.id, address);
    await repo.saveAddress(
      user.id,
      const Address(
        recipient: 'Fajar K',
        phone: '0812',
        street: 'Jl. Baru',
        city: 'Bandung',
      ),
    );
    expect((await repo.address(user.id))!.recipient, 'Fajar K');
  });
}
