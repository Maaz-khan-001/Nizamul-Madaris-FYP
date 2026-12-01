import 'package:flutter/material.dart';
import '../../../theme/app_theme_tokens.dart';

class AppPrimaryButton extends StatelessWidget {
  const AppPrimaryButton({
    super.key,
    required this.label,
    this.urduLabel,
    this.onPressed,
    this.isLoading = false,
    this.isSmall = false,
    this.icon,
  });

  final String label;
  @Deprecated('Buttons are English only; this is ignored.')
  final String? urduLabel;
  final VoidCallback? onPressed;
  final bool isLoading;
  final bool isSmall;
  final Widget? icon;

  @override
  Widget build(BuildContext context) {
    final height = isSmall
        ? AppDimensions.buttonHeightSmall
        : AppDimensions.buttonHeightDefault;

    return ConstrainedBox(
      constraints: BoxConstraints(minHeight: height),
      child: ElevatedButton(
        onPressed: isLoading ? null : onPressed,
        style:
            ElevatedButton.styleFrom(
              backgroundColor: AppColors.primary,
              foregroundColor: AppColors.textInverse,
              disabledBackgroundColor: AppColors.disabledBg,
              disabledForegroundColor: AppColors.disabledText,
              minimumSize: Size(0, height),
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.s6),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(AppRadius.lg),
              ),
              elevation: 0,
            ).copyWith(
              overlayColor: WidgetStateProperty.resolveWith((states) {
                if (states.contains(WidgetState.pressed)) {
                  return AppColors.primaryPressed.withValues(alpha: 0.2);
                }
                if (states.contains(WidgetState.hovered)) {
                  return AppColors.primaryHover.withValues(alpha: 0.2);
                }
                return null;
              }),
            ),
        child: isLoading
            ? const SizedBox(
                width: 20,
                height: 20,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  color: AppColors.textInverse,
                ),
              )
            : _buttonChild(icon: icon, label: label, urduLabel: urduLabel),
      ),
    );
  }
}

class AppSecondaryButton extends StatelessWidget {
  const AppSecondaryButton({
    super.key,
    required this.label,
    this.urduLabel,
    this.onPressed,
    this.isSmall = false,
    this.icon,
  });

  final String label;
  @Deprecated('Buttons are English only; this is ignored.')
  final String? urduLabel;
  final VoidCallback? onPressed;
  final bool isSmall;
  final Widget? icon;

  @override
  Widget build(BuildContext context) {
    final height = isSmall
        ? AppDimensions.buttonHeightSmall
        : AppDimensions.buttonHeightDefault;

    return ConstrainedBox(
      constraints: BoxConstraints(minHeight: height),
      child: OutlinedButton(
        onPressed: onPressed,
        style: OutlinedButton.styleFrom(
          backgroundColor: AppColors.surfaceDefault,
          foregroundColor: AppColors.primary,
          side: const BorderSide(color: AppColors.primary, width: 1.5),
          minimumSize: Size(0, height),
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.s6),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppRadius.lg),
          ),
          disabledForegroundColor: AppColors.disabledText,
        ),
        child: _buttonChild(icon: icon, label: label, urduLabel: urduLabel),
      ),
    );
  }
}

class AppOutlineButton extends StatelessWidget {
  const AppOutlineButton({
    super.key,
    required this.label,
    this.urduLabel,
    this.onPressed,
    this.isSmall = false,
    this.icon,
    this.primary = false,
  });

  final String label;
  @Deprecated('Buttons are English only; this is ignored.')
  final String? urduLabel;
  final VoidCallback? onPressed;
  final bool isSmall;
  final Widget? icon;
  final bool primary;

  @override
  Widget build(BuildContext context) {
    final height = isSmall
        ? AppDimensions.buttonHeightSmall
        : AppDimensions.buttonHeightDefault;
    final color = primary ? AppColors.primary : AppColors.textPrimary;
    final border = primary ? AppColors.primary : AppColors.borderStrong;

    return ConstrainedBox(
      constraints: BoxConstraints(
        minHeight: height,
        minWidth: primary && !isSmall ? double.infinity : 0,
      ),
      child: OutlinedButton(
        onPressed: onPressed,
        style: OutlinedButton.styleFrom(
          foregroundColor: color,
          side: BorderSide(color: border, width: 1.5),
          minimumSize: Size(0, height),
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.s6),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppRadius.lg),
          ),
          disabledForegroundColor: AppColors.disabledText,
        ),
        child: _buttonChild(icon: icon, label: label, urduLabel: urduLabel),
      ),
    );
  }
}

class AppTextButton extends StatelessWidget {
  const AppTextButton({
    super.key,
    required this.label,
    this.urduLabel,
    this.onPressed,
    this.icon,
  });

  final String label;
  @Deprecated('Buttons are English only; this is ignored.')
  final String? urduLabel;
  final VoidCallback? onPressed;
  final Widget? icon;

  @override
  Widget build(BuildContext context) {
    return TextButton(
      onPressed: onPressed,
      child: icon != null
          ? Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                icon!,
                const SizedBox(width: AppSpacing.s2),
                Flexible(child: _buttonLabel(label, urduLabel)),
              ],
            )
          : _buttonLabel(label, urduLabel),
    );
  }
}

Widget _buttonLabel(String label, String? urduLabel) {
  return Text(label, style: AppTypography.buttonText);
}

Widget _buttonChild({Widget? icon, required String label, String? urduLabel}) {
  final labelWidget = _buttonLabel(label, urduLabel);
  final content = icon != null
      ? Row(
          mainAxisSize: MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            icon,
            const SizedBox(width: AppSpacing.s2),
            Flexible(child: labelWidget),
          ],
        )
      : labelWidget;
  return Padding(
    padding: const EdgeInsets.symmetric(vertical: AppSpacing.s2),
    child: content,
  );
}

class AppDangerButton extends StatelessWidget {
  const AppDangerButton({
    super.key,
    required this.label,
    this.urduLabel,
    this.onPressed,
    this.isLoading = false,
    this.isSmall = false,
  });

  final String label;
  @Deprecated('Buttons are English only; this is ignored.')
  final String? urduLabel;
  final VoidCallback? onPressed;
  final bool isLoading;
  final bool isSmall;

  @override
  Widget build(BuildContext context) {
    final height = isSmall
        ? AppDimensions.buttonHeightSmall
        : AppDimensions.buttonHeightDefault;

    return ConstrainedBox(
      constraints: BoxConstraints(minHeight: height),
      child: ElevatedButton(
        onPressed: isLoading ? null : onPressed,
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.error,
          foregroundColor: AppColors.textInverse,
          disabledBackgroundColor: AppColors.disabledBg,
          disabledForegroundColor: AppColors.disabledText,
          minimumSize: Size(0, height),
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.s6),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppRadius.lg),
          ),
          elevation: 0,
        ),
        child: isLoading
            ? const SizedBox(
                width: 20,
                height: 20,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  color: AppColors.textInverse,
                ),
              )
            : _buttonLabel(label, urduLabel),
      ),
    );
  }
}
