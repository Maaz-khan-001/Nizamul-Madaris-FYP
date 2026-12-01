import 'package:flutter/material.dart';

import '../../../theme/app_theme_tokens.dart';

enum AppFilterPanelVariant { compact, prominent }

class AppCollapsibleFilterPanel extends StatefulWidget {
  const AppCollapsibleFilterPanel({
    super.key,
    required this.expanded,
    required this.onToggle,
    required this.child,
    this.hasFilters = false,
    this.title = 'Search & Filters',
    this.urduTitle,
    this.variant = AppFilterPanelVariant.compact,
  });

  final bool expanded;
  final VoidCallback onToggle;
  final Widget child;
  final bool hasFilters;
  final String title;
  final String? urduTitle;
  final AppFilterPanelVariant variant;

  @override
  State<AppCollapsibleFilterPanel> createState() =>
      _AppCollapsibleFilterPanelState();
}

class _AppCollapsibleFilterPanelState extends State<AppCollapsibleFilterPanel>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _heightFactor;
  late final Animation<double> _iconTurn;

  bool get _isProminent => widget.variant == AppFilterPanelVariant.prominent;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 260),
      value: widget.expanded ? 1 : 0,
    );
    final curve = CurveTween(curve: Curves.easeInOut);
    _heightFactor = _controller.drive(curve);
    _iconTurn = _controller.drive(
      Tween<double>(begin: 0, end: .5).chain(curve),
    );
  }

  @override
  void didUpdateWidget(AppCollapsibleFilterPanel oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.expanded != widget.expanded) {
      widget.expanded ? _controller.forward() : _controller.reverse();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final radius = _isProminent ? AppRadius.xl : AppRadius.lg;
    return Container(
      decoration: BoxDecoration(
        color: AppColors.surfaceDefault,
        borderRadius: BorderRadius.circular(radius),
        border: Border.all(
          color: widget.hasFilters
              ? AppColors.primary.withValues(alpha: .35)
              : AppColors.borderDefault,
        ),
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          InkWell(
            onTap: widget.onToggle,
            child: Padding(
              padding: EdgeInsets.symmetric(
                horizontal: AppSpacing.s4,
                vertical: _isProminent ? AppSpacing.s3 : AppSpacing.s2,
              ),
              child: Row(
                children: [
                  Icon(
                    Icons.tune_rounded,
                    size: _isProminent ? 18 : 16,
                    color: _isProminent
                        ? AppColors.primary
                        : AppColors.textSecondary,
                  ),
                  const SizedBox(width: AppSpacing.s2),
                  Expanded(
                    child: Row(
                      children: [
                        Flexible(
                          child: Text(
                            widget.title,
                            overflow: TextOverflow.ellipsis,
                            style: AppTypography.bodySmall.copyWith(
                              color: _isProminent
                                  ? AppColors.textPrimary
                                  : AppColors.textSecondary,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                        if (widget.urduTitle != null) ...[
                          const SizedBox(width: AppSpacing.s2),
                          Flexible(
                            child: Text(
                              widget.urduTitle!,
                              overflow: TextOverflow.ellipsis,
                              style: AppTypography.urduLabel.copyWith(
                                color: AppColors.textSecondary,
                              ),
                              textDirection: TextDirection.rtl,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                  if (widget.hasFilters) ...[
                    const SizedBox(width: AppSpacing.s2),
                    const DecoratedBox(
                      decoration: BoxDecoration(
                        color: AppColors.primary,
                        shape: BoxShape.circle,
                      ),
                      child: SizedBox.square(dimension: 8),
                    ),
                  ],
                  RotationTransition(
                    turns: _iconTurn,
                    child: const Icon(
                      Icons.keyboard_arrow_down_rounded,
                      size: 20,
                      color: AppColors.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
          ),
          ClipRect(
            child: AnimatedBuilder(
              animation: _heightFactor,
              builder: (context, child) =>
                  Align(heightFactor: _heightFactor.value, child: child),
              child: Padding(
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.s4,
                  0,
                  AppSpacing.s4,
                  AppSpacing.s2,
                ),
                child: widget.child,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
