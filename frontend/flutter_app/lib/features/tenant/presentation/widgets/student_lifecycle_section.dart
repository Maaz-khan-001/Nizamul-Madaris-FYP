import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/models/reference_dto.dart';
import '../../../../core/utils/date_formatter.dart';
import '../../../../core/utils/urdu_error_message.dart';
import '../../../../localization/app_strings.dart';
import '../../../../shared/widgets/ui/ui.dart';
import '../../../../theme/app_theme_tokens.dart';
import '../../data/models/module2_dto.dart';
import '../providers/module2_notifier.dart';

enum StudentLifecycleAction { withdraw, graduate, readmit }

class StudentLifecycleInput {
  const StudentLifecycleInput({
    required this.date,
    required this.reason,
    this.enrollment,
  });

  final DateTime date;
  final String reason;

  final Map<String, dynamic>? enrollment;
}

class LifecycleEnrollmentOption {
  const LifecycleEnrollmentOption({
    required this.key,
    required this.label,
    required this.payload,
  });

  final String key;
  final String label;
  final Map<String, dynamic> payload;
}

List<LifecycleEnrollmentOption> lifecycleEnrollmentOptions({
  required List<DarjaReferenceDto> darjas,
  required List<SchoolClassDto> classes,
  required bool isHybrid,
}) {
  return [];
}

String lifecycleKindLabel(String kind, {bool urdu = false}) {
  return '';
}

Future<StudentLifecycleInput?> showStudentLifecycleDialog(
  BuildContext context, {
  required StudentLifecycleAction action,
  List<LifecycleEnrollmentOption> options = const [],
}) {
  return Future.value();
}

class _LifecycleDialog extends StatefulWidget {
  const _LifecycleDialog({required this.action, required this.options});

  final StudentLifecycleAction action;
  final List<LifecycleEnrollmentOption> options;

  @override
  State<_LifecycleDialog> createState() => _LifecycleDialogState();
}

class _LifecycleDialogState extends State<_LifecycleDialog> {
  final _reason = TextEditingController();
  DateTime _date = DateTime.now();
  String? _optionKey;
  String? _error;

  bool get _reasonRequired => widget.action == StudentLifecycleAction.withdraw;
  bool get _needsEnrollment =>
      widget.action == StudentLifecycleAction.readmit &&
      widget.options.isNotEmpty;

  @override
  void dispose() {
    _reason.dispose();
    super.dispose();
  }

  void _submit() {}

  @override
  Widget build(BuildContext context) {
    final (title, body, confirm, dateLabel) = switch (widget.action) {
      StudentLifecycleAction.withdraw => (
        AppStrings.lifecycleWithdrawTitle.en,
        AppStrings.lifecycleWithdrawBodyUr,
        AppStrings.lifecycleWithdraw.en,
        AppStrings.lifecycleLastDay,
      ),
      StudentLifecycleAction.graduate => (
        AppStrings.lifecycleGraduateTitle.en,
        AppStrings.lifecycleGraduateBodyUr,
        AppStrings.lifecycleGraduate.en,
        AppStrings.lifecycleEffectiveDate,
      ),
      StudentLifecycleAction.readmit => (
        AppStrings.lifecycleReadmitTitle.en,
        AppStrings.lifecycleReadmitBodyUr,
        AppStrings.lifecycleReadmit.en,
        AppStrings.lifecycleEffectiveDate,
      ),
    };
    final now = DateTime.now();
    return AlertDialog(
      title: Text(title),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              body,
              textDirection: TextDirection.rtl,
              style: AppTypography.urduBody,
            ),
            const SizedBox(height: AppSpacing.s4),
            AppDatePicker(
              label: dateLabel.en,
              urduLabel: dateLabel.ur,
              value: _date,
              firstDate: DateTime(now.year - 5),
              lastDate: DateTime(now.year + 1, 12, 31),
              onChanged: (d) => setState(() => _date = d),
            ),
            if (_needsEnrollment) ...[
              const SizedBox(height: AppSpacing.s3),
              DropdownButtonFormField<String>(
                key: const ValueKey('lifecycle-enrollment'),
                initialValue: _optionKey,
                isExpanded: true,
                decoration: const InputDecoration(labelText: 'Darja / Class'),
                items: [
                  for (final o in widget.options)
                    DropdownMenuItem(
                      value: o.key,
                      child: Text(o.label, overflow: TextOverflow.ellipsis),
                    ),
                ],
                onChanged: (v) => setState(() {
                  _optionKey = v;
                  _error = null;
                }),
              ),
            ],
            const SizedBox(height: AppSpacing.s3),
            TextField(
              key: const ValueKey('lifecycle-reason'),
              controller: _reason,
              maxLength: 500,
              onChanged: (_) => setState(() => _error = null),
              decoration: InputDecoration(
                labelText: _reasonRequired
                    ? AppStrings.lifecycleReasonLabel.en
                    : AppStrings.lifecycleReasonOptional.en,
              ),
            ),
            if (_error != null)
              Text(
                _error!,
                textDirection: TextDirection.rtl,
                style: AppTypography.urduLabel.copyWith(color: AppColors.error),
              ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancel'),
        ),
        FilledButton(
          key: const ValueKey('lifecycle-confirm'),
          onPressed: _submit,
          child: Text(confirm),
        ),
      ],
    );
  }
}

class StudentLifecycleSection extends ConsumerStatefulWidget {
  const StudentLifecycleSection({
    super.key,
    required this.student,
    required this.canEdit,
    required this.isHybrid,
    this.darjas = const [],
    this.classes = const [],
    this.onChanged,
  });

  final StudentDto student;
  final bool canEdit;
  final bool isHybrid;
  final List<DarjaReferenceDto> darjas;
  final List<SchoolClassDto> classes;
  final VoidCallback? onChanged;

  @override
  ConsumerState<StudentLifecycleSection> createState() =>
      _StudentLifecycleSectionState();
}

class _StudentLifecycleSectionState
    extends ConsumerState<StudentLifecycleSection> {
  bool _busy = false;

  Future<void> _run(StudentLifecycleAction action) async {}

  @override
  Widget build(BuildContext context) {
    final status = widget.student.enrollmentStatus;
    final former = status == 'withdrawn' || status == 'graduated';
    final history = ref.watch(studentLifecycleProvider(widget.student.id));
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            AppStrings.lifecycleTitle.en.toUpperCase(),
            style: AppTypography.caption.copyWith(
              color: AppColors.textTertiary,
              fontWeight: FontWeight.w700,
            ),
          ),
          Text(
            AppStrings.lifecycleTitle.ur,
            textDirection: TextDirection.rtl,
            style: AppTypography.urduLabel,
          ),
          const SizedBox(height: AppSpacing.s3),
          history.when(
            loading: () => const LinearProgressIndicator(),
            error: (e, _) => Text(
              urduErrorMessage(e),
              textDirection: TextDirection.rtl,
              style: AppTypography.urduBody.copyWith(color: AppColors.error),
            ),
            data: (events) => events.isEmpty
                ? Text(
                    AppStrings.lifecycleEmpty.ur,
                    textDirection: TextDirection.rtl,
                    style: AppTypography.urduBody.copyWith(
                      color: AppColors.textSecondary,
                    ),
                  )
                : Column(
                    children: [for (final e in events) _EventRow(event: e)],
                  ),
          ),
          if (widget.canEdit) ...[
            const SizedBox(height: AppSpacing.s4),
            Wrap(
              spacing: AppSpacing.s2,
              runSpacing: AppSpacing.s2,
              children: [
                if (!former) ...[
                  AppOutlineButton(
                    key: const ValueKey('lifecycle-withdraw'),
                    label: AppStrings.lifecycleWithdraw.en,
                    isSmall: true,
                    onPressed: _busy
                        ? null
                        : () => _run(StudentLifecycleAction.withdraw),
                  ),
                  AppOutlineButton(
                    key: const ValueKey('lifecycle-graduate'),
                    label: AppStrings.lifecycleGraduate.en,
                    isSmall: true,
                    onPressed: _busy
                        ? null
                        : () => _run(StudentLifecycleAction.graduate),
                  ),
                ] else
                  AppOutlineButton(
                    key: const ValueKey('lifecycle-readmit'),
                    label: AppStrings.lifecycleReadmit.en,
                    isSmall: true,
                    onPressed: _busy
                        ? null
                        : () => _run(StudentLifecycleAction.readmit),
                  ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}

class _EventRow extends StatelessWidget {
  const _EventRow({required this.event});

  final StudentLifecycleEventDto event;

  @override
  Widget build(BuildContext context) {
    final date = AppDateFormatter.formatDate(event.effectiveDate);
    return Padding(
      padding: const EdgeInsetsDirectional.only(bottom: AppSpacing.s2),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(
            Icons.history_rounded,
            size: 18,
            color: AppColors.textTertiary,
          ),
          const SizedBox(width: AppSpacing.s2),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '${lifecycleKindLabel(event.kind)} · $date',
                  style: AppTypography.bodySmall.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
                if (event.reason.isNotEmpty)
                  Text(
                    event.reason,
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
