import 'package:flutter/material.dart';

import '../../../../core/models/reference_dto.dart';
import '../../../../core/utils/board_name.dart';
import '../../../../shared/widgets/ui/ui.dart';
import '../../../../theme/app_theme_tokens.dart';
import 'auth_field_icons.dart';

String? maslakUrduLabel(String code) {
  return null;
}

class RegistrationFormSection extends StatelessWidget {
  const RegistrationFormSection({
    super.key,
    required this.child,
    this.showDivider = true,
  });

  final Widget child;
  final bool showDivider;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        child,
        if (showDivider) ...[
          const SizedBox(height: AppSpacing.s5),
          Container(
            height: 2,
            decoration: BoxDecoration(
              color: AppColors.borderStrong,
              borderRadius: BorderRadius.circular(AppRadius.pill),
            ),
          ),
          const SizedBox(height: AppSpacing.s5),
        ],
      ],
    );
  }
}

class ClassificationStepHeader extends StatelessWidget {
  const ClassificationStepHeader({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text('Classification', style: AppTypography.h5),
        const SizedBox(height: AppSpacing.s1),
        Align(
          alignment: Alignment.centerRight,
          child: Text(
            'درجہ بندی',
            style: AppTypography.urduLabel.copyWith(
              color: AppColors.textSecondary,
              height: 22 / 13,
            ),
            textDirection: TextDirection.rtl,
          ),
        ),
      ],
    );
  }
}

class ClassificationSectionLabel extends StatelessWidget {
  const ClassificationSectionLabel({
    super.key,
    required this.label,
    this.urduLabel,
    this.showInfoIcon = false,
  });

  final String label;
  final String? urduLabel;
  final bool showInfoIcon;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (showInfoIcon) ...[
          Padding(
            padding: const EdgeInsets.only(top: 2),
            child: Icon(
              Icons.info_outline_rounded,
              size: 18,
              color: AppColors.textTertiary,
            ),
          ),
          const SizedBox(width: AppSpacing.s2),
        ],
        Expanded(
          child: Text(
            label,
            style: AppTypography.formLabel.copyWith(
              fontWeight: FontWeight.w600,
              color: AppColors.textPrimary,
            ),
          ),
        ),
        if (urduLabel != null && urduLabel!.isNotEmpty) ...[
          const SizedBox(width: AppSpacing.s3),
          Flexible(
            child: Text(
              urduLabel!,
              style: AppTypography.urduLabel.copyWith(
                color: AppColors.textSecondary,
                height: 22 / 13,
              ),
              textAlign: TextAlign.right,
              textDirection: TextDirection.rtl,
              softWrap: true,
            ),
          ),
        ],
      ],
    );
  }
}

class ClassificationTypeChips extends StatelessWidget {
  const ClassificationTypeChips({
    super.key,
    required this.options,
    required this.selectedIds,
    required this.onChanged,
  });

  final List<ReferenceItemDto> options;
  final Set<String> selectedIds;
  final ValueChanged<Set<String>> onChanged;

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: AppSpacing.s2,
      runSpacing: AppSpacing.s2,
      children: options.map((opt) {
        final selected = selectedIds.contains(opt.id);
        return _ClassificationTypeChip(
          label: opt.name,
          selected: selected,
          onTap: () {
            final next = Set<String>.from(selectedIds);
            if (selected) {
              next.remove(opt.id);
            } else {
              next.add(opt.id);
            }
            onChanged(next);
          },
        );
      }).toList(),
    );
  }
}

class _ClassificationTypeChip extends StatelessWidget {
  const _ClassificationTypeChip({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return AppSelectionChip(
      label: label,
      selected: selected,
      onSelected: onTap,
    );
  }
}

class MaslakRadioCardList extends StatelessWidget {
  const MaslakRadioCardList({
    super.key,
    required this.options,
    required this.selectedId,
    required this.onChanged,
  });

  final List<ReferenceItemDto> options;
  final String? selectedId;
  final ValueChanged<String?> onChanged;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: options.map((opt) {
        final selected = selectedId == opt.id;
        final urdu = maslakUrduLabel(opt.code);
        return Padding(
          padding: const EdgeInsets.only(bottom: AppSpacing.s2),
          child: Material(
            color: Colors.transparent,
            child: InkWell(
              onTap: () => onChanged(opt.id),
              borderRadius: BorderRadius.circular(AppRadius.lg),
              child: Ink(
                decoration: BoxDecoration(
                  color: AppColors.surfaceDefault,
                  borderRadius: BorderRadius.circular(AppRadius.lg),
                  border: Border.all(
                    color: selected
                        ? AppColors.primary
                        : AppColors.borderDefault,
                    width: selected ? 1.5 : 1,
                  ),
                ),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.s4,
                    vertical: AppSpacing.s3,
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Text(
                              opt.name,
                              style: AppTypography.body.copyWith(
                                fontWeight: FontWeight.w600,
                                color: AppColors.textPrimary,
                              ),
                            ),
                            if (urdu != null) ...[
                              const SizedBox(height: AppSpacing.s1),
                              Align(
                                alignment: Alignment.centerRight,
                                child: Text(
                                  urdu,
                                  style: AppTypography.urduLabel.copyWith(
                                    color: AppColors.textSecondary,
                                    height: 22 / 13,
                                  ),
                                  textDirection: TextDirection.rtl,
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
                      const SizedBox(width: AppSpacing.s3),
                      _RadioIndicator(selected: selected),
                    ],
                  ),
                ),
              ),
            ),
          ),
        );
      }).toList(),
    );
  }
}

class _RadioIndicator extends StatelessWidget {
  const _RadioIndicator({required this.selected});

  final bool selected;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 22,
      height: 22,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(
          color: selected ? AppColors.primary : AppColors.borderStrong,
          width: selected ? 6 : 1.5,
        ),
        color: AppColors.surfaceDefault,
      ),
    );
  }
}

class OpenToAllMaslaksRow extends StatelessWidget {
  const OpenToAllMaslaksRow({
    super.key,
    required this.value,
    required this.onChanged,
  });

  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.s4,
        vertical: AppSpacing.s3,
      ),
      decoration: BoxDecoration(
        color: AppColors.surfaceSunken,
        borderRadius: BorderRadius.circular(AppRadius.lg),
        border: Border.all(color: AppColors.borderDefault),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  'Open to All Maslaks',
                  style: AppTypography.body.copyWith(
                    color: AppColors.primary,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: AppSpacing.s1),
                Align(
                  alignment: Alignment.centerRight,
                  child: Text(
                    'تمام مسلک والوں کے لیے کھلا ہے',
                    style: AppTypography.urduLabel.copyWith(
                      color: AppColors.primary,
                      height: 22 / 13,
                    ),
                    textDirection: TextDirection.rtl,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: AppSpacing.s2),
          Switch(
            value: value,
            onChanged: onChanged,
            activeThumbColor: AppColors.textInverse,
            activeTrackColor: AppColors.primary,
          ),
        ],
      ),
    );
  }
}

class BoardAffiliationField extends StatefulWidget {
  const BoardAffiliationField({
    super.key,
    required this.controller,
    required this.boards,
    this.validator,
  });

  final TextEditingController controller;
  final List<ReferenceItemDto> boards;
  final String? Function(ReferenceItemDto?)? validator;

  @override
  State<BoardAffiliationField> createState() => _BoardAffiliationFieldState();
}

class _BoardAffiliationFieldState extends State<BoardAffiliationField> {
  @override
  void initState() {
    super.initState();
    widget.controller.addListener(_refresh);
  }

  @override
  void didUpdateWidget(covariant BoardAffiliationField oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.controller != widget.controller) {
      oldWidget.controller.removeListener(_refresh);
      widget.controller.addListener(_refresh);
    }
  }

  @override
  void dispose() {
    widget.controller.removeListener(_refresh);
    super.dispose();
  }

  void _refresh() {
    if (mounted) setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final selected = recognizedBoardForValue(
      widget.boards,
      widget.controller.text,
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AppSearchableDropdown<ReferenceItemDto>(
          key: ValueKey(selected?.id ?? 'no-board-selected'),
          label: 'Board / Wafaq',
          urduLabel: 'بورڈ / وفاق',
          items: widget.boards,
          itemLabel: (board) => board.name,
          value: selected,
          hint: 'Select a recognized board',
          leadingIcon: AuthFieldIcons.board,
          validator: widget.validator,
          onChanged: (board) {
            if (board != null) widget.controller.text = board.name;
          },
        ),
        const SizedBox(height: AppSpacing.s2),
        Directionality(
          textDirection: TextDirection.rtl,
          child: Text(
            'وہ بنیادی تسلیم شدہ بورڈ یا وفاق منتخب کریں جس کے ساتھ آپ کا مدرسہ رجسٹرڈ ہے۔',
            textAlign: TextAlign.right,
            style: AppTypography.caption.copyWith(
              color: AppColors.textTertiary,
              fontFamily: AppTypography.fontUrdu,
              height: 1.7,
            ),
          ),
        ),
      ],
    );
  }
}

class RegistrationFieldError extends StatelessWidget {
  const RegistrationFieldError({super.key, required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: AppSpacing.s2),
      child: Text(
        message,
        textAlign: TextAlign.right,
        textDirection: TextDirection.rtl,
        style: AppTypography.caption.copyWith(
          color: AppColors.error,
          fontFamily: AppTypography.fontUrdu,
          height: 1.6,
        ),
      ),
    );
  }
}

class ClassificationFooterNote extends StatelessWidget {
  const ClassificationFooterNote({super.key});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: AppSpacing.s2),
      child: Text(
        'If your madrasa is registered with more than one board, select the primary one.',
        textAlign: TextAlign.center,
        style: AppTypography.caption.copyWith(
          color: AppColors.textTertiary,
          height: 1.45,
        ),
      ),
    );
  }
}
