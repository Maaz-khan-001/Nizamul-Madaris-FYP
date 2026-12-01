import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../app/route_guards.dart';
import '../../../../shared/widgets/layout/responsive_layout.dart';
import '../../../../shared/widgets/ui/ui.dart';
import '../../../../theme/app_theme_tokens.dart';
import '../../../tenant/presentation/widgets/tenant_subpage_header.dart';
import '../../data/models/finance_dto.dart';
import '../providers/finance_providers.dart';
import '../finance_feedback.dart';
import '../../../../shared/widgets/form_pickers.dart';

class FinanceDonorDetailScreen extends ConsumerStatefulWidget {
  const FinanceDonorDetailScreen({super.key, required this.donorId});

  final String donorId;

  @override
  ConsumerState<FinanceDonorDetailScreen> createState() =>
      _FinanceDonorDetailScreenState();
}

class _FinanceDonorDetailScreenState
    extends ConsumerState<FinanceDonorDetailScreen> {
  @override
  Widget build(BuildContext context) {
    final donorAsync = ref.watch(financeDonorDetailProvider(widget.donorId));
    final incomeListAsync = ref.watch(
      financeIncomeListProvider(FinanceIncomeFilter(search: null)),
    );

    return Scaffold(
      backgroundColor: AppColors.surfaceCanvas,
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const TenantSubpageHeader(
            fallbackRoute: Routes.tenantFinanceDonors,
            titleEn: 'Donor Profile',
            titleUr: 'عطیہ دہندہ کی پروفائل',
            subtitleEn: 'Private Ledger',
          ),
          Expanded(
            child: donorAsync.when(
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (e, _) => Center(
                child: AppErrorState(
                  title: 'Could not load donor details',
                  subtitle: FinanceFeedback.load(e).subtitle,
                  onRetry: () => ref.invalidate(
                    financeDonorDetailProvider(widget.donorId),
                  ),
                ),
              ),
              data: (donor) {
                return RefreshIndicator(
                  onRefresh: () async {
                    ref.invalidate(financeDonorDetailProvider(widget.donorId));
                    ref.invalidate(financeIncomeListProvider);
                  },
                  child: SingleChildScrollView(
                    physics: const AlwaysScrollableScrollPhysics(),
                    child: ResponsivePageWidth(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          vertical: AppSpacing.s4,
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            AppCard(
                              padding: const EdgeInsets.all(AppSpacing.s5),
                              child: Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Container(
                                    width: 56,
                                    height: 56,
                                    decoration: BoxDecoration(
                                      color: donor.isRecurring
                                          ? AppColors.accentSubtle
                                          : AppColors.primarySubtle,
                                      shape: BoxShape.circle,
                                    ),
                                    child: Icon(
                                      Icons.favorite,
                                      color: donor.isRecurring
                                          ? AppColors.accentPressed
                                          : AppColors.primary,
                                      size: 28,
                                    ),
                                  ),
                                  const SizedBox(width: AppSpacing.s4),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Wrap(
                                          alignment: WrapAlignment.spaceBetween,
                                          crossAxisAlignment:
                                              WrapCrossAlignment.center,
                                          spacing: AppSpacing.s2,
                                          runSpacing: AppSpacing.s1,
                                          children: [
                                            Text(
                                              donor.isAnonymous
                                                  ? 'Anonymous · گمنام'
                                                  : donor.name,
                                              style: AppTypography.h4,
                                            ),
                                            if (donor.isRecurring)
                                              Container(
                                                padding:
                                                    const EdgeInsets.symmetric(
                                                      horizontal: 8,
                                                      vertical: 3,
                                                    ),
                                                decoration: BoxDecoration(
                                                  color: AppColors.accentSubtle,
                                                  borderRadius:
                                                      BorderRadius.circular(
                                                        AppRadius.sm,
                                                      ),
                                                ),
                                                child: Text(
                                                  'Recurring',
                                                  style: AppTypography.caption
                                                      .copyWith(
                                                        color: AppColors
                                                            .accentPressed,
                                                        fontWeight:
                                                            FontWeight.w700,
                                                        fontSize: 11,
                                                      ),
                                                ),
                                              ),
                                          ],
                                        ),
                                        const SizedBox(height: 4),
                                        Text(
                                          'Private ledger contact · Access audit logged',
                                          style: AppTypography.caption.copyWith(
                                            color: AppColors.textTertiary,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(height: AppSpacing.s4),

                            Text(
                              'Donor Information · معلومات',
                              style: AppTypography.h5,
                            ),
                            const SizedBox(height: AppSpacing.s2),
                            AppCard(
                              padding: const EdgeInsets.all(AppSpacing.s4),
                              child: Column(
                                children: [
                                  _InfoRow(
                                    label: 'Total Donated',
                                    value:
                                        'PKR ${donor.totalDonated.toStringAsFixed(0)}',
                                    isBold: true,
                                  ),
                                  _InfoRow(
                                    label: 'Donation Type',
                                    value: donor.donationType,
                                  ),
                                  _InfoRow(
                                    label: 'Phone',
                                    value: donor.phone.isNotEmpty
                                        ? donor.phone
                                        : 'Not provided',
                                  ),
                                  _InfoRow(
                                    label: 'Email',
                                    value: donor.email.isNotEmpty
                                        ? donor.email
                                        : 'Not provided',
                                  ),
                                  _InfoRow(
                                    label: 'Address',
                                    value: donor.address.isNotEmpty
                                        ? donor.address
                                        : 'Not provided',
                                  ),
                                  if (donor.purpose.isNotEmpty)
                                    _InfoRow(
                                      label: 'Purpose',
                                      value: donor.purpose,
                                    ),
                                  if (donor.notes.isNotEmpty)
                                    _InfoRow(
                                      label: 'Notes',
                                      value: donor.notes,
                                    ),
                                ],
                              ),
                            ),
                            const SizedBox(height: AppSpacing.s4),

                            Wrap(
                              alignment: WrapAlignment.spaceBetween,
                              crossAxisAlignment: WrapCrossAlignment.center,
                              spacing: AppSpacing.s2,
                              runSpacing: AppSpacing.s1,
                              children: [
                                Text(
                                  'Utilization Record · استعمال کا ریکارڈ',
                                  style: AppTypography.h5,
                                ),
                                TextButton.icon(
                                  onPressed: () => _editUtilization(donor),
                                  icon: const Icon(
                                    Icons.edit_outlined,
                                    size: 16,
                                  ),
                                  label: const Text('Edit'),
                                  style: TextButton.styleFrom(
                                    foregroundColor: AppColors.primary,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: AppSpacing.s1),
                            AppCard(
                              padding: const EdgeInsets.all(AppSpacing.s4),
                              child: Text(
                                donor.utilizationRecord.isNotEmpty
                                    ? donor.utilizationRecord
                                    : 'No utilization record recorded yet. Tap "Edit" to record how funds from this donor were utilized.',
                                style: AppTypography.bodySmall.copyWith(
                                  color: donor.utilizationRecord.isNotEmpty
                                      ? AppColors.textPrimary
                                      : AppColors.textTertiary,
                                ),
                              ),
                            ),
                            const SizedBox(height: AppSpacing.s4),

                            Text(
                              'Donation History · تاریخ عطیات',
                              style: AppTypography.h5,
                            ),
                            const SizedBox(height: AppSpacing.s2),
                            incomeListAsync.when(
                              loading: () => const LinearProgressIndicator(),
                              error: (_, _) => const SizedBox.shrink(),
                              data: (allIncome) {
                                final donorIncome = allIncome
                                    .where((r) => r.donor == donor.id)
                                    .toList();

                                if (donorIncome.isEmpty) {
                                  return Container(
                                    padding: const EdgeInsets.all(
                                      AppSpacing.s4,
                                    ),
                                    decoration: BoxDecoration(
                                      color: AppColors.surfaceDefault,
                                      borderRadius: BorderRadius.circular(
                                        AppRadius.lg,
                                      ),
                                      border: Border.all(
                                        color: AppColors.borderDefault,
                                      ),
                                    ),
                                    child: Center(
                                      child: Text(
                                        'No linked income records found for this donor.',
                                        style: AppTypography.caption.copyWith(
                                          color: AppColors.textSecondary,
                                        ),
                                      ),
                                    ),
                                  );
                                }

                                return Column(
                                  children: donorIncome.map((rec) {
                                    return Padding(
                                      padding: const EdgeInsets.only(
                                        bottom: AppSpacing.s2,
                                      ),
                                      child: AppCard(
                                        padding: const EdgeInsets.all(
                                          AppSpacing.s3,
                                        ),
                                        child: Wrap(
                                          alignment: WrapAlignment.spaceBetween,
                                          crossAxisAlignment:
                                              WrapCrossAlignment.center,
                                          spacing: AppSpacing.s2,
                                          runSpacing: AppSpacing.s1,
                                          children: [
                                            ConstrainedBox(
                                              constraints: const BoxConstraints(
                                                maxWidth: 420,
                                              ),
                                              child: Column(
                                                crossAxisAlignment:
                                                    CrossAxisAlignment.start,
                                                children: [
                                                  Text(
                                                    '+PKR ${rec.amount.toStringAsFixed(0)} · ${rec.categoryName}',
                                                    style: AppTypography
                                                        .bodySmall
                                                        .copyWith(
                                                          fontWeight:
                                                              FontWeight.w700,
                                                          color: rec.isVoid
                                                              ? AppColors
                                                                    .textTertiary
                                                              : AppColors
                                                                    .primary,
                                                        ),
                                                  ),
                                                  const SizedBox(height: 2),
                                                  Text(
                                                    '${rec.dateReceived ?? rec.recordedDate} · ${rec.paymentMethod}',
                                                    style: AppTypography.caption
                                                        .copyWith(
                                                          color: AppColors
                                                              .textSecondary,
                                                        ),
                                                  ),
                                                ],
                                              ),
                                            ),
                                            if (rec.isVoid)
                                              Container(
                                                padding:
                                                    const EdgeInsets.symmetric(
                                                      horizontal: 6,
                                                      vertical: 2,
                                                    ),
                                                decoration: BoxDecoration(
                                                  color: AppColors.errorSubtle,
                                                  borderRadius:
                                                      BorderRadius.circular(
                                                        AppRadius.sm,
                                                      ),
                                                ),
                                                child: Text(
                                                  'VOID',
                                                  style: AppTypography.caption
                                                      .copyWith(
                                                        color: AppColors.error,
                                                        fontWeight:
                                                            FontWeight.w700,
                                                        fontSize: 10,
                                                      ),
                                                ),
                                              ),
                                          ],
                                        ),
                                      ),
                                    );
                                  }).toList(),
                                );
                              },
                            ),
                            const SizedBox(height: AppSpacing.s5),

                            LayoutBuilder(
                              builder: (context, constraints) {
                                final editButton = OutlinedButton.icon(
                                  onPressed: () async {
                                    final saved = await AddDonorSheet.show(
                                      context,
                                      existingDonor: donor,
                                    );
                                    if (saved == true) {
                                      ref.invalidate(
                                        financeDonorDetailProvider(
                                          widget.donorId,
                                        ),
                                      );
                                      ref.invalidate(financeDonorsListProvider);
                                    }
                                  },
                                  icon: const Icon(
                                    Icons.edit_outlined,
                                    size: 18,
                                  ),
                                  label: const Text('Edit Donor'),
                                  style: OutlinedButton.styleFrom(
                                    foregroundColor: AppColors.textPrimary,
                                    side: const BorderSide(
                                      color: AppColors.borderDefault,
                                    ),
                                    padding: const EdgeInsets.symmetric(
                                      vertical: 12,
                                    ),
                                  ),
                                );
                                final donationButton = ElevatedButton.icon(
                                  onPressed: () async {
                                    final saved = await AddIncomeSheet.show(
                                      context,
                                      preselectedDonorId: donor.id,
                                      preselectedCategoryCode:
                                          donor.donationType,
                                    );
                                    if (saved == true) {
                                      ref.invalidate(
                                        financeDonorDetailProvider(
                                          widget.donorId,
                                        ),
                                      );
                                      ref.invalidate(financeIncomeListProvider);
                                    }
                                  },
                                  icon: const Icon(
                                    Icons.add_circle_outline,
                                    size: 18,
                                  ),
                                  label: const Text('Link New Donation'),
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: AppColors.primary,
                                    foregroundColor: AppColors.textInverse,
                                    padding: const EdgeInsets.symmetric(
                                      vertical: 12,
                                    ),
                                  ),
                                );
                                if (constraints.maxWidth < 420) {
                                  return Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.stretch,
                                    children: [
                                      editButton,
                                      const SizedBox(height: AppSpacing.s2),
                                      donationButton,
                                    ],
                                  );
                                }
                                return Row(
                                  children: [
                                    Expanded(child: editButton),
                                    const SizedBox(width: AppSpacing.s3),
                                    Expanded(flex: 2, child: donationButton),
                                  ],
                                );
                              },
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  void _editUtilization(FinanceDonorDto donor) {
    final controller = TextEditingController(text: donor.utilizationRecord);

    Future<dynamic>.value();
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow({
    required this.label,
    required this.value,
    this.isBold = false,
  });

  final String label;
  final String value;
  final bool isBold;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final stacked =
            constraints.maxWidth <
            340 * MediaQuery.textScalerOf(context).scale(14) / 14;
        final labelWidget = Text(
          label,
          style: AppTypography.bodySmall.copyWith(
            color: AppColors.textSecondary,
          ),
        );
        final valueWidget = Text(
          value,
          textAlign: stacked ? TextAlign.left : TextAlign.right,
          style: AppTypography.bodySmall.copyWith(
            fontWeight: isBold ? FontWeight.w700 : FontWeight.w500,
            color: isBold ? AppColors.primary : AppColors.textPrimary,
          ),
        );
        return Padding(
          padding: const EdgeInsets.symmetric(vertical: 6),
          child: stacked
              ? Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [labelWidget, valueWidget],
                )
              : Row(
                  children: [
                    Expanded(child: labelWidget),
                    const SizedBox(width: AppSpacing.s3),
                    Expanded(child: valueWidget),
                  ],
                ),
        );
      },
    );
  }
}
