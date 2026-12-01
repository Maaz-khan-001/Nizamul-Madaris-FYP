import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/route_guards.dart';
import '../../../../core/enums/app_enums.dart';
import '../../../../providers/platform_providers.dart';
import '../../../../shared/widgets/ui/ui.dart';
import '../../../../theme/app_theme_tokens.dart';
import '../../data/models/registration_case_dto.dart';
import '../admin_feedback.dart';
import '../providers/admin_notifier.dart';
import '../widgets/admin_access.dart';
import '../widgets/admin_registration_widgets.dart';

class RegistrationQueueScreen extends ConsumerStatefulWidget {
  const RegistrationQueueScreen({super.key});

  @override
  ConsumerState<RegistrationQueueScreen> createState() =>
      _RegistrationQueueScreenState();
}

class _RegistrationQueueScreenState
    extends ConsumerState<RegistrationQueueScreen> {
  final _searchCtrl = TextEditingController();
  final _selectedIds = <String>{};
  String _typeFilter = 'all';
  String _slaFilter = 'all';

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final access = AdminAccess(ref.watch(rbacProvider));
    final filter = ref.watch(registrationListFilterProvider);
    final casesAsync = ref.watch(registrationListProvider);

    if (!access.canViewRegistrations) {
      return const Scaffold(
        body: AppEmptyState(
          title: 'Registration queue unavailable',
          subtitle: 'Your platform role does not include this queue.',
          icon: Icons.lock_outline,
        ),
      );
    }

    return Scaffold(
      backgroundColor: AppColors.surfaceCanvas,
      body: casesAsync.when(
        loading: () =>
            const Center(child: CircularProgressIndicator(strokeWidth: 2)),
        error: (error, _) => AppErrorState(
          title: AdminFeedback.load(
            error,
            resourceEn: 'registrations',
            resourceUr: 'رجسٹریشنز',
          ).title,
          subtitle: AdminFeedback.load(
            error,
            resourceEn: 'registrations',
            resourceUr: 'رجسٹریشنز',
          ).subtitle,
          onRetry: () => ref.invalidate(registrationListProvider),
        ),
        data: (cases) {
          final filtered = _filterCases(cases);
          _selectedIds.removeWhere(
            (id) =>
                !filtered.any((item) => item.id == id && item.canBulkReject),
          );
          final selectedCases = filtered
              .where((item) => _selectedIds.contains(item.id))
              .toList();
          final canBulkReject =
              access.canDecideRegistrations &&
              selectedCases.isNotEmpty &&
              selectedCases.every((item) => item.canBulkReject);

          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              AdminPageHeader(
                title: 'Registration Queue',
                urduTitle: 'رجسٹریشن قطار',
                breadcrumb: 'Dashboard > Moderation > Registration Queue',
                trailing: AppTextButton(
                  label: 'Refresh',
                  icon: const Icon(Icons.refresh_rounded, size: 18),
                  onPressed: () => ref.invalidate(registrationListProvider),
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: AppSpacing.s6),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    AdminCollapsibleFilterPanel(
                      title: 'Queue Filters & Search',
                      urduTitle: 'قطار کے فلٹرز اور تلاش',
                      summary:
                          'Filtered by: $_typeFilter · ${_slaFilter != 'all' ? _slaFilter : 'All SLA'}',
                      activeCount:
                          (_typeFilter != 'all' ? 1 : 0) +
                          (_slaFilter != 'all' ? 1 : 0) +
                          (filter.status != null ? 1 : 0) +
                          (_searchCtrl.text.trim().isNotEmpty ? 1 : 0),
                      onReset: () {
                        _searchCtrl.clear();
                        ref
                            .read(registrationListFilterProvider.notifier)
                            .setStatus(null);
                        setState(() {
                          _typeFilter = 'all';
                          _slaFilter = 'all';
                          _selectedIds.clear();
                        });
                      },
                      child: _FilterBar(
                        selectedStatus: filter.status,
                        selectedType: _typeFilter,
                        selectedSla: _slaFilter,
                        searchController: _searchCtrl,
                        onStatusChanged: (status) {
                          ref
                              .read(registrationListFilterProvider.notifier)
                              .setStatus(status);
                          setState(_selectedIds.clear);
                        },
                        onTypeChanged: (value) => setState(() {
                          _typeFilter = value;
                          _selectedIds.clear();
                        }),
                        onSlaChanged: (value) => setState(() {
                          _slaFilter = value;
                          _selectedIds.clear();
                        }),
                        onSearchChanged: (_) => setState(() {}),
                        onClear: () {
                          _searchCtrl.clear();
                          ref
                              .read(registrationListFilterProvider.notifier)
                              .setStatus(null);
                          setState(() {
                            _typeFilter = 'all';
                            _slaFilter = 'all';
                            _selectedIds.clear();
                          });
                        },
                      ),
                    ),
                    const SizedBox(height: AppSpacing.s4),
                    _SummaryLine(cases: filtered),
                    if (_selectedIds.isNotEmpty) ...[
                      const SizedBox(height: AppSpacing.s4),
                      _BulkToolbar(
                        selectedCount: _selectedIds.length,
                        canReject: canBulkReject,
                        onReject: () => _bulkReject(selectedCases),
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.s4),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.s6,
                  ),
                  child: _QueueBody(
                    cases: filtered,
                    selectedIds: _selectedIds,
                    canSelect: access.canDecideRegistrations,
                    onSelectionChanged: (item, selected) => setState(() {
                      if (selected) {
                        _selectedIds.add(item.id);
                      } else {
                        _selectedIds.remove(item.id);
                      }
                    }),
                  ),
                ),
              ),
              _PaginationBar(
                page: filter.page,
                canNext: cases.length >= filter.perPage,
                onPrevious: filter.page > 1
                    ? () => ref
                          .read(registrationListFilterProvider.notifier)
                          .previousPage()
                    : null,
                onNext: cases.length >= filter.perPage
                    ? () => ref
                          .read(registrationListFilterProvider.notifier)
                          .nextPage()
                    : null,
              ),
            ],
          );
        },
      ),
    );
  }

  List<RegistrationCaseDto> _filterCases(List<RegistrationCaseDto> cases) {
    return [];
  }

  Future<void> _bulkReject(List<RegistrationCaseDto> selectedCases) async {}
}

class _FilterBar extends StatelessWidget {
  const _FilterBar({
    required this.selectedStatus,
    required this.selectedType,
    required this.selectedSla,
    required this.searchController,
    required this.onStatusChanged,
    required this.onTypeChanged,
    required this.onSlaChanged,
    required this.onSearchChanged,
    required this.onClear,
  });

  final ReviewCaseStatus? selectedStatus;
  final String selectedType;
  final String selectedSla;
  final TextEditingController searchController;
  final ValueChanged<ReviewCaseStatus?> onStatusChanged;
  final ValueChanged<String> onTypeChanged;
  final ValueChanged<String> onSlaChanged;
  final ValueChanged<String> onSearchChanged;
  final VoidCallback onClear;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Wrap(
          spacing: AppSpacing.s2,
          runSpacing: AppSpacing.s2,
          children: [
            _FilterChip(
              label: 'All',
              selected: selectedType == 'all',
              onSelected: () => onTypeChanged('all'),
            ),
            _FilterChip(
              label: 'Institutions',
              selected: selectedType == 'institution',
              onSelected: () => onTypeChanged('institution'),
            ),
            _FilterChip(
              label: 'Teachers',
              selected: selectedType == 'teacher',
              onSelected: () => onTypeChanged('teacher'),
            ),
            const SizedBox(width: AppSpacing.s2),
            _StatusFilterChip(
              label: 'Any Status',
              status: null,
              selectedStatus: selectedStatus,
              onSelected: onStatusChanged,
            ),
            for (final status in const [
              ReviewCaseStatus.open,
              ReviewCaseStatus.submitted,
              ReviewCaseStatus.underReview,
              ReviewCaseStatus.changesRequested,
              ReviewCaseStatus.approved,
              ReviewCaseStatus.rejected,
            ])
              _StatusFilterChip(
                label: _statusLabel(status),
                status: status,
                selectedStatus: selectedStatus,
                onSelected: onStatusChanged,
              ),
            AppTextButton(label: 'Clear All', onPressed: onClear),
          ],
        ),
        const SizedBox(height: AppSpacing.s4),
        const AdminSectionLabel('SLA'),
        const SizedBox(height: AppSpacing.s2),
        Wrap(
          spacing: AppSpacing.s2,
          runSpacing: AppSpacing.s2,
          children: [
            _FilterChip(
              label: 'All SLA',
              selected: selectedSla == 'all',
              onSelected: () => onSlaChanged('all'),
            ),
            _FilterChip(
              label: 'Approaching SLA Deadline',
              selected: selectedSla == 'approaching',
              onSelected: () => onSlaChanged('approaching'),
            ),
            _FilterChip(
              label: 'Overdue',
              selected: selectedSla == 'overdue',
              onSelected: () => onSlaChanged('overdue'),
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.s4),
        ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 520),
          child: TextField(
            controller: searchController,
            onChanged: onSearchChanged,
            decoration: const InputDecoration(
              hintText: 'Search by applicant, institution, email, or case ID',
              prefixIcon: Icon(Icons.search_rounded),
            ),
          ),
        ),
      ],
    );
  }

  static String _statusLabel(ReviewCaseStatus status) {
    return '';
  }
}

class _FilterChip extends StatelessWidget {
  const _FilterChip({
    required this.label,
    required this.selected,
    required this.onSelected,
  });

  final String label;
  final bool selected;
  final VoidCallback onSelected;

  @override
  Widget build(BuildContext context) {
    return FilterChip(
      label: Text(label),
      selected: selected,
      onSelected: (_) => onSelected(),
    );
  }
}

class _StatusFilterChip extends StatelessWidget {
  const _StatusFilterChip({
    required this.label,
    required this.status,
    required this.selectedStatus,
    required this.onSelected,
  });

  final String label;
  final ReviewCaseStatus? status;
  final ReviewCaseStatus? selectedStatus;
  final ValueChanged<ReviewCaseStatus?> onSelected;

  @override
  Widget build(BuildContext context) {
    return FilterChip(
      label: Text(label),
      selected: selectedStatus == status,
      onSelected: (_) => onSelected(status),
    );
  }
}

class _SummaryLine extends StatelessWidget {
  const _SummaryLine({required this.cases});

  final List<RegistrationCaseDto> cases;

  @override
  Widget build(BuildContext context) {
    final institutions = cases.where((item) => item.isInstitution).length;
    final teachers = cases.where((item) => item.isTeacher).length;
    final sla = cases
        .where((item) => item.isSlaApproaching || item.isSlaOverdue)
        .length;
    return Text(
      '${cases.length} registrations - $institutions institutions - $teachers teachers - $sla approaching SLA',
      style: AppTypography.bodySmall.copyWith(color: AppColors.textSecondary),
    );
  }
}

class _BulkToolbar extends StatelessWidget {
  const _BulkToolbar({
    required this.selectedCount,
    required this.canReject,
    required this.onReject,
  });

  final int selectedCount;
  final bool canReject;
  final VoidCallback onReject;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      padding: const EdgeInsets.all(AppSpacing.s3),
      child: Row(
        children: [
          Expanded(
            child: Text(
              '$selectedCount selected',
              style: AppTypography.body.copyWith(fontWeight: FontWeight.w600),
            ),
          ),
          AppDangerButton(
            label: 'Bulk Reject',
            isSmall: true,
            onPressed: canReject ? onReject : null,
          ),
        ],
      ),
    );
  }
}

class _QueueBody extends StatelessWidget {
  const _QueueBody({
    required this.cases,
    required this.selectedIds,
    required this.canSelect,
    required this.onSelectionChanged,
  });

  final List<RegistrationCaseDto> cases;
  final Set<String> selectedIds;
  final bool canSelect;
  final void Function(RegistrationCaseDto item, bool selected)
  onSelectionChanged;

  @override
  Widget build(BuildContext context) {
    if (cases.isEmpty) {
      return const AppEmptyState(
        title: 'No pending registrations',
        subtitle: 'New registrations will appear here automatically.',
        icon: Icons.inbox_outlined,
      );
    }

    return LayoutBuilder(
      builder: (context, constraints) {
        if (constraints.maxWidth < 760) {
          return ListView.separated(
            itemCount: cases.length,
            separatorBuilder: (_, _) => const SizedBox(height: AppSpacing.s3),
            itemBuilder: (context, index) {
              final item = cases[index];
              return RegistrationCaseCard(
                item: item,
                selected: selectedIds.contains(item.id),
                showSelection: canSelect,
                onSelectionChanged: item.canBulkReject
                    ? (value) => onSelectionChanged(item, value ?? false)
                    : null,
                onTap: () =>
                    context.go(Routes.adminRegistrationDetail(item.id)),
              );
            },
          );
        }

        return SingleChildScrollView(
          child: AppDesktopTable<RegistrationCaseDto>(
            rows: cases,
            onRowTap: (item) =>
                context.go(Routes.adminRegistrationDetail(item.id)),
            emptyMessage: 'No pending registrations',
            columns: [
              if (canSelect)
                AppTableColumn<RegistrationCaseDto>(
                  header: '',
                  flex: 1,
                  builder: (item) => Checkbox(
                    value: selectedIds.contains(item.id),
                    onChanged: item.canBulkReject
                        ? (value) => onSelectionChanged(item, value ?? false)
                        : null,
                  ),
                ),
              AppTableColumn<RegistrationCaseDto>(
                header: 'Applicant / Institution',
                flex: 4,
                builder: (item) => Text(
                  item.displayName.isEmpty
                      ? 'Untitled registration'
                      : item.displayName,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              AppTableColumn<RegistrationCaseDto>(
                header: 'Type',
                flex: 2,
                builder: (item) => Text(item.displayType),
              ),
              AppTableColumn<RegistrationCaseDto>(
                header: 'Submitted',
                flex: 2,
                builder: (item) => Text(item.submittedDateLabel),
              ),
              AppTableColumn<RegistrationCaseDto>(
                header: 'Status',
                flex: 2,
                builder: (item) => RegistrationStatusBadge(status: item.status),
              ),
              AppTableColumn<RegistrationCaseDto>(
                header: 'SLA',
                flex: 2,
                builder: (item) => SlaBadge(item: item),
              ),
              AppTableColumn<RegistrationCaseDto>(
                header: 'Actions',
                flex: 2,
                builder: (item) =>
                    RegistrationQuickReviewButton(caseId: item.id),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _PaginationBar extends StatelessWidget {
  const _PaginationBar({
    required this.page,
    required this.canNext,
    this.onPrevious,
    this.onNext,
  });

  final int page;
  final bool canNext;
  final VoidCallback? onPrevious;
  final VoidCallback? onNext;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.s4),
      decoration: const BoxDecoration(
        border: Border(top: BorderSide(color: AppColors.borderDefault)),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.end,
        children: [
          AppTextButton(label: 'Previous', onPressed: onPrevious),
          const SizedBox(width: AppSpacing.s3),
          Text('Page $page', style: AppTypography.bodySmall),
          const SizedBox(width: AppSpacing.s3),
          AppTextButton(label: 'Next', onPressed: canNext ? onNext : null),
        ],
      ),
    );
  }
}

class _BulkRejectResult {
  const _BulkRejectResult({required this.reasonCode, required this.reason});

  final String reasonCode;
  final String reason;
}
