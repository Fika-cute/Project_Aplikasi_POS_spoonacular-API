# Anggota Kelompok
# 1. Heema Kama Empi Baijani    240441100001
# 2. Fika Nurlaila              240441100008
# 3. Istikhomah                 240441100069

# Amore POS

Aplikasi kasir untuk **Mie Ayam & Bakso Amore**. Aplikasi ini membantu kasir mengelola transaksi, pesanan, menu, stok, pengeluaran, dan laporan penjualan. Data utama aplikasi tersimpan di Firebase sehingga dapat digunakan bersama perangkat yang terhubung ke proyek yang sama.

## Fitur

- **Login kasir** menggunakan Firebase Authentication, termasuk reset dan ganti password.
- **Dashboard** berisi omzet, jumlah porsi terjual, perkiraan untung, sisa uang setelah pengeluaran, grafik penjualan 7 hari, dan menu terlaris.
- **Transaksi kasir** dengan keranjang, pengecekan stok, pembayaran tunai, perhitungan kembalian, nomor antrean, dan cetak nota.
- **Pesanan masuk** dari layanan web: terima dan proses pesanan, tandai sudah diterima pelanggan, bayar, atau batalkan.
- **Kelola menu**: tambah, ubah, cari, filter kategori, atur harga dan modal bahan, serta pilih foto dari kamera atau galeri.
- **Kelola stok** dengan filter status, penyesuaian jumlah, dan pencatatan riwayat perubahan stok.
- **Catat pengeluaran** dan lihat total berdasarkan rentang waktu.
- **Laporan penjualan** berdasarkan rentang tanggal, dengan ekspor PDF dan Excel serta cetak laporan stok dalam PDF.
- **Menu Dunia** untuk mencari inspirasi resep melalui Spoonacular.

## Teknologi yang digunakan

- **Flutter** dan **Dart** untuk aplikasi dan antarmuka Material 3.
- **Provider** untuk pengelolaan state.
- **Firebase Authentication** untuk autentikasi kasir.
- **Cloud Firestore** untuk data menu, transaksi, stok, pesanan, dan pengeluaran.
- **sqflite** dan **path** tersedia untuk helper database SQLite lokal. Namun, alur utama fitur saat ini menggunakan Firebase.
- **Spoonacular API** untuk pencarian resep pada fitur Menu Dunia.
- Paket pendukung: `image_picker`, `pdf`, `printing`, `excel`, `share_plus`, `path_provider`, `http`, `crypto`, dan `cupertino_icons`.

## Menjalankan aplikasi

### Prasyarat

- Flutter SDK yang sesuai dengan batas versi di [`pubspec.yaml`](<C:/Aplikasi Kasir/kasir_app/pubspec.yaml>).
- Proyek Firebase yang telah dikonfigurasi untuk aplikasi ini.
- API key Spoonacular jika ingin menggunakan fitur Menu Dunia.

### Langkah

1. Ambil dependensi:

   ```bash
   flutter pub get