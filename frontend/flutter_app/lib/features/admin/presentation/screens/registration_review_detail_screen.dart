import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/route_guards.dart';
import '../../../../core/enums/app_enums.dart';
import '../../../../core/utils/date_formatter.dart';
import '../../../../providers/platform_providers.dart';
import '../../../../shared/widgets/ui/ui.dart';
import '../../../../theme/app_theme_tokens.dart';
import '../../data/models/registration_case_dto.dart';
import '../admin_feedback.dart';
import '../providers/admin_notifier.dart';
import '../widgets/admin_access.dart';
import '../widgets/admin_registration_widgets.dart';

class RegistrationReviewDetailScreen extends ConsumerWidget {
  const RegistrationReviewDetailScreen({super.key, required this.caseId});

  final String caseId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final access = AdminAccess(ref.watch(rbacProvider));
    final detail = ref.watch(registrationDetailProvider(caseId));

    if (!access.canViewRegistrations) {
      return const Scaffold(
        body: AppEmptyState(
          title: 'Registration review unavailable',
          subtitle: 'Your platform role does not include this review.',
          icon: Icons.lock_outline,
        ),
      );
    }

    return Scaffold(
      backgroundColor: AppColors.surfaceCanvas,
      body: detail.when(
        loading: () =>
            const Center(child: CircularProgressIndicator(strokeWidth: 2)),
        error: (error, _) => AppErrorState(
          title: AdminFeedback.load(
            error,
            resourceEn: 'registration',
            resourceUr: 'رجسٹریشن',
          ).title,
          subtitle: AdminFeedback.load(
            error,
            resourceEn: 'registration',
            resourceUr: 'رجسٹریشن',
          ).subtitle,
          onRetry: () => ref.invalidate(registrationDetailProvider(caseId)),
        ),
        data: (item) => _ReviewContent(item: item, access: access),
      ),
    );
  }
}

class _ReviewContent extends ConsumerStatefulWidget {
  const _ReviewContent({required this.item, required this.access});

  final RegistrationCaseDto item;
  final AdminAccess access;

  @override
  ConsumerState<_ReviewContent> createState() => _ReviewContentState();
}

class _ReviewContentState extends ConsumerState<_ReviewContent> {
  final _reasonCtrl = TextEditingController();
  final _notesCtrl = TextEditingController();
  ReviewDecisionType? _decision;
  String _reasonCode = 'incomplete_information';
  bool _submitting = false;

  final Set<String> _fields = {};
  final Map<String, TextEditingController> _fieldReasonCtrls = {};

  @override
  void dispose() {
    _reasonCtrl.dispose();
    _notesCtrl.dispose();
    for (final c in _fieldReasonCtrls.values) {
      c.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final item = widget.item;
    final title = item.displayName.isEmpty
        ? 'Registration Review'
        : 'Registration Review - ${item.displayName}';

    return ListView(
      padding: EdgeInsets.zero,
      children: [
        AdminPageHeader(
          title: title,
          urduTitle: 'رجسٹریشن جائزہ',
          breadcrumb: 'Dashboard > Moderation > Registration Queue > Review',
          trailing: AppTextButton(
            label: 'Back',
            icon: const Icon(Icons.arrow_back_rounded, size: 18),
            onPressed: () => context.go(Routes.adminRegistrations),
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.s6,
            0,
            AppSpacing.s6,
            AppSpacing.s8,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _ContextBanner(
                item: item,
                readOnly: !widget.access.canDecideRegistrations,
              ),
              const SizedBox(height: AppSpacing.s5),
              AppCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const AdminSectionLabel('Submitted details'),
                    const SizedBox(height: AppSpacing.s4),
                    DetailGrid(items: _detailsFor(item)),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.s5),
              AppCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const AdminSectionLabel('Uploaded documents'),
                    const SizedBox(height: AppSpacing.s4),
                    DocumentRows(documents: item.documents),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.s5),
              if (widget.access.canDecideRegistrations)
                _DecisionCard(
                  selectedDecision: _decision,
                  reasonCode: _reasonCode,
                  reasonController: _reasonCtrl,
                  notesController: _notesCtrl,
                  submitting: _submitting,
                  fieldOptions: item.isTeacher ? teacherChangeFields : null,
                  selectedFields: _fields,
                  fieldReasonController: _fieldReasonController,
                  onFieldsChanged: (next) => setState(() {
                    _fields
                      ..clear()
                      ..addAll(next);
                  }),
                  onDecisionChanged: (decision) => setState(() {
                    _decision = decision;
                    _reasonCtrl.clear();
                  }),
                  onReasonCodeChanged: (code) =>
                      setState(() => _reasonCode = code),
                  onTextChanged: () => setState(() {}),
                  onSubmit: _submitDecision,
                )
              else
                const AppCard(
                  child: Row(
                    children: [
                      Icon(Icons.visibility_outlined, color: AppColors.info),
                      SizedBox(width: AppSpacing.s3),
                      Expanded(
                        child: Text(
                          'Read-only review access',
                          style: AppTypography.body,
                        ),
                      ),
                    ],
                  ),
                ),
              if (item.decisions.isNotEmpty) ...[
                const SizedBox(height: AppSpacing.s5),
                _HistoryCard(decisions: item.decisions),
              ],
            ],
          ),
        ),
      ],
    );
  }

  List<DetailItem> _detailsFor(RegistrationCaseDto item) {
    return [];
  }

  Future<void> _submitDecision() async {}

  TextEditingController _fieldReasonController(String field) =>
      _fieldReasonCtrls.putIfAbsent(field, TextEditingController.new);

  bool get _canSubmit {
    return false;
  }
}

class _ContextBanner extends StatelessWidget {
  const _ContextBanner({required this.item, required this.readOnly});

  final RegistrationCaseDto item;
  final bool readOnly;

  @override
  Widget build(BuildContext context) {
    final color = item.isSlaOverdue
        ? AppColors.error
        : item.isSlaApproaching
        ? AppColors.warning
        : AppColors.info;
    final bg = item.isSlaOverdue
        ? AppColors.errorSubtle
        : item.isSlaApproaching
        ? AppColors.warningSubtle
        : AppColors.infoSubtle;
    return Container(
      padding: const EdgeInsets.all(AppSpacing.s4),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(AppRadius.lg),
        border: Border.all(color: color.withValues(alpha: 0.35)),
      ),
      child: Wrap(
        spacing: AppSpacing.s3,
        runSpacing: AppSpacing.s3,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          RegistrationStatusBadge(status: item.status),
          SlaBadge(item: item),
          _BannerText(label: 'Submitted', value: item.submittedDateLabel),
          _BannerText(label: 'SLA', value: item.slaDateLabel),
          _BannerText(
            label: 'Assigned',
            value: item.assignedToId == null ? 'Unassigned' : 'Assigned',
          ),
          if (readOnly)
            const AppStatusBadge(label: 'Read only', type: BadgeType.info),
        ],
      ),
    );
  }
}

class _BannerText extends StatelessWidget {
  const _BannerText({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Text(
      '$label: $value',
      style: AppTypography.bodySmall.copyWith(
        color: AppColors.textSecondary,
        fontWeight: FontWeight.w600,
      ),
    );
  }
}

class _DecisionCard extends StatelessWidget {
  const _DecisionCard({
    required this.selectedDecision,
    required this.reasonCode,
    required this.reasonController,
    required this.notesController,
    required this.submitting,
    required this.onDecisionChanged,
    required this.onReasonCodeChanged,
    required this.onTextChanged,
    required this.onSubmit,
    this.fieldOptions,
    this.selectedFields = const {},
    this.fieldReasonController,
    this.onFieldsChanged,
  });

  final List<AppSelectionOption>? fieldOptions;
  final Set<String> selectedFields;
  final TextEditingController Function(String field)? fieldReasonController;
  final ValueChanged<Set<String>>? onFieldsChanged;

  final ReviewDecisionType? selectedDecision;
  final String reasonCode;
  final TextEditingController reasonController;
  final TextEditingController notesController;
  final bool submitting;
  final ValueChanged<ReviewDecisionType> onDecisionChanged;
  final ValueChanged<String> onReasonCodeChanged;
  final VoidCallback onTextChanged;
  final VoidCallback onSubmit;

  bool get _needsReason =>
      selectedDecision == ReviewDecisionType.reject ||
      selectedDecision == ReviewDecisionType.requestChanges;

  bool get _canSubmit {
    return false;
  }

  @override
  Widget build(BuildContext context) {
    final submitLabel = switch (selectedDecision) {
      ReviewDecisionType.approve => 'Submit Approval',
      ReviewDecisionType.reject => 'Submit Rejection',
      ReviewDecisionType.requestChanges => 'Send Changes Request',
      null => 'Submit Decision',
    };

    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const AdminSectionLabel('Decision'),
          const SizedBox(height: AppSpacing.s4),
          Wrap(
            spacing: AppSpacing.s3,
            runSpacing: AppSpacing.s3,
            children: [
              AppPrimaryButton(
                label: 'Approve',
                icon: const Icon(Icons.check_rounded, size: 18),
                onPressed: () => onDecisionChanged(ReviewDecisionType.approve),
              ),
              AppDangerButton(
                label: 'Reject',
                onPressed: () => onDecisionChanged(ReviewDecisionType.reject),
              ),
              AppOutlineButton(
                label: 'Request Changes',
                icon: const Icon(Icons.edit_note_rounded, size: 18),
                onPressed: () =>
                    onDecisionChanged(ReviewDecisionType.requestChanges),
              ),
            ],
          ),
          if (_needsReason) ...[
            const SizedBox(height: AppSpacing.s4),
            if (selectedDecision == ReviewDecisionType.reject) ...[
              DropdownButtonFormField<String>(
                initialValue: reasonCode,
                decoration: const InputDecoration(labelText: 'Reason Code'),
                items: const [
                  DropdownMenuItem(
                    value: 'incomplete_information',
                    child: Text('Incomplete Information'),
                  ),
                  DropdownMenuItem(
                    value: 'missing_documents',
                    child: Text('Missing Documents'),
                  ),
                  DropdownMenuItem(
                    value: 'expired_application',
                    child: Text('Expired Application'),
                  ),
                  DropdownMenuItem(
                    value: 'invalid_identity',
                    child: Text('Invalid Identity'),
                  ),
                  DropdownMenuItem(value: 'other', child: Text('Other')),
                ],
                onChanged: (value) {
                  if (value != null) {
                    onReasonCodeChanged(value);
                  }
                },
              ),
              const SizedBox(height: AppSpacing.s4),
            ],
            if (selectedDecision == ReviewDecisionType.requestChanges &&
                fieldOptions != null) ...[
              Text('Fields to change', style: AppTypography.formLabel),
              const SizedBox(height: AppSpacing.s2),
              AppSelectionChipGroup(
                key: const Key('request-change-fields'),
                options: fieldOptions!,
                selectedIds: selectedFields,
                multiSelect: true,
                onChanged: (next) => onFieldsChanged?.call(next),
              ),
              for (final option in fieldOptions!)
                if (selectedFields.contains(option.id)) ...[
                  const SizedBox(height: AppSpacing.s3),
                  AppTextField(
                    label: 'Reason: ${option.label} (optional)',
                    controller: fieldReasonController!(option.id),
                    maxLength: 500,
                    onChanged: (_) => onTextChanged(),
                  ),
                ],
              const SizedBox(height: AppSpacing.s4),
            ],
            AppTextField(
              label: selectedDecision == ReviewDecisionType.reject
                  ? 'Reason for Rejection'
                  : (fieldOptions != null && selectedFields.isNotEmpty)
                  ? 'Message to applicant (optional)'
                  : 'Required Changes',
              helperText:
                  (selectedDecision == ReviewDecisionType.requestChanges &&
                      selectedFields.isNotEmpty)
                  ? 'Shown to the applicant with the requested fields.'
                  : 'Minimum 20 characters',
              controller: reasonController,
              maxLines: 4,
              onChanged: (_) => onTextChanged(),
            ),
          ],
          const SizedBox(height: AppSpacing.s4),
          AppTextField(
            label: 'Internal Notes (optional)',
            helperText: 'Stored with the review decision.',
            controller: notesController,
            maxLines: 3,
            onChanged: (_) => onTextChanged(),
          ),
          const SizedBox(height: AppSpacing.s5),
          Align(
            alignment: Alignment.centerRight,
            child: selectedDecision == ReviewDecisionType.reject
                ? AppDangerButton(
                    label: submitLabel,
                    isLoading: submitting,
                    onPressed: _canSubmit ? onSubmit : null,
                  )
                : AppPrimaryButton(
                    label: submitLabel,
                    isLoading: submitting,
                    onPressed: _canSubmit ? onSubmit : null,
                  ),
          ),
        ],
      ),
    );
  }
}

class _HistoryCard extends StatelessWidget {
  const _HistoryCard({required this.decisions});

  final List<RegistrationDecisionDto> decisions;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const AdminSectionLabel('Review history'),
          const SizedBox(height: AppSpacing.s4),
          for (final decision in decisions) ...[
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Icon(
                  Icons.history_rounded,
                  size: 18,
                  color: AppColors.primary,
                ),
                const SizedBox(width: AppSpacing.s3),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        decision.decision.replaceAll('_', ' '),
                        style: AppTypography.body.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      Text(
                        AppDateFormatter.formatDateTime(decision.decidedAt),
                        style: AppTypography.caption.copyWith(
                          color: AppColors.textSecondary,
                        ),
                      ),
                      if (decision.notes != null && decision.notes!.isNotEmpty)
                        Text(decision.notes!, style: AppTypography.bodySmall),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.s4),
          ],
        ],
      ),
    );
  }
}

const teacherChangeFields = [
  AppSelectionOption(id: 'full_name', label: 'Full name'),
  AppSelectionOption(id: 'location_id', label: 'City'),
  AppSelectionOption(id: 'maslak_id', label: 'Maslak'),
  AppSelectionOption(id: 'qualifications', label: 'Qualifications'),
  AppSelectionOption(id: 'years_experience', label: 'Years of experience'),
  AppSelectionOption(id: 'subjects', label: 'Subjects'),
  AppSelectionOption(id: 'bio', label: 'Bio'),
  AppSelectionOption(id: 'credential_documents', label: 'Credential documents'),
];
