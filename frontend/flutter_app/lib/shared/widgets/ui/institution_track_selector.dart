import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../features/tenant/presentation/providers/tenant_notifier.dart';
import '../../../providers/platform_providers.dart';
import '../../../theme/app_theme_tokens.dart';

final isHybridInstitutionProvider = Provider<bool>((ref) {
  final profile = ref.watch(tenantProfileProvider).asData?.value;
  return profile?.isHybrid ?? ref.watch(rbacProvider).isHybridTenant;
});

class InstitutionTrackSelector extends ConsumerWidget {
  const InstitutionTrackSelector({
    required this.value,
    required this.onChanged,
    this.includeAll = false,
    this.enabled = true,
    this.visibleOverride,
    super.key,
  });

  final String value;
  final ValueChanged<String> onChanged;

  final bool includeAll;
  final bool enabled;

  final bool? visibleOverride;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final visible = visibleOverride ?? ref.watch(isHybridInstitutionProvider);
    if (visible != true) return const SizedBox.shrink();
    final options = <(String, String, IconData)>[
      ('madrasa', 'Madrasa (مدرسہ)', Icons.auto_stories_outlined),
      ('school', 'School (اسکول)', Icons.school_outlined),
      if (includeAll) ('all', 'Combined (مشترکہ)', Icons.layers_outlined),
    ];
    return Row(
      children: [
        for (var i = 0; i < options.length; i++) ...[
          if (i > 0) const SizedBox(width: AppSpacing.s3),
          Expanded(
            child: _TrackTab(
              title: options[i].$2,
              icon: options[i].$3,
              selected: value == options[i].$1,
              enabled: enabled,
              onTap: () => onChanged(options[i].$1),
            ),
          ),
        ],
      ],
    );
  }
}

class _TrackTab extends StatelessWidget {
  const _TrackTab({
    required this.title,
    required this.icon,
    required this.selected,
    required this.enabled,
    required this.onTap,
  });

  final String title;
  final IconData icon;
  final bool selected;
  final bool enabled;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: enabled ? onTap : null,
      borderRadius: BorderRadius.circular(AppRadius.md),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.symmetric(
          vertical: AppSpacing.s3,
          horizontal: AppSpacing.s3,
        ),
        decoration: BoxDecoration(
          color: selected
              ? AppColors.primary.withValues(alpha: 0.12)
              : AppColors.surfaceSunken,
          borderRadius: BorderRadius.circular(AppRadius.md),
          border: Border.all(
            color: selected ? AppColors.primary : AppColors.borderDefault,
            width: selected ? 1.5 : 1.0,
          ),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              icon,
              size: 20,
              color: selected ? AppColors.primary : AppColors.textSecondary,
            ),
            const SizedBox(width: AppSpacing.s2),
            Flexible(
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  title,
                  maxLines: 1,
                  style: AppTypography.bodySmall.copyWith(
                    fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                    color: selected ? AppColors.primary : AppColors.textPrimary,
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
