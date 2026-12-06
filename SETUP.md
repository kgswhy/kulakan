# Panduan Setup Kulakan

Dokumen ini berisi dua hal:

1. **Install APK di HP**: cukup untuk memakai atau mendemokan aplikasi. Tidak perlu laptop.
2. **Setup laptop lain**: untuk membuka kode, menjalankan, mengubah, dan mem-build ulang APK.

---

## 1. Install APK di HP Android

APK siap pakai ada di halaman Release repo:
<https://github.com/kgswhy/kulakan/releases/tag/v1.0.0> (file `Kulakan-v1.0.0.apk`, ±32 MB).

Syarat HP: Android 7.0 atau lebih baru (minSdk 24). Mendukung HP 64-bit (arm64) dan 32-bit (armv7).

Langkah:

1. Buka link Release di browser HP, lalu unduh `Kulakan-v1.0.0.apk`.
   Repo ini private, jadi harus login GitHub dengan akun yang punya akses. Cara lain: unduh di laptop lalu kirim
   file APK ke HP lewat WhatsApp, Google Drive, atau kabel USB.
2. Buka file APK yang sudah terunduh.
3. Kalau muncul peringatan **"Install dari sumber tidak dikenal"** / **"Install unknown apps"**, tekan
   **Setelan**, aktifkan izin untuk aplikasi yang dipakai membuka APK (Chrome, File Manager, atau WhatsApp),
   lalu kembali dan tekan **Install**.
4. Kalau Play Protect memberi peringatan "aplikasi tidak dikenal", pilih **Tetap install**
   (aplikasi ini memang tidak lewat Play Store).
5. Buka aplikasi **Kulakan**. Layar pertama adalah **Daftar**. Buat akun dengan nomor HP atau email dan
   password minimal 6 karakter. Kalau sudah punya akun, tekan **"sudah punya akun?"** untuk Masuk.

Catatan:

- Semua data (akun, keranjang, pesanan) tersimpan **di HP itu saja** (SQLite lokal). Tidak ada server.
  Akun yang dibuat di satu HP tidak ada di HP lain.
- Menghapus aplikasi atau "Hapus data" di setelan aplikasi akan menghapus semua akun dan pesanan.
- Untuk memasang versi baru di atas versi lama, APK harus di-build dari laptop yang sama. Alasannya ada di
  bagian "Tanda tangan APK" di bawah. Kalau muncul "Aplikasi tidak terinstal karena paket bentrok", hapus dulu
  aplikasi Kulakan yang lama.

---

## 2. Setup di laptop lain (Windows atau macOS)

Versi yang dipakai proyek ini (samakan supaya tidak ada error):

| Komponen | Versi |
|---|---|
| Flutter | 3.50.1 (channel stable), sudah termasuk Dart 3.14.0 |
| JDK (Java) | 17 |
| Android SDK Platform | 36 |
| Android SDK Build-Tools | 36.0.0 |
| Android NDK | 28.2.13676358 |
| Gradle | 9.5.0 (terunduh otomatis saat build pertama) |

Siapkan **ruang disk kosong minimal 15 GB** dan internet yang stabil. Build pertama mengunduh Gradle dan
library Android cukup banyak.

### 2.1 Install Git

- **Windows**: unduh dari <https://git-scm.com/download/win>, install dengan pilihan default.
- **macOS**: buka Terminal, jalankan `xcode-select --install` (sudah termasuk Git).

Cek:

```bash
git --version
```

### 2.2 Ambil kode dari GitHub

Repo ini **private**, jadi pemilik repo harus menambahkan akun GitHub laptop baru sebagai collaborator
(GitHub → repo `kgswhy/kulakan` → Settings → Collaborators).

Cara paling mudah adalah lewat GitHub CLI:

1. Install GitHub CLI dari <https://cli.github.com>.
2. Login ke GitHub. Pilih `GitHub.com` → `HTTPS` → `Login with a web browser`:

   ```bash
   gh auth login
   ```

3. Clone repo dan masuk ke foldernya:

   ```bash
   gh repo clone kgswhy/kulakan
   ```

   ```bash
   cd kulakan
   ```

4. Pindah ke branch yang sudah disamakan dengan Figma. Lewati langkah ini kalau branch itu sudah di-merge ke `main`:

   ```bash
   git switch fix/sesuai-figma
   ```

### 2.3 Install JDK 17

1. Unduh **Eclipse Temurin JDK 17** dari <https://adoptium.net/temurin/releases/?version=17>.
   - Windows: pilih file `.msi`. Saat install, centang **Set JAVA_HOME variable**.
   - macOS: pilih file `.pkg` (Apple Silicon = `aarch64`, Intel = `x64`).
2. Tutup lalu buka lagi Terminal / PowerShell, kemudian cek:

   ```bash
   java -version
   ```

   Harus muncul `17.x.x`.

### 2.4 Install Flutter 3.50.1

1. Ikuti panduan resmi <https://docs.flutter.dev/get-started/install> untuk OS kamu (pilih target **Android**).
   Ringkasnya: unduh SDK Flutter, ekstrak ke folder tanpa spasi, lalu tambahkan folder `flutter/bin` ke `PATH`.
   - **Windows**: ekstrak ke `C:\src\flutter`. Lalu buka *Edit the system environment variables* →
     *Environment Variables* → pilih `Path` → *Edit* → *New* → isi `C:\src\flutter\bin` → OK.
   - **macOS**: ekstrak ke `~/development/flutter`, lalu tambahkan baris ini ke `~/.zshrc`:

     ```bash
     export PATH="$HOME/development/flutter/bin:$PATH"
     ```

2. Buka Terminal / PowerShell baru, lalu samakan versinya:

   ```bash
   flutter --version
   ```

   Kalau versinya bukan 3.50.1, pindahkan SDK Flutter ke versi itu. `flutter` adalah repo git:

   ```bash
   git -C "LOKASI_FOLDER_FLUTTER" checkout 3.50.1
   ```

   ```bash
   flutter --version
   ```

   Ganti `LOKASI_FOLDER_FLUTTER` dengan folder dari langkah 1, misalnya `C:\src\flutter` atau
   `~/development/flutter`. Cara lain: unduh langsung SDK 3.50.1 dari halaman arsip
   <https://docs.flutter.dev/install/archive>.

### 2.5 Install Android Studio dan komponen SDK

1. Unduh dan install **Android Studio** dari <https://developer.android.com/studio>.
2. Buka Android Studio dan jalankan *Setup Wizard* sampai selesai (pilih **Standard**).
   Wizard ini memasang Android SDK.
3. Di layar awal buka **More Actions → SDK Manager**:
   - Tab **SDK Platforms**: centang **Android 16 (API 36)**.
   - Tab **SDK Tools**: centang **Show Package Details** di kanan bawah, lalu centang:
     - **Android SDK Build-Tools** → `36.0.0`
     - **NDK (Side by side)** → `28.2.13676358`
     - **Android SDK Command-line Tools (latest)**
     - **Android SDK Platform-Tools**
   - Tekan **Apply** dan tunggu unduhan selesai.
4. (Opsional, supaya enak edit kode) **Settings → Plugins**: install plugin **Flutter**. Plugin **Dart** ikut terpasang.

Lokasi SDK default:

- Windows: `C:\Users\<nama>\AppData\Local\Android\Sdk`
- macOS: `~/Library/Android/sdk`

### 2.6 Hubungkan Flutter dengan Android dan JDK 17

Jalankan di Terminal / PowerShell:

1. Setujui semua lisensi Android. Ketik `y` lalu Enter untuk setiap pertanyaan:

   ```bash
   flutter doctor --android-licenses
   ```

2. Kalau Flutter memakai Java selain 17, arahkan ke JDK 17.

   Contoh macOS (Temurin):

   ```bash
   flutter config --jdk-dir "/Library/Java/JavaVirtualMachines/temurin-17.jdk/Contents/Home"
   ```

   Contoh Windows:

   ```bash
   flutter config --jdk-dir "C:\Program Files\Eclipse Adoptium\jdk-17.0.x-hotspot"
   ```

   Ganti `x` sesuai versi yang terpasang.

3. Cek semuanya:

   ```bash
   flutter doctor -v
   ```

   Yang wajib centang hijau: **Flutter**, **Android toolchain**, dan **Android Studio**.
   Tanda silang di Chrome, Visual Studio (Windows) atau Xcode (macOS) boleh diabaikan, karena proyek ini hanya untuk Android.

   Kalau Flutter tidak menemukan SDK Android, beri tahu lokasinya:

   ```bash
   flutter config --android-sdk "LOKASI_SDK_DARI_LANGKAH_2.5"
   ```

### 2.7 Jalankan proyek

Dari dalam folder `kulakan`:

1. Unduh dependency:

   ```bash
   flutter pub get
   ```

2. Jalankan test. Hasil yang benar: `All tests passed!`:

   ```bash
   flutter test
   ```

3. Jalankan aplikasi di HP atau emulator:

   ```bash
   flutter run
   ```

**Pakai HP sungguhan (disarankan, lebih ringan dari emulator):**

1. Di HP: **Setelan → Tentang ponsel**, ketuk **Nomor build** 7 kali sampai muncul "Anda sekarang developer".
2. Buka **Setelan → Opsi pengembang**, aktifkan **USB debugging**.
3. Colok HP ke laptop dengan kabel data, lalu pilih **Izinkan** di pop-up "Izinkan USB debugging?".
4. Cek HP terdeteksi, lalu jalankan `flutter run`:

   ```bash
   flutter devices
   ```

**Pakai emulator:**

1. Di Android Studio buka **More Actions → Virtual Device Manager → Create Device**.
2. Pilih misalnya **Pixel 7**, lalu pilih system image **API 36**, lalu **Finish**.
3. Nyalakan emulatornya, lalu jalankan `flutter run`.

Saat `flutter run` aktif, tekan `r` untuk hot reload, `R` untuk restart, dan `q` untuk keluar.

### 2.8 Build APK sendiri

1. Build APK:

   ```bash
   flutter build apk --release
   ```

2. Hasilnya ada di `build/app/outputs/flutter-apk/app-release.apk`. Kirim file ini ke HP lalu install seperti bagian 1.

   Kalau ingin APK lebih kecil, buat satu file per jenis HP:

   ```bash
   flutter build apk --release --split-per-abi
   ```

   Lalu pakai `app-arm64-v8a-release.apk` untuk hampir semua HP baru.

Atau install langsung ke HP yang sedang tercolok:

```bash
flutter install
```

**Tanda tangan APK.** Proyek ini belum punya keystore rilis sendiri. APK release ditandatangani dengan
*debug key* bawaan laptop yang mem-build-nya (lihat `android/app/build.gradle.kts`). Akibatnya:

- APK bisa diinstall dan berfungsi normal, tetapi **tidak bisa diunggah ke Play Store**.
- APK dari laptop berbeda punya tanda tangan berbeda. Jadi untuk ganti ke APK dari laptop lain, hapus dulu
  aplikasi Kulakan yang lama di HP.

---

## 3. Struktur proyek singkat

| Lokasi | Isi |
|---|---|
| `lib/main.dart` | Titik masuk aplikasi, membuka database |
| `lib/data/app_database.dart` | Skema tabel SQLite dan data contoh produk |
| `lib/data/repository.dart` | Semua query: akun, produk, keranjang, alamat, pesanan |
| `lib/screens/` | Satu file per layar (Daftar/Masuk, Beranda, Katalog, Detail, Keranjang, Checkout, dst.) |
| `lib/widgets/common.dart` | Komponen yang dipakai bersama (kartu produk, header pencarian, dll.) |
| `lib/theme.dart` | Warna dan gaya teks |
| `assets/images/` | Gambar produk dan banner |
| `test/` | Test repository dan test alur aplikasi |

---

## 4. Masalah yang sering muncul

| Gejala | Solusi |
|---|---|
| `flutter: command not found` / `'flutter' is not recognized` | Folder `flutter/bin` belum masuk `PATH`. Ulangi 2.4, lalu buka terminal baru. |
| `Android license status unknown` | Jalankan `flutter doctor --android-licenses` dan jawab `y` semua. |
| `Unsupported class file major version` / error Java saat build | Flutter memakai Java yang salah. Jalankan `flutter config --jdk-dir` ke JDK 17 (lihat 2.6). |
| `NDK not configured` / `NDK ... did not have a source.properties` | Install NDK `28.2.13676358` lewat SDK Manager (2.5). Kalau ada folder NDK setengah jadi di `<SDK>/ndk/`, hapus lalu install ulang. |
| `No space left on device` saat build | Disk penuh. Kosongkan minimal 15 GB, jalankan `flutter clean`, lalu build lagi. |
| Build pertama sangat lama / berhenti di `Running Gradle task 'assembleRelease'` | Normal untuk build pertama (unduh Gradle ±200 MB). Tunggu. Kalau gagal karena internet, ulangi perintahnya. |
| `flutter devices` tidak menampilkan HP | Pakai kabel data (bukan kabel charge saja), aktifkan USB debugging, pilih **Izinkan** di HP. Di Windows, install driver USB dari pabrikan HP kalau perlu. |
| Gambar produk tidak muncul | Jalankan `flutter clean` lalu `flutter pub get`, kemudian build ulang. |
| Ingin mulai dari data kosong | Di HP: Setelan → Aplikasi → Kulakan → Penyimpanan → **Hapus data**. |
