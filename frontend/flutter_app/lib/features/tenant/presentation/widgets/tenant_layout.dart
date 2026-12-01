import 'package:flutter/material.dart';

import '../../../../shared/widgets/layout/responsive_layout.dart';
import '../../../../shared/widgets/ui/bilingual_label.dart';
import '../../../../theme/app_theme_tokens.dart';

export 'tenant_subpage_header.dart';

class TenantScreenScope extends StatelessWidget {
  const TenantScreenScope({super.key, required this.child});

  final Widget child;

  static const double maxContentWidth = AppBreakpoints.maxContentWidth;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        return Align(
          alignment: Alignment.topCenter,
          child: ConstrainedBox(
            constraints: BoxConstraints(
              maxWidth: maxContentWidth,
              maxHeight: constraints.maxHeight,
            ),
            child: child,
          ),
        );
      },
    );
  }
}

class TenantScrollBody extends StatelessWidget {
  const TenantScrollBody({
    super.key,
    required this.child,
    this.padding,
    this.controller,
    this.onRefresh,
  });

  final Widget child;
  final EdgeInsetsGeometry? padding;
  final ScrollController? controller;
  final Future<void> Function()? onRefresh;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final horizontal = ResponsivePageWidth.horizontalPadding(
          constraints.maxWidth,
        );
        final body = SingleChildScrollView(
          controller: controller,
          physics: const AlwaysScrollableScrollPhysics(),
          padding:
              padding ??
              EdgeInsets.fromLTRB(
                horizontal,
                AppSpacing.s3,
                horizontal,
                AppSpacing.s8,
              ),
          child: child,
        );

        if (onRefresh == null) return body;
        return RefreshIndicator(onRefresh: onRefresh!, child: body);
      },
    );
  }
}

class TenantBackButton extends StatelessWidget {
  const TenantBackButton({
    super.key,
    required this.fallbackRoute,
    this.onPressed,
  });

  final String fallbackRoute;
  final VoidCallback? onPressed;

  void _handleBack(BuildContext context) {}

  @override
  Widget build(BuildContext context) {
    return IconButton(
      padding: EdgeInsets.zero,
      visualDensity: VisualDensity.compact,
      constraints: const BoxConstraints(
        minWidth: AppDimensions.touchTargetMin,
        minHeight: AppDimensions.touchTargetMin,
      ),
      tooltip: 'Back',
      onPressed: () => _handleBack(context),
      icon: const Icon(Icons.chevron_left_rounded, size: 28),
    );
  }
}

class TenantSectionHeader extends StatelessWidget {
  const TenantSectionHeader({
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
            englishStyle: AppTypography.h6.copyWith(
              color: AppColors.textSecondary,
            ),
            urduStyle: AppTypography.urduBody.copyWith(
              color: AppColors.textSecondary,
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

class TenantResponsiveRow extends StatelessWidget {
  const TenantResponsiveRow({
    super.key,
    required this.children,
    this.breakpoint = 520,
    this.spacing = AppSpacing.s3,
    this.runSpacing = AppSpacing.s3,
    this.mainAxisAlignment = MainAxisAlignment.start,
    this.crossAxisAlignment = CrossAxisAlignment.stretch,
  });

  final List<Widget> children;
  final double breakpoint;
  final double spacing;
  final double runSpacing;
  final MainAxisAlignment mainAxisAlignment;
  final CrossAxisAlignment crossAxisAlignment;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        if (constraints.maxWidth >= breakpoint) {
          return Row(
            mainAxisAlignment: mainAxisAlignment,
            crossAxisAlignment: crossAxisAlignment,
            children: _spaced(children, spacing, horizontal: true),
          );
        }
        return Column(
          crossAxisAlignment: crossAxisAlignment,
          children: _spaced(children, runSpacing, horizontal: false),
        );
      },
    );
  }

  List<Widget> _spaced(
    List<Widget> items,
    double gap, {
    required bool horizontal,
  }) {
    if (items.isEmpty) return items;
    final out = <Widget>[items.first];
    for (var i = 1; i < items.length; i++) {
      out.add(
        SizedBox(width: horizontal ? gap : 0, height: horizontal ? 0 : gap),
      );
      out.add(items[i]);
    }
    return out;
  }
}
