import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../providers/panel_context_provider.dart';
import '../../../../theme/app_theme_tokens.dart';

class PublicPanelBanner extends ConsumerWidget {
  const PublicPanelBanner({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final primary = ref.watch(primaryPanelModeProvider);
    final backLabel = primary == AppPanelMode.teacher
        ? 'Teacher panel'
        : 'Tenant panel';

    return Material(
      color: AppColors.infoSubtle,
      child: InkWell(
        onTap: () => ref.read(panelModeProvider.notifier).togglePublicPreview(),
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.s4,
            vertical: AppSpacing.s3,
          ),
          child: Row(
            children: [
              const Icon(
                Icons.visibility_outlined,
                size: 16,
                color: AppColors.info,
              ),
              const SizedBox(width: AppSpacing.s2),
              Expanded(
                child: Text(
                  'Viewing as Student/Public. Tap to switch back to $backLabel.',
                  style: AppTypography.caption.copyWith(color: AppColors.info),
                ),
              ),
              const Icon(Icons.chevron_right_rounded, color: AppColors.info),
            ],
          ),
        ),
      ),
    );
  }
}
