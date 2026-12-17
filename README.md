# Target Tabung — Aplikasi Pencatat & Pemantau Target Tabungan Pribadi

**Target Tabung** adalah aplikasi mobile berbasis Flutter yang dirancang untuk membantu pengguna mencatat, memantau progres, dan mengelola berbagai target tabungan pribadi secara terstruktur dan *offline* menggunakan penyimpanan lokal SQLite.

### Masalah yang Diselesaikan
Banyak mahasiswa maupun masyarakat umum kesulitan menyisihkan uang untuk tujuan tertentu (seperti membeli perangkat kuliah, dana darurat, atau kebutuhan pribadi) karena uang tabungan tercampur dengan uang saku harian dan tidak memiliki catatan progres yang jelas. Aplikasi ini memisahkan setiap tujuan tabungan ke dalam target-target spesifik lengkap dengan persentase ketercapaian dan grafik ringkasan.

---

## Identitas Mahasiswa
* **Nama:** Farhan
* **NIM:** 701240067
* **Kelas:** SI 5C
* **Mata Kuliah:** Pemrograman Mobile (SIF65005)
* **Dosen Pengampu:** Ahmad Nasukha, S.Hum., M.S.I
* **Program Studi:** Sistem Informasi — UIN Sulthan Thaha Saifuddin Jambi

---

## Fitur Utama Aplikasi
1. **Manajemen Target Tabungan (CRUD Lengkap):** Menambah target baru, melihat daftar target, mengubah nominal/judul target, serta menghapus target dengan dialog konfirmasi.
2. **Pencatatan Setoran Tabungan:** Menambahkan nominal setoran ke masing-masing target secara bertahap dengan pembaruan persentase progres secara otomatis.
3. **Grafik Ringkasan Tabungan:** Visualisasi perbandingan progres antar-target tabungan menggunakan grafik interaktif (`fl_chart`).
4. **Validasi Form Input:** Mencegah input kosong, nominal nol/negatif, dan memastikan data yang dimasukkan valid.
5. **Penyimpanan Lokal Permanen (*Offline-First*):** Data tersimpan secara lokal di perangkat menggunakan database SQLite (`sqflite`) sehingga tetap aman meskipun aplikasi ditutup atau tanpa koneksi internet.
6. **Penanganan 3 State Antarmuka:** Menangani kondisi memuat data (*loading*), data kosong (*empty state*), dan pesan galat (*error state*) secara informatif.

---

## Tangkapan Layar (Screenshot) Aplikasi

| Halaman Beranda (Kosong) | Form Tambah Target | Beranda & Grafik Ringkasan |
| :---: | :---: | :---: |
| ![Beranda Kosong](screenshots/01_beranda_kosong.png) | ![Tambah Target](screenshots/02_tambah_target.png) | ![Beranda Grafik](screenshots/03_beranda_grafik.png) |

| Form Setor Tabungan | Halaman Detail Target | Halaman Ubah Target |
| :---: | :---: | :---: |
| ![Setor Tabungan](screenshots/04_setor_tabungan.png) | ![Detail Target](screenshots/05_detail_target.png) | ![Ubah Target](screenshots/06_ubah_target.png) |

---

## Teknologi dan Paket yang Digunakan
* **Framework:** Flutter 3.x & Dart 3.x (Null Safety, Material Design 3)
* **Database Lokal:** `sqflite` & `path` (SQLite)
* **State Management:** `provider`
* **Visualisasi Grafik:** `fl_chart`
* **Pemformatan Mata Uang & Tanggal:** `intl`
* **Kustomisasi Ikon Aplikasi:** `flutter_launcher_icons`

---

## Cara Menjalankan Proyek Secara Lokal
1. Pastikan **Flutter SDK** sudah terpasang dan terkonfigurasi di komputer Anda.
2. Clone repositori ini ke komputer lokal Anda.
3. Masuk ke direktori proyek (`cd target_tabung`).
4. Unduh seluruh dependensi paket yang dibutuhkan:
 ```bash
   flutter pub get
   ```
5. Jalankan aplikasi di emulator atau HP Android yang terhubung:
   ```bash
   flutter run
   ```

---

## Tautan Luaran Proyek
* **Unduh APK Release (v1.0.0):** https://github.com/Farhan-mdtlh/uas-mobile-701240067-target-tabung/releases/tag/v1.0.0
* **Video Demo Aplikasi:** *(isi nanti setelah video diunggah ke YouTube Unlisted / Google Drive)*