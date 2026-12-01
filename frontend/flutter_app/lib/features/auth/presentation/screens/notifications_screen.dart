import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/route_guards.dart';
import '../../../../features/settings/presentation/reauth_flow.dart';
import '../../../../shared/widgets/ui/ui.dart';
import '../../../../theme/app_theme_tokens.dart';
import '../providers/auth_notifier.dart';

class NotificationsScreen extends ConsumerWidget {
  const NotificationsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final auth = ref.watch(authStateProvider).asData?.value;
    final prefsAsync = ref.watch(notificationPreferencesProvider);
    final items = _itemsFor(auth);

    return Scaffold(
      backgroundColor: AppColors.surfaceCanvas,
      appBar: AppBar(
        title: Text('Notifications', style: AppTypography.h3),
        actions: [
          IconButton(
            tooltip: 'Refresh',
            icon: const Icon(Icons.refresh_rounded),
            onPressed: () {
              ref.invalidate(authStateProvider);
              ref.invalidate(notificationPreferencesProvider);
            },
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: () async {
          ref.invalidate(authStateProvider);
          ref.invalidate(notificationPreferencesProvider);
        },
        child: ListView(
          padding: const EdgeInsets.all(AppSpacing.s6),
          children: [
            _PreferenceSummary(prefsAsync: prefsAsync),
            const SizedBox(height: AppSpacing.s5),
            Text('Account alerts', style: AppTypography.h4),
            const SizedBox(height: AppSpacing.s3),
            if (items.isEmpty)
              const AppEmptyState(
                title: 'No account notifications',
                subtitle:
                    'Registration, approval, session, and payment alerts will appear here when they apply.',
                icon: Icons.notifications_none_rounded,
              )
            else
              ...items.map(
                (item) => Padding(
                  padding: const EdgeInsets.only(bottom: AppSpacing.s3),
                  child: _NotificationCard(item: item),
                ),
              ),
            const SizedBox(height: AppSpacing.s5),
            AppOutlineButton(
              label: 'Notification Settings',
              icon: const Icon(Icons.tune_rounded, size: 18),
              onPressed: () => context.go(Routes.tenantSettings),
            ),
          ],
        ),
      ),
    );
  }

  List<_AccountNotification> _itemsFor(AuthState? auth) {
    return [];
  }
}

class _PreferenceSummary extends StatelessWidget {
  const _PreferenceSummary({required this.prefsAsync});

  final AsyncValue prefsAsync;

  @override
  Widget build(BuildContext context) {
    return prefsAsync.when(
      loading: () =>
          const AppCard(child: LinearProgressIndicator(minHeight: 2)),
      error: (_, _) => const AppCard(
        child: Text('Notification preferences could not be loaded.'),
      ),
      data: (prefs) {
        final enabled = prefs.masterEnabled == true;
        return AppCard(
          child: Row(
            children: [
              Icon(
                enabled
                    ? Icons.notifications_active_outlined
                    : Icons.notifications_off_outlined,
                color: enabled ? AppColors.success : AppColors.textTertiary,
              ),
              const SizedBox(width: AppSpacing.s3),
              Expanded(
                child: Text(
                  enabled
                      ? 'Notifications are enabled. Critical account and registration alerts always remain active.'
                      : 'Optional notifications are paused. Critical account and registration alerts still remain active.',
                  style: AppTypography.bodySmall.copyWith(
                    color: AppColors.textSecondary,
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _NotificationCard extends StatelessWidget {
  const _NotificationCard({required this.item});

  final _AccountNotification item;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      padding: const EdgeInsets.all(AppSpacing.s4),
      child: InkWell(
        borderRadius: BorderRadius.circular(AppRadius.md),
        onTap: item.route != null ? () => context.push(item.route!) : null,
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 42,
              height: 42,
              decoration: BoxDecoration(
                color: item.color.withValues(alpha: 0.12),
                shape: BoxShape.circle,
              ),
              child: Icon(item.icon, color: item.color, size: 22),
            ),
            const SizedBox(width: AppSpacing.s3),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(item.title, style: AppTypography.h5),
                      ),
                      AppStatusBadge(label: item.badge, type: item.badgeType),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.s2),
                  Text(
                    item.body,
                    style: AppTypography.bodySmall.copyWith(
                      color: AppColors.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
            if (item.route != null) ...[
              const SizedBox(width: AppSpacing.s2),
              Icon(
                Icons.chevron_right_rounded,
                size: 20,
                color: AppColors.textSecondary.withValues(alpha: 0.6),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _AccountNotification {
  const _AccountNotification({
    required this.title,
    required this.body,
    required this.icon,
    required this.color,
    required this.badge,
  }) : route = null;

  final String title;
  final String body;
  final IconData icon;
  final Color color;
  final String badge;
  final String? route;

  BadgeType get badgeType {
    return switch (badge) {
      'Approved' => BadgeType.success,
      'Rejected' || 'Frozen' || 'Suspended' => BadgeType.error,
      'Changes Requested' ||
      'Grace Period' ||
      'Action needed' => BadgeType.warning,
      'Draft' || 'Inactive' => BadgeType.inactive,
      _ => BadgeType.info,
    };
  }
}
