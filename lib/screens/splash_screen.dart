import 'package:flutter/material.dart';

import '../core/app_motion.dart';
import '../core/config/app_constants.dart';
import '../theme/app_colors.dart';
import '../widgets/brand_mark.dart';
import '../widgets/staggered_reveal.dart';

/// Splash screen: branding + pemeriksaan sesi.
/// Navigasi ditangani AuthGate setelah AuthController.bootstrap selesai.
class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _intro = AnimationController(
    vsync: this,
    duration: AppMotion.intro,
  )..forward();

  @override
  void dispose() {
    _intro.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.primary,
      body: Stack(
        children: [
          Positioned(
            right: -80,
            top: -90,
            child: _circle(240, Colors.white.withValues(alpha: 0.06)),
          ),
          Positioned(
            left: -70,
            bottom: -70,
            child: _circle(210, AppColors.secondary.withValues(alpha: 0.20)),
          ),
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(28, 32, 28, 28),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  StaggeredReveal(
                    animation: introStage(_intro, 0, 0.6),
                    child: const BrandMark(size: 52, light: true),
                  ),
                  const Spacer(),
                  StaggeredReveal(
                    animation: introStage(_intro, 0.15, 0.8),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          width: 42,
                          height: 4,
                          decoration: BoxDecoration(
                            color: AppColors.secondary,
                            borderRadius: BorderRadius.circular(2),
                          ),
                        ),
                        const SizedBox(height: 20),
                        const Text(
                          'Produk lokal,\nkarya yang tumbuh.',
                          style: TextStyle(
                            fontSize: 34,
                            height: 1.14,
                            fontWeight: FontWeight.w800,
                            letterSpacing: -1.2,
                            color: Colors.white,
                          ),
                        ),
                        const SizedBox(height: 12),
                        Text(
                          AppConstants.appDescription,
                          style: TextStyle(
                            fontSize: 13,
                            height: 1.6,
                            color: Colors.white.withValues(alpha: 0.78),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const Spacer(),
                  StaggeredReveal(
                    animation: introStage(_intro, 0.45, 1),
                    child: Row(
                      children: [
                        const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            valueColor: AlwaysStoppedAnimation<Color>(
                              AppColors.cream,
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Text(
                          'Menyiapkan sesi...',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w500,
                            color: Colors.white.withValues(alpha: 0.85),
                          ),
                        ),
                        const Spacer(),
                        Text(
                          'v${AppConstants.version}',
                          style: TextStyle(
                            fontSize: 10.5,
                            color: Colors.white.withValues(alpha: 0.55),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _circle(double size, Color color) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(color: color, shape: BoxShape.circle),
    );
  }
}
