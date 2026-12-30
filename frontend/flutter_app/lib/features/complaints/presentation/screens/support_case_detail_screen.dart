import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/utils/date_formatter.dart';
import '../../../../shared/widgets/ui/ui.dart';
import '../../../../theme/app_theme_tokens.dart';
import '../../data/models/support_case_dto.dart';
import '../support_case_feedback.dart';
import '../providers/support_case_providers.dart';
import '../widgets/support_case_widgets.dart';

class SupportCaseDetailScreen extends ConsumerStatefulWidget {
  const SupportCaseDetailScreen({
    super.key,
    required this.caseId,
    required this.casesRoute,
    required this.newSubmissionRoute,
  });

  final String caseId;
  final String casesRoute;
  final String newSubmissionRoute;

  @override
  ConsumerState<SupportCaseDetailScreen> createState() =>
      _SupportCaseDetailScreenState();
}

class _SupportCaseDetailScreenState
    extends ConsumerState<SupportCaseDetailScreen> {
  final _messageController = TextEditingController();
  bool _sending = false;

  @override
  void dispose() {
    _messageController.dispose();
    super.dispose();
  }

  Future<void> _refresh() async {
    ref.invalidate(ownSupportCaseDetailProvider(widget.caseId));
    await ref.read(ownSupportCaseDetailProvider(widget.caseId).future);
  }

  Future<void> _sendFollowUp() async {}

  Future<void> _openAttachment(
    SupportCaseAttachmentDto attachment, {
    required bool download,
  }) async {}

  @override
  Widget build(BuildContext context) {
    final caseAsync = ref.watch(ownSupportCaseDetailProvider(widget.caseId));
    return caseAsync.when(
      loading: () => const SupportScrollBody(
        header: SupportPageHeader(
          title: 'Case Details',
          urduTitle: 'کیس کی تفصیل',
        ),
        child: _DetailLoading(),
      ),
      error: (error, _) => SupportScrollBody(
        header: const SupportPageHeader(
          title: 'Case Details',
          urduTitle: 'کیس کی تفصیل',
        ),
        child: AppErrorState(
          title: SupportCaseFeedback.load(
            error,
            resourceEn: 'this case',
            resourceUr: 'یہ کیس',
          ).title,
          subtitle: SupportCaseFeedback.load(
            error,
            resourceEn: 'this case',
            resourceUr: 'یہ کیس',
          ).subtitle,
          onRetry: _refresh,
        ),
      ),
      data: (supportCase) => SupportScrollBody(
        onRefresh: _refresh,
        header: SupportPageHeader(
          title: 'Case ${supportCase.referenceNumber}',
          urduTitle: 'کیس ${supportCase.referenceNumber}',
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            AppCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Text(
                          supportCase.subject,
                          style: AppTypography.h4,
                        ),
                      ),
                      const SizedBox(width: AppSpacing.s2),
                      SupportStatusBadge(
                        status: supportCase.status,
                        submitterProjection: true,
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.s3),
                  Wrap(
                    spacing: AppSpacing.s2,
                    runSpacing: AppSpacing.s2,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      SupportTypeBadge(caseType: supportCase.caseType),
                      Text(
                        'Submitted ${AppDateFormatter.formatDate(supportCase.createdAt)} · Updated ${AppDateFormatter.formatDate(supportCase.updatedAt)}',
                        style: AppTypography.caption.copyWith(
                          color: AppColors.textTertiary,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.s4),
                  const Divider(height: 1, color: AppColors.borderDefault),
                  const SizedBox(height: AppSpacing.s4),
                  Text(supportCase.description, style: AppTypography.bodyLarge),
                  if (supportCase.attachments.isNotEmpty) ...[
                    const SizedBox(height: AppSpacing.s4),
                    Text('Attachments', style: AppTypography.h6),
                    const SizedBox(height: AppSpacing.s2),
                    for (final attachment in supportCase.attachments)
                      SupportAttachmentRow(
                        attachment: attachment,
                        onPreview: () =>
                            _openAttachment(attachment, download: false),
                        onDownload: () =>
                            _openAttachment(attachment, download: true),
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
                  ? const _EmptyThread()
                  : Column(
                      children: [
                        for (final message in supportCase.messages)
                          _ThreadMessage(
                            message: message,
                            isSubmitter:
                                message.createdByUserId ==
                                supportCase.createdByUserId,
                          ),
                      ],
                    ),
            ),
            const SizedBox(height: AppSpacing.s4),
            if (supportCase.acceptsSubmitterFollowUp)
              SupportSectionCard(
                title: 'Add Follow-up',
                urduTitle: 'پیغام شامل کریں',
                icon: Icons.add_comment_outlined,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    AppTextField(
                      key: const Key('support-follow-up-field'),
                      label: 'Message',
                      urduLabel: 'پیغام',
                      controller: _messageController,
                      maxLines: 4,
                      hint: 'Add useful context or answer a support question.',
                      onChanged: (_) => setState(() {}),
                      validator: (value) => (value?.trim().length ?? 0) < 5
                          ? 'Enter at least 5 characters.'
                          : null,
                    ),
                    const SizedBox(height: AppSpacing.s3),
                    Align(
                      alignment: Alignment.centerRight,
                      child: AppPrimaryButton(
                        key: const Key('support-send-follow-up'),
                        label: 'Send',
                        urduLabel: 'بھیجیں',
                        isLoading: _sending,
                        onPressed: _messageController.text.trim().length >= 5
                            ? _sendFollowUp
                            : null,
                      ),
                    ),
                  ],
                ),
              )
            else
              AppCard(
                child: Column(
                  children: [
                    const Icon(
                      Icons.lock_outline_rounded,
                      color: AppColors.textTertiary,
                    ),
                    const SizedBox(height: AppSpacing.s2),
                    Text('This case is closed', style: AppTypography.h6),
                    const SizedBox(height: AppSpacing.s1),
                    Text(
                      'Submit a new case if you need further assistance.',
                      style: AppTypography.bodySmall.copyWith(
                        color: AppColors.textSecondary,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.s3),
                    AppOutlineButton(
                      label: 'New Submission',
                      onPressed: () => context.push(widget.newSubmissionRoute),
                    ),
                  ],
                ),
              ),
            const SizedBox(height: AppSpacing.s4),
            SupportSectionCard(
              title: 'Status History',
              urduTitle: 'حالت کی تاریخ',
              icon: Icons.history_rounded,
              child: Column(
                children: [
                  _HistoryRow(
                    title:
                        'Current status: ${supportCase.submitterStatusLabel}',
                    timestamp: supportCase.updatedAt,
                    color: supportStatusColor(supportCase.status),
                  ),
                  const SizedBox(height: AppSpacing.s3),
                  _HistoryRow(
                    title: 'Case submitted',
                    timestamp: supportCase.createdAt,
                    color: AppColors.primary,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ThreadMessage extends StatelessWidget {
  const _ThreadMessage({required this.message, required this.isSubmitter});

  final SupportCaseMessageDto message;
  final bool isSubmitter;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: AppSpacing.s3),
      padding: const EdgeInsets.all(AppSpacing.s4),
      decoration: BoxDecoration(
        color: isSubmitter ? AppColors.surfaceSunken : AppColors.primarySubtle,
        borderRadius: BorderRadius.circular(AppRadius.lg),
        border: Border.all(
          color: isSubmitter
              ? AppColors.borderDefault
              : AppColors.primarySubtleBorder,
        ),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          CircleAvatar(
            radius: 18,
            backgroundColor: isSubmitter
                ? AppColors.surfaceDefault
                : AppColors.primary,
            child: Icon(
              isSubmitter
                  ? Icons.person_outline_rounded
                  : Icons.support_agent_rounded,
              size: 19,
              color: isSubmitter
                  ? AppColors.textSecondary
                  : AppColors.textInverse,
            ),
          ),
          const SizedBox(width: AppSpacing.s3),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  isSubmitter ? 'You' : 'Nizam ul Madaris Support',
                  style: AppTypography.h6,
                ),
                Text(
                  AppDateFormatter.formatDateTime(message.createdAt),
                  style: AppTypography.caption.copyWith(
                    color: AppColors.textTertiary,
                  ),
                ),
                const SizedBox(height: AppSpacing.s2),
                Text(message.body, style: AppTypography.body),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _EmptyThread extends StatelessWidget {
  const _EmptyThread();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.s4),
      child: Column(
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: const BoxDecoration(
              color: AppColors.surfaceSunken,
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.hourglass_empty_rounded,
              color: AppColors.textTertiary,
            ),
          ),
          const SizedBox(height: AppSpacing.s3),
          Text(
            "Your case is awaiting review. We'll notify you when there's an update.",
            textAlign: TextAlign.center,
            style: AppTypography.bodySmall.copyWith(
              color: AppColors.textSecondary,
            ),
          ),
        ],
      ),
    );
  }
}

class _HistoryRow extends StatelessWidget {
  const _HistoryRow({
    required this.title,
    required this.timestamp,
    required this.color,
  });

  final String title;
  final DateTime? timestamp;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final details = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: AppTypography.body.copyWith(fontWeight: FontWeight.w600),
        ),
        if (MediaQuery.textScalerOf(context).scale(1) > 1.3) ...[
          const SizedBox(height: AppSpacing.s1),
          Text(
            AppDateFormatter.formatDateTime(timestamp),
            style: AppTypography.caption.copyWith(
              color: AppColors.textTertiary,
            ),
          ),
        ],
      ],
    );
    return Row(
      children: [
        Container(
          width: 12,
          height: 12,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: AppSpacing.s3),
        Expanded(child: details),
        if (MediaQuery.textScalerOf(context).scale(1) <= 1.3)
          Text(
            AppDateFormatter.formatDateTime(timestamp),
            style: AppTypography.caption.copyWith(
              color: AppColors.textTertiary,
            ),
          ),
      ],
    );
  }
}

class _DetailLoading extends StatelessWidget {
  const _DetailLoading();

  @override
  Widget build(BuildContext context) {
    return const Column(
      children: [
        AppSkeleton(width: double.infinity, height: 90),
        SizedBox(height: AppSpacing.s4),
        AppSkeleton(width: double.infinity, height: 240),
        SizedBox(height: AppSpacing.s4),
        AppSkeleton(width: double.infinity, height: 180),
      ],
    );
  }
}
