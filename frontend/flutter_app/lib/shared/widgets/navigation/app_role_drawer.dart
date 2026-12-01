import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../theme/app_theme_tokens.dart';
import '../../providers/drawer_navigation_state_provider.dart';
import '../ui/feedback.dart';
import '../ui/bilingual_label.dart';

class AppDrawerItem {
  const AppDrawerItem({
    required this.icon,
    required this.labelEn,
    required this.labelUr,
    this.path,
    this.destructive = false,
  });

  final IconData icon;
  final String labelEn;
  final String labelUr;
  final String? path;
  final bool destructive;
}

class AppRoleDrawer extends StatelessWidget {
  const AppRoleDrawer({
    required this.header,
    required this.sectionKeys,
    required this.navigationState,
    required this.scrollController,
    required this.onToggleAll,
    required this.onToggleSection,
    required this.onLogout,
    required this.sections,
    this.workspaceSwitch,
    super.key,
  });

  final Widget header;
  final List<String> sectionKeys;
  final DrawerNavigationState navigationState;
  final ScrollController scrollController;
  final ValueChanged<bool> onToggleAll;
  final void Function(String key, bool expanded) onToggleSection;
  final VoidCallback onLogout;
  final List<Widget> sections;
  final Widget? workspaceSwitch;

  @override
  Widget build(BuildContext context) {
    final allExpanded = sectionKeys.every(navigationState.isExpanded);
    final shortViewport = MediaQuery.sizeOf(context).height < 400;
    return Drawer(
      backgroundColor: AppColors.background,
      elevation: 0,
      child: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            header,
            const Divider(height: 1, color: AppColors.borderDefault),
            ?workspaceSwitch,
            Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.s4,
                vertical: AppSpacing.s2,
              ),
              child: Align(
                alignment: Alignment.centerRight,
                child: OutlinedButton.icon(
                  onPressed: () => onToggleAll(!allExpanded),
                  icon: Icon(
                    allExpanded
                        ? Icons.unfold_less_rounded
                        : Icons.unfold_more_rounded,
                    size: 16,
                    color: AppColors.primary,
                  ),
                  label: Text(
                    allExpanded ? 'Collapse All' : 'Expand All',
                    style: AppTypography.caption.copyWith(
                      color: AppColors.primary,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  style: OutlinedButton.styleFrom(
                    side: const BorderSide(
                      color: AppColors.primarySubtleBorder,
                    ),
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.s3,
                      vertical: AppSpacing.s1,
                    ),
                    minimumSize: Size.zero,
                    tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(AppRadius.pill),
                    ),
                  ),
                ),
              ),
            ),
            Expanded(
              child: SingleChildScrollView(
                controller: scrollController,
                child: Column(children: sections),
              ),
            ),
            const Divider(height: 1, color: AppColors.borderDefault),
            Padding(
              padding: EdgeInsets.fromLTRB(
                AppSpacing.s4,
                shortViewport ? AppSpacing.s1 : AppSpacing.s3,
                AppSpacing.s4,
                shortViewport ? AppSpacing.s1 : AppSpacing.s4,
              ),
              child: OutlinedButton.icon(
                onPressed: onLogout,
                icon: const Icon(Icons.logout_rounded, size: 18),
                label: const Text('LOG OUT'),
                style: OutlinedButton.styleFrom(
                  foregroundColor: AppColors.error,
                  side: const BorderSide(color: AppColors.error, width: 1.5),
                  minimumSize: const Size.fromHeight(
                    AppDimensions.buttonHeightDefault,
                  ),
                  textStyle: AppTypography.buttonText.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(AppRadius.lg),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class AppDrawerSectionData {
  const AppDrawerSectionData({
    required this.titleEn,
    required this.titleUr,
    required this.items,
  });

  final String titleEn;
  final String titleUr;
  final List<AppDrawerItem> items;
}

class AppDrawerSection extends StatelessWidget {
  const AppDrawerSection({
    required this.data,
    required this.expanded,
    required this.onToggle,
    super.key,
  });

  final AppDrawerSectionData data;
  final bool expanded;
  final ValueChanged<bool> onToggle;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.s4,
        0,
        AppSpacing.s4,
        AppSpacing.s3,
      ),
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: AppColors.surfaceDefault,
          borderRadius: BorderRadius.circular(AppRadius.lg),
          border: Border.all(
            color: expanded
                ? AppColors.primarySubtleBorder
                : AppColors.borderStrong,
          ),
          boxShadow: const [
            BoxShadow(
              color: Color(0x14161B1A),
              blurRadius: 8,
              offset: Offset(0, 2),
            ),
          ],
        ),
        child: Material(
          color: Colors.transparent,
          borderRadius: BorderRadius.circular(AppRadius.lg),
          clipBehavior: Clip.antiAlias,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              InkWell(
                onTap: () => onToggle(!expanded),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  decoration: BoxDecoration(
                    color: AppColors.background,
                    border: Border(
                      left: BorderSide(
                        color: expanded
                            ? AppColors.primary
                            : Colors.transparent,
                        width: 4,
                      ),
                      bottom: BorderSide(
                        color: expanded
                            ? AppColors.borderDefault
                            : Colors.transparent,
                      ),
                    ),
                  ),
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.s4,
                    vertical: AppSpacing.s3,
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: BilingualLabel(
                          english: data.titleEn,
                          urdu: data.titleUr,
                          maxEnglishLines: 2,
                          maxUrduLines: 2,
                          gap: AppSpacing.s2,
                          englishStyle: AppTypography.caption.copyWith(
                            color: expanded
                                ? AppColors.primary
                                : AppColors.textPrimary,
                            fontWeight: FontWeight.w700,
                            letterSpacing: 0.5,
                          ),
                          urduStyle: AppTypography.urduBody.copyWith(
                            color: expanded
                                ? AppColors.primary
                                : AppColors.textPrimary,
                            fontSize: 15,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                      const SizedBox(width: AppSpacing.s1),
                      AnimatedRotation(
                        turns: expanded ? 0.25 : 0,
                        duration: const Duration(milliseconds: 200),
                        child: Icon(
                          Icons.chevron_right_rounded,
                          size: 20,
                          color: expanded
                              ? AppColors.primary
                              : AppColors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              AnimatedCrossFade(
                firstChild: const SizedBox.shrink(),
                secondChild: ColoredBox(
                  color: AppColors.primarySubtle.withValues(alpha: 0.35),
                  child: Column(
                    children: [
                      for (
                        var index = 0;
                        index < data.items.length;
                        index++
                      ) ...[
                        AppDrawerTile(item: data.items[index]),
                        if (index < data.items.length - 1)
                          const Divider(
                            height: 1,
                            indent: AppSpacing.s4,
                            endIndent: AppSpacing.s4,
                            color: AppColors.borderDefault,
                          ),
                      ],
                    ],
                  ),
                ),
                crossFadeState: expanded
                    ? CrossFadeState.showSecond
                    : CrossFadeState.showFirst,
                duration: const Duration(milliseconds: 200),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class AppDrawerTile extends StatelessWidget {
  const AppDrawerTile({required this.item, super.key});

  final AppDrawerItem item;

  @override
  Widget build(BuildContext context) {
    final location = GoRouterState.of(context).matchedLocation;
    final selected = item.path != null && location.startsWith(item.path!);
    final enabled = item.path != null;
    final labelColor = item.destructive
        ? AppColors.error
        : selected
        ? AppColors.primary
        : enabled
        ? AppColors.textPrimary
        : AppColors.textSecondary;

    return Material(
      color: selected ? AppColors.primarySubtle : Colors.transparent,
      child: InkWell(
        onTap: () {
          final scaffold = Scaffold.maybeOf(context);
          if (scaffold?.isDrawerOpen ?? false) scaffold?.closeDrawer();
          if (!enabled) {
            AppToast.show(
              context,
              'یہ فیچر جلد دستیاب ہوگا',
              type: ToastType.neutral,
            );
            return;
          }
          context.go(item.path!);
        },
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.s4,
            vertical: AppSpacing.s4,
          ),
          child: Row(
            children: [
              Icon(
                item.icon,
                size: 22,
                color: item.destructive
                    ? AppColors.error
                    : enabled
                    ? AppColors.primary
                    : AppColors.textTertiary,
              ),
              const SizedBox(width: AppSpacing.s3),
              Expanded(
                child: BilingualLabel(
                  english: item.labelEn,
                  urdu: item.labelUr,
                  maxEnglishLines: 2,
                  maxUrduLines: 2,
                  gap: AppSpacing.s2,
                  englishStyle: AppTypography.body.copyWith(
                    color: labelColor,
                    fontWeight: FontWeight.w600,
                  ),
                  urduStyle: AppTypography.urduBody.copyWith(
                    color: labelColor,
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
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
