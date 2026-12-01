import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/utils/date_formatter.dart';
import '../../../../shared/widgets/ui/ui.dart';
import '../../../../theme/app_theme_tokens.dart';
import '../../../../providers/platform_providers.dart';
import '../../data/models/admin_subscription_dto.dart';
import '../admin_feedback.dart';
import '../providers/admin_subscription_providers.dart';
import '../widgets/admin_access.dart';
import '../widgets/admin_registration_widgets.dart';

class AdminAuditLogScreen extends ConsumerStatefulWidget {
  const AdminAuditLogScreen({super.key});

  @override
  ConsumerState<AdminAuditLogScreen> createState() =>
      _AdminAuditLogScreenState();
}

class _AdminAuditLogScreenState extends ConsumerState<AdminAuditLogScreen> {
  final _searchCtrl = TextEditingController();

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final access = AdminAccess(ref.watch(rbacProvider));
    final filter = ref.watch(adminAuditLogFilterProvider);
    final logsAsync = ref.watch(adminAuditLogListProvider);

    if (!access.canViewAuditLog) {
      return const Scaffold(
        body: AppEmptyState(
          title: 'Audit Logs Unavailable',
          subtitle:
              'Your platform role does not have access to view platform audit logs.',
          icon: Icons.lock_outline,
        ),
      );
    }

    return Scaffold(
      backgroundColor: AppColors.surfaceCanvas,
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 24),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 1280),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                AdminPageHeader(
                  title: 'Audit Log Viewer',
                  urduTitle: 'آڈٹ لاگز',
                  breadcrumb: 'Dashboard > Platform > Audit Logs',
                  trailing: AppOutlineButton(
                    label: 'Refresh',
                    icon: const Icon(Icons.refresh_rounded, size: 18),
                    onPressed: () => ref
                        .read(adminAuditLogListProvider.notifier)
                        .loadAuditLogs(),
                  ),
                ),
                const SizedBox(height: AppSpacing.s3),
                const SizedBox(height: AppSpacing.s5),

                AdminCollapsibleFilterPanel(
                  title: 'Audit Log Filters & Search',
                  urduTitle: 'آڈٹ لاگ کے فلٹرز اور تلاش',
                  summary:
                      'Filtered by: ${filter.category ?? 'All events'}${filter.searchQuery.isNotEmpty ? ' · "${filter.searchQuery}"' : ''}',
                  activeCount:
                      (filter.category != null ? 1 : 0) +
                      (filter.searchQuery.isNotEmpty ? 1 : 0),
                  onReset: () {
                    _searchCtrl.clear();
                    ref
                        .read(adminAuditLogFilterProvider.notifier)
                        .update(
                          (s) =>
                              s.copyWith(clearCategory: true, searchQuery: ''),
                        );
                  },
                  child: Wrap(
                    spacing: AppSpacing.s3,
                    runSpacing: AppSpacing.s3,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    alignment: WrapAlignment.spaceBetween,
                    children: [
                      SizedBox(
                        width: 300,
                        child: AppTextField(
                          label: 'Search',
                          urduLabel: 'تلاش کریں',
                          hint: 'Search event details…',
                          controller: _searchCtrl,
                          leadingIcon: const Icon(Icons.search, size: 20),
                          onChanged: (val) {
                            ref
                                .read(adminAuditLogFilterProvider.notifier)
                                .update(
                                  (s) => s.copyWith(searchQuery: val.trim()),
                                );
                          },
                        ),
                      ),
                      Wrap(
                        spacing: AppSpacing.s2,
                        children: [
                          _AuditFilterChip(
                            label: 'All events',
                            isSelected: filter.category == null,
                            onSelected: () => ref
                                .read(adminAuditLogFilterProvider.notifier)
                                .update((s) => s.copyWith(clearCategory: true)),
                          ),
                          _AuditFilterChip(
                            label: 'Account actions',
                            isSelected: filter.category == 'account_actions',
                            onSelected: () => ref
                                .read(adminAuditLogFilterProvider.notifier)
                                .update(
                                  (s) =>
                                      s.copyWith(category: 'account_actions'),
                                ),
                          ),
                          _AuditFilterChip(
                            label: 'Review decisions',
                            isSelected: filter.category == 'review_decisions',
                            onSelected: () => ref
                                .read(adminAuditLogFilterProvider.notifier)
                                .update(
                                  (s) =>
                                      s.copyWith(category: 'review_decisions'),
                                ),
                          ),
                          _AuditFilterChip(
                            label: 'Billing',
                            isSelected: filter.category == 'billing',
                            onSelected: () => ref
                                .read(adminAuditLogFilterProvider.notifier)
                                .update((s) => s.copyWith(category: 'billing')),
                          ),
                          _AuditFilterChip(
                            label: 'Last 24 hours',
                            isSelected: filter.category == 'last_24h',
                            onSelected: () => ref
                                .read(adminAuditLogFilterProvider.notifier)
                                .update(
                                  (s) => s.copyWith(category: 'last_24h'),
                                ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: AppSpacing.s4),

                Container(
                  decoration: BoxDecoration(
                    color: AppColors.surfaceDefault,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: AppColors.borderDefault),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      const Divider(height: 1, color: AppColors.borderDefault),

                      logsAsync.when(
                        loading: () => const Padding(
                          padding: EdgeInsets.all(48),
                          child: Center(child: CircularProgressIndicator()),
                        ),
                        error: (err, _) => Padding(
                          padding: const EdgeInsets.all(32),
                          child: AppErrorState(
                            title: AdminFeedback.load(
                              err,
                              resourceEn: 'audit logs',
                              resourceUr: 'آڈٹ لاگز',
                            ).title,
                            subtitle: AdminFeedback.load(
                              err,
                              resourceEn: 'audit logs',
                              resourceUr: 'آڈٹ لاگز',
                            ).subtitle,
                            onRetry: () => ref
                                .read(adminAuditLogListProvider.notifier)
                                .loadAuditLogs(),
                          ),
                        ),
                        data: (logs) {
                          if (logs.isEmpty) {
                            return const Padding(
                              padding: EdgeInsets.all(48),
                              child: AppEmptyState(
                                icon: Icons.history_toggle_off_outlined,
                                title: 'No audit events found',
                                subtitle:
                                    'No events matched your search or category filter.',
                              ),
                            );
                          }

                          return LayoutBuilder(
                            builder: (context, constraints) {
                              final tableWidth = constraints.maxWidth > 900
                                  ? constraints.maxWidth
                                  : 900.0;
                              return SingleChildScrollView(
                                scrollDirection: Axis.horizontal,
                                child: SizedBox(
                                  width: tableWidth,
                                  child: Column(
                                    children: [
                                      Container(
                                        color: AppColors.surfaceSunken,
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: AppSpacing.s4,
                                          vertical: AppSpacing.s3,
                                        ),
                                        child: Row(
                                          children: const [
                                            Expanded(
                                              flex: 2,
                                              child: _AuditTableHeader(
                                                'Timestamp',
                                              ),
                                            ),
                                            Expanded(
                                              flex: 3,
                                              child: _AuditTableHeader(
                                                'Event Type',
                                              ),
                                            ),
                                            Expanded(
                                              flex: 3,
                                              child: _AuditTableHeader('Actor'),
                                            ),
                                            Expanded(
                                              flex: 2,
                                              child: _AuditTableHeader(
                                                'Record',
                                              ),
                                            ),
                                            Expanded(
                                              flex: 4,
                                              child: _AuditTableHeader(
                                                'Change Summary',
                                              ),
                                            ),
                                            SizedBox(
                                              width: 80,
                                              child: _AuditTableHeader(
                                                'Details',
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                      const Divider(
                                        height: 1,
                                        color: AppColors.borderDefault,
                                      ),

                                      ListView.separated(
                                        shrinkWrap: true,
                                        physics:
                                            const NeverScrollableScrollPhysics(),
                                        itemCount: logs.length,
                                        separatorBuilder: (_, _) =>
                                            const Divider(
                                              height: 1,
                                              color: AppColors.borderDefault,
                                            ),
                                        itemBuilder: (context, index) {
                                          final log = logs[index];
                                          return _AuditLogRow(
                                            log: log,
                                            onViewDetail: () =>
                                                _openLogPayloadModal(
                                                  context,
                                                  log,
                                                ),
                                          );
                                        },
                                      ),

                                      const Divider(
                                        height: 1,
                                        color: AppColors.borderDefault,
                                      ),

                                      Padding(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: AppSpacing.s4,
                                          vertical: AppSpacing.s3,
                                        ),
                                        child: Row(
                                          mainAxisAlignment:
                                              MainAxisAlignment.spaceBetween,
                                          children: [
                                            Text(
                                              'Showing 1–${logs.length} of ${logs.length} events · newest first',
                                              style: AppTypography.caption
                                                  .copyWith(
                                                    color:
                                                        AppColors.textSecondary,
                                                  ),
                                            ),
                                            Row(
                                              children: [
                                                IconButton(
                                                  icon: const Icon(
                                                    Icons.chevron_left,
                                                    size: 20,
                                                  ),
                                                  onPressed: null,
                                                ),
                                                Container(
                                                  padding:
                                                      const EdgeInsets.symmetric(
                                                        horizontal: 10,
                                                        vertical: 4,
                                                      ),
                                                  decoration: BoxDecoration(
                                                    color: AppColors.primary,
                                                    borderRadius:
                                                        BorderRadius.circular(
                                                          4,
                                                        ),
                                                  ),
                                                  child: Text(
                                                    '1',
                                                    style: AppTypography.caption
                                                        .copyWith(
                                                          color: Colors.white,
                                                          fontWeight:
                                                              FontWeight.bold,
                                                        ),
                                                  ),
                                                ),
                                                IconButton(
                                                  icon: const Icon(
                                                    Icons.chevron_right,
                                                    size: 20,
                                                  ),
                                                  onPressed: null,
                                                ),
                                              ],
                                            ),
                                          ],
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              );
                            },
                          );
                        },
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _openLogPayloadModal(
    BuildContext context,
    AdminAuditLogDto log,
  ) async {
    final prettyJson = log.payloadJson != null
        ? const JsonEncoder.withIndent('  ').convert(log.payloadJson)
        : 'No extra payload captured.';

    await Future<dynamic>.value();
  }
}

class _LogMetaRow extends StatelessWidget {
  const _LogMetaRow({required this.label, required this.value});
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.s2),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 130,
            child: Text(
              label,
              style: AppTypography.caption.copyWith(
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
        ],
      ),
    );
  }
}

class _AuditFilterChip extends StatelessWidget {
  const _AuditFilterChip({
    required this.label,
    required this.isSelected,
    required this.onSelected,
  });

  final String label;
  final bool isSelected;
  final VoidCallback onSelected;

  @override
  Widget build(BuildContext context) {
    return AppSelectionChip(
      label: label,
      selected: isSelected,
      onSelected: onSelected,
    );
  }
}

class _AuditTableHeader extends StatelessWidget {
  const _AuditTableHeader(this.text);
  final String text;

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: AppTypography.caption.copyWith(
        fontWeight: FontWeight.bold,
        color: AppColors.textSecondary,
      ),
    );
  }
}

class _AuditLogRow extends StatelessWidget {
  const _AuditLogRow({required this.log, required this.onViewDetail});

  final AdminAuditLogDto log;
  final VoidCallback onViewDetail;

  @override
  Widget build(BuildContext context) {
    Color badgeColor;
    if (log.eventType.contains('approved') ||
        log.eventType.contains('activated')) {
      badgeColor = AppColors.success;
    } else if (log.eventType.contains('extended') ||
        log.eventType.contains('adjusted')) {
      badgeColor = AppColors.warning;
    } else if (log.eventType.contains('removed') ||
        log.eventType.contains('deleted') ||
        log.eventType.contains('suspended') ||
        log.eventType.contains('rejected')) {
      badgeColor = AppColors.error;
    } else {
      badgeColor = AppColors.info;
    }

    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.s4,
        vertical: AppSpacing.s3,
      ),
      child: Row(
        children: [
          Expanded(
            flex: 2,
            child: Text(
              AppDateFormatter.formatDateTime(log.timestamp),
              style: AppTypography.caption.copyWith(
                color: AppColors.textSecondary,
              ),
            ),
          ),

          Expanded(
            flex: 3,
            child: Align(
              alignment: Alignment.centerLeft,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                decoration: BoxDecoration(
                  color: badgeColor.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(4),
                ),
                child: Text(
                  log.eventType.replaceAll('.', ' ').replaceAll('_', ' '),
                  style: AppTypography.caption.copyWith(
                    color: badgeColor,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),
          ),

          Expanded(
            flex: 3,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  log.actorName,
                  style: AppTypography.bodySmall.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
                Text(
                  log.actorRole,
                  style: AppTypography.caption.copyWith(
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            ),
          ),

          Expanded(
            flex: 2,
            child: Text(
              log.recordId.isNotEmpty ? log.recordId : '—',
              style: AppTypography.bodySmall.copyWith(
                fontWeight: FontWeight.w500,
              ),
            ),
          ),

          Expanded(
            flex: 4,
            child: Text(
              log.changeSummary,
              style: AppTypography.bodySmall.copyWith(
                color: AppColors.textPrimary,
              ),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
          ),

          SizedBox(
            width: 80,
            child: AppTextButton(label: 'View', onPressed: onViewDetail),
          ),
        ],
      ),
    );
  }
}
