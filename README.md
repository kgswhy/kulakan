# Kulakan

Kulakan adalah aplikasi Android untuk belanja kebutuhan grosir: sembako, kebutuhan rumah tangga, dan lainnya.
Aplikasi ini dibuat dengan **Flutter** (bahasa **Dart**) dan menyimpan datanya di **SQLite** di dalam HP.
Tampilannya mengikuti mockup Figma "Aplikasi kulakan".

Panduan ini ditulis langkah demi langkah. Ikuti urutannya dan jangan lompat-lompat.

**Daftar isi**

1. [Mau langsung coba di HP? (paling gampang)](#1-mau-langsung-coba-di-hp-paling-gampang)
2. [Cara pakai aplikasinya](#2-cara-pakai-aplikasinya)
3. [Mau buka kodenya di laptop?](#3-mau-buka-kodenya-di-laptop)
4. [Menjalankan aplikasi dari laptop](#4-menjalankan-aplikasi-dari-laptop)
5. [Membuat file APK sendiri](#5-membuat-file-apk-sendiri)
6. [Isi folder proyek](#6-isi-folder-proyek)
7. [Kalau ada error](#7-kalau-ada-error)
8. [Catatan teknis (untuk guru / penilai)](#8-catatan-teknis-untuk-guru--penilai)

---

## Kamus kecil

Beberapa istilah yang akan sering muncul:

| Istilah | Artinya |
|---|---|
| **APK** | File installer aplikasi Android, seperti file `.exe` di Windows. |
| **Terminal** | Jendela untuk mengetik perintah. Di Windows namanya **PowerShell**, di Mac namanya **Terminal**. |
| **Perintah** | Tulisan di dalam kotak abu-abu, misalnya `flutter doctor`. Ketik (atau copy-paste) ke Terminal, lalu tekan **Enter**. |
| **Folder proyek** | Folder `kulakan` yang berisi semua kode aplikasi ini. |
| **Flutter** | Alat untuk membuat aplikasi HP. Kode aplikasi ini ditulis dengan Flutter. |
| **Android Studio** | Program dari Google untuk membuat aplikasi Android. Di proyek ini kita butuh perlengkapan Android di dalamnya. |
| **Emulator** | HP Android "pura-pura" yang berjalan di dalam laptop. |

---

## 1. Mau langsung coba di HP? (paling gampang)

Cara ini **tidak butuh laptop**. Kamu cukup install file APK yang sudah jadi.

**Syarat HP:** Android versi 7.0 atau lebih baru. Cara ceknya: Setelan → Tentang ponsel → Versi Android.

**Langkah-langkah:**

1. Buka halaman ini di HP: **<https://github.com/kgswhy/kulakan/releases/tag/v1.0.0>**
   - Repo ini *private*. Kamu harus login GitHub dengan akun yang sudah diberi akses oleh pemilik repo.
   - Kalau susah login di HP, unduh file-nya di laptop dulu. Setelah itu kirim ke HP lewat WhatsApp, Google Drive, atau kabel USB.
2. Di bagian **Assets**, tekan **`Kulakan-v1.0.0.apk`** (ukurannya ±32 MB) untuk mengunduh.
3. Setelah selesai, buka file yang terunduh. Caranya tekan notifikasi unduhan, atau buka aplikasi **File** → **Download**.
4. Kalau muncul tulisan **"Demi keamanan, ponsel Anda tidak diizinkan menginstal aplikasi dari sumber ini"**:
   1. Tekan **Setelan**.
   2. Nyalakan **Izinkan dari sumber ini**.
   3. Tekan tombol kembali.
5. Tekan **Instal**.
6. Kalau muncul peringatan **Play Protect** ("aplikasi tidak dikenal"), tekan **Detail lainnya**, lalu **Tetap instal**.
   Ini wajar, karena aplikasi ini tidak diunduh dari Play Store.
7. Selesai! Buka aplikasi **Kulakan** dari layar HP.

---

## 2. Cara pakai aplikasinya

1. **Daftar.** Layar pertama adalah **Daftar**.
   1. Isi **nomor HP atau email**.
   2. Isi **password** (minimal 6 karakter) dan ulangi di kolom **konfirmasi password**.
   3. Tekan **Daftar**.
   - Kalau sudah pernah daftar, tekan **sudah punya akun?** untuk **Masuk**.
2. **Beranda.** Di sini ada banner promo dan daftar produk. Tekan produk untuk melihat detailnya.
3. **Katalog.** Berisi produk per kategori (Beras, Minyak, Garam, dan lain-lain).
4. **Detail produk:**
   - Tombol hijau tosca di kiri bawah (ikon keranjang) = **masukkan ke keranjang**.
   - Tombol **Beli** = langsung ke halaman **Checkout**.
5. **Keranjang.** Ikon troli di kanan atas. Di sini kamu bisa:
   - mengganti varian (misalnya 100g / 250g),
   - menambah atau mengurangi jumlah,
   - mencentang barang yang mau dibeli, lalu tekan **Beli**.
6. **Checkout:**
   1. Isi **alamat pengiriman**.
   2. Pengiriman memakai **Reguler** (Rp8.000), pembayaran **Bayar di tempat (COD)**.
   3. Tekan **Buat pesanan**.
7. **Transaksi**, **Notifikasi**, **Profil.** Bisa dibuka dari menu bawah. Ganti nama atau keluar akun ada di **Profil → Pengaturan akun**.

**Penting diketahui:**

- Semua data (akun, keranjang, pesanan) disimpan **di HP itu sendiri**, tidak di internet. Akun yang dibuat di HP A tidak ada di HP B.
- Kalau aplikasi dihapus, semua akun dan pesanan ikut hilang.
- Fitur **chat**, **lupa kata sandi**, **Aktivitas**, dan **Favorit** belum ada. Kalau ditekan, muncul tulisan "segera hadir".

---

## 3. Mau buka kodenya di laptop?

Bagian ini untuk yang mau **melihat, mengubah, atau mem-build ulang** aplikasinya.
Install dilakukan **sekali saja**. Waktunya sekitar 1–2 jam, tergantung kecepatan internet.

**Siapkan dulu:**

- Laptop **Windows 10/11** atau **Mac**.
- **Ruang kosong minimal 15 GB** di disk. Cara cek di Windows: buka *This PC*. Di Mac: Apple → *About This Mac* → *Storage*.
- Internet yang lancar (total unduhan sekitar 3–5 GB).

> **Versi harus sama persis** dengan tabel di bawah. Kalau versinya beda, bisa muncul error yang membingungkan.
>
> | Yang di-install | Versi |
> |---|---|
> | Flutter | **3.50.1** |
> | Java (JDK) | **17** |
> | Android SDK Platform | **36** (Android 16) |
> | Android SDK Build-Tools | **36.0.0** |
> | Android NDK | **28.2.13676358** |

### Langkah 1. Install Git

Git dipakai untuk mengambil kode dari GitHub.

- **Windows:**
  1. Unduh dari <https://git-scm.com/download/win>.
  2. Buka file installer-nya.
  3. Tekan **Next** terus sampai **Install** (pilihan bawaan sudah benar).
- **Mac:**
  1. Buka **Terminal**: tekan `Cmd + Spasi`, ketik `Terminal`, lalu Enter.
  2. Ketik perintah ini, lalu Enter:

     ```bash
     xcode-select --install
     ```

  3. Tekan **Install** di jendela yang muncul.

**Cek berhasil atau tidak.** Buka Terminal/PowerShell baru, lalu ketik:

```bash
git --version
```

Kalau muncul tulisan seperti `git version 2.xx`, berarti berhasil.

> **Cara buka PowerShell di Windows:** tekan tombol **Windows**, ketik `PowerShell`, lalu Enter.

### Langkah 2. Ambil kode dari GitHub

1. Minta pemilik repo menambahkan akun GitHub kamu sebagai *collaborator*, karena repo ini private.
   Pemilik repo bisa melakukannya di GitHub → repo `kulakan` → **Settings** → **Collaborators** → **Add people**.
2. Install **GitHub CLI** dari <https://cli.github.com>. Installer-nya juga cukup tekan Next sampai selesai.
3. Buka Terminal/PowerShell **baru**, lalu login:

   ```bash
   gh auth login
   ```

   Pilih dengan tombol panah dan Enter:
   1. `GitHub.com`
   2. `HTTPS`
   3. `Y`
   4. `Login with a web browser`

   Setelah itu, copy kode yang muncul, tekan Enter, dan login di browser.
4. Ambil kodenya:

   ```bash
   gh repo clone kgswhy/kulakan
   ```

5. Masuk ke folder proyek:

   ```bash
   cd kulakan
   ```

6. Pindah ke versi terbaru yang sudah disamakan dengan Figma:

   ```bash
   git switch fix/sesuai-figma
   ```

   > Kalau muncul error karena branch ini sudah tidak ada (sudah digabung ke `main`), lewati langkah ini.

Sekarang kode aplikasi sudah ada di laptop, di folder `kulakan`.

### Langkah 3. Install Java (JDK 17)

1. Buka <https://adoptium.net/temurin/releases/?version=17>.
2. Pilih sistem operasi dan unduh:
   - **Windows:** pilih file **`.msi`**. Saat install, pada pilihan **Set JAVA_HOME variable**, klik ikonnya lalu pilih **Will be installed on local hard drive**.
   - **Mac:** pilih file **`.pkg`**.
     - Mac M1/M2/M3/M4 → pilih **aarch64**.
     - Mac Intel → pilih **x64**.
3. Install seperti biasa.
4. Tutup semua Terminal/PowerShell, lalu buka yang baru dan ketik:

   ```bash
   java -version
   ```

   Harus muncul angka **17** (misalnya `openjdk version "17.0.13"`).

### Langkah 4. Install Flutter 3.50.1

1. Buka panduan resmi <https://docs.flutter.dev/get-started/install>, pilih sistem operasi kamu, lalu pilih **Android**.
2. Unduh SDK Flutter (file `.zip`), lalu **ekstrak** ke folder yang namanya **tidak ada spasi**:
   - **Windows:** ekstrak ke `C:\src\flutter`. Buat folder `src` dulu di `C:\`.
   - **Mac:** ekstrak ke folder `development` di folder Home kamu, jadi `~/development/flutter`.
3. Daftarkan Flutter supaya bisa dipanggil dari Terminal (namanya "menambahkan ke PATH"):

   **Windows:**
   1. Tekan tombol Windows, ketik `environment`, lalu pilih **Edit the system environment variables**.
   2. Klik **Environment Variables...**.
   3. Di bagian atas (*User variables*), pilih **Path**, lalu klik **Edit...**.
   4. Klik **New**, ketik `C:\src\flutter\bin`, lalu klik **OK** di semua jendela.

   **Mac:**
   1. Buka Terminal.
   2. Jalankan perintah ini:

      ```bash
      echo 'export PATH="$HOME/development/flutter/bin:$PATH"' >> ~/.zshrc
      ```

4. **Tutup Terminal/PowerShell, lalu buka yang baru.** Langkah ini wajib.
5. Cek versi Flutter:

   ```bash
   flutter --version
   ```

   Harus tertulis **Flutter 3.50.1**. Kalau angkanya beda, ubah ke versi yang benar.

   Windows:

   ```bash
   git -C C:\src\flutter checkout 3.50.1
   ```

   Mac:

   ```bash
   git -C ~/development/flutter checkout 3.50.1
   ```

   Setelah itu jalankan `flutter --version` sekali lagi.

### Langkah 5. Install Android Studio dan perlengkapannya

1. Unduh **Android Studio** dari <https://developer.android.com/studio>, lalu install.
2. Buka Android Studio. Ikuti *Setup Wizard*: pilih **Standard**, lalu tekan **Next**/**Finish** sampai unduhan selesai.
3. Di layar awal Android Studio, klik **More Actions** (atau titik tiga **⋮**), lalu pilih **SDK Manager**.
4. Tab **SDK Platforms**: centang **Android 16.0 ("Baklava") / API 36**.
5. Tab **SDK Tools**:
   1. Centang **Show Package Details** di kanan bawah.
   2. Centang komponen berikut:
      - Di bawah **Android SDK Build-Tools**: centang **36.0.0**.
      - Di bawah **NDK (Side by side)**: centang **28.2.13676358**.
      - **Android SDK Command-line Tools (latest)**.
      - **Android SDK Platform-Tools**.
6. Klik **Apply**, lalu **OK**, dan tunggu sampai semua unduhan selesai.
7. (Opsional, supaya enak edit kode) Buka **Plugins**, cari **Flutter**, lalu klik **Install**. Plugin Dart ikut terpasang.

### Langkah 6. Hubungkan semuanya

Buka Terminal/PowerShell, lalu jalankan:

1. Setujui lisensi Android. Akan muncul beberapa pertanyaan: ketik `y` lalu Enter untuk setiap pertanyaan.

   ```bash
   flutter doctor --android-licenses
   ```

2. Cek apakah semua sudah siap:

   ```bash
   flutter doctor
   ```

   Yang **wajib** ada tanda centang hijau `[✓]`:
   - **Flutter**
   - **Android toolchain**
   - **Android Studio**

   Tanda silang `[✗]` di **Chrome**, **Visual Studio**, atau **Xcode** **boleh diabaikan**, karena kita hanya membuat aplikasi Android.

Kalau **Android toolchain** masih error karena versi Java, arahkan Flutter ke Java 17.

- **Windows.** Sesuaikan angka versinya dengan nama folder di `C:\Program Files\Eclipse Adoptium\`:

  ```bash
  flutter config --jdk-dir "C:\Program Files\Eclipse Adoptium\jdk-17.0.13.11-hotspot"
  ```

- **Mac:**

  ```bash
  flutter config --jdk-dir "/Library/Java/JavaVirtualMachines/temurin-17.jdk/Contents/Home"
  ```

Setelah itu jalankan `flutter doctor` lagi.

---

## 4. Menjalankan aplikasi dari laptop

Semua perintah di bawah dijalankan **di dalam folder proyek** `kulakan`.
Kalau Terminal baru dibuka, masuk dulu ke foldernya. Contoh, kalau folder `kulakan` ada di folder Home:

```bash
cd kulakan
```

**1) Unduh library yang dipakai aplikasi.** Cukup sekali, atau setiap kali ada perubahan di `pubspec.yaml`.

```bash
flutter pub get
```

**2) Jalankan test.** Gunanya untuk mengecek semua fitur masih berjalan benar.

```bash
flutter test
```

Kalau berhasil, di akhir muncul **`All tests passed!`**.

**3) Siapkan HP atau emulator.**

**Pilihan A: pakai HP sungguhan (lebih ringan, disarankan).**

1. Di HP, buka **Setelan → Tentang ponsel**, lalu ketuk **Nomor build** 7 kali sampai muncul "Anda sekarang adalah developer".
   Di beberapa HP letaknya di *Setelan → Tentang ponsel → Informasi perangkat lunak*.
2. Buka **Setelan → Sistem → Opsi pengembang**, lalu nyalakan **USB debugging**.
3. Colok HP ke laptop dengan **kabel data**. Kabel yang hanya untuk charge tidak bisa dipakai.
4. Di HP muncul pertanyaan **"Izinkan USB debugging?"**. Tekan **Izinkan**.
5. Cek apakah HP sudah terbaca:

   ```bash
   flutter devices
   ```

   Nama HP kamu harus muncul di daftar.

**Pilihan B: pakai emulator.**

1. Di Android Studio, klik **More Actions → Virtual Device Manager**.
2. Klik **Create Device** (atau tombol **+**).
3. Pilih **Pixel 7**, lalu **Next**.
4. Pilih system image **API 36**. Kalau ada tombol unduh, unduh dulu. Lalu klik **Next → Finish**.
5. Klik tombol ▶ untuk menyalakan emulator, lalu tunggu sampai muncul layar HP.

**4) Jalankan aplikasinya.**

```bash
flutter run
```

Pertama kali bisa lama, sekitar 5–15 menit, karena laptop mengunduh perlengkapan build. Tunggu saja.
Setelah aplikasi terbuka di HP/emulator, kamu bisa mengedit kode lalu menekan tombol ini di Terminal:

| Tombol | Fungsi |
|---|---|
| `r` | *Hot reload*: perubahan kode langsung tampil tanpa menutup aplikasi |
| `R` | Restart aplikasi |
| `q` | Berhenti |

---

## 5. Membuat file APK sendiri

1. Jalankan perintah ini:

   ```bash
   flutter build apk --release
   ```

2. Tunggu sampai muncul tulisan `✓ Built build/app/outputs/flutter-apk/app-release.apk`.
3. File APK-nya ada di folder proyek: **`build/app/outputs/flutter-apk/app-release.apk`**.
4. Kirim file itu ke HP, lalu install seperti di [bagian 1](#1-mau-langsung-coba-di-hp-paling-gampang).

Kalau HP sedang tercolok ke laptop, aplikasi juga bisa langsung di-install ke HP tanpa kirim file:

```bash
flutter install
```

> **Kenapa tidak bisa diunggah ke Play Store?** Proyek ini belum punya "tanda tangan rilis" sendiri.
> APK ditandatangani dengan tanda tangan bawaan laptop yang mem-build-nya. APK tetap bisa di-install dan berfungsi normal.
> Tapi APK dari laptop berbeda punya tanda tangan berbeda. Jadi sebelum install APK dari laptop lain, **hapus dulu** aplikasi Kulakan yang lama di HP.

---

## 6. Isi folder proyek

| Lokasi | Isinya |
|---|---|
| `lib/main.dart` | Titik awal aplikasi, tempat database dibuka. |
| `lib/screens/` | Satu file untuk setiap layar: Daftar/Masuk, Beranda, Katalog, Detail produk, Keranjang, Checkout, Pesanan selesai, Transaksi, Notifikasi, Profil. |
| `lib/widgets/common.dart` | Komponen yang dipakai di banyak layar (kartu produk, kolom pencarian, dll.). |
| `lib/data/app_database.dart` | Daftar tabel database dan data contoh produk. |
| `lib/data/repository.dart` | Semua proses data: daftar, masuk, keranjang, alamat, dan pesanan. |
| `lib/theme.dart` | Warna dan gaya tulisan aplikasi. |
| `assets/images/` | Gambar produk dan banner. |
| `test/` | Test otomatis untuk mengecek aplikasi. |
| `pubspec.yaml` | Daftar library yang dipakai aplikasi. |

**Contoh mengubah sesuatu:**

- *Mengganti warna hijau aplikasi:* buka `lib/theme.dart`, ubah `green = Color(0xFF239B3F)`.
- *Menambah produk:* buka `lib/data/app_database.dart`, tambahkan data baru di bagian `_products`.
  Lalu **hapus aplikasi lama di HP** (atau Setelan → Aplikasi → Kulakan → Penyimpanan → Hapus data),
  karena data contoh hanya dimasukkan saat aplikasi pertama kali dibuka.

---

## 7. Kalau ada error

| Error / masalah | Cara mengatasi |
|---|---|
| `flutter : The term 'flutter' is not recognized` (Windows) atau `flutter: command not found` (Mac) | Flutter belum terdaftar di PATH. Ulangi [Langkah 4](#langkah-4-install-flutter-3501) nomor 3, lalu **tutup dan buka lagi** Terminal/PowerShell. |
| `Android license status unknown` | Jalankan `flutter doctor --android-licenses`, lalu jawab `y` untuk semua pertanyaan. |
| `Unsupported class file major version` atau error tentang Java | Flutter memakai Java yang salah. Ikuti bagian `flutter config --jdk-dir` di [Langkah 6](#langkah-6-hubungkan-semuanya). |
| Error tentang **NDK** | Buka SDK Manager ([Langkah 5](#langkah-5-install-android-studio-dan-perlengkapannya)) dan pastikan NDK **28.2.13676358** tercentang dan terpasang. |
| `No space left on device` | Disk penuh. Kosongkan minimal 15 GB, jalankan `flutter clean`, lalu coba lagi. |
| Lama sekali di `Running Gradle task 'assembleDebug'` / `'assembleRelease'` | Normal untuk pertama kali (5–15 menit). Kalau gagal karena internet putus, jalankan perintahnya lagi. |
| `flutter devices` tidak menampilkan HP | Pakai kabel data, pastikan USB debugging menyala, lalu cabut-colok kabel dan tekan **Izinkan** di HP. Di Windows, kadang perlu install driver USB dari merek HP-nya. |
| Gambar produk tidak muncul | Jalankan `flutter clean`, lalu `flutter pub get`, lalu `flutter run` lagi. |
| HP menolak install APK ("aplikasi tidak terinstal", "paket bentrok") | Hapus dulu aplikasi Kulakan yang lama di HP, lalu install lagi. |
| Ingin mulai dari data kosong | Di HP: Setelan → Aplikasi → Kulakan → Penyimpanan → **Hapus data**. |

Masih bingung? Copy pesan error-nya (tulisan merah di Terminal) dan tanyakan ke guru atau pemilik repo.

---

## 8. Catatan teknis (untuk guru / penilai)

- **Teknologi:** Flutter 3.50.1, Dart 3.14, database SQLite lewat package `sqflite`. Target Android 7.0 (API 24) sampai Android 16 (API 36).
- **Layar:** Daftar, Masuk, Beranda, Katalog, Daftar produk per kategori/pencarian, Detail produk, Keranjang, Checkout, Pesanan selesai, Transaksi (+ detail), Notifikasi, Profil, Pengaturan akun.
- **Data:** file `kulakan.db` di folder database aplikasi. Isinya tabel `users`, `session`, `categories`, `products`, `product_variants`, `reviews`, `cart_items`, `addresses`, `orders`, `order_items`, dan `notifications`.
  - Password tidak disimpan apa adanya, tetapi di-*hash* dengan SHA-256 ditambah *salt* acak untuk tiap user.
  - Harga disimpan dalam rupiah (bilangan bulat). Setiap varian punya harga sendiri. Kartu produk menampilkan varian termurah.
  - `order_items` menyimpan salinan nama, varian, dan harga saat pesanan dibuat. Jadi riwayat tidak berubah walau harga produk berubah.
  - "Buat pesanan" berjalan dalam satu transaksi database: simpan pesanan dan barangnya, hapus barang yang dibeli dari keranjang, lalu buat notifikasi.
- **Batasan:** pengiriman hanya Reguler (Rp8.000), pembayaran hanya COD. Chat, lupa kata sandi, Aktivitas, dan Favorit belum dibuat ("segera hadir").
- **Test:** `flutter test` menjalankan 14 test, yaitu test repository dan test alur daftar → keranjang → checkout → transaksi → notifikasi.
