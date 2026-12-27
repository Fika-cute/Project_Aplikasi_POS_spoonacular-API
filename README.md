# Amore POS Mobile

Tugas Pemrograman Aplikasi Bergerak

## Anggota Kelompok

| No | Nama | NIM |
|----|------|-----|
| 1 | Heema Kama Empi Baijani | 240441100001 |
| 2 | Fika Nurlaila | 240441100008 |
| 3 | Istikhomah | 240441100069 |

## Tentang Aplikasi

Amore POS adalah aplikasi kasir (point of sale) untuk kedai **Mie Ayam & Bakso Amore**. Aplikasi ini membantu mencatat transaksi, mengelola menu dan stok, menerima pesanan, mencatat pengeluaran, dan melihat laporan penjualan.

## Fitur

- **Splash screen dan onboarding** untuk memperkenalkan aplikasi kepada pengguna baru.
- **Login**, lupa password, ganti password, dan logout.
- **Profil** untuk melihat akun dan mengubah nama kasir.
- **Beranda** berisi omzet, porsi terjual, perkiraan untung, grafik 7 hari, dan menu terlaris.
- **Transaksi** kasir: pilih menu, keranjang, pembayaran, kembalian, dan struk.
- **Pesanan masuk** secara langsung dengan notifikasi di aplikasi.
- **Kelola menu**: tambah, ubah, hapus, kategori, dan foto.
- **Kelola stok** porsi.
- **Pengeluaran**: catat belanja dan biaya kedai.
- **Laporan** penjualan (PDF dan Excel) serta cetak laporan stok.
- **Menu Dunia**: mencari ide menu dan resep dari Spoonacular API.

## Tools yang Digunakan

| Kebutuhan | Tools |
|-----------|-------|
| Framework dan bahasa | Flutter, Dart |
| Autentikasi | Firebase Authentication |
| Database | Cloud Firestore, SQLite (sqflite) |
| State management | Provider |
| API | Spoonacular (paket http) |
| Laporan | pdf, printing, excel, share_plus |
| Foto menu | image_picker |

## Cara Menjalankan

1. Pasang Flutter (Dart 3.13.4 atau lebih baru).
2. Buka folder proyek, lalu pasang paket:

   ```
   flutter pub get
   ```

3. Ambil API key gratis di https://spoonacular.com/food-api.
4. Sambungkan HP Android (aktifkan USB debugging), lalu jalankan:

   ```
   flutter run --dart-define=SPOONACULAR_KEY=key_kamu
   ```

Jangan menulis API key asli di README atau di dalam kode (yang diunggah).

## Cara Menggunakan Aplikasi

1. Buka aplikasi, lewati onboarding, lalu login dengan akun kasir.
2. Tambahkan menu di tab **Menu** dan isi stoknya di tab **Stok**.
3. Buat penjualan di tab **Transaksi**: pilih menu, lanjut bayar, lalu cetak struk.
4. Terima atau tolak pesanan yang masuk di tab **Pesanan**.
5. Catat belanja lewat tombol **Catat Pengeluaran** di Beranda.
6. Lihat dan cetak laporan di tab **Laporan**.
7. Cari ide menu lewat tombol **Menu Dunia** di Beranda.
8. Tekan ikon orang di Beranda untuk membuka **Profil** atau logout.

## Catatan

Proyek ini dikerjakan pada **1 PC** agar pengerjaan tidak berat. Karena itu, riwayat commit dapat tercatat dari satu akun saja. Bagian yang belum terisi akan dilengkapi lalu di-commit.