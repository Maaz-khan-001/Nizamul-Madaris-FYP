import 'package:flutter/material.dart';
import '../../../theme/app_theme_tokens.dart';
import '../ui/buttons.dart';

class NotificationItem {
  const NotificationItem({
    required this.id,
    required this.icon,
    required this.title,
    required this.timestamp,
    this.iconColor = AppColors.primary,
    this.isRead = false,
  });

  final String id;
  final IconData icon;
  final Color iconColor;
  final String title;
  final String timestamp;
  final bool isRead;
}

class AppNotificationList extends StatelessWidget {
  const AppNotificationList({
    super.key,
    required this.notifications,
    this.onTap,
    this.onMarkAllRead,
    this.isLoading = false,
  });

  final List<NotificationItem> notifications;
  final ValueChanged<NotificationItem>? onTap;
  final VoidCallback? onMarkAllRead;
  final bool isLoading;

  int get _unreadCount => notifications.where((n) => !n.isRead).length;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.s4,
            AppSpacing.s4,
            AppSpacing.s4,
            AppSpacing.s2,
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  Text('Notifications', style: AppTypography.h5),
                  if (_unreadCount > 0) ...[
                    const SizedBox(width: AppSpacing.s2),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppSpacing.s2,
                        vertical: 2,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.error,
                        borderRadius: BorderRadius.circular(AppRadius.pill),
                      ),
                      child: Text(
                        '$_unreadCount',
                        style: AppTypography.caption.copyWith(
                          color: AppColors.textInverse,
                        ),
                      ),
                    ),
                  ],
                ],
              ),
              if (_unreadCount > 0)
                AppTextButton(
                  label: 'Mark all as read',
                  onPressed: onMarkAllRead,
                ),
            ],
          ),
        ),
        const Divider(height: 1, color: AppColors.borderDefault),

        Expanded(
          child: isLoading
              ? const Center(
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: AppColors.primary,
                  ),
                )
              : notifications.isEmpty
              ? const Center(
                  child: Text('No notifications', style: AppTypography.body),
                )
              : ListView.separated(
                  itemCount: notifications.length,
                  separatorBuilder: (context, index) => const Divider(
                    height: 1,
                    color: AppColors.borderDefault,
                    indent: AppSpacing.s4,
                    endIndent: AppSpacing.s4,
                  ),
                  itemBuilder: (_, i) =>
                      _NotificationTile(item: notifications[i], onTap: onTap),
                ),
        ),
      ],
    );
  }
}

class _NotificationTile extends StatelessWidget {
  const _NotificationTile({required this.item, this.onTap});

  final NotificationItem item;
  final ValueChanged<NotificationItem>? onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: () => onTap?.call(item),
      child: Container(
        color: item.isRead
            ? AppColors.surfaceDefault
            : AppColors.primarySubtle.withValues(alpha: 0.4),
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.s4,
          vertical: AppSpacing.s4,
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: item.iconColor.withValues(alpha: 0.1),
                shape: BoxShape.circle,
              ),
              child: Icon(item.icon, size: 20, color: item.iconColor),
            ),
            const SizedBox(width: AppSpacing.s3),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    item.title,
                    style: AppTypography.body.copyWith(
                      fontWeight: item.isRead
                          ? FontWeight.w400
                          : FontWeight.w500,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.s1),
                  Text(
                    item.timestamp,
                    style: AppTypography.caption.copyWith(
                      color: AppColors.textTertiary,
                    ),
                  ),
                ],
              ),
            ),

            if (!item.isRead)
              Padding(
                padding: const EdgeInsets.only(top: AppSpacing.s1),
                child: Container(
                  width: 8,
                  height: 8,
                  decoration: const BoxDecoration(
                    color: AppColors.primary,
                    shape: BoxShape.circle,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
