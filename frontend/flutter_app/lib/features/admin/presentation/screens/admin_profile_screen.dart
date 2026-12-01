import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/route_guards.dart';
import '../../../../features/auth/presentation/providers/account_status_provider.dart';
import '../../../../features/auth/presentation/providers/auth_notifier.dart';
import '../../../../features/auth/presentation/widgets/account_security_widgets.dart';
import '../../../../features/settings/presentation/reauth_flow.dart';
import '../../../../providers/platform_providers.dart';
import '../../../../shared/widgets/ui/ui.dart';
import '../../../../theme/app_theme_tokens.dart';
import '../admin_feedback.dart';
import '../widgets/admin_access.dart';
import '../widgets/admin_registration_widgets.dart';

class AdminProfileScreen extends ConsumerStatefulWidget {
  const AdminProfileScreen({super.key});

  @override
  ConsumerState<AdminProfileScreen> createState() => _AdminProfileScreenState();
}

class _AdminProfileScreenState extends ConsumerState<AdminProfileScreen> {
  Future<void> _logout() async {
    final router = GoRouter.of(context);
    final logout = ref.read(authStateProvider.notifier).logout();
    router.go(Routes.login);
    await logout;
  }

  @override
  Widget build(BuildContext context) {
    final profileAsync = ref.watch(accountProfileProvider);
    final access = AdminAccess(ref.watch(rbacProvider));

    return Scaffold(
      backgroundColor: AppColors.surfaceCanvas,
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(AppSpacing.s6),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 1000),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const AdminPageHeader(
                  title: 'Admin Profile & Security',
                  urduTitle: 'ایڈمن پروفائل اور سیکیورٹی',
                  breadcrumb: 'Dashboard > Account > Profile',
                ),
                const SizedBox(height: AppSpacing.s5),
                profileAsync.when(
                  loading: () =>
                      const Center(child: CircularProgressIndicator()),
                  error: (error, _) => AppErrorState(
                    title: AdminFeedback.load(
                      error,
                      resourceEn: 'admin profile',
                      resourceUr: 'ایڈمن پروفائل',
                    ).title,
                    subtitle: AdminFeedback.load(
                      error,
                      resourceEn: 'admin profile',
                      resourceUr: 'ایڈمن پروفائل',
                    ).subtitle,
                    onRetry: () => ref.invalidate(accountProfileProvider),
                  ),
                  data: (profile) => Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      AppCard(
                        floating: true,
                        child: Row(
                          children: [
                            CircleAvatar(
                              radius: 34,
                              backgroundColor: AppColors.primarySubtle,
                              child: Text(
                                profile.email.isEmpty
                                    ? 'A'
                                    : profile.email[0].toUpperCase(),
                                style: AppTypography.h2.copyWith(
                                  color: AppColors.primary,
                                ),
                              ),
                            ),
                            const SizedBox(width: AppSpacing.s4),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(profile.email, style: AppTypography.h4),
                                  const SizedBox(height: AppSpacing.s1),
                                  Text(
                                    access.roleLabel,
                                    style: AppTypography.bodySmall.copyWith(
                                      color: AppColors.textSecondary,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            AppStatusBadge(
                              label: profile.status.value,
                              type: profile.status.isActive
                                  ? BadgeType.success
                                  : BadgeType.warning,
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: AppSpacing.s4),
                      LayoutBuilder(
                        builder: (context, constraints) {
                          final account = AppCard(
                            padding: const EdgeInsets.all(AppSpacing.s4),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                Text(
                                  'Account information',
                                  style: AppTypography.h5,
                                ),
                                const SizedBox(height: AppSpacing.s3),
                                _ProfileFact(
                                  label: 'Email',
                                  value: profile.email,
                                ),
                                _ProfileFact(
                                  label: 'Account ID',
                                  value: profile.publicId.isNotEmpty
                                      ? profile.publicId
                                      : profile.id,
                                ),
                                _ProfileFact(
                                  label: 'Account type',
                                  value: profile.accountType.value,
                                ),
                                _ProfileFact(
                                  label: 'Platform role',
                                  value: access.roleLabel,
                                ),
                              ],
                            ),
                          );
                          final security = AppCard(
                            padding: const EdgeInsets.all(AppSpacing.s4),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                Text(
                                  'Password & security',
                                  style: AppTypography.h5,
                                ),
                                const SizedBox(height: AppSpacing.s2),
                                Text(
                                  'پاس ورڈ تبدیل کرنے کے لیے موجودہ پاس ورڈ درکار ہے۔ تبدیلی کے بعد دوسرے آلات سے لاگ آؤٹ ہو جاتا ہے۔',
                                  style: AppTypography.adminUrdu(
                                    AppTypography.bodySmall,
                                  ).copyWith(color: AppColors.textSecondary),
                                  textAlign: TextAlign.right,
                                  textDirection: TextDirection.rtl,
                                ),
                                const SizedBox(height: AppSpacing.s4),
                                AppPrimaryButton(
                                  key: const Key('admin-change-password'),
                                  label: 'Change password',
                                  icon: const Icon(
                                    Icons.lock_reset_rounded,
                                    size: 18,
                                  ),
                                  onPressed: () =>
                                      context.go(Routes.adminChangePassword),
                                ),
                                const SizedBox(height: AppSpacing.s3),
                                AppOutlineButton(
                                  label: 'Notification preferences',
                                  icon: const Icon(
                                    Icons.notifications_outlined,
                                    size: 18,
                                  ),
                                  onPressed: () => context.go(
                                    Routes.adminNotificationPreferences,
                                  ),
                                  primary: true,
                                ),
                              ],
                            ),
                          );
                          if (constraints.maxWidth >= 760) {
                            return Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Expanded(child: account),
                                const SizedBox(width: AppSpacing.s4),
                                Expanded(child: security),
                              ],
                            );
                          }
                          return Column(
                            children: [
                              account,
                              const SizedBox(height: AppSpacing.s4),
                              security,
                            ],
                          );
                        },
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: AppSpacing.s4),
                AppCard(
                  padding: const EdgeInsets.all(AppSpacing.s4),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              'Active sessions',
                              style: AppTypography.h5,
                            ),
                          ),
                          IconButton(
                            tooltip: 'Refresh sessions',
                            onPressed: () => ref.invalidate(sessionsProvider),
                            icon: const Icon(Icons.refresh_rounded),
                          ),
                        ],
                      ),
                      const SizedBox(height: AppSpacing.s3),
                      ActiveSessionsPanel(onLogoutCurrent: _logout),
                    ],
                  ),
                ),
                const SizedBox(height: AppSpacing.s4),
                Align(
                  alignment: Alignment.centerRight,
                  child: AppDangerButton(
                    label: 'Log out',
                    isSmall: true,
                    onPressed: _logout,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _ProfileFact extends StatelessWidget {
  const _ProfileFact({required this.label, required this.value});
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.s2),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 135,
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
