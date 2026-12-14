import 'package:flutter/material.dart';

import '../core/config/app_constants.dart';
import '../theme/app_colors.dart';

class BrandMark extends StatelessWidget {
  const BrandMark({
    super.key,
    this.size = 42,
    this.showText = true,
    this.light = false,
  });

  final double size;
  final bool showText;
  final bool light;

  @override
  Widget build(BuildContext context) {
    final foreground = light ? Colors.white : AppColors.ink;
    final muted = light ? Colors.white70 : AppColors.inkMuted;

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: size,
          height: size,
          decoration: BoxDecoration(
            color: light ? Colors.white : AppColors.primary,
            borderRadius: BorderRadius.circular(size * 0.30),
            border: light
                ? Border.all(color: Colors.white.withValues(alpha: 0.5))
                : null,
          ),
          child: Icon(
            Icons.storefront_rounded,
            size: size * 0.52,
            color: light ? AppColors.primary : Colors.white,
          ),
        ),
        if (showText) ...[
          const SizedBox(width: 10),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                AppConstants.appName,
                style: TextStyle(
                  fontSize: size * 0.35,
                  height: 1.1,
                  fontWeight: FontWeight.w800,
                  letterSpacing: -0.4,
                  color: foreground,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                AppConstants.appTagline,
                style: TextStyle(
                  fontSize: size * 0.24,
                  height: 1.2,
                  fontWeight: FontWeight.w500,
                  color: muted,
                ),
              ),
            ],
          ),
        ],
      ],
    );
  }
}
