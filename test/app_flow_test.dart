import 'package:flutter_test/flutter_test.dart';
import 'package:kulakan/app_state.dart';
import 'package:kulakan/data/app_database.dart';
import 'package:kulakan/data/repository.dart';
import 'package:kulakan/main.dart';
import 'package:kulakan/screens/checkout_screen.dart';
import 'package:kulakan/screens/notifikasi_tab.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

void main() {
  sqfliteFfiInit();

  late Database db;
  late AppState state;

  setUp(() async {
    db = await AppDatabase.open(
      databaseFactoryFfiNoIsolate,
      inMemoryDatabasePath,
    );
    state = AppState(Repository(db));
    await state.restoreSession();
  });

  tearDown(() => db.close());

  /// Lets real DB futures finish, then pumps until no spinner is left.
  Future<void> settle(WidgetTester tester) async {
    for (var i = 0; i < 50; i++) {
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 20)),
      );
      await tester.pump(const Duration(milliseconds: 100));
      if (find.byType(CircularProgressIndicator).evaluate().isEmpty) break;
    }
    await tester.pumpAndSettle();
  }

  Future<void> startApp(WidgetTester tester) async {
    tester.view.physicalSize = const Size(412 * 3, 917 * 3);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(KulakanApp(state: state));
    await settle(tester);
  }

  testWidgets('login validates input and shows a wrong-password error', (
    tester,
  ) async {
    await startApp(tester);
    // As in the Figma flow, the app opens on Daftar, which links to Masuk.
    expect(find.text('Daftar'), findsWidgets);
    await tester.tap(find.text('sudah punya akun?'));
    await tester.pumpAndSettle();
    expect(find.text('Masuk'), findsWidgets);

    await tester.tap(find.widgetWithText(FilledButton, 'Masuk'));
    await tester.pump();
    expect(find.text('Isi nomor HP atau email.'), findsOneWidget);

    await tester.enterText(find.byType(TextFormField).at(0), 'nobody@mail.com');
    await tester.enterText(find.byType(TextFormField).at(1), 'salah123');
    await tester.tap(find.widgetWithText(FilledButton, 'Masuk'));
    await settle(tester);
    expect(find.text('Nomor/email atau password salah.'), findsOneWidget);
  });

  testWidgets(
    'register, add to cart, checkout with COD, and see it in Transaksi',
    (tester) async {
      await startApp(tester);

      // Daftar (first screen)
      expect(find.text('sudah punya akun?'), findsOneWidget);
      await tester.enterText(
        find.byType(TextFormField).at(0),
        'fajar@mail.com',
      );
      await tester.enterText(find.byType(TextFormField).at(1), 'rahasia1');
      await tester.enterText(find.byType(TextFormField).at(2), 'beda123');
      await tester.tap(find.widgetWithText(FilledButton, 'Daftar'));
      await tester.pump();
      expect(find.text('Password tidak sama.'), findsOneWidget);
      await tester.enterText(find.byType(TextFormField).at(2), 'rahasia1');
      await tester.tap(find.widgetWithText(FilledButton, 'Daftar'));
      await settle(tester);

      // Beranda
      expect(find.text('Beranda'), findsOneWidget);
      expect(find.textContaining('Ayam Potong Broiler'), findsOneWidget);

      // Detail garam -> keranjang
      final garam = find.textContaining('Cap Kapal');
      await tester.scrollUntilVisible(
        garam,
        200,
        scrollable: find.byType(Scrollable).last,
      );
      await tester.tap(garam);
      await settle(tester);
      expect(find.text('Bebas pengembalian'), findsOneWidget);
      await tester.tap(find.byIcon(Icons.add_shopping_cart));
      await settle(tester);
      expect(state.cartCount, 1);
      expect(find.textContaining('Ditambahkan ke keranjang'), findsOneWidget);

      // Keranjang
      await tester.pageBack();
      await settle(tester);
      await tester.tap(find.byTooltip('Keranjang'));
      await settle(tester);
      expect(find.text('Keranjang Saya'), findsOneWidget);
      expect(find.text('Beli (1)'), findsOneWidget);
      await tester.tap(find.text('Beli (1)'));
      await settle(tester);

      // Checkout: no address yet
      expect(find.text('Checkout'), findsOneWidget);
      expect(find.text('Isi alamat dulu'), findsOneWidget);
      await tester.tap(find.text('Tambah alamat pengiriman'));
      await tester.pumpAndSettle();
      final sheet = find.byType(AddressForm);
      expect(sheet, findsOneWidget);
      final fields = find.descendant(
        of: sheet,
        matching: find.byType(TextFormField),
      );
      await tester.enterText(fields.at(0), 'Fajar Kurniawan');
      await tester.enterText(fields.at(1), '0812-3456-7890');
      await tester.enterText(fields.at(2), 'Jl. Melati No. 12, RT 02/RW 04');
      await tester.enterText(
        fields.at(3),
        'Sukamaju, Bandung, Jawa Barat 40123',
      );
      await tester.tap(find.text('Simpan alamat'));
      await settle(tester);
      expect(find.textContaining('Fajar Kurniawan'), findsOneWidget);
      expect(find.text('Rp10.000'), findsWidgets);

      await tester.tap(find.text('Buat pesanan'));
      await settle(tester);

      // Pesanan selesai
      expect(find.text('Pesanan selesai!'), findsOneWidget);
      expect(find.text('PSN-000001'), findsOneWidget);
      expect(state.cartCount, 0);

      await tester.tap(find.text('Lihat transaksi'));
      await settle(tester);
      expect(find.text('Hari ini'), findsOneWidget);
      expect(find.textContaining('Cap Kapal'), findsWidgets);

      // Notifikasi
      await tester.tap(find.text('Notifikasi'));
      await settle(tester);
      expect(
        find.descendant(
          of: find.byType(NotifikasiTab),
          matching: find.textContaining('Cap Kapal'),
        ),
        findsOneWidget,
      );
    },
  );
}
