import 'package:flutter/material.dart';

import '../../core/config/api_config.dart';
import '../../core/config/app_constants.dart';
import '../../providers/auth_controller.dart';
import '../../theme/app_colors.dart';
import '../../widgets/brand_mark.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key, required this.authController});

  final AuthController authController;

  @override
  Widget build(BuildContext context) {
    return ColoredBox(
      color: AppColors.canvas,
      child: ListenableBuilder(
        listenable: authController,
        builder: (context, _) {
          final session = authController.session;
          final user = session?.user;

          return ListView(
            padding: const EdgeInsets.fromLTRB(20, 18, 20, 30),
            children: [
              const Text(
                'Profil',
                style: TextStyle(
                  fontSize: 27,
                  height: 1.1,
                  fontWeight: FontWeight.w800,
                  letterSpacing: -0.8,
                  color: AppColors.ink,
                ),
              ),
              const SizedBox(height: 4),
              const Text(
                'Akun, sesi, dan informasi aplikasi.',
                style: TextStyle(
                  fontSize: 11.5,
                  color: AppColors.inkMuted,
                ),
              ),
              const SizedBox(height: 18),
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: AppColors.primary,
                  borderRadius: BorderRadius.circular(24),
                ),
                child: Row(
                  children: [
                    Container(
                      width: 58,
                      height: 58,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.16),
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: Colors.white.withValues(alpha: 0.2),
                        ),
                      ),
                      child: user == null
                          ? const Icon(
                              Icons.explore_outlined,
                              size: 27,
                              color: Colors.white,
                            )
                          : Text(
                              user.initials,
                              style: const TextStyle(
                                fontSize: 19,
                                fontWeight: FontWeight.w800,
                                color: Colors.white,
                              ),
                            ),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            user?.name ?? 'Mode Jelajah',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.w800,
                              letterSpacing: -0.4,
                              color: Colors.white,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            user?.email ?? 'Belum masuk ke akun',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 11.5,
                              color: Colors.white.withValues(alpha: 0.72),
                            ),
                          ),
                          const SizedBox(height: 8),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 9,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: Colors.white.withValues(alpha: 0.13),
                              borderRadius: BorderRadius.circular(999),
                            ),
                            child: Text(
                              user?.roleLabel ?? 'TAMU',
                              style: const TextStyle(
                                fontSize: 9,
                                fontWeight: FontWeight.w800,
                                letterSpacing: 0.6,
                                color: AppColors.cream,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 22),
              const Text(
                'INFORMASI AKUN',
                style: TextStyle(
                  fontSize: 9.5,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 1.3,
                  color: AppColors.inkFaint,
                ),
              ),
              const SizedBox(height: 9),
              _InfoCard(
                children: [
                  _InfoRow(
                    icon: Icons.badge_outlined,
                    label: 'Nama',
                    value: user?.name ?? 'Tamu',
                  ),
                  _InfoRow(
                    icon: Icons.alternate_email_rounded,
                    label: 'Email',
                    value: user?.email.isNotEmpty == true
                        ? user!.email
                        : 'Belum tersedia',
                  ),
                  _InfoRow(
                    icon: Icons.verified_user_outlined,
                    label: 'Peran',
                    value: user?.roleLabel ?? 'Tamu',
                  ),
                  _InfoRow(
                    icon: Icons.key_outlined,
                    label: 'Token',
                    value: session == null ? 'Belum ada sesi' : session.maskedToken,
                  ),
                ],
              ),
              const SizedBox(height: 22),
              const Text(
                'KONEKSI BACKEND',
                style: TextStyle(
                  fontSize: 9.5,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 1.3,
                  color: AppColors.inkFaint,
                ),
              ),
              const SizedBox(height: 9),
              _InfoCard(
                children: [
                  _InfoRow(
                    icon: Icons.dns_outlined,
                    label: 'API Laravel',
                    value: ApiConfig.baseUrl,
                    small: true,
                  ),
                  const _InfoRow(
                    icon: Icons.check_circle_outline_rounded,
                    label: 'Katalog',
                    value: 'Terhubung (API publik)',
                  ),
                  const _InfoRow(
                    icon: Icons.public_rounded,
                    label: 'Sumber data',
                    value: 'MySQL marketplace via Laravel',
                  ),
                ],
              ),
              const SizedBox(height: 22),
              if (user == null) ...[
                SizedBox(
                  width: double.infinity,
                  child: FilledButton.icon(
                    onPressed: authController.backToLogin,
                    icon: const Icon(Icons.login_rounded, size: 18),
                    label: const Text('Masuk ke Akun'),
                  ),
                ),
                const SizedBox(height: 10),
                const Text(
                  'Login memakai akun pembeli marketplace web. Jika endpoint '
                  'login mobile belum aktif, gunakan mode jelajah untuk '
                  'melihat katalog.',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 10.5,
                    height: 1.5,
                    color: AppColors.inkMuted,
                  ),
                ),
              ] else ...[
                SizedBox(
                  width: double.infinity,
                  child: OutlinedButton.icon(
                    onPressed: authController.isRefreshing
                        ? null
                        : () => _checkSession(context),
                    icon: authController.isRefreshing
                        ? const SizedBox(
                            width: 16,
                            height: 16,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : const Icon(Icons.sync_rounded, size: 18),
                    label: const Text('Periksa Sesi ke Server'),
                  ),
                ),
                const SizedBox(height: 10),
                SizedBox(
                  width: double.infinity,
                  child: TextButton.icon(
                    onPressed: authController.isSubmitting
                        ? null
                        : () => _confirmLogout(context),
                    icon: const Icon(
                      Icons.logout_rounded,
                      size: 18,
                      color: AppColors.danger,
                    ),
                    label: const Text(
                      'Keluar',
                      style: TextStyle(color: AppColors.danger),
                    ),
                  ),
                ),
              ],
              const SizedBox(height: 24),
              const Divider(),
              const SizedBox(height: 16),
              const BrandMark(size: 36),
              const SizedBox(height: 8),
              Text(
                '${AppConstants.appName} v${AppConstants.version} · '
                'Marketplace Produk UMKM Multi-Client',
                style: const TextStyle(
                  fontSize: 10.5,
                  height: 1.5,
                  color: AppColors.inkFaint,
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  Future<void> _checkSession(BuildContext context) async {
    final ok = await authController.refreshProfile();
    if (!context.mounted) return;
    final message = ok
        ? 'Sesi masih aktif dan profil berhasil diperbarui.'
        : authController.error ?? 'Sesi tidak dapat diverifikasi.';
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  Future<void> _confirmLogout(BuildContext context) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Keluar dari akun?'),
          content: const Text(
            'Token sesi akan dihapus dari perangkat. Anda dapat masuk kembali '
            'kapan saja.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(false),
              child: const Text('Batal'),
            ),
            FilledButton(
              onPressed: () => Navigator.of(dialogContext).pop(true),
              style: FilledButton.styleFrom(
                backgroundColor: AppColors.danger,
                minimumSize: const Size(0, 42),
              ),
              child: const Text('Keluar'),
            ),
          ],
        );
      },
    );

    if (confirmed == true) {
      await authController.signOut();
    }
  }
}

class _InfoCard extends StatelessWidget {
  const _InfoCard({required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.line),
      ),
      child: Column(
        children: [
          for (var i = 0; i < children.length; i++) ...[
            if (i > 0) const Divider(),
            children[i],
          ],
        ],
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow({
    required this.icon,
    required this.label,
    required this.value,
    this.small = false,
  });

  final IconData icon;
  final String label;
  final String value;
  final bool small;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(top: 1),
            child: Icon(icon, size: 17, color: AppColors.inkFaint),
          ),
          const SizedBox(width: 10),
          Text(
            label,
            style: const TextStyle(
              fontSize: 11.5,
              color: AppColors.inkMuted,
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Text(
              value,
              textAlign: TextAlign.right,
              style: TextStyle(
                fontSize: small ? 10 : 11.5,
                height: 1.45,
                fontWeight: FontWeight.w600,
                color: AppColors.inkBody,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
