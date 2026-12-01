import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../../../app/route_guards.dart';
import '../../../../shared/widgets/layout/responsive_layout.dart';
import '../../../../shared/widgets/ui/ui.dart';
import '../../../../theme/app_theme_tokens.dart';
import '../../../tenant/presentation/widgets/tenant_subpage_header.dart';
import '../../data/models/fee_dto.dart';
import '../providers/fee_providers.dart';
import '../fee_feedback.dart';
import '../../../../shared/widgets/form_pickers.dart';

class FeeAnalyticsScreen extends ConsumerStatefulWidget {
  const FeeAnalyticsScreen({super.key});

  @override
  ConsumerState<FeeAnalyticsScreen> createState() => _FeeAnalyticsScreenState();
}

class _FeeAnalyticsScreenState extends ConsumerState<FeeAnalyticsScreen> {
  String _selectedRange = 'this_month';

  String _track = 'all';

  @override
  Widget build(BuildContext context) {
    final analyticsAsync = ref.watch(
      feeAnalyticsProvider((
        period: _selectedRange,
        track: _track == 'all' ? null : _track,
      )),
    );

    return Scaffold(
      backgroundColor: AppColors.surfaceCanvas,
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const TenantSubpageHeader(
            fallbackRoute: Routes.tenantDashboard,
            titleEn: 'Fee Analytics & Defaulters',
            titleUr: 'فیس تجزیہ اور نادہندگان رپورٹ',
          ),
          Expanded(
            child: RefreshIndicator(
              onRefresh: () async {
                ref.invalidate(feeAnalyticsProvider);
                ref.invalidate(feeDueRecordsProvider);
              },
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(vertical: 16),
                child: ResponsivePageWidth(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      InstitutionTrackSelector(
                        value: _track,
                        includeAll: true,
                        onChanged: (t) => setState(() => _track = t),
                      ),
                      if (ref.watch(isHybridInstitutionProvider))
                        const SizedBox(height: AppSpacing.s3),

                      LayoutBuilder(
                        builder: (context, constraints) => Align(
                          alignment: Alignment.centerRight,
                          child: SizedBox(
                            width: constraints.maxWidth >= 600
                                ? constraints.maxWidth / 2
                                : constraints.maxWidth,
                            child: Container(
                              padding: const EdgeInsets.all(AppSpacing.s3),
                              decoration: BoxDecoration(
                                color: AppColors.surfaceDefault,
                                borderRadius: BorderRadius.circular(
                                  AppRadius.lg,
                                ),
                                border: Border.all(
                                  color: AppColors.borderDefault,
                                ),
                              ),
                              child: Row(
                                children: [
                                  const Icon(
                                    Icons.calendar_month_outlined,
                                    size: 18,
                                    color: AppColors.primary,
                                  ),
                                  const SizedBox(width: AppSpacing.s2),
                                  const Text(
                                    'Time range',
                                    style: TextStyle(
                                      fontSize: 13,
                                      fontWeight: FontWeight.w400,
                                      color: AppColors.textPrimary,
                                    ),
                                  ),
                                  const SizedBox(width: AppSpacing.s3),
                                  Expanded(
                                    child: DropdownButtonFormField<String>(
                                      initialValue: _selectedRange,
                                      isExpanded: true,
                                      style: AppTypography.bodySmall.copyWith(
                                        fontSize: 13,
                                        fontWeight: FontWeight.w400,
                                        color: AppColors.textPrimary,
                                      ),
                                      decoration: InputDecoration(
                                        isDense: true,
                                        filled: true,
                                        fillColor: AppColors.surfaceCanvas,
                                        contentPadding:
                                            const EdgeInsets.symmetric(
                                              horizontal: AppSpacing.s3,
                                              vertical: AppSpacing.s2,
                                            ),
                                        border: OutlineInputBorder(
                                          borderRadius: BorderRadius.circular(
                                            AppRadius.md,
                                          ),
                                          borderSide: const BorderSide(
                                            color: AppColors.borderDefault,
                                          ),
                                        ),
                                      ),
                                      items: [
                                        for (final option
                                            in financePeriodOptions)
                                          DropdownMenuItem(
                                            value: option.$1,
                                            child: Text(
                                              '${option.$2.en} · ${option.$2.ur}',
                                              overflow: TextOverflow.ellipsis,
                                            ),
                                          ),
                                      ],
                                      onChanged: (val) {
                                        if (val != null) {
                                          setState(() => _selectedRange = val);
                                        }
                                      },
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 12),

                      analyticsAsync.when(
                        loading: () => const Center(
                          child: Padding(
                            padding: EdgeInsets.all(40),
                            child: CircularProgressIndicator(),
                          ),
                        ),
                        error: (err, _) => Center(
                          child: Padding(
                            padding: const EdgeInsets.all(24),
                            child: Text(FeeFeedback.load(err).subtitle),
                          ),
                        ),
                        data: (analytics) => _buildAnalyticsContent(analytics),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAnalyticsContent(FeeAnalyticsDto analytics) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        ResponsiveCardGrid(
          minItemWidth: 210,
          children: [
            _buildStatCard(
              title: 'Total Collected',
              urduTitle: 'کل وصول شدہ',
              value:
                  'PKR ${NumberFormat('#,##0').format(analytics.totalCollectedPkr)}',
              icon: Icons.account_balance_wallet_outlined,
              color: AppColors.success,
            ),
            _buildStatCard(
              title: 'Pending Dues',
              urduTitle: 'زیر التواء واجبات',
              value:
                  'PKR ${NumberFormat('#,##0').format(analytics.totalPendingPkr)}',
              icon: Icons.pending_actions_outlined,
              color: AppColors.accent,
            ),
            _buildStatCard(
              title: 'Overdue Amount',
              urduTitle: 'واجب الادا بقایا',
              value:
                  'PKR ${NumberFormat('#,##0').format(analytics.totalOverduePkr)}',
              icon: Icons.warning_amber_rounded,
              color: AppColors.error,
            ),
            _buildStatCard(
              title: 'Collection Rate',
              urduTitle: 'وصولی کی شرح',
              value: '${analytics.collectionPercentage.toStringAsFixed(1)}%',
              icon: Icons.trending_up_rounded,
              color: AppColors.primary,
            ),
          ],
        ),
        const SizedBox(height: 24),

        Card(
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
            side: const BorderSide(color: AppColors.borderDefault),
          ),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Darja-wise Summary / درجہ وار وصولی',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: AppColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 12),
                if (analytics.darjaSummaries.isEmpty)
                  const Padding(
                    padding: EdgeInsets.all(16),
                    child: Center(
                      child: Text(
                        'No Darja summary data for this period.',
                        style: TextStyle(color: AppColors.textSecondary),
                      ),
                    ),
                  )
                else
                  ListView.separated(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: analytics.darjaSummaries.length,
                    separatorBuilder: (context, index) => const Divider(
                      height: 1,
                      color: AppColors.borderDefault,
                    ),
                    itemBuilder: (context, idx) {
                      final item = analytics.darjaSummaries[idx];
                      return Padding(
                        padding: const EdgeInsets.symmetric(vertical: 10),
                        child: Row(
                          children: [
                            Expanded(
                              flex: 3,
                              child: Text(
                                item.scopeName.isNotEmpty
                                    ? item.scopeName
                                    : 'Darja',
                                style: const TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                            Expanded(
                              flex: 2,
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.end,
                                children: [
                                  Text(
                                    'PKR ${NumberFormat('#,##0').format(item.totalCollectedPkr)}',
                                    style: const TextStyle(
                                      fontSize: 13,
                                      fontWeight: FontWeight.bold,
                                      color: AppColors.success,
                                    ),
                                  ),
                                  Text(
                                    'Due: PKR ${NumberFormat('#,##0').format(item.totalPendingPkr)}',
                                    style: const TextStyle(
                                      fontSize: 11,
                                      color: AppColors.textSecondary,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      );
                    },
                  ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 24),

        Card(
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
            side: const BorderSide(color: AppColors.borderDefault),
          ),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Row(
                      children: [
                        Icon(
                          Icons.report_problem_outlined,
                          color: AppColors.error,
                          size: 20,
                        ),
                        SizedBox(width: 8),
                        Text(
                          'Defaulter Students / نادہندگان',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: AppColors.textPrimary,
                          ),
                        ),
                      ],
                    ),
                    Text(
                      '${analytics.defaulters.length} Students',
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                        color: AppColors.error,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                if (analytics.defaulters.isEmpty)
                  const Padding(
                    padding: EdgeInsets.all(24),
                    child: Center(
                      child: Column(
                        children: [
                          Icon(
                            Icons.check_circle_outline,
                            color: AppColors.success,
                            size: 36,
                          ),
                          SizedBox(height: 8),
                          Text(
                            'No Fee Defaulters! All dues are clear.',
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                              color: AppColors.success,
                            ),
                          ),
                        ],
                      ),
                    ),
                  )
                else
                  ListView.separated(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: analytics.defaulters.length,
                    separatorBuilder: (context, index) => const Divider(
                      height: 1,
                      color: AppColors.borderDefault,
                    ),
                    itemBuilder: (context, idx) {
                      final def = analytics.defaulters[idx];
                      return ListTile(
                        contentPadding: EdgeInsets.zero,
                        title: Wrap(
                          spacing: 8,
                          runSpacing: 4,
                          crossAxisAlignment: WrapCrossAlignment.center,
                          children: [
                            Text(
                              def.studentName,
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 14,
                              ),
                            ),
                            _overdueBadge(def.daysOverdue),
                          ],
                        ),
                        subtitle: Text(
                          '${def.scopeName.isNotEmpty ? def.scopeName : "Student"} · Code: ${def.studentCode}',
                          style: const TextStyle(fontSize: 12),
                        ),
                        trailing: IconButton(
                          icon: const Icon(
                            Icons.payment,
                            color: AppColors.primary,
                            size: 20,
                          ),
                          tooltip:
                              'Collect PKR ${NumberFormat('#,##0').format(def.totalOverduePkr)}',
                          onPressed: () {
                            context.push(
                              '${Routes.tenantFeeCollection}?studentId=${def.studentId}',
                            );
                          },
                        ),
                      );
                    },
                  ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _overdueBadge(int days) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      decoration: BoxDecoration(
        color: AppColors.error.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(4),
      ),
      child: Text(
        '${days}d Overdue',
        style: const TextStyle(
          fontSize: 10,
          fontWeight: FontWeight.bold,
          color: AppColors.error,
        ),
      ),
    );
  }

  Widget _buildStatCard({
    required String title,
    required String urduTitle,
    required String value,
    required IconData icon,
    required Color color,
  }) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.s4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(AppRadius.lg),
        border: Border.all(color: color.withValues(alpha: 0.2)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Text(
                  title,
                  maxLines: 2,
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textSecondary,
                  ),
                ),
              ),
              const SizedBox(width: AppSpacing.s2),
              Flexible(
                child: Text(
                  urduTitle,
                  textDirection: ui.TextDirection.rtl,
                  textAlign: TextAlign.end,
                  maxLines: 2,
                  style: AppTypography.urduBody.copyWith(
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textPrimary,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.s4),
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Expanded(
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: AlignmentDirectional.centerStart,
                  child: Text(
                    value,
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: color,
                    ),
                  ),
                ),
              ),
              Icon(icon, color: color, size: 22),
            ],
          ),
        ],
      ),
    );
  }
}
