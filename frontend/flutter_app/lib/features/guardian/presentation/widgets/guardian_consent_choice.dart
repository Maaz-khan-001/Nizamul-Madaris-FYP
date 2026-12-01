import 'package:flutter/material.dart';

import '../../../../core/utils/date_formatter.dart';
import '../../../../localization/app_strings.dart';
import '../../../../shared/widgets/ui/ui.dart';
import '../../../../theme/app_theme_tokens.dart';
import '../../data/models/guardian_comm_dto.dart';

class GuardianConsentChoice extends StatelessWidget {
  const GuardianConsentChoice({
    super.key,
    required this.value,
    required this.onChanged,
    this.showError = false,
  });

  final String? value;
  final ValueChanged<String> onChanged;
  final bool showError;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          AppStrings.guardianConsentTitle.en,
          style: AppTypography.bodySmall.copyWith(fontWeight: FontWeight.w600),
        ),
        Align(
          alignment: AlignmentDirectional.centerStart,
          child: Text(
            AppStrings.guardianConsentTitle.ur,
            textDirection: TextDirection.rtl,
            style: AppTypography.urduBody,
          ),
        ),
        const SizedBox(height: AppSpacing.s2),
        Wrap(
          spacing: AppSpacing.s2,
          runSpacing: AppSpacing.s2,
          children: [
            AppSelectionChip(
              key: const ValueKey('consent-yes'),
              label: AppStrings.guardianConsentYes.en,
              selected: value == 'opted_in',
              onSelected: () => onChanged('opted_in'),
            ),
            AppSelectionChip(
              key: const ValueKey('consent-no'),
              label: AppStrings.guardianConsentNo.en,
              selected: value == 'opted_out',
              onSelected: () => onChanged('opted_out'),
            ),
          ],
        ),
        if (showError && value == null)
          Padding(
            padding: const EdgeInsetsDirectional.only(top: AppSpacing.s2),
            child: Text(
              AppStrings.guardianConsentRequired.ur,
              key: const ValueKey('consent-error'),
              textDirection: TextDirection.rtl,
              style: AppTypography.urduLabel.copyWith(color: AppColors.error),
            ),
          ),
      ],
    );
  }
}

class GuardianConsentHistoryList extends StatelessWidget {
  const GuardianConsentHistoryList({super.key, required this.history});

  final List<GuardianConsentRecordDto> history;

  @override
  Widget build(BuildContext context) {
    if (history.isEmpty) return const SizedBox.shrink();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          AppStrings.guardianConsentHistory.en,
          style: AppTypography.caption.copyWith(
            color: AppColors.textTertiary,
            fontWeight: FontWeight.w700,
          ),
        ),
        Text(
          AppStrings.guardianConsentHistory.ur,
          textDirection: TextDirection.rtl,
          style: AppTypography.urduLabel,
        ),
        for (final r in history)
          Padding(
            padding: const EdgeInsetsDirectional.only(top: AppSpacing.s1),
            child: Text(
              '${r.isOptIn ? AppStrings.guardianConsentAllowed.en : AppStrings.guardianConsentBlocked.en}'
              ' · ${AppDateFormatter.formatDate(r.recordedAt)}'
              '${r.withdrawnAt != null ? ' · ${AppStrings.guardianConsentWithdrawn.en} ${AppDateFormatter.formatDate(r.withdrawnAt)}' : ''}',
              style: AppTypography.bodySmall.copyWith(
                color: AppColors.textSecondary,
              ),
            ),
          ),
      ],
    );
  }
}

class GuardianSiblingsNotice extends StatelessWidget {
  const GuardianSiblingsNotice({super.key, required this.students});

  final List<SamePhoneStudentDto> students;

  @override
  Widget build(BuildContext context) {
    if (students.isEmpty) return const SizedBox.shrink();
    return Container(
      key: const ValueKey('siblings-notice'),
      padding: const EdgeInsets.all(AppSpacing.s3),
      decoration: BoxDecoration(
        color: AppColors.warningSubtle,
        borderRadius: BorderRadius.circular(AppRadius.md),
        border: Border.all(color: AppColors.warning.withValues(alpha: 0.4)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            AppStrings.guardianSiblingsTitle.en,
            style: AppTypography.bodySmall.copyWith(
              fontWeight: FontWeight.w600,
            ),
          ),
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: Text(
              AppStrings.guardianSiblingsTitle.ur,
              textDirection: TextDirection.rtl,
              style: AppTypography.urduBody,
            ),
          ),
          for (final s in students)
            Text(s.fullName, style: AppTypography.bodySmall),
          const SizedBox(height: AppSpacing.s1),
          Text(
            AppStrings.guardianSiblingsNote.ur,
            textDirection: TextDirection.rtl,
            style: AppTypography.urduLabel.copyWith(
              color: AppColors.textSecondary,
            ),
          ),
        ],
      ),
    );
  }
}
