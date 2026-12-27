import 'dart:io';

import 'package:flutter/material.dart';
import 'package:path_provider/path_provider.dart';

import '../../core/theme/app_colors.dart';

class OnboardingPage extends StatefulWidget {
  const OnboardingPage({super.key});

  // Penanda berupa file kecil: kalau ada, onboarding sudah pernah dilihat
  static Future<File> _penanda() async {
    final dir = await getApplicationDocumentsDirectory();
    return File('${dir.path}/onboarding_selesai.txt');
  }

  static Future<bool> sudahDilihat() async => (await _penanda()).exists();

  @override
  State<OnboardingPage> createState() => _OnboardingPageState();
}

class _OnboardingPageState extends State<OnboardingPage> {
  final _ctrl = PageController();
  int _halaman = 0;

  static const _isi = [
    (
      Icons.point_of_sale,
      'Transaksi Cepat',
      'Pilih menu, hitung total, dan cetak struk dengan mudah.'
    ),
    (
      Icons.inventory_2_outlined,
      'Pantau Stok',
      'Lihat stok porsi dan menu yang sudah habis.'
    ),
    (
      Icons.bar_chart,
      'Laporan Penjualan',
      'Cek omzet, pengeluaran, dan menu terlaris.'
    ),
  ];

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  Future<void> _selesai() async {
    try {
      await (await OnboardingPage._penanda()).writeAsString('ya');
    } catch (_) {
      // Gagal menyimpan tidak boleh menghalangi login
    }
    if (mounted) Navigator.pushReplacementNamed(context, '/login');
  }

  @override
  Widget build(BuildContext context) {
    final terakhir = _halaman == _isi.length - 1;

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            Align(
              alignment: Alignment.centerRight,
              child: TextButton(
                  onPressed: _selesai, child: const Text('Lewati')),
            ),
            Expanded(
              child: PageView.builder(
                controller: _ctrl,
                itemCount: _isi.length,
                onPageChanged: (i) => setState(() => _halaman = i),
                itemBuilder: (_, i) {
                  final (ikon, judul, teks) = _isi[i];
                  return Center(
                    child: SingleChildScrollView(
                      padding: const EdgeInsets.all(32),
                      child: Column(
                        children: [
                          CircleAvatar(
                            radius: 80,
                            backgroundColor: AppColors.primary,
                            child:
                                Icon(ikon, size: 80, color: Colors.white),
                          ),
                          const SizedBox(height: 32),
                          Text(judul,
                              textAlign: TextAlign.center,
                              style: const TextStyle(
                                  fontSize: 26,
                                  fontWeight: FontWeight.bold)),
                          const SizedBox(height: 12),
                          Text(teks,
                              textAlign: TextAlign.center,
                              style: const TextStyle(
                                  fontSize: 16, color: AppColors.textAbu)),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
            // Titik penunjuk halaman
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                for (var i = 0; i < _isi.length; i++)
                  AnimatedContainer(
                    duration: const Duration(milliseconds: 250),
                    margin: const EdgeInsets.symmetric(horizontal: 4),
                    width: _halaman == i ? 24 : 8,
                    height: 8,
                    decoration: BoxDecoration(
                      color: _halaman == i
                          ? AppColors.primaryDark
                          : Colors.black12,
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
              ],
            ),
            Padding(
              padding: const EdgeInsets.all(24),
              child: SizedBox(
                width: double.infinity,
                height: 54,
                child: ElevatedButton(
                  onPressed: terakhir
                      ? _selesai
                      : () => _ctrl.nextPage(
                            duration: const Duration(milliseconds: 300),
                            curve: Curves.easeOut,
                          ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    foregroundColor: Colors.white,
                  ),
                  child: Text(terakhir ? 'Mulai' : 'Lanjut',
                      style: const TextStyle(
                          fontSize: 18, fontWeight: FontWeight.bold)),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}