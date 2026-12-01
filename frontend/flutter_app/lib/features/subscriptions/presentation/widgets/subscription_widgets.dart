import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../../../shared/widgets/ui/ui.dart';
import '../../../../../theme/app_theme_tokens.dart';

String subscriptionStatusLabel(String value) => value
    .split('_')
    .map(
      (word) =>
          word.isEmpty ? word : '${word[0].toUpperCase()}${word.substring(1)}',
    )
    .join(' ');

BadgeType subscriptionStatusType(String value) {
  switch (value) {
    case 'active':
      return BadgeType.success;
    case 'trial':
      return BadgeType.info;
    case 'grace_period':
      return BadgeType.warning;
    case 'suspended':
    case 'cancelled':
      return BadgeType.error;
    default:
      return BadgeType.inactive;
  }
}

String formatPkr(double value) =>
    'PKR ${NumberFormat('#,##0.00', 'en_US').format(value)}';

String formatBillingDate(DateTime? value) =>
    value == null ? '—' : DateFormat('dd MMM yyyy').format(value.toLocal());

String formatReceiptNumber(String invoiceNumber) {
  return '';
}

class SubscriptionSectionTitle extends StatelessWidget {
  const SubscriptionSectionTitle({
    super.key,
    required this.title,
    this.subtitle,
    this.trailing,
  });

  final String title;
  final String? subtitle;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: AppTypography.h5),
              if (subtitle != null) ...[
                const SizedBox(height: AppSpacing.s1),
                Text(
                  subtitle!,
                  style: AppTypography.caption.copyWith(
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            ],
          ),
        ),
        ?trailing,
      ],
    );
  }
}

class BillingFactRow extends StatelessWidget {
  const BillingFactRow({
    super.key,
    required this.label,
    required this.value,
    this.icon,
    this.emphasized = false,
  });

  final String label;
  final String value;
  final IconData? icon;
  final bool emphasized;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.s2),
      child: Row(
        children: [
          if (icon != null) ...[
            Icon(icon, size: 18, color: AppColors.textSecondary),
            const SizedBox(width: AppSpacing.s2),
          ],
          Expanded(
            child: Text(
              label,
              style: AppTypography.bodySmall.copyWith(
                color: AppColors.textSecondary,
              ),
            ),
          ),
          const SizedBox(width: AppSpacing.s3),
          Flexible(
            child: Text(
              value,
              textAlign: TextAlign.end,
              style: (emphasized ? AppTypography.h6 : AppTypography.bodySmall)
                  .copyWith(
                    color: emphasized
                        ? AppColors.primary
                        : AppColors.textPrimary,
                    fontWeight: FontWeight.w600,
                  ),
            ),
          ),
        ],
      ),
    );
  }
}

class PaymentMethodTile extends StatelessWidget {
  const PaymentMethodTile({
    super.key,
    required this.value,
    required this.label,
    required this.icon,
    required this.selectedValue,
    required this.onChanged,
  });

  final String value;
  final String label;
  final IconData icon;
  final String selectedValue;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) {
    final selected = value == selectedValue;
    return InkWell(
      onTap: () => onChanged(value),
      borderRadius: BorderRadius.circular(AppRadius.md),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 160),
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.s3,
          vertical: AppSpacing.s3,
        ),
        decoration: BoxDecoration(
          color: selected ? AppColors.primarySubtle : AppColors.surfaceDefault,
          borderRadius: BorderRadius.circular(AppRadius.md),
          border: Border.all(
            color: selected ? AppColors.primary : AppColors.borderDefault,
            width: selected ? 1.5 : 1,
          ),
        ),
        child: Row(
          children: [
            Icon(
              icon,
              size: 20,
              color: selected ? AppColors.primary : AppColors.textSecondary,
            ),
            const SizedBox(width: AppSpacing.s2),
            Expanded(child: Text(label, style: AppTypography.bodySmall)),
            Icon(
              selected ? Icons.radio_button_checked : Icons.radio_button_off,
              size: 18,
              color: selected ? AppColors.primary : AppColors.textTertiary,
            ),
          ],
        ),
      ),
    );
  }
}
