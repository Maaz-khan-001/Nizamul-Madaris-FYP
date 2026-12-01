import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/utils/async_value_ui.dart';
import '../../../../providers/platform_providers.dart';
import '../../../../shared/widgets/ui/ui.dart';
import '../../../../theme/app_theme_tokens.dart';
import '../module2_feedback.dart';
import '../providers/module2_notifier.dart';
import '../providers/tenant_notifier.dart';
import '../widgets/tenant_dashboard_widgets.dart';
import '../widgets/tenant_layout.dart';

class TenantDashboardScreen extends ConsumerWidget {
  const TenantDashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final profileAsync = ref.watch(tenantProfileProvider);
    final analyticsAsync = ref.watch(tenantAnalyticsProvider);
    final pendingAsync = ref.watch(tenantDashboardPendingProvider);
    final rbac = ref.watch(rbacProvider);

    return profileAsync.when3(
      loading: const TenantDashboardSkeleton(),
      error: (error, _) => AppErrorState(
        title: 'Could not load dashboard',
        subtitle: Module2Feedback.load(error, record: 'dashboard'),
        onRetry: () => ref.invalidate(tenantProfileProvider),
      ),
      data: (profile) {
        if (profile == null) {
          return const AppEmptyState(
            title: 'No institution profile',
            subtitle: 'Your institution profile is not available yet.',
            icon: Icons.account_balance_outlined,
          );
        }

        final analytics = analyticsAsync.asData?.value;
        final pending = pendingAsync.asData?.value;

        return TenantScrollBody(
          onRefresh: () async {
            ref.invalidate(tenantProfileProvider);
            ref.invalidate(tenantAnalyticsProvider);
            ref.invalidate(tenantDashboardPendingProvider);
          },
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Container(
                padding: const EdgeInsets.all(AppSpacing.s5),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [AppColors.primarySubtle, Color(0xFFF3F8F6)],
                  ),
                  borderRadius: BorderRadius.circular(AppRadius.xl),
                  border: Border.all(
                    color: AppColors.primary.withValues(alpha: 0.1),
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.primary.withValues(alpha: 0.05),
                      blurRadius: 10,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        CircleAvatar(
                          radius: 28,
                          backgroundColor: AppColors.primary,
                          child: Text(
                            profile.publicName.isNotEmpty
                                ? profile.publicName[0].toUpperCase()
                                : 'M',
                            style: AppTypography.h1.copyWith(
                              color: AppColors.surfaceDefault,
                            ),
                          ),
                        ),
                        const SizedBox(width: AppSpacing.s4),
                        Expanded(
                          child: TenantInstitutionTitle(profile: profile),
                        ),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.s5),
                    TenantProfileSummaryCard(profile: profile),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.s8),
              const TenantSectionHeader(
                english: 'AT A GLANCE',
                urdu: 'ایک نظر میں',
              ),
              const SizedBox(height: AppSpacing.s3),
              TenantStatsSection(
                state: analyticsAsync,
                profile: profile,
                pendingApplications: pending?.pendingApplications,
                onRetry: () => ref.invalidate(tenantAnalyticsProvider),
              ),
              const SizedBox(height: AppSpacing.s8),
              TenantPendingActionsSection(
                profile: profile,
                analytics: analytics,
                pending: pending,
              ),
              const SizedBox(height: AppSpacing.s8),
              const TenantQuickActionsSection(),
              const SizedBox(height: AppSpacing.s8),
              TenantAttendanceSummarySection(
                profile: profile,
                state: analyticsAsync,
              ),
              const SizedBox(height: AppSpacing.s8),
              TenantRecentActivitySection(rbac: rbac, state: analyticsAsync),
            ],
          ),
        );
      },
    );
  }
}
