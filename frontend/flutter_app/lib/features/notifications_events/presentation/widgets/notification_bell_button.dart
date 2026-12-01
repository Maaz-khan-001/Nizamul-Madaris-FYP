import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../theme/app_theme_tokens.dart';
import '../providers/notification_event_providers.dart';

class NotificationBellButton extends ConsumerWidget {
  const NotificationBellButton({
    super.key,
    required this.route,
    this.onPressed,
    this.foregroundColor = AppColors.textSecondary,
  });

  final String route;
  final VoidCallback? onPressed;
  final Color foregroundColor;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final unreadCount = ref.watch(notificationUnreadCountProvider).value ?? 0;
    final badgeLabel = unreadCount > 99 ? '99+' : '$unreadCount';

    return Semantics(
      button: true,
      label: unreadCount == 0
          ? 'Notifications, no unread notifications'
          : 'Notifications, $unreadCount unread',
      child: SizedBox.square(
        dimension: AppDimensions.touchTargetMin,
        child: IconButton(
          padding: EdgeInsets.zero,
          tooltip: unreadCount == 0
              ? 'Notifications'
              : 'Notifications ($unreadCount unread)',
          onPressed: onPressed ?? () => context.go(route),
          icon: Stack(
            clipBehavior: Clip.none,
            alignment: Alignment.center,
            children: [
              Icon(
                unreadCount > 0
                    ? Icons.notifications_rounded
                    : Icons.notifications_none_rounded,
                size: 24,
                color: foregroundColor,
              ),
              if (unreadCount > 0)
                Positioned(
                  top: -7,
                  right: -10,
                  child: Container(
                    constraints: const BoxConstraints(
                      minWidth: 18,
                      minHeight: 18,
                    ),
                    padding: const EdgeInsets.symmetric(horizontal: 4),
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: AppColors.error,
                      borderRadius: BorderRadius.circular(AppRadius.pill),
                      border: Border.all(
                        color: AppColors.surfaceDefault,
                        width: 1.5,
                      ),
                    ),
                    child: Text(
                      badgeLabel,
                      style: AppTypography.caption.copyWith(
                        color: AppColors.textInverse,
                        fontSize: 9,
                        height: 1,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
