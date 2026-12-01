import 'package:flutter/material.dart';

abstract final class AppBreakpoints {
  static const double tablet = 600;
  static const double desktop = 1024;
  static const double largeDesktop = 1440;
  static const double maxContentWidth = 1280;

  static bool isPhone(double width) => width < tablet;
  static bool isTablet(double width) => width >= tablet && width < desktop;
  static bool isDesktop(double width) => width >= desktop;
}

class ResponsivePageWidth extends StatelessWidget {
  const ResponsivePageWidth({
    super.key,
    required this.child,
    this.maxWidth = AppBreakpoints.maxContentWidth,
  });

  final Widget child;
  final double maxWidth;

  static double horizontalPadding(double width) {
    if (AppBreakpoints.isDesktop(width)) return 32;
    if (AppBreakpoints.isTablet(width)) return 24;
    return 16;
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final padding = horizontalPadding(constraints.maxWidth);
        return Align(
          alignment: Alignment.topCenter,
          child: ConstrainedBox(
            constraints: BoxConstraints(maxWidth: maxWidth),
            child: SizedBox(
              width: double.infinity,
              child: Padding(
                padding: EdgeInsets.symmetric(horizontal: padding),
                child: child,
              ),
            ),
          ),
        );
      },
    );
  }
}

class ResponsiveCardGrid extends StatelessWidget {
  const ResponsiveCardGrid({
    super.key,
    required this.children,
    this.phoneColumns = 1,
    this.tabletColumns = 2,
    this.desktopColumns = 4,
    this.spacing = 12,
    this.runSpacing = 12,
    this.minItemWidth = 0,
  });

  final List<Widget> children;
  final int phoneColumns;
  final int tabletColumns;
  final int desktopColumns;
  final double spacing;
  final double runSpacing;
  final double minItemWidth;

  int _columns(double width) {
    if (AppBreakpoints.isDesktop(width)) return desktopColumns;
    if (AppBreakpoints.isTablet(width)) return tabletColumns;
    return phoneColumns;
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        var columns = _columns(constraints.maxWidth);
        if (minItemWidth > 0) {
          final fitting =
              ((constraints.maxWidth + spacing) / (minItemWidth + spacing))
                  .floor()
                  .clamp(1, columns);
          columns = fitting;
        }
        final itemWidth =
            (constraints.maxWidth - spacing * (columns - 1)) / columns;
        return Wrap(
          spacing: spacing,
          runSpacing: runSpacing,
          children: [
            for (final child in children)
              SizedBox(width: itemWidth, child: child),
          ],
        );
      },
    );
  }
}
