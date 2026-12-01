import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../../../app/route_guards.dart';
import '../../../../shared/widgets/ui/ui.dart';
import '../../../../theme/app_theme_tokens.dart';
import '../../../admin/presentation/admin_feedback.dart';
import '../../data/models/support_case_dto.dart';
import '../providers/support_case_providers.dart';
import '../widgets/support_case_widgets.dart';

class AdminSupportCaseQueueScreen extends ConsumerStatefulWidget {
  const AdminSupportCaseQueueScreen({super.key});

  @override
  ConsumerState<AdminSupportCaseQueueScreen> createState() =>
      _AdminSupportCaseQueueScreenState();
}

class _AdminSupportCaseQueueScreenState
    extends ConsumerState<AdminSupportCaseQueueScreen> {
  final _searchController = TextEditingController();
  String? _caseType;
  String? _status;
  String? _submitterType;
  String? _submittedAfter;
  int _page = 1;
  String? _assigningId;

  AdminSupportCaseFilter get _filter => AdminSupportCaseFilter(
    caseType: _caseType,
    status: _status,
    submitterType: _submitterType,
    submittedAfter: _submittedAfter,
    page: _page,
  );

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _setFilters({
    String? caseType,
    String? status,
    String? submitterType,
    String? submittedAfter,
  }) {}

  Future<void> _refresh() async {
    ref.invalidate(adminSupportCasesProvider(_filter));
    await ref.read(adminSupportCasesProvider(_filter).future);
  }

  Future<void> _assign(SupportCaseDto supportCase) async {}

  @override
  Widget build(BuildContext context) {
    final casesAsync = ref.watch(adminSupportCasesProvider(_filter));
    return SupportScrollBody(
      maxWidth: 1240,
      onRefresh: _refresh,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SupportPageHeader(
            title: 'Complaint & Feedback Queue',
            urduTitle: 'شکایات و آراء',
            subtitle: 'Cases shown here are restricted by your platform role.',
            trailing: AppOutlineButton(
              label: 'Refresh',
              isSmall: true,
              icon: const Icon(Icons.refresh_rounded, size: 18),
              onPressed: _refresh,
            ),
          ),
          const SizedBox(height: AppSpacing.s5),
          AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                TextField(
                  key: const Key('admin-support-search'),
                  controller: _searchController,
                  onChanged: (_) => setState(() {}),
                  decoration: const InputDecoration(
                    hintText: 'Search reference, subject, or submitter ID…',
                    prefixIcon: Icon(Icons.search_rounded),
                  ),
                ),
                const SizedBox(height: AppSpacing.s4),
                Wrap(
                  spacing: AppSpacing.s3,
                  runSpacing: AppSpacing.s3,
                  children: [
                    SizedBox(
                      width: 220,
                      child: AppDropdown<String>(
                        label: 'Type',
                        value: _caseType,
                        hint: 'All types',
                        items: const [
                          DropdownMenuItem(
                            value: 'complaint',
                            child: Text('Complaint'),
                          ),
                          DropdownMenuItem(
                            value: 'feature_request',
                            child: Text('Feature Request'),
                          ),
                          DropdownMenuItem(
                            value: 'general_feedback',
                            child: Text('General Feedback'),
                          ),
                        ],
                        onChanged: (value) => _setFilters(
                          caseType: value,
                          status: _status,
                          submitterType: _submitterType,
                          submittedAfter: _submittedAfter,
                        ),
                      ),
                    ),
                    SizedBox(
                      width: 230,
                      child: AppDropdown<String>(
                        label: 'Status',
                        value: _status,
                        hint: 'All statuses',
                        items: const [
                          DropdownMenuItem(value: 'open', child: Text('Open')),
                          DropdownMenuItem(
                            value: 'assigned',
                            child: Text('Assigned'),
                          ),
                          DropdownMenuItem(
                            value: 'waiting_on_user',
                            child: Text('Waiting on User'),
                          ),
                          DropdownMenuItem(
                            value: 'waiting_on_internal_review',
                            child: Text('Internal Review'),
                          ),
                          DropdownMenuItem(
                            value: 'resolved',
                            child: Text('Resolved'),
                          ),
                          DropdownMenuItem(
                            value: 'rejected',
                            child: Text('Rejected'),
                          ),
                          DropdownMenuItem(
                            value: 'reopened',
                            child: Text('Reopened'),
                          ),
                          DropdownMenuItem(
                            value: 'archived',
                            child: Text('Archived'),
                          ),
                        ],
                        onChanged: (value) => _setFilters(
                          caseType: _caseType,
                          status: value,
                          submitterType: _submitterType,
                          submittedAfter: _submittedAfter,
                        ),
                      ),
                    ),
                    SizedBox(
                      width: 220,
                      child: AppDropdown<String>(
                        label: 'Submitter',
                        value: _submitterType,
                        hint: 'All submitters',
                        items: const [
                          DropdownMenuItem(
                            value: 'madrasa',
                            child: Text('Madrasa / Hybrid'),
                          ),
                          DropdownMenuItem(
                            value: 'teacher',
                            child: Text('Teacher'),
                          ),
                          DropdownMenuItem(
                            value: 'student',
                            child: Text('Student'),
                          ),
                        ],
                        onChanged: (value) => _setFilters(
                          caseType: _caseType,
                          status: _status,
                          submitterType: value,
                          submittedAfter: _submittedAfter,
                        ),
                      ),
                    ),
                    SizedBox(
                      width: 220,
                      child: AppDropdown<String>(
                        label: 'Submitted',
                        value: _submittedAfter,
                        hint: 'Any date',
                        items: [
                          DropdownMenuItem(
                            value: _dateFromDays(0),
                            child: const Text('Today'),
                          ),
                          DropdownMenuItem(
                            value: _dateFromDays(7),
                            child: const Text('Last 7 Days'),
                          ),
                          DropdownMenuItem(
                            value: _dateFromDays(30),
                            child: const Text('Last 30 Days'),
                          ),
                        ],
                        onChanged: (value) => _setFilters(
                          caseType: _caseType,
                          status: _status,
                          submitterType: _submitterType,
                          submittedAfter: value,
                        ),
                      ),
                    ),
                    AppTextButton(
                      label: 'Clear All',
                      onPressed: () {
                        _searchController.clear();
                        _setFilters();
                      },
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.s5),
          casesAsync.when(
            loading: () =>
                const AppSkeleton(width: double.infinity, height: 420),
            error: (error, _) => AppErrorState(
              title: AdminFeedback.load(
                error,
                resourceEn: 'case queue',
                resourceUr: 'کیس کی قطار',
              ).title,
              subtitle: AdminFeedback.load(
                error,
                resourceEn: 'case queue',
                resourceUr: 'کیس کی قطار',
              ).subtitle,
              onRetry: _refresh,
            ),
            data: (page) {
              final query = _searchController.text.trim().toLowerCase();
              final cases = page.items.where((item) {
                return query.isEmpty ||
                    item.subject.toLowerCase().contains(query) ||
                    item.referenceNumber.toLowerCase().contains(query) ||
                    item.createdByUserId.toLowerCase().contains(query);
              }).toList();
              if (cases.isEmpty) {
                return const AppEmptyState(
                  title: 'No Cases',
                  subtitle: 'No role-scoped cases match the selected filters.',
                  icon: Icons.inbox_outlined,
                );
              }
              return LayoutBuilder(
                builder: (context, constraints) {
                  final list = constraints.maxWidth >= 900
                      ? _AdminCaseTable(
                          cases: cases,
                          assigningId: _assigningId,
                          onAssign: _assign,
                        )
                      : Column(
                          children: [
                            for (final supportCase in cases) ...[
                              _AdminCaseCard(
                                supportCase: supportCase,
                                assigning: _assigningId == supportCase.id,
                                onAssign: () => _assign(supportCase),
                              ),
                              const SizedBox(height: AppSpacing.s3),
                            ],
                          ],
                        );
                  final totalPages = page.meta?.totalPages ?? 1;
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Text(
                        '${page.meta?.total ?? cases.length} cases in this role-scoped queue',
                        style: AppTypography.bodySmall.copyWith(
                          color: AppColors.textSecondary,
                        ),
                      ),
                      const SizedBox(height: AppSpacing.s3),
                      list,
                      if (totalPages > 1) ...[
                        const SizedBox(height: AppSpacing.s4),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.end,
                          children: [
                            IconButton(
                              tooltip: 'Previous page',
                              onPressed: _page > 1
                                  ? () => setState(() => _page--)
                                  : null,
                              icon: const Icon(Icons.chevron_left_rounded),
                            ),
                            Text('Page $_page of $totalPages'),
                            IconButton(
                              tooltip: 'Next page',
                              onPressed: _page < totalPages
                                  ? () => setState(() => _page++)
                                  : null,
                              icon: const Icon(Icons.chevron_right_rounded),
                            ),
                          ],
                        ),
                      ],
                    ],
                  );
                },
              );
            },
          ),
        ],
      ),
    );
  }
}

class _AdminCaseTable extends StatelessWidget {
  const _AdminCaseTable({
    required this.cases,
    required this.assigningId,
    required this.onAssign,
  });

  final List<SupportCaseDto> cases;
  final String? assigningId;
  final ValueChanged<SupportCaseDto> onAssign;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      padding: EdgeInsets.zero,
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: DataTable(
          headingRowColor: WidgetStateProperty.all(AppColors.surfaceSunken),
          columns: const [
            DataColumn(label: Text('Reference')),
            DataColumn(label: Text('Subject')),
            DataColumn(label: Text('Type')),
            DataColumn(label: Text('Submitter')),
            DataColumn(label: Text('Submitted')),
            DataColumn(label: Text('Status')),
            DataColumn(label: Text('Actions')),
          ],
          rows: [
            for (final item in cases)
              DataRow(
                cells: [
                  DataCell(Text(item.referenceNumber)),
                  DataCell(
                    SizedBox(
                      width: 210,
                      child: Text(item.subject, maxLines: 2),
                    ),
                  ),
                  DataCell(SupportTypeBadge(caseType: item.caseType)),
                  DataCell(Text(item.submitterLabel)),
                  DataCell(Text(item.submittedLabel)),
                  DataCell(SupportStatusBadge(status: item.status)),
                  DataCell(
                    Row(
                      children: [
                        TextButton(
                          onPressed: () =>
                              context.go(Routes.adminSupportCase(item.id)),
                          child: const Text('Open'),
                        ),
                        if (item.status == 'open')
                          TextButton(
                            onPressed: assigningId == item.id
                                ? null
                                : () => onAssign(item),
                            child: assigningId == item.id
                                ? const SizedBox(
                                    width: 16,
                                    height: 16,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                    ),
                                  )
                                : const Text('Assign to self'),
                          ),
                      ],
                    ),
                  ),
                ],
              ),
          ],
        ),
      ),
    );
  }
}

class _AdminCaseCard extends StatelessWidget {
  const _AdminCaseCard({
    required this.supportCase,
    required this.assigning,
    required this.onAssign,
  });

  final SupportCaseDto supportCase;
  final bool assigning;
  final VoidCallback onAssign;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(supportCase.subject, style: AppTypography.h5),
              ),
              SupportStatusBadge(status: supportCase.status),
            ],
          ),
          const SizedBox(height: AppSpacing.s2),
          Text(
            supportCase.referenceNumber,
            style: AppTypography.caption.copyWith(
              color: AppColors.textTertiary,
            ),
          ),
          const SizedBox(height: AppSpacing.s3),
          Wrap(
            spacing: AppSpacing.s2,
            runSpacing: AppSpacing.s2,
            children: [
              SupportTypeBadge(caseType: supportCase.caseType),
              Text(supportCase.submitterLabel),
              Text(supportCase.submittedLabel),
            ],
          ),
          const SizedBox(height: AppSpacing.s3),
          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              if (supportCase.status == 'open')
                AppTextButton(
                  label: assigning ? 'Assigning…' : 'Assign to Self',
                  onPressed: assigning ? null : onAssign,
                ),
              AppPrimaryButton(
                label: 'Open Detail',
                isSmall: true,
                onPressed: () =>
                    context.go(Routes.adminSupportCase(supportCase.id)),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

String _dateFromDays(int days) {
  final date = DateTime.now().subtract(Duration(days: days));
  return DateFormat('yyyy-MM-dd').format(date);
}
