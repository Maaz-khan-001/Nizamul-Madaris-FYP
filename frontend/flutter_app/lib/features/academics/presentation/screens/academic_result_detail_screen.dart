import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../app/route_guards.dart';
import '../../../../core/utils/date_formatter.dart';
import '../../../../core/utils/student_name_label.dart';
import '../../../../localization/app_strings.dart';
import '../../../../shared/widgets/ui/ui.dart';
import '../../../../theme/app_theme_tokens.dart';
import '../../../tenant/presentation/widgets/tenant_subpage_header.dart';
import '../../data/models/academic_dto.dart';
import '../providers/academic_providers.dart';
import '../academic_feedback.dart';

class AcademicResultDetailScreen extends ConsumerStatefulWidget {
  const AcademicResultDetailScreen({
    super.key,
    required this.submissionId,
    this.track = 'dars_e_nizami',
  });

  final String submissionId;
  final String track;

  @override
  ConsumerState<AcademicResultDetailScreen> createState() =>
      _AcademicResultDetailScreenState();
}

class _AcademicResultDetailScreenState
    extends ConsumerState<AcademicResultDetailScreen> {
  final _searchController = TextEditingController();
  String _filterStatus = 'all';
  String _sortBy = 'position';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _showExportBottomSheet(
    BuildContext context,
    AcademicResultSubmissionDto submission,
  ) {
    Future<dynamic>.value();
  }

  @override
  Widget build(BuildContext context) {
    final detailAsync = ref.watch(
      academicResultDetailProvider((
        id: widget.submissionId,
        track: widget.track,
      )),
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const TenantSubpageHeader(
          fallbackRoute: Routes.tenantAcademicsResults,
          titleEn: 'Result Sheet Details',
          titleUr: 'امتحانی رزلٹ شیٹ کی تفصیلات',
        ),
        Expanded(
          child: ColoredBox(
            color: AppColors.surfaceCanvas,
            child: detailAsync.when(
              loading: () => const Center(
                child: CircularProgressIndicator(color: AppColors.primary),
              ),
              error: (err, _) => Center(
                child: Padding(
                  padding: const EdgeInsets.all(AppSpacing.s6),
                  child: AppErrorState(
                    title: 'Failed to load result sheet',
                    subtitle: AcademicFeedback.load(err, record: 'result'),
                    onRetry: () => ref.invalidate(
                      academicResultDetailProvider((
                        id: widget.submissionId,
                        track: widget.track,
                      )),
                    ),
                  ),
                ),
              ),
              data: (submission) {
                final oldRecord = submission.isOldRecord;
                final isDarsENizami = submission.track == 'dars_e_nizami';
                final trackColor = isDarsENizami
                    ? AppColors.primary
                    : const Color(0xFF1E6091);

                var entries = List<AcademicResultEntryDto>.from(
                  submission.entries,
                );

                if (_searchController.text.isNotEmpty) {
                  final q = _searchController.text.toLowerCase().trim();
                  entries = entries.where((e) {
                    final matchName = e.studentName.toLowerCase().contains(q);
                    final matchRoll = (e.studentRollNumber ?? '')
                        .toLowerCase()
                        .contains(q);
                    return matchName || matchRoll;
                  }).toList();
                }

                if (_filterStatus == 'passed') {
                  entries = entries.where((e) => e.isPassed).toList();
                } else if (_filterStatus == 'failed') {
                  entries = entries.where((e) => !e.isPassed).toList();
                }

                if (_sortBy == 'name') {
                  entries.sort(
                    (a, b) => a.studentName.compareTo(b.studentName),
                  );
                } else if (_sortBy == 'roll_number') {
                  entries.sort(
                    (a, b) => (a.studentRollNumber ?? '').compareTo(
                      b.studentRollNumber ?? '',
                    ),
                  );
                } else if (_sortBy == 'percentage') {
                  entries.sort((a, b) => b.percentage.compareTo(a.percentage));
                } else {
                  entries.sort((a, b) {
                    final posA = a.positionInClass ?? 9999;
                    final posB = b.positionInClass ?? 9999;
                    return posA.compareTo(posB);
                  });
                }

                final totalGraded = submission.entries.length;
                final totalPassed = submission.entries
                    .where((e) => e.isPassed)
                    .length;
                final totalFailed = totalGraded - totalPassed;
                final highestPercentage = submission.entries.isNotEmpty
                    ? submission.entries
                          .map((e) => e.percentage)
                          .reduce((a, b) => a > b ? a : b)
                    : 0.0;

                return RefreshIndicator(
                  onRefresh: () async {
                    ref.invalidate(
                      academicResultDetailProvider((
                        id: widget.submissionId,
                        track: widget.track,
                      )),
                    );
                  },
                  child: ListView(
                    padding: const EdgeInsets.all(AppSpacing.s4),
                    children: [
                      Container(
                        padding: const EdgeInsets.all(AppSpacing.s5),
                        decoration: BoxDecoration(
                          color: AppColors.surfaceDefault,
                          borderRadius: BorderRadius.circular(AppRadius.xl),
                          border: Border.all(color: AppColors.borderDefault),
                          boxShadow: AppElevation.restingCard,
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Wrap(
                              alignment: WrapAlignment.spaceBetween,
                              crossAxisAlignment: WrapCrossAlignment.center,
                              spacing: AppSpacing.s2,
                              runSpacing: AppSpacing.s2,
                              children: [
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: AppSpacing.s3,
                                    vertical: AppSpacing.s1,
                                  ),
                                  decoration: BoxDecoration(
                                    color: trackColor.withValues(alpha: 0.1),
                                    borderRadius: BorderRadius.circular(
                                      AppRadius.sm,
                                    ),
                                    border: Border.all(
                                      color: trackColor.withValues(alpha: 0.25),
                                    ),
                                  ),
                                  child: Wrap(
                                    crossAxisAlignment:
                                        WrapCrossAlignment.center,
                                    spacing: AppSpacing.s1,
                                    runSpacing: AppSpacing.s1,
                                    children: [
                                      Icon(
                                        isDarsENizami
                                            ? Icons.auto_stories_rounded
                                            : Icons.school_rounded,
                                        size: 14,
                                        color: trackColor,
                                      ),
                                      Text(
                                        isDarsENizami
                                            ? 'Dars-e-Nizami (درس نظامی)'
                                            : 'School Track (سکول)',
                                        style: AppTypography.caption.copyWith(
                                          color: trackColor,
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                const AppStatusBadge(
                                  label: 'Locked',
                                  type: BadgeType.inactive,
                                ),
                              ],
                            ),
                            const SizedBox(height: AppSpacing.s4),

                            Text(
                              submission.targetTitle,
                              style: AppTypography.h2.copyWith(
                                color: AppColors.textPrimary,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            if (oldRecord) ...[
                              const SizedBox(height: AppSpacing.s2),
                              AppStatusBadge(
                                label: AcademicStrings.both(
                                  AcademicStrings.oldRecord,
                                ),
                                type: BadgeType.inactive,
                              ),
                              const SizedBox(height: AppSpacing.s1),
                              Text(
                                AcademicStrings.oldRecordHint.ur,
                                style: AppTypography.caption.copyWith(
                                  color: AppColors.textSecondary,
                                ),
                              ),
                            ],
                            const SizedBox(height: 2),
                            Text(
                              'Academic Year: ${submission.academicYear} • Term: ${submission.term.toUpperCase()}',
                              style: AppTypography.body.copyWith(
                                color: AppColors.textSecondary,
                              ),
                            ),
                            const SizedBox(height: AppSpacing.s4),
                            const Divider(
                              height: 1,
                              color: AppColors.borderDefault,
                            ),
                            const SizedBox(height: AppSpacing.s4),

                            Wrap(
                              spacing: AppSpacing.s6,
                              runSpacing: AppSpacing.s2,
                              children: [
                                _MetaDetail(
                                  icon: Icons.person_outline_rounded,
                                  label: 'Submitted By',
                                  value:
                                      submission.submittedByName ?? 'Faculty',
                                ),
                                _MetaDetail(
                                  icon: Icons.lock_clock_outlined,
                                  label: 'Locked At',
                                  value: submission.lockedAt != null
                                      ? AppDateFormatter.formatDate(
                                          submission.lockedAt!,
                                        )
                                      : 'N/A',
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: AppSpacing.s4),

                      LayoutBuilder(
                        builder: (context, constraints) {
                          final isWide = constraints.maxWidth > 600;
                          final items = [
                            _KpiCard(
                              label: 'Total Graded',
                              value: totalGraded.toString(),
                              color: AppColors.textPrimary,
                              icon: Icons.groups_outlined,
                            ),
                            _KpiCard(
                              label: 'Passed',
                              value: totalPassed.toString(),
                              color: AppColors.success,
                              icon: Icons.check_circle_outline_rounded,
                            ),
                            _KpiCard(
                              label: 'Failed',
                              value: totalFailed.toString(),
                              color: AppColors.error,
                              icon: Icons.cancel_outlined,
                            ),
                            _KpiCard(
                              label: 'Class Avg',
                              value:
                                  '${submission.averagePercentage.toStringAsFixed(1)}%',
                              color: AppColors.primary,
                              icon: Icons.trending_up_rounded,
                            ),
                            _KpiCard(
                              label: 'Top Score',
                              value: '${highestPercentage.toStringAsFixed(1)}%',
                              color: const Color(0xFF1E6091),
                              icon: Icons.emoji_events_outlined,
                            ),
                          ];

                          if (isWide) {
                            return Row(
                              children: [
                                for (var i = 0; i < items.length; i++) ...[
                                  if (i > 0)
                                    const SizedBox(width: AppSpacing.s2),
                                  Expanded(child: items[i]),
                                ],
                              ],
                            );
                          }

                          return Wrap(
                            spacing: AppSpacing.s2,
                            runSpacing: AppSpacing.s2,
                            children: items
                                .map(
                                  (item) => SizedBox(
                                    width:
                                        (constraints.maxWidth - AppSpacing.s4) /
                                        2,
                                    child: item,
                                  ),
                                )
                                .toList(),
                          );
                        },
                      ),
                      const SizedBox(height: AppSpacing.s3),

                      _GradeDistributionBar(
                        entries: submission.entries,
                        track: submission.track,
                      ),
                      const SizedBox(height: AppSpacing.s4),

                      Row(
                        children: [
                          Expanded(
                            child: AppTextField(
                              label: 'Search Student',
                              urduLabel: 'طالب علم تلاش کریں',
                              controller: _searchController,
                              hint: 'Search by name or roll number...',
                              leadingIcon: const Icon(
                                Icons.search_rounded,
                                color: AppColors.textTertiary,
                              ),
                              trailingIcon: _searchController.text.isNotEmpty
                                  ? IconButton(
                                      icon: const Icon(
                                        Icons.clear_rounded,
                                        color: AppColors.textTertiary,
                                      ),
                                      onPressed: () {
                                        _searchController.clear();
                                        setState(() {});
                                      },
                                    )
                                  : null,
                              onChanged: (_) => setState(() {}),
                            ),
                          ),
                          const SizedBox(width: AppSpacing.s2),
                          OutlinedButton.icon(
                            onPressed: () =>
                                _showExportBottomSheet(context, submission),
                            style: OutlinedButton.styleFrom(
                              foregroundColor: AppColors.textPrimary,
                              side: const BorderSide(
                                color: AppColors.borderDefault,
                              ),
                              padding: const EdgeInsets.symmetric(
                                horizontal: AppSpacing.s3,
                                vertical: AppSpacing.s3,
                              ),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(
                                  AppRadius.md,
                                ),
                              ),
                            ),
                            icon: const Icon(
                              Icons.picture_as_pdf_outlined,
                              size: 16,
                              color: AppColors.error,
                            ),
                            label: const Text('Export'),
                          ),
                        ],
                      ),
                      const SizedBox(height: AppSpacing.s3),

                      SingleChildScrollView(
                        scrollDirection: Axis.horizontal,
                        child: Row(
                          children: [
                            Text(
                              'FILTER: ',
                              style: AppTypography.caption.copyWith(
                                color: AppColors.textTertiary,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            _FilterButton(
                              label: 'All (${submission.entries.length})',
                              selected: _filterStatus == 'all',
                              onTap: () =>
                                  setState(() => _filterStatus = 'all'),
                            ),
                            const SizedBox(width: AppSpacing.s2),
                            _FilterButton(
                              label: 'Passed ($totalPassed)',
                              selected: _filterStatus == 'passed',
                              onTap: () =>
                                  setState(() => _filterStatus = 'passed'),
                            ),
                            const SizedBox(width: AppSpacing.s2),
                            _FilterButton(
                              label: 'Failed ($totalFailed)',
                              selected: _filterStatus == 'failed',
                              onTap: () =>
                                  setState(() => _filterStatus = 'failed'),
                            ),
                            const SizedBox(width: AppSpacing.s4),
                            Container(
                              width: 1,
                              height: 18,
                              color: AppColors.borderDefault,
                            ),
                            const SizedBox(width: AppSpacing.s4),
                            Text(
                              'SORT: ',
                              style: AppTypography.caption.copyWith(
                                color: AppColors.textTertiary,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            _SortButton(
                              label: 'Rank',
                              selected: _sortBy == 'position',
                              onTap: () => setState(() => _sortBy = 'position'),
                            ),
                            const SizedBox(width: AppSpacing.s1),
                            _SortButton(
                              label: 'Roll No',
                              selected: _sortBy == 'roll_number',
                              onTap: () =>
                                  setState(() => _sortBy = 'roll_number'),
                            ),
                            const SizedBox(width: AppSpacing.s1),
                            _SortButton(
                              label: 'Percentage',
                              selected: _sortBy == 'percentage',
                              onTap: () =>
                                  setState(() => _sortBy = 'percentage'),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: AppSpacing.s4),

                      if (entries.isEmpty)
                        Container(
                          padding: const EdgeInsets.all(AppSpacing.s8),
                          decoration: BoxDecoration(
                            color: AppColors.surfaceDefault,
                            borderRadius: BorderRadius.circular(AppRadius.lg),
                            border: Border.all(color: AppColors.borderDefault),
                          ),
                          child: Center(
                            child: Text(
                              'No student records match the search or filter criteria.',
                              style: AppTypography.bodySmall.copyWith(
                                color: AppColors.textSecondary,
                              ),
                            ),
                          ),
                        )
                      else ...[
                        for (var i = 0; i < entries.length; i++) ...[
                          _StudentResultDetailCard(
                            entry: entries[i],
                            displayName: studentListName(
                              name: entries[i].studentName,
                              fatherName: entries[i].fatherName,
                              repeated: repeatedStudentNames(
                                entries.map((e) => e.studentName),
                              ),
                            ),
                            index: i + 1,
                          ),
                          const SizedBox(height: AppSpacing.s3),
                        ],
                      ],
                    ],
                  ),
                );
              },
            ),
          ),
        ),
      ],
    );
  }
}

class _MetaDetail extends StatelessWidget {
  const _MetaDetail({
    required this.icon,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 16, color: AppColors.textTertiary),
        const SizedBox(width: AppSpacing.s1),
        Flexible(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                label,
                style: AppTypography.caption.copyWith(
                  color: AppColors.textTertiary,
                  fontSize: 10,
                ),
              ),
              Text(
                value,
                style: AppTypography.bodySmall.copyWith(
                  color: AppColors.textPrimary,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _KpiCard extends StatelessWidget {
  const _KpiCard({
    required this.label,
    required this.value,
    required this.color,
    required this.icon,
  });

  final String label;
  final String value;
  final Color color;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.s3,
        vertical: AppSpacing.s3,
      ),
      decoration: BoxDecoration(
        color: AppColors.surfaceDefault,
        borderRadius: BorderRadius.circular(AppRadius.lg),
        border: Border.all(color: AppColors.borderDefault),
        boxShadow: AppElevation.restingCard,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, size: 14, color: color),
              const SizedBox(width: 4),
              Expanded(
                child: Text(
                  label,
                  style: AppTypography.caption.copyWith(
                    color: AppColors.textSecondary,
                    fontSize: 11,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            value,
            style: AppTypography.h3.copyWith(
              color: color,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}

class _FilterButton extends StatelessWidget {
  const _FilterButton({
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

class _SortButton extends StatelessWidget {
  const _SortButton({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(AppRadius.sm),
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.s2,
          vertical: AppSpacing.s1,
        ),
        child: Text(
          label,
          style: AppTypography.caption.copyWith(
            color: selected ? AppColors.primary : AppColors.textSecondary,
            fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
            decoration: selected ? TextDecoration.underline : null,
          ),
        ),
      ),
    );
  }
}

class _StudentResultDetailCard extends StatelessWidget {
  const _StudentResultDetailCard({
    required this.entry,
    required this.index,
    required this.displayName,
  });

  final String displayName;
  final AcademicResultEntryDto entry;
  final int index;

  @override
  Widget build(BuildContext context) {
    final isPass = entry.isPassed;

    return Container(
      padding: const EdgeInsets.all(AppSpacing.s4),
      decoration: BoxDecoration(
        color: AppColors.surfaceDefault,
        borderRadius: BorderRadius.circular(AppRadius.lg),
        border: Border.all(
          color: isPass
              ? AppColors.borderDefault
              : AppColors.error.withValues(alpha: 0.3),
        ),
        boxShadow: AppElevation.restingCard,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              CircleAvatar(
                radius: 16,
                backgroundColor: isPass
                    ? AppColors.primarySubtle
                    : AppColors.errorSubtle,
                child: Text(
                  entry.positionInClass != null
                      ? '#${entry.positionInClass}'
                      : '$index',
                  style: TextStyle(
                    color: isPass ? AppColors.primary : AppColors.error,
                    fontWeight: FontWeight.w700,
                    fontSize: 12,
                  ),
                ),
              ),
              const SizedBox(width: AppSpacing.s3),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      displayName,
                      style: AppTypography.body.copyWith(
                        color: AppColors.textPrimary,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    Text(
                      'Roll No: ${entry.studentRollNumber ?? 'N/A'}',
                      style: AppTypography.caption.copyWith(
                        color: AppColors.textSecondary,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.s1),
                    Align(
                      alignment: AlignmentDirectional.centerStart,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: AppSpacing.s3,
                          vertical: AppSpacing.s1,
                        ),
                        decoration: BoxDecoration(
                          color: isPass
                              ? AppColors.successSubtle
                              : AppColors.errorSubtle,
                          borderRadius: BorderRadius.circular(AppRadius.pill),
                          border: Border.all(
                            color: isPass
                                ? AppColors.success.withValues(alpha: 0.3)
                                : AppColors.error.withValues(alpha: 0.3),
                          ),
                        ),
                        child: Text(
                          entry.effectiveGrade,
                          style: AppTypography.caption.copyWith(
                            color: isPass ? AppColors.success : AppColors.error,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.s3),
          const Divider(height: 1, color: AppColors.borderDefault),
          const SizedBox(height: AppSpacing.s3),

          Wrap(
            spacing: AppSpacing.s2,
            runSpacing: AppSpacing.s2,
            children: [
              for (final mark in entry.marks)
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.s2,
                    vertical: AppSpacing.s1,
                  ),
                  decoration: BoxDecoration(
                    color: mark.isPassing
                        ? AppColors.surfaceCanvas
                        : AppColors.errorSubtle,
                    borderRadius: BorderRadius.circular(AppRadius.sm),
                    border: Border.all(
                      color: mark.isPassing
                          ? AppColors.borderDefault
                          : AppColors.error.withValues(alpha: 0.3),
                    ),
                  ),
                  child: Wrap(
                    crossAxisAlignment: WrapCrossAlignment.center,
                    spacing: 2,
                    runSpacing: 2,
                    children: [
                      Text(
                        '${mark.subjectName}: ',
                        style: AppTypography.caption.copyWith(
                          color: AppColors.textSecondary,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      Text(
                        '${mark.marksObtained.toStringAsFixed(0)}/${mark.totalMarks.toStringAsFixed(0)}',
                        style: AppTypography.caption.copyWith(
                          color: mark.isPassing
                              ? AppColors.textPrimary
                              : AppColors.error,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                ),
            ],
          ),
          const SizedBox(height: AppSpacing.s3),

          Wrap(
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: AppSpacing.s2,
            runSpacing: AppSpacing.s2,
            children: [
              Wrap(
                crossAxisAlignment: WrapCrossAlignment.center,
                spacing: AppSpacing.s3,
                runSpacing: AppSpacing.s1,
                children: [
                  Text(
                    'Total: ${entry.totalMarksObtained.toStringAsFixed(0)} / ${entry.totalMarksPossible.toStringAsFixed(0)}',
                    style: AppTypography.caption.copyWith(
                      fontWeight: FontWeight.w600,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  Text(
                    'Percentage: ${entry.percentage.toStringAsFixed(1)}%',
                    style: AppTypography.caption.copyWith(
                      fontWeight: FontWeight.w700,
                      color: isPass ? AppColors.success : AppColors.error,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _GradeDistributionBar extends StatelessWidget {
  const _GradeDistributionBar({required this.entries, required this.track});

  final List<AcademicResultEntryDto> entries;
  final String track;

  @override
  Widget build(BuildContext context) {
    if (entries.isEmpty) return const SizedBox.shrink();

    final isDarsENizami = track == 'dars_e_nizami';
    final total = entries.length;

    var mumtaz = 0;
    var jayyidJiddan = 0;
    var jayyid = 0;
    var maqbool = 0;
    var rasib = 0;

    for (final e in entries) {
      final p = e.percentage;
      if (p >= 80) {
        mumtaz++;
      } else if (p >= 70) {
        jayyidJiddan++;
      } else if (p >= 60) {
        jayyid++;
      } else if (p >= (isDarsENizami ? 50 : 40)) {
        maqbool++;
      } else {
        rasib++;
      }
    }

    return Container(
      padding: const EdgeInsets.all(AppSpacing.s4),
      decoration: BoxDecoration(
        color: AppColors.surfaceDefault,
        borderRadius: BorderRadius.circular(AppRadius.lg),
        border: Border.all(color: AppColors.borderDefault),
        boxShadow: AppElevation.restingCard,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(
                Icons.analytics_outlined,
                size: 16,
                color: AppColors.primary,
              ),
              const SizedBox(width: AppSpacing.s2),
              Expanded(
                child: Text(
                  'Grade Distribution / درجات کی تقسیم',
                  style: AppTypography.caption.copyWith(
                    fontWeight: FontWeight.w700,
                    color: AppColors.textPrimary,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.s3),

          ClipRRect(
            borderRadius: BorderRadius.circular(AppRadius.pill),
            child: SizedBox(
              height: 10,
              child: Row(
                children: [
                  if (mumtaz > 0)
                    Expanded(
                      flex: mumtaz,
                      child: Container(color: AppColors.success),
                    ),
                  if (jayyidJiddan > 0)
                    Expanded(
                      flex: jayyidJiddan,
                      child: Container(color: const Color(0xFF2A9D8F)),
                    ),
                  if (jayyid > 0)
                    Expanded(
                      flex: jayyid,
                      child: Container(color: const Color(0xFF1E6091)),
                    ),
                  if (maqbool > 0)
                    Expanded(
                      flex: maqbool,
                      child: Container(color: AppColors.warning),
                    ),
                  if (rasib > 0)
                    Expanded(
                      flex: rasib,
                      child: Container(color: AppColors.error),
                    ),
                ],
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.s3),

          Wrap(
            spacing: AppSpacing.s3,
            runSpacing: AppSpacing.s2,
            children: [
              _GradePill(
                label: isDarsENizami ? 'Mumtaz (ممتاز)' : 'A+',
                count: mumtaz,
                total: total,
                color: AppColors.success,
              ),
              _GradePill(
                label: isDarsENizami ? 'Jayyid Jiddan (جید جداً)' : 'A',
                count: jayyidJiddan,
                total: total,
                color: const Color(0xFF2A9D8F),
              ),
              _GradePill(
                label: isDarsENizami ? 'Jayyid (جید)' : 'B',
                count: jayyid,
                total: total,
                color: const Color(0xFF1E6091),
              ),
              _GradePill(
                label: isDarsENizami ? 'Maqbool (مقبول)' : 'C/D',
                count: maqbool,
                total: total,
                color: AppColors.warning,
              ),
              _GradePill(
                label: isDarsENizami ? 'Rasib (راسب)' : 'Fail',
                count: rasib,
                total: total,
                color: AppColors.error,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _GradePill extends StatelessWidget {
  const _GradePill({
    required this.label,
    required this.count,
    required this.total,
    required this.color,
  });

  final String label;
  final int count;
  final int total;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final pct = total > 0 ? (count / total) * 100 : 0.0;
    return Wrap(
      crossAxisAlignment: WrapCrossAlignment.center,
      spacing: 4,
      runSpacing: 2,
      children: [
        Container(
          width: 8,
          height: 8,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        Text(
          '$label: $count (${pct.toStringAsFixed(0)}%)',
          style: AppTypography.caption.copyWith(
            color: AppColors.textSecondary,
            fontSize: 11,
          ),
        ),
      ],
    );
  }
}
