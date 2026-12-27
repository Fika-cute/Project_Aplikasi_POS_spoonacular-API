import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/theme/app_colors.dart';
import '../providers/auth_provider.dart';
import 'ganti_password_page.dart';

class ProfilePage extends StatefulWidget {
  const ProfilePage({super.key});

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  final _namaCtrl = TextEditingController();
  bool _memproses = false;

  @override
  void initState() {
    super.initState();
    _namaCtrl.text = context.read<AuthProvider>().user?.nama ?? '';
  }

  @override
  void dispose() {
    _namaCtrl.dispose();
    super.dispose();
  }

  Future<void> _simpan() async {
    final nama = _namaCtrl.text.trim();
    if (nama.isEmpty) {
      _pesan('Nama tidak boleh kosong');
      return;
    }

    FocusScope.of(context).unfocus();
    setState(() => _memproses = true);
    final error = await context.read<AuthProvider>().ubahNama(nama);
    if (!mounted) return;
    setState(() => _memproses = false);
    _pesan(error ?? 'Nama berhasil disimpan');
  }

  void _pesan(String teks) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(teks)));
  }

  @override
  Widget build(BuildContext context) {
    final user = context.watch<AuthProvider>().user;
    final nama = user?.nama ?? 'Kasir';

    return Scaffold(
      appBar: AppBar(title: const Text('Profil')),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Center(
            child: CircleAvatar(
              radius: 48,
              backgroundColor: AppColors.primaryDark,
              child: Text(
                nama.isEmpty ? 'K' : nama[0].toUpperCase(),
                style: const TextStyle(fontSize: 40, color: Colors.white),
              ),
            ),
          ),
          const SizedBox(height: 12),
          Text(nama,
              textAlign: TextAlign.center,
              style:
                  const TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
          Text(user?.username ?? '',
              textAlign: TextAlign.center,
              style: const TextStyle(color: AppColors.textAbu)),
          const SizedBox(height: 28),
          TextField(
            controller: _namaCtrl,
            textCapitalization: TextCapitalization.words,
            decoration: InputDecoration(
              labelText: 'Nama Kasir',
              prefixIcon: const Icon(Icons.person_outline),
              filled: true,
              fillColor: Colors.white,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(14),
                borderSide: BorderSide.none,
              ),
            ),
          ),
          const SizedBox(height: 16),
          SizedBox(
            height: 52,
            child: ElevatedButton(
              onPressed: _memproses ? null : _simpan,
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                foregroundColor: Colors.white,
              ),
              child: Text(_memproses ? 'Menyimpan...' : 'Simpan Nama'),
            ),
          ),
          const SizedBox(height: 12),
          SizedBox(
            height: 52,
            child: OutlinedButton.icon(
              onPressed: () => Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const GantiPasswordPage()),
              ),
              icon: const Icon(Icons.lock_reset),
              label: const Text('Ganti Password'),
            ),
          ),
        ],
      ),
    );
  }
}