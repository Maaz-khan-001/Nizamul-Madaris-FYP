import 'package:flutter/material.dart';

import '../../../../theme/app_theme_tokens.dart';
import '../../../../shared/widgets/ui/bilingual_label.dart';
import '../../../../shared/widgets/ui/nizam_mark.dart';

class BilingualRow extends StatelessWidget {
  const BilingualRow({
    super.key,
    required this.english,
    this.urdu,
    this.englishStyle,
    this.urduStyle,
    this.crossAxisAlignment = CrossAxisAlignment.center,
    this.compact = false,
  });

  final String english;
  final String? urdu;
  final TextStyle? englishStyle;
  final TextStyle? urduStyle;
  final CrossAxisAlignment crossAxisAlignment;

  final bool compact;

  @override
  Widget build(BuildContext context) {
    if (urdu == null || urdu!.isEmpty) {
      return Text(english, style: englishStyle ?? AppTypography.formLabel);
    }
    if (compact) {
      return Row(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: crossAxisAlignment,
        children: [
          Text(english, style: englishStyle ?? AppTypography.formLabel),
          const SizedBox(width: AppSpacing.s2),
          Text(
            urdu!,
            style:
                urduStyle ??
                AppTypography.urduLabel.copyWith(
                  color: AppColors.textSecondary,
                ),
            textAlign: TextAlign.right,
            textDirection: TextDirection.rtl,
          ),
        ],
      );
    }
    return BilingualLabel(
      english: english,
      urdu: urdu,
      englishStyle: englishStyle,
      urduStyle: urduStyle,
      maxEnglishLines: 1,
      maxUrduLines: 2,
      gap: AppSpacing.s2,
      crossAxisAlignment: crossAxisAlignment,
    );
  }
}

class BilingualFormLabel extends StatelessWidget {
  const BilingualFormLabel({super.key, required this.label, this.urduLabel});

  final String label;
  final String? urduLabel;

  @override
  Widget build(BuildContext context) {
    return BilingualRow(
      english: label,
      urdu: urduLabel,
      englishStyle: AppTypography.formLabel,
    );
  }
}

class AuthBrandingHeader extends StatelessWidget {
  const AuthBrandingHeader({
    super.key,
    this.englishSubtitle,
    this.urduSubtitle,
    this.centerEnglish = false,
  });

  final String? englishSubtitle;
  final String? urduSubtitle;
  final bool centerEnglish;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        children: [
          const NizamMark(size: 80),
          const SizedBox(height: AppSpacing.s3),
          Text('Nizam ul Madaris', style: AppTypography.h4),
          if (englishSubtitle != null) ...[
            const SizedBox(height: AppSpacing.s2),
            Text(
              englishSubtitle!,
              style: AppTypography.body.copyWith(
                color: AppColors.textSecondary,
              ),
              textAlign: centerEnglish ? TextAlign.center : TextAlign.left,
            ),
          ],
          if (urduSubtitle != null) ...[
            const SizedBox(height: AppSpacing.s1),
            Align(
              alignment: Alignment.centerRight,
              child: Text(
                urduSubtitle!,
                style: AppTypography.body.copyWith(
                  fontFamily: AppTypography.fontUrdu,
                  height: 24 / 14,
                  color: AppColors.textSecondary,
                ),
                textAlign: TextAlign.right,
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class BilingualButtonLabel extends StatelessWidget {
  const BilingualButtonLabel({
    super.key,
    required this.english,
    this.urdu,
    this.style,
  });

  final String english;
  final String? urdu;
  final TextStyle? style;

  @override
  Widget build(BuildContext context) {
    final textStyle = style ?? AppTypography.buttonText;
    final urduText = urdu;
    if (urduText == null || urduText.isEmpty) {
      return Text(english, style: textStyle);
    }
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(english, style: textStyle),
        const SizedBox(width: AppSpacing.s3),
        Text(
          urduText,
          style: textStyle.copyWith(fontFamily: AppTypography.fontUrdu),
          textDirection: TextDirection.rtl,
        ),
      ],
    );
  }
}
