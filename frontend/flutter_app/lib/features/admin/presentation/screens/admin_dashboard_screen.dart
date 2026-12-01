import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/route_guards.dart';
import '../../../../core/enums/rbac_enums.dart';
import '../../../../shared/widgets/ui/ui.dart';
import '../../../../theme/app_theme_tokens.dart';
import '../../../../providers/platform_providers.dart';
import '../../../complaints/data/models/support_case_dto.dart';
import '../../../complaints/presentation/providers/support_case_providers.dart';
import '../../data/models/admin_subscription_dto.dart';
import '../../data/models/registration_case_dto.dart';
import '../../data/models/admin_moderation_dto.dart';
import '../admin_feedback.dart';
import '../providers/admin_notifier.dart';
import '../providers/admin_subscription_providers.dart';
import '../widgets/admin_access.dart';
import '../widgets/admin_dashboard_widgets.dart';
import '../widgets/admin_registration_widgets.dart';

class AdminDashboardScreen extends ConsumerStatefulWidget {
  const AdminDashboardScreen({super.key});

  @override
  ConsumerState<AdminDashboardScreen> createState() =>
      _AdminDashboardScreenState();
}

class _AdminDashboardScreenState extends ConsumerState<AdminDashboardScreen> {
  Timer? _analyticsRefreshTimer;

  @override
  void initState() {
    super.initState();
    _analyticsRefreshTimer = Timer.periodic(const Duration(seconds: 30), (_) {
      if (mounted) unawaited(_refresh());
    });
  }

  @override
  void dispose() {
    _analyticsRefreshTimer?.cancel();
    super.dispose();
  }

  Future<void> _refresh() async {}

  @override
  Widget build(BuildContext context) {
    final access = AdminAccess(ref.watch(rbacProvider));
    final AsyncValue<List<RegistrationCaseDto>> registrations =
        access.canViewRegistrations
        ? ref.watch(registrationListProvider)
        : const AsyncData<List<RegistrationCaseDto>>([]);
    final AsyncValue<List<AdminCredentialDto>> credentials =
        access.canViewCredentialQueue
        ? ref.watch(adminCredentialListProvider)
        : const AsyncData<List<AdminCredentialDto>>([]);
    final AsyncValue<List<ContentReportDto>> reports =
        access.canViewContentModeration
        ? ref.watch(adminContentReportListProvider)
        : const AsyncData<List<ContentReportDto>>([]);
    final AsyncValue<AdminPlatformAnalyticsDto>? analytics =
        access.canViewPlatformAnalytics
        ? ref.watch(adminPlatformAnalyticsProvider)
        : null;
    final AsyncValue<List<SupportCaseDto>> supportCases =
        access.canViewComplaintsQueue
        ? ref
              .watch(adminDashboardSupportCasesProvider)
              .whenData((page) => page.items)
        : const AsyncData<List<SupportCaseDto>>([]);
    final subscriptions = access.canViewSubscriptionAlerts
        ? ref.watch(adminDashboardSubscriptionsProvider)
        : const AsyncData<List<AdminSubscriptionDto>>([]);
    final AsyncValue<List<AdminAuditLogDto>> auditLogs = access.canViewAuditLog
        ? ref.watch(adminAuditLogListProvider)
        : const AsyncData<List<AdminAuditLogDto>>([]);

    final error =
        registrations.error ??
        credentials.error ??
        reports.error ??
        analytics?.error ??
        supportCases.error ??
        subscriptions.error ??
        auditLogs.error;
    final loading =
        registrations.isLoading ||
        credentials.isLoading ||
        reports.isLoading ||
        (analytics?.isLoading ?? false) ||
        supportCases.isLoading ||
        subscriptions.isLoading ||
        auditLogs.isLoading;

    if (loading) return const _DashboardSkeleton();
    if (error != null) {
      return Column(
        children: [
          AdminPageHeader(
            title: 'Admin Dashboard',
            urduTitle: 'ایڈمن ڈیش بورڈ',
            breadcrumb: 'Main > Dashboard',
            trailing: AppOutlineButton(
              label: 'Refresh',
              isSmall: true,
              icon: const Icon(Icons.refresh_rounded, size: 18),
              onPressed: _refresh,
            ),
          ),
          Expanded(
            child: AppErrorState(
              title: AdminFeedback.load(
                error,
                resourceEn: 'dashboard data',
                resourceUr: 'ڈیش بورڈ کا ڈیٹا',
              ).title,
              subtitle: AdminFeedback.load(
                error,
                resourceEn: 'dashboard data',
                resourceUr: 'ڈیش بورڈ کا ڈیٹا',
              ).subtitle,
              onRetry: _refresh,
            ),
          ),
        ],
      );
    }

    return RefreshIndicator(
      onRefresh: _refresh,
      child: _DashboardBody(
        access: access,
        cases: registrations.asData?.value ?? const [],
        credentials: credentials.asData?.value ?? const [],
        reports: reports.asData?.value ?? const [],
        supportCases: supportCases.asData?.value ?? const [],
        subscriptions: subscriptions.asData?.value ?? const [],
        analytics: analytics?.asData?.value,
        auditLogs: auditLogs.asData?.value ?? const [],
        onRefresh: _refresh,
      ),
    );
  }
}

class _DashboardBody extends StatelessWidget {
  const _DashboardBody({
    required this.access,
    required this.cases,
    required this.credentials,
    required this.reports,
    required this.supportCases,
    required this.subscriptions,
    required this.analytics,
    required this.auditLogs,
    required this.onRefresh,
  });

  final AdminAccess access;
  final List<RegistrationCaseDto> cases;
  final List<AdminCredentialDto> credentials;
  final List<ContentReportDto> reports;
  final List<SupportCaseDto> supportCases;
  final List<AdminSubscriptionDto> subscriptions;
  final AdminPlatformAnalyticsDto? analytics;
  final List<AdminAuditLogDto> auditLogs;
  final VoidCallback onRefresh;

  @override
  Widget build(BuildContext context) {
    final openCases = cases.where((item) => item.isOpen).toList();
    final institutions = openCases.where((item) => item.isInstitution).length;
    final teachers = openCases.where((item) => item.isTeacher).length;
    final slaAlerts = openCases
        .where((item) => item.isSlaApproaching || item.isSlaOverdue)
        .length;
    final activity = cases.take(8).toList();
    final queues = _workflowQueues(
      context,
      access: access,
      openCases: openCases.length,
      institutions: institutions,
      teachers: teachers,
      slaAlerts: slaAlerts,
      credentialCount: credentials.where((item) => item.canDecide).length,
      contentReportCount: reports
          .where((item) => !item.status.isTerminal)
          .length,
      supportCases: supportCases,
      subscriptions: subscriptions,
    );

    return ListView(
      padding: EdgeInsets.zero,
      children: [
        AdminPageHeader(
          title: 'Admin Dashboard',
          urduTitle: 'ایڈمن ڈیش بورڈ',
          breadcrumb: 'Main > Dashboard',
          trailing: AppOutlineButton(
            label: 'Refresh',
            isSmall: true,
            icon: const Icon(Icons.refresh_rounded, size: 18),
            onPressed: onRefresh,
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.s6,
            0,
            AppSpacing.s6,
            AppSpacing.s8,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const AdminBilingualSectionHeader(
                english: 'Platform at a glance',
                urdu: 'پلیٹ فارم ایک نظر میں',
              ),
              const SizedBox(height: AppSpacing.s4),
              LayoutBuilder(
                builder: (context, constraints) {
                  final columns = constraints.maxWidth >= 1100
                      ? 4
                      : constraints.maxWidth >= 720
                      ? 2
                      : 1;
                  final gap = AppSpacing.s4;
                  final cardWidth = columns == 1
                      ? constraints.maxWidth
                      : (constraints.maxWidth - gap * (columns - 1)) / columns;
                  final cards = [
                    AdminPlatformStatCard(
                      label: 'Total Institutions',
                      urduLabel: 'کل ادارے',
                      value: analytics?.institutions.total.toString() ?? '—',
                      subtitle: analytics == null
                          ? 'Visible to analytics-authorized roles'
                          : '${analytics!.institutions.count('by_type', 'madrasa_only')} Madrasa Only · ${analytics!.institutions.count('by_type', 'hybrid')} Hybrid',
                      icon: Icons.account_balance_outlined,
                      iconColor: AppColors.primary,
                      onViewDetails: access.canViewUserAccounts
                          ? () => context.go(
                              '${Routes.adminUsers}?account_type=madrasa_only',
                            )
                          : null,
                    ),
                    AdminPlatformStatCard(
                      label: 'Total Teachers',
                      urduLabel: 'کل اساتذہ',
                      value: analytics?.teachers.total.toString() ?? '—',
                      subtitle: analytics == null
                          ? 'Visible to analytics-authorized roles'
                          : '${analytics!.teachers.count('by_status', 'approved')} Approved · ${analytics!.teachers.count('by_status', 'pending')} Pending',
                      icon: Icons.person_outline_rounded,
                      iconColor: AppColors.accent,
                      onViewDetails: access.canViewUserAccounts
                          ? () => context.go(
                              '${Routes.adminUsers}?account_type=teacher',
                            )
                          : null,
                    ),
                    AdminPlatformStatCard(
                      label: 'Total Students',
                      urduLabel: 'کل طلبہ',
                      value: analytics?.students.total.toString() ?? '—',
                      subtitle: analytics == null
                          ? 'Visible to analytics-authorized roles'
                          : '${analytics!.students.count('by_status', 'active')} Active · ${analytics!.students.count('by_status', 'frozen')} Frozen',
                      icon: Icons.groups_outlined,
                      iconColor: AppColors.info,
                      onViewDetails: access.canViewUserAccounts
                          ? () => context.go(
                              '${Routes.adminUsers}?account_type=student_public',
                            )
                          : null,
                    ),
                    AdminPlatformStatCard(
                      label: 'Active Job Postings',
                      urduLabel: 'فعال ملازمت کے اشتہارات',
                      value:
                          analytics?.jobPostings
                              .count('by_status', 'open')
                              .toString() ??
                          '—',
                      subtitle: analytics == null
                          ? 'Visible to analytics-authorized roles'
                          : '${analytics!.jobPostings.total} total postings',
                      icon: Icons.work_outline_rounded,
                      iconColor: AppColors.warning,
                    ),
                  ];
                  return Wrap(
                    spacing: gap,
                    runSpacing: gap,
                    children: cards
                        .map((card) => SizedBox(width: cardWidth, child: card))
                        .toList(),
                  );
                },
              ),
              const SizedBox(height: AppSpacing.s8),
              Row(
                children: [
                  const Expanded(
                    child: AdminBilingualSectionHeader(
                      english: 'Workflow queues',
                      urdu: 'ورک فلو قطاریں',
                    ),
                  ),
                  AppPrimaryButton(
                    label: 'Refresh Queues',
                    isSmall: true,
                    onPressed: onRefresh,
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.s2),
              Text(
                'Critical actions prioritized by SLA deadlines and role permissions.',
                style: AppTypography.caption.copyWith(
                  color: AppColors.textSecondary,
                  fontStyle: FontStyle.italic,
                ),
              ),
              const SizedBox(height: AppSpacing.s4),
              ...queues,
              if (queues.isEmpty)
                const AppEmptyState(
                  title: 'No items in your queue',
                  subtitle:
                      'Assigned queues appear here for your platform role.',
                  icon: Icons.inbox_outlined,
                ),
              const SizedBox(height: AppSpacing.s8),
              LayoutBuilder(
                builder: (context, constraints) {
                  final wide = constraints.maxWidth >= 1000;
                  final activityPanel = AdminActivityFeedCard(
                    cases: activity,
                    auditLogs: auditLogs,
                    showAuditLink: access.canViewAuditLog,
                    onViewFullLog: access.canViewAuditLog
                        ? () => context.go(Routes.adminAuditLogs)
                        : null,
                  );
                  final criticalPanel = AdminCriticalActionsPanel(
                    pendingInstitutions: institutions,
                    pendingTeachers: teachers,
                    onReviewRegistrations: access.canViewRegistrations
                        ? () => context.go(Routes.adminRegistrations)
                        : null,
                    onReviewCredentials: access.canViewCredentialQueue
                        ? () => context.go(Routes.adminCredentials)
                        : null,
                  );
                  if (wide) {
                    return Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(flex: 3, child: activityPanel),
                        const SizedBox(width: AppSpacing.s4),
                        Expanded(flex: 2, child: criticalPanel),
                      ],
                    );
                  }
                  return Column(
                    children: [
                      activityPanel,
                      const SizedBox(height: AppSpacing.s4),
                      criticalPanel,
                    ],
                  );
                },
              ),
              if (analytics != null &&
                  (access.canViewBillingAnalytics ||
                      access.canViewModerationAnalytics)) ...[
                const SizedBox(height: AppSpacing.s8),
                const AdminBilingualSectionHeader(
                  english: 'Platform analytics',
                  urdu: 'پلیٹ فارم تجزیہ',
                ),
                if (analytics!.generatedAt != null) ...[
                  const SizedBox(height: AppSpacing.s1),
                  Text(
                    'Updates automatically every 30 seconds',
                    style: AppTypography.caption.copyWith(
                      color: AppColors.textSecondary,
                    ),
                  ),
                ],
                const SizedBox(height: AppSpacing.s4),
                LayoutBuilder(
                  builder: (context, constraints) {
                    final wide = constraints.maxWidth >= 1000;
                    final charts = <Widget>[
                      if (access.canViewBillingAnalytics) ...[
                        AdminAnalyticsChartCard(
                          title: 'Billing Snapshot Revenue (PKR)',
                          subtitle:
                              'Current totals calculated by the platform analytics API',
                          child: AdminMiniMetricStrip(
                            title: 'Billing totals',
                            metrics: [
                              AdminMiniMetric(
                                value: analytics!.snapshotComputedPkr
                                    .toStringAsFixed(2),
                                label: 'Computed',
                                color: AppColors.primary,
                              ),
                              AdminMiniMetric(
                                value: analytics!.snapshotAdjustedPkr
                                    .toStringAsFixed(2),
                                label: 'After adjustments',
                                color: AppColors.accentPressed,
                              ),
                            ],
                          ),
                        ),
                        AdminAnalyticsChartCard(
                          title: 'Institutions by Subscription State',
                          subtitle:
                              'Health overview of all registered organizations',
                          child: AdminMiniMetricStrip(
                            title: 'Subscription states',
                            metrics: [
                              AdminMiniMetric(
                                value: analytics!.subscriptions
                                    .count('by_status', 'active')
                                    .toString(),
                                label: 'Active',
                                color: AppColors.success,
                              ),
                              AdminMiniMetric(
                                value: analytics!.subscriptions
                                    .count('by_status', 'trial')
                                    .toString(),
                                label: 'Trial',
                                color: AppColors.info,
                              ),
                              AdminMiniMetric(
                                value: analytics!.subscriptions
                                    .count('by_status', 'grace_period')
                                    .toString(),
                                label: 'Grace',
                                color: AppColors.warning,
                              ),
                              AdminMiniMetric(
                                value: analytics!.subscriptions
                                    .count('by_status', 'suspended')
                                    .toString(),
                                label: 'Suspended',
                                color: AppColors.error,
                              ),
                            ],
                          ),
                        ),
                      ],
                    ];
                    if (charts.isEmpty) return const SizedBox.shrink();
                    if (wide && charts.length > 1) {
                      return Row(
                        children: [
                          Expanded(child: charts[0]),
                          const SizedBox(width: AppSpacing.s4),
                          Expanded(child: charts[1]),
                        ],
                      );
                    }
                    return Column(
                      children: [
                        for (var i = 0; i < charts.length; i++) ...[
                          charts[i],
                          if (i < charts.length - 1)
                            const SizedBox(height: AppSpacing.s4),
                        ],
                      ],
                    );
                  },
                ),
                if (access.canViewModerationAnalytics) ...[
                  const SizedBox(height: AppSpacing.s4),
                  LayoutBuilder(
                    builder: (context, constraints) {
                      final wide = constraints.maxWidth >= 900;
                      final strips = [
                        AdminMiniMetricStrip(
                          title: 'Events & Announcements',
                          metrics: [
                            AdminMiniMetric(
                              value:
                                  analytics?.events
                                      .count('by_status', 'published')
                                      .toString() ??
                                  '—',
                              label: 'Published',
                              color: AppColors.success,
                            ),
                            AdminMiniMetric(
                              value: reports
                                  .where(
                                    (item) =>
                                        item.contentType == 'tenant_event' &&
                                        !item.status.isTerminal,
                                  )
                                  .length
                                  .toString(),
                              label: 'Reported',
                              color: AppColors.warning,
                            ),
                            AdminMiniMetric(
                              value:
                                  analytics?.events
                                      .count('by_status', 'removed')
                                      .toString() ??
                                  '—',
                              label: 'Removed',
                              color: AppColors.error,
                            ),
                          ],
                        ),
                        AdminMiniMetricStrip(
                          title: 'Library Content Health',
                          metrics: [
                            AdminMiniMetric(
                              value:
                                  analytics?.library
                                      .count('by_status', 'published')
                                      .toString() ??
                                  '—',
                              label: 'Active Docs',
                              color: AppColors.success,
                            ),
                            AdminMiniMetric(
                              value: reports
                                  .where(
                                    (item) =>
                                        item.contentType ==
                                            'library_document' &&
                                        !item.status.isTerminal,
                                  )
                                  .length
                                  .toString(),
                              label: 'Reported',
                              color: AppColors.warning,
                            ),
                            AdminMiniMetric(
                              value:
                                  analytics?.library
                                      .count('by_status', 'deleted')
                                      .toString() ??
                                  '—',
                              label: 'Purged',
                              color: AppColors.error,
                            ),
                          ],
                        ),
                      ];
                      if (wide) {
                        return Row(
                          children: [
                            Expanded(child: strips[0]),
                            const SizedBox(width: AppSpacing.s4),
                            Expanded(child: strips[1]),
                          ],
                        );
                      }
                      return Column(
                        children: [
                          strips[0],
                          const SizedBox(height: AppSpacing.s4),
                          strips[1],
                        ],
                      );
                    },
                  ),
                ],
                const SizedBox(height: AppSpacing.s4),
                const AdminVerifierGuidelinesCard(),
              ],
            ],
          ),
        ),
      ],
    );
  }

  List<Widget> _workflowQueues(
    BuildContext context, {
    required AdminAccess access,
    required int openCases,
    required int institutions,
    required int teachers,
    required int slaAlerts,
    required int credentialCount,
    required int contentReportCount,
    required List<SupportCaseDto> supportCases,
    required List<AdminSubscriptionDto> subscriptions,
  }) {
    final queues = <Widget>[];
    final adminRoles = access.roleBadgesFor([PlatformRole.superAdmin]);

    if (access.canViewRegistrations) {
      queues.add(
        Padding(
          padding: const EdgeInsets.only(bottom: AppSpacing.s3),
          child: AdminWorkflowQueueCard(
            title: 'Pending Registrations',
            urduTitle: 'زیر التواء رجسٹریشنز',
            body: '$openCases registrations awaiting review',
            caption:
                '$institutions institutions · $teachers teachers · SLA deadline approaching: $slaAlerts',
            icon: Icons.assignment_outlined,
            accentColor: AppColors.warning,
            roleBadges: adminRoles,
            onReview: () => context.go(Routes.adminRegistrations),
          ),
        ),
      );
    }

    if (access.canViewCredentialQueue) {
      queues.add(
        Padding(
          padding: const EdgeInsets.only(bottom: AppSpacing.s3),
          child: AdminWorkflowQueueCard(
            title: 'Pending Credential Verifications',
            urduTitle: 'زیر التواء اسناد کی تصدیق',
            body: '$credentialCount credential submissions awaiting review',
            caption:
                '${credentials.where((item) => !item.isUpdate && item.canDecide).length} new submissions · ${credentials.where((item) => item.isUpdate && item.canDecide).length} resubmissions',
            icon: Icons.verified_user_outlined,
            accentColor: AppColors.warning,
            roleBadges: adminRoles,
            onReview: () => context.go(Routes.adminCredentials),
          ),
        ),
      );
    }

    if (access.canViewContentModeration) {
      queues.add(
        Padding(
          padding: const EdgeInsets.only(bottom: AppSpacing.s3),
          child: AdminWorkflowQueueCard(
            title: 'Content Moderation Queue',
            urduTitle: 'مواد کی نگرانی کی قطار',
            body: '$contentReportCount reported items awaiting review',
            caption:
                '${reports.where((item) => item.contentType == 'library_document' && !item.status.isTerminal).length} library docs · ${reports.where((item) => item.contentType == 'tenant_event' && !item.status.isTerminal).length} events/announcements · ${reports.where((item) => item.priority == 'high' && !item.status.isTerminal).length} escalated cases',
            icon: Icons.report_gmailerrorred_outlined,
            accentColor: AppColors.warning,
            roleBadges: adminRoles,
            onReview: () => context.go(Routes.adminContentReports),
          ),
        ),
      );
    }

    if (access.canViewComplaintsQueue) {
      final openSupportCases = supportCases
          .where(
            (item) =>
                item.status != 'resolved' &&
                item.status != 'rejected' &&
                item.status != 'archived',
          )
          .toList();
      final complaints = openSupportCases
          .where((item) => item.caseType == 'complaint')
          .length;
      final featureRequests = openSupportCases
          .where((item) => item.caseType == 'feature_request')
          .length;
      final feedback = openSupportCases
          .where((item) => item.caseType == 'general_feedback')
          .length;
      queues.add(
        Padding(
          padding: const EdgeInsets.only(bottom: AppSpacing.s3),
          child: AdminWorkflowQueueCard(
            title: 'Complaints & Feedback Queue',
            urduTitle: 'شکایات و تاثرات کی قطار',
            body: '${openSupportCases.length} open cases',
            caption:
                '$complaints complaints · $featureRequests feature requests · $feedback general feedback',
            icon: Icons.chat_bubble_outline_rounded,
            accentColor: AppColors.info,
            roleBadges: adminRoles,
            onReview: () => context.go(Routes.adminSupportCases),
          ),
        ),
      );
    }

    if (access.canViewSubscriptionAlerts) {
      final now = DateTime.now();
      final trialCutoff = now.add(const Duration(days: 7));
      final overdue = subscriptions.where((item) => item.isGracePeriod).length;
      final suspended = subscriptions.where((item) => item.isSuspended).length;
      final expiringTrials = subscriptions.where((item) {
        final date = item.nextBillingDate;
        return item.isTrial && date != null && !date.isAfter(trialCutoff);
      }).length;
      final attentionCount = overdue + suspended + expiringTrials;
      queues.add(
        Padding(
          padding: const EdgeInsets.only(bottom: AppSpacing.s3),
          child: AdminWorkflowQueueCard(
            title: 'Subscription Alerts',
            urduTitle: 'سبسکرپشن الرٹس',
            body: '$attentionCount subscriptions need attention',
            caption:
                '$overdue in grace period · $suspended suspended · $expiringTrials trials expiring in 7 days',
            icon: Icons.payments_outlined,
            accentColor: AppColors.error,
            roleBadges: adminRoles,
            onReview: () => context.go(Routes.adminSubscriptions),
          ),
        ),
      );
    }

    return queues;
  }
}

class _DashboardSkeleton extends StatelessWidget {
  const _DashboardSkeleton();

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(AppSpacing.s6),
      children: const [
        AppSkeleton(width: 280, height: 32),
        SizedBox(height: AppSpacing.s2),
        AppSkeleton(width: 420, height: 16),
        SizedBox(height: AppSpacing.s8),
        Row(
          children: [
            Expanded(child: AppSkeleton(width: double.infinity, height: 160)),
            SizedBox(width: AppSpacing.s4),
            Expanded(child: AppSkeleton(width: double.infinity, height: 160)),
          ],
        ),
        SizedBox(height: AppSpacing.s4),
        AppSkeleton(width: double.infinity, height: 120),
        SizedBox(height: AppSpacing.s4),
        AppSkeleton(width: double.infinity, height: 220),
      ],
    );
  }
}
