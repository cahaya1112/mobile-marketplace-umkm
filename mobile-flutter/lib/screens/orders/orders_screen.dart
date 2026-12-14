import 'package:flutter/material.dart';

import '../../theme/app_colors.dart';
import '../../widgets/unavailable_feature_view.dart';

class OrdersScreen extends StatelessWidget {
  const OrdersScreen({super.key, required this.onExploreCatalog});

  final VoidCallback onExploreCatalog;

  @override
  Widget build(BuildContext context) {
    return ColoredBox(
      color: AppColors.canvas,
      child: UnavailableFeatureView(
        icon: Icons.receipt_long_outlined,
        title: 'Riwayat pesanan belum tersedia',
        description:
            'Pesanan dan sub-pesanan per UMKM belum dapat ditampilkan dari '
            'aplikasi mobile karena belum ada endpoint API yang sesuai.',
        backendNote:
            'Riwayat pesanan masih ditangani route web /pesanan-saya dengan '
            'autentikasi sesi. Struktur pesanan induk dan sub-pesanan sudah ada '
            'di database, tetapi belum diekspos sebagai API mobile.',
        onExploreCatalog: onExploreCatalog,
      ),
    );
  }
}
