import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/route_guards.dart';
import '../../../../core/utils/date_formatter.dart';
import '../../../../providers/platform_providers.dart';
import '../../../../shared/widgets/ui/ui.dart';
import '../../../../theme/app_theme_tokens.dart';
import '../../../admin/presentation/widgets/admin_access.dart';
import '../../../admin/presentation/admin_feedback.dart';
import '../../data/models/support_case_dto.dart';
import '../providers/support_case_providers.dart';
import '../widgets/support_case_widgets.dart';

class AdminSupportCaseDetailScreen extends ConsumerStatefulWidget {
  const AdminSupportCaseDetailScreen({super.key, required this.caseId});

  final String caseId;

  @override
  ConsumerState<AdminSupportCaseDetailScreen> createState() =>
      _AdminSupportCaseDetailScreenState();
}

class _AdminSupportCaseDetailScreenState
    extends ConsumerState<AdminSupportCaseDetailScreen> {
  final _responseController = TextEditingController();
  final _notesController = TextEditingController();
  String _visibility = 'user_visible';
  String? _selectedStatus;
  String? _loadedStatus;
  bool _working = false;

  @override
  void dispose() {
    _responseController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  Future<void> _refresh() async {}

  Future<void> _assign() async {
    await _perform(
      () => ref.read(supportCaseRepositoryProvider).assignToSelf(widget.caseId),
      'Case assigned to you.',
    );
  }

  Future<void> _sendResponse(SupportCaseDto supportCase) async {}

  Future<void> _updateStatus(SupportCaseDto supportCase) async {}

  Future<void> _perform(
    Future<void> Function() action,
    String successMessage,
  ) async {}

  Future<void> _openAttachment(
    SupportCaseAttachmentDto attachment, {
    required bool download,
  }) async {}

  @override
  Widget build(BuildContext context) {
    final caseAsync = ref.watch(adminSupportCaseDetailProvider(widget.caseId));
    final access = AdminAccess(ref.watch(rbacProvider));
    return caseAsync.when(
      loading: () => const SupportScrollBody(
        maxWidth: 1200,
        child: AppSkeleton(width: double.infinity, height: 620),
      ),
      error: (error, _) => SupportScrollBody(
        child: AppErrorState(
          title: AdminFeedback.load(
            error,
            resourceEn: 'case',
            resourceUr: 'کیس',
          ).title,
          subtitle: AdminFeedback.load(
            error,
            resourceEn: 'case',
            resourceUr: 'کیس',
          ).subtitle,
          onRetry: _refresh,
        ),
      ),
      data: (supportCase) {
        if (_loadedStatus != supportCase.status) {
          _loadedStatus = supportCase.status;
          _selectedStatus = null;
        }
        final allowedStatuses = _allowedNextStatuses(supportCase.status);
        return SupportScrollBody(
          maxWidth: 1200,
          onRefresh: _refresh,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              SupportPageHeader(
                title: 'Case ${supportCase.referenceNumber}',
                urduTitle: 'کیس ${supportCase.referenceNumber}',
                subtitle: supportCase.subject,
                onBack: () => context.go(Routes.adminSupportCases),
              ),
              const SizedBox(height: AppSpacing.s5),
              LayoutBuilder(
                builder: (context, constraints) {
                  final details = _CaseDetails(
                    supportCase: supportCase,
                    onOpenAttachment: _openAttachment,
                  );
                  final handling = _CaseHandling(
                    supportCase: supportCase,
                    readOnly: !access.canViewComplaintsQueue,
                    working: _working,
                    responseController: _responseController,
                    notesController: _notesController,
                    visibility: _visibility,
                    selectedStatus: _selectedStatus,
                    allowedStatuses: allowedStatuses,
                    onVisibilityChanged: (value) =>
                        setState(() => _visibility = value),
                    onStatusChanged: (value) =>
                        setState(() => _selectedStatus = value),
                    onAssign: _assign,
                    onSendResponse: () => _sendResponse(supportCase),
                    onUpdateStatus: () => _updateStatus(supportCase),
                    onArchive: () => _perform(
                      () => ref
                          .read(supportCaseRepositoryProvider)
                          .updateStatus(widget.caseId, 'archived'),
                      'Case archived.',
                    ),
                    onReopen: () => _perform(
                      () => ref
                          .read(supportCaseRepositoryProvider)
                          .updateStatus(widget.caseId, 'reopened'),
                      'Case reopened.',
                    ),
                  );
                  if (constraints.maxWidth < 880) {
                    return Column(
                      children: [
                        details,
                        const SizedBox(height: AppSpacing.s4),
                        handling,
                      ],
                    );
                  }
                  return Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(flex: 3, child: details),
                      const SizedBox(width: AppSpacing.s4),
                      Expanded(flex: 2, child: handling),
                    ],
                  );
                },
              ),
            ],
          ),
        );
      },
    );
  }
}

class _CaseDetails extends StatelessWidget {
  const _CaseDetails({
    required this.supportCase,
    required this.onOpenAttachment,
  });

  final SupportCaseDto supportCase;
  final Future<void> Function(
    SupportCaseAttachmentDto attachment, {
    required bool download,
  })
  onOpenAttachment;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        SupportSectionCard(
          title: 'Case Details',
          urduTitle: 'کیس کی تفصیل',
          icon: Icons.description_outlined,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Wrap(
                spacing: AppSpacing.s2,
                runSpacing: AppSpacing.s2,
                children: [
                  SupportTypeBadge(caseType: supportCase.caseType),
                  SupportStatusBadge(status: supportCase.status),
                ],
              ),
              const SizedBox(height: AppSpacing.s3),
              SupportInfoRow(
                label: 'Reference',
                value: supportCase.referenceNumber,
              ),
              SupportInfoRow(
                label: 'Submitter',
                value: supportCase.submitterLabel,
              ),
              SupportInfoRow(
                label: 'Submitter ID',
                value: supportCase.createdByUserId.isEmpty
                    ? 'Unavailable'
                    : supportCase.createdByUserId,
              ),
              SupportInfoRow(
                label: 'Submitted',
                value: AppDateFormatter.formatDateTime(supportCase.createdAt),
              ),
              SupportInfoRow(
                label: 'Assigned To',
                value: supportCase.assignedToId ?? 'Unassigned',
              ),
              SupportInfoRow(
                label: 'SLA Deadline',
                value: supportCase.slaDueAt == null
                    ? 'Not configured'
                    : AppDateFormatter.formatDateTime(supportCase.slaDueAt),
              ),
              const SizedBox(height: AppSpacing.s3),
              Text(supportCase.subject, style: AppTypography.h5),
              const SizedBox(height: AppSpacing.s2),
              Text(supportCase.description, style: AppTypography.bodyLarge),
              if (supportCase.attachments.isNotEmpty) ...[
                const SizedBox(height: AppSpacing.s4),
                Text('Attachments', style: AppTypography.h6),
                const SizedBox(height: AppSpacing.s2),
                for (final attachment in supportCase.attachments)
                  SupportAttachmentRow(
                    attachment: attachment,
                    onPreview: () =>
                        onOpenAttachment(attachment, download: false),
                    onDownload: () =>
                        onOpenAttachment(attachment, download: true),
                  ),
              ],
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.s4),
        SupportSectionCard(
          title: 'Response Thread',
          urduTitle: 'جوابی گفتگو',
          icon: Icons.forum_outlined,
          child: supportCase.messages.isEmpty
              ? Text(
                  'No responses yet. Send the first response to start the conversation.',
                  style: AppTypography.bodySmall.copyWith(
                    color: AppColors.textSecondary,
                  ),
                )
              : Column(
                  children: [
                    for (final message in supportCase.messages)
                      _AdminThreadMessage(
                        message: message,
                        isSubmitter:
                            message.createdByUserId ==
                            supportCase.createdByUserId,
                      ),
                  ],
                ),
        ),
      ],
    );
  }
}

class _CaseHandling extends StatelessWidget {
  const _CaseHandling({
    required this.supportCase,
    required this.readOnly,
    required this.working,
    required this.responseController,
    required this.notesController,
    required this.visibility,
    required this.selectedStatus,
    required this.allowedStatuses,
    required this.onVisibilityChanged,
    required this.onStatusChanged,
    required this.onAssign,
    required this.onSendResponse,
    required this.onUpdateStatus,
    required this.onArchive,
    required this.onReopen,
  });

  final SupportCaseDto supportCase;
  final bool readOnly;
  final bool working;
  final TextEditingController responseController;
  final TextEditingController notesController;
  final String visibility;
  final String? selectedStatus;
  final List<String> allowedStatuses;
  final ValueChanged<String> onVisibilityChanged;
  final ValueChanged<String?> onStatusChanged;
  final VoidCallback onAssign;
  final VoidCallback onSendResponse;
  final VoidCallback onUpdateStatus;
  final VoidCallback onArchive;
  final VoidCallback onReopen;

  @override
  Widget build(BuildContext context) {
    if (readOnly) {
      return const AppCard(
        child: Row(
          children: [
            Icon(Icons.visibility_outlined, color: AppColors.info),
            SizedBox(width: AppSpacing.s3),
            Expanded(
              child: Text(
                'Read-only auditor access. Case actions are unavailable.',
              ),
            ),
          ],
        ),
      );
    }
    return SupportSectionCard(
      title: 'Case Handling',
      urduTitle: 'کیس کا انتظام',
      icon: Icons.support_agent_rounded,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (supportCase.status == 'open') ...[
            AppPrimaryButton(
              key: const Key('admin-support-assign'),
              label: 'Assign to Me',
              isLoading: working,
              onPressed: working ? null : onAssign,
            ),
            const SizedBox(height: AppSpacing.s4),
          ],
          if (allowedStatuses.isNotEmpty)
            AppDropdown<String>(
              label: 'Next Status',
              urduLabel: 'اگلی حالت',
              value: allowedStatuses.contains(selectedStatus)
                  ? selectedStatus
                  : null,
              hint: 'Select a valid next status',
              items: [
                for (final status in allowedStatuses)
                  DropdownMenuItem(
                    value: status,
                    child: Text(humanizeSupportValue(status)),
                  ),
              ],
              onChanged: onStatusChanged,
            )
          else
            Text(
              'No further status action is available.',
              style: AppTypography.bodySmall.copyWith(
                color: AppColors.textSecondary,
              ),
            ),
          const SizedBox(height: AppSpacing.s3),
          AppDropdown<String>(
            label: 'Message Visibility',
            value: visibility,
            items: const [
              DropdownMenuItem(
                value: 'user_visible',
                child: Text('Visible to Submitter'),
              ),
              DropdownMenuItem(value: 'internal', child: Text('Internal Note')),
            ],
            onChanged: (value) {
              if (value != null) onVisibilityChanged(value);
            },
          ),
          const SizedBox(height: AppSpacing.s3),
          AppTextField(
            key: const Key('admin-support-response'),
            label: visibility == 'internal'
                ? 'Internal Note'
                : 'Write Response',
            urduLabel: visibility == 'internal'
                ? 'اندرونی نوٹ'
                : 'جواب تحریر کریں',
            controller: responseController,
            maxLines: 6,
            hint: visibility == 'internal'
                ? 'Add a note that the submitter cannot see.'
                : 'Write a helpful response to the submitter.',
          ),
          const SizedBox(height: AppSpacing.s3),
          AppTextField(
            label: 'Status Note / Reason',
            urduLabel: 'حالت کی وجہ',
            controller: notesController,
            maxLines: 3,
            helperText: selectedStatus == 'rejected'
                ? 'Required when rejecting a case.'
                : 'Optional internal audit note.',
          ),
          const SizedBox(height: AppSpacing.s4),
          AppPrimaryButton(
            key: const Key('admin-support-send-response'),
            label: 'Send Response & Update',
            urduLabel: 'جواب بھیجیں اور حالت اپ ڈیٹ کریں',
            isLoading: working,
            onPressed: working ? null : onSendResponse,
          ),
          const SizedBox(height: AppSpacing.s2),
          AppOutlineButton(
            label: 'Update Status Only',
            urduLabel: 'صرف حالت اپ ڈیٹ کریں',
            primary: true,
            onPressed: working || allowedStatuses.isEmpty
                ? null
                : onUpdateStatus,
          ),
          if (supportCase.status == 'resolved' ||
              supportCase.status == 'rejected') ...[
            const SizedBox(height: AppSpacing.s2),
            AppOutlineButton(
              label: 'Reopen Case',
              onPressed: working ? null : onReopen,
            ),
            const SizedBox(height: AppSpacing.s2),
            AppTextButton(
              label: 'Close & Archive',
              onPressed: working ? null : onArchive,
            ),
          ],
        ],
      ),
    );
  }
}

class _AdminThreadMessage extends StatelessWidget {
  const _AdminThreadMessage({required this.message, required this.isSubmitter});

  final SupportCaseMessageDto message;
  final bool isSubmitter;

  @override
  Widget build(BuildContext context) {
    final internal = message.visibility == 'internal';
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: AppSpacing.s3),
      padding: const EdgeInsets.all(AppSpacing.s3),
      decoration: BoxDecoration(
        color: internal
            ? AppColors.warningSubtle
            : isSubmitter
            ? AppColors.surfaceSunken
            : AppColors.primarySubtle,
        borderRadius: BorderRadius.circular(AppRadius.lg),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  internal
                      ? 'Internal Note'
                      : isSubmitter
                      ? 'Submitter'
                      : 'Platform Response',
                  style: AppTypography.h6,
                ),
              ),
              if (internal)
                const AppStatusBadge(
                  label: 'Internal',
                  type: BadgeType.warning,
                ),
            ],
          ),
          Text(
            AppDateFormatter.formatDateTime(message.createdAt),
            style: AppTypography.caption.copyWith(
              color: AppColors.textTertiary,
            ),
          ),
          const SizedBox(height: AppSpacing.s2),
          Text(message.body),
        ],
      ),
    );
  }
}

List<String> _allowedNextStatuses(String current) {
  return [];
}
