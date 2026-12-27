// lib/features/menu/pages/menu_spoonacular_page.dart
//
// Halaman "Menu dari Spoonacular": mencari menu lewat Spoonacular API
// (endpoint Search Menu Items, tanpa resep) lalu menambahkannya ke daftar menu.
//
// API key TIDAK ditulis di kode. Berikan saat menjalankan atau membangun aplikasi:
//   flutter run --dart-define=SPOONACULAR_API_KEY=KUNCI_KAMU
//   flutter build apk --dart-define=SPOONACULAR_API_KEY=KUNCI_KAMU

import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:http/http.dart' as http;
import 'package:provider/provider.dart';
import '../../../core/theme/app_colors.dart';
import '../models/category_model.dart';
import '../models/menu_model.dart';
import '../providers/menu_provider.dart';

/// Satu menu hasil pencarian Spoonacular.
class _ItemSpoon {
  final int id;
  final String judul;
  final String restoran;
  final String gambar;

  const _ItemSpoon({
    required this.id,
    required this.judul,
    required this.restoran,
    required this.gambar,
  });

  factory _ItemSpoon.dariJson(Map<String, dynamic> j) {
    return _ItemSpoon(
      id: (j['id'] as num).toInt(),
      judul: (j['title'] ?? '').toString(),
      restoran: (j['restaurantChain'] ?? '').toString(),
      gambar: (j['image'] ?? '').toString(),
    );
  }
}

class _GalatApi implements Exception {
  final String pesan;
  const _GalatApi(this.pesan);
}

class _PilihanTambah {
  final int harga;
  final int kategoriId;
  const _PilihanTambah(this.harga, this.kategoriId);
}

class MenuSpoonacularPage extends StatefulWidget {
  const MenuSpoonacularPage({super.key});

  @override
  State<MenuSpoonacularPage> createState() => _MenuSpoonacularPageState();
}

class _MenuSpoonacularPageState extends State<MenuSpoonacularPage> {
  static const _latar = Color(0xFFF6F6F8);
  static const _apiKey = String.fromEnvironment('SPOONACULAR_API_KEY');
  static const _saran = ['noodle', 'meatball', 'fried rice', 'iced tea', 'coffee'];

  final _cariCtrl = TextEditingController();

  List<_ItemSpoon> _hasil = [];
  bool _memuat = false;
  bool _pernahCari = false;
  String? _galat;

  final Set<int> _sudahDitambah = {};
  final Set<int> _sedangMenambah = {};

  @override
  void dispose() {
    _cariCtrl.dispose();
    super.dispose();
  }

  void _snack(String teks) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(teks)));
  }

  /* ---------------- Panggil API ---------------- */

  Future<void> _cariMenu([String? teks]) async {
    final kata = (teks ?? _cariCtrl.text).trim();
    if (kata.isEmpty) return;
    FocusScope.of(context).unfocus();

    if (_apiKey.isEmpty) {
      setState(() {
        _pernahCari = true;
        _galat = 'API key Spoonacular belum diisi. Jalankan aplikasi dengan '
            '--dart-define=SPOONACULAR_API_KEY=KUNCI_KAMU';
      });
      return;
    }

    setState(() {
      _memuat = true;
      _galat = null;
      _pernahCari = true;
    });

    try {
      final uri = Uri.https('api.spoonacular.com', '/food/menuItems/search', {
        'query': kata,
        'number': '20',
        'apiKey': _apiKey,
      });
      final res = await http.get(uri).timeout(const Duration(seconds: 15));

      if (res.statusCode == 401 || res.statusCode == 403) {
        throw const _GalatApi('API key tidak valid.');
      }
      if (res.statusCode == 402 || res.statusCode == 429) {
        throw const _GalatApi('Kuota API habis. Coba lagi nanti.');
      }
      if (res.statusCode != 200) {
        throw _GalatApi('Gagal memuat menu (kode ${res.statusCode}).');
      }

      final json = jsonDecode(res.body) as Map<String, dynamic>;
      final daftar = (json['menuItems'] as List<dynamic>? ?? [])
          .map((e) => _ItemSpoon.dariJson(e as Map<String, dynamic>))
          .where((e) => e.judul.isNotEmpty)
          .toList();

      if (!mounted) return;
      setState(() {
        _hasil = daftar;
        _memuat = false;
      });
    } on _GalatApi catch (e) {
      if (!mounted) return;
      setState(() {
        _galat = e.pesan;
        _hasil = [];
        _memuat = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _galat = 'Tidak bisa terhubung ke Spoonacular. Periksa koneksi internet.';
        _hasil = [];
        _memuat = false;
      });
    }
  }

  /* ---------------- Tambah ke daftar menu ---------------- */

  Future<void> _tambah(_ItemSpoon item) async {
    final provider = context.read<MenuProvider>();

    if (provider.kategori.isEmpty) {
      _snack('Belum ada kategori menu.');
      return;
    }

    // Lembar kecil: hanya harga dan kategori (nama dan foto sudah dari API)
    final pilihan = await showModalBottomSheet<_PilihanTambah>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (_) => _SheetTambah(item: item, kategori: provider.kategori),
    );
    if (pilihan == null || !mounted) return;

    setState(() => _sedangMenambah.add(item.id));
    try {
      await provider.simpan(MenuModel(
        categoryId: pilihan.kategoriId,
        nama: item.judul,
        hargaJual: pilihan.harga,
        hargaModal: 0,
        foto: item.gambar.isEmpty ? null : item.gambar,
      ));
      if (!mounted) return;
      setState(() => _sudahDitambah.add(item.id));
      _snack('"${item.judul}" ditambahkan ke daftar menu');
    } catch (e) {
      if (!mounted) return;
      _snack('Gagal menambah menu: $e');
    } finally {
      if (mounted) setState(() => _sedangMenambah.remove(item.id));
    }
  }

  /* ---------------- Tampilan ---------------- */

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _latar,
      appBar: AppBar(
        backgroundColor: _latar,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        title: const Text('Menu dari Spoonacular',
            style: TextStyle(fontSize: 22, fontWeight: FontWeight.w800)),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 10),
            child: TextField(
              controller: _cariCtrl,
              onSubmitted: _cariMenu,
              textInputAction: TextInputAction.search,
              decoration: InputDecoration(
                hintText: 'Cari menu (bahasa Inggris)...',
                prefixIcon:
                    const Icon(Icons.search, color: AppColors.primaryDark),
                suffixIcon: IconButton(
                  icon: const Icon(Icons.arrow_forward,
                      color: AppColors.primaryDark),
                  onPressed: _cariMenu,
                ),
                filled: true,
                fillColor: Colors.white,
                contentPadding: const EdgeInsets.symmetric(vertical: 14),
                enabledBorder: _garisCari(Colors.black.withAlpha(15)),
                focusedBorder: _garisCari(AppColors.primary),
              ),
            ),
          ),
          SizedBox(
            height: 44,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              children: _saran
                  .map((s) => Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: ActionChip(
                          label: Text(s),
                          onPressed: () {
                            _cariCtrl.text = s;
                            _cariMenu(s);
                          },
                          backgroundColor: Colors.white,
                          shape: const StadiumBorder(),
                          side: BorderSide(color: Colors.black.withAlpha(20)),
                          labelStyle:
                              const TextStyle(fontWeight: FontWeight.w600),
                        ),
                      ))
                  .toList(),
            ),
          ),
          const SizedBox(height: 4),
          Expanded(child: _isi()),
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Text('Data menu: spoonacular.com',
                style: TextStyle(
                    fontSize: 11, color: Colors.black.withAlpha(110))),
          ),
        ],
      ),
    );
  }

  Widget _isi() {
    if (_memuat) {
      return const Center(
          child: CircularProgressIndicator(color: AppColors.primary));
    }
    if (_galat != null) {
      return _info(Icons.error_outline, _galat!,
          warna: AppColors.error, aksi: _cariMenu);
    }
    if (!_pernahCari) {
      return _info(Icons.search,
          'Cari menu lalu tambahkan ke daftar menumu dengan satu langkah.');
    }
    if (_hasil.isEmpty) {
      return _info(Icons.restaurant_menu, 'Menu tidak ditemukan');
    }
    return ListView.builder(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
      itemCount: _hasil.length,
      itemBuilder: (_, i) => _kartu(_hasil[i]),
    );
  }

  Widget _info(IconData ikon, String teks,
      {Color? warna, VoidCallback? aksi}) {
    final w = warna ?? AppColors.primary.withAlpha(130);
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(ikon, size: 56, color: w),
            const SizedBox(height: 12),
            Text(teks,
                textAlign: TextAlign.center,
                style:
                    const TextStyle(fontSize: 15, fontWeight: FontWeight.w600)),
            if (aksi != null) ...[
              const SizedBox(height: 12),
              OutlinedButton(onPressed: aksi, child: const Text('Coba lagi')),
            ],
          ],
        ),
      ),
    );
  }

  OutlineInputBorder _garisCari(Color warna) {
    return OutlineInputBorder(
      borderRadius: BorderRadius.circular(28),
      borderSide: BorderSide(color: warna, width: 1.4),
    );
  }

  Widget _fotoKosong() {
    return Container(
      width: 72,
      height: 72,
      color: const Color(0xFFE5E7EB),
      child: const Icon(Icons.ramen_dining, color: Colors.grey),
    );
  }

  Widget _kartu(_ItemSpoon item) {
    final sudah = _sudahDitambah.contains(item.id);
    final proses = _sedangMenambah.contains(item.id);

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withAlpha(12),
            blurRadius: 14,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Row(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(14),
            child: item.gambar.isEmpty
                ? _fotoKosong()
                : Image.network(
                    item.gambar,
                    width: 72,
                    height: 72,
                    fit: BoxFit.cover,
                    errorBuilder: (_, __, ___) => _fotoKosong(),
                    loadingBuilder: (_, child, progres) =>
                        progres == null ? child : _fotoKosong(),
                  ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(item.judul,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                        fontSize: 15, fontWeight: FontWeight.w700)),
                if (item.restoran.isNotEmpty) ...[
                  const SizedBox(height: 2),
                  Text(item.restoran,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                          fontSize: 12, color: Colors.black54)),
                ],
              ],
            ),
          ),
          const SizedBox(width: 8),
          sudah ? _labelSudah() : _tombolTambah(item, proses),
        ],
      ),
    );
  }

  Widget _labelSudah() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: AppColors.primaryDark.withAlpha(26),
        borderRadius: BorderRadius.circular(20),
      ),
      child: const Text('Ditambahkan',
          style: TextStyle(
              color: AppColors.primaryDark,
              fontSize: 12,
              fontWeight: FontWeight.w700)),
    );
  }

  Widget _tombolTambah(_ItemSpoon item, bool proses) {
    return TextButton.icon(
      onPressed: proses ? null : () => _tambah(item),
      icon: proses
          ? const SizedBox(
              width: 16,
              height: 16,
              child: CircularProgressIndicator(strokeWidth: 2))
          : const Icon(Icons.add, size: 18),
      label: const Text('Tambah',
          style: TextStyle(fontWeight: FontWeight.w700)),
      style: TextButton.styleFrom(
        foregroundColor: AppColors.primaryDark,
        backgroundColor: AppColors.primaryDark.withAlpha(20),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
    );
  }
}

/// Lembar kecil: hanya meminta harga dan kategori.
class _SheetTambah extends StatefulWidget {
  final _ItemSpoon item;
  final List<CategoryModel> kategori;

  const _SheetTambah({required this.item, required this.kategori});

  @override
  State<_SheetTambah> createState() => _SheetTambahState();
}

class _SheetTambahState extends State<_SheetTambah> {
  final _hargaCtrl = TextEditingController();
  late int _kategoriId = widget.kategori.first.id;

  int get _harga => int.tryParse(_hargaCtrl.text) ?? 0;

  @override
  void dispose() {
    _hargaCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.fromLTRB(
          20, 16, 20, 20 + MediaQuery.of(context).viewInsets.bottom),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: Colors.black.withAlpha(30),
                  borderRadius: BorderRadius.circular(4),
                ),
              ),
            ),
            const SizedBox(height: 16),
            Text(widget.item.judul,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style:
                    const TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
            const SizedBox(height: 4),
            const Text(
              'Nama dan foto diambil dari Spoonacular. Tentukan harga jualnya.',
              style: TextStyle(fontSize: 13, color: Colors.black54),
            ),
            const SizedBox(height: 16),
            const Text('Harga jual',
                style: TextStyle(fontWeight: FontWeight.w700)),
            const SizedBox(height: 6),
            TextField(
              controller: _hargaCtrl,
              autofocus: true,
              keyboardType: TextInputType.number,
              inputFormatters: [FilteringTextInputFormatter.digitsOnly],
              onChanged: (_) => setState(() {}),
              decoration: InputDecoration(
                prefixText: 'Rp ',
                hintText: 'Contoh: 12000',
                filled: true,
                fillColor: const Color(0xFFF6F6F8),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                  borderSide: BorderSide.none,
                ),
              ),
            ),
            const SizedBox(height: 16),
            const Text('Kategori',
                style: TextStyle(fontWeight: FontWeight.w700)),
            const SizedBox(height: 6),
            Wrap(
              spacing: 8,
              runSpacing: 4,
              children: widget.kategori
                  .map((k) => ChoiceChip(
                        label: Text(k.nama),
                        selected: _kategoriId == k.id,
                        onSelected: (_) => setState(() => _kategoriId = k.id),
                        selectedColor: AppColors.primary,
                        backgroundColor: Colors.white,
                        shape: const StadiumBorder(),
                        showCheckmark: false,
                        labelStyle: TextStyle(
                          color: _kategoriId == k.id
                              ? Colors.white
                              : Colors.black87,
                          fontWeight: FontWeight.w600,
                        ),
                      ))
                  .toList(),
            ),
            const SizedBox(height: 20),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: _harga > 0
                    ? () => Navigator.pop(
                        context, _PilihanTambah(_harga, _kategoriId))
                    : null,
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: const StadiumBorder(),
                ),
                child: const Text('Tambah ke menu',
                    style:
                        TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
