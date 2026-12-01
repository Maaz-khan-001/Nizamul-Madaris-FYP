import 'package:flutter/material.dart';
import '../../../../theme/app_theme_tokens.dart';

class SmartMatchBadge extends StatelessWidget {
  const SmartMatchBadge({
    super.key,
    required this.category,
    this.compact = false,
  });

  final String category;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final cat = category.toLowerCase();
    Color bgColor;
    Color textColor;
    String label;

    switch (cat) {
      case 'high':
        bgColor = AppColors.successSubtle;
        textColor = AppColors.success;
        label = 'HIGH Match';
        break;
      case 'medium':
        bgColor = AppColors.warningSubtle;
        textColor = AppColors.warning;
        label = 'MEDIUM Match';
        break;
      case 'low':
      default:
        bgColor = AppColors.surfaceSunken;
        textColor = AppColors.textSecondary;
        label = 'LOW Match';
        break;
    }

    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: compact ? AppSpacing.s2 : AppSpacing.s3,
        vertical: compact ? AppSpacing.s1 : AppSpacing.s1 / 2,
      ),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(AppRadius.pill),
        border: Border.all(color: textColor.withValues(alpha: 0.3)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            cat == 'high'
                ? Icons.stars_rounded
                : cat == 'medium'
                ? Icons.star_half_rounded
                : Icons.star_outline_rounded,
            size: compact ? 12 : 14,
            color: textColor,
          ),
          const SizedBox(width: AppSpacing.s1),
          Flexible(
            child: Text(
              label,
              style: (compact ? AppTypography.caption : AppTypography.bodySmall)
                  .copyWith(color: textColor, fontWeight: FontWeight.w600),
            ),
          ),
        ],
      ),
    );
  }
}
