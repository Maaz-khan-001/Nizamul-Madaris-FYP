import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';

import '../../../../app/route_guards.dart';
import '../../../../core/utils/date_formatter.dart';
import '../../../../providers/platform_providers.dart';
import '../../../../shared/widgets/ui/ui.dart';
import '../../../../theme/app_theme_tokens.dart';
import '../../../tenant/presentation/widgets/tenant_layout.dart';
import '../../data/models/guardian_comm_dto.dart';
import '../../../../core/utils/student_name_label.dart';
import '../providers/guardian_comm_notifier.dart';
import '../widgets/guardian_student_filter_bar.dart';
import '../guardian_communication_feedback.dart';

class CommunicationLogScreen extends ConsumerStatefulWidget {
  const CommunicationLogScreen({super.key, this.initialStudentId});

  final String? initialStudentId;

  @override
  ConsumerState<CommunicationLogScreen> createState() =>
      _CommunicationLogScreenState();
}

class _CommunicationLogScreenState
    extends ConsumerState<CommunicationLogScreen> {
  final _searchController = TextEditingController();
  String _dateRange = 'last_7_days';
  String? _selectedType;
  String? _selectedChannel;
  String? _selectedStatus;
  String? _studentId;
  bool _filtersExpanded = true;
  Set<String> _repeatedNames = const {};

  @override
  void initState() {
    super.initState();
    _studentId = widget.initialStudentId;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_studentId != null && _studentId!.isNotEmpty) {
        ref.read(commLogProvider.notifier).setFilters(studentId: _studentId);
      }
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _applyFilter({
    String? dateRange,
    String? type,
    String? channel,
    String? status,
    String? search,
  }) {}

  String _studentLabel(CommLogEntryDto entry) => studentListName(
    name: entry.studentName,
    fatherName: entry.studentFatherName,
    repeated: _repeatedNames,
  );

  Future<void> _handleRetry(CommLogEntryDto entry) async {}

  void _showDetailModal(CommLogEntryDto entry) {
    Future<dynamic>.value();
  }

  @override
  Widget build(BuildContext context) {
    final logAsync = ref.watch(commLogProvider);
    final rbac = ref.watch(rbacProvider);
    final isOwnerAdmin = rbac.isOwnerAdmin;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const TenantSubpageHeader(
          fallbackRoute: Routes.tenantDashboard,
          titleEn: 'Communication Log',
          titleUr: 'سرپرست مواصلاتی تاریخچہ',
        ),
        Expanded(
          child: TenantScreenScope(
            child: RefreshIndicator(
              onRefresh: () => ref.read(commLogProvider.notifier).refresh(),
              child: SingleChildScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.s4,
                  AppSpacing.s4,
                  AppSpacing.s4,
                  AppSpacing.s8,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const GuardianStudentFilterBar(),
                    const SizedBox(height: AppSpacing.s3),

                    _buildFilterCard(),
                    const SizedBox(height: AppSpacing.s4),

                    logAsync.when(
                      loading: () => const Center(
                        child: Padding(
                          padding: EdgeInsets.all(AppSpacing.s8),
                          child: CircularProgressIndicator(),
                        ),
                      ),
                      error: (err, _) => Container(
                        padding: const EdgeInsets.all(AppSpacing.s5),
                        decoration: BoxDecoration(
                          color: AppColors.errorSubtle,
                          borderRadius: BorderRadius.circular(AppRadius.md),
                          border: Border.all(
                            color: AppColors.error.withValues(alpha: 0.3),
                          ),
                        ),
                        child: Row(
                          children: [
                            const Icon(
                              Icons.error_outline,
                              color: AppColors.error,
                            ),
                            const SizedBox(width: AppSpacing.s3),
                            Expanded(
                              child: Text(
                                GuardianCommunicationFeedback.load(err),
                                style: const TextStyle(color: AppColors.error),
                              ),
                            ),
                            TextButton(
                              onPressed: () =>
                                  ref.read(commLogProvider.notifier).refresh(),
                              child: const Text('Retry'),
                            ),
                          ],
                        ),
                      ),
                      data: (paged) {
                        final studentFilter = ref.watch(
                          guardianStudentFilterProvider,
                        );
                        final allowedIds = studentFilter.isActive
                            ? ref
                                  .watch(guardianStudentListProvider)
                                  .asData
                                  ?.value
                                  .items
                                  .map((s) => s.id)
                                  .toSet()
                            : null;
                        final items = allowedIds == null
                            ? paged.items
                            : paged.items
                                  .where(
                                    (e) => allowedIds.contains(e.studentId),
                                  )
                                  .toList();
                        _repeatedNames = repeatedStudentNames(
                          items.map((e) => e.studentName),
                        );

                        final total = paged.count > 0
                            ? paged.count
                            : items.length;
                        final sent = items
                            .where((i) => i.status == CommStatus.sent)
                            .length;
                        final failed = items
                            .where((i) => i.status == CommStatus.failed)
                            .length;
                        final pending = items
                            .where((i) => i.status == CommStatus.pending)
                            .length;
                        final deliveryRate = total > 0
                            ? ((sent / total) * 100).round()
                            : 100;

                        return Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            _buildKpiRow(
                              total: total,
                              sent: sent,
                              failed: failed,
                              pending: pending,
                              deliveryRate: deliveryRate,
                            ),
                            const SizedBox(height: AppSpacing.s4),

                            if (items.isEmpty)
                              _buildEmptyLogState()
                            else ...[
                              Text(
                                'Log History (${items.length} records shown)',
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 15,
                                  color: AppColors.textPrimary,
                                ),
                              ),
                              const SizedBox(height: AppSpacing.s3),
                              ...items.map(
                                (entry) => _buildLogCard(entry, isOwnerAdmin),
                              ),
                            ],
                          ],
                        );
                      },
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildFilterCard() {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.s4),
      decoration: BoxDecoration(
        color: AppColors.surfaceDefault,
        borderRadius: BorderRadius.circular(AppRadius.lg),
        border: Border.all(color: AppColors.borderDefault),
        boxShadow: AppElevation.restingCard,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          LayoutBuilder(
            builder: (context, constraints) {
              final searchField = TextField(
                controller: _searchController,
                decoration: InputDecoration(
                  hintText: 'Search by student, guardian, or phone/email...',
                  prefixIcon: const Icon(Icons.search, size: 18),
                  filled: true,
                  fillColor: AppColors.surfaceCanvas,
                  isDense: true,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(AppRadius.md),
                    borderSide: const BorderSide(
                      color: AppColors.borderDefault,
                    ),
                  ),
                ),
                onSubmitted: (val) => _applyFilter(search: val),
              );
              final searchAndToggle = Row(
                children: [
                  Expanded(child: searchField),
                  const SizedBox(width: AppSpacing.s2),
                  IconButton(
                    tooltip: _filtersExpanded
                        ? 'Collapse filters'
                        : 'Expand filters',
                    onPressed: () {
                      setState(() => _filtersExpanded = !_filtersExpanded);
                    },
                    icon: Icon(
                      _filtersExpanded
                          ? Icons.keyboard_arrow_up_rounded
                          : Icons.keyboard_arrow_down_rounded,
                    ),
                  ),
                ],
              );
              final dateSelector = DropdownButtonFormField<String>(
                initialValue: _dateRange,
                isExpanded: true,
                style: AppTypography.bodySmall.copyWith(
                  fontWeight: FontWeight.w400,
                  color: AppColors.textPrimary,
                ),
                decoration: InputDecoration(
                  labelText: 'Date Range / مدت',
                  labelStyle: AppTypography.bodySmall.copyWith(
                    fontWeight: FontWeight.w400,
                  ),
                  prefixIcon: const Icon(Icons.date_range_outlined, size: 18),
                  isDense: true,
                ),
                items: [
                  DropdownMenuItem(
                    value: 'today',
                    child: Text('Today / آج', style: AppTypography.bodySmall),
                  ),
                  DropdownMenuItem(
                    value: 'last_7_days',
                    child: Text(
                      'Last 7 Days / آخری ۷ دن',
                      overflow: TextOverflow.ellipsis,
                      style: AppTypography.bodySmall,
                    ),
                  ),
                  DropdownMenuItem(
                    value: 'this_month',
                    child: Text(
                      'This Month / رواں ماہ',
                      style: AppTypography.bodySmall,
                    ),
                  ),
                  DropdownMenuItem(
                    value: 'all',
                    child: Text(
                      'All Time / تمام تاریخ',
                      style: AppTypography.bodySmall,
                    ),
                  ),
                ],
                onChanged: (val) {
                  if (val != null) _applyFilter(dateRange: val);
                },
              );
              final studentFilter = _studentId == null
                  ? null
                  : Align(
                      alignment: Alignment.centerLeft,
                      child: Chip(
                        label: const Text(
                          'Filtered by Student',
                          style: TextStyle(fontSize: 11),
                        ),
                        onDeleted: () {
                          setState(() => _studentId = null);
                          ref
                              .read(commLogProvider.notifier)
                              .setFilters(studentId: '');
                        },
                      ),
                    );

              if (constraints.maxWidth < 680) {
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    searchAndToggle,
                    if (_filtersExpanded) ...[
                      const SizedBox(height: AppSpacing.s3),
                      dateSelector,
                    ],
                    if (studentFilter != null) ...[
                      const SizedBox(height: AppSpacing.s2),
                      studentFilter,
                    ],
                  ],
                );
              }

              return Row(
                children: [
                  Expanded(flex: 2, child: searchAndToggle),
                  if (_filtersExpanded) ...[
                    const SizedBox(width: AppSpacing.s3),
                    SizedBox(width: 230, child: dateSelector),
                  ],
                  if (studentFilter != null) ...[
                    const SizedBox(width: AppSpacing.s2),
                    Flexible(child: studentFilter),
                  ],
                ],
              );
            },
          ),
          if (_filtersExpanded) ...[
            const SizedBox(height: AppSpacing.s3),
            _buildFilterLine(
              label: 'Type:',
              chips: [
                _buildFilterChip(
                  'All',
                  _selectedType == null,
                  () => _applyFilter(type: 'all'),
                ),
                _buildFilterChip(
                  'Summary',
                  _selectedType == 'monthly_summary',
                  () => _applyFilter(type: 'monthly_summary'),
                ),
                _buildFilterChip(
                  'Absence',
                  _selectedType == 'absence_alert',
                  () => _applyFilter(type: 'absence_alert'),
                ),
                _buildFilterChip(
                  'Fee Reminder',
                  _selectedType == 'fee_reminder',
                  () => _applyFilter(type: 'fee_reminder'),
                ),
                _buildFilterChip(
                  'Fee Overdue',
                  _selectedType == 'fee_overdue',
                  () => _applyFilter(type: 'fee_overdue'),
                ),
                _buildFilterChip(
                  'Results',
                  _selectedType == 'result_notification',
                  () => _applyFilter(type: 'result_notification'),
                ),
                _buildFilterChip(
                  'Discipline',
                  _selectedType == 'discipline_alert',
                  () => _applyFilter(type: 'discipline_alert'),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.s2),
            _buildFilterLine(
              label: 'Channel:',
              chips: [
                _buildFilterChip(
                  'All',
                  _selectedChannel == null,
                  () => _applyFilter(channel: 'all'),
                ),
                _buildFilterChip(
                  'SMS',
                  _selectedChannel == 'sms',
                  () => _applyFilter(channel: 'sms'),
                ),
                _buildFilterChip(
                  'Email',
                  _selectedChannel == 'email',
                  () => _applyFilter(channel: 'email'),
                ),
                _buildFilterChip(
                  'WhatsApp',
                  _selectedChannel == 'whatsapp_manual',
                  () => _applyFilter(channel: 'whatsapp_manual'),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.s2),
            _buildFilterLine(
              label: 'Status:',
              chips: [
                _buildFilterChip(
                  'All',
                  _selectedStatus == null,
                  () => _applyFilter(status: 'all'),
                ),
                _buildFilterChip(
                  'Sent',
                  _selectedStatus == 'sent',
                  () => _applyFilter(status: 'sent'),
                ),
                _buildFilterChip(
                  'Failed',
                  _selectedStatus == 'failed',
                  () => _applyFilter(status: 'failed'),
                ),
                _buildFilterChip(
                  'Pending',
                  _selectedStatus == 'queued',
                  () => _applyFilter(status: 'queued'),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildFilterLine({
    required String label,
    required List<Widget> chips,
  }) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: [
          SizedBox(
            width: 62,
            child: Text(
              label,
              style: const TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.bold,
                color: AppColors.textSecondary,
              ),
            ),
          ),
          ...chips,
        ],
      ),
    );
  }

  Widget _buildFilterChip(String label, bool isSelected, VoidCallback onTap) {
    return Padding(
      padding: const EdgeInsets.only(right: 6),
      child: ChoiceChip(
        label: Text(
          label,
          style: TextStyle(
            fontSize: 11,
            fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
            color: isSelected ? Colors.white : AppColors.textPrimary,
          ),
        ),
        selected: isSelected,
        backgroundColor: AppColors.surfaceSunken,
        visualDensity: VisualDensity.compact,
        onSelected: (_) => onTap(),
      ),
    );
  }

  Widget _buildKpiRow({
    required int total,
    required int sent,
    required int failed,
    required int pending,
    required int deliveryRate,
  }) {
    final hasLowDelivery = deliveryRate < 90 && total > 0;

    final card1 = _buildKpiCard(
      'Total Logged',
      total.toString(),
      Icons.history,
      AppColors.info,
    );
    final card2 = _buildKpiCard(
      'Sent / Delivered',
      sent.toString(),
      Icons.check_circle_outline,
      AppColors.success,
    );
    final card3 = _buildKpiCard(
      'Failed',
      failed.toString(),
      Icons.error_outline,
      failed > 0 ? AppColors.error : AppColors.textTertiary,
    );
    final card4 = _buildKpiCard(
      'Delivery Rate',
      '$deliveryRate%',
      Icons.speed,
      hasLowDelivery ? AppColors.warning : AppColors.primary,
      badge: hasLowDelivery ? '<90%' : null,
    );

    return LayoutBuilder(
      builder: (context, constraints) {
        if (constraints.maxWidth < 360) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              card1,
              const SizedBox(height: AppSpacing.s3),
              card2,
              const SizedBox(height: AppSpacing.s3),
              card3,
              const SizedBox(height: AppSpacing.s3),
              card4,
            ],
          );
        } else if (constraints.maxWidth < 600) {
          return Column(
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(child: card1),
                  const SizedBox(width: AppSpacing.s3),
                  Expanded(child: card2),
                ],
              ),
              const SizedBox(height: AppSpacing.s3),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(child: card3),
                  const SizedBox(width: AppSpacing.s3),
                  Expanded(child: card4),
                ],
              ),
            ],
          );
        }

        return Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(child: card1),
            const SizedBox(width: AppSpacing.s3),
            Expanded(child: card2),
            const SizedBox(width: AppSpacing.s3),
            Expanded(child: card3),
            const SizedBox(width: AppSpacing.s3),
            Expanded(child: card4),
          ],
        );
      },
    );
  }

  Widget _buildKpiCard(
    String title,
    String value,
    IconData icon,
    Color color, {
    String? badge,
  }) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.s3),
      decoration: BoxDecoration(
        color: AppColors.surfaceDefault,
        borderRadius: BorderRadius.circular(AppRadius.md),
        border: Border.all(color: AppColors.borderDefault),
        boxShadow: AppElevation.restingCard,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Text(
                  title,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 11,
                    color: AppColors.textSecondary,
                  ),
                ),
              ),
              const SizedBox(width: 4),
              Icon(icon, size: 16, color: color),
            ],
          ),
          const SizedBox(height: 4),
          Wrap(
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: 4,
            runSpacing: 2,
            children: [
              Text(
                value,
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 17,
                  color: color,
                ),
              ),
              if (badge != null)
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 4,
                    vertical: 1,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.warningSubtle,
                    borderRadius: BorderRadius.circular(AppRadius.sm),
                    border: Border.all(color: AppColors.warning),
                  ),
                  child: Text(
                    badge,
                    style: const TextStyle(
                      fontSize: 9,
                      fontWeight: FontWeight.bold,
                      color: AppColors.warning,
                    ),
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildLogCard(CommLogEntryDto entry, bool isOwnerAdmin) {
    final isFailed = entry.status == CommStatus.failed;

    return Container(
      margin: const EdgeInsets.only(bottom: AppSpacing.s3),
      decoration: BoxDecoration(
        color: AppColors.surfaceDefault,
        borderRadius: BorderRadius.circular(AppRadius.lg),
        border: Border.all(
          color: isFailed
              ? AppColors.error.withValues(alpha: 0.4)
              : AppColors.borderDefault,
        ),
        boxShadow: AppElevation.restingCard,
      ),
      child: InkWell(
        onTap: () => _showDetailModal(entry),
        borderRadius: BorderRadius.circular(AppRadius.lg),
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.s4),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              LayoutBuilder(
                builder: (context, constraints) {
                  final title = Text(
                    entry.type.label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 14,
                      color: AppColors.textPrimary,
                    ),
                  );
                  final titleRow = Row(
                    children: [
                      Icon(
                        _getTypeIcon(entry.type),
                        size: 18,
                        color: AppColors.primary,
                      ),
                      const SizedBox(width: AppSpacing.s2),
                      Expanded(child: title),
                      const SizedBox(width: AppSpacing.s2),
                      _buildStatusBadge(entry.status),
                    ],
                  );
                  if (constraints.maxWidth < 480) {
                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        titleRow,
                        const SizedBox(height: AppSpacing.s1),
                        _buildChannelBadge(entry.channel),
                      ],
                    );
                  }
                  return Row(
                    children: [
                      Icon(
                        _getTypeIcon(entry.type),
                        size: 18,
                        color: AppColors.primary,
                      ),
                      const SizedBox(width: AppSpacing.s2),
                      Expanded(child: title),
                      _buildChannelBadge(entry.channel),
                      const SizedBox(width: AppSpacing.s2),
                      _buildStatusBadge(entry.status),
                    ],
                  );
                },
              ),
              const SizedBox(height: AppSpacing.s2),

              LayoutBuilder(
                builder: (context, constraints) {
                  final people = Text(
                    'Student: ${_studentLabel(entry)} • Guardian: ${entry.guardianName}',
                    style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: AppColors.textPrimary,
                    ),
                  );
                  final timestamp = Text(
                    AppDateFormatter.formatDateTime(entry.createdAt),
                    style: const TextStyle(
                      fontSize: 11,
                      color: AppColors.textSecondary,
                    ),
                  );
                  if (constraints.maxWidth < 480) {
                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [people, const SizedBox(height: 2), timestamp],
                    );
                  }
                  return Row(
                    children: [
                      Expanded(child: people),
                      const SizedBox(width: AppSpacing.s2),
                      timestamp,
                    ],
                  );
                },
              ),
              const SizedBox(height: 2),
              Text(
                'Destination: ${entry.recipientDisplay}',
                style: const TextStyle(
                  fontSize: 12,
                  color: AppColors.textSecondary,
                ),
              ),

              if (entry.contentSummary != null &&
                  entry.contentSummary!.isNotEmpty) ...[
                const SizedBox(height: AppSpacing.s2),
                Text(
                  entry.contentSummary!,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 12,
                    color: AppColors.textSecondary,
                  ),
                ),
              ],

              if (isFailed && entry.failureReason != null) ...[
                const SizedBox(height: AppSpacing.s2),
                Row(
                  children: [
                    const Icon(Icons.warning, size: 14, color: AppColors.error),
                    const SizedBox(width: 4),
                    Expanded(
                      child: Text(
                        entry.failureReason!,
                        style: const TextStyle(
                          color: AppColors.error,
                          fontSize: 11,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                  ],
                ),
              ],

              if (entry.canRetry && isOwnerAdmin) ...[
                const Divider(height: AppSpacing.s4),
                Wrap(
                  alignment: WrapAlignment.end,
                  children: [
                    TextButton.icon(
                      icon: const Icon(Icons.refresh, size: 14),
                      label: const Text('Retry Dispatch'),
                      style: TextButton.styleFrom(
                        foregroundColor: AppColors.primary,
                        visualDensity: VisualDensity.compact,
                      ),
                      onPressed: () => _handleRetry(entry),
                    ),
                  ],
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildEmptyLogState() {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.s8),
      decoration: BoxDecoration(
        color: AppColors.surfaceDefault,
        borderRadius: BorderRadius.circular(AppRadius.lg),
        border: Border.all(color: AppColors.borderDefault),
      ),
      child: const Column(
        children: [
          Icon(
            Icons.mark_email_read_outlined,
            size: 40,
            color: AppColors.textTertiary,
          ),
          SizedBox(height: AppSpacing.s3),
          Text(
            'No Communication Logs Match Filter',
            style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
          ),
          SizedBox(height: 4),
          Text(
            'کوئی مواصلاتی ریکارڈ نہیں ملا۔ برائے کرم فلٹر کی ترتیبات تبدیل کریں۔',
            style: TextStyle(fontSize: 12, color: AppColors.textSecondary),
          ),
        ],
      ),
    );
  }

  IconData _getTypeIcon(CommType type) {
    switch (type) {
      case CommType.monthlySummary:
        return Icons.calendar_month;
      case CommType.absenceAlert:
        return Icons.alarm;
      case CommType.feeDueReminder:
        return Icons.receipt_long;
      case CommType.resultNotification:
        return Icons.grade;
      case CommType.criticalAlert:
        return Icons.gavel;
      case CommType.other:
        return Icons.message;
    }
  }

  Widget _buildChannelBadge(CommChannel channel) {
    switch (channel) {
      case CommChannel.sms:
        return const AppStatusBadge(label: 'SMS', type: BadgeType.draft);
      case CommChannel.email:
        return const AppStatusBadge(label: 'EMAIL', type: BadgeType.info);
      case CommChannel.whatsappManual:
        return Container(
          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
          decoration: BoxDecoration(
            color: const Color(0xFF25D366).withValues(alpha: 0.15),
            borderRadius: BorderRadius.circular(AppRadius.pill),
          ),
          child: const Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              FaIcon(
                FontAwesomeIcons.whatsapp,
                size: 10,
                color: Color(0xFF25D366),
              ),
              SizedBox(width: 4),
              Text(
                'WhatsApp',
                style: TextStyle(
                  fontSize: 10,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF1E7E34),
                ),
              ),
            ],
          ),
        );
    }
  }

  Widget _buildStatusBadge(CommStatus status) {
    switch (status) {
      case CommStatus.sent:
        return const AppStatusBadge(label: 'SENT', type: BadgeType.success);
      case CommStatus.failed:
        return const AppStatusBadge(label: 'FAILED', type: BadgeType.error);
      case CommStatus.pending:
        return const AppStatusBadge(label: 'PENDING', type: BadgeType.warning);
    }
  }
}
