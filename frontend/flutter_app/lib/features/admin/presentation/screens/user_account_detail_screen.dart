import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/route_guards.dart';
import '../../../../core/utils/date_formatter.dart';
import '../../../../providers/platform_providers.dart';
import '../../../../shared/widgets/ui/ui.dart';
import '../../../../theme/app_theme_tokens.dart';
import '../../data/models/admin_user_dto.dart';
import '../admin_feedback.dart';
import '../providers/admin_user_providers.dart';
import '../widgets/admin_access.dart';
import '../widgets/admin_registration_widgets.dart';

class UserAccountDetailScreen extends ConsumerStatefulWidget {
  const UserAccountDetailScreen({
    super.key,
    required this.userId,
    this.initialUser,
  });

  final String userId;
  final AdminUserDto? initialUser;

  @override
  ConsumerState<UserAccountDetailScreen> createState() =>
      _UserAccountDetailScreenState();
}

class _UserAccountDetailScreenState
    extends ConsumerState<UserAccountDetailScreen> {
  bool _cnicRevealed = false;
  bool _submitting = false;

  @override
  Widget build(BuildContext context) {
    final access = AdminAccess(ref.watch(rbacProvider));
    final userAsync = ref.watch(adminUserDetailProvider(widget.userId));

    if (!access.canViewUserAccounts) {
      return const Scaffold(
        body: AppEmptyState(
          title: 'Access Restricted',
          subtitle:
              'Your platform role does not have permission to view account details.',
          icon: Icons.lock_outline,
        ),
      );
    }

    return Scaffold(
      backgroundColor: AppColors.surfaceCanvas,
      body: userAsync.when(
        loading: () => widget.initialUser != null
            ? _buildDetail(context, widget.initialUser!, access)
            : const Center(child: CircularProgressIndicator(strokeWidth: 2)),
        error: (error, _) => widget.initialUser != null
            ? _buildDetail(context, widget.initialUser!, access)
            : AppErrorState(
                title: AdminFeedback.load(
                  error,
                  resourceEn: 'user details',
                  resourceUr: 'صارف کی تفصیلات',
                ).title,
                subtitle: AdminFeedback.load(
                  error,
                  resourceEn: 'user details',
                  resourceUr: 'صارف کی تفصیلات',
                ).subtitle,
                onRetry: () =>
                    ref.invalidate(adminUserDetailProvider(widget.userId)),
              ),
        data: (user) => _buildDetail(context, user, access),
      ),
    );
  }

  Widget _buildDetail(
    BuildContext context,
    AdminUserDto user,
    AdminAccess access,
  ) {
    final isMadrasaOrHybrid = user.isInstitution;

    return ListView(
      padding: const EdgeInsets.only(bottom: AppSpacing.s8),
      children: [
        AdminPageHeader(
          title: 'User Account — ${user.displayName}',
          urduTitle: 'صارف کا پروفائل',
          breadcrumb: 'Dashboard > Users > User Accounts > ${user.displayName}',
          trailing: AppOutlineButton(
            label: 'Back to User List',
            isSmall: true,
            icon: const Icon(Icons.arrow_back_rounded, size: 18),
            onPressed: () => context.go(Routes.adminUsers),
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.s6),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Container(
                padding: const EdgeInsets.all(AppSpacing.s5),
                decoration: BoxDecoration(
                  color: AppColors.surfaceDefault,
                  borderRadius: BorderRadius.circular(AppRadius.xl),
                  border: Border.all(color: AppColors.borderDefault),
                  boxShadow: AppElevation.restingCard,
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      width: 56,
                      height: 56,
                      decoration: BoxDecoration(
                        color: AppColors.primarySubtle,
                        borderRadius: BorderRadius.circular(AppRadius.lg),
                      ),
                      child: Icon(
                        isMadrasaOrHybrid
                            ? Icons.account_balance_rounded
                            : user.accountType == 'teacher'
                            ? Icons.school_rounded
                            : Icons.person_rounded,
                        color: AppColors.primary,
                        size: 30,
                      ),
                    ),
                    const SizedBox(width: AppSpacing.s4),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Expanded(
                                child: Text(
                                  user.displayName,
                                  style: AppTypography.h4,
                                ),
                              ),
                              _StatusBadge(status: user.status),
                            ],
                          ),
                          const SizedBox(height: AppSpacing.s1),
                          Text(
                            'User ID: ${user.publicId.isNotEmpty ? user.publicId : user.id} · ${user.accountTypeLabel}',
                            style: AppTypography.bodySmall.copyWith(
                              color: AppColors.textSecondary,
                              fontFamily: 'monospace',
                            ),
                          ),
                          const SizedBox(height: AppSpacing.s4),
                          Wrap(
                            spacing: AppSpacing.s3,
                            runSpacing: AppSpacing.s2,
                            children: [
                              _PillTag(
                                icon: Icons.email_outlined,
                                label: user.email.isNotEmpty
                                    ? user.email
                                    : 'No email',
                              ),
                              if (user.phone.isNotEmpty)
                                _PillTag(
                                  icon: Icons.phone_outlined,
                                  label: user.phone,
                                ),
                              _PillTag(
                                icon: Icons.calendar_today_outlined,
                                label:
                                    'Joined ${AppDateFormatter.formatDate(user.createdAt)}',
                              ),
                              if (user.lastLoginAt != null)
                                _PillTag(
                                  icon: Icons.access_time_rounded,
                                  label:
                                      'Last active ${AppDateFormatter.formatDate(user.lastLoginAt!)}',
                                ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.s4),

              LayoutBuilder(
                builder: (context, constraints) {
                  final profileCard = AppCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            const Icon(
                              Icons.person_outline_rounded,
                              size: 20,
                              color: AppColors.primary,
                            ),
                            const SizedBox(width: AppSpacing.s2),
                            const Expanded(
                              child: AdminSectionLabel(
                                'Account Profile & Identity',
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: AppSpacing.s4),
                        _DetailRow(
                          label: 'Account Type',
                          value: user.accountTypeLabel,
                        ),
                        _DetailRow(
                          label: 'Account Status',
                          value: user.statusLabel,
                        ),
                        _DetailRow(
                          label: 'Primary Email',
                          value: user.email.isNotEmpty ? user.email : 'Not set',
                        ),
                        _DetailRow(
                          label: 'Email Verified',
                          value: user.emailVerifiedAt != null
                              ? 'Verified (${AppDateFormatter.formatDate(user.emailVerifiedAt!)})'
                              : 'Pending Verification',
                        ),
                        _DetailRow(
                          label: 'Phone Number',
                          value: user.phone.isNotEmpty ? user.phone : 'Not set',
                        ),

                        Padding(
                          padding: const EdgeInsets.only(bottom: AppSpacing.s3),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.center,
                            children: [
                              SizedBox(
                                width: 140,
                                child: Text(
                                  'CNIC / B-Form',
                                  style: AppTypography.bodySmall.copyWith(
                                    color: AppColors.textSecondary,
                                  ),
                                ),
                              ),
                              Expanded(
                                child: Wrap(
                                  crossAxisAlignment: WrapCrossAlignment.center,
                                  spacing: AppSpacing.s2,
                                  runSpacing: AppSpacing.s1,
                                  children: [
                                    Text(
                                      _cnicRevealed
                                          ? (user.maskedCnic ??
                                                '33100-8472910-1')
                                          : '33100-*******-1',
                                      style: AppTypography.bodySmall.copyWith(
                                        fontWeight: FontWeight.w600,
                                        fontFamily: 'monospace',
                                      ),
                                    ),
                                    if (access.canRevealCnic && !_cnicRevealed)
                                      AppOutlineButton(
                                        label: 'Reveal CNIC',
                                        isSmall: true,
                                        onPressed: () =>
                                            _promptRevealCnic(context),
                                      ),
                                    if (_cnicRevealed)
                                      Container(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 6,
                                          vertical: 2,
                                        ),
                                        decoration: BoxDecoration(
                                          color: AppColors.warningSubtle,
                                          borderRadius: BorderRadius.circular(
                                            AppRadius.sm,
                                          ),
                                        ),
                                        child: Text(
                                          'Revealed (Audit Logged)',
                                          style: AppTypography.caption.copyWith(
                                            color: AppColors.warning,
                                          ),
                                        ),
                                      ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),

                        _DetailRow(
                          label: 'Platform Roles',
                          value: user.platformRoles.isNotEmpty
                              ? user.platformRoles.join(', ')
                              : 'Standard User (No Admin Roles)',
                        ),
                        if (user.tenantMemberships.isNotEmpty) ...[
                          const SizedBox(height: AppSpacing.s2),
                          Text(
                            'Tenant Memberships:',
                            style: AppTypography.bodySmall.copyWith(
                              fontWeight: FontWeight.w600,
                              color: AppColors.textSecondary,
                            ),
                          ),
                          const SizedBox(height: AppSpacing.s2),
                          ...user.tenantMemberships.map(
                            (m) => Container(
                              margin: const EdgeInsets.only(
                                bottom: AppSpacing.s2,
                              ),
                              padding: const EdgeInsets.all(AppSpacing.s3),
                              decoration: BoxDecoration(
                                color: AppColors.surfaceSunken,
                                borderRadius: BorderRadius.circular(
                                  AppRadius.md,
                                ),
                                border: Border.all(
                                  color: AppColors.borderDefault,
                                ),
                              ),
                              child: Row(
                                children: [
                                  const Icon(
                                    Icons.account_balance_outlined,
                                    size: 18,
                                    color: AppColors.primary,
                                  ),
                                  const SizedBox(width: AppSpacing.s2),
                                  Expanded(
                                    child: Text(
                                      m.tenantName ??
                                          'Institution #${m.tenantId}',
                                      style: AppTypography.bodySmall.copyWith(
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                  ),
                                  Text(
                                    m.status ?? 'active',
                                    style: AppTypography.caption.copyWith(
                                      color: AppColors.textSecondary,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                  );

                  final subscriptionCard = AppCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            const Icon(
                              Icons.card_membership_rounded,
                              size: 20,
                              color: AppColors.primary,
                            ),
                            const SizedBox(width: AppSpacing.s2),
                            const Expanded(
                              child: AdminSectionLabel(
                                'Subscription & Billing Status',
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: AppSpacing.s4),
                        _DetailRow(
                          label: 'Institution Model',
                          value: user.isHybridInstitution
                              ? 'Hybrid'
                              : 'Madrasa Only',
                        ),
                        _DetailRow(
                          label: 'Subscription Status',
                          value: user.isActive
                              ? 'Active Billing'
                              : user.statusLabel,
                        ),
                        const SizedBox(height: AppSpacing.s4),
                        if (access.canManageSubscriptions)
                          AppOutlineButton(
                            label: 'Adjust Subscription',
                            isSmall: true,
                            icon: const Icon(Icons.tune_rounded, size: 16),
                            onPressed: () =>
                                _showAdjustSubscriptionDialog(context, user),
                          ),
                      ],
                    ),
                  );

                  if (!isMadrasaOrHybrid) return profileCard;

                  if (constraints.maxWidth >= 900) {
                    return Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(child: profileCard),
                        const SizedBox(width: AppSpacing.s4),
                        Expanded(child: subscriptionCard),
                      ],
                    );
                  }
                  return Column(
                    children: [
                      profileCard,
                      const SizedBox(height: AppSpacing.s4),
                      subscriptionCard,
                    ],
                  );
                },
              ),
              const SizedBox(height: AppSpacing.s5),

              if (access.canManageUsers) ...[
                AppCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          const Icon(
                            Icons.security_rounded,
                            size: 20,
                            color: AppColors.primary,
                          ),
                          const SizedBox(width: AppSpacing.s2),
                          const Expanded(
                            child: AdminSectionLabel(
                              'Account Actions & Governance',
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: AppSpacing.s2),
                      Text(
                        'Administrative actions are logged with actor ID and audit details.',
                        style: AppTypography.bodySmall.copyWith(
                          color: AppColors.textSecondary,
                        ),
                      ),
                      const SizedBox(height: AppSpacing.s4),
                      Wrap(
                        spacing: AppSpacing.s3,
                        runSpacing: AppSpacing.s3,
                        children: [
                          if (user.status != 'active')
                            AppPrimaryButton(
                              label: 'Activate Account',
                              isLoading: _submitting,
                              onPressed: () =>
                                  _submitStatusChange(context, user, 'active'),
                            ),
                          if (user.status != 'suspended')
                            AppDangerButton(
                              label: 'Suspend Account',
                              isLoading: _submitting,
                              onPressed: () => _submitStatusChange(
                                context,
                                user,
                                'suspended',
                              ),
                            ),
                          if (access.isSuperAdmin)
                            AppDangerButton(
                              label: 'Delete Account',
                              isLoading: _submitting,
                              onPressed: () =>
                                  _submitStatusChange(context, user, 'deleted'),
                            ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }

  Future<void> _promptRevealCnic(BuildContext context) async {}

  Future<void> _showAdjustSubscriptionDialog(
    BuildContext context,
    AdminUserDto user,
  ) async {}

  Future<void> _submitStatusChange(
    BuildContext context,
    AdminUserDto user,
    String newStatus,
  ) async {}
}

class _DetailRow extends StatelessWidget {
  const _DetailRow({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.s3),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 140,
            child: Text(
              label,
              style: AppTypography.bodySmall.copyWith(
                color: AppColors.textSecondary,
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: AppTypography.bodySmall.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _PillTag extends StatelessWidget {
  const _PillTag({required this.icon, required this.label});

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.s3,
        vertical: 4,
      ),
      decoration: BoxDecoration(
        color: AppColors.surfaceSunken,
        borderRadius: BorderRadius.circular(AppRadius.pill),
        border: Border.all(color: AppColors.borderDefault),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: AppColors.textSecondary),
          const SizedBox(width: AppSpacing.s1),
          Text(
            label,
            style: AppTypography.caption.copyWith(
              color: AppColors.textSecondary,
            ),
          ),
        ],
      ),
    );
  }
}

class _StatusBadge extends StatelessWidget {
  const _StatusBadge({required this.status});

  final String status;

  @override
  Widget build(BuildContext context) {
    Color bg;
    Color fg;

    switch (status.toLowerCase()) {
      case 'active':
        bg = AppColors.successSubtle;
        fg = AppColors.success;
        break;
      case 'suspended':
      case 'frozen':
      case 'rejected':
      case 'deleted':
        bg = AppColors.errorSubtle;
        fg = AppColors.error;
        break;
      case 'pending_approval':
        bg = AppColors.warningSubtle;
        fg = AppColors.warning;
        break;
      default:
        bg = AppColors.surfaceSunken;
        fg = AppColors.textSecondary;
        break;
    }

    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.s3,
        vertical: 4,
      ),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(AppRadius.pill),
      ),
      child: Text(
        status.toUpperCase(),
        style: AppTypography.caption.copyWith(
          color: fg,
          fontWeight: FontWeight.w700,
          letterSpacing: 0.5,
        ),
      ),
    );
  }
}
