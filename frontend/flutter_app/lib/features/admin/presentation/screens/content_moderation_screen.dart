import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../providers/platform_providers.dart';
import '../../../../shared/widgets/ui/ui.dart';
import '../../../../theme/app_theme_tokens.dart';
import '../../data/models/admin_moderation_dto.dart';
import '../admin_feedback.dart';
import '../providers/admin_notifier.dart';
import '../widgets/admin_access.dart';
import '../widgets/admin_registration_widgets.dart';

class ContentModerationScreen extends ConsumerStatefulWidget {
  const ContentModerationScreen({super.key});

  @override
  ConsumerState<ContentModerationScreen> createState() =>
      _ContentModerationScreenState();
}

class _ContentModerationScreenState
    extends ConsumerState<ContentModerationScreen> {
  final _searchController = TextEditingController();
  String _contentType = 'all';
  String _status = 'new_report';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final access = AdminAccess(ref.watch(rbacProvider));
    if (!access.canViewContentModeration) {
      return const AppEmptyState(
        title: 'Content moderation unavailable',
        subtitle:
            'Your platform role does not include reported-content review.',
        icon: Icons.lock_outline,
      );
    }

    final reports = ref.watch(adminContentReportListProvider);
    return Scaffold(
      backgroundColor: AppColors.surfaceCanvas,
      body: reports.when(
        loading: () => const _ModerationSkeleton(),
        error: (error, _) => AppErrorState(
          title: AdminFeedback.load(
            error,
            resourceEn: 'content reports',
            resourceUr: 'مواد کی رپورٹس',
          ).title,
          subtitle: AdminFeedback.load(
            error,
            resourceEn: 'content reports',
            resourceUr: 'مواد کی رپورٹس',
          ).subtitle,
          onRetry: () => ref.invalidate(adminContentReportListProvider),
        ),
        data: (items) {
          final visible = _filter(items);
          return ListView(
            padding: const EdgeInsets.only(bottom: AppSpacing.s8),
            children: [
              AdminPageHeader(
                title: 'Content Report Moderation',
                urduTitle: 'مواد رپورٹ جائزہ',
                breadcrumb: 'Dashboard > Moderation > Content Reports',
                trailing: AppOutlineButton(
                  label: 'Refresh',
                  isSmall: true,
                  icon: const Icon(Icons.refresh_rounded, size: 18),
                  onPressed: () =>
                      ref.invalidate(adminContentReportListProvider),
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.s6,
                  0,
                  AppSpacing.s6,
                  0,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    AdminCollapsibleFilterPanel(
                      title: 'Content Report Filters & Search',
                      urduTitle: 'رپورٹ فلٹرز اور تلاش',
                      summary:
                          'Filtered by: $_status · ${_contentType != 'all' ? _contentType : 'All content types'}',
                      activeCount:
                          (_contentType != 'all' ? 1 : 0) +
                          (_status != 'new_report' ? 1 : 0) +
                          (_searchController.text.trim().isNotEmpty ? 1 : 0),
                      onReset: () => setState(() {
                        _searchController.clear();
                        _contentType = 'all';
                        _status = 'new_report';
                      }),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          TextField(
                            controller: _searchController,
                            decoration: const InputDecoration(
                              hintText:
                                  'Search by content title or report reason',
                              prefixIcon: Icon(Icons.search_rounded),
                            ),
                            onChanged: (_) => setState(() {}),
                          ),
                          const SizedBox(height: AppSpacing.s4),
                          const AdminSectionLabel('Content type'),
                          const SizedBox(height: AppSpacing.s2),
                          Wrap(
                            spacing: AppSpacing.s2,
                            runSpacing: AppSpacing.s2,
                            children: [
                              _chip(
                                'all',
                                'All',
                                _contentType,
                                (value) => setState(() => _contentType = value),
                              ),
                              _chip(
                                'library_document',
                                'Library Document',
                                _contentType,
                                (value) => setState(() => _contentType = value),
                              ),
                              _chip(
                                'tenant_event',
                                'Event / Announcement',
                                _contentType,
                                (value) => setState(() => _contentType = value),
                              ),
                            ],
                          ),
                          const SizedBox(height: AppSpacing.s4),
                          const AdminSectionLabel('Status'),
                          const SizedBox(height: AppSpacing.s2),
                          Wrap(
                            spacing: AppSpacing.s2,
                            runSpacing: AppSpacing.s2,
                            children: [
                              _chip(
                                'all',
                                'All',
                                _status,
                                (value) => setState(() => _status = value),
                              ),
                              _chip(
                                'new_report',
                                'New Report',
                                _status,
                                (value) => setState(() => _status = value),
                              ),
                              _chip(
                                'under_review',
                                'Under Review',
                                _status,
                                (value) => setState(() => _status = value),
                              ),
                              _chip(
                                'actioned',
                                'Actioned',
                                _status,
                                (value) => setState(() => _status = value),
                              ),
                              _chip(
                                'escalated',
                                'Escalated',
                                _status,
                                (value) => setState(() => _status = value),
                              ),
                            ],
                          ),
                          Align(
                            alignment: Alignment.centerRight,
                            child: AppTextButton(
                              label: 'Clear All',
                              onPressed: () => setState(() {
                                _searchController.clear();
                                _contentType = 'all';
                                _status = 'new_report';
                              }),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: AppSpacing.s4),
                    Text(
                      '${visible.length} reported items · '
                      '${visible.where((item) => item.contentType == 'library_document').length} library docs · '
                      '${visible.where((item) => item.contentType == 'tenant_event').length} events/announcements · '
                      '${visible.where((item) => item.priority == 'high').length} escalated cases',
                      style: AppTypography.bodySmall.copyWith(
                        color: AppColors.textSecondary,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.s3),
                    LayoutBuilder(
                      builder: (context, constraints) {
                        if (constraints.maxWidth < 820) {
                          if (visible.isEmpty) return const _NoReports();
                          return Column(
                            children: visible
                                .map(
                                  (item) => Padding(
                                    padding: const EdgeInsets.only(
                                      bottom: AppSpacing.s3,
                                    ),
                                    child: _ReportCard(
                                      item: item,
                                      onOpen: () => _openReport(item, access),
                                    ),
                                  ),
                                )
                                .toList(),
                          );
                        }
                        return AppDesktopTable<ContentReportDto>(
                          rows: visible,
                          emptyMessage:
                              'No Reported Content / کوئی اطلاع شدہ مواد نہیں',
                          onRowTap: (item) => _openReport(item, access),
                          columns: [
                            AppTableColumn(
                              header: 'CONTENT TYPE',
                              flex: 2,
                              builder: (item) => _text(item.contentTypeLabel),
                            ),
                            AppTableColumn(
                              header: 'CONTENT TITLE',
                              flex: 3,
                              builder: (item) => _text(item.title, bold: true),
                            ),
                            AppTableColumn(
                              header: 'REPORTER',
                              flex: 2,
                              builder: (item) => _text(item.reporterLabel),
                            ),
                            AppTableColumn(
                              header: 'REPORT REASON',
                              flex: 3,
                              builder: (item) => _text(item.reason),
                            ),
                            AppTableColumn(
                              header: 'REPORTED DATE',
                              flex: 2,
                              builder: (item) => _text(item.reportedDateLabel),
                            ),
                            AppTableColumn(
                              header: 'STATUS',
                              flex: 2,
                              builder: (item) =>
                                  ContentReportStatusBadge(item: item),
                            ),
                            AppTableColumn(
                              header: 'ACTIONS',
                              flex: 2,
                              builder: (item) => AppTextButton(
                                label: 'Open Detail',
                                onPressed: () => _openReport(item, access),
                              ),
                            ),
                          ],
                        );
                      },
                    ),
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  List<ContentReportDto> _filter(List<ContentReportDto> reports) {
    return [];
  }

  Widget _chip(
    String value,
    String label,
    String selected,
    ValueChanged<String> onSelected,
  ) {
    return ChoiceChip(
      label: Text(label),
      selected: value == selected,
      onSelected: (_) => onSelected(value),
    );
  }

  Widget _text(String value, {bool bold = false}) => Text(
    value.isEmpty ? '—' : value,
    maxLines: 1,
    overflow: TextOverflow.ellipsis,
    style: AppTypography.bodySmall.copyWith(
      fontWeight: bold ? FontWeight.w600 : FontWeight.w400,
    ),
  );

  Future<void> _openReport(ContentReportDto item, AdminAccess access) async {}
}

class _ModerationSubmission {
  const _ModerationSubmission({required this.action, required this.reason});

  final String action;
  final String reason;
}

class ContentReportStatusBadge extends StatelessWidget {
  const ContentReportStatusBadge({super.key, required this.item});

  final ContentReportDto item;

  @override
  Widget build(BuildContext context) {
    if (item.status.value == 'under_review' && item.priority == 'high') {
      return const AppStatusBadge(label: 'Escalated', type: BadgeType.error);
    }
    if (item.status.value == 'under_review') {
      return const AppStatusBadge(
        label: 'Under Review',
        type: BadgeType.warning,
      );
    }
    if (item.status.isTerminal) {
      return const AppStatusBadge(label: 'Actioned', type: BadgeType.success);
    }
    return const AppStatusBadge(label: 'New Report', type: BadgeType.info);
  }
}

class _ContentReportDialog extends StatefulWidget {
  const _ContentReportDialog({required this.item, required this.access});

  final ContentReportDto item;
  final AdminAccess access;

  @override
  State<_ContentReportDialog> createState() => _ContentReportDialogState();
}

class _ContentReportDialogState extends State<_ContentReportDialog> {
  final _reasonController = TextEditingController();
  String? _action;

  @override
  void dispose() {
    _reasonController.dispose();
    super.dispose();
  }

  Widget _actionButton({
    required String action,
    required String label,
    required bool isDanger,
    required VoidCallback onTap,
  }) {
    final isSelected = _action == action;
    if (isDanger) {
      if (isSelected) {
        return AppDangerButton(
          label: '✓ $label',
          isSmall: true,
          onPressed: onTap,
        );
      }
      return OutlinedButton(
        style: OutlinedButton.styleFrom(
          foregroundColor: AppColors.error,
          side: const BorderSide(color: AppColors.error),
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          visualDensity: VisualDensity.compact,
        ),
        onPressed: onTap,
        child: Text(label),
      );
    }
    if (isSelected) {
      return AppPrimaryButton(
        label: '✓ $label',
        isSmall: true,
        onPressed: onTap,
      );
    }
    return AppOutlineButton(label: label, isSmall: true, onPressed: onTap);
  }

  @override
  Widget build(BuildContext context) {
    final item = widget.item;
    return Dialog(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 640, maxHeight: 760),
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(AppSpacing.s6),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '${item.contentTypeLabel} — ${item.title}',
                          style: AppTypography.h4,
                        ),
                        const SizedBox(height: AppSpacing.s2),
                        ContentReportStatusBadge(item: item),
                      ],
                    ),
                  ),
                  IconButton(
                    onPressed: () => Navigator.of(context).pop(),
                    icon: const Icon(Icons.close_rounded),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.s4),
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
                    const AdminSectionLabel('Content preview'),
                    const SizedBox(height: AppSpacing.s3),
                    Text(item.title, style: AppTypography.h5),
                    const SizedBox(height: AppSpacing.s2),
                    Row(
                      children: [
                        Flexible(
                          child: Text(
                            'Content ID: ${item.contentId}',
                            style: AppTypography.caption,
                          ),
                        ),
                        _CopyIdButton(value: item.contentId),
                      ],
                    ),
                    Text(
                      'Current content status: ${item.contentStatus ?? 'Unknown'}',
                      style: AppTypography.caption,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.s4),
              const AdminSectionLabel('Report details'),
              const SizedBox(height: AppSpacing.s3),
              _DetailLine(
                label: 'Reporter',
                value: item.reporterLabel,
                copyValue: item.reporterUserId,
              ),
              _DetailLine(label: 'Reported', value: item.reportedDateLabel),
              _DetailLine(
                label: 'Assigned moderator',
                value: item.assignedTo ?? 'Unassigned',
              ),
              _DetailLine(label: 'Report count', value: '${item.reportCount}'),
              const SizedBox(height: AppSpacing.s3),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(AppSpacing.s4),
                decoration: BoxDecoration(
                  color: AppColors.warningSubtle,
                  borderRadius: BorderRadius.circular(AppRadius.lg),
                ),
                child: Text(
                  'Reporter reason: ${item.reason}',
                  style: AppTypography.bodySmall,
                ),
              ),
              if (widget.access.canDecideContentReports) ...[
                const SizedBox(height: AppSpacing.s5),
                const AdminSectionLabel('Moderation decision'),
                const SizedBox(height: AppSpacing.s3),
                Wrap(
                  spacing: AppSpacing.s2,
                  runSpacing: AppSpacing.s2,
                  children: [
                    _actionButton(
                      action: 'ignore',
                      label: 'Ignore Report',
                      isDanger: false,
                      onTap: () => setState(() => _action = 'ignore'),
                    ),
                    _actionButton(
                      action: 'remove',
                      label: 'Remove Content',
                      isDanger: true,
                      onTap: () => setState(() => _action = 'remove'),
                    ),
                    if (widget.access.canSuspendReportedContentOwner)
                      _actionButton(
                        action: 'suspend_user',
                        label: 'Suspend User',
                        isDanger: true,
                        onTap: () => setState(() => _action = 'suspend_user'),
                      ),
                    if (widget.access.canDeleteReportedContentOwner)
                      _actionButton(
                        action: 'delete_account',
                        label: 'Delete Account',
                        isDanger: true,
                        onTap: () => setState(() => _action = 'delete_account'),
                      ),
                    _actionButton(
                      action: 'escalate',
                      label: 'Escalate Case',
                      isDanger: false,
                      onTap: () => setState(() => _action = 'escalate'),
                    ),
                  ],
                ),
                if (_action != null) ...[
                  const SizedBox(height: AppSpacing.s4),
                  AppTextField(
                    label: 'Decision Reason',
                    helperText:
                        'ضروری ہے · کم از کم 3 حروف (${_reasonController.text.trim().length} درج کیے گئے) · آڈٹ لاگ میں ریکارڈ کیا گیا',
                    controller: _reasonController,
                    maxLines: 4,
                    onChanged: (_) => setState(() {}),
                  ),
                  const SizedBox(height: AppSpacing.s4),
                  Align(
                    alignment: Alignment.centerRight,
                    child: _isDanger(_action!)
                        ? AppDangerButton(
                            label: _actionLabel(_action!),
                            onPressed: _reasonController.text.trim().length >= 3
                                ? _submit
                                : null,
                          )
                        : AppPrimaryButton(
                            label: _actionLabel(_action!),
                            onPressed: _reasonController.text.trim().length >= 3
                                ? _submit
                                : null,
                          ),
                  ),
                ],
              ],
            ],
          ),
        ),
      ),
    );
  }

  bool _isDanger(String action) =>
      action == 'remove' ||
      action == 'suspend_user' ||
      action == 'delete_account';

  String _actionLabel(String action) => switch (action) {
    'ignore' => 'Confirm Ignore',
    'remove' => 'Confirm Removal',
    'suspend_user' => 'Confirm Suspension',
    'delete_account' => 'Confirm Account Deletion',
    _ => 'Confirm Escalation',
  };

  void _submit() {}
}

class _DetailLine extends StatelessWidget {
  const _DetailLine({required this.label, required this.value, this.copyValue});

  final String label;
  final String value;

  final String? copyValue;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.s2),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 150,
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
              ),
            ),
          ),
          if (copyValue != null && copyValue!.isNotEmpty)
            _CopyIdButton(value: copyValue!),
        ],
      ),
    );
  }
}

class _ReportCard extends StatelessWidget {
  const _ReportCard({required this.item, required this.onOpen});

  final ContentReportDto item;
  final VoidCallback onOpen;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      onTap: onOpen,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(child: Text(item.title, style: AppTypography.h5)),
              ContentReportStatusBadge(item: item),
            ],
          ),
          const SizedBox(height: AppSpacing.s2),
          Text(item.contentTypeLabel, style: AppTypography.bodySmall),
          const SizedBox(height: AppSpacing.s2),
          Text(
            item.reason,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: AppTypography.caption.copyWith(
              color: AppColors.textSecondary,
            ),
          ),
        ],
      ),
    );
  }
}

class _NoReports extends StatelessWidget {
  const _NoReports();

  @override
  Widget build(BuildContext context) {
    return const AppEmptyState(
      title: 'No Reported Content',
      subtitle:
          'Only reported content enters this queue; routine uploads are published without platform pre-approval.',
      icon: Icons.flag_outlined,
    );
  }
}

class _ModerationSkeleton extends StatelessWidget {
  const _ModerationSkeleton();

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(AppSpacing.s6),
      children: const [
        AppSkeleton(width: double.infinity, height: 72),
        SizedBox(height: AppSpacing.s4),
        AppSkeleton(width: double.infinity, height: 190),
        SizedBox(height: AppSpacing.s4),
        AppSkeleton(width: double.infinity, height: 320),
      ],
    );
  }
}

class _CopyIdButton extends StatelessWidget {
  const _CopyIdButton({required this.value});

  final String value;

  @override
  Widget build(BuildContext context) {
    return IconButton(
      tooltip: 'Copy',
      visualDensity: VisualDensity.compact,
      iconSize: 16,
      icon: const Icon(Icons.copy_rounded),
      onPressed: () async {
        await Clipboard.setData(ClipboardData(text: value));
        if (context.mounted) {
          AppToast.show(context, 'Copied.', type: ToastType.success);
        }
      },
    );
  }
}
