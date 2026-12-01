import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../app/route_guards.dart';
import '../../../../core/utils/date_formatter.dart';
import '../../../../localization/app_strings.dart';
import '../../../../shared/widgets/ui/ui.dart';
import '../../../../theme/app_theme_tokens.dart';
import '../../../tenant/presentation/widgets/tenant_layout.dart';
import '../../data/models/exam_dto.dart';
import '../providers/examination_providers.dart';
import '../examination_feedback.dart';

class ExamDetailScreen extends ConsumerWidget {
  const ExamDetailScreen({super.key, required this.examId});

  final String examId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final examAsync = ref.watch(examinationDetailProvider(examId));
    return examAsync.when(
      loading: () => const TenantScrollBody(child: _DetailLoading()),
      error: (error, _) => TenantScrollBody(
        child: AppErrorState(
          title: 'Could not load exam detail',
          subtitle: ExaminationFeedback.load(error).subtitle,
          onRetry: () => ref.invalidate(examinationDetailProvider(examId)),
        ),
      ),
      data: (exam) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          TenantSubpageHeader(
            fallbackRoute: Routes.tenantExaminations,
            titleEn: 'Exam Detail — ${exam.name}',
            titleUr: 'امتحان کی تفصیل',
          ),
          Expanded(
            child: TenantScrollBody(
              onRefresh: () async =>
                  ref.invalidate(examinationDetailProvider(examId)),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _ReadOnlyBanner(status: exam.status),
                  const SizedBox(height: AppSpacing.s4),
                  _ExamOverviewCard(exam: exam),
                  const SizedBox(height: AppSpacing.s4),
                  _DetailCard(
                    title: 'TIMETABLE',
                    child: exam.timetableEntries.isEmpty
                        ? const AppEmptyState(
                            title: 'No timetable entries',
                            subtitle:
                                'This exam does not have a subject-wise timetable.',
                            icon: Icons.event_note_outlined,
                          )
                        : _ReadOnlyTimetable(entries: exam.timetableEntries),
                  ),
                  const SizedBox(height: AppSpacing.s4),
                  _DetailCard(
                    title: 'LINKED RESULT SUBMISSIONS',
                    child: exam.linkedResultSubmissions.isEmpty
                        ? AppEmptyState(
                            title: 'No linked result submissions',
                            subtitle: exam.status == 'cancelled'
                                ? 'Cancelled exams cannot have linked result entries.'
                                : 'No result submissions are linked to this exam yet.',
                            icon: Icons.assignment_outlined,
                          )
                        : Column(
                            children: [
                              for (final result
                                  in exam.linkedResultSubmissions) ...[
                                _ResultSummaryCard(result: result),
                                const SizedBox(height: AppSpacing.s3),
                              ],
                            ],
                          ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ReadOnlyBanner extends StatelessWidget {
  const _ReadOnlyBanner({required this.status});
  final String status;

  @override
  Widget build(BuildContext context) {
    final (icon, title, description, color, background) = switch (status) {
      'completed' => (
        Icons.lock_outline_rounded,
        'Completed exam — read-only',
        'All exam fields, timetable entries, and linked results are locked for viewing.',
        AppColors.info,
        AppColors.infoSubtle,
      ),
      'cancelled' => (
        Icons.cancel_outlined,
        'Cancelled exam — read-only',
        'The exam is cancelled. No new result submissions can be linked.',
        AppColors.error,
        AppColors.errorSubtle,
      ),
      _ => (
        Icons.visibility_outlined,
        'Exam overview',
        'This page is a read-only summary. Use Edit Exam or Manage Timetable from the exam list for changes.',
        AppColors.primary,
        AppColors.primarySubtle,
      ),
    };
    return Container(
      padding: const EdgeInsets.all(AppSpacing.s4),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(AppRadius.lg),
        border: Border.all(color: color.withValues(alpha: 0.35)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: color),
          const SizedBox(width: AppSpacing.s3),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: AppTypography.h6.copyWith(
                    color: AppColors.textPrimary,
                  ),
                ),
                const SizedBox(height: AppSpacing.s1),
                Text(
                  description,
                  style: AppTypography.bodySmall.copyWith(
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _ExamOverviewCard extends StatelessWidget {
  const _ExamOverviewCard({required this.exam});

  final ExamDto exam;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(AppSpacing.s6),
    decoration: AppSurfaces.card(emphasized: true),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        LayoutBuilder(
          builder: (context, constraints) {
            final narrow = constraints.maxWidth < 480;
            final icon = Container(
              padding: const EdgeInsets.all(AppSpacing.s3),
              decoration: BoxDecoration(
                color: AppColors.primarySubtle,
                borderRadius: BorderRadius.circular(AppRadius.lg),
              ),
              child: const Icon(
                Icons.description_outlined,
                color: AppColors.primary,
              ),
            );
            final details = Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(exam.name, style: AppTypography.h3),
                const SizedBox(height: AppSpacing.s1),
                Text(
                  '${exam.examTypeLabel} · ${exam.trackLabel}',
                  style: AppTypography.bodySmall.copyWith(
                    color: AppColors.textSecondary,
                  ),
                ),
                if (exam.phaseLabel != null)
                  Text(
                    '${exam.sessionLabel} · ${exam.phaseLabel}',
                    style: AppTypography.bodySmall.copyWith(
                      color: AppColors.textSecondary,
                    ),
                  ),
                if (exam.cancelReason.isNotEmpty)
                  Text(
                    '${ExamStrings.cancelReasonLabel.en}: ${exam.cancelReason}',
                    style: AppTypography.bodySmall.copyWith(
                      color: AppColors.error,
                    ),
                  ),
              ],
            );
            final badge = AppStatusBadge(
              label: exam.statusLabel,
              type: _statusBadgeType(exam.status),
            );
            if (narrow) {
              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  icon,
                  const SizedBox(height: AppSpacing.s3),
                  details,
                  const SizedBox(height: AppSpacing.s3),
                  badge,
                ],
              );
            }
            return Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                icon,
                const SizedBox(width: AppSpacing.s3),
                Expanded(child: details),
                const SizedBox(width: AppSpacing.s2),
                badge,
              ],
            );
          },
        ),
        const SizedBox(height: AppSpacing.s5),
        LayoutBuilder(
          builder: (context, constraints) {
            final columns =
                constraints.maxWidth >= TenantScreenScope.maxContentWidth / 2
                ? 2
                : 1;
            final width = columns == 2
                ? (constraints.maxWidth - AppSpacing.s3) / 2
                : constraints.maxWidth;
            return Wrap(
              spacing: AppSpacing.s3,
              runSpacing: AppSpacing.s3,
              children: [
                _OverviewField(
                  width: width,
                  icon: Icons.school_outlined,
                  label: 'Exam type',
                  value: exam.examTypeLabel,
                ),
                _OverviewField(
                  width: width,
                  icon: Icons.route_outlined,
                  label: 'Academic track',
                  value: exam.trackLabel,
                ),
                _OverviewField(
                  width: width,
                  icon: Icons.calendar_view_month_outlined,
                  label: 'Academic year',
                  value: exam.sessionLabel,
                ),
                _OverviewField(
                  width: width,
                  icon: Icons.date_range_outlined,
                  label: 'Exam dates',
                  value: exam.dateRange,
                ),
              ],
            );
          },
        ),
        const SizedBox(height: AppSpacing.s5),
        Text(
          'APPLICABLE DARJAAT / CLASSES',
          style: AppTypography.caption.copyWith(
            color: AppColors.textSecondary,
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: AppSpacing.s2),
        LayoutBuilder(
          builder: (context, constraints) => Wrap(
            spacing: AppSpacing.s2,
            runSpacing: AppSpacing.s2,
            children: [
              for (final scope in exam.applicableScopes)
                ConstrainedBox(
                  constraints: BoxConstraints(maxWidth: constraints.maxWidth),
                  child: Chip(
                    avatar: const Icon(
                      Icons.check_circle_outline_rounded,
                      size: 18,
                      color: AppColors.primary,
                    ),
                    label: Text(scope.label, overflow: TextOverflow.ellipsis),
                    backgroundColor: AppColors.primarySubtle,
                    side: const BorderSide(
                      color: AppColors.primarySubtleBorder,
                    ),
                  ),
                ),
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.s5),
        Row(
          children: [
            Expanded(
              child: _SummaryCount(
                value: exam.timetableEntryCount.toString(),
                label: 'Timetable entries',
              ),
            ),
            const SizedBox(width: AppSpacing.s3),
            Expanded(
              child: _SummaryCount(
                value: exam.linkedResultSubmissionCount.toString(),
                label: 'Linked results',
              ),
            ),
          ],
        ),
      ],
    ),
  );
}

class _OverviewField extends StatelessWidget {
  const _OverviewField({
    required this.width,
    required this.icon,
    required this.label,
    required this.value,
  });

  final double width;
  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) => SizedBox(
    width: width,
    child: Container(
      padding: const EdgeInsets.all(AppSpacing.s3),
      decoration: BoxDecoration(
        color: AppColors.surfaceSunken,
        borderRadius: BorderRadius.circular(AppRadius.md),
      ),
      child: Row(
        children: [
          Icon(icon, color: AppColors.primary, size: 20),
          const SizedBox(width: AppSpacing.s2),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: AppTypography.caption.copyWith(
                    color: AppColors.textSecondary,
                  ),
                ),
                const SizedBox(height: AppSpacing.s1),
                Text(
                  value,
                  style: AppTypography.bodySmall.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    ),
  );
}

class _SummaryCount extends StatelessWidget {
  const _SummaryCount({required this.value, required this.label});
  final String value;
  final String label;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(AppSpacing.s3),
    decoration: BoxDecoration(
      color: AppColors.background,
      borderRadius: BorderRadius.circular(AppRadius.md),
      border: Border.all(color: AppColors.borderDefault),
    ),
    child: Column(
      children: [
        Text(value, style: AppTypography.h3.copyWith(color: AppColors.primary)),
        Text(
          label,
          textAlign: TextAlign.center,
          style: AppTypography.caption.copyWith(color: AppColors.textSecondary),
        ),
      ],
    ),
  );
}

class _DetailCard extends StatelessWidget {
  const _DetailCard({required this.title, required this.child});
  final String title;
  final Widget child;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(AppSpacing.s6),
    decoration: AppSurfaces.card(),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          title,
          style: AppTypography.h6.copyWith(color: AppColors.textSecondary),
        ),
        const SizedBox(height: AppSpacing.s4),
        child,
      ],
    ),
  );
}

class _ReadOnlyTimetable extends StatelessWidget {
  const _ReadOnlyTimetable({required this.entries});
  final List<ExamTimetableEntryDto> entries;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      if (constraints.maxWidth < TenantScreenScope.maxContentWidth / 2) {
        return Column(
          children: [
            for (final entry in entries) ...[
              _ReadOnlyTimetableCard(entry: entry),
              const SizedBox(height: AppSpacing.s3),
            ],
          ],
        );
      }
      return SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: DataTable(
          headingRowColor: WidgetStateProperty.all(AppColors.surfaceSunken),
          columns: const [
            DataColumn(label: Text('Date')),
            DataColumn(label: Text('Time')),
            DataColumn(label: Text('Subject')),
            DataColumn(label: Text('Darja/Class')),
            DataColumn(label: Text('Room')),
          ],
          rows: [
            for (final entry in entries)
              DataRow(
                cells: [
                  DataCell(Text(AppDateFormatter.formatDate(entry.examDate))),
                  DataCell(
                    Text(
                      '${_formatDisplayTime(entry.startTime)} — ${_formatDisplayTime(entry.endTime)}',
                    ),
                  ),
                  DataCell(Text(entry.subjectName)),
                  DataCell(Text(entry.scopeLabel)),
                  DataCell(Text(_detailRoomLabel(entry.roomNumber))),
                ],
              ),
          ],
        ),
      );
    },
  );
}

class _ReadOnlyTimetableCard extends StatelessWidget {
  const _ReadOnlyTimetableCard({required this.entry});
  final ExamTimetableEntryDto entry;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(AppSpacing.s4),
    decoration: BoxDecoration(
      color: AppColors.surfaceDefault,
      borderRadius: BorderRadius.circular(AppRadius.lg),
      border: Border.all(color: AppColors.borderDefault),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(entry.subjectName, style: AppTypography.h5),
        const SizedBox(height: AppSpacing.s3),
        _TimetableLine(
          icon: Icons.calendar_today_outlined,
          text: AppDateFormatter.formatDate(entry.examDate),
        ),
        const SizedBox(height: AppSpacing.s2),
        _TimetableLine(
          icon: Icons.schedule_outlined,
          text:
              '${_formatDisplayTime(entry.startTime)} — ${_formatDisplayTime(entry.endTime)}',
        ),
        const SizedBox(height: AppSpacing.s2),
        _TimetableLine(icon: Icons.layers_outlined, text: entry.scopeLabel),
        const SizedBox(height: AppSpacing.s2),
        _TimetableLine(
          icon: Icons.meeting_room_outlined,
          text: _detailRoomLabel(entry.roomNumber),
        ),
      ],
    ),
  );
}

class _TimetableLine extends StatelessWidget {
  const _TimetableLine({required this.icon, required this.text});
  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) => Row(
    children: [
      Icon(icon, size: 18, color: AppColors.textSecondary),
      const SizedBox(width: AppSpacing.s2),
      Expanded(
        child: Text(
          text,
          style: AppTypography.bodySmall.copyWith(
            color: AppColors.textSecondary,
          ),
        ),
      ),
    ],
  );
}

class _ResultSummaryCard extends StatelessWidget {
  const _ResultSummaryCard({required this.result});
  final ExamResultSubmissionSummaryDto result;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(AppSpacing.s4),
    decoration: BoxDecoration(
      border: Border.all(color: AppColors.borderDefault),
      borderRadius: BorderRadius.circular(AppRadius.md),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(result.scopeLabel, style: AppTypography.h6),
        const SizedBox(height: AppSpacing.s1),
        Text(
          'Submitted ${AppDateFormatter.formatDateTime(result.submittedAt)}${result.submittedByName == null ? '' : ' by ${result.submittedByName}'}',
          style: AppTypography.bodySmall.copyWith(
            color: AppColors.textSecondary,
          ),
        ),
        const SizedBox(height: AppSpacing.s2),
        Text(
          '${result.studentCount} students · ${result.passCount} pass · ${result.failCount} fail',
        ),
        const SizedBox(height: AppSpacing.s2),
        AppStatusBadge(
          label: result.status.isEmpty ? 'Submitted' : result.status,
          type: BadgeType.info,
        ),
      ],
    ),
  );
}

class _DetailLoading extends StatelessWidget {
  const _DetailLoading();
  @override
  Widget build(BuildContext context) => const Column(
    children: [
      AppSkeletonCard(),
      SizedBox(height: AppSpacing.s3),
      AppSkeletonCard(),
    ],
  );
}

BadgeType _statusBadgeType(String status) => switch (status) {
  'scheduled' => BadgeType.info,
  'active' => BadgeType.success,
  'completed' => BadgeType.inactive,
  'cancelled' => BadgeType.error,
  _ => BadgeType.draft,
};

String _formatDisplayTime(String? value) {
  return '';
}

String _detailRoomLabel(String? roomNumber) {
  final room = roomNumber?.trim() ?? '';
  return room.isEmpty ? 'Room not assigned' : 'Room $room';
}
