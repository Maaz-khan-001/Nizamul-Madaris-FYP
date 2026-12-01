import 'package:flutter/material.dart';

import '../../../../theme/app_theme_tokens.dart';
import '../../../../shared/widgets/ui/bilingual_label.dart';

class TenantSubpageHeader extends StatelessWidget {
  const TenantSubpageHeader({
    super.key,
    required this.fallbackRoute,
    required this.titleEn,
    this.titleUr,
    this.subtitleEn,
    this.trailing,
    this.onBack,
    this.leading,
    this.englishStyle,
    this.urduStyle,
  });

  final String fallbackRoute;
  final String titleEn;
  final String? titleUr;
  final String? subtitleEn;
  final Widget? trailing;
  final VoidCallback? onBack;
  final Widget? leading;
  final TextStyle? englishStyle;
  final TextStyle? urduStyle;

  void _handleBack(BuildContext context) {}

  @override
  Widget build(BuildContext context) {
    final media = MediaQuery.of(context);
    final compact = media.size.width < 420 || media.textScaler.scale(16) > 21;
    return Material(
      color: AppColors.background,
      child: Container(
        decoration: const BoxDecoration(
          color: AppColors.background,
          border: Border(bottom: BorderSide(color: AppColors.borderDefault)),
        ),
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.s4,
          AppSpacing.s4,
          AppSpacing.s4,
          AppSpacing.s3,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Transform.translate(
                  offset: const Offset(0, -4),
                  child: InkWell(
                    onTap: () => _handleBack(context),
                    borderRadius: BorderRadius.circular(AppRadius.md),
                    child: const SizedBox(
                      width: 36,
                      height: 36,
                      child: Icon(
                        Icons.arrow_back_rounded,
                        size: 22,
                        color: AppColors.textPrimary,
                      ),
                    ),
                  ),
                ),
                if (leading != null) ...[
                  const SizedBox(width: AppSpacing.s2),
                  Transform.translate(
                    offset: const Offset(0, -4),
                    child: leading!,
                  ),
                ],
                const SizedBox(width: AppSpacing.s2),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      BilingualLabel(
                        english: titleEn,
                        urdu: titleUr,
                        englishStyle: (englishStyle ?? AppTypography.h5)
                            .copyWith(fontSize: 16),
                        urduStyle:
                            (urduStyle ??
                                    AppTypography.urduBody.copyWith(
                                      color: AppColors.primary,
                                      fontSize: 15,
                                      fontWeight: FontWeight.w600,
                                      height: 1.35,
                                    ))
                                .copyWith(
                                  fontSize: (urduStyle?.fontSize ?? 15) + 4,
                                ),
                        urduRightPadding: AppSpacing.s1,
                        maxEnglishLines: 1,
                        maxUrduLines: 2,
                      ),
                      if (subtitleEn != null && subtitleEn!.isNotEmpty) ...[
                        const SizedBox(height: AppSpacing.s1),
                        Text(
                          subtitleEn!,
                          style: AppTypography.caption.copyWith(
                            color: AppColors.textSecondary,
                          ),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ],
                  ),
                ),
                if (!compact && trailing != null) ...[
                  const SizedBox(width: AppSpacing.s2),
                  Transform.translate(
                    offset: const Offset(0, -4),
                    child: trailing!,
                  ),
                ],
              ],
            ),
            if (compact && trailing != null) ...[
              const SizedBox(height: AppSpacing.s2),
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                reverse: true,
                child: trailing!,
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class TenantSubpageScaffold extends StatelessWidget {
  const TenantSubpageScaffold({
    super.key,
    required this.header,
    required this.body,
    this.onRefresh,
  });

  final Widget header;
  final Widget body;
  final Future<void> Function()? onRefresh;

  @override
  Widget build(BuildContext context) {
    final scrollable = body;
    final content = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        header,
        Expanded(child: scrollable),
      ],
    );
    if (onRefresh == null) return content;
    return RefreshIndicator(onRefresh: onRefresh!, child: content);
  }
}

class TenantBackTitleRow extends StatelessWidget {
  const TenantBackTitleRow({
    super.key,
    required this.fallbackRoute,
    required this.titleEn,
    this.titleUr,
    this.trailing,
    this.onBack,
    this.englishStyle,
    this.urduStyle,
    this.subtitleEn,
  });

  final String fallbackRoute;
  final String titleEn;
  final String? titleUr;
  final String? subtitleEn;
  final Widget? trailing;
  final VoidCallback? onBack;
  final TextStyle? englishStyle;
  final TextStyle? urduStyle;

  @override
  Widget build(BuildContext context) {
    return TenantSubpageHeader(
      fallbackRoute: fallbackRoute,
      titleEn: titleEn,
      titleUr: titleUr,
      subtitleEn: subtitleEn,
      trailing: trailing,
      onBack: onBack,
    );
  }
}
