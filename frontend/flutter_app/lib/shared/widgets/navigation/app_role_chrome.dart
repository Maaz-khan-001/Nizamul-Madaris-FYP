import 'package:flutter/material.dart';

import '../../../theme/app_theme_tokens.dart';

class AppBelowChrome extends StatelessWidget {
  const AppBelowChrome({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return MediaQuery.removePadding(
      context: context,
      removeTop: true,
      child: child,
    );
  }
}

class AppRoleChrome extends StatelessWidget {
  const AppRoleChrome({
    required this.notificationButton,
    required this.avatarButton,
    super.key,
  });

  final Widget notificationButton;
  final Widget avatarButton;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.background,
      elevation: 0,
      child: Container(
        decoration: const BoxDecoration(
          color: AppColors.background,
          border: Border(bottom: BorderSide(color: AppColors.borderDefault)),
          boxShadow: [
            BoxShadow(
              color: Color(0x0D161B1A),
              blurRadius: 8,
              offset: Offset(0, 2),
            ),
          ],
        ),
        child: SafeArea(
          bottom: false,
          child: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.s4,
              vertical: AppSpacing.s3,
            ),
            child: Row(
              children: [
                SizedBox(
                  width: AppDimensions.touchTargetMin,
                  height: AppDimensions.touchTargetMin,
                  child: IconButton(
                    padding: EdgeInsets.zero,
                    visualDensity: VisualDensity.compact,
                    tooltip: 'Menu',
                    onPressed: () => Scaffold.of(context).openDrawer(),
                    icon: const Icon(
                      Icons.menu_rounded,
                      size: 24,
                      color: AppColors.textPrimary,
                    ),
                  ),
                ),
                const Spacer(),
                notificationButton,
                const SizedBox(width: AppSpacing.s3),
                avatarButton,
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class AppAvatarMenuAction {
  const AppAvatarMenuAction({
    required this.icon,
    required this.label,
    required this.onSelected,
    this.destructive = false,
  });

  final IconData icon;
  final String label;
  final Future<void> Function() onSelected;
  final bool destructive;
}

class AppAvatarMenuButton extends StatelessWidget {
  const AppAvatarMenuButton({
    required this.avatar,
    required this.actions,
    super.key,
  });

  final Widget avatar;
  final List<AppAvatarMenuAction> actions;

  @override
  Widget build(BuildContext context) {
    return PopupMenuButton<int>(
      offset: const Offset(0, 44),
      tooltip: 'Account menu',
      padding: EdgeInsets.zero,
      constraints: const BoxConstraints(minWidth: 236),
      color: AppColors.surfaceDefault,
      elevation: 12,
      menuPadding: const EdgeInsets.symmetric(vertical: AppSpacing.s2),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppRadius.xl),
      ),
      onSelected: (index) => actions[index].onSelected(),
      itemBuilder: (context) {
        final items = <PopupMenuEntry<int>>[];
        for (var index = 0; index < actions.length; index++) {
          if (index == actions.length - 1 && actions[index].destructive) {
            items.add(const PopupMenuDivider(height: AppSpacing.s2));
          }
          final action = actions[index];
          items.add(
            PopupMenuItem<int>(
              height: 52,
              value: index,
              child: AppAvatarMenuItem(
                icon: action.icon,
                label: action.label,
                destructive: action.destructive,
              ),
            ),
          );
        }
        return items;
      },
      child: avatar,
    );
  }
}

class AppAvatarMenuItem extends StatelessWidget {
  const AppAvatarMenuItem({
    required this.icon,
    required this.label,
    this.destructive = false,
    super.key,
  });

  final IconData icon;
  final String label;
  final bool destructive;

  @override
  Widget build(BuildContext context) {
    final color = destructive ? AppColors.error : AppColors.textPrimary;
    return Row(
      children: [
        Container(
          width: 32,
          height: 32,
          decoration: BoxDecoration(
            color: destructive
                ? AppColors.errorSubtle
                : AppColors.primarySubtle,
            borderRadius: BorderRadius.circular(AppRadius.sm),
          ),
          child: Icon(icon, size: 18, color: color),
        ),
        const SizedBox(width: AppSpacing.s3),
        Text(
          label,
          style: AppTypography.bodySmall.copyWith(
            color: color,
            fontWeight: FontWeight.w700,
          ),
        ),
      ],
    );
  }
}
