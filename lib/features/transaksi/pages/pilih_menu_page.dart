import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/utils/format_rupiah.dart';
import '../../menu/models/menu_model.dart';
import '../../menu/providers/menu_provider.dart';
import '../../menu/widgets/foto_menu.dart';
import '../providers/cart_provider.dart';
import 'checkout_page.dart';

class PilihMenuPage extends StatefulWidget {
  const PilihMenuPage({super.key});

  @override
  State<PilihMenuPage> createState() => _PilihMenuPageState();
}

class _PilihMenuPageState extends State<PilihMenuPage> {
  static const _latar = Color(0xFFF6F6F8);

  int? _kategoriId; // null = semua
  String _kata = '';

  void _tambah(MenuModel m) {
    final berhasil = context.read<CartProvider>().tambah(m);
    if (!berhasil) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Stok ${m.nama} hanya ${m.stokPorsi} porsi')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final menu = context.watch<MenuProvider>();
    final cart = context.watch<CartProvider>();

    final daftar = menu.semua.where((m) {
      final cocokKategori = _kategoriId == null || m.categoryId == _kategoriId;
      final cocokNama = m.nama.toLowerCase().contains(_kata.toLowerCase());
      return cocokKategori && cocokNama;
    }).toList();

    return Scaffold(
      backgroundColor: _latar,
      appBar: AppBar(
        backgroundColor: _latar,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        title: const Text('Transaksi Baru',
            style: TextStyle(fontSize: 22, fontWeight: FontWeight.w800)),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
            child: TextField(
              onChanged: (v) => setState(() => _kata = v),
              textInputAction: TextInputAction.search,
              decoration: InputDecoration(
                hintText: 'Cari nama menu...',
                prefixIcon:
                    const Icon(Icons.search, color: AppColors.primaryDark),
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
              children: [
                _chip('Semua', _kategoriId == null,
                    () => setState(() => _kategoriId = null)),
                ...menu.kategori.map((k) => _chip(k.nama, _kategoriId == k.id,
                    () => setState(() => _kategoriId = k.id))),
              ],
            ),
          ),
          const SizedBox(height: 4),
          Expanded(
            child: daftar.isEmpty
                ? Center(
                    child: SingleChildScrollView(
                      child: Column(
                        children: [
                          Icon(Icons.restaurant_menu,
                              size: 56,
                              color: AppColors.primary.withAlpha(110)),
                          const SizedBox(height: 12),
                          const Text('Menu tidak ditemukan',
                              style: TextStyle(fontWeight: FontWeight.w600)),
                        ],
                      ),
                    ),
                  )
                : ListView.builder(
                    padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
                    itemCount: daftar.length,
                    itemBuilder: (_, i) => _baris(daftar[i], cart),
                  ),
          ),
        ],
      ),

      // Bar bawah: ringkasan keranjang
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius:
              const BorderRadius.vertical(top: Radius.circular(24)),
          boxShadow: [
            BoxShadow(color: Colors.black.withAlpha(25), blurRadius: 16),
          ],
        ),
        child: SafeArea(
          top: false,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 14, 16, 14),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text('${cart.totalItem} item dipilih',
                          style: const TextStyle(
                              fontSize: 12, color: AppColors.textAbu)),
                      Text(formatRupiah(cart.total),
                          style: const TextStyle(
                              fontSize: 21,
                              fontWeight: FontWeight.w800,
                              color: AppColors.primaryDark)),
                    ],
                  ),
                ),
                ElevatedButton.icon(
                  onPressed: cart.kosong
                      ? null
                      : () => Navigator.push(
                            context,
                            MaterialPageRoute(
                                builder: (_) => const CheckoutPage()),
                          ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    foregroundColor: Colors.white,
                    minimumSize: const Size(0, 50),
                    padding: const EdgeInsets.symmetric(horizontal: 22),
                    shape: const StadiumBorder(),
                  ),
                  icon: const Icon(Icons.arrow_forward),
                  label: const Text('Lihat Pesanan',
                      style: TextStyle(fontWeight: FontWeight.w700)),
                ),
              ],
            ),
          ),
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

  Widget _chip(String label, bool terpilih, VoidCallback onTap) {
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: ChoiceChip(
        label: Text(label),
        selected: terpilih,
        onSelected: (_) => onTap(),
        selectedColor: AppColors.primary,
        backgroundColor: Colors.white,
        shape: const StadiumBorder(),
        side: BorderSide(
            color: terpilih ? AppColors.primary : Colors.black.withAlpha(20)),
        labelStyle: TextStyle(
            color: terpilih ? Colors.white : Colors.black87,
            fontWeight: FontWeight.w600),
        showCheckmark: false,
      ),
    );
  }

  Widget _baris(MenuModel m, CartProvider cart) {
    final qty = cart.qtyDari(m);
    final habis = m.stokPorsi <= 0;

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: qty > 0 ? AppColors.primary : Colors.transparent,
          width: 1.6,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withAlpha(12),
            blurRadius: 14,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Opacity(
            opacity: habis ? 0.4 : 1,
            child: ClipRRect(
              borderRadius: BorderRadius.circular(14),
              child: FotoMenu(path: m.foto, ukuran: 84),
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(m.nama,
                    style: const TextStyle(
                        fontSize: 16, fontWeight: FontWeight.w700)),
                const SizedBox(height: 2),
                Text(habis ? 'Stok habis' : 'Sisa ${m.stokPorsi} porsi',
                    style: TextStyle(
                        fontSize: 12,
                        color: habis ? AppColors.error : AppColors.textAbu)),
                const SizedBox(height: 8),
                SizedBox(
                  width: double.infinity,
                  child: Wrap(
                    alignment: WrapAlignment.spaceBetween,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    spacing: 8,
                    runSpacing: 4,
                    children: [
                      Text(formatRupiah(m.hargaJual),
                          style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w800,
                              color: AppColors.primaryDark)),
                      _aksi(m, qty, habis),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // Tombol Tambah, pengatur jumlah, atau label Habis
  Widget _aksi(MenuModel m, int qty, bool habis) {
    if (habis) {
      return Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
        decoration: BoxDecoration(
          color: AppColors.errorBg,
          borderRadius: BorderRadius.circular(20),
        ),
        child: const Text('Habis',
            style: TextStyle(
                color: AppColors.error, fontWeight: FontWeight.bold)),
      );
    }

    if (qty == 0) {
      return ElevatedButton.icon(
        onPressed: () => _tambah(m),
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.primary,
          foregroundColor: Colors.white,
          elevation: 0,
          minimumSize: const Size(0, 40),
          shape: const StadiumBorder(),
        ),
        icon: const Icon(Icons.add, size: 18),
        label: const Text('Tambah',
            style: TextStyle(fontWeight: FontWeight.w700)),
      );
    }

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        IconButton.filledTonal(
          onPressed: () => context.read<CartProvider>().kurang(m),
          style: IconButton.styleFrom(
            backgroundColor: AppColors.primary.withAlpha(30),
            foregroundColor: AppColors.primaryDark,
          ),
          icon: const Icon(Icons.remove, size: 18),
        ),
        SizedBox(
          width: 32,
          child: Text('$qty',
              textAlign: TextAlign.center,
              style:
                  const TextStyle(fontSize: 17, fontWeight: FontWeight.w800)),
        ),
        IconButton.filled(
          onPressed: () => _tambah(m),
          style: IconButton.styleFrom(
            backgroundColor: AppColors.primary,
            foregroundColor: Colors.white,
          ),
          icon: const Icon(Icons.add, size: 18),
        ),
      ],
    );
  }
}