import 'package:flutter/material.dart';
import '../../../theme/app_theme_tokens.dart';

class AppSelectionChip extends StatelessWidget {
  const AppSelectionChip({
    super.key,
    required this.label,
    required this.selected,
    required this.onSelected,
    this.compact = false,
  });

  final String label;
  final bool selected;
  final VoidCallback onSelected;

  final bool compact;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onSelected,
        borderRadius: BorderRadius.circular(AppRadius.md),
        child: Ink(
          decoration: BoxDecoration(
            color: selected ? AppColors.primary : AppColors.surfaceDefault,
            borderRadius: BorderRadius.circular(AppRadius.md),
            border: Border.all(
              color: selected ? AppColors.primary : AppColors.borderDefault,
              width: 1.5,
            ),
          ),
          child: ConstrainedBox(
            constraints: BoxConstraints(minHeight: compact ? 0 : 44),
            child: Padding(
              padding: EdgeInsets.symmetric(
                horizontal: compact ? AppSpacing.s3 : AppSpacing.s4,
                vertical: compact ? 7 : AppSpacing.s3,
              ),
              child: Center(
                heightFactor: 1,
                child: Text(
                  label,
                  style: AppTypography.bodySmall.copyWith(
                    color: selected
                        ? AppColors.textInverse
                        : AppColors.textSecondary,
                    fontWeight: selected ? FontWeight.w600 : FontWeight.w400,
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class AppSelectionChipGroup extends StatelessWidget {
  const AppSelectionChipGroup({
    super.key,
    required this.options,
    required this.selectedIds,
    required this.onChanged,
    this.multiSelect = false,
  });

  final List<AppSelectionOption> options;
  final Set<String> selectedIds;
  final ValueChanged<Set<String>> onChanged;
  final bool multiSelect;

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: AppSpacing.s2,
      runSpacing: AppSpacing.s2,
      children: options.map((opt) {
        final selected = selectedIds.contains(opt.id);
        return AppSelectionChip(
          label: opt.label,
          selected: selected,
          onSelected: () {
            final next = Set<String>.from(selectedIds);
            if (multiSelect) {
              if (selected) {
                next.remove(opt.id);
              } else {
                next.add(opt.id);
              }
            } else {
              next
                ..clear()
                ..add(opt.id);
            }
            onChanged(next);
          },
        );
      }).toList(),
    );
  }
}

class AppSelectionOption {
  const AppSelectionOption({required this.id, required this.label});

  final String id;
  final String label;
}
