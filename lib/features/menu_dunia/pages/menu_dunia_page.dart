import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

import '../../../core/theme/app_colors.dart';

// API key spoonacular diisi saat menjalankan aplikasi:
// flutter run --dart-define=SPOONACULAR_KEY=key_kamu
const _apiKey = String.fromEnvironment('SPOONACULAR_KEY');

class MenuDuniaPage extends StatefulWidget {
  const MenuDuniaPage({super.key});

  @override
  State<MenuDuniaPage> createState() => _MenuDuniaPageState();
}

class _MenuDuniaPageState extends State<MenuDuniaPage> {
  // Nama kategori -> parameter pencarian
  static const Map<String, Map<String, String>> _kategori = {
    '🍜 Mie': {'query': 'noodles'},
    '🍝 Pasta': {'query': 'pasta'},
    '🧆 Bakso': {'query': 'meatball'},
    '🍲 Sup': {'type': 'soup'},
    '🍗 Ayam': {'query': 'chicken'},
    '🍚 Nasi': {'query': 'rice'},
    '🥟 Camilan': {'type': 'appetizer'},
    '🍰 Dessert': {'type': 'dessert'},
    '🥤 Minuman': {'type': 'drink'},
  };

  // Hasil disimpan sementara supaya kuota API tidak cepat habis
  static final Map<String, List<dynamic>> _cache = {};

  final _cari = TextEditingController();
  String? _dipilih = '🍜 Mie';
  late Map<String, String> _filter;
  late Future<List<dynamic>> _data;

  @override
  void initState() {
    super.initState();
    _filter = _kategori[_dipilih]!;
    _data = _ambil(_filter);
  }

  @override
  void dispose() {
    _cari.dispose();
    super.dispose();
  }

  Future<List<dynamic>> _ambil(Map<String, String> filter) async {
    final kunci = filter.toString();
    if (_cache.containsKey(kunci)) return _cache[kunci]!;
    if (_apiKey.isEmpty) throw 'API key belum diisi.';

    final url = Uri.https('api.spoonacular.com', '/recipes/complexSearch', {
      ...filter,
      'number': '10',
      'addRecipeInformation': 'true',
      'addRecipeInstructions': 'true',
      'apiKey': _apiKey,
    });

    final http.Response res;
    try {
      res = await http.get(url).timeout(const Duration(seconds: 20));
    } catch (_) {
      throw 'Gagal terhubung. Periksa koneksi internet.';
    }

    if (res.statusCode == 401) throw 'API key salah.';
    if (res.statusCode == 402) throw 'Kuota harian habis. Coba lagi besok.';
    if (res.statusCode != 200) throw 'Gagal memuat (kode ${res.statusCode}).';

    final hasil = jsonDecode(res.body)['results'] as List<dynamic>;
    _cache[kunci] = hasil;
    return hasil;
  }

  void _muat(Map<String, String> filter, {String? kategori}) {
    FocusScope.of(context).unfocus();
    setState(() {
      _dipilih = kategori;
      _filter = filter;
      _data = _ambil(filter);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Menu Dunia')),
      body: Column(
        children: [
          _kepala(),
          SizedBox(
            height: 48,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              children: [
                for (final k in _kategori.entries)
                  Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: ChoiceChip(
                      label: Text(k.key),
                      selected: _dipilih == k.key,
                      showCheckmark: false,
                      selectedColor: AppColors.primary,
                      onSelected: (_) {
                        _cari.clear();
                        _muat(k.value, kategori: k.key);
                      },
                    ),
                  ),
              ],
            ),
          ),
          Expanded(child: _daftar()),
          const Padding(
            padding: EdgeInsets.all(8),
            child: Text('Data resep: spoonacular.com',
                style: TextStyle(fontSize: 12, color: AppColors.textAbu)),
          ),
        ],
      ),
    );
  }

  Widget _kepala() {
    return Container(
      margin: const EdgeInsets.fromLTRB(16, 4, 16, 8),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
            colors: [AppColors.primaryDark, AppColors.primary]),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Cari ide menu baru 🌍',
              style: TextStyle(
                  color: Colors.white,
                  fontSize: 20,
                  fontWeight: FontWeight.bold)),
          const SizedBox(height: 10),
          TextField(
            controller: _cari,
            textInputAction: TextInputAction.search,
            onSubmitted: (teks) {
              if (teks.trim().isNotEmpty) _muat({'query': teks.trim()});
            },
            decoration: InputDecoration(
              hintText: 'Ketik dalam bahasa Inggris, mis. dumpling',
              prefixIcon: const Icon(Icons.search),
              isDense: true,
              filled: true,
              fillColor: Colors.white,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(14),
                borderSide: BorderSide.none,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _daftar() {
    return FutureBuilder<List<dynamic>>(
      future: _data,
      builder: (context, snap) {
        if (snap.connectionState != ConnectionState.done) {
          return const Center(child: CircularProgressIndicator());
        }
        if (snap.hasError) {
          return Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.cloud_off,
                    size: 48, color: AppColors.textAbu),
                const SizedBox(height: 8),
                Text('${snap.error}', textAlign: TextAlign.center),
                const SizedBox(height: 8),
                OutlinedButton(
                  onPressed: () => _muat(_filter, kategori: _dipilih),
                  child: const Text('Coba Lagi'),
                ),
              ],
            ),
          );
        }
        final daftar = snap.data!;
        if (daftar.isEmpty) {
          return const Center(child: Text('Resep tidak ditemukan'));
        }
        return GridView.builder(
          padding: const EdgeInsets.all(16),
          gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
            maxCrossAxisExtent: 240,
            mainAxisExtent: 220,
            mainAxisSpacing: 12,
            crossAxisSpacing: 12,
          ),
          itemCount: daftar.length,
          itemBuilder: (_, i) => _kartu(daftar[i]),
        );
      },
    );
  }

  Widget _foto(dynamic r, double tinggi) {
    final ganti = SizedBox(
      height: tinggi,
      child: const Icon(Icons.restaurant, size: 40, color: AppColors.textAbu),
    );
    if (r['image'] == null) return ganti;
    return Image.network(
      '${r['image']}',
      height: tinggi,
      width: double.infinity,
      fit: BoxFit.cover,
      errorBuilder: (_, _, _) => ganti,
    );
  }

  Widget _kartu(dynamic r) {
    return Card(
      margin: EdgeInsets.zero,
      clipBehavior: Clip.antiAlias,
      color: Colors.white,
      elevation: 3,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
      child: InkWell(
        onTap: () => _detail(r),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _foto(r, 130),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.all(10),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('${r['title']}',
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(fontWeight: FontWeight.bold)),
                    const Spacer(),
                    Text('⏱ ${r['readyInMinutes'] ?? '-'} menit',
                        style: const TextStyle(
                            fontSize: 12, color: AppColors.primaryDark)),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // Detail resep: bahan dan cara memasak
  void _detail(dynamic r) {
    final langkah = <String>[];
    final bahan = <String>{};
    for (final bagian in (r['analyzedInstructions'] as List?) ?? []) {
      for (final s in bagian['steps'] as List) {
        langkah.add('${s['step']}');
        for (final b in (s['ingredients'] as List?) ?? []) {
          bahan.add('${b['name']}');
        }
      }
    }
    const judul = TextStyle(fontSize: 17, fontWeight: FontWeight.bold);

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      showDragHandle: true,
      builder: (_) => DraggableScrollableSheet(
        expand: false,
        initialChildSize: 0.85,
        builder: (_, gulir) => ListView(
          controller: gulir,
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(16),
              child: _foto(r, 220),
            ),
            const SizedBox(height: 12),
            Text('${r['title']}',
                style: const TextStyle(
                    fontSize: 22, fontWeight: FontWeight.bold)),
            const SizedBox(height: 6),
            Text(
                '⏱ ${r['readyInMinutes'] ?? '-'} menit   '
                '🍽 ${r['servings'] ?? '-'} porsi'),
            if (bahan.isNotEmpty) ...[
              const SizedBox(height: 16),
              const Text('Bahan utama', style: judul),
              const SizedBox(height: 8),
              Wrap(
                spacing: 6,
                runSpacing: 6,
                children: [for (final b in bahan) Chip(label: Text(b))],
              ),
            ],
            const SizedBox(height: 16),
            const Text('Cara memasak', style: judul),
            const SizedBox(height: 8),
            if (langkah.isEmpty) const Text('Langkah memasak tidak tersedia.'),
            for (var i = 0; i < langkah.length; i++)
              Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: Text('${i + 1}. ${langkah[i]}'),
              ),
          ],
        ),
      ),
    );
  }
}