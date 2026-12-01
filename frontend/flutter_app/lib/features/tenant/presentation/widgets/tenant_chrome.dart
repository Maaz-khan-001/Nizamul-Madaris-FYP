import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/route_guards.dart';
import '../../../../features/auth/presentation/providers/auth_notifier.dart';
import '../../../../features/notifications_events/presentation/widgets/notification_bell_button.dart';
import '../../../../shared/widgets/navigation/app_role_chrome.dart';
import '../providers/tenant_notifier.dart';
import 'tenant_institution_avatar.dart';

class TenantChrome extends ConsumerWidget {
  const TenantChrome({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return AppRoleChrome(
      notificationButton: const NotificationBellButton(
        route: Routes.tenantNotifications,
      ),
      avatarButton: TenantAvatarButton(
        avatar: TenantInstitutionAvatar(
          profile: ref.watch(tenantProfileProvider).asData?.value,
          size: 40,
        ),
      ),
    );
  }
}

class TenantAvatarButton extends ConsumerWidget {
  const TenantAvatarButton({this.avatar, super.key});

  final Widget? avatar;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final profile = ref.watch(tenantProfileProvider).asData?.value;
    return AppAvatarMenuButton(
      avatar: avatar ?? TenantInstitutionAvatar(profile: profile, size: 40),
      actions: [
        AppAvatarMenuAction(
          icon: Icons.person_outline_rounded,
          label: 'Profile',
          onSelected: () async => context.go(Routes.tenantProfile),
        ),
        AppAvatarMenuAction(
          icon: Icons.manage_accounts_outlined,
          label: 'Account Settings',
          onSelected: () async => context.go(Routes.tenantSettings),
        ),
        AppAvatarMenuAction(
          icon: Icons.logout_rounded,
          label: 'Log Out',
          destructive: true,
          onSelected: () async {
            final router = GoRouter.of(context);
            final logout = ref.read(authStateProvider.notifier).logout();
            router.go(Routes.login);
            try {
              await logout;
            } catch (error) {
              debugPrint('Tenant chrome logout error: $error');
            }
          },
        ),
      ],
    );
  }
}
