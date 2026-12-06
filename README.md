# Kulakan

Aplikasi belanja grosir (Flutter + SQLite lokal), dibangun dari mockup "Aplikasi kulakan".

## Layar

Masuk, Daftar, Beranda, Katalog, Detail produk, Keranjang, Checkout, Pesanan selesai,
Transaksi (+ detail), Notifikasi, Profil, Pengaturan akun.

Masih "segera hadir": chat, lupa kata sandi, Aktivitas, Favorit. Pengiriman hanya Reguler
(Rp8.000) dan pembayaran hanya COD.

## Data

SQLite via `sqflite`, file `kulakan.db` di folder database aplikasi. Skema dan data contoh
ada di `lib/data/app_database.dart`; semua query di `lib/data/repository.dart`.

- Password disimpan sebagai SHA-256 + salt acak per user.
- Harga dalam rupiah (`int`). Tiap varian punya harga sendiri; kartu produk memakai varian termurah.
- `order_items` menyimpan salinan nama, varian dan harga saat pesanan dibuat.
- Buat pesanan = satu transaksi: insert order + item, hapus baris keranjang yang dibeli, insert notifikasi.

## Menjalankan

Panduan lengkap (install APK di HP dan setup laptop baru): [SETUP.md](SETUP.md).

```bash
flutter pub get
flutter test
flutter run            # HP Android terhubung (USB debugging) atau emulator
flutter build apk --debug
```
