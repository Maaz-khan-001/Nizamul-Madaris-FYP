import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/route_guards.dart';
import '../../../../core/models/reference_dto.dart';
import '../../../../core/utils/date_formatter.dart';
import '../../../../providers/platform_providers.dart';
import '../../../../shared/widgets/ui/ui.dart';
import '../../../../theme/app_theme_tokens.dart';
import '../../../tenant/data/models/module2_dto.dart';
import '../../../tenant/presentation/widgets/tenant_layout.dart';
import '../../data/models/exam_dto.dart';
import '../providers/examination_providers.dart';
import '../examination_feedback.dart';

class ExamEditorScreen extends ConsumerStatefulWidget {
  const ExamEditorScreen({super.key, this.examId});

  final String? examId;

  bool get isCreateMode => examId == null;

  @override
  ConsumerState<ExamEditorScreen> createState() => _ExamEditorScreenState();
}

class _ExamEditorScreenState extends ConsumerState<ExamEditorScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _sessionController = TextEditingController();
  String? _examType;
  String _trackType = 'madrasa';
  final _scopeIds = <String>{};
  DateTime? _startDate;
  DateTime? _endDate;
  ExamDto? _exam;
  bool _saving = false;

  @override
  void dispose() {
    _nameController.dispose();
    _sessionController.dispose();
    super.dispose();
  }

  void _loadExam(ExamDto exam) {}

  bool get _isTerminal =>
      _exam?.status == 'completed' || _exam?.status == 'cancelled';

  bool _isComplete() {
    return false;
  }

  Future<void> _save({required bool publish}) async {}

  Future<void> _pickDate({required bool isStart}) async {}

  Future<void> _confirmCancel() async {}

  @override
  Widget build(BuildContext context) {
    final rbac = ref.watch(rbacProvider);
    final AsyncValue<ExamDto?> detail = widget.examId == null
        ? const AsyncData(null)
        : ref
              .watch(examinationDetailProvider(widget.examId!))
              .whenData<ExamDto?>((exam) => exam);
    final darjas =
        ref.watch(examinationDarjaLevelsProvider).asData?.value ??
        const <DarjaReferenceDto>[];
    final schoolClasses =
        ref.watch(examinationSchoolClassesProvider).asData?.value ??
        const <SchoolClassDto>[];
    final canManage =
        (rbac.isOwnerAdmin || rbac.isAcademicManager) &&
        !rbac.isTenantWriteLocked;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        TenantSubpageHeader(
          titleEn: widget.isCreateMode ? 'Create New Exam' : 'Edit Exam',
          titleUr: widget.isCreateMode
              ? 'نیا امتحان بنائیں'
              : 'امتحان میں ترمیم',
          fallbackRoute: Routes.tenantExaminations,
        ),
        Expanded(
          child: detail.when(
            loading: () => const TenantScrollBody(child: _EditorLoading()),
            error: (error, _) => TenantScrollBody(
              child: AppErrorState(
                title: 'Could not load exam',
                subtitle: ExaminationFeedback.load(error).subtitle,
                onRetry: () =>
                    ref.invalidate(examinationDetailProvider(widget.examId!)),
              ),
            ),
            data: (exam) {
              if (exam != null) _loadExam(exam);
              final readOnly = !canManage || _isTerminal;
              final status = _exam?.status ?? 'draft';
              final scopeOptions = _trackType == 'school'
                  ? schoolClasses
                  : darjas;
              return TenantScrollBody(
                child: Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      if (_isTerminal) ...[
                        const SizedBox(height: AppSpacing.s4),
                        _InfoBanner(
                          text: status == 'completed'
                              ? 'This exam is completed and read-only.'
                              : 'This exam is cancelled and read-only.',
                        ),
                      ],
                      const SizedBox(height: AppSpacing.s6),
                      _SectionCard(
                        title: 'BASIC INFORMATION',
                        child: Column(
                          children: [
                            AppDropdown<String>(
                              label: 'Exam Type',
                              urduLabel: 'امتحان کی قسم',
                              value: _examType,
                              onChanged: readOnly
                                  ? null
                                  : (value) =>
                                        setState(() => _examType = value),
                              items: [
                                const DropdownMenuItem(
                                  value: 'first_term',
                                  child: Text('First Term'),
                                ),
                                DropdownMenuItem(
                                  value: 'second_term',
                                  child: Text('Second Term'),
                                ),
                                DropdownMenuItem(
                                  value: 'monthly',
                                  child: Text('Monthly'),
                                ),
                                DropdownMenuItem(
                                  value: 'quarterly',
                                  child: Text('Quarterly'),
                                ),
                                DropdownMenuItem(
                                  value: 'half_yearly',
                                  child: Text('Half-Yearly'),
                                ),
                                DropdownMenuItem(
                                  value: 'annual',
                                  child: Text('Annual'),
                                ),
                                if (_exam?.examType == 'entry_test')
                                  const DropdownMenuItem(
                                    value: 'entry_test',
                                    child: Text('Entry Test'),
                                  ),
                                DropdownMenuItem(
                                  value: 'custom',
                                  child: Text('Other'),
                                ),
                              ],
                            ),
                            if (_examType == 'custom') ...[
                              const SizedBox(height: AppSpacing.s4),
                              AppTextField(
                                label: 'Specify Exam Name',
                                urduLabel: 'امتحان کا نام درج کریں',
                                controller: _nameController,
                                readOnly: readOnly,
                                validator: (value) {
                                  final trimmed = value?.trim() ?? '';
                                  if (trimmed.length < 3 ||
                                      trimmed.length > 100) {
                                    return 'Enter 3 to 100 characters.';
                                  }
                                  return null;
                                },
                                onChanged: (_) => setState(() {}),
                              ),
                            ],
                            const SizedBox(height: AppSpacing.s4),
                            if (rbac.isHybridTenant) ...[
                              _TrackSelector(
                                value: _trackType,
                                enabled: !readOnly,
                                onChanged: (value) => setState(() {
                                  _trackType = value;
                                  _scopeIds.clear();
                                }),
                              ),
                              const SizedBox(height: AppSpacing.s4),
                            ],
                            AppTextField(
                              label: 'Academic Year',
                              urduLabel: 'تعلیمی سال',
                              hint: '2025-2026',
                              controller: _sessionController,
                              readOnly: readOnly,
                              onChanged: (_) => setState(() {}),
                            ),
                            const SizedBox(height: AppSpacing.s4),
                            _ScopeSelector(
                              label: _trackType == 'school'
                                  ? 'Applicable Classes'
                                  : 'Applicable Darjaat',
                              options: scopeOptions,
                              selectedIds: _scopeIds,
                              enabled: !readOnly,
                              showDarsENizamiSelectAll: _trackType == 'madrasa',
                              showSchoolSelectAll: _trackType == 'school',
                              onDarsENizamiChanged: (selected) => setState(() {
                                if (selected) {
                                  _scopeIds.addAll(
                                    darjas.map((darja) => darja.id),
                                  );
                                } else {
                                  _scopeIds.removeAll(
                                    darjas.map((darja) => darja.id),
                                  );
                                }
                              }),
                              onSchoolChanged: (selected) => setState(() {
                                if (selected) {
                                  _scopeIds.addAll(
                                    schoolClasses.map((sc) => sc.id),
                                  );
                                } else {
                                  _scopeIds.removeAll(
                                    schoolClasses.map((sc) => sc.id),
                                  );
                                }
                              }),
                              onChanged: (id, selected) => setState(() {
                                if (selected) {
                                  _scopeIds.add(id);
                                } else {
                                  _scopeIds.remove(id);
                                }
                              }),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: AppSpacing.s4),
                      _SectionCard(
                        title: 'SCHEDULE',
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            _DateField(
                              label: 'Start Date',
                              date: _startDate,
                              enabled: !readOnly,
                              onTap: () => _pickDate(isStart: true),
                            ),
                            const SizedBox(height: AppSpacing.s3),
                            _DateField(
                              label: 'End Date',
                              date: _endDate,
                              enabled: !readOnly,
                              onTap: () => _pickDate(isStart: false),
                            ),
                            if (_endDate != null &&
                                _startDate != null &&
                                _endDate!.isBefore(_startDate!))
                              const Padding(
                                padding: EdgeInsets.only(top: AppSpacing.s2),
                                child: Text(
                                  'End date must be on or after start date.',
                                  style: TextStyle(color: AppColors.error),
                                ),
                              ),
                          ],
                        ),
                      ),
                      const SizedBox(height: AppSpacing.s4),
                      _SectionCard(
                        title: 'STATUS',
                        child: Wrap(
                          spacing: AppSpacing.s2,
                          runSpacing: AppSpacing.s2,
                          crossAxisAlignment: WrapCrossAlignment.center,
                          children: [
                            const Text('Current status: '),
                            _StatusBadge(status: status),
                          ],
                        ),
                      ),
                      const SizedBox(height: AppSpacing.s6),
                      _EditorActions(
                        status: status,
                        canManage: canManage,
                        isSaved: _exam != null,
                        isTerminal: _isTerminal,
                        saving: _saving,
                        valid: _isComplete(),
                        timetableConfigured:
                            (_exam?.timetableEntryCount ?? 0) > 0,
                        onSave: () => _save(publish: false),
                        onPublish: () => _save(publish: true),
                        onCancel: _confirmCancel,
                        onTimetable: _exam == null
                            ? null
                            : () => context.go(
                                Routes.tenantExamTimetable(_exam!.id),
                              ),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}

class _SectionCard extends StatelessWidget {
  const _SectionCard({required this.title, required this.child});

  final String title;
  final Widget child;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(AppSpacing.s6),
    decoration: AppSurfaces.card(),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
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

class _TrackSelector extends StatelessWidget {
  const _TrackSelector({
    required this.value,
    required this.enabled,
    required this.onChanged,
  });

  final String value;
  final bool enabled;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text('Track / ٹریک', style: AppTypography.formLabel),
      const SizedBox(height: AppSpacing.s2),
      InstitutionTrackSelector(
        visibleOverride: true,
        value: value,
        enabled: enabled,
        onChanged: onChanged,
      ),
    ],
  );
}

class _ScopeSelector extends StatelessWidget {
  const _ScopeSelector({
    required this.label,
    required this.options,
    required this.selectedIds,
    required this.enabled,
    required this.onChanged,
    this.showDarsENizamiSelectAll = false,
    this.onDarsENizamiChanged,
    this.showSchoolSelectAll = false,
    this.onSchoolChanged,
  });

  final String label;
  final List<dynamic> options;
  final Set<String> selectedIds;
  final bool enabled;
  final void Function(String id, bool selected) onChanged;
  final bool showDarsENizamiSelectAll;
  final ValueChanged<bool>? onDarsENizamiChanged;
  final bool showSchoolSelectAll;
  final ValueChanged<bool>? onSchoolChanged;

  bool get _allSelected =>
      options.isNotEmpty &&
      options.every((option) => selectedIds.contains(_optionId(option)));

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text('$label / قابل اطلاق سطح', style: AppTypography.formLabel),
      const SizedBox(height: AppSpacing.s2),
      if (options.isEmpty)
        Text(
          'No active options available.',
          style: AppTypography.bodySmall.copyWith(
            color: AppColors.textSecondary,
          ),
        )
      else
        Wrap(
          spacing: AppSpacing.s2,
          runSpacing: AppSpacing.s2,
          children: [
            if (showDarsENizamiSelectAll)
              FilterChip(
                label: const Text('Madrasa — All Darjaat'),
                selected: _allSelected,
                onSelected: enabled ? onDarsENizamiChanged : null,
              ),
            if (showSchoolSelectAll)
              FilterChip(
                label: const Text('School — All Classes'),
                selected: _allSelected,
                onSelected: enabled ? onSchoolChanged : null,
              ),
            for (final option in options)
              FilterChip(
                label: Text(_optionLabel(option)),
                selected: selectedIds.contains(_optionId(option)),
                onSelected: enabled
                    ? (selected) => onChanged(_optionId(option), selected)
                    : null,
              ),
          ],
        ),
    ],
  );

  String _optionId(dynamic option) =>
      option is DarjaReferenceDto ? option.id : (option as SchoolClassDto).id;

  String _optionLabel(dynamic option) => option is DarjaReferenceDto
      ? option.localizedTitle
      : (option as SchoolClassDto).displayName;
}

class _DateField extends StatelessWidget {
  const _DateField({
    required this.label,
    required this.date,
    required this.enabled,
    required this.onTap,
  });

  final String label;
  final DateTime? date;
  final bool enabled;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(label, style: AppTypography.formLabel),
      const SizedBox(height: AppSpacing.s1),
      AppOutlineButton(
        label: date == null ? 'Select date' : AppDateFormatter.formatDate(date),
        icon: const Icon(Icons.calendar_today_outlined, size: 18),
        onPressed: enabled ? onTap : null,
      ),
    ],
  );
}

class _StatusBadge extends StatelessWidget {
  const _StatusBadge({required this.status});
  final String status;

  @override
  Widget build(BuildContext context) => AppStatusBadge(
    label: status[0].toUpperCase() + status.substring(1),
    type: switch (status) {
      'scheduled' => BadgeType.info,
      'active' => BadgeType.success,
      'completed' => BadgeType.inactive,
      'cancelled' => BadgeType.error,
      _ => BadgeType.draft,
    },
  );
}

class _EditorActions extends StatelessWidget {
  const _EditorActions({
    required this.status,
    required this.canManage,
    required this.isSaved,
    required this.isTerminal,
    required this.saving,
    required this.valid,
    required this.timetableConfigured,
    required this.onSave,
    required this.onPublish,
    required this.onCancel,
    required this.onTimetable,
  });

  final String status;
  final bool canManage;
  final bool isSaved;
  final bool isTerminal;
  final bool saving;
  final bool valid;
  final bool timetableConfigured;
  final VoidCallback onSave;
  final VoidCallback onPublish;
  final VoidCallback onCancel;
  final VoidCallback? onTimetable;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) => Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (canManage &&
            !isTerminal &&
            status == 'draft' &&
            !timetableConfigured)
          Container(
            margin: const EdgeInsets.only(bottom: AppSpacing.s4),
            padding: const EdgeInsets.all(AppSpacing.s3),
            decoration: BoxDecoration(
              color: AppColors.infoSubtle,
              borderRadius: BorderRadius.circular(AppRadius.sm),
              border: Border.all(color: AppColors.info),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Icon(Icons.info_outline, color: AppColors.info, size: 20),
                const SizedBox(width: AppSpacing.s3),
                Expanded(
                  child: Text(
                    'You cannot publish the exam before the timetable is configured.\nامتحان شائع کرنے سے پہلے ٹائم ٹیبل مرتب کرنا لازمی ہے۔',
                    style: AppTypography.bodySmall.copyWith(
                      color: AppColors.info,
                      height: 1.5,
                    ),
                  ),
                ),
              ],
            ),
          ),
        Wrap(
          spacing: AppSpacing.s2,
          runSpacing: AppSpacing.s2,
          children: [
            if (canManage && !isTerminal)
              ConstrainedBox(
                constraints: BoxConstraints(maxWidth: constraints.maxWidth),
                child: AppOutlineButton(
                  label: status == 'draft' ? 'Save as Draft' : 'Save Changes',
                  urduLabel: status == 'draft'
                      ? 'مسودہ محفوظ کریں'
                      : 'تبدیلیاں محفوظ کریں',
                  onPressed: saving || !valid ? null : onSave,
                ),
              ),
            if (canManage &&
                !isTerminal &&
                status == 'draft' &&
                timetableConfigured)
              ConstrainedBox(
                constraints: BoxConstraints(maxWidth: constraints.maxWidth),
                child: AppPrimaryButton(
                  label: 'Publish',
                  urduLabel: 'شائع کریں',
                  isLoading: saving,
                  onPressed: saving || !valid ? null : onPublish,
                ),
              ),
            if (canManage && !isTerminal && isSaved)
              ConstrainedBox(
                constraints: BoxConstraints(maxWidth: constraints.maxWidth),
                child: AppOutlineButton(
                  label: 'Manage Timetable',
                  urduLabel: 'ٹائم ٹیبل منظم کریں',
                  onPressed: onTimetable,
                ),
              ),
            if (canManage && (status == 'scheduled' || status == 'active'))
              ConstrainedBox(
                constraints: BoxConstraints(maxWidth: constraints.maxWidth),
                child: AppDangerButton(
                  label: 'Cancel Exam',
                  urduLabel: 'امتحان منسوخ کریں',
                  isLoading: saving,
                  onPressed: saving ? null : onCancel,
                ),
              ),
          ],
        ),
      ],
    ),
  );
}

class _InfoBanner extends StatelessWidget {
  const _InfoBanner({required this.text});
  final String text;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(AppSpacing.s3),
    decoration: BoxDecoration(
      color: AppColors.infoSubtle,
      borderRadius: BorderRadius.circular(AppRadius.md),
    ),
    child: Text(
      text,
      style: AppTypography.bodySmall.copyWith(color: AppColors.info),
    ),
  );
}

class _EditorLoading extends StatelessWidget {
  const _EditorLoading();
  @override
  Widget build(BuildContext context) => Column(
    children: [
      for (var index = 0; index < 3; index++) ...[
        const AppSkeletonCard(),
        const SizedBox(height: AppSpacing.s4),
      ],
    ],
  );
}
