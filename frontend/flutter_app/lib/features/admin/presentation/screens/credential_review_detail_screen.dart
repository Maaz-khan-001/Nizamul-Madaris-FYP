import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/route_guards.dart';
import '../../../../core/utils/date_formatter.dart';
import '../../../../providers/platform_providers.dart';
import '../../../../shared/widgets/ui/ui.dart';
import '../../../../theme/app_theme_tokens.dart';
import '../../data/models/admin_moderation_dto.dart';
import '../../data/models/registration_case_dto.dart';
import '../admin_feedback.dart';
import '../providers/admin_notifier.dart';
import '../widgets/admin_access.dart';
import '../widgets/admin_registration_widgets.dart';
import 'credential_queue_screen.dart';

class CredentialReviewDetailScreen extends ConsumerWidget {
  const CredentialReviewDetailScreen({
    super.key,
    required this.credentialId,
    this.initialCredential,
  });

  final String credentialId;
  final AdminCredentialDto? initialCredential;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final access = AdminAccess(ref.watch(rbacProvider));
    if (!access.canViewCredentialQueue) {
      return const AppEmptyState(
        title: 'Credential review unavailable',
        subtitle: 'Your platform role cannot access this record.',
        icon: Icons.lock_outline,
      );
    }

    if (initialCredential != null) {
      return _CredentialReviewBody(
        credential: initialCredential!,
        canDecide: access.canDecideCredentials,
      );
    }
    return ref
        .watch(adminCredentialDetailProvider(credentialId))
        .when(
          loading: () =>
              const Center(child: CircularProgressIndicator(strokeWidth: 2)),
          error: (error, _) => AppErrorState(
            title: AdminFeedback.load(
              error,
              resourceEn: 'credential',
              resourceUr: 'سند',
            ).title,
            subtitle: AdminFeedback.load(
              error,
              resourceEn: 'credential',
              resourceUr: 'سند',
            ).subtitle,
            onRetry: () =>
                ref.invalidate(adminCredentialDetailProvider(credentialId)),
          ),
          data: (credential) => _CredentialReviewBody(
            credential: credential,
            canDecide: access.canDecideCredentials,
          ),
        );
  }
}

class _CredentialReviewBody extends ConsumerStatefulWidget {
  const _CredentialReviewBody({
    required this.credential,
    required this.canDecide,
  });

  final AdminCredentialDto credential;
  final bool canDecide;

  @override
  ConsumerState<_CredentialReviewBody> createState() =>
      _CredentialReviewBodyState();
}

class _CredentialReviewBodyState extends ConsumerState<_CredentialReviewBody> {
  final _reasonController = TextEditingController();
  String? _decision;
  bool _submitting = false;

  @override
  void dispose() {
    _reasonController.dispose();
    super.dispose();
  }

  bool get _canSubmit {
    if (_decision == null || _submitting || !widget.credential.canDecide) {
      return false;
    }
    return _decision == 'approve' || _reasonController.text.trim().length >= 20;
  }

  @override
  Widget build(BuildContext context) {
    final item = widget.credential;
    return ColoredBox(
      color: AppColors.surfaceCanvas,
      child: ListView(
        padding: const EdgeInsets.only(bottom: AppSpacing.s8),
        children: [
          AdminPageHeader(
            title: 'Credential Review — ${item.teacherName}',
            urduTitle: 'اسناد کا جائزہ',
            breadcrumb:
                'Dashboard > Moderation > Credential Verification > ${item.teacherName}',
            trailing: AppOutlineButton(
              label: 'Back to Queue',
              isSmall: true,
              icon: const Icon(Icons.arrow_back_rounded, size: 18),
              onPressed: () => context.go(Routes.adminCredentials),
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.s6),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Container(
                  padding: const EdgeInsets.all(AppSpacing.s5),
                  decoration: BoxDecoration(
                    color: AppColors.surfaceDefault,
                    borderRadius: BorderRadius.circular(AppRadius.xl),
                    border: Border.all(color: AppColors.borderDefault),
                    boxShadow: AppElevation.restingCard,
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        width: 52,
                        height: 52,
                        decoration: BoxDecoration(
                          color: AppColors.primarySubtle,
                          borderRadius: BorderRadius.circular(AppRadius.lg),
                        ),
                        child: const Icon(
                          Icons.verified_user_rounded,
                          color: AppColors.primary,
                          size: 28,
                        ),
                      ),
                      const SizedBox(width: AppSpacing.s4),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Expanded(
                                  child: Text(
                                    item.teacherName,
                                    style: AppTypography.h4,
                                  ),
                                ),
                                CredentialStatusBadge(status: item.status),
                              ],
                            ),
                            const SizedBox(height: AppSpacing.s1),
                            Text(
                              '${item.title} · ${_humanize(item.credentialType)}',
                              style: AppTypography.bodySmall.copyWith(
                                color: AppColors.textSecondary,
                              ),
                            ),
                            const SizedBox(height: AppSpacing.s4),
                            Wrap(
                              spacing: AppSpacing.s3,
                              runSpacing: AppSpacing.s2,
                              children: [
                                _PillBadge(
                                  icon: Icons.layers_outlined,
                                  label: 'Version ${item.versionNumber}',
                                  isHighlight: item.isUpdate,
                                ),
                                _PillBadge(
                                  icon: Icons.assignment_outlined,
                                  label: item.submissionType,
                                ),
                                _PillBadge(
                                  icon: Icons.calendar_today_outlined,
                                  label: 'Submitted ${item.submittedDateLabel}',
                                ),
                                _PillBadge(
                                  icon: Icons.person_outline,
                                  label:
                                      'Reviewer: ${item.reviewedBy ?? "Unassigned"}',
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: AppSpacing.s4),

                if (item.isUpdate) ...[
                  Container(
                    padding: const EdgeInsets.all(AppSpacing.s4),
                    decoration: BoxDecoration(
                      color: AppColors.warningSubtle,
                      borderRadius: BorderRadius.circular(AppRadius.lg),
                      border: Border.all(
                        color: AppColors.warning.withValues(alpha: 0.3),
                      ),
                    ),
                    child: Row(
                      children: [
                        const Icon(
                          Icons.info_outline_rounded,
                          color: AppColors.warning,
                          size: 22,
                        ),
                        const SizedBox(width: AppSpacing.s3),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Credential Renewal / Update (Version ${item.versionNumber})',
                                style: AppTypography.bodySmall.copyWith(
                                  fontWeight: FontWeight.w700,
                                  color: AppColors.textPrimary,
                                ),
                              ),
                              const SizedBox(height: AppSpacing.s1),
                              Text(
                                'Approving this submission will certify this new document set and supersede previous version v${item.versionNumber - 1}.',
                                style: AppTypography.caption.copyWith(
                                  color: AppColors.textSecondary,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: AppSpacing.s4),
                ],

                LayoutBuilder(
                  builder: (context, constraints) {
                    final profile = AppCard(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              const Icon(
                                Icons.person_outline_rounded,
                                size: 20,
                                color: AppColors.primary,
                              ),
                              const SizedBox(width: AppSpacing.s2),
                              const Expanded(
                                child: AdminSectionLabel(
                                  'Teacher & Profile Information',
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: AppSpacing.s4),
                          _DetailRow(
                            label: 'Teacher Full Name',
                            value: item.teacherName,
                          ),
                          _DetailRow(
                            label: 'Teacher Profile ID',
                            value: item.teacherProfileId,
                            isMonospace: true,
                          ),
                          _DetailRow(
                            label: 'User Account ID',
                            value: item.teacherUserId,
                            isMonospace: true,
                          ),
                          _DetailRow(
                            label: 'Credential Type',
                            value: _humanize(item.credentialType),
                          ),
                          _DetailRow(
                            label: 'Credential Title',
                            value: item.title,
                          ),
                          _DetailRow(
                            label: 'Submission Type',
                            value: item.submissionType,
                          ),
                          _DetailRow(
                            label: 'Document Version',
                            value: 'v${item.versionNumber}',
                          ),
                          _DetailRow(
                            label: 'Submission Date',
                            value: item.submittedDateLabel,
                          ),
                        ],
                      ),
                    );

                    final document = AppCard(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              const Icon(
                                Icons.file_present_outlined,
                                size: 20,
                                color: AppColors.primary,
                              ),
                              const SizedBox(width: AppSpacing.s2),
                              const Expanded(
                                child: AdminSectionLabel(
                                  'Submitted Documents & Verification',
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: AppSpacing.s4),
                          Container(
                            padding: const EdgeInsets.all(AppSpacing.s4),
                            decoration: BoxDecoration(
                              color: AppColors.surfaceSunken,
                              borderRadius: BorderRadius.circular(AppRadius.lg),
                              border: Border.all(
                                color: AppColors.borderDefault,
                              ),
                            ),
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Container(
                                  padding: const EdgeInsets.all(AppSpacing.s3),
                                  decoration: BoxDecoration(
                                    color: AppColors.primarySubtle,
                                    borderRadius: BorderRadius.circular(
                                      AppRadius.md,
                                    ),
                                  ),
                                  child: const Icon(
                                    Icons.picture_as_pdf_outlined,
                                    color: AppColors.primary,
                                    size: 24,
                                  ),
                                ),
                                const SizedBox(width: AppSpacing.s3),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(item.title, style: AppTypography.h5),
                                      const SizedBox(height: AppSpacing.s1),
                                      Text(
                                        'File ID: ${item.fileId}',
                                        style: AppTypography.caption.copyWith(
                                          color: AppColors.textSecondary,
                                        ),
                                      ),
                                      const SizedBox(height: AppSpacing.s2),
                                      Row(
                                        children: [
                                          Container(
                                            padding: const EdgeInsets.symmetric(
                                              horizontal: AppSpacing.s2,
                                              vertical: 2,
                                            ),
                                            decoration: BoxDecoration(
                                              color: AppColors.surfaceDefault,
                                              borderRadius:
                                                  BorderRadius.circular(
                                                    AppRadius.sm,
                                                  ),
                                              border: Border.all(
                                                color: AppColors.borderDefault,
                                              ),
                                            ),
                                            child: Text(
                                              'Official Verification Document',
                                              style: AppTypography.caption,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: AppSpacing.s4),
                          DocumentRows(
                            documents: [
                              RegistrationDocumentDto(
                                fileId: item.fileId,
                                label: item.title,
                              ),
                            ],
                          ),
                        ],
                      ),
                    );

                    if (constraints.maxWidth >= 900) {
                      return Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(child: profile),
                          const SizedBox(width: AppSpacing.s4),
                          Expanded(child: document),
                        ],
                      );
                    }
                    return Column(
                      children: [
                        profile,
                        const SizedBox(height: AppSpacing.s4),
                        document,
                      ],
                    );
                  },
                ),

                if (item.reviewNotes?.isNotEmpty ?? false) ...[
                  const SizedBox(height: AppSpacing.s4),
                  AppCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            const Icon(
                              Icons.history_edu_outlined,
                              size: 20,
                              color: AppColors.textSecondary,
                            ),
                            const SizedBox(width: AppSpacing.s2),
                            const Expanded(
                              child: AdminSectionLabel(
                                'Previous Reviewer Notes',
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: AppSpacing.s3),
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(AppSpacing.s4),
                          decoration: BoxDecoration(
                            color: AppColors.surfaceSunken,
                            borderRadius: BorderRadius.circular(AppRadius.lg),
                            border: Border.all(color: AppColors.borderDefault),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                item.reviewNotes!,
                                style: AppTypography.body,
                              ),
                              const SizedBox(height: AppSpacing.s2),
                              Text(
                                'Reviewed by: ${item.reviewedBy ?? "Administrator"} · ${AppDateFormatter.formatDateTime(item.reviewedAt)}',
                                style: AppTypography.caption.copyWith(
                                  color: AppColors.textSecondary,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ],

                if (widget.canDecide && item.canDecide) ...[
                  const SizedBox(height: AppSpacing.s5),
                  AppCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            const Icon(
                              Icons.gavel_rounded,
                              size: 20,
                              color: AppColors.primary,
                            ),
                            const SizedBox(width: AppSpacing.s2),
                            const Expanded(
                              child: AdminSectionLabel(
                                'Verification Decision & Actions',
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: AppSpacing.s2),
                        Text(
                          'Review the submitted document carefully. Credential decisions are recorded with an audit trail and update teacher search matching scores.',
                          style: AppTypography.bodySmall.copyWith(
                            color: AppColors.textSecondary,
                          ),
                        ),
                        const SizedBox(height: AppSpacing.s4),
                        Row(
                          children: [
                            Expanded(
                              child: _DecisionOptionCard(
                                title: 'Approve Credential',
                                subtitle: 'Verify and certify this credential.',
                                icon: Icons.check_circle_outline_rounded,
                                activeColor: AppColors.success,
                                isSelected: _decision == 'approve',
                                onTap: () =>
                                    setState(() => _decision = 'approve'),
                              ),
                            ),
                            const SizedBox(width: AppSpacing.s3),
                            Expanded(
                              child: _DecisionOptionCard(
                                title: 'Reject Credential',
                                subtitle: 'Decline with mandatory explanation.',
                                icon: Icons.cancel_outlined,
                                activeColor: AppColors.error,
                                isSelected: _decision == 'reject',
                                onTap: () =>
                                    setState(() => _decision = 'reject'),
                              ),
                            ),
                          ],
                        ),
                        if (_decision == 'reject') ...[
                          const SizedBox(height: AppSpacing.s4),
                          AppTextField(
                            label: 'Reason for Rejection',
                            urduLabel: 'مسترد کرنے کی وجہ',
                            helperText:
                                '${_reasonController.text.trim().length} / 20 characters minimum',
                            controller: _reasonController,
                            maxLines: 4,
                            onChanged: (_) => setState(() {}),
                          ),
                        ],
                        if (_decision == 'approve') ...[
                          const SizedBox(height: AppSpacing.s4),
                          Container(
                            padding: const EdgeInsets.all(AppSpacing.s3),
                            decoration: BoxDecoration(
                              color: AppColors.successSubtle,
                              borderRadius: BorderRadius.circular(AppRadius.md),
                              border: Border.all(
                                color: AppColors.success.withValues(alpha: 0.3),
                              ),
                            ),
                            child: Row(
                              children: [
                                const Icon(
                                  Icons.check_circle,
                                  color: AppColors.success,
                                  size: 20,
                                ),
                                const SizedBox(width: AppSpacing.s2),
                                Expanded(
                                  child: Text(
                                    'Approving will certify this credential and mark it as officially verified on the teacher\'s public & hiring profile.',
                                    style: AppTypography.bodySmall.copyWith(
                                      color: AppColors.success,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                        if (_decision != null) ...[
                          const SizedBox(height: AppSpacing.s5),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.end,
                            children: [
                              AppTextButton(
                                label: 'Clear Selection',
                                onPressed: _submitting
                                    ? null
                                    : () => setState(() => _decision = null),
                              ),
                              const SizedBox(width: AppSpacing.s3),
                              _decision == 'reject'
                                  ? AppDangerButton(
                                      label: 'Confirm Rejection',
                                      isLoading: _submitting,
                                      onPressed: _canSubmit ? _submit : null,
                                    )
                                  : AppPrimaryButton(
                                      label: 'Confirm Approval',
                                      isLoading: _submitting,
                                      onPressed: _canSubmit ? _submit : null,
                                    ),
                            ],
                          ),
                        ],
                      ],
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _submit() async {}

  String _humanize(String value) => value
      .split('_')
      .where((part) => part.isNotEmpty)
      .map((part) => '${part[0].toUpperCase()}${part.substring(1)}')
      .join(' ');
}

class _PillBadge extends StatelessWidget {
  const _PillBadge({
    required this.icon,
    required this.label,
    this.isHighlight = false,
  });

  final IconData icon;
  final String label;
  final bool isHighlight;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.s3,
        vertical: 4,
      ),
      decoration: BoxDecoration(
        color: isHighlight ? AppColors.warningSubtle : AppColors.surfaceSunken,
        borderRadius: BorderRadius.circular(AppRadius.pill),
        border: Border.all(
          color: isHighlight
              ? AppColors.warning.withValues(alpha: 0.4)
              : AppColors.borderDefault,
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            icon,
            size: 14,
            color: isHighlight ? AppColors.warning : AppColors.textSecondary,
          ),
          const SizedBox(width: AppSpacing.s1),
          Text(
            label,
            style: AppTypography.caption.copyWith(
              color: isHighlight
                  ? AppColors.textPrimary
                  : AppColors.textSecondary,
              fontWeight: isHighlight ? FontWeight.w600 : FontWeight.normal,
            ),
          ),
        ],
      ),
    );
  }
}

class _DetailRow extends StatelessWidget {
  const _DetailRow({
    required this.label,
    required this.value,
    this.isMonospace = false,
  });

  final String label;
  final String value;
  final bool isMonospace;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.s3),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 140,
            child: Text(
              label,
              style: AppTypography.bodySmall.copyWith(
                color: AppColors.textSecondary,
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: AppTypography.bodySmall.copyWith(
                fontWeight: FontWeight.w600,
                fontFamily: isMonospace ? 'monospace' : null,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _DecisionOptionCard extends StatelessWidget {
  const _DecisionOptionCard({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.activeColor,
    required this.isSelected,
    required this.onTap,
  });

  final String title;
  final String subtitle;
  final IconData icon;
  final Color activeColor;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppRadius.lg),
        child: Container(
          padding: const EdgeInsets.all(AppSpacing.s4),
          decoration: BoxDecoration(
            color: isSelected
                ? activeColor.withValues(alpha: 0.08)
                : AppColors.surfaceDefault,
            borderRadius: BorderRadius.circular(AppRadius.lg),
            border: Border.all(
              color: isSelected ? activeColor : AppColors.borderDefault,
              width: isSelected ? 2 : 1,
            ),
          ),
          child: Row(
            children: [
              Icon(
                icon,
                color: isSelected ? activeColor : AppColors.textSecondary,
                size: 24,
              ),
              const SizedBox(width: AppSpacing.s3),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: AppTypography.body.copyWith(
                        fontWeight: FontWeight.w700,
                        color: isSelected ? activeColor : AppColors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      subtitle,
                      style: AppTypography.caption.copyWith(
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
