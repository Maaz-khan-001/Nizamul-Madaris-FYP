import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../app/route_guards.dart';
import '../../../../core/utils/date_formatter.dart';
import '../../../../shared/widgets/ui/ui.dart';
import '../../../../theme/app_theme_tokens.dart';
import '../module2_feedback.dart';
import '../widgets/tenant_layout.dart';
import '../widgets/tenant_subpage_header.dart';
import '../providers/module2_notifier.dart';
import '../providers/tenant_notifier.dart';

class TenantAnalyticsScreen extends ConsumerWidget {
  const TenantAnalyticsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final profile = ref.watch(tenantProfileProvider).asData?.value;
    final analyticsAsync = ref.watch(tenantAnalyticsProvider);

    return TenantSubpageScaffold(
      header: const TenantSubpageHeader(
        fallbackRoute: Routes.tenantDashboard,
        titleEn: 'Tenant Analytics',
        titleUr: 'ادارے کے اعداد و شمار',
      ),
      body: analyticsAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => AppErrorState(
          title: 'Could not load analytics',
          subtitle: Module2Feedback.load(e, record: 'analytics'),
          onRetry: () => ref.invalidate(tenantAnalyticsProvider),
        ),
        data: (analytics) {
          final isHybrid =
              profile?.isHybrid == true ||
              analytics.institutionType.toLowerCase() == 'hybrid';
          final totalStudents = analytics.activeStudentsTotal;
          final madrasaShare = _share(
            analytics.activeStudentsMadrasa,
            totalStudents,
          );
          final schoolShare = _share(
            analytics.activeStudentsSchool,
            totalStudents,
          );
          return RefreshIndicator(
            onRefresh: () async => ref.invalidate(tenantAnalyticsProvider),
            child: ListView(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.s4,
                AppSpacing.s3,
                AppSpacing.s4,
                AppSpacing.s8,
              ),
              children: [
                _AnalyticsHeader(
                  tenantStatus: analytics.tenantStatus,
                  institutionType: analytics.institutionType,
                ),
                const SizedBox(height: AppSpacing.s3),
                LayoutBuilder(
                  builder: (context, constraints) {
                    final columns = constraints.maxWidth >= 900
                        ? 4
                        : constraints.maxWidth >= 340
                        ? 2
                        : 1;
                    final cardWidth =
                        (constraints.maxWidth - AppSpacing.s3 * (columns - 1)) /
                        columns;
                    return Wrap(
                      spacing: AppSpacing.s3,
                      runSpacing: AppSpacing.s3,
                      children: [
                        _CompactMetricCard(
                          width: cardWidth,
                          label: 'Active Students',
                          value: '${analytics.activeStudentsTotal}',
                          icon: Icons.groups_outlined,
                          detail: isHybrid
                              ? 'Madrasa ${analytics.activeStudentsMadrasa} - School ${analytics.activeStudentsSchool}'
                              : 'Madrasa track',
                        ),
                        _CompactMetricCard(
                          width: cardWidth,
                          label: 'Active Staff',
                          value: '${analytics.activeStaffCount}',
                          icon: Icons.badge_outlined,
                          detail: 'Teaching staff',
                        ),
                        _CompactMetricCard(
                          width: cardWidth,
                          label: 'Job Postings',
                          value: '${analytics.totalJobPostings}',
                          icon: Icons.work_outline,
                          detail: analytics.jobPostings.isEmpty
                              ? 'No active breakdown'
                              : '${analytics.jobPostings.length} statuses',
                        ),
                        _CompactMetricCard(
                          width: cardWidth,
                          label: 'Profile Views',
                          value: '${analytics.profileViews}',
                          icon: Icons.visibility_outlined,
                          detail: 'Public discovery',
                        ),
                      ],
                    );
                  },
                ),
                const SizedBox(height: AppSpacing.s4),
                LayoutBuilder(
                  builder: (context, constraints) {
                    final twoColumns = constraints.maxWidth >= 860;
                    final children = [
                      _TrackBreakdownCard(
                        isHybrid: isHybrid,
                        madrasaCount: analytics.activeStudentsMadrasa,
                        schoolCount: analytics.activeStudentsSchool,
                        madrasaShare: madrasaShare,
                        schoolShare: schoolShare,
                        institutionType: analytics.institutionType,
                      ),
                      _JobStatusCard(statuses: analytics.jobPostings),
                    ];
                    if (!twoColumns) {
                      return Column(
                        children: children
                            .map(
                              (child) => Padding(
                                padding: const EdgeInsets.only(
                                  bottom: AppSpacing.s4,
                                ),
                                child: child,
                              ),
                            )
                            .toList(),
                      );
                    }
                    return Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(child: children[0]),
                        const SizedBox(width: AppSpacing.s4),
                        Expanded(child: children[1]),
                      ],
                    );
                  },
                ),
                const SizedBox(height: AppSpacing.s4),
                AppCard(
                  padding: const EdgeInsets.all(AppSpacing.s3),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          const Icon(
                            Icons.workspace_premium_outlined,
                            color: AppColors.primary,
                          ),
                          const SizedBox(width: AppSpacing.s2),
                          Expanded(
                            child: Text(
                              'Subscription Snapshot',
                              style: AppTypography.h5,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: AppSpacing.s2),
                      Align(
                        alignment: Alignment.centerLeft,
                        child: AppStatusBadge(
                          label: analytics.tenantStatus,
                          type: _tenantBadge(analytics.tenantStatus),
                        ),
                      ),
                      const SizedBox(height: AppSpacing.s3),
                      _MetricRow(
                        label: 'Tenant Status',
                        value: analytics.tenantStatus,
                      ),
                      _MetricRow(
                        label: 'Trial Ends',
                        value: AppDateFormatter.formatDate(
                          analytics.trialEndsAt,
                        ),
                      ),
                      _MetricRow(
                        label: 'Write Access',
                        value: analytics.tenantStatus == 'active'
                            ? 'Available'
                            : 'May be restricted',
                      ),
                    ],
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

class _CompactMetricCard extends StatelessWidget {
  const _CompactMetricCard({
    required this.width,
    required this.label,
    required this.value,
    required this.icon,
    required this.detail,
  });

  final double width;
  final String label;
  final String value;
  final IconData icon;
  final String detail;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: width,
      child: AppCard(
        padding: const EdgeInsets.all(AppSpacing.s3),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  width: 34,
                  height: 34,
                  decoration: BoxDecoration(
                    color: AppColors.primarySubtle,
                    borderRadius: BorderRadius.circular(AppRadius.md),
                  ),
                  child: Icon(icon, size: 19, color: AppColors.primary),
                ),
                const SizedBox(width: AppSpacing.s2),
                Expanded(
                  child: Text(
                    label,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: AppTypography.bodySmall.copyWith(
                      color: AppColors.textSecondary,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.s2),
            Text(value, style: AppTypography.h4),
            const SizedBox(height: AppSpacing.s1),
            Text(
              detail,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: AppTypography.caption.copyWith(
                color: AppColors.textSecondary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _AnalyticsHeader extends StatelessWidget {
  const _AnalyticsHeader({
    required this.tenantStatus,
    required this.institutionType,
  });

  final String tenantStatus;
  final String institutionType;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      padding: const EdgeInsets.all(AppSpacing.s4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 52,
            height: 52,
            decoration: BoxDecoration(
              color: AppColors.primarySubtle,
              borderRadius: BorderRadius.circular(AppRadius.lg),
            ),
            child: const Icon(
              Icons.insights_outlined,
              color: AppColors.primary,
            ),
          ),
          const SizedBox(width: AppSpacing.s3),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Institution statistics, track mix, staff totals, job posting statuses, and account snapshot.',
                  style: AppTypography.bodySmall.copyWith(
                    color: AppColors.textSecondary,
                  ),
                ),
                const SizedBox(height: AppSpacing.s3),
                Wrap(
                  spacing: AppSpacing.s2,
                  runSpacing: AppSpacing.s2,
                  children: [
                    AppStatusBadge(
                      label: tenantStatus,
                      type: _tenantBadge(tenantStatus),
                    ),
                    AppStatusBadge(
                      label: institutionType.replaceAll('_', ' '),
                      type: BadgeType.info,
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _TrackBreakdownCard extends StatelessWidget {
  const _TrackBreakdownCard({
    required this.isHybrid,
    required this.madrasaCount,
    required this.schoolCount,
    required this.madrasaShare,
    required this.schoolShare,
    required this.institutionType,
  });

  final bool isHybrid;
  final int madrasaCount;
  final int schoolCount;
  final double madrasaShare;
  final double schoolShare;
  final String institutionType;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      padding: const EdgeInsets.all(AppSpacing.s4),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Track Breakdown', style: AppTypography.h5),
          const SizedBox(height: AppSpacing.s4),
          _BreakdownBar(
            label: 'Madrasa Track',
            value: madrasaCount,
            percent: madrasaShare,
            color: AppColors.primary,
          ),
          if (isHybrid) ...[
            const SizedBox(height: AppSpacing.s3),
            _BreakdownBar(
              label: 'School Track',
              value: schoolCount,
              percent: schoolShare,
              color: AppColors.accent,
            ),
          ],
          const SizedBox(height: AppSpacing.s4),
          _MetricRow(
            label: 'Institution Type',
            value: institutionType.replaceAll('_', ' '),
          ),
        ],
      ),
    );
  }
}

class _JobStatusCard extends StatelessWidget {
  const _JobStatusCard({required this.statuses});

  final Map<String, int> statuses;

  @override
  Widget build(BuildContext context) {
    final total = statuses.values.fold<int>(0, (sum, value) => sum + value);
    return AppCard(
      padding: const EdgeInsets.all(AppSpacing.s4),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Job Posting Statuses', style: AppTypography.h5),
          const SizedBox(height: AppSpacing.s4),
          if (statuses.isEmpty)
            Text(
              'No postings yet.',
              style: AppTypography.bodySmall.copyWith(
                color: AppColors.textSecondary,
              ),
            )
          else
            ...statuses.entries.map(
              (entry) => Padding(
                padding: const EdgeInsets.only(bottom: AppSpacing.s3),
                child: _BreakdownBar(
                  label: entry.key.replaceAll('_', ' '),
                  value: entry.value,
                  percent: _share(entry.value, total),
                  color: _statusColor(entry.key),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _BreakdownBar extends StatelessWidget {
  const _BreakdownBar({
    required this.label,
    required this.value,
    required this.percent,
    required this.color,
  });

  final String label;
  final int value;
  final double percent;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(child: Text(label, style: AppTypography.body)),
            Text(
              '$value',
              style: AppTypography.body.copyWith(fontWeight: FontWeight.w600),
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.s2),
        ClipRRect(
          borderRadius: BorderRadius.circular(AppRadius.pill),
          child: LinearProgressIndicator(
            minHeight: 8,
            value: percent,
            backgroundColor: AppColors.surfaceSunken,
            valueColor: AlwaysStoppedAnimation<Color>(color),
          ),
        ),
      ],
    );
  }
}

class _MetricRow extends StatelessWidget {
  const _MetricRow({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.s2),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final stacked =
              constraints.maxWidth < 420 ||
              MediaQuery.textScalerOf(context).scale(14) > 21;
          final labelWidget = Text(
            label,
            style: AppTypography.body.copyWith(color: AppColors.textSecondary),
          );
          final valueWidget = Text(
            value,
            style: AppTypography.body.copyWith(fontWeight: FontWeight.w600),
          );
          if (stacked) {
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [labelWidget, valueWidget],
            );
          }
          return Row(
            children: [
              Expanded(child: labelWidget),
              const SizedBox(width: AppSpacing.s2),
              Flexible(child: valueWidget),
            ],
          );
        },
      ),
    );
  }
}

double _share(int value, int total) => total <= 0 ? 0 : value / total;

BadgeType _tenantBadge(String status) => switch (status) {
  'active' => BadgeType.success,
  'suspended' => BadgeType.error,
  'inactive' || 'closed' => BadgeType.inactive,
  _ => BadgeType.warning,
};

Color _statusColor(String status) => switch (status) {
  'active' || 'open' => AppColors.success,
  'draft' => AppColors.textSecondary,
  'closed' || 'expired' => AppColors.warning,
  _ => AppColors.info,
};
