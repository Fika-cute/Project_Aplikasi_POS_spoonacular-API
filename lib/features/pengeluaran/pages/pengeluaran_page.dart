import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/utils/format_rupiah.dart';
import '../../../core/utils/format_tanggal.dart';
import '../models/pengeluaran_model.dart';
import '../providers/pengeluaran_provider.dart';
import 'pengeluaran_form_page.dart';

class PengeluaranPage extends StatefulWidget {
  const PengeluaranPage({super.key});

  @override
  State<PengeluaranPage> createState() => _PengeluaranPageState();
}

class _PengeluaranPageState extends State<PengeluaranPage> {
  static const _latar = Color(0xFFF6F6F8);

  @override
  void initState() {
    super.initState();
    // Selalu tampilkan data terbaru saat halaman dibuka
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<PengeluaranProvider>().muat();
    });
  }

  Future<void> _catat() async {
    final berhasil = await Navigator.push<bool>(
      context,
      MaterialPageRoute(builder: (_) => const PengeluaranFormPage()),
    );
    if (berhasil == true && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Pengeluaran berhasil dicatat')),
      );
    }
  }

  Future<void> _hapus(PengeluaranModel p) async {
    final yakin = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: Colors.white,
        surfaceTintColor: Colors.transparent,
        shape:
            RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        icon: const Icon(Icons.delete_outline,
            size: 40, color: AppColors.error),
        title: const Text('Hapus catatan ini?',
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
        content: Text('${p.kategori} - ${formatRupiah(p.jumlah)}',
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 18)),
        actionsAlignment: MainAxisAlignment.center,
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            style: TextButton.styleFrom(foregroundColor: AppColors.textGelap),
            child: const Text('Batal', style: TextStyle(fontSize: 18)),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: TextButton.styleFrom(backgroundColor: AppColors.errorBg),
            child: const Text('Ya, Hapus',
                style: TextStyle(fontSize: 18, color: AppColors.error)),
          ),
        ],
      ),
    );

    if (yakin != true || !mounted) return;
    await context.read<PengeluaranProvider>().hapus(p.id);
  }

  @override
  Widget build(BuildContext context) {
    final p = context.watch<PengeluaranProvider>();

    return Scaffold(
      backgroundColor: _latar,
      appBar: AppBar(
        backgroundColor: _latar,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        title: const Text('Pengeluaran',
            style: TextStyle(fontSize: 22, fontWeight: FontWeight.w800)),
      ),
      body: Column(
        children: [
          // Total pengeluaran
          Container(
            width: double.infinity,
            margin: const EdgeInsets.fromLTRB(16, 8, 16, 0),
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: AppColors.errorBg,
              borderRadius: BorderRadius.circular(22),
              border: Border.all(color: AppColors.error.withAlpha(40)),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Total Pengeluaran (${p.rentang.label})',
                          style: const TextStyle(
                              fontSize: 15, color: AppColors.textAbu)),
                      const SizedBox(height: 4),
                      FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Text(formatRupiah(p.total),
                            style: const TextStyle(
                                fontSize: 30,
                                fontWeight: FontWeight.w800,
                                color: AppColors.error)),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 12),
                const CircleAvatar(
                  radius: 26,
                  backgroundColor: Colors.white,
                  child: Icon(Icons.account_balance_wallet_outlined,
                      color: AppColors.error, size: 28),
                ),
              ],
            ),
          ),

          // Pilihan rentang waktu
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
            child: SizedBox(
              width: double.infinity,
              child: Wrap(
                spacing: 8,
                children: RentangPengeluaran.values.map((r) {
                  final terpilih = p.rentang == r;
                  return ChoiceChip(
                    label: Text(r.label, style: const TextStyle(fontSize: 15)),
                    selected: terpilih,
                    selectedColor: AppColors.primary,
                    backgroundColor: Colors.white,
                    shape: const StadiumBorder(),
                    side: BorderSide(
                        color: terpilih
                            ? AppColors.primary
                            : Colors.black.withAlpha(20)),
                    labelStyle: TextStyle(
                        color: terpilih ? Colors.white : Colors.black87,
                        fontWeight: FontWeight.w600),
                    showCheckmark: false,
                    onSelected: (_) => p.pilih(r),
                  );
                }).toList(),
              ),
            ),
          ),

          // Daftar
          Expanded(
            child: p.data.isEmpty
                ? Center(
                    child: SingleChildScrollView(
                      child: Column(
                        children: [
                          Icon(Icons.receipt_long_outlined,
                              size: 60,
                              color: AppColors.textAbu.withAlpha(130)),
                          const SizedBox(height: 12),
                          const Text('Belum ada pengeluaran',
                              style: TextStyle(
                                  fontSize: 18, color: AppColors.textAbu)),
                        ],
                      ),
                    ),
                  )
                : ListView.builder(
                    padding: const EdgeInsets.fromLTRB(16, 8, 16, 100),
                    itemCount: p.data.length,
                    itemBuilder: (_, i) => _baris(p.data[i]),
                  ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _catat,
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        elevation: 3,
        shape: const StadiumBorder(),
        icon: const Icon(Icons.add, size: 28),
        label: const Text('Catat Pengeluaran',
            style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold)),
      ),
    );
  }

  Widget _baris(PengeluaranModel p) {
    final ikon = kategoriPengeluaran[p.kategori] ?? Icons.more_horiz;

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.fromLTRB(14, 14, 4, 14),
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
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: AppColors.primary.withAlpha(30),
              borderRadius: BorderRadius.circular(14),
            ),
            child: Icon(ikon, color: AppColors.primaryDark),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(p.kategori,
                    style: const TextStyle(
                        fontSize: 17, fontWeight: FontWeight.bold)),
                if (p.keterangan.isNotEmpty)
                  Text(p.keterangan, style: const TextStyle(fontSize: 15)),
                const SizedBox(height: 2),
                Text(tanggalPendek(p.tanggal),
                    style: const TextStyle(
                        fontSize: 13, color: AppColors.textAbu)),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Text(formatRupiah(p.jumlah),
              style: const TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.w800,
                  color: AppColors.error)),
          IconButton(
            onPressed: () => _hapus(p),
            tooltip: 'Hapus',
            icon: const Icon(Icons.delete_outline, color: AppColors.textAbu),
          ),
        ],
      ),
    );
  }
}