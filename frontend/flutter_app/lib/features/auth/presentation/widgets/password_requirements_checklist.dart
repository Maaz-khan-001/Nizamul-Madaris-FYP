import 'package:flutter/material.dart';
import '../../../../core/utils/validators.dart';
import '../../../../theme/app_theme_tokens.dart';

class PasswordRequirementsChecklist extends StatelessWidget {
  const PasswordRequirementsChecklist({super.key, required this.password});

  final String password;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _RuleRow(
          met: AppValidators.passwordHasMinLength(password),
          label: 'At least 8 characters',
          urduLabel: 'کم از کم 8 حروف',
        ),
        _RuleRow(
          met: AppValidators.passwordHasUppercase(password),
          label: 'At least 1 uppercase letter',
          urduLabel: 'کم از کم 1 بڑا حرف',
        ),
        _RuleRow(
          met: AppValidators.passwordHasNumber(password),
          label: 'At least 1 number',
          urduLabel: 'کم از کم 1 نمبر',
        ),
      ],
    );
  }
}

class _RuleRow extends StatelessWidget {
  const _RuleRow({
    required this.met,
    required this.label,
    required this.urduLabel,
  });

  final bool met;
  final String label;
  final String urduLabel;

  @override
  Widget build(BuildContext context) {
    final color = met ? AppColors.success : AppColors.textTertiary;
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.s1),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            met ? Icons.check_circle_outline : Icons.circle_outlined,
            size: 18,
            color: color,
          ),
          const SizedBox(width: AppSpacing.s2),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: AppTypography.bodySmall.copyWith(color: color),
                ),
                Align(
                  alignment: Alignment.centerRight,
                  child: Text(
                    urduLabel,
                    style: AppTypography.bodySmall.copyWith(
                      fontFamily: AppTypography.fontUrdu,
                      color: color,
                    ),
                    textAlign: TextAlign.right,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class AuthIllustrationCircle extends StatelessWidget {
  const AuthIllustrationCircle({
    super.key,
    required this.icon,
    this.backgroundColor = AppColors.surfaceSunken,
    this.iconColor = AppColors.primary,
  });

  final IconData icon;
  final Color backgroundColor;
  final Color iconColor;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Container(
        width: 96,
        height: 96,
        decoration: BoxDecoration(
          color: backgroundColor,
          shape: BoxShape.circle,
        ),
        child: Icon(icon, size: 40, color: iconColor),
      ),
    );
  }
}
