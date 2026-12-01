import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/models/reference_dto.dart';
import '../../../../shared/widgets/ui/ui.dart';
import '../../../../theme/app_theme_tokens.dart';
import '../../data/models/support_case_dto.dart';
import '../widgets/support_case_widgets.dart';

class SupportCaseSubmissionScreen extends ConsumerStatefulWidget {
  const SupportCaseSubmissionScreen({
    super.key,
    required this.casesRoute,
    required this.confirmationRoute,
  });

  final String casesRoute;
  final String confirmationRoute;

  @override
  ConsumerState<SupportCaseSubmissionScreen> createState() =>
      _SupportCaseSubmissionScreenState();
}

class _SupportCaseSubmissionScreenState
    extends ConsumerState<SupportCaseSubmissionScreen> {
  final _formKey = GlobalKey<FormState>();
  final _subjectController = TextEditingController();
  final _descriptionController = TextEditingController();
  SupportCaseType? _type;
  bool _confirmed = false;
  bool _submitting = false;
  bool _uploading = false;
  final List<UploadedFileDto> _attachments = [];

  bool get _hasChanges =>
      _type != null ||
      _subjectController.text.isNotEmpty ||
      _descriptionController.text.isNotEmpty ||
      _attachments.isNotEmpty ||
      _confirmed;

  bool get _canSubmit =>
      !_submitting &&
      !_uploading &&
      _type != null &&
      _subjectController.text.trim().length >= 5 &&
      _descriptionController.text.trim().length >= 20 &&
      _confirmed;

  @override
  void dispose() {
    _subjectController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  Future<void> _cancel() async {}

  Future<void> _pickAttachments() async {}

  Future<void> _submit() async {}

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: !_hasChanges,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _cancel();
      },
      child: SupportScrollBody(
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              SupportPageHeader(
                title: 'Submit Feedback / Complaint',
                urduTitle: 'رائے یا شکایت جمع کریں',
                onBack: _cancel,
              ),
              const SizedBox(height: AppSpacing.s5),
              Container(
                padding: const EdgeInsets.all(AppSpacing.s4),
                decoration: BoxDecoration(
                  color: AppColors.infoSubtle,
                  borderRadius: BorderRadius.circular(AppRadius.lg),
                  border: Border.all(color: AppColors.primarySubtleBorder),
                ),
                child: const Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(Icons.lock_outline_rounded, color: AppColors.info),
                    SizedBox(width: AppSpacing.s3),
                    Expanded(
                      child: Text(
                        'جمع کرائی گئی اصل رائے یا شکایت بعد میں تبدیل نہیں کی جا سکتی۔ کیس کھلا رہنے تک آپ مزید پیغامات شامل کر سکتے ہیں۔',
                        textDirection: TextDirection.rtl,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.s4),
              SupportSectionCard(
                title: 'Submission Type',
                urduTitle: 'درخواست کی قسم',
                icon: Icons.category_outlined,
                child: Column(
                  children: [
                    _SubmissionTypeCard(
                      key: const Key('support-type-complaint'),
                      type: SupportCaseType.complaint,
                      description: 'Specific problem or grievance',
                      icon: Icons.report_problem_outlined,
                      selected: _type == SupportCaseType.complaint,
                      onTap: () =>
                          setState(() => _type = SupportCaseType.complaint),
                    ),
                    const SizedBox(height: AppSpacing.s2),
                    _SubmissionTypeCard(
                      key: const Key('support-type-feature-request'),
                      type: SupportCaseType.featureRequest,
                      description: 'Suggestion for a new feature',
                      icon: Icons.lightbulb_outline_rounded,
                      selected: _type == SupportCaseType.featureRequest,
                      onTap: () => setState(
                        () => _type = SupportCaseType.featureRequest,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.s2),
                    _SubmissionTypeCard(
                      key: const Key('support-type-general-feedback'),
                      type: SupportCaseType.generalFeedback,
                      description: 'Other comments or observations',
                      icon: Icons.chat_bubble_outline_rounded,
                      selected: _type == SupportCaseType.generalFeedback,
                      onTap: () => setState(
                        () => _type = SupportCaseType.generalFeedback,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.s4),
              SupportSectionCard(
                title: 'Subject & Description',
                urduTitle: 'عنوان اور تفصیل',
                icon: Icons.edit_note_rounded,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    AppTextField(
                      key: const Key('support-subject-field'),
                      label: 'Subject',
                      urduLabel: 'عنوان',
                      controller: _subjectController,
                      showLanguageToggle: true,
                      hint: 'Briefly describe the issue or suggestion',
                      onChanged: (_) => setState(() {}),
                      validator: (value) {
                        final length = value?.trim().length ?? 0;
                        if (length < 5) return 'Enter at least 5 characters.';
                        if (length > 150) return 'Use 150 characters or fewer.';
                        return null;
                      },
                    ),
                    Align(
                      alignment: Alignment.centerRight,
                      child: Text(
                        '${_subjectController.text.length}/150',
                        style: AppTypography.caption.copyWith(
                          color: AppColors.textTertiary,
                        ),
                      ),
                    ),
                    const SizedBox(height: AppSpacing.s3),
                    AppTextField(
                      key: const Key('support-description-field'),
                      label: 'Description',
                      urduLabel: 'تفصیل',
                      controller: _descriptionController,
                      showLanguageToggle: true,
                      hint:
                          'Include dates, reference numbers, and relevant context.',
                      helperText: 'Please provide as much detail as possible.',
                      maxLines: 6,
                      onChanged: (_) => setState(() {}),
                      validator: (value) {
                        final length = value?.trim().length ?? 0;
                        if (length < 20) return 'Enter at least 20 characters.';
                        if (length > 5000) {
                          return 'Use 5,000 characters or fewer.';
                        }
                        return null;
                      },
                    ),
                    Align(
                      alignment: Alignment.centerRight,
                      child: Text(
                        '${_descriptionController.text.length}/5000',
                        style: AppTypography.caption.copyWith(
                          color: AppColors.textTertiary,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.s4),
              SupportSectionCard(
                title: 'Attachments (Optional)',
                urduTitle: 'منسلکات (اختیاری)',
                icon: Icons.attach_file_rounded,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    OutlinedButton.icon(
                      key: const Key('support-add-attachments'),
                      onPressed: _uploading ? null : _pickAttachments,
                      icon: _uploading
                          ? const SizedBox(
                              width: 18,
                              height: 18,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : const Icon(Icons.cloud_upload_outlined),
                      label: Text(
                        _uploading
                            ? 'Uploading securely…'
                            : 'Add screenshots or documents',
                      ),
                    ),
                    const SizedBox(height: AppSpacing.s2),
                    Text(
                      'PDF, JPG, or PNG · 5 MB each · Up to 5 files',
                      style: AppTypography.caption.copyWith(
                        color: AppColors.textSecondary,
                      ),
                    ),
                    if (_attachments.isNotEmpty) ...[
                      const SizedBox(height: AppSpacing.s3),
                      for (final file in _attachments)
                        _UploadedAttachment(
                          file: file,
                          onRemove: () =>
                              setState(() => _attachments.remove(file)),
                        ),
                    ],
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.s4),
              SupportSectionCard(
                title: 'Review & Submit',
                urduTitle: 'جائزہ اور جمع',
                icon: Icons.fact_check_outlined,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    SupportInfoRow(
                      label: 'Type',
                      value: _type?.label ?? 'Not selected',
                    ),
                    SupportInfoRow(
                      label: 'Subject',
                      value: _subjectController.text.trim().isEmpty
                          ? 'Not entered'
                          : _subjectController.text.trim(),
                    ),
                    SupportInfoRow(
                      label: 'Attachments',
                      value: '${_attachments.length} selected',
                    ),
                    const SizedBox(height: AppSpacing.s3),
                    CheckboxListTile(
                      key: const Key('support-confirm-checkbox'),
                      value: _confirmed,
                      contentPadding: EdgeInsets.zero,
                      controlAffinity: ListTileControlAffinity.leading,
                      onChanged: _submitting
                          ? null
                          : (value) =>
                                setState(() => _confirmed = value ?? false),
                      title: const Text(
                        'میں تصدیق کرتا/کرتی ہوں کہ معلومات درست ہیں اور یہ درخواست بعد میں تبدیل نہیں ہوگی۔',
                        textDirection: TextDirection.rtl,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.s5),
              LayoutBuilder(
                builder: (context, constraints) {
                  final submit = AppPrimaryButton(
                    key: const Key('support-submit-button'),
                    label: 'Submit',
                    urduLabel: 'جمع کریں',
                    isLoading: _submitting,
                    icon: const Icon(Icons.send_rounded, size: 18),
                    onPressed: _canSubmit ? _submit : null,
                  );
                  final cancel = AppTextButton(
                    label: 'Cancel',
                    urduLabel: 'منسوخ کریں',
                    onPressed: _submitting ? null : _cancel,
                  );
                  final textScale = MediaQuery.textScalerOf(context).scale(1);
                  if (constraints.maxWidth < 480 || textScale > 1.3) {
                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        submit,
                        const SizedBox(height: AppSpacing.s2),
                        cancel,
                      ],
                    );
                  }
                  return Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      cancel,
                      const SizedBox(width: AppSpacing.s3),
                      submit,
                    ],
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SubmissionTypeCard extends StatelessWidget {
  const _SubmissionTypeCard({
    super.key,
    required this.type,
    required this.description,
    required this.icon,
    required this.selected,
    required this.onTap,
  });

  final SupportCaseType type;
  final String description;
  final IconData icon;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: selected ? AppColors.primarySubtle : AppColors.surfaceDefault,
      borderRadius: BorderRadius.circular(AppRadius.lg),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppRadius.lg),
        child: Container(
          padding: const EdgeInsets.all(AppSpacing.s3),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(AppRadius.lg),
            border: Border.all(
              color: selected ? AppColors.primary : AppColors.borderDefault,
              width: selected ? 1.5 : 1,
            ),
          ),
          child: Row(
            children: [
              Container(
                width: 42,
                height: 42,
                decoration: BoxDecoration(
                  color: type == SupportCaseType.complaint
                      ? AppColors.errorSubtle
                      : type == SupportCaseType.featureRequest
                      ? AppColors.infoSubtle
                      : AppColors.primarySubtle,
                  borderRadius: BorderRadius.circular(AppRadius.md),
                ),
                child: Icon(
                  icon,
                  color: type == SupportCaseType.complaint
                      ? AppColors.error
                      : type == SupportCaseType.featureRequest
                      ? AppColors.info
                      : AppColors.primary,
                ),
              ),
              const SizedBox(width: AppSpacing.s3),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(type.label, style: AppTypography.h6),
                    Text(
                      type.urduLabel,
                      style: AppTypography.urduLabel.copyWith(
                        color: AppColors.textSecondary,
                      ),
                      textDirection: TextDirection.rtl,
                    ),
                    Text(
                      description,
                      style: AppTypography.bodySmall.copyWith(
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
              Icon(
                selected ? Icons.radio_button_checked : Icons.radio_button_off,
                color: selected ? AppColors.primary : AppColors.textTertiary,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _UploadedAttachment extends StatelessWidget {
  const _UploadedAttachment({required this.file, required this.onRemove});

  final UploadedFileDto file;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: AppSpacing.s2),
      padding: const EdgeInsets.all(AppSpacing.s3),
      decoration: BoxDecoration(
        color: AppColors.surfaceSunken,
        borderRadius: BorderRadius.circular(AppRadius.md),
      ),
      child: Row(
        children: [
          const Icon(Icons.description_outlined, color: AppColors.primary),
          const SizedBox(width: AppSpacing.s3),
          Expanded(
            child: Text(file.originalFilename, overflow: TextOverflow.ellipsis),
          ),
          IconButton(
            tooltip: 'Remove',
            onPressed: onRemove,
            icon: const Icon(Icons.close_rounded, size: 19),
          ),
        ],
      ),
    );
  }
}
