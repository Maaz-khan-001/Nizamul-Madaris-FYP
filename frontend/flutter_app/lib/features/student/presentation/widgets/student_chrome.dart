import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/route_guards.dart';
import '../../../../features/auth/presentation/providers/auth_notifier.dart';
import '../../../../features/notifications_events/presentation/widgets/notification_bell_button.dart';
import '../../../../shared/widgets/navigation/app_role_chrome.dart';
import '../../../portfolio/presentation/providers/portfolio_providers.dart';
import 'student_avatar.dart';

class StudentChrome extends ConsumerWidget {
  const StudentChrome({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return const AppRoleChrome(
      notificationButton: NotificationBellButton(
        route: Routes.studentNotifications,
      ),
      avatarButton: _StudentAvatarButton(),
    );
  }
}

class _StudentAvatarButton extends ConsumerWidget {
  const _StudentAvatarButton();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final authState = ref.watch(authStateProvider).asData?.value;
    final user = authState is Authenticated ? authState.user : null;
    final personalInfo = ref
        .watch(myPortfolioHomeProvider)
        .asData
        ?.value
        .personalInfo;
    final linkedName = personalInfo?.fullName.trim() ?? '';
    final accountName = user?.fullName.trim() ?? '';
    final displayName = linkedName.isNotEmpty
        ? linkedName
        : accountName.isNotEmpty
        ? accountName
        : 'Student Account';

    return AppAvatarMenuButton(
      avatar: StudentAvatar(
        fullName: displayName,
        photoUrl: personalInfo?.photoUrl,
        size: 40,
      ),
      actions: [
        AppAvatarMenuAction(
          icon: Icons.person_pin_outlined,
          label: 'My Portfolio',
          onSelected: () async => context.go(Routes.studentPortfolio),
        ),
        AppAvatarMenuAction(
          icon: Icons.manage_accounts_outlined,
          label: 'Account Settings',
          onSelected: () async => context.go(Routes.studentSettings),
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
              debugPrint('Student chrome logout error: $error');
            }
          },
        ),
      ],
    );
  }
}
