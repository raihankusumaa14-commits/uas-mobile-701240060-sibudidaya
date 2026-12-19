# SiBudidaya

**Aplikasi Monitoring Pemeliharaan dan Pertumbuhan Ikan Konsumsi Berbasis Android Menggunakan Flutter dan SQLite**

## 1. Deskripsi Aplikasi

SiBudidaya adalah aplikasi Android yang dikembangkan untuk membantu pembudidaya ikan konsumsi dalam mencatat dan memantau kegiatan pemeliharaan ikan.

Aplikasi ini dibangun menggunakan Flutter dengan penyimpanan data lokal SQLite. Pengguna dapat mencatat data kolam, penebaran ikan, pemberian pakan, pertumbuhan ikan, dan kualitas air.

## 2. Identitas Pengembang

| Keterangan | Informasi |
|---|---|
| Nama | Raihan Kusuma |
| NIM | 701240060 |
| Kelas | 5B |
| Program Studi | Sistem Informasi |
| Universitas | UIN Sulthan Thaha Saifuddin Jambi |

## 3. Fitur Aplikasi

- **Dashboard:** Menampilkan ringkasan data budidaya.
- **Data Kolam:** Menambah, melihat, mengubah, dan menghapus data kolam.
- **Data Ikan:** Mencatat jenis ikan, jumlah bibit, kolam, dan tanggal tebar.
- **Data Pakan:** Mencatat pemberian pakan ikan.
- **Data Pertumbuhan:** Mencatat berat dan panjang ikan.
- **Kualitas Air:** Mencatat suhu dan pH air.
- **Pencarian dan Filter:** Membantu menemukan data yang tersimpan.
- **Grafik:** Menampilkan informasi perkembangan data tertentu.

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

## 5. Struktur Proyek

```text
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
```

## 6. Screenshot Aplikasi

### Dashboard
![Dashboard 1](screenshots/01-dashboard.jpeg)

![Dashboard 2](screenshots/02-dashboard.jpeg)

### Data Kolam
![Data Kolam](screenshots/03-kolam.jpeg)

### Data Ikan
![Data Ikan](screenshots/04-ikan.jpeg)

### Data Pakan
![Data Pakan](screenshots/05-pakan.jpeg)

### Pertumbuhan Ikan
![Pertumbuhan Ikan](screenshots/06-pertumbuhan.jpeg)

### Kualitas Air
![Kualitas Air](screenshots/07-kualitas-air.jpeg)

## 7. Cara Menjalankan Aplikasi

### Persyaratan
- Flutter SDK
- Dart SDK
- Android Studio atau perangkat Android
- Git

### Langkah Instalasi

1. Clone repositori:

```bash
git clone https://github.com/raihankusumaa14-commits/uas-mobile-701240060-sibudidaya.git
```

2. Masuk ke folder proyek:

```bash
cd uas-mobile-701240060-sibudidaya
```

3. Instal dependency:

```bash
flutter pub get
```

4. Jalankan aplikasi:

```bash
flutter run
```

### Membuat APK Release

```bash
flutter build apk --release
```

## 8. Pengujian

Pengujian dilakukan menggunakan perintah:

```bash
flutter analyze
flutter test
```

Hasil analisis kode:

```text
No issues found!
```

Pengujian unit yang tersedia mencakup konversi data `IkanModel` dari objek ke Map dan dari Map kembali menjadi objek.

## 9. Unduhan Aplikasi

APK SiBudidaya versi 1.0.0:

[Unduh SiBudidaya APK](https://drive.google.com/file/d/1MV462iR6ei0Q1TT-ADeGi0cmUKJHEphN/view?usp=drivesdk)

## 10. Video Demonstrasi

Video demonstrasi aplikasi SiBudidaya:

[Tonton Video Demonstrasi](https://drive.google.com/file/d/1B2-w66GgU0IBNOGKfDqBo5WwrOC1sf4O/view?usp=drivesdk)

## 11. Pernyataan Penggunaan AI

Dalam pengembangan aplikasi SiBudidaya, AI digunakan sebagai alat bantu konsultasi teknis, memahami dokumentasi Flutter, menganalisis kesalahan program, dan memperoleh saran perbaikan kode.

Perancangan aplikasi, penentuan fitur, penerapan dan penyesuaian kode, pengujian, serta pengelolaan proyek dilakukan oleh mahasiswa. Setiap saran yang diperoleh melalui AI diperiksa dan disesuaikan kembali dengan kebutuhan aplikasi.

## 12. Lisensi

Proyek ini dikembangkan untuk memenuhi tugas Ujian Akhir Semester (UAS) mata kuliah Pengembangan Aplikasi Mobile di Program Studi Sistem Informasi, Fakultas Sains dan Teknologi, UIN Sulthan Thaha Saifuddin Jambi.
