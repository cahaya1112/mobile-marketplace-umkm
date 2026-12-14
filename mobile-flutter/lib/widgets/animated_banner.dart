import 'package:flutter/material.dart';

import '../core/app_motion.dart';
import '../theme/app_colors.dart';

enum BannerTone { error, success, info, warning }

class BannerNotice {
  const BannerNotice(this.message, {this.tone = BannerTone.error});

  final String message;
  final BannerTone tone;
}

class AnimatedBanner extends StatelessWidget {
  const AnimatedBanner({super.key, required this.notice});

  final BannerNotice? notice;

  @override
  Widget build(BuildContext context) {
    return AnimatedSize(
      duration: const Duration(milliseconds: 260),
      curve: AppMotion.curve,
      alignment: Alignment.topCenter,
      child: AnimatedSwitcher(
        duration: AppMotion.base,
        switchInCurve: AppMotion.curve,
        switchOutCurve: Curves.easeInCubic,
        transitionBuilder: (child, animation) {
          return FadeTransition(
            opacity: animation,
            child: SlideTransition(
              position: Tween<Offset>(
                begin: const Offset(0, -0.1),
                end: Offset.zero,
              ).animate(animation),
              child: child,
            ),
          );
        },
        child: notice == null
            ? const SizedBox.shrink(key: ValueKey('empty'))
            : _BannerBody(key: ValueKey(notice!.message), notice: notice!),
      ),
    );
  }
}

class _BannerBody extends StatelessWidget {
  const _BannerBody({super.key, required this.notice});

  final BannerNotice notice;

  @override
  Widget build(BuildContext context) {
    final (Color background, Color border, Color foreground, IconData icon) =
        switch (notice.tone) {
      BannerTone.error => (
          AppColors.dangerSoft,
          AppColors.dangerLine,
          AppColors.danger,
          Icons.error_outline_rounded,
        ),
      BannerTone.success => (
          AppColors.successSoft,
          AppColors.primarySoft,
          AppColors.success,
          Icons.check_circle_outline_rounded,
        ),
      BannerTone.warning => (
          AppColors.secondarySoft,
          AppColors.secondary,
          AppColors.inkBody,
          Icons.info_outline_rounded,
        ),
      BannerTone.info => (
          AppColors.surfaceWarm,
          AppColors.line,
          AppColors.inkBody,
          Icons.info_outline_rounded,
        ),
    };

    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 11),
        decoration: BoxDecoration(
          color: background,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: border),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.only(top: 1),
              child: Icon(icon, size: 17, color: foreground),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                notice.message,
                style: TextStyle(
                  fontSize: 12.5,
                  height: 1.45,
                  fontWeight: FontWeight.w500,
                  color: foreground,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
