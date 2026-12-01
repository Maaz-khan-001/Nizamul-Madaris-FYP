import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../app/route_guards.dart';
import '../../../../features/tenant/presentation/widgets/tenant_subpage_header.dart';
import '../../../../shared/widgets/ui/ui.dart';
import '../../../../theme/app_theme_tokens.dart';
import '../providers/auth_notifier.dart';
import '../widgets/account_security_widgets.dart';

class AccountSettingsScreen extends ConsumerStatefulWidget {
  const AccountSettingsScreen({super.key});

  @override
  ConsumerState<AccountSettingsScreen> createState() =>
      _AccountSettingsScreenState();
}

class _AccountSettingsScreenState extends ConsumerState<AccountSettingsScreen> {
  Future<void> _logout() async {
    final router = GoRouter.of(context);
    final logout = ref.read(authStateProvider.notifier).logout();
    router.go(Routes.login);
    await logout;
  }

  @override
  Widget build(BuildContext context) {
    final path =
        GoRouter.maybeOf(context)?.routeInformationProvider.value.uri.path ??
        '';
    final fallbackRoute = path.startsWith('/student/')
        ? Routes.studentDashboard
        : path.startsWith('/teacher/')
        ? Routes.teacherDashboard
        : Routes.tenantDashboard;
    final changePasswordRoute = path.startsWith('/student/')
        ? Routes.studentChangePassword
        : path.startsWith('/teacher/')
        ? Routes.teacherChangePassword
        : Routes.tenantChangePassword;
    final width = MediaQuery.sizeOf(context).width;
    final pagePadding = width >= 600 ? AppSpacing.s6 : AppSpacing.s4;
    return Scaffold(
      backgroundColor: AppColors.surfaceSunken,
      body: Column(
        children: [
          TenantSubpageHeader(
            fallbackRoute: fallbackRoute,
            titleEn: 'Account Settings',
            titleUr: 'اکاؤنٹ کی ترتیبات',
          ),
          Expanded(
            child: Align(
              alignment: Alignment.topCenter,
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 720),
                child: ListView(
                  padding: EdgeInsets.fromLTRB(
                    pagePadding,
                    AppSpacing.s4,
                    pagePadding,
                    AppSpacing.s8,
                  ),
                  children: [
                    _SettingsSectionCard(
                      icon: Icons.devices_outlined,
                      titleEn: 'Active Sessions',
                      titleUr: 'فعال سیشنز',
                      descriptionUr:
                          'جن آلات پر آپ کا اکاؤنٹ لاگ اِن ہوا: آلہ، لاگ اِن کا وقت اور آخری سرگرمی۔ نامعلوم آلہ نظر آئے تو اسے ختم کریں۔',
                      child: ActiveSessionsPanel(onLogoutCurrent: _logout),
                    ),
                    const SizedBox(height: AppSpacing.s6),
                    _SettingsSectionCard(
                      icon: Icons.security_outlined,
                      titleEn: 'Security',
                      titleUr: 'سیکیورٹی',
                      descriptionUr: 'اپنے اکاؤنٹ کا پاس ورڈ منظم کریں۔',
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          ListTile(
                            contentPadding: EdgeInsets.zero,
                            leading: const Icon(
                              Icons.lock_outline_rounded,
                              color: AppColors.primary,
                            ),
                            title: Text(
                              'Change password',
                              style: AppTypography.bodySmall.copyWith(
                                fontWeight: FontWeight.w600,
                                color: AppColors.textPrimary,
                              ),
                            ),
                            subtitle: Text(
                              'پاس ورڈ تبدیل کریں',
                              style: AppTypography.urduBody.copyWith(
                                color: AppColors.textSecondary,
                              ),
                            ),
                            trailing: const Icon(
                              Icons.chevron_right_rounded,
                              size: 20,
                              color: AppColors.textTertiary,
                            ),
                            onTap: () => context.push(changePasswordRoute),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: AppSpacing.s8),
                    AppDangerButton(label: 'Log Out', onPressed: _logout),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _SettingsSectionCard extends StatelessWidget {
  const _SettingsSectionCard({
    required this.icon,
    required this.titleEn,
    required this.titleUr,
    required this.child,
    this.descriptionUr,
  });

  final IconData icon;
  final String titleEn;
  final String titleUr;
  final String? descriptionUr;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final wide = MediaQuery.sizeOf(context).width >= 600;
    return AppCard(
      floating: true,
      padding: EdgeInsets.all(wide ? AppSpacing.s6 : AppSpacing.s4),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: AppColors.primarySubtle,
                  borderRadius: BorderRadius.circular(AppRadius.md),
                ),
                child: Icon(icon, size: 20, color: AppColors.primary),
              ),
              const SizedBox(width: AppSpacing.s3),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      titleEn,
                      style: AppTypography.h6.copyWith(
                        color: AppColors.textPrimary,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    Text(
                      titleUr,
                      style: AppTypography.urduBody.copyWith(
                        color: AppColors.textSecondary,
                      ),
                      textAlign: TextAlign.right,
                      textDirection: TextDirection.rtl,
                    ),
                    if (descriptionUr != null) ...[
                      const SizedBox(height: AppSpacing.s1),
                      Text(
                        descriptionUr!,
                        style: AppTypography.urduBody.copyWith(
                          color: AppColors.textSecondary,
                        ),
                        textAlign: TextAlign.right,
                        textDirection: TextDirection.rtl,
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.s4),
          Divider(
            height: 1,
            indent: AppSpacing.s2,
            endIndent: AppSpacing.s2,
            color: AppColors.primary.withValues(alpha: 0.35),
          ),
          const SizedBox(height: AppSpacing.s4),
          child,
        ],
      ),
    );
  }
}
