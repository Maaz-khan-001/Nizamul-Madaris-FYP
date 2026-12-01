import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../theme/app_theme_tokens.dart';
import '../ui/bilingual_label.dart';

class AppSubpageHeader extends StatelessWidget {
  const AppSubpageHeader({
    super.key,
    required this.fallbackRoute,
    required this.titleEn,
    this.titleUr,
    this.subtitleEn,
    this.trailing,
    this.onBack,
    this.leading,
    this.showBack = true,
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
  final bool showBack;
  final TextStyle? englishStyle;
  final TextStyle? urduStyle;

  void _handleBack(BuildContext context) {
    if (onBack != null) {
      onBack!();
    } else if (context.canPop()) {
      context.pop();
    } else {
      context.go(fallbackRoute);
    }
  }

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

        child: SafeArea(
          bottom: false,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (showBack) ...[
                    Transform.translate(
                      offset: const Offset(0, -4),
                      child: InkWell(
                        onTap: () => _handleBack(context),
                        borderRadius: BorderRadius.circular(AppRadius.md),
                        child: const SizedBox.square(
                          dimension: 36,
                          child: Icon(
                            Icons.arrow_back_rounded,
                            size: 22,
                            color: AppColors.textPrimary,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: AppSpacing.s2),
                  ],
                  if (leading != null) ...[
                    Transform.translate(
                      offset: const Offset(0, -4),
                      child: leading!,
                    ),
                    const SizedBox(width: AppSpacing.s2),
                  ],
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
                              urduStyle ??
                              AppTypography.urduBody.copyWith(
                                color: AppColors.primary,
                                fontSize: 19,
                                fontWeight: FontWeight.w600,
                                height: 1.35,
                              ),
                          urduRightPadding: AppSpacing.s1,
                          maxEnglishLines: 1,
                          maxUrduLines: 2,
                        ),
                        if (subtitleEn case final subtitle?
                            when subtitle.isNotEmpty) ...[
                          const SizedBox(height: AppSpacing.s1),
                          Text(
                            subtitle,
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
      ),
    );
  }
}

class AppSubpageScaffold extends StatelessWidget {
  const AppSubpageScaffold({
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
    final content = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        header,
        Expanded(child: body),
      ],
    );
    return onRefresh == null
        ? content
        : RefreshIndicator(onRefresh: onRefresh!, child: content);
  }
}
