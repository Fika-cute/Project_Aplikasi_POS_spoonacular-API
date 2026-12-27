import 'package:flutter/material.dart';
import '../../../core/theme/app_colors.dart';

class MenuSpoonacularPage extends StatelessWidget {
  const MenuSpoonacularPage({super.key});

  static const _latar = Color(0xFFF6F6F8);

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
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.cloud_download_outlined,
                size: 56, color: AppColors.primary.withAlpha(110)),
            const SizedBox(height: 12),
            const Padding(
              padding: EdgeInsets.symmetric(horizontal: 32),
              child: Text(
                'Daftar menu dan resep dari Spoonacular akan tampil di sini.',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
