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
import '../../../../localization/app_strings.dart';
import '../../../../shared/widgets/form_pickers.dart';

class FinanceDashboardScreen extends ConsumerStatefulWidget {
  const FinanceDashboardScreen({super.key});

  @override
  ConsumerState<FinanceDashboardScreen> createState() =>
      _FinanceDashboardScreenState();
}

class _FinanceDashboardScreenState
    extends ConsumerState<FinanceDashboardScreen> {
  String _period = 'this_month';
  String _track = 'all';

  FinanceDashboardQuery get _query => FinanceDashboardQuery(
    period: _period,
    trackType: _track == 'all' ? null : _track,
  );

  @override
  Widget build(BuildContext context) {
    final dashboardAsync = ref.watch(financeDashboardProvider(_query));

    return Scaffold(
      backgroundColor: AppColors.surfaceCanvas,
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const TenantSubpageHeader(
            fallbackRoute: Routes.tenantDashboard,
            titleEn: 'Finance Overview',
            titleUr: 'مالی جائزہ',
          ),
          Expanded(
            child: RefreshIndicator(
              onRefresh: () async {
                ref.invalidate(financeDashboardProvider(_query));
              },
              child: CustomScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                slivers: [
                  SliverToBoxAdapter(
                    child: ResponsivePageWidth(
                      child: Padding(
                        padding: const EdgeInsets.only(
                          top: AppSpacing.s4,
                          bottom: AppSpacing.s6,
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            InstitutionTrackSelector(
                              value: _track,
                              includeAll: true,
                              onChanged: (t) => setState(() => _track = t),
                            ),
                            if (ref.watch(isHybridInstitutionProvider))
                              const SizedBox(height: AppSpacing.s3),
                            FinancePeriodPicker(
                              value: _period,
                              onChanged: (p) => setState(() => _period = p),
                            ),
                            const SizedBox(height: AppSpacing.s4),

                            dashboardAsync.when(
                              loading: () => const _DashboardSkeleton(),
                              error: (e, _) => AppErrorState(
                                title: 'Could not load finance overview',
                                subtitle: FinanceFeedback.load(e).subtitle,
                                onRetry: () => ref.invalidate(
                                  financeDashboardProvider(_query),
                                ),
                              ),
                              data: (data) => _DashboardContent(data: data),
                            ),
                          ],
                        ),
                      ),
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
}

class _DashboardContent extends ConsumerWidget {
  const _DashboardContent({required this.data});

  final FinanceDashboardDto data;

  String _formatPkr(double amount) {
    return '';
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Container(
          padding: const EdgeInsets.all(AppSpacing.s6),
          decoration: BoxDecoration(
            color: AppColors.primary,
            borderRadius: BorderRadius.circular(AppRadius.xxl),
            boxShadow: [
              BoxShadow(
                color: AppColors.primary.withValues(alpha: 0.28),
                blurRadius: 16,
                offset: const Offset(0, 6),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                '${AppStrings.financeClosingBalance.en.toUpperCase()} · ${AppStrings.financeClosingBalance.ur} · ${data.period.isNotEmpty ? data.period.toUpperCase() : ""}',
                style: AppTypography.caption.copyWith(
                  color: Colors.white.withValues(alpha: 0.85),
                  fontWeight: FontWeight.w700,
                  letterSpacing: 0.8,
                ),
              ),
              const SizedBox(height: AppSpacing.s2),
              FittedBox(
                fit: BoxFit.scaleDown,
                alignment: Alignment.centerLeft,
                child: Text(
                  'PKR ${data.currentBalance.toStringAsFixed(0).replaceAllMapped(RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'), (Match m) => '${m[1]},')}',
                  style: AppTypography.h1.copyWith(
                    color: Colors.white,
                    fontWeight: FontWeight.w700,
                    fontSize: 32,
                  ),
                ),
              ),
              const SizedBox(height: AppSpacing.s1),
              Text(
                '${AppStrings.financeOpeningBalance.en}: PKR ${data.openingBalance.toStringAsFixed(0)} · ${AppStrings.financeOpeningBalance.ur}',
                style: AppTypography.caption.copyWith(
                  color: Colors.white.withValues(alpha: 0.8),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.s5),

        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text('At a Glance · ایک نظر میں', style: AppTypography.h4),
            Text(
              data.period.isNotEmpty ? data.period : 'Overview',
              style: AppTypography.caption.copyWith(
                color: AppColors.textSecondary,
              ),
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.s3),

        ResponsiveCardGrid(
          phoneColumns: 2,
          tabletColumns: 4,
          desktopColumns: 4,
          minItemWidth: 140,
          children: [
            _StatTile(
              icon: Icons.arrow_upward_rounded,
              iconBg: AppColors.successSubtle,
              iconFg: AppColors.success,
              value: 'PKR ${_formatPkr(data.totalIncome)}',
              label: 'Total Income',
              badgeText:
                  '${data.incomeTrendPct >= 0 ? "+" : ""}${data.incomeTrendPct.toStringAsFixed(1)}%',
              badgeIsSuccess: data.incomeTrendPct >= 0,
            ),
            _StatTile(
              icon: Icons.arrow_downward_rounded,
              iconBg: AppColors.errorSubtle,
              iconFg: AppColors.error,
              value: 'PKR ${_formatPkr(data.totalExpenses)}',
              label: 'Total Expenses',
              badgeText:
                  '${data.expenseTrendPct >= 0 ? "+" : ""}${data.expenseTrendPct.toStringAsFixed(1)}%',
              badgeIsSuccess: data.expenseTrendPct <= 0,
            ),
            _StatTile(
              icon: Icons.warning_amber_rounded,
              iconBg: AppColors.warningSubtle,
              iconFg: AppColors.warning,
              value: 'PKR ${_formatPkr(data.outstandingFeesAmount)}',
              label: 'Outstanding Fees',
              helperText: '${data.outstandingFeesStudentsCount} students',
            ),
            _StatTile(
              icon: Icons.favorite_border_rounded,
              iconBg: AppColors.accentSubtle,
              iconFg: AppColors.accentPressed,
              value: 'PKR ${_formatPkr(data.offlineDonationsAmount)}',
              label: 'Offline Donations',
              helperText: '${data.offlineDonationsDonorsCount} donors',
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.s5),

        if (data.cashflowTrend.isNotEmpty) ...[
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('Cash Flow · کیش فلو', style: AppTypography.h4),
              Text(
                '6 months',
                style: AppTypography.caption.copyWith(
                  color: AppColors.textSecondary,
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.s3),
          _CashflowBarChart(trend: data.cashflowTrend),
          const SizedBox(height: AppSpacing.s5),
        ],

        if (data.incomeMix.isNotEmpty || data.expenseMix.isNotEmpty) ...[
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Category Distributions · اقسام کی تقسیم',
                style: AppTypography.h4,
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.s3),
          _DistributionCard(
            title: 'Income Mix · آمدنی کی اقسام',
            items: data.incomeMix,
            barColor: AppColors.primary,
          ),
          const SizedBox(height: AppSpacing.s3),
          _DistributionCard(
            title: 'Expense Mix · اخراجات کی اقسام',
            items: data.expenseMix,
            barColor: AppColors.error,
          ),
          const SizedBox(height: AppSpacing.s5),
        ],

        Text('Fee Collection · فیس وصولی', style: AppTypography.h4),
        const SizedBox(height: AppSpacing.s3),
        AppCard(
          padding: const EdgeInsets.all(AppSpacing.s4),
          child: ResponsiveCardGrid(
            phoneColumns: 1,
            tabletColumns: 3,
            desktopColumns: 3,
            minItemWidth: 150,
            children: [
              _FactItem(
                label: 'Collected',
                value: 'PKR ${_formatPkr(data.feeSummary.totalCollected)}',
                valueColor: AppColors.success,
              ),
              _FactItem(
                label: 'Pending',
                value: 'PKR ${_formatPkr(data.feeSummary.pendingAmount)}',
                valueColor: AppColors.warning,
              ),
              _FactItem(
                label: 'Overdue',
                value: 'PKR ${_formatPkr(data.feeSummary.overdueAmount)}',
                valueColor: AppColors.error,
              ),
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.s5),

        Text('Quick Actions · فوری اقدامات', style: AppTypography.h4),
        const SizedBox(height: AppSpacing.s3),
        ResponsiveCardGrid(
          phoneColumns: 2,
          tabletColumns: 4,
          desktopColumns: 4,
          minItemWidth: 140,
          children: [
            _QuickActionTile(
              icon: Icons.add_circle_outline,
              title: 'Add Income',
              subtitle: 'آمدنی درج کریں',
              isPrimary: true,
              onTap: () async {
                final saved = await AddIncomeSheet.show(context);
                if (saved == true) {
                  ref.invalidate(financeDashboardProvider);
                }
              },
            ),
            _QuickActionTile(
              icon: Icons.remove_circle_outline,
              title: 'Add Expense',
              subtitle: 'اخراجات درج کریں',
              isPrimary: false,
              onTap: () async {
                final saved = await AddExpenseSheet.show(context);
                if (saved == true) {
                  ref.invalidate(financeDashboardProvider);
                }
              },
            ),
            _QuickActionTile(
              icon: Icons.account_balance_wallet_outlined,
              title: 'Budgets',
              subtitle: 'بجٹ مینجمنٹ',
              isPrimary: false,
              onTap: () => context.push(Routes.tenantFinanceBudgets),
            ),
          ],
        ),
      ],
    );
  }
}

class _StatTile extends StatelessWidget {
  const _StatTile({
    required this.icon,
    required this.iconBg,
    required this.iconFg,
    required this.value,
    required this.label,
    this.badgeText,
    this.badgeIsSuccess,
    this.helperText,
  });

  final IconData icon;
  final Color iconBg;
  final Color iconFg;
  final String value;
  final String label;
  final String? badgeText;
  final bool? badgeIsSuccess;
  final String? helperText;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.s3),
      decoration: BoxDecoration(
        color: AppColors.surfaceDefault,
        borderRadius: BorderRadius.circular(AppRadius.lg),
        border: Border.all(color: AppColors.borderDefault),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Container(
            width: 32,
            height: 32,
            decoration: BoxDecoration(
              color: iconBg,
              borderRadius: BorderRadius.circular(AppRadius.sm),
            ),
            child: Icon(icon, color: iconFg, size: 18),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                value,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppTypography.h4.copyWith(fontSize: 16),
              ),
              const SizedBox(height: 2),
              Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppTypography.caption.copyWith(
                  color: AppColors.textSecondary,
                ),
              ),
            ],
          ),
          if (badgeText != null)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
              decoration: BoxDecoration(
                color: badgeIsSuccess == true
                    ? AppColors.successSubtle
                    : AppColors.errorSubtle,
                borderRadius: BorderRadius.circular(AppRadius.sm),
              ),
              child: Text(
                badgeText!,
                style: AppTypography.caption.copyWith(
                  color: badgeIsSuccess == true
                      ? AppColors.success
                      : AppColors.error,
                  fontWeight: FontWeight.w700,
                  fontSize: 10,
                ),
              ),
            )
          else if (helperText != null)
            Text(
              helperText!,
              style: AppTypography.caption.copyWith(
                color: AppColors.textTertiary,
                fontSize: 11,
              ),
            ),
        ],
      ),
    );
  }
}

class _CashflowBarChart extends StatelessWidget {
  const _CashflowBarChart({required this.trend});

  final List<FinanceCashflowTrendDto> trend;

  @override
  Widget build(BuildContext context) {
    double maxVal = 1;
    for (final t in trend) {
      if (t.income > maxVal) maxVal = t.income;
      if (t.expenses > maxVal) maxVal = t.expenses;
    }

    return AppCard(
      padding: const EdgeInsets.all(AppSpacing.s5),
      child: Column(
        children: [
          SizedBox(
            height: 140,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: trend.map((item) {
                final incH = (item.income / maxVal).clamp(0.05, 1.0);
                final expH = (item.expenses / maxVal).clamp(0.05, 1.0);

                return Expanded(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 4),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        Expanded(
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.end,
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Flexible(
                                child: FractionallySizedBox(
                                  heightFactor: incH,
                                  child: Container(
                                    decoration: BoxDecoration(
                                      color: AppColors.primary,
                                      borderRadius: const BorderRadius.vertical(
                                        top: Radius.circular(4),
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                              const SizedBox(width: 3),

                              Flexible(
                                child: FractionallySizedBox(
                                  heightFactor: expH,
                                  child: Container(
                                    decoration: BoxDecoration(
                                      color: AppColors.error,
                                      borderRadius: const BorderRadius.vertical(
                                        top: Radius.circular(4),
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          item.month,
                          style: AppTypography.caption.copyWith(
                            color: AppColors.textTertiary,
                            fontSize: 11,
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              }).toList(),
            ),
          ),
          const SizedBox(height: AppSpacing.s3),
          Divider(color: AppColors.borderDefault, height: 1),
          const SizedBox(height: AppSpacing.s3),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              _LegendDot(color: AppColors.primary, label: 'Income'),
              const SizedBox(width: AppSpacing.s5),
              _LegendDot(color: AppColors.error, label: 'Expenses'),
            ],
          ),
        ],
      ),
    );
  }
}

class _LegendDot extends StatelessWidget {
  const _LegendDot({required this.color, required this.label});

  final Color color;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 10,
          height: 10,
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(2),
          ),
        ),
        const SizedBox(width: 6),
        Text(
          label,
          style: AppTypography.caption.copyWith(color: AppColors.textSecondary),
        ),
      ],
    );
  }
}

class _DistributionCard extends StatelessWidget {
  const _DistributionCard({
    required this.title,
    required this.items,
    required this.barColor,
  });

  final String title;
  final List<FinanceCategoryDistributionDto> items;
  final Color barColor;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      padding: const EdgeInsets.all(AppSpacing.s4),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: AppTypography.h5),
          const SizedBox(height: AppSpacing.s3),
          ...items.map((item) {
            return Padding(
              padding: const EdgeInsets.only(bottom: AppSpacing.s3),
              child: Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(item.categoryName, style: AppTypography.bodySmall),
                      Text(
                        '${item.percentage.toStringAsFixed(1)}%',
                        style: AppTypography.bodySmall.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(AppRadius.sm),
                    child: LinearProgressIndicator(
                      value: (item.percentage / 100).clamp(0.0, 1.0),
                      backgroundColor: AppColors.surfaceSunken,
                      valueColor: AlwaysStoppedAnimation<Color>(barColor),
                      minHeight: 6,
                    ),
                  ),
                ],
              ),
            );
          }),
        ],
      ),
    );
  }
}

class _FactItem extends StatelessWidget {
  const _FactItem({
    required this.label,
    required this.value,
    required this.valueColor,
  });

  final String label;
  final String value;
  final Color valueColor;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(
          label,
          style: AppTypography.caption.copyWith(color: AppColors.textTertiary),
        ),
        const SizedBox(height: 2),
        Text(
          value,
          style: AppTypography.body.copyWith(
            fontWeight: FontWeight.w700,
            color: valueColor,
          ),
        ),
      ],
    );
  }
}

class _QuickActionTile extends StatelessWidget {
  const _QuickActionTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.isPrimary,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final bool isPrimary;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: isPrimary ? AppColors.primary : AppColors.surfaceDefault,
      borderRadius: BorderRadius.circular(AppRadius.lg),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppRadius.lg),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(AppRadius.lg),
            border: Border.all(
              color: isPrimary ? AppColors.primary : AppColors.borderDefault,
            ),
          ),
          child: Row(
            children: [
              Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  color: isPrimary
                      ? Colors.white.withValues(alpha: 0.2)
                      : AppColors.surfaceSunken,
                  borderRadius: BorderRadius.circular(AppRadius.md),
                ),
                child: Icon(
                  icon,
                  size: 20,
                  color: isPrimary ? AppColors.textInverse : AppColors.primary,
                ),
              ),
              const SizedBox(width: AppSpacing.s2),
              Expanded(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTypography.bodySmall.copyWith(
                        fontWeight: FontWeight.w700,
                        color: isPrimary
                            ? AppColors.textInverse
                            : AppColors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 1),
                    Text(
                      subtitle,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTypography.caption.copyWith(
                        fontSize: 10,
                        color: isPrimary
                            ? Colors.white.withValues(alpha: 0.8)
                            : AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _DashboardSkeleton extends StatelessWidget {
  const _DashboardSkeleton();

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Container(
          height: 120,
          decoration: BoxDecoration(
            color: AppColors.surfaceSunken,
            borderRadius: BorderRadius.circular(AppRadius.xxl),
          ),
        ),
        const SizedBox(height: AppSpacing.s4),
        Container(
          height: 180,
          decoration: BoxDecoration(
            color: AppColors.surfaceSunken,
            borderRadius: BorderRadius.circular(AppRadius.lg),
          ),
        ),
      ],
    );
  }
}
