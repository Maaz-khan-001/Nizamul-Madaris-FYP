import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../features/auth/presentation/providers/auth_notifier.dart';
import '../../../../providers/panel_context_provider.dart';
import '../../../../theme/app_theme_tokens.dart';

class PanelToggleControl extends ConsumerStatefulWidget {
  const PanelToggleControl({
    super.key,
    this.compact = false,
    this.iconOnly = false,
  });

  final bool compact;

  final bool iconOnly;

  @override
  ConsumerState<PanelToggleControl> createState() => _PanelToggleControlState();
}

class _PanelToggleControlState extends ConsumerState<PanelToggleControl> {
  bool _busy = false;

  Future<void> _selectPrimary(bool primarySelected) async {}

  @override
  Widget build(BuildContext context) {
    final mode = ref.watch(panelModeProvider);
    final primary = ref.watch(primaryPanelModeProvider);
    final auth = ref.watch(authStateProvider).asData?.value;
    final user = auth is Authenticated ? auth.user : null;
    final canToggle =
        user != null &&
        user.status == 'active' &&
        (user.isInstitutionRep ||
            user.isTeacher ||
            (user.isStudentPublic && user.tenantId != null));

    if (!canToggle) return const SizedBox.shrink();

    final primaryLabel = primary == AppPanelMode.teacher
        ? 'Teacher View'
        : 'Tenant View';
    const publicLabel = 'Public View';
    final isPrimary = mode != AppPanelMode.public;
    final badgeCount = ref.watch(inactivePanelBadgeCountProvider);
    final height = widget.compact ? 36.0 : 40.0;

    return IgnorePointer(
      ignoring: _busy,
      child: Opacity(
        opacity: _busy ? 0.6 : 1,
        child: Container(
          height: height,
          padding: const EdgeInsets.all(2),
          decoration: BoxDecoration(
            color: AppColors.surfaceSunken,
            borderRadius: BorderRadius.circular(AppRadius.md),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              _segment(
                label: primaryLabel,
                icon: Icons.business_outlined,
                selected: isPrimary,
                badgeCount: !isPrimary ? badgeCount : 0,
                onTap: () => _selectPrimary(true),
              ),
              _segment(
                label: publicLabel,
                icon: Icons.public_outlined,
                selected: !isPrimary,
                badgeCount: isPrimary ? badgeCount : 0,
                onTap: () => _selectPrimary(false),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _segment({
    required String label,
    required IconData icon,
    required bool selected,
    required int badgeCount,
    required VoidCallback onTap,
  }) {
    return Stack(
      clipBehavior: Clip.none,
      children: [
        Material(
          color: selected ? AppColors.primary : Colors.transparent,
          borderRadius: BorderRadius.circular(AppRadius.md),
          child: InkWell(
            onTap: onTap,
            borderRadius: BorderRadius.circular(AppRadius.md),
            child: Padding(
              padding: EdgeInsets.symmetric(
                horizontal: widget.iconOnly
                    ? AppSpacing.s2
                    : (widget.compact ? AppSpacing.s2 : AppSpacing.s3),
                vertical: AppSpacing.s2,
              ),
              child: widget.iconOnly
                  ? Icon(
                      icon,
                      size: 18,
                      color: selected
                          ? AppColors.textInverse
                          : AppColors.textSecondary,
                    )
                  : Text(
                      label,
                      style: AppTypography.caption.copyWith(
                        color: selected
                            ? AppColors.textInverse
                            : AppColors.textSecondary,
                        fontWeight: FontWeight.w600,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
            ),
          ),
        ),
        if (badgeCount > 0)
          Positioned(
            top: -2,
            right: -2,
            child: Container(
              width: 16,
              height: 16,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: AppColors.error,
                borderRadius: BorderRadius.circular(AppRadius.md),
              ),
              child: Text(
                badgeCount > 9 ? '9+' : '$badgeCount',
                style: AppTypography.caption.copyWith(
                  color: AppColors.textInverse,
                  fontSize: 10,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ),
      ],
    );
  }
}
