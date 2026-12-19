SiBudidaya

Aplikasi Monitoring Pemeliharaan dan Pertumbuhan Ikan Konsumsi Berbasis Android Menggunakan Flutter dan SQLite

1. Deskripsi Aplikasi

SiBudidaya adalah aplikasi Android untuk membantu pembudidaya ikan konsumsi dalam mencatat dan memantau kegiatan pemeliharaan ikan.

Aplikasi ini dikembangkan menggunakan Flutter dengan penyimpanan data lokal SQLite. Pengguna dapat mencatat data kolam, penebaran ikan, pemberian pakan, pertumbuhan ikan, dan kualitas air.

2. Identitas Pengembang

Keterangan| Informasi
Nama| Raihan Kusuma
NIM| 701240060
Kelas| 5B
Program Studi| Sistem Informasi
Universitas| UIN Sulthan Thaha Saifuddin Jambi

3. Fitur Aplikasi

- Dashboard: Menampilkan ringkasan data budidaya.
- Data Kolam: Menambah, melihat, mengubah, dan menghapus data kolam.
- Data Ikan: Mencatat jenis ikan, jumlah bibit, kolam, dan tanggal tebar.
- Data Pakan: Mencatat pemberian pakan ikan.
- Data Pertumbuhan: Mencatat berat dan panjang ikan.
- Kualitas Air: Mencatat suhu dan pH air.
- Pencarian dan Filter: Membantu menemukan data yang tersimpan.
- Grafik: Menampilkan informasi perkembangan data tertentu.

## 4. Teknologi dan Package

### Versi SDK
- Flutter: 3.50.3
- Dart: 3.14.3

### Package yang Digunakan

| Package | Versi | Fungsi |
|---|---|---|
| provider | ^6.1.5 | Pengelolaan state |
| sqflite | ^2.4.2 | Database SQLite |
| path | ^1.9.1 | Pengelolaan lokasi database |
| intl | ^0.20.2 | Format tanggal |
| material_ui | ^1.14.0 | Komponen antarmuka |
| cupertino_icons | ^1.0.8 | Ikon aplikasi |
| flutter_launcher_icons | ^0.14.4 | Membuat ikon aplikasi |

5. Struktur Proyek

lib/
├── main.dart
├── models/
├── providers/
├── screens/
└── services/

assets/
└── icon/

test/
└── ikan_model_test.dart

screenshots/

6. Cara Menjalankan Aplikasi

1. Pastikan Flutter dan Dart sudah terpasang.
2. Clone repositori ini.
3. Buka folder proyek.
4. Jalankan perintah:

flutter pub get
flutter run

7. Dokumentasi Tampilan

Screenshot aplikasi akan ditambahkan pada folder "screenshots/".

8. Pengujian

Pengujian dilakukan menggunakan:

flutter analyze
flutter test

9. Unduhan Aplikasi

APK: Akan ditambahkan setelah rilis final.

10. Video Demonstrasi

Video: Akan ditambahkan setelah proses perekaman selesai.

11. Lisensi

Proyek ini dikembangkan untuk memenuhi tugas UAS mata kuliah pengembangan aplikasi mobile di UIN Sulthan Thaha Saifuddin Jambi.
