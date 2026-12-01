import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/route_guards.dart';
import '../../../../features/auth/presentation/providers/auth_notifier.dart';
import '../../../../features/notifications_events/presentation/widgets/notification_bell_button.dart';
import '../../../../shared/widgets/navigation/app_role_chrome.dart';
import '../providers/teacher_providers.dart';
import 'teacher_avatar.dart';

class TeacherChrome extends ConsumerWidget {
  const TeacherChrome({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final profile = ref.watch(teacherProfileProvider).asData?.value;
    return AppRoleChrome(
      notificationButton: const NotificationBellButton(
        route: Routes.teacherNotifications,
      ),
      avatarButton: TeacherAvatarButton(
        avatar: TeacherAvatar(profile: profile, size: 40),
      ),
    );
  }
}

class TeacherAvatarButton extends ConsumerWidget {
  const TeacherAvatarButton({this.avatar, super.key});

  final Widget? avatar;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final profile = ref.watch(teacherProfileProvider).asData?.value;
    return AppAvatarMenuButton(
      avatar: avatar ?? TeacherAvatar(profile: profile, size: 40),
      actions: [
        AppAvatarMenuAction(
          icon: Icons.person_outline_rounded,
          label: 'Profile',
          onSelected: () async => context.go(Routes.teacherProfile),
        ),
        AppAvatarMenuAction(
          icon: Icons.manage_accounts_outlined,
          label: 'Account Settings',
          onSelected: () async => context.go(Routes.teacherSettings),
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
              debugPrint('Teacher chrome logout error: $error');
            }
          },
        ),
      ],
    );
  }
}
