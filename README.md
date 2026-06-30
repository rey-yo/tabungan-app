# Catatan Tabungan

## Deskripsi Aplikasi

**Catatan Tabungan** adalah aplikasi mobile berbasis Flutter yang dibuat untuk membantu pengguna mencatat pemasukan, pengeluaran belanja, dan saldo tabungan secara lebih mudah. Aplikasi ini memiliki fitur login dan register sehingga setiap pengguna dapat memiliki akun masing-masing. Setelah berhasil masuk, pengguna dapat menambahkan catatan tabungan berdasarkan nominal dan kategori, yaitu **Pemasukan** atau **Belanja**. Setiap data yang ditambahkan akan ditampilkan dalam bentuk daftar yang rapi, lengkap dengan nominal, kategori, dan tanggal pencatatan.

Aplikasi ini juga menyediakan ringkasan total pemasukan, total belanja, dan saldo akhir secara otomatis. Saldo dihitung dari total pemasukan dikurangi total belanja, sehingga pengguna bisa langsung mengetahui kondisi tabungannya. Selain menambahkan data, pengguna juga dapat mengedit dan menghapus catatan jika terjadi kesalahan input. Tampilan aplikasi dibuat sederhana, modern, dan mudah digunakan dengan tema warna biru muda agar terlihat bersih dan nyaman dipakai.

Secara teknis, aplikasi ini menggunakan Flutter/Dart untuk bagian tampilan dan logika aplikasi, serta menggunakan package `http` untuk komunikasi dengan API. Data pengguna dan catatan tabungan terhubung ke server melalui API PHP/MySQL, sehingga data dapat disimpan dan diambil berdasarkan akun pengguna yang sedang login.

## Fitur Utama

* Login pengguna.
* Register akun baru.
* Menambahkan catatan tabungan.
* Mengedit catatan tabungan.
* Menghapus catatan tabungan.
* Menampilkan daftar riwayat catatan.
* Mengelompokkan data berdasarkan kategori **Pemasukan** dan **Belanja**.
* Menghitung total pemasukan secara otomatis.
* Menghitung total belanja secara otomatis.
* Menghitung saldo akhir secara otomatis.
* Format nominal menggunakan mata uang Rupiah.
* Tampilan modern dengan tema biru muda.

## Teknologi yang Digunakan

* Flutter
* Dart
* PHP API
* MySQL
* Package `http`
* Package `intl`

## Struktur File Penting

```text
lib/
├── main.dart
├── login.dart
├── register.dart
├── mainPage.dart
└── api_helper.dart
```

## Penjelasan File

| File                  | Fungsi                                                                                           |
| --------------------- | ------------------------------------------------------------------------------------------------ |
| `lib/main.dart`       | File utama untuk menjalankan aplikasi dan membuka halaman login.                                 |
| `lib/login.dart`      | Halaman login pengguna.                                                                          |
| `lib/register.dart`   | Halaman pendaftaran akun baru.                                                                   |
| `lib/mainPage.dart`   | Halaman utama untuk menampilkan, menambah, mengedit, menghapus, dan menghitung catatan tabungan. |
| `lib/api_helper.dart` | File penghubung aplikasi Flutter dengan API PHP/MySQL.                                           |

## Alur Aplikasi

1. Pengguna membuka aplikasi.
2. Aplikasi menampilkan halaman login.
3. Jika belum memiliki akun, pengguna dapat masuk ke halaman register.
4. Setelah register berhasil, pengguna kembali ke halaman login.
5. Pengguna login menggunakan username dan password.
6. Jika login berhasil, aplikasi mengambil `userId` dari server.
7. Pengguna masuk ke halaman utama.
8. Pengguna dapat menambahkan catatan tabungan dengan nominal dan kategori.
9. Data disimpan melalui API ke database.
10. Aplikasi menampilkan total pemasukan, total belanja, dan saldo akhir.
11. Pengguna dapat mengedit atau menghapus data yang sudah dibuat.

## Cara Menjalankan Project

### 1. Buka Project

Buka folder project di Android Studio atau VS Code.

### 2. Install Package

Jalankan perintah berikut di terminal:

```bash
flutter pub get
```

### 3. Atur Base URL API

Buka file:

```text
lib/api_helper.dart
```

Sesuaikan bagian berikut dengan alamat API milik kamu:

```dart
final String baseUrl = 'http://192.168.149.38/api_tabungan/api.php';
```

Jika memakai emulator Android, biasanya bisa menggunakan:

```dart
final String baseUrl = 'http://10.0.2.2/api_tabungan/api.php';
```

Jika memakai HP fisik dan XAMPP berada di laptop, gunakan IP laptop:

```dart
final String baseUrl = 'http://IP_LAPTOP/api_tabungan/api.php';
```

Contoh:

```dart
final String baseUrl = 'http://192.168.43.146/api_tabungan/api.php';
```

Pastikan HP dan laptop berada di jaringan WiFi atau hotspot yang sama.

### 4. Jalankan Aplikasi

```bash
flutter run
```

## Package yang Digunakan

Pastikan file `pubspec.yaml` memiliki package berikut:

```yaml
dependencies:
  flutter:
    sdk: flutter
  cupertino_icons: ^1.0.8
  http: ^1.2.2
  intl: ^0.19.0
```

Jika project menggunakan package tambahan seperti `sqflite` dan `path`, tambahkan juga:

```yaml
  sqflite: ^2.3.3+1
  path: ^1.9.0
```

## Catatan API

Aplikasi ini membutuhkan API PHP dengan endpoint untuk:

* Register akun.
* Login akun.
* Mengambil `userId` berdasarkan username.
* Menambah data tabungan.
* Menampilkan data tabungan berdasarkan user.
* Mengedit data tabungan.
* Menghapus data tabungan.

Endpoint yang digunakan di aplikasi:

```text
?action=register
?action=login
?action=getUserId&username=...
?userId=...
?id=...
```

## Catatan Penting

* Pastikan Apache dan MySQL sudah aktif jika menggunakan XAMPP.
* Pastikan API PHP dapat dibuka dari browser sebelum menjalankan aplikasi Flutter.
* Jika menggunakan HP fisik, jangan memakai `localhost` di Flutter karena `localhost` akan mengarah ke HP, bukan laptop.
* Gunakan IP laptop sebagai alamat server API.
* Jika data tidak muncul, cek kembali koneksi internet, alamat IP, nama database, nama tabel, dan respon JSON dari API.

## Perintah Penting Flutter

```bash
flutter pub get
flutter run
flutter clean
flutter build apk
```

Untuk membuat file APK release:

```bash
flutter build apk --release
```

Hasil APK biasanya berada di:

```text
build/app/outputs/flutter-apk/app-release.apk
```

## Kesimpulan

Aplikasi **Catatan Tabungan** dibuat untuk memudahkan pengguna dalam mencatat dan memantau kondisi keuangan sederhana. Dengan fitur login, register, pencatatan pemasukan, pencatatan belanja, edit, hapus, dan perhitungan saldo otomatis, aplikasi ini cocok digunakan sebagai project Flutter sederhana untuk tugas kuliah atau presentasi aplikasi mobile.
