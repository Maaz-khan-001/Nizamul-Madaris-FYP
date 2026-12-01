import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/enums/track_type.dart';
import '../../../../providers/track_type_provider.dart';
import '../../../../theme/app_theme_tokens.dart';

class TrackTypeSelector extends ConsumerWidget {
  const TrackTypeSelector({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final active = ref.watch(activeTrackTypeProvider);
    if (active == null) return const SizedBox.shrink();

    return Container(
      height: AppDimensions.buttonHeightSmall,
      padding: const EdgeInsets.all(2),
      decoration: BoxDecoration(
        color: AppColors.surfaceSunken,
        borderRadius: BorderRadius.circular(AppRadius.md),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          _segment(
            label: 'Madrasa',
            selected: active == TrackType.madrasa,
            onTap: () => ref
                .read(activeTrackTypeProvider.notifier)
                .setTrack(TrackType.madrasa),
          ),
          _segment(
            label: 'School',
            selected: active == TrackType.school,
            onTap: () => ref
                .read(activeTrackTypeProvider.notifier)
                .setTrack(TrackType.school),
          ),
        ],
      ),
    );
  }

  Widget _segment({
    required String label,
    required bool selected,
    required VoidCallback onTap,
  }) {
    return Material(
      color: selected ? AppColors.primary : Colors.transparent,
      borderRadius: BorderRadius.circular(AppRadius.md),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppRadius.md),
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.s4,
            vertical: AppSpacing.s2,
          ),
          child: Text(
            label,
            style: AppTypography.caption.copyWith(
              color: selected ? AppColors.textInverse : AppColors.textSecondary,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ),
    );
  }
}
