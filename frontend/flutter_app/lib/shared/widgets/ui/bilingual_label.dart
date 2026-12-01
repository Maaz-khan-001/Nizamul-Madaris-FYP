import 'package:flutter/material.dart';

import '../../../theme/app_theme_tokens.dart';

class BilingualLabel extends StatelessWidget {
  const BilingualLabel({
    super.key,
    required this.english,
    this.urdu,
    this.englishStyle,
    this.urduStyle,
    this.maxEnglishLines = 2,
    this.maxUrduLines = 2,
    this.gap = AppSpacing.s3,
    this.lineGap = AppSpacing.s1,
    this.urduRightPadding = 0,
    this.crossAxisAlignment = CrossAxisAlignment.center,
  });

  final String english;
  final String? urdu;
  final TextStyle? englishStyle;
  final TextStyle? urduStyle;
  final int maxEnglishLines;
  final int maxUrduLines;
  final double gap;
  final double lineGap;
  final double urduRightPadding;
  final CrossAxisAlignment crossAxisAlignment;

  static bool labelsFitOnOneLine({
    required double maxWidth,
    required String english,
    required String urdu,
    required TextStyle englishStyle,
    required TextStyle urduStyle,
    required double gap,
    required int maxEnglishLines,
    required int maxUrduLines,
    TextScaler textScaler = TextScaler.noScaling,
  }) {
    if (maxWidth.isInfinite || maxWidth <= 0) return true;

    final englishWidth = _measureTextWidth(
      text: english,
      style: englishStyle,
      maxLines: maxEnglishLines,
      textScaler: textScaler,
    );
    final urduWidth = _measureTextWidth(
      text: urdu,
      style: urduStyle,
      maxLines: maxUrduLines,
      textScaler: textScaler,
      textDirection: TextDirection.rtl,
    );
    return englishWidth + gap + urduWidth <= maxWidth;
  }

  static double _measureTextWidth({
    required String text,
    required TextStyle style,
    required int maxLines,
    TextScaler textScaler = TextScaler.noScaling,
    TextDirection textDirection = TextDirection.ltr,
  }) {
    final painter = TextPainter(
      text: TextSpan(text: text, style: style),
      maxLines: maxLines,
      textDirection: textDirection,
      textScaler: textScaler,
    )..layout(maxWidth: double.infinity);
    return painter.size.width;
  }

  @override
  Widget build(BuildContext context) {
    final urduText = urdu?.trim();
    final resolvedEnglishStyle = englishStyle ?? AppTypography.formLabel;
    final resolvedUrduStyle =
        urduStyle ??
        AppTypography.urduLabel.copyWith(color: AppColors.textSecondary);

    if (urduText == null || urduText.isEmpty) {
      return Text(
        english,
        style: resolvedEnglishStyle,
        maxLines: maxEnglishLines,
        overflow: TextOverflow.ellipsis,
      );
    }

    return LayoutBuilder(
      builder: (context, constraints) {
        final maxWidth = constraints.maxWidth;
        final fits = labelsFitOnOneLine(
          maxWidth: maxWidth,
          english: english,
          urdu: urduText,
          englishStyle: resolvedEnglishStyle,
          urduStyle: resolvedUrduStyle,
          gap: gap,
          maxEnglishLines: maxEnglishLines,
          maxUrduLines: maxUrduLines,
          textScaler: MediaQuery.textScalerOf(context),
        );

        if (fits) {
          return Row(
            crossAxisAlignment: crossAxisAlignment,
            children: [
              Expanded(
                child: Text(
                  english,
                  style: resolvedEnglishStyle,
                  maxLines: maxEnglishLines,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              SizedBox(width: gap),
              Padding(
                padding: EdgeInsets.only(right: urduRightPadding),
                child: Text(
                  urduText,
                  style: resolvedUrduStyle,
                  textAlign: TextAlign.right,
                  textDirection: TextDirection.rtl,
                  maxLines: maxUrduLines,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          );
        }

        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              english,
              style: resolvedEnglishStyle,
              maxLines: maxEnglishLines,
              overflow: TextOverflow.ellipsis,
            ),
            SizedBox(height: lineGap),
            Padding(
              padding: EdgeInsets.only(right: urduRightPadding),
              child: Text(
                urduText,
                style: resolvedUrduStyle,
                textAlign: TextAlign.right,
                textDirection: TextDirection.rtl,
                maxLines: maxUrduLines,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        );
      },
    );
  }
}

class BilingualSectionTitle extends StatelessWidget {
  const BilingualSectionTitle({
    super.key,
    required this.english,
    required this.urdu,
    this.trailing,
  });

  final String english;
  final String urdu;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: BilingualLabel(
            english: english,
            urdu: urdu,
            englishStyle: AppTypography.h3.copyWith(
              color: AppColors.textPrimary,
            ),
            urduStyle: AppTypography.urduHeading.copyWith(
              color: AppColors.primary,
              fontSize: 18,
            ),
          ),
        ),
        if (trailing != null) ...[
          const SizedBox(width: AppSpacing.s2),
          trailing!,
        ],
      ],
    );
  }
}
