import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/config/env_config.dart';
import '../../../../models/platform_models.dart';
import '../../../../shared/widgets/ui/ui.dart';
import '../../../../theme/app_theme_tokens.dart';
import 'auth_bilingual_widgets.dart';
import 'google_logo_icon.dart';

bool isStudentGoogleOAuthAvailable(AsyncValue<FeatureFlags> flagsAsync) {
  final flags = flagsAsync.asData?.value;
  if (flags?.googleOAuthEnabled == true) return true;
  if (flagsAsync.isLoading && EnvConfig.isDevelopment) return true;
  return _googleClientIdConfigured;
}

bool get _googleClientIdConfigured {
  final id = EnvConfig.googleServerClientId;
  return id.isNotEmpty && !id.contains('REPLACE');
}

class AuthGoogleSignInSection extends StatelessWidget {
  const AuthGoogleSignInSection({
    super.key,
    required this.visible,
    required this.loading,
    required this.disabled,
    required this.onPressed,
  });

  final bool visible;
  final bool loading;
  final bool disabled;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    if (!visible) return const SizedBox.shrink();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SizedBox(height: AppSpacing.s6),
        const _OrDivider(),
        const SizedBox(height: AppSpacing.s6),
        AppSecondaryButton(
          label: 'Continue with Google',
          onPressed: disabled ? null : onPressed,
          icon: loading
              ? const SizedBox(
                  width: 20,
                  height: 20,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              : const GoogleLogoIcon(size: 20),
        ),
      ],
    );
  }
}

class _OrDivider extends StatelessWidget {
  const _OrDivider();

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        const Expanded(child: Divider(color: AppColors.borderDefault)),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.s3),
          child: Container(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.s2,
              vertical: AppSpacing.s1,
            ),
            decoration: BoxDecoration(
              color: AppColors.background,
              borderRadius: BorderRadius.circular(AppRadius.pill),
            ),
            child: BilingualRow(
              english: 'or',
              urdu: 'یا',
              compact: true,
              englishStyle: AppTypography.caption.copyWith(
                color: AppColors.textSecondary,
              ),
              urduStyle: AppTypography.caption.copyWith(
                fontFamily: AppTypography.fontUrdu,
                color: AppColors.textSecondary,
              ),
            ),
          ),
        ),
        const Expanded(child: Divider(color: AppColors.borderDefault)),
      ],
    );
  }
}
