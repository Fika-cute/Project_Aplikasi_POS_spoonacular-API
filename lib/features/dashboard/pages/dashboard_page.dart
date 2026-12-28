import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/utils/format_rupiah.dart';
import '../../../core/utils/format_tanggal.dart';
import '../../../core/widgets/logo_amore.dart';
import '../../auth/providers/auth_provider.dart';
import '../../pengeluaran/pages/pengeluaran_page.dart';
import '../models/dashboard_data.dart';
import '../providers/dashboard_provider.dart';
import '../../auth/pages/ganti_password_page.dart';
import '../../auth/pages/profile_page.dart';
import '../../menu_dunia/pages/menu_dunia_page.dart';

class DashboardPage extends StatelessWidget {
  final VoidCallback onTransaksiBaru;
  const DashboardPage({super.key, required this.onTransaksiBaru});

  static const _latar = Color(0xFFF6F6F8);

  Future<void> _logout(BuildContext context) async {
    final yakin = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: Colors.white,
        surfaceTintColor: Colors.transparent,
        shape:
            RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        title: const Text('Keluar dari aplikasi?',
            style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
        content: const Text('Anda harus login lagi setelah keluar.',
            style: TextStyle(fontSize: 18)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Batal', style: TextStyle(fontSize: 18)),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Ya, Keluar',
                style: TextStyle(fontSize: 18, color: AppColors.error)),
          ),
        ],
      ),
    );

    if (yakin != true || !context.mounted) return;

    await context.read<AuthProvider>().logout();
    if (!context.mounted) return;
    Navigator.pushNamedAndRemoveUntil(context, '/login', (route) => false);
  }

  Future<void> _bukaPengeluaran(BuildContext context) async {
    await Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const PengeluaranPage()),
    );
    if (context.mounted) context.read<DashboardProvider>().muat();
  }

  // Gaya kartu yang dipakai di seluruh dashboard
  BoxDecoration _hias([Color warna = Colors.white]) {
    return BoxDecoration(
      color: warna,
      borderRadius: BorderRadius.circular(20),
      boxShadow: [
        BoxShadow(
          color: Colors.black.withAlpha(12),
          blurRadius: 14,
          offset: const Offset(0, 5),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final user = context.watch<AuthProvider>().user;
    final p = context.watch<DashboardProvider>();
    final d = p.data;

    return Scaffold(
      backgroundColor: _latar,
      appBar: AppBar(
        backgroundColor: _latar,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        title: Row(
          children: [
            const LogoAmore(ukuran: 40),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Amore POS',
                      style: TextStyle(
                          fontSize: 19, fontWeight: FontWeight.w800)),
                  Text(user?.nama ?? user?.username ?? 'Kasir',
                      style: const TextStyle(
                          fontSize: 12, color: AppColors.textAbu)),
                ],
              ),
            ),
          ],
        ),
        actions: [
          PopupMenuButton<String>(
            icon: const CircleAvatar(
              radius: 17,
              backgroundColor: AppColors.primaryDark,
              child: Icon(Icons.person, size: 19, color: Colors.white),
            ),
            shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16)),
            onSelected: (v) {
              if (v == 'password') {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                      builder: (_) => const GantiPasswordPage()),
                );
              }
              if (v == 'profil') {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const ProfilePage()),
                );
              }
              if (v == 'logout') _logout(context);
            },
            itemBuilder: (_) => const [
              PopupMenuItem(
                value: 'profil',
                child: Row(
                  children: [
                    Icon(Icons.person_outline, size: 18),
                    SizedBox(width: 8),
                    Text('Profil'),
                  ],
                ),
              ),
              PopupMenuItem(
                value: 'password',
                child: Row(
                  children: [
                    Icon(Icons.lock_reset, size: 18),
                    SizedBox(width: 8),
                    Text('Ganti Password'),
                  ],
                ),
              ),
              PopupMenuItem(
                value: 'logout',
                child: Row(
                  children: [
                    Icon(Icons.logout, size: 18),
                    SizedBox(width: 8),
                    Text('Logout'),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: p.muat,
        color: AppColors.primary,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
          children: [
            Row(
              children: [
                const Icon(Icons.calendar_today_outlined,
                    size: 14, color: AppColors.textAbu),
                const SizedBox(width: 6),
                Text(tanggalLengkap(DateTime.now()),
                    style: const TextStyle(color: AppColors.textAbu)),
              ],
            ),
            const SizedBox(height: 12),

            // Tombol transaksi baru
            SizedBox(
              height: 60,
              child: ElevatedButton.icon(
                onPressed: onTransaksiBaru,
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  foregroundColor: Colors.white,
                  elevation: 3,
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(18)),
                ),
                icon: const Icon(Icons.add_circle_outline, size: 26),
                label: const Text('Transaksi Baru (Kasir)',
                    style:
                        TextStyle(fontSize: 17, fontWeight: FontWeight.w800)),
              ),
            ),
            const SizedBox(height: 12),

            // Tombol pengeluaran dan menu dunia
            Row(
              children: [
                Expanded(
                  child: _pintasan(
                    Icons.shopping_basket_outlined,
                    'Catat Pengeluaran',
                    AppColors.error,
                    () => _bukaPengeluaran(context),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _pintasan(
                    Icons.public,
                    'Menu Dunia',
                    AppColors.primaryDark,
                    () => Navigator.push(
                      context,
                      MaterialPageRoute(
                          builder: (_) => const MenuDuniaPage()),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),

            // Dua kartu ringkasan
            IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Expanded(child: _kartuOmzet(d)),
                  const SizedBox(width: 12),
                  Expanded(child: _kartuPorsi(d)),
                ],
              ),
            ),
            const SizedBox(height: 14),
            _kartuBersih(d),
            const SizedBox(height: 14),
            _grafik(d),
            const SizedBox(height: 14),
            _terlaris(d),
          ],
        ),
      ),
    );
  }

  Widget _pintasan(
      IconData ikon, String teks, Color warna, VoidCallback onTap) {
    return OutlinedButton(
      onPressed: onTap,
      style: OutlinedButton.styleFrom(
        foregroundColor: warna,
        backgroundColor: Colors.white,
        side: BorderSide(color: warna.withAlpha(90)),
        padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 8),
        shape:
            RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
      ),
      child: Column(
        children: [
          Icon(ikon, size: 26),
          const SizedBox(height: 6),
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(teks,
                style: const TextStyle(
                    fontSize: 14, fontWeight: FontWeight.w700)),
          ),
        ],
      ),
    );
  }

  Widget _kartuBersih(DashboardData d) {
    const target = 30; // target untung (persen dari penjualan)
    final persen = d.persenUntungHariIni;
    final capaiTarget = (persen ?? 0) >= target;

    return Column(
      children: [
        IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(
                child: _kartuAngka(
                  judul: 'Perkiraan Untung',
                  nilai: d.perkiraanUntungHariIni,
                  keterangan: persen == null
                      ? 'Belum ada penjualan'
                      : '$persen% dari penjualan (target $target%)',
                  warna: capaiTarget || persen == null
                      ? const Color(0xFFDCFCE7)
                      : const Color(0xFFFEF3C7),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _kartuAngka(
                  judul: 'Sisa Uang',
                  nilai: d.sisaUangHariIni,
                  keterangan:
                      'Penjualan dikurangi pengeluaran ${formatRupiah(d.pengeluaranHariIni)}',
                  warna: const Color(0xFFE0F2FE),
                ),
              ),
            ],
          ),
        ),
        if (d.modalBelumDiisi)
          Container(
            width: double.infinity,
            margin: const EdgeInsets.only(top: 10),
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: AppColors.errorBg,
              borderRadius: BorderRadius.circular(14),
            ),
            child: const Row(
              children: [
                Icon(Icons.info_outline, color: AppColors.error),
                SizedBox(width: 10),
                Expanded(
                  child: Text(
                    'Modal bahan menu belum diisi, jadi Perkiraan Untung belum akurat. '
                    'Isi lewat menu Menu > Ubah.',
                    style: TextStyle(fontSize: 13, color: AppColors.error),
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }

  Widget _kartuAngka({
    required String judul,
    required int nilai,
    required String keterangan,
    required Color warna,
  }) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: _hias(warna),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(judul,
              style: const TextStyle(
                  fontSize: 13, fontWeight: FontWeight.w700)),
          const SizedBox(height: 6),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(formatRupiah(nilai),
                style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.w800,
                    color:
                        nilai < 0 ? AppColors.error : AppColors.primaryDark)),
          ),
          const SizedBox(height: 4),
          Text(keterangan,
              style: const TextStyle(fontSize: 11, color: AppColors.textAbu)),
        ],
      ),
    );
  }

  // Kerangka kartu omzet dan porsi
  Widget _kartuRingkas(IconData ikon, String judul, String nilai,
      String keterangan, Color warnaKeterangan) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: _hias(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          CircleAvatar(
            radius: 18,
            backgroundColor: AppColors.primary.withAlpha(30),
            child: Icon(ikon, size: 20, color: AppColors.primaryDark),
          ),
          const SizedBox(height: 10),
          Text(judul,
              style: const TextStyle(fontSize: 12, color: AppColors.textAbu)),
          const SizedBox(height: 2),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(nilai,
                style: const TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.w800,
                    color: AppColors.primaryDark)),
          ),
          const SizedBox(height: 4),
          Text(keterangan,
              style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                  color: warnaKeterangan)),
        ],
      ),
    );
  }

  Widget _kartuOmzet(DashboardData d) {
    final persen = d.persenDariKemarin;
    final naik = (persen ?? 0) >= 0;

    return _kartuRingkas(
      Icons.payments_outlined,
      'Omzet Hari Ini',
      formatRupiah(d.omzetHariIni),
      persen == null
          ? 'Belum ada data kemarin'
          : '${naik ? '↑' : '↓'} ${persen.abs()}% dari kemarin',
      persen == null
          ? AppColors.textAbu
          : (naik ? AppColors.primaryDark : AppColors.error),
    );
  }

  Widget _kartuPorsi(DashboardData d) {
    return _kartuRingkas(
      Icons.ramen_dining_outlined,
      'Total Porsi',
      '${d.porsiHariIni}',
      'Terjual hari ini',
      AppColors.textAbu,
    );
  }

  Widget _grafik(DashboardData d) {
    const tinggiMaks = 110.0;
    final tertinggi = d.porsiTertinggi;

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: _hias(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Penjualan 7 Hari',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800)),
          Text('Rata-rata ${d.rataRata} porsi/hari',
              style: const TextStyle(fontSize: 12, color: AppColors.textAbu)),
          const SizedBox(height: 16),
          if (d.tujuhHari.isEmpty)
            const SizedBox(
              height: 140,
              child: Center(child: Text('Belum ada data')),
            )
          else
            SizedBox(
              height: tinggiMaks + 48,
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  for (var i = 0; i < d.tujuhHari.length; i++)
                    Expanded(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 5),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.end,
                          children: [
                            Text('${d.tujuhHari[i].porsi}',
                                style: const TextStyle(
                                    fontSize: 11,
                                    fontWeight: FontWeight.w700)),
                            const SizedBox(height: 4),
                            Container(
                              height: tertinggi == 0
                                  ? 4
                                  : (d.tujuhHari[i].porsi /
                                          tertinggi *
                                          tinggiMaks)
                                      .clamp(4.0, tinggiMaks),
                              decoration: BoxDecoration(
                                // Hari ini (paling kanan) berwarna tegas
                                color: i == d.tujuhHari.length - 1
                                    ? AppColors.primary
                                    : AppColors.primary.withAlpha(65),
                                borderRadius: BorderRadius.circular(10),
                              ),
                            ),
                            const SizedBox(height: 6),
                            Text(hariSingkat(d.tujuhHari[i].tanggal),
                                style: const TextStyle(
                                    fontSize: 11, color: AppColors.textAbu)),
                          ],
                        ),
                      ),
                    ),
                ],
              ),
            ),
        ],
      ),
    );
  }

  Widget _terlaris(DashboardData d) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: _hias(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.emoji_events_outlined,
                  color: Color(0xFFF59E0B)),
              const SizedBox(width: 8),
              const Expanded(
                child: Text('Menu Terlaris Hari Ini',
                    style:
                        TextStyle(fontSize: 16, fontWeight: FontWeight.w800)),
              ),
              Text('${d.terlaris.length} Menu',
                  style: const TextStyle(color: AppColors.textAbu)),
            ],
          ),
          const SizedBox(height: 12),
          if (d.terlaris.isEmpty)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 20),
              child: Center(child: Text('Belum ada penjualan hari ini')),
            )
          else
            for (var i = 0; i < d.terlaris.length; i++)
              _barisTerlaris(i + 1, d.terlaris[i]),
        ],
      ),
    );
  }

  Widget _barisTerlaris(int urutan, MenuTerlaris m) {
    final juara = urutan == 1;

    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: juara ? const Color(0xFFFEF3C7) : _latar,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        children: [
          CircleAvatar(
            radius: 15,
            backgroundColor: juara ? const Color(0xFFF59E0B) : Colors.white,
            child: Text('$urutan',
                style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.bold,
                    color: juara ? Colors.white : AppColors.textGelap)),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(m.nama,
                    style: const TextStyle(fontWeight: FontWeight.bold)),
                Text('${m.porsi} porsi terjual',
                    style: const TextStyle(
                        fontSize: 12, color: AppColors.textAbu)),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Text(formatRupiah(m.omzet),
              style: const TextStyle(fontWeight: FontWeight.w800)),
        ],
      ),
    );
  }
}