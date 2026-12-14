import 'package:flutter/material.dart';

import '../theme/app_colors.dart';

/// State jujur untuk fitur yang belum memiliki endpoint API mobile.
/// Tidak ada data contoh atau transaksi palsu yang ditampilkan.
class UnavailableFeatureView extends StatelessWidget {
  const UnavailableFeatureView({
    super.key,
    required this.icon,
    required this.title,
    required this.description,
    required this.backendNote,
    this.onExploreCatalog,
  });

  final IconData icon;
  final String title;
  final String description;
  final String backendNote;
  final VoidCallback? onExploreCatalog;

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(24, 26, 24, 32),
      children: [
        Container(
          padding: const EdgeInsets.all(22),
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(22),
            border: Border.all(color: AppColors.line),
          ),
          child: Column(
            children: [
              Container(
                width: 74,
                height: 74,
                decoration: const BoxDecoration(
                  color: AppColors.cream,
                  shape: BoxShape.circle,
                ),
                child: Icon(icon, size: 34, color: AppColors.primary),
              ),
              const SizedBox(height: 18),
              Text(
                title,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 21,
                  fontWeight: FontWeight.w800,
                  letterSpacing: -0.5,
                  color: AppColors.ink,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                description,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 13,
                  height: 1.6,
                  color: AppColors.inkBody,
                ),
              ),
              const SizedBox(height: 20),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: AppColors.surfaceWarm,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: AppColors.line),
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Padding(
                      padding: EdgeInsets.only(top: 1),
                      child: Icon(
                        Icons.dns_outlined,
                        size: 16,
                        color: AppColors.inkMuted,
                      ),
                    ),
                    const SizedBox(width: 9),
                    Expanded(
                      child: Text(
                        backendNote,
                        style: const TextStyle(
                          fontSize: 11,
                          height: 1.55,
                          color: AppColors.inkMuted,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              if (onExploreCatalog != null) ...[
                const SizedBox(height: 20),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton.icon(
                    onPressed: onExploreCatalog,
                    icon: const Icon(Icons.grid_view_rounded, size: 18),
                    label: const Text('Jelajahi Katalog'),
                  ),
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }
}
