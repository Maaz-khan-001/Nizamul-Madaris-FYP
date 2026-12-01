import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../app/route_guards.dart';
import '../../../../providers/platform_providers.dart';
import '../../../../localization/app_strings.dart';
import '../../../../shared/widgets/ui/ui.dart';
import '../../../../theme/app_theme_tokens.dart';
import '../../../../core/utils/date_formatter.dart';
import '../../../tenant/presentation/widgets/tenant_layout.dart';
import '../../data/models/exam_dto.dart';
import '../../../../providers/app_providers.dart';
import '../providers/examination_providers.dart';
import '../../../tenant/presentation/providers/tenant_notifier.dart';
import '../examination_feedback.dart';
import '../services/exam_export_service.dart';
import '../../../../shared/widgets/form_pickers.dart';

class ExamTimetableScreen extends ConsumerStatefulWidget {
  const ExamTimetableScreen({super.key, required this.examId});

  final String examId;

  @override
  ConsumerState<ExamTimetableScreen> createState() =>
      _ExamTimetableScreenState();
}

enum _TimetableLayout { table, cards }

class _ExamTimetableScreenState extends ConsumerState<ExamTimetableScreen> {
  bool _working = false;
  final _searchController = TextEditingController();
  String? _scopeId;
  _TimetableLayout _layout = _TimetableLayout.table;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _refresh() {
    ref.invalidate(examinationDetailProvider(widget.examId));
    ref.invalidate(examinationsListProvider);
  }

  Future<void> _publish(ExamDto exam) async {}

  Future<void> _notifyNow(ExamDto exam) async {}

  Future<void> _deleteEntry(ExamDto exam, ExamTimetableEntryDto entry) async {}

  Future<void> _openEntryDialog(
    ExamDto exam, [
    ExamTimetableEntryDto? existing,
  ]) async {
    final saved = await Future<dynamic>.value();
    if (saved == true) _refresh();
  }

  @override
  Widget build(BuildContext context) {
    final rbac = ref.watch(rbacProvider);
    final hasManagementRole = rbac.isOwnerAdmin || rbac.isAcademicManager;
    final canManage = hasManagementRole && !rbac.isTenantWriteLocked;
    final tenantProfile = ref.watch(tenantProfileProvider).asData?.value;
    final institutionNameEn = tenantProfile?.publicName ?? 'NIZAM-UL-MADARIS';
    final institutionNameUr = tenantProfile?.publicNameUr.isNotEmpty == true
        ? tenantProfile!.publicNameUr
        : 'نظام المدارس';
    final examAsync = ref.watch(examinationDetailProvider(widget.examId));
    return examAsync.when(
      loading: () => const TenantScrollBody(child: _TimetableLoading()),
      error: (error, _) => TenantScrollBody(
        child: AppErrorState(
          title: 'Could not load timetable',
          subtitle: ExaminationFeedback.load(error).subtitle,
          onRetry: () =>
              ref.invalidate(examinationDetailProvider(widget.examId)),
        ),
      ),
      data: (exam) {
        final readOnly =
            !canManage ||
            exam.status == 'completed' ||
            exam.status == 'cancelled';
        final readOnlyReason = exam.status == 'completed'
            ? 'This exam is completed. Its timetable is read-only.'
            : exam.status == 'cancelled'
            ? 'This exam is cancelled. Its timetable cannot be changed.'
            : rbac.isTenantWriteLocked
            ? 'Timetable changes are disabled while the institution account is write-locked.'
            : !hasManagementRole
            ? 'Your role has read-only access to this timetable.'
            : null;
        final visibleEntries = _visibleEntries(exam);
        final conflictingEntryIds = _conflictingTimetableEntryIds(
          exam.timetableEntries,
        );
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            TenantSubpageHeader(
              fallbackRoute: Routes.tenantExamEdit(exam.id),
              titleEn: 'Exam Timetable — ${exam.name}',
              titleUr: 'امتحان کا ٹائم ٹیبل',
            ),
            Expanded(
              child: TenantScrollBody(
                onRefresh: () async => _refresh(),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    _ContextCard(exam: exam),
                    if (readOnlyReason != null) ...[
                      const SizedBox(height: AppSpacing.s4),
                      _InfoBanner(text: readOnlyReason),
                    ],
                    const SizedBox(height: AppSpacing.s4),
                    Container(
                      decoration: AppSurfaces.card(),
                      clipBehavior: Clip.hardEdge,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: AppSpacing.s6,
                              vertical: AppSpacing.s5,
                            ),
                            decoration: const BoxDecoration(
                              color: AppColors.surfaceSunken,
                              border: Border(
                                bottom: BorderSide(
                                  color: AppColors.borderDefault,
                                ),
                              ),
                            ),
                            child: _EntriesHeader(
                              entryCount: visibleEntries.length,
                              totalEntryCount: exam.timetableEntries.length,
                              enabled: !readOnly && !_working,
                              hasEntries: exam.timetableEntries.isNotEmpty,
                              onAdd: () => _openEntryDialog(exam),
                              onPrint: () => ExamExportService.printTimetable(
                                context,
                                exam,
                                institutionNameEn,
                                institutionNameUr,
                              ),
                              onDownload: () =>
                                  ExamExportService.downloadTimetablePdf(
                                    context,
                                    exam,
                                    institutionNameEn,
                                    institutionNameUr,
                                  ),
                            ),
                          ),
                          Padding(
                            padding: const EdgeInsets.all(AppSpacing.s6),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                _TimetableFilters(
                                  scopeLabel: exam.trackType == 'school'
                                      ? 'Class'
                                      : 'Darja',
                                  scopes: exam.applicableScopes,
                                  selectedScopeId: _scopeId,
                                  searchController: _searchController,
                                  layout: _layout,
                                  onScopeChanged: (value) => setState(() {
                                    _scopeId = value;

                                    if (value != null) {
                                      _layout = _TimetableLayout.table;
                                    }
                                  }),
                                  onLayoutChanged: (value) =>
                                      setState(() => _layout = value),
                                  onSearchChanged: (_) => setState(() {}),
                                ),
                                const SizedBox(height: AppSpacing.s3),
                                _InfoBanner(
                                  text:
                                      'ہر اندراج امتحان کی تاریخ کے اندر ہونا ضروری ہے۔ ایک ہی درجہ/کلاس یا کمرے کے لیے متصادم اوقات کی اجازت نہیں ہے۔',
                                ),
                                if (conflictingEntryIds.isNotEmpty) ...[
                                  const SizedBox(height: AppSpacing.s3),
                                  _ConflictBanner(
                                    count: conflictingEntryIds.length,
                                  ),
                                ],
                                const SizedBox(height: AppSpacing.s4),
                                if (exam.timetableEntries.isEmpty)
                                  _TimetableEmptyState(
                                    canAdd: !readOnly && !_working,
                                    readOnlyReason: readOnlyReason,
                                    onAdd: () => _openEntryDialog(exam),
                                  )
                                else if (visibleEntries.isEmpty)
                                  const AppEmptyState(
                                    title: 'No matching timetable entries',
                                    subtitle:
                                        'Try another Darja/Class or search by subject, room, or scope.',
                                    icon: Icons.search_off_rounded,
                                  )
                                else
                                  _TimetableEntriesView(
                                    entries: visibleEntries,
                                    layout: _layout,
                                    readOnly: readOnly || _working,
                                    conflictingEntryIds: conflictingEntryIds,
                                    onEdit: (entry) =>
                                        _openEntryDialog(exam, entry),
                                    onDelete: (entry) =>
                                        _deleteEntry(exam, entry),
                                  ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: AppSpacing.s6),
                    if (hasManagementRole &&
                        exam.status != 'completed' &&
                        exam.status != 'cancelled')
                      Consumer(
                        builder: (context, ref, _) {
                          final isCompleteAsync = ref.watch(
                            _isTimetableCompleteProvider(exam),
                          );
                          final isComplete =
                              isCompleteAsync.asData?.value ?? false;
                          return _PublishPanel(
                            exam: exam,
                            canWrite: canManage,
                            working: _working,
                            hasConflicts: conflictingEntryIds.isNotEmpty,
                            isComplete: isComplete,
                            onPublish: () => _publish(exam),
                            onNotify: () => _notifyNow(exam),
                          );
                        },
                      ),
                  ],
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  List<ExamTimetableEntryDto> _visibleEntries(ExamDto exam) {
    return [];
  }
}

class _TimetableEntryDialog extends ConsumerStatefulWidget {
  const _TimetableEntryDialog({
    required this.exam,
    required this.existingEntries,
  }) : existing = null;

  final ExamDto exam;
  final List<ExamTimetableEntryDto> existingEntries;
  final ExamTimetableEntryDto? existing;

  @override
  ConsumerState<_TimetableEntryDialog> createState() =>
      _TimetableEntryDialogState();
}

class _TimetableEntryDialogState extends ConsumerState<_TimetableEntryDialog> {
  ExamApplicableScopeDto? _scope;
  String? _subjectId;
  DateTime? _date;
  TimeOfDay? _startTime;
  TimeOfDay? _endTime;
  bool _saving = false;
  String? _error;
  late final TextEditingController _roomNumberController;

  @override
  void initState() {
    super.initState();
    final old = widget.existing;
    _scope = widget.exam.applicableScopes
        .where(
          (scope) =>
              scope.darjaId == old?.darjaId &&
              scope.schoolClassId == old?.schoolClassId,
        )
        .firstOrNull;
    _scope ??= widget.exam.applicableScopes.isNotEmpty
        ? widget.exam.applicableScopes.first
        : null;
    _subjectId = old?.subjectId;
    _date = old?.examDate;
    _startTime = _parseTime(old?.startTime);
    _endTime = _parseTime(old?.endTime);
    _roomNumberController = TextEditingController(text: old?.roomNumber ?? '');
  }

  @override
  void dispose() {
    _roomNumberController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final subjectFuture = _scope == null
        ? null
        : ref.watch(_subjectsForScopeProvider((widget.exam, _scope!)));
    final hasConfiguredSubjects =
        subjectFuture?.asData?.value.isNotEmpty ?? false;
    final conflictMessage = _findLocalTimetableConflict(
      entries: widget.existingEntries,
      scope: _scope,
      date: _date,
      startTime: _startTime,
      endTime: _endTime,
      roomNumber: _roomNumberController.text,
      excludedEntryId: widget.existing?.id,
    );
    return AppModalDialog(
      title: widget.existing == null
          ? 'Add Timetable Entry'
          : 'Edit Timetable Entry',
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AppDropdown<String>(
            label: widget.exam.trackType == 'school' ? 'Class' : 'Darja',
            value: _scope?.id,
            items: [
              for (final scope in widget.exam.applicableScopes)
                DropdownMenuItem(value: scope.id, child: Text(scope.label)),
            ],
            onChanged: (id) => setState(() {
              _scope = widget.exam.applicableScopes
                  .where((scope) => scope.id == id)
                  .firstOrNull;
              _subjectId = null;
              _error = null;
            }),
          ),
          const SizedBox(height: AppSpacing.s3),
          if (subjectFuture == null)
            const Text('Choose an applicable darja or class first.')
          else
            subjectFuture.when(
              loading: () => const LinearProgressIndicator(),
              error: (error, _) => Text(
                ExaminationFeedback.load(error).subtitle,
                style: AppTypography.bodySmall.copyWith(color: AppColors.error),
              ),
              data: (subjects) => subjects.isEmpty
                  ? Container(
                      padding: const EdgeInsets.all(AppSpacing.s3),
                      decoration: BoxDecoration(
                        color: AppColors.warningSubtle,
                        borderRadius: BorderRadius.circular(AppRadius.md),
                        border: Border.all(color: AppColors.accent),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            '${_scope?.label ?? 'اس دائرہ کار'} کے لیے کوئی مضمون دستیاب نہیں ہے۔',
                            textDirection: TextDirection.rtl,
                            style: AppTypography.bodySmall.copyWith(
                              color: AppColors.textPrimary,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    )
                  : AppDropdown<String>(
                      label: 'Subject',
                      value: _subjectId,
                      items: [
                        for (final subject in subjects.where(
                          (s) =>
                              s.id == widget.existing?.subjectId ||
                              !widget.existingEntries.any(
                                (e) =>
                                    e.subjectId == s.id &&
                                    e.darjaId == _scope?.darjaId &&
                                    e.schoolClassId == _scope?.schoolClassId,
                              ),
                        ))
                          DropdownMenuItem(
                            value: subject.id,
                            child: Text(subject.localizedTitle),
                          ),
                      ],
                      onChanged: (value) => setState(() => _subjectId = value),
                    ),
            ),
          const SizedBox(height: AppSpacing.s3),
          _PickerButton(
            label: 'Date',
            value: _date == null
                ? 'Select date'
                : AppDateFormatter.formatDate(_date),
            onTap: _pickDate,
          ),
          const SizedBox(height: AppSpacing.s3),
          _PickerButton(
            label: 'Start Time',
            value: _startTime?.format(context) ?? 'Select time',
            onTap: () => _pickTime(isStart: true),
          ),
          const SizedBox(height: AppSpacing.s3),
          _PickerButton(
            label: 'End Time',
            value: _endTime?.format(context) ?? 'Select time',
            onTap: () => _pickTime(isStart: false),
          ),
          const SizedBox(height: AppSpacing.s3),
          AppTextField(
            label: 'Room Number',
            urduLabel: 'کمرہ نمبر',
            hint: 'For example, A-12',
            controller: _roomNumberController,
            validator: (value) => (value?.trim().length ?? 0) > 50
                ? 'Room number cannot exceed 50 characters.'
                : null,
            onChanged: (_) => setState(() => _error = null),
          ),
          if (conflictMessage != null) ...[
            const SizedBox(height: AppSpacing.s3),
            _InlineConflictWarning(text: conflictMessage),
          ],
          if (_error != null) ...[
            const SizedBox(height: AppSpacing.s3),
            Text(
              _error!,
              style: AppTypography.bodySmall.copyWith(color: AppColors.error),
            ),
          ],
        ],
      ),
      actions: [
        AppOutlineButton(
          label: 'Cancel',
          isSmall: true,
          onPressed: _saving ? null : () => Navigator.pop(context, false),
        ),
        AppPrimaryButton(
          label: 'Save',
          isSmall: true,
          isLoading: _saving,
          onPressed: hasConfiguredSubjects && conflictMessage == null
              ? _save
              : null,
        ),
      ],
    );
  }

  Future<void> _pickDate() async {
    final now = DateTime.now();
    final first = widget.exam.startDate ?? DateTime(now.year - 1);
    final last = widget.exam.endDate ?? DateTime(now.year + 1);
    final date = await Future<dynamic>.value();
    if (date != null && mounted) setState(() => _date = date);
  }

  Future<void> _pickTime({required bool isStart}) async {}

  Future<void> _save() async {}
}

final _subjectsForScopeProvider = FutureProvider.autoDispose
    .family<List<ExamSubjectOptionDto>, (ExamDto, ExamApplicableScopeDto)>((
      ref,
      input,
    ) async {
      final refs = await ref.watch(registrationReferenceDataProvider.future);
      return [
        for (final subject in refs.subjects)
          ExamSubjectOptionDto(
            id: subject.id,
            name: subject.name,
            nameUr: subject.nameUr,
          ),
      ];
    });

final _isTimetableCompleteProvider = FutureProvider.autoDispose
    .family<bool, ExamDto>((ref, exam) async {
      if (exam.applicableScopes.isEmpty) return false;

      for (final scope in exam.applicableScopes) {
        final subjects = await ref.watch(
          _subjectsForScopeProvider((exam, scope)).future,
        );
        if (subjects.isEmpty) return false;

        for (final subject in subjects) {
          final isScheduled = exam.timetableEntries.any((e) {
            final matchesScope = exam.trackType == 'school'
                ? e.schoolClassId == scope.schoolClassId
                : e.darjaId == scope.darjaId;
            return matchesScope && e.subjectId == subject.id;
          });
          if (!isScheduled) return false;
        }
      }
      return true;
    });

class _ContextCard extends StatelessWidget {
  const _ContextCard({required this.exam});
  final ExamDto exam;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(AppSpacing.s6),
    decoration: AppSurfaces.card(),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        LayoutBuilder(
          builder: (context, constraints) {
            final icon = Container(
              padding: const EdgeInsets.all(AppSpacing.s3),
              decoration: BoxDecoration(
                color: AppColors.primarySubtle,
                borderRadius: BorderRadius.circular(AppRadius.lg),
              ),
              child: const Icon(
                Icons.event_note_outlined,
                color: AppColors.primary,
              ),
            );
            final details = Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(exam.name, style: AppTypography.h4),
                const SizedBox(height: AppSpacing.s1),
                Text(
                  '${exam.examTypeLabel} · ${exam.sessionLabel}',
                  style: AppTypography.bodySmall.copyWith(
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            );
            final badge = AppStatusBadge(
              label: exam.statusLabel,
              type: _examStatusBadgeType(exam.status),
            );
            if (constraints.maxWidth < 480) {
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
            final wide =
                constraints.maxWidth >= TenantScreenScope.maxContentWidth / 2;
            final itemWidth = wide
                ? (constraints.maxWidth - AppSpacing.s3) / 2
                : constraints.maxWidth;
            return Wrap(
              spacing: AppSpacing.s3,
              runSpacing: AppSpacing.s3,
              children: [
                _ContextTile(
                  width: itemWidth,
                  icon: Icons.route_outlined,
                  label: 'Track',
                  value: exam.trackLabel,
                ),
                _ContextTile(
                  width: itemWidth,
                  icon: Icons.date_range_outlined,
                  label: 'Exam dates',
                  value: exam.dateRange,
                ),
                _ContextTile(
                  width: itemWidth,
                  icon: Icons.layers_outlined,
                  label: 'Applicable darjaat/classes',
                  value: exam.applicableScopeLabel,
                ),
                _ContextTile(
                  width: itemWidth,
                  icon: Icons.notifications_active_outlined,
                  label: 'Timetable state',
                  value: exam.timetablePublishedAt == null
                      ? 'Draft — students and staff not notified'
                      : 'Published — later changes send updates',
                ),
              ],
            );
          },
        ),
      ],
    ),
  );
}

class _ContextTile extends StatelessWidget {
  const _ContextTile({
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
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 18, color: AppColors.primary),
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

class _EntriesHeader extends StatelessWidget {
  const _EntriesHeader({
    required this.entryCount,
    required this.totalEntryCount,
    required this.enabled,
    required this.hasEntries,
    required this.onAdd,
    required this.onPrint,
    required this.onDownload,
  });

  final int entryCount;
  final int totalEntryCount;
  final bool enabled;
  final bool hasEntries;
  final VoidCallback onAdd;
  final VoidCallback onPrint;
  final VoidCallback onDownload;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      final title = Row(
        children: [
          Container(
            padding: const EdgeInsets.all(AppSpacing.s2),
            decoration: BoxDecoration(
              color: AppColors.primary,
              borderRadius: BorderRadius.circular(AppRadius.sm),
            ),
            child: const Icon(
              Icons.table_chart_rounded,
              color: AppColors.surfaceDefault,
              size: 20,
            ),
          ),
          const SizedBox(width: AppSpacing.s3),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('TIMETABLE ENTRIES', style: AppTypography.h6),
                const SizedBox(height: 2),
                Text(
                  entryCount == totalEntryCount
                      ? '$entryCount subject schedule${entryCount == 1 ? '' : 's'}'
                      : '$entryCount of $totalEntryCount subject schedules',
                  style: AppTypography.caption.copyWith(
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
        ],
      );
      final actions = Wrap(
        spacing: AppSpacing.s2,
        runSpacing: AppSpacing.s2,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          if (hasEntries) ...[
            AppOutlineButton(
              label: 'Print',
              urduLabel: 'پرنٹ کریں',
              isSmall: true,
              icon: const Icon(Icons.print_outlined, size: 16),
              onPressed: onPrint,
            ),
            AppOutlineButton(
              label: 'Download PDF',
              urduLabel: 'ڈاؤنلوڈ',
              isSmall: true,
              icon: const Icon(Icons.download_rounded, size: 16),
              onPressed: onDownload,
            ),
          ],
          AppPrimaryButton(
            label: 'Add Entry',
            urduLabel: 'نئی انٹری',
            isSmall: true,
            icon: const Icon(Icons.add_rounded, size: 18),
            onPressed: enabled ? onAdd : null,
          ),
        ],
      );
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          title,
          const SizedBox(height: AppSpacing.s3),
          actions,
        ],
      );
    },
  );
}

class _TimetableEmptyState extends StatelessWidget {
  const _TimetableEmptyState({
    required this.canAdd,
    required this.readOnlyReason,
    required this.onAdd,
  });

  final bool canAdd;
  final String? readOnlyReason;
  final VoidCallback onAdd;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(AppSpacing.s8),
    decoration: BoxDecoration(
      color: AppColors.surfaceSunken,
      borderRadius: BorderRadius.circular(AppRadius.lg),
      border: Border.all(color: AppColors.borderDefault),
    ),
    child: Column(
      children: [
        Container(
          padding: const EdgeInsets.all(AppSpacing.s4),
          decoration: const BoxDecoration(
            color: AppColors.primarySubtle,
            shape: BoxShape.circle,
          ),
          child: const Icon(
            Icons.calendar_month_outlined,
            color: AppColors.primary,
            size: 32,
          ),
        ),
        const SizedBox(height: AppSpacing.s4),
        Text('No timetable entries yet', style: AppTypography.h5),
        const SizedBox(height: AppSpacing.s2),
        Text(
          canAdd
              ? 'Start by adding the first subject schedule for one applicable darja or class.'
              : (readOnlyReason ?? 'This timetable is read-only.'),
          textAlign: TextAlign.center,
          style: AppTypography.bodySmall.copyWith(
            color: AppColors.textSecondary,
          ),
        ),
        if (canAdd) ...[
          const SizedBox(height: AppSpacing.s5),
          AppPrimaryButton(
            label: 'Add First Entry',
            urduLabel: 'پہلی انٹری شامل کریں',
            icon: const Icon(Icons.add_rounded, size: 18),
            onPressed: onAdd,
          ),
        ],
      ],
    ),
  );
}

class _TimetableFilters extends StatelessWidget {
  const _TimetableFilters({
    required this.scopeLabel,
    required this.scopes,
    required this.selectedScopeId,
    required this.searchController,
    required this.layout,
    required this.onScopeChanged,
    required this.onLayoutChanged,
    required this.onSearchChanged,
  });

  final String scopeLabel;
  final List<ExamApplicableScopeDto> scopes;
  final String? selectedScopeId;
  final TextEditingController searchController;
  final _TimetableLayout layout;
  final ValueChanged<String?> onScopeChanged;
  final ValueChanged<_TimetableLayout> onLayoutChanged;
  final ValueChanged<String> onSearchChanged;

  @override
  Widget build(BuildContext context) {
    final allScopesLabel = scopeLabel == 'Class'
        ? 'All classes'
        : 'All Darjaat';
    return Container(
      padding: const EdgeInsets.all(AppSpacing.s4),
      decoration: BoxDecoration(
        color: AppColors.primarySubtle.withValues(alpha: 0.3),
        borderRadius: BorderRadius.circular(AppRadius.lg),
        border: Border.all(color: AppColors.primarySubtle),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(
                Icons.filter_list_rounded,
                size: 18,
                color: AppColors.primary,
              ),
              const SizedBox(width: AppSpacing.s2),
              Expanded(
                child: Text(
                  'VIEW TIMETABLE FOR',
                  style: AppTypography.h6.copyWith(color: AppColors.primary),
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.s1),
          Text(
            'Select one $scopeLabel to see its complete exam sheet, or keep all selected to review every scope.',
            style: AppTypography.caption.copyWith(
              color: AppColors.textSecondary,
            ),
          ),
          const SizedBox(height: AppSpacing.s3),
          Wrap(
            spacing: AppSpacing.s2,
            runSpacing: AppSpacing.s2,
            children: [
              ChoiceChip(
                label: Text(allScopesLabel),
                selected: selectedScopeId == null,
                onSelected: (_) => onScopeChanged(null),
              ),
              for (final scope in scopes)
                ChoiceChip(
                  label: Text(scope.label),
                  selected: selectedScopeId == scope.id,
                  onSelected: (_) => onScopeChanged(scope.id),
                ),
            ],
          ),
          const SizedBox(height: AppSpacing.s3),
          Text('DISPLAY AS', style: AppTypography.h6),
          const SizedBox(height: AppSpacing.s2),
          Wrap(
            spacing: AppSpacing.s2,
            runSpacing: AppSpacing.s2,
            children: [
              ChoiceChip(
                label: const Text('Compact Table'),
                selected: layout == _TimetableLayout.table,
                onSelected: (_) => onLayoutChanged(_TimetableLayout.table),
              ),
              ChoiceChip(
                label: const Text('Card View'),
                selected: layout == _TimetableLayout.cards,
                onSelected: (_) => onLayoutChanged(_TimetableLayout.cards),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.s3),
          AppTextField(
            label: 'Search within this timetable',
            hint: 'Subject, room, or Darja/Class',
            controller: searchController,
            leadingIcon: const Icon(Icons.search_rounded),
            onChanged: onSearchChanged,
          ),
        ],
      ),
    );
  }
}

class _ConflictBanner extends StatelessWidget {
  const _ConflictBanner({required this.count});
  final int count;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(AppSpacing.s3),
    decoration: BoxDecoration(
      color: AppColors.errorSubtle,
      borderRadius: BorderRadius.circular(AppRadius.md),
      border: Border.all(color: AppColors.error),
    ),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Icon(Icons.warning_amber_rounded, color: AppColors.error),
        const SizedBox(width: AppSpacing.s2),
        Expanded(
          child: Text(
            '$count conflicting timetable ${count == 1 ? 'entry is' : 'entries are'} highlighted. Resolve the overlap before publishing.',
            style: AppTypography.bodySmall.copyWith(color: AppColors.error),
          ),
        ),
      ],
    ),
  );
}

class _InlineConflictWarning extends StatelessWidget {
  const _InlineConflictWarning({required this.text});
  final String text;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(AppSpacing.s3),
    decoration: BoxDecoration(
      color: AppColors.errorSubtle,
      borderRadius: BorderRadius.circular(AppRadius.md),
    ),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Icon(Icons.warning_amber_rounded, color: AppColors.error),
        const SizedBox(width: AppSpacing.s2),
        Expanded(
          child: Text(
            text,
            style: AppTypography.bodySmall.copyWith(color: AppColors.error),
          ),
        ),
      ],
    ),
  );
}

class _TimetableEntriesView extends StatelessWidget {
  const _TimetableEntriesView({
    required this.entries,
    required this.layout,
    required this.readOnly,
    required this.conflictingEntryIds,
    required this.onEdit,
    required this.onDelete,
  });
  final List<ExamTimetableEntryDto> entries;
  final _TimetableLayout layout;
  final bool readOnly;
  final Set<String> conflictingEntryIds;
  final ValueChanged<ExamTimetableEntryDto> onEdit;
  final ValueChanged<ExamTimetableEntryDto> onDelete;

  @override
  Widget build(BuildContext context) {
    final groupedEntries = <String, List<ExamTimetableEntryDto>>{};
    for (final entry in entries) {
      groupedEntries.putIfAbsent(_entryScopeKey(entry), () => []).add(entry);
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final group in groupedEntries.values) ...[
          _ScopeTimetableSheet(
            scopeLabel: group.first.scopeLabel,
            entries: group,
            layout: layout,
            readOnly: readOnly,
            conflictingEntryIds: conflictingEntryIds,
            onEdit: onEdit,
            onDelete: onDelete,
          ),
          const SizedBox(height: AppSpacing.s4),
        ],
      ],
    );
  }
}

class _ScopeTimetableSheet extends StatelessWidget {
  const _ScopeTimetableSheet({
    required this.scopeLabel,
    required this.entries,
    required this.layout,
    required this.readOnly,
    required this.conflictingEntryIds,
    required this.onEdit,
    required this.onDelete,
  });

  final String scopeLabel;
  final List<ExamTimetableEntryDto> entries;
  final _TimetableLayout layout;
  final bool readOnly;
  final Set<String> conflictingEntryIds;
  final ValueChanged<ExamTimetableEntryDto> onEdit;
  final ValueChanged<ExamTimetableEntryDto> onDelete;

  @override
  Widget build(BuildContext context) => Container(
    decoration: BoxDecoration(
      border: Border.all(color: AppColors.borderDefault),
      borderRadius: BorderRadius.circular(AppRadius.lg),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Container(
          padding: const EdgeInsets.all(AppSpacing.s3),
          decoration: const BoxDecoration(
            color: AppColors.primarySubtle,
            borderRadius: BorderRadius.vertical(
              top: Radius.circular(AppRadius.lg),
            ),
          ),
          child: LayoutBuilder(
            builder: (context, constraints) {
              final title = Text(
                '$scopeLabel EXAM SHEET',
                style: AppTypography.h6,
              );
              final count = Text(
                '${entries.length} subject${entries.length == 1 ? '' : 's'}',
                style: AppTypography.caption.copyWith(
                  color: AppColors.textSecondary,
                ),
              );
              if (constraints.maxWidth < 360) {
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Icon(Icons.layers_outlined, color: AppColors.primary),
                    const SizedBox(height: AppSpacing.s2),
                    title,
                    const SizedBox(height: AppSpacing.s1),
                    count,
                  ],
                );
              }
              return Row(
                children: [
                  const Icon(Icons.layers_outlined, color: AppColors.primary),
                  const SizedBox(width: AppSpacing.s2),
                  Expanded(child: title),
                  count,
                ],
              );
            },
          ),
        ),
        if (layout == _TimetableLayout.cards)
          Padding(
            padding: const EdgeInsets.all(AppSpacing.s3),
            child: Column(
              children: [
                for (final entry in entries) ...[
                  _TimetableEntryCard(
                    entry: entry,
                    readOnly: readOnly,
                    hasConflict: conflictingEntryIds.contains(entry.id),
                    onEdit: () => onEdit(entry),
                    onDelete: () => onDelete(entry),
                  ),
                  const SizedBox(height: AppSpacing.s3),
                ],
              ],
            ),
          )
        else
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: DataTable(
              horizontalMargin: AppSpacing.s2,
              columnSpacing: AppSpacing.s3,
              headingRowHeight: 40,
              dataRowMinHeight: 40,
              dataRowMaxHeight: 44,
              headingRowColor: WidgetStateProperty.all(AppColors.surfaceSunken),
              columns: const [
                DataColumn(label: Text('Subject')),
                DataColumn(label: Text('Date')),
                DataColumn(label: Text('Start Time')),
                DataColumn(label: Text('End Time')),
                DataColumn(label: Text('Room No.')),
                DataColumn(label: Text('Actions')),
              ],
              rows: [
                for (final entry in entries)
                  DataRow(
                    color: conflictingEntryIds.contains(entry.id)
                        ? WidgetStatePropertyAll(AppColors.errorSubtle)
                        : null,
                    cells: [
                      DataCell(Text(entry.subjectName)),
                      DataCell(
                        Text(AppDateFormatter.formatDate(entry.examDate)),
                      ),
                      DataCell(Text(_displayTime(entry.startTime))),
                      DataCell(Text(_displayTime(entry.endTime))),
                      DataCell(Text(_roomLabel(entry.roomNumber))),
                      DataCell(
                        IconButton(
                          icon: const Icon(Icons.more_vert_rounded, size: 20),
                          tooltip: 'Options',
                          onPressed: readOnly
                              ? null
                              : () => _showTimetableEntryActionSheet(
                                  context,
                                  entry: entry,
                                  onEdit: () => onEdit(entry),
                                  onDelete: () => onDelete(entry),
                                ),
                        ),
                      ),
                    ],
                  ),
              ],
            ),
          ),
      ],
    ),
  );
}

void _showTimetableEntryActionSheet(
  BuildContext context, {
  required ExamTimetableEntryDto entry,
  required VoidCallback onEdit,
  required VoidCallback onDelete,
}) {}

class _TimetableEntryCard extends StatelessWidget {
  const _TimetableEntryCard({
    required this.entry,
    required this.readOnly,
    required this.hasConflict,
    required this.onEdit,
    required this.onDelete,
  });

  final ExamTimetableEntryDto entry;
  final bool readOnly;
  final bool hasConflict;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(AppSpacing.s4),
    decoration: BoxDecoration(
      color: hasConflict ? AppColors.errorSubtle : AppColors.surfaceDefault,
      borderRadius: BorderRadius.circular(AppRadius.lg),
      border: Border.all(
        color: hasConflict ? AppColors.error : AppColors.borderDefault,
      ),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: const EdgeInsets.all(AppSpacing.s2),
              decoration: BoxDecoration(
                color: AppColors.primarySubtle,
                borderRadius: BorderRadius.circular(AppRadius.md),
              ),
              child: const Icon(
                Icons.menu_book_outlined,
                color: AppColors.primary,
                size: 20,
              ),
            ),
            const SizedBox(width: AppSpacing.s3),
            Expanded(child: Text(entry.subjectName, style: AppTypography.h5)),
            if (!readOnly)
              IconButton(
                icon: const Icon(Icons.more_vert_rounded, size: 20),
                tooltip: 'Options',
                onPressed: () => _showTimetableEntryActionSheet(
                  context,
                  entry: entry,
                  onEdit: onEdit,
                  onDelete: onDelete,
                ),
              ),
          ],
        ),
        if (hasConflict) ...[
          const SizedBox(height: AppSpacing.s2),
          Text(
            'Schedule conflict — edit this entry before publishing.',
            style: AppTypography.caption.copyWith(color: AppColors.error),
          ),
        ],
        const SizedBox(height: AppSpacing.s3),
        Wrap(
          spacing: AppSpacing.s3,
          runSpacing: AppSpacing.s2,
          children: [
            _EntryMeta(
              icon: Icons.calendar_today_outlined,
              text: AppDateFormatter.formatDate(entry.examDate),
            ),
            _EntryMeta(
              icon: Icons.schedule_outlined,
              text:
                  '${_displayTime(entry.startTime)} — ${_displayTime(entry.endTime)}',
            ),
            _EntryMeta(icon: Icons.layers_outlined, text: entry.scopeLabel),
            _EntryMeta(
              icon: Icons.meeting_room_outlined,
              text: _roomLabel(entry.roomNumber),
            ),
          ],
        ),
      ],
    ),
  );
}

class _EntryMeta extends StatelessWidget {
  const _EntryMeta({required this.icon, required this.text});
  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) => Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      Icon(icon, size: 16, color: AppColors.textSecondary),
      const SizedBox(width: AppSpacing.s1),
      Text(
        text,
        style: AppTypography.bodySmall.copyWith(color: AppColors.textSecondary),
      ),
    ],
  );
}

class _PublishPanel extends StatelessWidget {
  const _PublishPanel({
    required this.exam,
    required this.canWrite,
    required this.working,
    required this.hasConflicts,
    required this.isComplete,
    required this.onPublish,
    required this.onNotify,
  });

  final ExamDto exam;
  final bool canWrite;
  final bool working;
  final bool hasConflicts;
  final bool isComplete;
  final VoidCallback onPublish;
  final VoidCallback onNotify;

  @override
  Widget build(BuildContext context) {
    final published = exam.timetablePublishedAt != null;
    return Container(
      padding: const EdgeInsets.all(AppSpacing.s4),
      decoration: BoxDecoration(
        color: published ? AppColors.successSubtle : AppColors.surfaceDefault,
        borderRadius: BorderRadius.circular(AppRadius.lg),
        border: Border.all(
          color: published ? AppColors.success : AppColors.borderDefault,
        ),
      ),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final message = Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(
                published ? Icons.verified_rounded : Icons.save_outlined,
                color: published ? AppColors.success : AppColors.primary,
              ),
              const SizedBox(width: AppSpacing.s3),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      published
                          ? 'Timetable published'
                          : 'Draft saved automatically',
                      style: AppTypography.h6,
                    ),
                    const SizedBox(height: AppSpacing.s1),
                    Text(
                      published
                          ? exam.timetableNoticePending
                                ? ExamStrings.noticeWaiting.en
                                : 'Students and staff have been notified. A moved date is announced at once; other changes are gathered into one notice.'
                          : hasConflicts
                          ? 'Resolve the highlighted Darja/Class or room conflicts before publishing.'
                          : !isComplete
                          ? 'ٹائم ٹیبل شائع کرنے سے پہلے تمام درجات اور کلاسز کے تمام مضامین کا شیڈول مکمل کرنا لازمی ہے۔'
                          : 'Your entries are saved. Publish when the complete schedule is ready.',
                      style: AppTypography.caption.copyWith(
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          );

          final publishButton = (!isComplete && !published)
              ? const SizedBox.shrink()
              : AppPrimaryButton(
                  label: published ? 'Published' : 'Publish Timetable',
                  isSmall: true,
                  isLoading: working,
                  onPressed:
                      canWrite && isComplete && !published && !hasConflicts
                      ? onPublish
                      : null,
                );
          final button = published && canWrite && exam.timetableNoticePending
              ? Wrap(
                  spacing: AppSpacing.s2,
                  runSpacing: AppSpacing.s2,
                  children: [
                    AppOutlineButton(
                      label: ExamStrings.notifyNow.en,
                      isSmall: true,
                      onPressed: working ? null : onNotify,
                    ),
                    publishButton,
                  ],
                )
              : publishButton;

          if (constraints.maxWidth < TenantScreenScope.maxContentWidth / 2) {
            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                message,
                const SizedBox(height: AppSpacing.s3),
                button,
              ],
            );
          }
          return Row(
            children: [
              Expanded(child: message),
              const SizedBox(width: AppSpacing.s4),
              button,
            ],
          );
        },
      ),
    );
  }
}

class _PickerButton extends StatelessWidget {
  const _PickerButton({
    required this.label,
    required this.value,
    required this.onTap,
  });
  final String label;
  final String value;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(label, style: AppTypography.formLabel),
      const SizedBox(height: AppSpacing.s1),
      AppOutlineButton(label: value, onPressed: onTap),
    ],
  );
}

class _InfoBanner extends StatelessWidget {
  const _InfoBanner({required this.text});
  final String text;
  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(AppSpacing.s3),
    decoration: BoxDecoration(
      color: AppColors.info.withValues(alpha: 0.1),
      borderRadius: BorderRadius.circular(AppRadius.md),
    ),
    child: Text(
      text,
      style: AppTypography.bodySmall.copyWith(color: AppColors.info),
    ),
  );
}

class _TimetableLoading extends StatelessWidget {
  const _TimetableLoading();
  @override
  Widget build(BuildContext context) => const Column(
    children: [
      AppSkeletonCard(),
      SizedBox(height: AppSpacing.s3),
      AppSkeletonCard(),
    ],
  );
}

TimeOfDay? _parseTime(String? value) {
  return null;
}

String _displayTime(String? value) {
  return '';
}

String _roomLabel(String? roomNumber) {
  final room = roomNumber?.trim() ?? '';
  return room.isEmpty ? 'Room not assigned' : 'Room $room';
}

String _entryScopeKey(ExamTimetableEntryDto entry) =>
    entry.darjaId ?? entry.schoolClassId ?? entry.scopeLabel;

Set<String> _conflictingTimetableEntryIds(List<ExamTimetableEntryDto> entries) {
  return {};
}

String? _findLocalTimetableConflict({
  required List<ExamTimetableEntryDto> entries,
  required ExamApplicableScopeDto? scope,
  required DateTime? date,
  required TimeOfDay? startTime,
  required TimeOfDay? endTime,
  required String roomNumber,
  required String? excludedEntryId,
}) {
  return null;
}

BadgeType _examStatusBadgeType(String status) => switch (status) {
  'scheduled' => BadgeType.info,
  'active' => BadgeType.success,
  'completed' => BadgeType.inactive,
  'cancelled' => BadgeType.error,
  _ => BadgeType.draft,
};
