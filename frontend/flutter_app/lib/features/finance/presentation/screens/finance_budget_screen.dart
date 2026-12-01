import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/route_guards.dart';
import '../../../../shared/widgets/layout/responsive_layout.dart';
import '../../../../shared/widgets/ui/ui.dart';
import '../../../../theme/app_theme_tokens.dart';
import '../../../tenant/presentation/widgets/tenant_subpage_header.dart';
import '../../data/models/finance_dto.dart';
import '../providers/finance_providers.dart';
import '../finance_feedback.dart';
import '../../../../shared/widgets/form_pickers.dart';

class FinanceBudgetScreen extends ConsumerStatefulWidget {
  const FinanceBudgetScreen({super.key});

  @override
  ConsumerState<FinanceBudgetScreen> createState() =>
      _FinanceBudgetScreenState();
}

class _FinanceBudgetScreenState extends ConsumerState<FinanceBudgetScreen> {
  String _periodType = 'MONTHLY';
  late String _periodLabel;

  @override
  void initState() {
    super.initState();
    final now = DateTime.now();
    _periodLabel = '${now.year}-${now.month.toString().padLeft(2, '0')}';
  }

  void _onPeriodTypeChanged(String type) {}

  @override
  Widget build(BuildContext context) {
    final filter = FinanceBudgetFilter(
      periodType: _periodType,
      periodLabel: _periodLabel,
    );

    final budgetsListAsync = ref.watch(financeBudgetsListProvider(filter));

    return Scaffold(
      backgroundColor: AppColors.surfaceCanvas,
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const TenantSubpageHeader(
            fallbackRoute: Routes.tenantFinanceDashboard,
            titleEn: 'Budget Management',
            titleUr: 'بجٹ مینجمنٹ',
          ),
          Expanded(
            child: RefreshIndicator(
              onRefresh: () async {
                ref.invalidate(financeBudgetsListProvider);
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
                        ElevatedButton.icon(
                          onPressed: () async {
                            final saved = await SetBudgetSheet.show(
                              context,
                              defaultPeriodType: _periodType,
                              defaultPeriodLabel: _periodLabel,
                            );
                            if (saved == true) {
                              ref.invalidate(financeBudgetsListProvider);
                            }
                          },
                          icon: const Icon(Icons.add_circle_outline, size: 20),
                          label: const Text(
                            'Set New Budget',
                            style: TextStyle(
                              fontWeight: FontWeight.w600,
                              fontSize: 14,
                            ),
                          ),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.primary,
                            foregroundColor: AppColors.textInverse,
                            minimumSize: const Size.fromHeight(46),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(AppRadius.md),
                            ),
                            elevation: 1,
                          ),
                        ),
                        const SizedBox(height: AppSpacing.s4),

                        AppCard(
                          padding: const EdgeInsets.all(AppSpacing.s3),
                          child: Row(
                            children: [
                              Expanded(
                                child: _SegmentTab(
                                  label: 'Monthly · ماہانہ',
                                  isSelected: _periodType == 'MONTHLY',
                                  onTap: () => _onPeriodTypeChanged('MONTHLY'),
                                ),
                              ),
                              const SizedBox(width: AppSpacing.s2),
                              Expanded(
                                child: _SegmentTab(
                                  label: 'Yearly · سالانہ',
                                  isSelected: _periodType == 'YEARLY',
                                  onTap: () => _onPeriodTypeChanged('YEARLY'),
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: AppSpacing.s3),

                        Container(
                          padding: const EdgeInsets.all(AppSpacing.s3),
                          decoration: BoxDecoration(
                            color: AppColors.warningSubtle,
                            borderRadius: BorderRadius.circular(AppRadius.md),
                            border: Border.all(
                              color: AppColors.warning.withValues(alpha: 0.2),
                            ),
                          ),
                          child: Row(
                            children: [
                              const Icon(
                                Icons.notifications_active_outlined,
                                color: AppColors.warning,
                                size: 20,
                              ),
                              const SizedBox(width: AppSpacing.s2),
                              Expanded(
                                child: Text(
                                  'Spending alerts trigger automatically when category spending exceeds the configured threshold (default 80%).',
                                  style: AppTypography.caption.copyWith(
                                    color: AppColors.warning,
                                  ),
                                ),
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
                              'Category Budgets · $_periodLabel',
                              style: AppTypography.h5,
                            ),
                            Text(
                              _periodType,
                              style: AppTypography.caption.copyWith(
                                color: AppColors.primary,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: AppSpacing.s2),

                        budgetsListAsync.when(
                          loading: () => const Center(
                            child: Padding(
                              padding: EdgeInsets.all(32),
                              child: CircularProgressIndicator(),
                            ),
                          ),
                          error: (e, _) => AppErrorState(
                            title: 'Could not load budgets',
                            subtitle: FinanceFeedback.load(e).subtitle,
                            onRetry: () =>
                                ref.invalidate(financeBudgetsListProvider),
                          ),
                          data: (budgets) {
                            if (budgets.isEmpty) {
                              return AppEmptyState(
                                title: 'No Budgets Configured',
                                subtitle:
                                    'Set category budgets for $_periodLabel to start monitoring institutional expenditure limits.',
                                icon: Icons.account_balance_wallet_outlined,
                                actionLabel: '+ Set First Budget',
                                onAction: () async {
                                  final saved = await SetBudgetSheet.show(
                                    context,
                                    defaultPeriodType: _periodType,
                                    defaultPeriodLabel: _periodLabel,
                                  );
                                  if (saved == true) {
                                    ref.invalidate(financeBudgetsListProvider);
                                  }
                                },
                              );
                            }

                            return Column(
                              children: budgets.map((b) {
                                return _BudgetCard(
                                  budget: b,
                                  onEdit: () async {
                                    final saved = await SetBudgetSheet.show(
                                      context,
                                      existingBudget: b,
                                    );
                                    if (saved == true) {
                                      ref.invalidate(
                                        financeBudgetsListProvider,
                                      );
                                    }
                                  },
                                  onViewExpenses: () {
                                    context.push(Routes.tenantFinanceExpense);
                                  },
                                );
                              }).toList(),
                            );
                          },
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _BudgetCard extends StatelessWidget {
  const _BudgetCard({
    required this.budget,
    required this.onEdit,
    required this.onViewExpenses,
  });

  final FinanceBudgetDto budget;
  final VoidCallback onEdit;
  final VoidCallback onViewExpenses;

  Color get _statusColor {
    switch (budget.status.toUpperCase()) {
      case 'OVER_BUDGET':
        return AppColors.error;
      case 'NEAR_LIMIT':
        return AppColors.warning;
      case 'OK':
      default:
        return AppColors.success;
    }
  }

  Color get _statusBg {
    switch (budget.status.toUpperCase()) {
      case 'OVER_BUDGET':
        return AppColors.errorSubtle;
      case 'NEAR_LIMIT':
        return AppColors.warningSubtle;
      case 'OK':
      default:
        return AppColors.successSubtle;
    }
  }

  String get _statusLabel {
    return '';
  }

  @override
  Widget build(BuildContext context) {
    final pctUsed = (budget.percentageUsed / 100).clamp(0.0, 1.0);

    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.s3),
      child: AppCard(
        padding: const EdgeInsets.all(AppSpacing.s4),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Wrap(
              alignment: WrapAlignment.spaceBetween,
              crossAxisAlignment: WrapCrossAlignment.center,
              spacing: AppSpacing.s2,
              runSpacing: AppSpacing.s1,
              children: [
                Text(budget.categoryName, style: AppTypography.h5),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 3,
                  ),
                  decoration: BoxDecoration(
                    color: _statusBg,
                    borderRadius: BorderRadius.circular(AppRadius.sm),
                  ),
                  child: Text(
                    _statusLabel,
                    style: AppTypography.caption.copyWith(
                      color: _statusColor,
                      fontWeight: FontWeight.w700,
                      fontSize: 11,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.s3),

            ClipRRect(
              borderRadius: BorderRadius.circular(AppRadius.sm),
              child: LinearProgressIndicator(
                value: pctUsed,
                backgroundColor: AppColors.surfaceSunken,
                valueColor: AlwaysStoppedAnimation<Color>(_statusColor),
                minHeight: 8,
              ),
            ),
            const SizedBox(height: AppSpacing.s2),

            Wrap(
              alignment: WrapAlignment.spaceBetween,
              crossAxisAlignment: WrapCrossAlignment.center,
              spacing: AppSpacing.s2,
              runSpacing: AppSpacing.s2,
              children: [
                Text(
                  'Spent: PKR ${budget.actualSpent.toStringAsFixed(0)} / ${budget.budgetAmount.toStringAsFixed(0)}',
                  style: AppTypography.caption.copyWith(
                    color: AppColors.textSecondary,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                Text(
                  '${budget.percentageUsed.toStringAsFixed(1)}% used',
                  style: AppTypography.caption.copyWith(
                    color: _statusColor,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.s2),

            Wrap(
              alignment: WrapAlignment.spaceBetween,
              crossAxisAlignment: WrapCrossAlignment.center,
              spacing: AppSpacing.s2,
              runSpacing: AppSpacing.s2,
              children: [
                Text(
                  'Remaining: PKR ${budget.remainingAmount.toStringAsFixed(0)}',
                  style: AppTypography.bodySmall.copyWith(
                    color: budget.remainingAmount < 0
                        ? AppColors.error
                        : AppColors.primary,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                Wrap(
                  children: [
                    TextButton(
                      onPressed: onEdit,
                      style: TextButton.styleFrom(
                        padding: const EdgeInsets.symmetric(horizontal: 8),
                      ),
                      child: const Text('Edit'),
                    ),
                    TextButton(
                      onPressed: onViewExpenses,
                      style: TextButton.styleFrom(
                        padding: const EdgeInsets.symmetric(horizontal: 8),
                      ),
                      child: const Text('Expenses'),
                    ),
                  ],
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _SegmentTab extends StatelessWidget {
  const _SegmentTab({
    required this.label,
    required this.isSelected,
    required this.onTap,
  });

  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(AppRadius.md),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 10),
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: isSelected ? AppColors.primary : Colors.transparent,
          borderRadius: BorderRadius.circular(AppRadius.md),
        ),
        child: Text(
          label,
          style: AppTypography.bodySmall.copyWith(
            fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
            color: isSelected ? AppColors.textInverse : AppColors.textPrimary,
          ),
        ),
      ),
    );
  }
}
