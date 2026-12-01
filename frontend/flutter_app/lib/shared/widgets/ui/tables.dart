import 'package:flutter/material.dart';
import '../../../theme/app_theme_tokens.dart';

class AppTableColumn<T> {
  const AppTableColumn({
    required this.header,
    required this.builder,
    this.flex = 1,
    this.minWidth,
  });

  final String header;
  final Widget Function(T row) builder;
  final int flex;
  final double? minWidth;
}

class AppDesktopTable<T> extends StatelessWidget {
  const AppDesktopTable({
    super.key,
    required this.columns,
    required this.rows,
    this.onRowTap,
    this.isLoading = false,
    this.emptyMessage = 'No records found',
  });

  final List<AppTableColumn<T>> columns;
  final List<T> rows;
  final ValueChanged<T>? onRowTap;
  final bool isLoading;
  final String emptyMessage;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.surfaceDefault,
        borderRadius: BorderRadius.circular(AppRadius.xl),
        border: Border.all(color: AppColors.borderDefault),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(AppRadius.xl),
        child: LayoutBuilder(
          builder: (context, constraints) {
            final tableWidth = constraints.maxWidth > 800
                ? constraints.maxWidth
                : 800.0;
            return SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: SizedBox(
                width: tableWidth,
                child: Column(
                  children: [
                    Container(
                      color: AppColors.surfaceSunken,
                      height: 48,
                      child: Row(
                        children: columns.map((col) {
                          return Expanded(
                            flex: col.flex,
                            child: Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: AppSpacing.s4,
                              ),
                              child: Text(
                                col.header,
                                style: AppTypography.formLabel.copyWith(
                                  color: AppColors.textSecondary,
                                ),
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          );
                        }).toList(),
                      ),
                    ),
                    const Divider(height: 1, color: AppColors.borderDefault),

                    if (isLoading)
                      const Padding(
                        padding: EdgeInsets.all(AppSpacing.s8),
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: AppColors.primary,
                        ),
                      )
                    else if (rows.isEmpty)
                      Padding(
                        padding: const EdgeInsets.all(AppSpacing.s8),
                        child: Text(
                          emptyMessage,
                          style: AppTypography.body.copyWith(
                            color: AppColors.textTertiary,
                          ),
                        ),
                      )
                    else
                      ...rows.asMap().entries.map((entry) {
                        final row = entry.value;
                        final isLast = entry.key == rows.length - 1;
                        return Column(
                          children: [
                            _TableRow(
                              columns: columns,
                              row: row,
                              onTap: onRowTap != null
                                  ? () => onRowTap!(row)
                                  : null,
                            ),
                            if (!isLast)
                              const Divider(
                                height: 1,
                                color: AppColors.borderDefault,
                              ),
                          ],
                        );
                      }),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}

class _TableRow<T> extends StatefulWidget {
  const _TableRow({
    super.key,
    required this.columns,
    required this.row,
    this.onTap,
  });

  final List<AppTableColumn<T>> columns;
  final T row;
  final VoidCallback? onTap;

  @override
  State<_TableRow<T>> createState() => _TableRowState<T>();
}

class _TableRowState<T> extends State<_TableRow<T>> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: GestureDetector(
        onTap: widget.onTap,
        child: Container(
          height: 56,
          color: _hovered ? AppColors.surfaceSunken : AppColors.surfaceDefault,
          child: Row(
            children: widget.columns.map((col) {
              return Expanded(
                flex: col.flex,
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.s4,
                  ),
                  child: col.builder(widget.row),
                ),
              );
            }).toList(),
          ),
        ),
      ),
    );
  }
}
