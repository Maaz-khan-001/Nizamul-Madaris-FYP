import 'package:flutter/material.dart';
import '../../../../theme/app_theme_tokens.dart';

class CredentialStatusBadge extends StatelessWidget {
  const CredentialStatusBadge({super.key, required this.status});

  final String status;

  @override
  Widget build(BuildContext context) {
    final st = status.toLowerCase();
    Color bgColor;
    Color textColor;
    String label;

    switch (st) {
      case 'approved':
        bgColor = AppColors.successSubtle;
        textColor = AppColors.success;
        label = 'Approved / منظور شدہ';
        break;
      case 'pending':
        bgColor = AppColors.infoSubtle;
        textColor = AppColors.info;
        label = 'Pending Review / زیرِ التواء';
        break;
      case 'under_review':
        bgColor = AppColors.warningSubtle;
        textColor = AppColors.warning;
        label = 'Under Review / زیرِ جائزہ';
        break;
      case 'rejected':
        bgColor = AppColors.errorSubtle;
        textColor = AppColors.error;
        label = 'Rejected / مسترد شدہ';
        break;
      case 'superseded':
        bgColor = AppColors.surfaceSunken;
        textColor = AppColors.textTertiary;
        label = 'Superseded / پرانا ورژن';
        break;
      case 'expired':
      default:
        bgColor = AppColors.surfaceSunken;
        textColor = AppColors.textSecondary;
        label = status.toUpperCase();
        break;
    }

    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.s3,
        vertical: AppSpacing.s1,
      ),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(AppRadius.sm),
      ),
      child: Text(
        label,
        style: AppTypography.caption.copyWith(
          color: textColor,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}
