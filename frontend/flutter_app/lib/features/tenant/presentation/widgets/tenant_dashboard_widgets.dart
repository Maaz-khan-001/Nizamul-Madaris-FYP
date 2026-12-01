import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/route_guards.dart';
import '../../../../core/enums/app_enums.dart';
import '../../../../core/utils/async_value_ui.dart';
import '../../../../core/utils/date_formatter.dart';
import '../../../../providers/platform_providers.dart';
import '../../../../services/rbac/rbac_helper.dart';
import '../../../../shared/widgets/ui/ui.dart';
import '../../../../theme/app_theme_tokens.dart';
import '../../data/models/madrasa_profile_dto.dart';
import '../../data/models/module2_dto.dart';
import '../../../attendance/presentation/providers/attendance_providers.dart';
import '../../../subscriptions/presentation/providers/subscription_providers.dart';
import '../module2_feedback.dart';
import '../providers/module2_notifier.dart';
import 'tenant_layout.dart';

class TenantInstitutionTitle extends StatelessWidget {
  const TenantInstitutionTitle({super.key, required this.profile});

  final MadrasaProfileDto profile;

  @override
  Widget build(BuildContext context) {
    final name = profile.publicName;
    final urduName = _resolveUrduInstitutionName(profile);
    final englishStyle = AppTypography.h1.copyWith(fontSize: 28);
    final urduStyle = AppTypography.urduHeading.copyWith(
      color: AppColors.primary,
      fontSize: 24,
      height: 36 / 24,
    );

    return BilingualLabel(
      english: name,
      urdu: urduName,
      englishStyle: englishStyle,
      urduStyle: urduStyle,
      maxEnglishLines: 2,
      maxUrduLines: 2,
      gap: AppSpacing.s3,
    );
  }

  static String? resolveUrduInstitutionName(MadrasaProfileDto profile) {
    return _resolveUrduInstitutionName(profile);
  }

  static String? _resolveUrduInstitutionName(MadrasaProfileDto profile) {
    return null;
  }
}

class TenantSubscriptionBanner extends StatelessWidget {
  const TenantSubscriptionBanner({
    super.key,
    required this.profile,
    required this.analytics,
    required this.subscriptionStatus,
  });

  final MadrasaProfileDto profile;
  final TenantAnalyticsDto? analytics;
  final String? subscriptionStatus;

  @override
  Widget build(BuildContext context) {
    final status = (subscriptionStatus ?? profile.tenantStatus.name)
        .toLowerCase();
    if (status == 'cancelled') return const SizedBox.shrink();

    final trialEndsAt = analytics?.trialEndsAt;
    final trialDays = _trialDaysRemaining(trialEndsAt);
    final studentCount = analytics?.activeStudentsTotal ?? 0;

    final (
      IconData icon,
      String title,
      String body,
      Color fg,
      Color bg,
      String? linkLabel,
      bool primaryCta,
    )
    config = switch (status) {
      'trial' || 'trialing' => (
        Icons.hourglass_top_rounded,
        trialDays != null
            ? 'Free trial active — $trialDays days remaining'
            : 'Free trial active',
        trialEndsAt != null
            ? 'Trial ends ${AppDateFormatter.formatDate(trialEndsAt)}. After trial, your per-student monthly subscription begins.'
            : 'After trial, your per-student monthly subscription begins.',
        AppColors.info,
        AppColors.infoSubtle,
        'View subscription →',
        false,
      ),
      'grace_period' || 'past_due' => (
        Icons.warning_amber_rounded,
        'Payment overdue',
        'Pay now to restore active status and avoid suspension.',
        AppColors.warning,
        AppColors.warningSubtle,
        null,
        true,
      ),
      'suspended' => (
        Icons.lock_outline_rounded,
        'Write access suspended',
        'Read access retained. Pay to restore all features.',
        AppColors.error,
        AppColors.errorSubtle,
        null,
        true,
      ),
      'inactive' => (
        Icons.visibility_off_outlined,
        'Profile inactive (30+ days overdue)',
        'Public profile removed from listings. Login and read access retained.',
        AppColors.textSecondary,
        AppColors.disabledBg,
        null,
        true,
      ),
      _ => (
        Icons.check_circle_outline_rounded,
        'Subscription active',
        'Read and write access is available. Upcoming fee is PKR 1 per day for each of the $studentCount active students.',
        AppColors.success,
        AppColors.successSubtle,
        'View details →',
        false,
      ),
    };

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(AppSpacing.s4),
      decoration: BoxDecoration(
        color: config.$5,
        borderRadius: BorderRadius.circular(AppRadius.lg),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(config.$1, color: config.$4, size: 22),
          const SizedBox(width: AppSpacing.s3),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  config.$2,
                  style: AppTypography.h6.copyWith(color: config.$4),
                ),
                const SizedBox(height: AppSpacing.s1),
                Text(
                  config.$3,
                  style: AppTypography.bodySmall.copyWith(color: config.$4),
                ),
                const SizedBox(height: AppSpacing.s2),
                if (config.$7)
                  AppPrimaryButton(
                    label: 'Pay Now',
                    urduLabel: 'ابھی ادا کریں',
                    isSmall: true,
                    onPressed: () => context.go(Routes.tenantSubscription),
                  )
                else if (config.$6 != null)
                  Align(
                    alignment: Alignment.centerLeft,
                    child: AppTextButton(
                      label: config.$6!,
                      urduLabel: 'سبسکرپشن دیکھیں',
                      onPressed: () => context.go(Routes.tenantSubscription),
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  int? _trialDaysRemaining(DateTime? trialEndsAt) {
    if (trialEndsAt == null) return null;
    final days = trialEndsAt.difference(DateTime.now()).inDays;
    return days < 0 ? 0 : days;
  }
}

class TenantProfileSummaryCard extends StatelessWidget {
  const TenantProfileSummaryCard({super.key, required this.profile});

  final MadrasaProfileDto profile;

  @override
  Widget build(BuildContext context) {
    final location = profile.location;
    final locationText = location == null
        ? 'Location not set'
        : [
            location.city,
            location.district,
            location.province,
          ].where((part) => part.isNotEmpty).join(', ');

    final statusLabel = switch (profile.visibilityStatus) {
      ProfileVisibility.listed => 'Live in search',
      ProfileVisibility.underReview => 'Pending listing approval',
      ProfileVisibility.suspended => 'Suspended',
      _ => 'Not public',
    };

    final statusColor = switch (profile.visibilityStatus) {
      ProfileVisibility.listed => AppColors.success,
      ProfileVisibility.underReview => AppColors.warning,
      ProfileVisibility.suspended => AppColors.error,
      _ => AppColors.textSecondary,
    };

    return AppCard(
      floating: true,
      padding: const EdgeInsets.all(AppSpacing.s4),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Icon(
                Icons.location_on_outlined,
                size: 18,
                color: AppColors.primary,
              ),
              const SizedBox(width: AppSpacing.s2),
              Expanded(
                child: Text(
                  locationText,
                  style: AppTypography.bodySmall.copyWith(
                    color: AppColors.textSecondary,
                  ),
                ),
              ),
              if (profile.identityVerified) _VerifiedPill(),
            ],
          ),
          const SizedBox(height: AppSpacing.s4),
          Wrap(
            spacing: AppSpacing.s2,
            runSpacing: AppSpacing.s2,
            children: [
              if (profile.maslakName != null)
                _ClassificationChip(label: profile.maslakName!),
              if (profile.boardAffiliation.isNotEmpty)
                _ClassificationChip(label: profile.boardAffiliation),
              ...profile.categories.map(
                (c) => _ClassificationChip(label: c.name),
              ),
            ],
          ),
          if (profile.contactPhone.isNotEmpty ||
              profile.contactWhatsapp.isNotEmpty) ...[
            const SizedBox(height: AppSpacing.s4),
            const Divider(height: 1, color: AppColors.borderDefault),
            const SizedBox(height: AppSpacing.s3),
            if (profile.contactPhone.isNotEmpty)
              _ContactRow(
                icon: Icons.phone_outlined,
                iconColor: AppColors.textSecondary,
                value: profile.contactPhone,
              ),
            if (profile.contactWhatsapp.isNotEmpty)
              _ContactRow(
                icon: Icons.chat_outlined,
                iconColor: AppColors.success,
                value: profile.contactWhatsapp,
              ),
          ],
          const SizedBox(height: AppSpacing.s4),
          const Divider(height: 1, color: AppColors.borderDefault),
          const SizedBox(height: AppSpacing.s3),
          Row(
            children: [
              Container(
                width: 8,
                height: 8,
                decoration: BoxDecoration(
                  color: statusColor,
                  shape: BoxShape.circle,
                ),
              ),
              const SizedBox(width: AppSpacing.s2),
              Text(
                'PUBLIC LISTING',
                style: AppTypography.caption.copyWith(
                  color: AppColors.textSecondary,
                  fontWeight: FontWeight.w600,
                  letterSpacing: 0.4,
                ),
              ),
              Flexible(
                child: Text(
                  statusLabel,
                  style: AppTypography.caption.copyWith(
                    color: statusColor,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 0.4,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _VerifiedPill extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.s2,
        vertical: AppSpacing.s1,
      ),
      decoration: BoxDecoration(
        color: AppColors.successSubtle,
        borderRadius: BorderRadius.circular(AppRadius.pill),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.check_circle, size: 14, color: AppColors.success),
          const SizedBox(width: 4),
          Text(
            'Verified',
            style: AppTypography.caption.copyWith(
              color: AppColors.success,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}

class _ContactRow extends StatelessWidget {
  const _ContactRow({
    required this.icon,
    required this.iconColor,
    required this.value,
  });

  final IconData icon;
  final Color iconColor;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.s2),
      child: Row(
        children: [
          Icon(icon, size: 18, color: iconColor),
          const SizedBox(width: AppSpacing.s2),
          Expanded(child: Text(value, style: AppTypography.body)),
        ],
      ),
    );
  }
}

class TenantStatsSection extends StatelessWidget {
  const TenantStatsSection({
    super.key,
    required this.state,
    required this.profile,
    this.pendingApplications,
    required this.onRetry,
  });

  final AsyncValue<TenantAnalyticsDto> state;
  final MadrasaProfileDto profile;
  final int? pendingApplications;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return state.when3(
      loading: const _StatsSkeleton(),
      error: (error, _) => AppCard(
        padding: const EdgeInsets.all(AppSpacing.s4),
        child: AppErrorState(
          title: 'Could not load statistics',
          subtitle: Module2Feedback.load(error, record: 'statistics'),
          onRetry: onRetry,
        ),
      ),
      data: (analytics) => _StatsGrid(
        profile: profile,
        analytics: analytics,
        pendingApplications: pendingApplications,
      ),
    );
  }
}

class _StatsGrid extends StatelessWidget {
  const _StatsGrid({
    required this.profile,
    required this.analytics,
    this.pendingApplications,
  });

  final MadrasaProfileDto profile;
  final TenantAnalyticsDto analytics;
  final int? pendingApplications;

  @override
  Widget build(BuildContext context) {
    final activeJobs = analytics.jobPostings['open'] ?? 0;
    final pendingCaption =
        pendingApplications != null && pendingApplications! > 0
        ? '$pendingApplications applications pending review'
        : null;

    final cards = [
      _StatTile(
        label: 'Active Students',
        value: '${analytics.activeStudentsTotal}',
        icon: Icons.groups_rounded,
        caption: profile.isHybrid
            ? '${analytics.activeStudentsMadrasa} Madrasa track · ${analytics.activeStudentsSchool} School track'
            : null,
        onTap: () => context.go(Routes.tenantStudents),
        color: AppColors.info,
        bgColor: AppColors.infoSubtle,
      ),
      _StatTile(
        label: 'Active Staff',
        value: '${analytics.activeStaffCount}',
        icon: Icons.person_outline_rounded,
        onTap: () => context.go(Routes.tenantStaff),
        color: AppColors.success,
        bgColor: AppColors.successSubtle,
      ),
      _StatTile(
        label: 'Active Job Postings',
        value: '$activeJobs',
        icon: Icons.work_outline_rounded,
        caption: pendingCaption,
        onTap: () => context.go(Routes.tenantJobs),
        color: AppColors.warning,
        bgColor: AppColors.warningSubtle,
      ),
      _StatTile(
        label: 'Profile Views (This Month)',
        value: '${analytics.profileViews}',
        icon: Icons.visibility_outlined,
        onTap: () {},
        color: AppColors.primary,
        bgColor: AppColors.primarySubtle,
      ),
    ];

    return LayoutBuilder(
      builder: (context, constraints) {
        final columns = constraints.maxWidth >= 900 ? 4 : 2;
        final gap = constraints.maxWidth >= 900 ? AppSpacing.s4 : AppSpacing.s3;
        final width = (constraints.maxWidth - (columns - 1) * gap) / columns;
        return Wrap(
          spacing: gap,
          runSpacing: gap,
          children: cards.map((c) => SizedBox(width: width, child: c)).toList(),
        );
      },
    );
  }
}

class _StatTile extends StatelessWidget {
  const _StatTile({
    required this.label,
    required this.value,
    required this.icon,
    required this.onTap,
    this.caption,
    required this.color,
    required this.bgColor,
  });

  final String label;
  final String value;
  final IconData icon;
  final VoidCallback onTap;
  final String? caption;
  final Color color;
  final Color bgColor;

  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    label: '$label: $value',
    child: InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(AppRadius.xl),
      child: Container(
        padding: const EdgeInsets.all(AppSpacing.s4),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(AppRadius.xl),
          color: bgColor,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(AppRadius.md),
              ),
              child: Icon(icon, size: 24, color: color),
            ),
            const SizedBox(height: AppSpacing.s3),
            Text(
              label,
              style: AppTypography.bodySmall.copyWith(
                color: AppColors.textSecondary,
                fontWeight: FontWeight.w600,
              ),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
            const SizedBox(height: 2),
            Text(
              value,
              style: AppTypography.h2.copyWith(color: AppColors.textPrimary),
            ),
            if (caption != null) ...[
              const SizedBox(height: AppSpacing.s2),
              Text(
                caption!,
                style: AppTypography.caption.copyWith(
                  color: AppColors.textTertiary,
                ),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ],
        ),
      ),
    ),
  );
}

class TenantPendingActionsSection extends ConsumerWidget {
  const TenantPendingActionsSection({
    super.key,
    required this.profile,
    required this.analytics,
    required this.pending,
  });

  final MadrasaProfileDto profile;
  final TenantAnalyticsDto? analytics;
  final TenantDashboardPendingSummary? pending;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final rbac = ref.watch(rbacProvider);
    final subscriptionAsync = ref.watch(tenantSubscriptionProvider);
    final subData = subscriptionAsync.asData?.value;
    final actions = <Widget>[];

    if (rbac.canReviewApplications &&
        (pending?.pendingApplications ?? 0) > 0 &&
        pending?.firstPostingId != null) {
      final summary = pending!;
      actions.add(
        _PendingActionRow(
          icon: Icons.person_search_outlined,
          title:
              '${summary.pendingApplications} teacher application${summary.pendingApplications == 1 ? '' : 's'} awaiting review',
          caption: 'Posted: ${summary.firstPostingTitle ?? 'Active posting'}',
          linkLabel: 'Review',
          urduLinkLabel: 'جائزہ لیں',
          onTap: () =>
              context.go(Routes.tenantJobApplications(summary.firstPostingId!)),
        ),
      );
    }

    if (rbac.isOwnerAdmin) {
      final effectiveStatus =
          (subData?.status ??
                  analytics?.tenantStatus ??
                  profile.tenantStatus.name)
              .toLowerCase();
      final trialEndsAt = subData?.trialEndsAt ?? analytics?.trialEndsAt;
      final trialDays = _trialDaysRemaining(trialEndsAt);

      if ((effectiveStatus == 'trial' || effectiveStatus == 'trialing') &&
          trialDays != null &&
          trialDays <= 14 &&
          trialDays >= 0) {
        actions.add(
          _PendingActionRow(
            icon: Icons.hourglass_bottom_outlined,
            title: trialDays == 0
                ? 'Free trial ends today'
                : 'Free trial ends in $trialDays day${trialDays == 1 ? '' : 's'}',
            caption: trialEndsAt != null
                ? 'Subscribe before ${AppDateFormatter.formatDate(trialEndsAt)} to avoid write access suspension'
                : 'Subscribe before trial ends to avoid write access suspension',
            linkLabel: 'View Subscription',
            urduLinkLabel: 'سبسکرپشن دیکھیں',
            onTap: () => context.go(Routes.tenantSubscription),
          ),
        );
      } else if (effectiveStatus == 'grace_period' ||
          effectiveStatus == 'past_due') {
        actions.add(
          _PendingActionRow(
            icon: Icons.warning_amber_rounded,
            title: 'Subscription payment overdue',
            caption:
                'Complete your billing payment to restore active status and avoid write lock.',
            linkLabel: 'View Subscription',
            urduLinkLabel: 'سبسکرپشن دیکھیں',
            onTap: () => context.go(Routes.tenantSubscription),
          ),
        );
      } else if (effectiveStatus == 'suspended' ||
          profile.isTenantWriteLocked) {
        actions.add(
          _PendingActionRow(
            icon: Icons.lock_outline_rounded,
            title: 'Write actions suspended',
            caption:
                'Your institution write actions are locked due to subscription status. Pay to restore access.',
            linkLabel: 'View Subscription',
            urduLinkLabel: 'سبسکرپشن دیکھیں',
            onTap: () => context.go(Routes.tenantSubscription),
          ),
        );
      } else if (effectiveStatus == 'inactive') {
        actions.add(
          _PendingActionRow(
            icon: Icons.visibility_off_outlined,
            title: 'Institution listing hidden',
            caption:
                'Your public profile is hidden from search listings. Renew subscription to re-publish.',
            linkLabel: 'View Subscription',
            urduLinkLabel: 'سبسکرپشن دیکھیں',
            onTap: () => context.go(Routes.tenantSubscription),
          ),
        );
      }
    }

    final attendanceSummary = analytics?.attendanceSummary;
    if (attendanceSummary != null &&
        attendanceSummary.overallRate < 60.0 &&
        (attendanceSummary.totalSessions ?? 1) > 0) {
      actions.add(
        _PendingActionRow(
          icon: Icons.notification_important_outlined,
          title:
              'Low monthly attendance rate (${attendanceSummary.overallRate.toStringAsFixed(1)}%)',
          caption:
              'Overall student attendance is below the 60% threshold for this month.',
          linkLabel: 'View Analytics',
          urduLinkLabel: 'تجزیہ دیکھیں',
          onTap: () => context.go(Routes.tenantAttendanceAnalytics),
        ),
      );
    }

    if (actions.isEmpty) return const SizedBox.shrink();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const TenantSectionHeader(
          english: 'PENDING ACTIONS',
          urdu: 'زیرِ عمل اشیاء',
        ),
        const SizedBox(height: AppSpacing.s3),
        ...actions.map(
          (a) => Padding(
            padding: const EdgeInsets.only(bottom: AppSpacing.s3),
            child: a,
          ),
        ),
      ],
    );
  }

  int? _trialDaysRemaining(DateTime? trialEndsAt) {
    if (trialEndsAt == null) return null;
    final days = trialEndsAt.difference(DateTime.now()).inDays;
    return days < 0 ? 0 : days;
  }
}

class _PendingActionRow extends StatelessWidget {
  const _PendingActionRow({
    required this.icon,
    required this.title,
    required this.caption,
    required this.linkLabel,
    this.urduLinkLabel,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String caption;
  final String linkLabel;
  final String? urduLinkLabel;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      padding: const EdgeInsets.all(AppSpacing.s4),
      child: DecoratedBox(
        decoration: const BoxDecoration(
          border: Border(left: BorderSide(color: AppColors.warning, width: 4)),
        ),
        child: Padding(
          padding: const EdgeInsets.only(left: AppSpacing.s3),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              LayoutBuilder(
                builder: (context, constraints) {
                  final copy = Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Icon(icon, color: AppColors.warning, size: 20),
                      const SizedBox(width: AppSpacing.s2),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(title, style: AppTypography.body),
                            Text(
                              caption,
                              style: AppTypography.bodySmall.copyWith(
                                color: AppColors.textSecondary,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  );
                  final action = AppTextButton(
                    label: linkLabel,
                    urduLabel: urduLinkLabel,
                    onPressed: onTap,
                  );
                  if (constraints.maxWidth < 420) {
                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        copy,
                        const SizedBox(height: AppSpacing.s2),
                        Align(alignment: Alignment.centerRight, child: action),
                      ],
                    );
                  }
                  return Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(child: copy),
                      action,
                    ],
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class TenantQuickActionsSection extends ConsumerWidget {
  const TenantQuickActionsSection({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final rbac = ref.watch(rbacProvider);
    final writeLocked = rbac.isTenantWriteLocked;
    final actions = <_QuickActionSpec>[
      _QuickActionSpec(
        label: 'Mark Attendance',
        urduLabel: 'حاضری درج کریں',
        icon: Icons.how_to_reg_outlined,
        route: Routes.tenantAttendanceMarking,
        permitted: rbac.canMarkAttendance,
      ),
      _QuickActionSpec(
        label: 'Fee Collection',
        urduLabel: 'فیس وصولی',
        icon: Icons.payments_outlined,
        route: Routes.tenantFeeCollection,
        permitted: rbac.canAccessFinance,
      ),
      _QuickActionSpec(
        label: 'Enter Results',
        urduLabel: 'نتائج درج کریں',
        icon: Icons.fact_check_outlined,
        route: Routes.tenantAcademicsResultEntry,
        permitted: rbac.canEnterResults,
      ),
      _QuickActionSpec(
        label: 'Record Income',
        urduLabel: 'آمدن درج کریں',
        icon: Icons.add_card_outlined,
        route: Routes.tenantFinanceIncome,
        permitted: rbac.canAccessFinance,
      ),
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const TenantSectionHeader(
          english: 'QUICK ACTIONS',
          urdu: 'فوری اقدامات',
        ),
        const SizedBox(height: AppSpacing.s3),
        LayoutBuilder(
          builder: (context, constraints) {
            final columns = constraints.maxWidth >= 720 ? 4 : 2;
            final gap = AppSpacing.s3;
            final width =
                (constraints.maxWidth - (columns - 1) * gap) / columns;
            return Wrap(
              spacing: gap,
              runSpacing: gap,
              children: actions
                  .map(
                    (a) => SizedBox(
                      width: width,
                      child: _QuickActionButton(
                        spec: a,
                        writeLocked: writeLocked,
                      ),
                    ),
                  )
                  .toList(),
            );
          },
        ),
      ],
    );
  }
}

class _QuickActionSpec {
  const _QuickActionSpec({
    required this.label,
    required this.urduLabel,
    required this.icon,
    required this.route,
    required this.permitted,
  });

  final String label;
  final String urduLabel;
  final IconData icon;
  final String route;
  final bool permitted;
}

class _QuickActionButton extends StatelessWidget {
  const _QuickActionButton({required this.spec, required this.writeLocked});

  final _QuickActionSpec spec;
  final bool writeLocked;

  @override
  Widget build(BuildContext context) {
    final locked = writeLocked || !spec.permitted;
    final tooltip = writeLocked
        ? 'Write actions are locked due to subscription status. Subscribe to restore access.'
        : !spec.permitted
        ? 'Your role does not have permission to use this action.'
        : null;

    final button = Semantics(
      button: true,
      label: '${spec.label} — ${spec.urduLabel}',
      child: Material(
        color: locked ? AppColors.disabledBg : AppColors.primarySubtle,
        borderRadius: BorderRadius.circular(AppRadius.lg),
        child: InkWell(
          borderRadius: BorderRadius.circular(AppRadius.lg),
          onTap: locked ? null : () => context.go(spec.route),
          child: Container(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.s2,
              vertical: AppSpacing.s3,
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(
                  padding: const EdgeInsets.all(AppSpacing.s2),
                  decoration: BoxDecoration(
                    color: locked
                        ? AppColors.borderDefault
                        : AppColors.surfaceDefault,
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    spec.icon,
                    size: 28,
                    color: locked ? AppColors.textSecondary : AppColors.primary,
                  ),
                ),
                const SizedBox(height: AppSpacing.s3),
                Text(
                  spec.label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  textAlign: TextAlign.center,
                  style: AppTypography.body.copyWith(
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                    color: locked ? AppColors.textSecondary : AppColors.primary,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  spec.urduLabel,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  textAlign: TextAlign.center,
                  textDirection: TextDirection.rtl,
                  style: AppTypography.urduBody.copyWith(
                    color: locked ? AppColors.textSecondary : AppColors.primary,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );

    if (tooltip == null) return button;
    return Tooltip(message: tooltip, child: button);
  }
}

class TenantAttendanceSummarySection extends ConsumerWidget {
  const TenantAttendanceSummarySection({
    super.key,
    required this.profile,
    required this.state,
  });

  final MadrasaProfileDto profile;
  final AsyncValue<TenantAnalyticsDto> state;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final rbac = ref.watch(rbacProvider);
    if (rbac.isFinanceManager || rbac.isStaffManager) {
      return const SizedBox.shrink();
    }

    final attendanceDirectAsync = ref.watch(attendanceAnalyticsProvider(null));

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const TenantSectionHeader(
          english: 'ATTENDANCE THIS MONTH',
          urdu: 'اس ماہ کی حاضری',
        ),
        const SizedBox(height: AppSpacing.s3),
        state.when3(
          loading: const AppSkeleton(width: double.infinity, height: 176),
          error: (error, _) => AppErrorState(
            title: 'Could not load attendance summary',
            subtitle: Module2Feedback.load(error, record: 'attendance summary'),
            onRetry: () {
              ref.invalidate(tenantAnalyticsProvider);
              ref.invalidate(attendanceAnalyticsProvider(null));
            },
          ),
          data: (analytics) {
            final summary = analytics.attendanceSummary;
            final directSummary = attendanceDirectAsync.asData?.value.summary;

            final hasSummary = summary != null || directSummary != null;
            final overallRate =
                summary?.overallRate ??
                directSummary?.overallAttendancePct ??
                0.0;
            final totalSessions =
                summary?.totalSessions ?? directSummary?.totalSessions ?? 0;
            final presentCount =
                summary?.presentCount ?? directSummary?.presentCount ?? 0;
            final absentCount =
                summary?.absentCount ?? directSummary?.absentCount ?? 0;
            final leaveCount =
                summary?.leaveCount ?? directSummary?.leaveCount ?? 0;
            final madrasaRate = summary?.madrasaRate;
            final schoolRate = summary?.schoolRate;

            if (!hasSummary || (totalSessions == 0 && overallRate == 0.0)) {
              return AppCard(
                padding: const EdgeInsets.all(AppSpacing.s6),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          width: 40,
                          height: 40,
                          decoration: BoxDecoration(
                            color: AppColors.primarySubtle,
                            borderRadius: BorderRadius.circular(AppRadius.md),
                          ),
                          child: const Icon(
                            Icons.how_to_reg_outlined,
                            color: AppColors.primary,
                            size: 22,
                          ),
                        ),
                        const SizedBox(width: AppSpacing.s3),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'No attendance recorded this month',
                                style: AppTypography.body.copyWith(
                                  fontWeight: FontWeight.w600,
                                  color: AppColors.textPrimary,
                                ),
                              ),
                              Text(
                                'Mark attendance to track daily student presence and analytics.',
                                style: AppTypography.bodySmall.copyWith(
                                  color: AppColors.textSecondary,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    if (rbac.canMarkAttendance &&
                        !profile.isTenantWriteLocked) ...[
                      const SizedBox(height: AppSpacing.s4),
                      AppPrimaryButton(
                        label: 'Mark Attendance Now',
                        urduLabel: 'ابھی حاضری درج کریں',
                        isSmall: true,
                        onPressed: () =>
                            context.go(Routes.tenantAttendanceMarking),
                      ),
                    ],
                  ],
                ),
              );
            }

            final rateColor = overallRate >= 85
                ? AppColors.success
                : overallRate >= 70
                ? AppColors.warning
                : AppColors.error;

            final rateBg = overallRate >= 85
                ? AppColors.successSubtle
                : overallRate >= 70
                ? AppColors.warningSubtle
                : AppColors.errorSubtle;

            return AppCard(
              padding: const EdgeInsets.all(AppSpacing.s5),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Wrap(
                    crossAxisAlignment: WrapCrossAlignment.center,
                    spacing: AppSpacing.s3,
                    runSpacing: AppSpacing.s2,
                    children: [
                      Text(
                        '${overallRate.toStringAsFixed(1)}%',
                        style: AppTypography.h1.copyWith(
                          color: rateColor,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: AppSpacing.s3,
                          vertical: AppSpacing.s1,
                        ),
                        decoration: BoxDecoration(
                          color: rateBg,
                          borderRadius: BorderRadius.circular(AppRadius.pill),
                        ),
                        child: Text(
                          overallRate >= 85
                              ? 'Good Standing'
                              : overallRate >= 70
                              ? 'Needs Attention'
                              : 'Low Attendance',
                          style: AppTypography.caption.copyWith(
                            color: rateColor,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                      if (totalSessions > 0)
                        Text(
                          '$totalSessions session${totalSessions == 1 ? '' : 's'}',
                          style: AppTypography.caption.copyWith(
                            color: AppColors.textSecondary,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.s2),
                  Text(
                    'Overall monthly student attendance rate',
                    style: AppTypography.bodySmall.copyWith(
                      color: AppColors.textSecondary,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.s3),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(AppRadius.pill),
                    child: LinearProgressIndicator(
                      value: (overallRate / 100.0).clamp(0.0, 1.0),
                      minHeight: 8,
                      backgroundColor: AppColors.borderDefault,
                      valueColor: AlwaysStoppedAnimation<Color>(rateColor),
                    ),
                  ),
                  if (presentCount > 0 ||
                      absentCount > 0 ||
                      leaveCount > 0) ...[
                    const SizedBox(height: AppSpacing.s4),
                    Wrap(
                      spacing: AppSpacing.s3,
                      runSpacing: AppSpacing.s2,
                      children: [
                        _AttendancePill(
                          label: 'Present',
                          urduLabel: 'حاضر',
                          count: presentCount,
                          color: AppColors.success,
                          bgColor: AppColors.successSubtle,
                        ),
                        if (absentCount > 0)
                          _AttendancePill(
                            label: 'Absent',
                            urduLabel: 'غیر حاضر',
                            count: absentCount,
                            color: AppColors.error,
                            bgColor: AppColors.errorSubtle,
                          ),
                        if (leaveCount > 0)
                          _AttendancePill(
                            label: 'Leave',
                            urduLabel: 'رخصت',
                            count: leaveCount,
                            color: AppColors.warning,
                            bgColor: AppColors.warningSubtle,
                          ),
                      ],
                    ),
                  ],
                  if (profile.isHybrid &&
                      (madrasaRate != null || schoolRate != null)) ...[
                    const SizedBox(height: AppSpacing.s4),
                    const Divider(height: 1, color: AppColors.borderDefault),
                    const SizedBox(height: AppSpacing.s3),
                    Wrap(
                      spacing: AppSpacing.s4,
                      runSpacing: AppSpacing.s2,
                      children: [
                        if (madrasaRate != null)
                          Text.rich(
                            TextSpan(
                              text: 'Madrasa Track: ',
                              style: AppTypography.bodySmall.copyWith(
                                color: AppColors.textSecondary,
                              ),
                              children: [
                                TextSpan(
                                  text: '${madrasaRate.toStringAsFixed(1)}%',
                                  style: AppTypography.bodySmall.copyWith(
                                    fontWeight: FontWeight.w700,
                                    color: AppColors.textPrimary,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        if (schoolRate != null)
                          Text.rich(
                            TextSpan(
                              text: 'School Track: ',
                              style: AppTypography.bodySmall.copyWith(
                                color: AppColors.textSecondary,
                              ),
                              children: [
                                TextSpan(
                                  text: '${schoolRate.toStringAsFixed(1)}%',
                                  style: AppTypography.bodySmall.copyWith(
                                    fontWeight: FontWeight.w700,
                                    color: AppColors.textPrimary,
                                  ),
                                ),
                              ],
                            ),
                          ),
                      ],
                    ),
                  ],
                  const SizedBox(height: AppSpacing.s4),
                  Wrap(
                    spacing: AppSpacing.s3,
                    runSpacing: AppSpacing.s2,
                    alignment: WrapAlignment.spaceBetween,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      AppTextButton(
                        label: 'View Full Analytics',
                        urduLabel: 'مکمل تجزیہ دیکھیں',
                        onPressed: () =>
                            context.go(Routes.tenantAttendanceAnalytics),
                      ),
                      if (rbac.canMarkAttendance &&
                          !profile.isTenantWriteLocked)
                        AppOutlineButton(
                          label: 'Mark Attendance',
                          urduLabel: 'حاضری درج کریں',
                          isSmall: true,
                          onPressed: () =>
                              context.go(Routes.tenantAttendanceMarking),
                        ),
                    ],
                  ),
                ],
              ),
            );
          },
        ),
      ],
    );
  }
}

class _AttendancePill extends StatelessWidget {
  const _AttendancePill({
    required this.label,
    required this.urduLabel,
    required this.count,
    required this.color,
    required this.bgColor,
  });

  final String label;
  final String urduLabel;
  final int count;
  final Color color;
  final Color bgColor;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.s3,
        vertical: AppSpacing.s2,
      ),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(AppRadius.md),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 8,
            height: 8,
            decoration: BoxDecoration(color: color, shape: BoxShape.circle),
          ),
          const SizedBox(width: AppSpacing.s2),
          Text(
            '$count $label',
            style: AppTypography.bodySmall.copyWith(
              color: color,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(width: 4),
          Text(
            '($urduLabel)',
            style: AppTypography.caption.copyWith(
              color: color.withValues(alpha: 0.8),
            ),
          ),
        ],
      ),
    );
  }
}

class TenantRecentActivitySection extends StatelessWidget {
  const TenantRecentActivitySection({
    super.key,
    required this.rbac,
    required this.state,
  });

  final RbacHelper rbac;
  final AsyncValue<TenantAnalyticsDto> state;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const TenantSectionHeader(
          english: 'RECENT ACTIVITY',
          urdu: 'حالیہ سرگرمی',
        ),
        const SizedBox(height: AppSpacing.s3),
        state.when3(
          loading: const AppSkeleton(width: double.infinity, height: 168),
          error: (error, _) => AppErrorState(
            title: 'Could not load activity',
            subtitle: Module2Feedback.load(error, record: 'activity'),
          ),
          data: (analytics) {
            final activity = analytics.recentActivity;
            if (activity.isEmpty) {
              return AppCard(
                padding: const EdgeInsets.all(AppSpacing.s6),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'No activity yet. Add your first student or post your first job to get started.',
                      style: AppTypography.body.copyWith(
                        color: AppColors.textSecondary,
                      ),
                    ),
                    if (rbac.canManageStudents &&
                        !rbac.isTenantWriteLocked) ...[
                      const SizedBox(height: AppSpacing.s3),
                      AppPrimaryButton(
                        label: 'Add Student',
                        urduLabel: 'طالب علم شامل کریں',
                        isSmall: true,
                        onPressed: () => context.go(Routes.tenantStudentCreate),
                      ),
                    ],
                  ],
                ),
              );
            }

            return AppCard(
              padding: EdgeInsets.zero,
              child: Column(
                children: [
                  for (var index = 0; index < activity.length; index++) ...[
                    _ActivityRow(
                      icon: _activityIcon(activity[index].eventType),
                      color: _activityColor(activity[index].eventType),
                      text: _activityLabel(activity[index].eventType),
                      time: _relativeTime(activity[index].createdAt),
                    ),
                    if (index < activity.length - 1)
                      const Divider(height: 1, color: AppColors.borderDefault),
                  ],
                ],
              ),
            );
          },
        ),
        const SizedBox(height: AppSpacing.s2),
      ],
    );
  }

  static String _activityLabel(String eventType) {
    return '';
  }

  static IconData _activityIcon(String eventType) {
    if (eventType.startsWith('student.')) {
      return Icons.person_add_alt_1_outlined;
    }
    if (eventType.startsWith('staff.')) return Icons.badge_outlined;
    if (eventType.startsWith('job.')) return Icons.work_outline_rounded;
    if (eventType.startsWith('profile.')) {
      return Icons.account_balance_outlined;
    }
    return Icons.history_rounded;
  }

  static Color _activityColor(String eventType) {
    if (eventType.endsWith('accepted')) return AppColors.success;
    if (eventType.endsWith('closed')) return AppColors.warning;
    return AppColors.primary;
  }

  static String _relativeTime(DateTime? value) {
    return '';
  }
}

class _ActivityRow extends StatelessWidget {
  const _ActivityRow({
    required this.icon,
    required this.color,
    required this.text,
    required this.time,
  });

  final IconData icon;
  final Color color;
  final String text;
  final String time;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 56,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.s4),
        child: Row(
          children: [
            Icon(icon, size: 20, color: color),
            const SizedBox(width: AppSpacing.s3),
            Expanded(
              child: Text(
                text,
                style: AppTypography.body,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
            ),
            const SizedBox(width: AppSpacing.s2),
            Text(
              time,
              style: AppTypography.caption.copyWith(
                color: AppColors.textTertiary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ClassificationChip extends StatelessWidget {
  const _ClassificationChip({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(
      horizontal: AppSpacing.s3,
      vertical: AppSpacing.s1,
    ),
    decoration: BoxDecoration(
      color: AppColors.surfaceSunken,
      borderRadius: BorderRadius.circular(AppRadius.pill),
      border: Border.all(color: AppColors.borderDefault),
    ),
    child: Text(
      label,
      style: AppTypography.caption.copyWith(color: AppColors.textSecondary),
    ),
  );
}

class _StatsSkeleton extends StatelessWidget {
  const _StatsSkeleton();

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      final width = (constraints.maxWidth - AppSpacing.s3) / 2;
      return Wrap(
        spacing: AppSpacing.s3,
        runSpacing: AppSpacing.s3,
        children: List.generate(
          4,
          (_) => SizedBox(
            width: width,
            child: const AppSkeleton(width: double.infinity, height: 132),
          ),
        ),
      );
    },
  );
}

class TenantDashboardSkeleton extends StatelessWidget {
  const TenantDashboardSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    return TenantScrollBody(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: const [
          AppSkeleton(width: double.infinity, height: 120),
          SizedBox(height: AppSpacing.s4),
          AppSkeleton(width: double.infinity, height: 88),
          SizedBox(height: AppSpacing.s4),
          AppSkeleton(width: double.infinity, height: 220),
          SizedBox(height: AppSpacing.s6),
          _StatsSkeleton(),
        ],
      ),
    );
  }
}
