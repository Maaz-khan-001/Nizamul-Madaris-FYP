import 'package:flutter/material.dart';
import '../../../theme/app_theme_tokens.dart';

enum BadgeType { success, warning, inactive, error, draft, info }

class AppStatusBadge extends StatelessWidget {
  const AppStatusBadge({super.key, required this.label, required this.type});

  final String label;
  final BadgeType type;

  Color get _bg {
    switch (type) {
      case BadgeType.success:
        return AppColors.successSubtle;
      case BadgeType.warning:
        return AppColors.warningSubtle;
      case BadgeType.inactive:
        return AppColors.disabledBg;
      case BadgeType.error:
        return AppColors.errorSubtle;
      case BadgeType.draft:
        return AppColors.surfaceSunken;
      case BadgeType.info:
        return AppColors.infoSubtle;
    }
  }

  Color get _fg {
    switch (type) {
      case BadgeType.success:
        return AppColors.success;
      case BadgeType.warning:
        return AppColors.warning;
      case BadgeType.inactive:
        return AppColors.textSecondary;
      case BadgeType.error:
        return AppColors.error;
      case BadgeType.draft:
        return AppColors.textSecondary;
      case BadgeType.info:
        return AppColors.info;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.s3,
        vertical: AppSpacing.s1,
      ),
      decoration: BoxDecoration(
        color: _bg,
        borderRadius: BorderRadius.circular(AppRadius.pill),
      ),
      child: Text(
        label,
        style: AppTypography.caption.copyWith(
          color: _fg,
          fontWeight: FontWeight.w500,
        ),
      ),
    );
  }
}

class AppVerifiedBadge extends StatelessWidget {
  const AppVerifiedBadge({super.key, this.size = 18});

  final double size;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: const BoxDecoration(
        color: AppColors.accent,
        shape: BoxShape.circle,
      ),
      child: Icon(
        Icons.check_rounded,
        size: size * 0.65,
        color: AppColors.textInverse,
      ),
    );
  }
}

class AppSubscriptionBadge extends StatelessWidget {
  const AppSubscriptionBadge({super.key, required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.s2,
        vertical: AppSpacing.s1,
      ),
      decoration: BoxDecoration(
        color: AppColors.accentSubtle,
        borderRadius: BorderRadius.circular(AppRadius.sm),
      ),
      child: Text(
        label,
        style: AppTypography.caption.copyWith(
          color: AppColors.accentPressed,
          fontWeight: FontWeight.w500,
        ),
      ),
    );
  }
}
