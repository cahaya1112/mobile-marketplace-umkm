import 'package:flutter/material.dart';

import '../../theme/app_colors.dart';
import '../../widgets/unavailable_feature_view.dart';

class CartScreen extends StatelessWidget {
  const CartScreen({super.key, required this.onExploreCatalog});

  final VoidCallback onExploreCatalog;

  @override
  Widget build(BuildContext context) {
    return ColoredBox(
      color: AppColors.canvas,
      child: UnavailableFeatureView(
        icon: Icons.shopping_bag_outlined,
        title: 'Keranjang belum tersedia',
        description:
            'Fitur keranjang belum diaktifkan untuk aplikasi mobile. '
            'Aplikasi tidak menampilkan keranjang contoh agar tidak ada '
            'transaksi palsu.',
        backendNote:
            'Backend saat ini hanya menyediakan API katalog publik. Route '
            '/keranjang masih berupa route web dengan sesi login dan CSRF, '
            'sehingga belum bisa dipakai aman oleh klien mobile bertoken.',
        onExploreCatalog: onExploreCatalog,
      ),
    );
  }
}
