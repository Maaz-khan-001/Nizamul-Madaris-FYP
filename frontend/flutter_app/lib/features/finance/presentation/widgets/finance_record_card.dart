import 'package:flutter/material.dart';

import '../../../../theme/app_theme_tokens.dart';

class FinanceRecordCard extends StatelessWidget {
  const FinanceRecordCard({
    super.key,
    required this.amount,
    required this.isIncome,
    required this.categoryName,
    required this.description,
    required this.date,
    required this.paymentMethod,
    required this.referenceNumber,
    this.personLabel,
    this.personName,
    required this.isVoid,
    required this.trackType,
    this.onTap,
    this.onVoid,
  });

  final double amount;
  final bool isIncome;
  final String categoryName;
  final String description;
  final String date;
  final String paymentMethod;
  final String referenceNumber;
  final String? personLabel;
  final String? personName;
  final bool isVoid;
  final String trackType;
  final VoidCallback? onTap;
  final VoidCallback? onVoid;

  @override
  Widget build(BuildContext context) {
    final stripeColor = isVoid
        ? AppColors.error
        : (isIncome ? AppColors.success : AppColors.error);

    final amountColor = isVoid
        ? AppColors.textTertiary
        : (isIncome ? AppColors.success : AppColors.error);

    final iconBgColor = isVoid
        ? AppColors.errorSubtle
        : (isIncome ? AppColors.successSubtle : AppColors.errorSubtle);

    final iconColor = isVoid
        ? AppColors.error
        : (isIncome ? AppColors.success : AppColors.error);

    final trackColor = trackType.toUpperCase() == 'SCHOOL'
        ? const Color(0xFF1D4ED8)
        : const Color(0xFF15803D);
    final trackBgColor = trackType.toUpperCase() == 'SCHOOL'
        ? const Color(0xFFEFF6FF)
        : const Color(0xFFF0FDF4);
    final trackBorderColor = trackType.toUpperCase() == 'SCHOOL'
        ? const Color(0xFFBFDBFE)
        : const Color(0xFFBBF7D0);

    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.s3),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppRadius.lg),
        child: Container(
          decoration: BoxDecoration(
            color: AppColors.surfaceDefault,
            borderRadius: BorderRadius.circular(AppRadius.lg),
            border: Border.all(color: AppColors.borderDefault),
            boxShadow: AppElevation.restingCard,
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(AppRadius.lg),
            child: IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Container(width: 4, color: stripeColor),
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.all(AppSpacing.s4),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Expanded(
                                child: Text(
                                  '${isIncome ? '+' : '-'}PKR ${amount.toStringAsFixed(0)}',
                                  style: AppTypography.h4.copyWith(
                                    color: amountColor,
                                    fontWeight: FontWeight.w600,
                                  ),
                                  softWrap: true,
                                ),
                              ),
                              if (isVoid)
                                _buildBadge(
                                  'VOID',
                                  AppColors.error,
                                  AppColors.errorSubtle,
                                ),
                            ],
                          ),
                          const SizedBox(height: AppSpacing.s3),

                          Wrap(
                            spacing: AppSpacing.s2,
                            runSpacing: AppSpacing.s2,
                            crossAxisAlignment: WrapCrossAlignment.center,
                            children: [
                              Container(
                                width: 28,
                                height: 28,
                                decoration: BoxDecoration(
                                  color: iconBgColor,
                                  borderRadius: BorderRadius.circular(
                                    AppRadius.md,
                                  ),
                                ),
                                child: Icon(
                                  isIncome
                                      ? Icons.trending_up_rounded
                                      : Icons.trending_down_rounded,
                                  size: 16,
                                  color: iconColor,
                                ),
                              ),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 8,
                                  vertical: 4,
                                ),
                                decoration: BoxDecoration(
                                  color: trackBgColor,
                                  borderRadius: BorderRadius.circular(
                                    AppRadius.sm,
                                  ),
                                  border: Border.all(
                                    color: trackBorderColor,
                                    width: 0.5,
                                  ),
                                ),
                                child: Text(
                                  trackType.toUpperCase() == 'SCHOOL'
                                      ? 'School'
                                      : 'Madrasa',
                                  style: TextStyle(
                                    fontSize: 10,
                                    fontWeight: FontWeight.w600,
                                    color: trackColor,
                                  ),
                                ),
                              ),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 8,
                                  vertical: 4,
                                ),
                                decoration: BoxDecoration(
                                  color: isIncome
                                      ? AppColors.primarySubtle
                                      : AppColors.errorSubtle,
                                  borderRadius: BorderRadius.circular(
                                    AppRadius.sm,
                                  ),
                                ),
                                child: Text(
                                  categoryName,
                                  style: AppTypography.caption.copyWith(
                                    color: isIncome
                                        ? AppColors.primary
                                        : AppColors.error,
                                    fontWeight: FontWeight.w600,
                                  ),
                                  softWrap: true,
                                ),
                              ),
                            ],
                          ),

                          if (description.isNotEmpty) ...[
                            const SizedBox(height: AppSpacing.s2),
                            Text(
                              description,
                              style: AppTypography.bodySmall.copyWith(
                                color: AppColors.textPrimary,
                              ),
                              softWrap: true,
                            ),
                          ],

                          const SizedBox(height: AppSpacing.s3),

                          Container(
                            width: double.infinity,
                            padding: const EdgeInsets.all(AppSpacing.s3),
                            decoration: BoxDecoration(
                              color: AppColors.surfaceCanvas,
                              borderRadius: BorderRadius.circular(AppRadius.md),
                            ),
                            child: Wrap(
                              spacing: AppSpacing.s3,
                              runSpacing: AppSpacing.s2,
                              crossAxisAlignment: WrapCrossAlignment.center,
                              children: [
                                _buildMetaItem(
                                  Icons.calendar_today_outlined,
                                  '$date · $paymentMethod',
                                ),
                                if (referenceNumber.isNotEmpty)
                                  _buildMetaItem(
                                    Icons.receipt_outlined,
                                    'Ref: $referenceNumber',
                                  ),
                                if (personName != null &&
                                    personName!.isNotEmpty)
                                  _buildMetaItem(
                                    isIncome
                                        ? Icons.volunteer_activism_outlined
                                        : Icons.person_outline,
                                    '${personLabel ?? (isIncome ? "Donor" : "Approved By")}: $personName',
                                    textColor: isIncome
                                        ? AppColors.primary
                                        : AppColors.textSecondary,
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
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildBadge(String text, Color color, Color bgColor) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(AppRadius.sm),
      ),
      child: Text(
        text,
        style: AppTypography.caption.copyWith(
          color: color,
          fontWeight: FontWeight.w700,
          fontSize: 10,
        ),
      ),
    );
  }

  Widget _buildMetaItem(IconData icon, String text, {Color? textColor}) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 13, color: textColor ?? AppColors.textTertiary),
        const SizedBox(width: AppSpacing.s1),
        Flexible(
          child: Text(
            text,
            style: AppTypography.caption.copyWith(
              color: textColor ?? AppColors.textSecondary,
              fontWeight: textColor != null
                  ? FontWeight.w500
                  : FontWeight.normal,
            ),
            softWrap: true,
          ),
        ),
      ],
    );
  }
}
