import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/route_guards.dart';
import '../../../../providers/platform_providers.dart';
import '../../../../shared/widgets/ui/ui.dart';
import '../../../../theme/app_theme_tokens.dart';
import '../../../tenant/presentation/widgets/tenant_layout.dart';
import '../../data/models/exam_dto.dart';
import '../providers/examination_providers.dart';
import '../examination_feedback.dart';

class ExamListScreen extends ConsumerStatefulWidget {
  const ExamListScreen({super.key});

  @override
  ConsumerState<ExamListScreen> createState() => _ExamListScreenState();
}

class _ExamListScreenState extends ConsumerState<ExamListScreen> {
  final _searchController = TextEditingController();
  String? _status;
  String? _trackType;
  String? _sessionLabel;
  String _searchQuery = '';
  int _page = 1;
  final Map<int, List<ExamDto>> _loadedPages = {};
  int _filterRevision = 0;

  ExaminationListFilter get _filter => ExaminationListFilter(
    status: _status,
    trackType: _trackType,
    sessionLabel: _sessionLabel,
    page: _page,
  );

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _clearFilters() {}

  void _setStatus(String? value) => setState(() {
    _status = value;
    _page = 1;
    _loadedPages.clear();
    _filterRevision++;
  });

  void _setTrack(String? value) => setState(() {
    _trackType = value;
    _page = 1;
    _loadedPages.clear();
    _filterRevision++;
  });

  void _setSession(String? value) => setState(() {
    _sessionLabel = value;
    _page = 1;
    _loadedPages.clear();
    _filterRevision++;
  });

  Future<void> _refresh() async {
    setState(() {
      _loadedPages.clear();
      _filterRevision++;
    });
    ref.invalidate(examinationsListProvider(_filter));
  }

  @override
  Widget build(BuildContext context) {
    final rbac = ref.watch(rbacProvider);
    final examsAsync = ref.watch(examinationsListProvider(_filter));
    final canManage = rbac.isOwnerAdmin || rbac.isAcademicManager;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const TenantSubpageHeader(
          fallbackRoute: Routes.tenantDashboard,
          titleEn: 'Exams',
          titleUr: 'امتحانات',
        ),
        Expanded(
          child: TenantScrollBody(
            onRefresh: _refresh,
            child: examsAsync.when(
              loading: () => const _ExamListLoading(),
              error: (error, _) => AppErrorState(
                title: 'Could not load exams',
                subtitle: ExaminationFeedback.load(error).subtitle,
                onRetry: () =>
                    ref.invalidate(examinationsListProvider(_filter)),
              ),
              data: (page) {
                final requestedPage = _page;
                final revision = _filterRevision;
                if (!_loadedPages.containsKey(requestedPage)) {
                  WidgetsBinding.instance.addPostFrameCallback((_) {
                    if (mounted &&
                        revision == _filterRevision &&
                        !_loadedPages.containsKey(requestedPage)) {
                      setState(() => _loadedPages[requestedPage] = page.items);
                    }
                  });
                }
                final loadedItems = <ExamDto>[
                  for (var index = 1; index <= _page; index++)
                    ...(_loadedPages[index] ??
                        (index == requestedPage
                            ? page.items
                            : const <ExamDto>[])),
                ];
                final sessions = <String>{
                  ...loadedItems
                      .map((exam) => exam.sessionLabel)
                      .where((label) => label.isNotEmpty),
                }.toList()..sort();
                final visibleItems = loadedItems.where((exam) {
                  return _searchQuery.isEmpty ||
                      exam.name.toLowerCase().contains(
                        _searchQuery.toLowerCase(),
                      );
                }).toList();
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    _CreateExamAction(
                      canManage: canManage,
                      writeLocked: rbac.isTenantWriteLocked,
                    ),
                    if (canManage) const SizedBox(height: AppSpacing.s4),
                    AppTextField(
                      label: 'Search exams',
                      urduLabel: 'امتحانات تلاش کریں',
                      hint: 'Search by exam name',
                      controller: _searchController,
                      leadingIcon: const Icon(Icons.search_rounded),
                      onChanged: (value) =>
                          setState(() => _searchQuery = value.trim()),
                    ),
                    const SizedBox(height: AppSpacing.s4),
                    _Filters(
                      status: _status,
                      trackType: _trackType,
                      sessionLabel: _sessionLabel,
                      sessions: sessions,
                      showTrackFilter: rbac.isHybridTenant,
                      onStatusChanged: _setStatus,
                      onTrackChanged: _setTrack,
                      onSessionChanged: _setSession,
                      onClear: _clearFilters,
                    ),
                    const SizedBox(height: AppSpacing.s6),
                    if (loadedItems.isEmpty)
                      AppEmptyState(
                        title: 'No Exams',
                        subtitle: _hasFilters
                            ? 'No exams match your filters.'
                            : 'Create your first exam to start scheduling and linking results.',
                        icon: Icons.description_outlined,
                        actionLabel: canManage ? 'Create New Exam' : null,
                        onAction: canManage && !rbac.isTenantWriteLocked
                            ? () => context.go(Routes.tenantExamCreate)
                            : null,
                      )
                    else if (visibleItems.isEmpty)
                      const AppEmptyState(
                        title: 'No matching exams',
                        subtitle:
                            'Try another exam name or clear the current search.',
                        icon: Icons.search_off_rounded,
                      )
                    else ...[
                      for (final exam in visibleItems) ...[
                        _ExamListCard(
                          exam: exam,
                          canManage: canManage,
                          writeLocked: rbac.isTenantWriteLocked,
                        ),
                        const SizedBox(height: AppSpacing.s3),
                      ],
                      if ((page.meta?.total ?? visibleItems.length) >
                          _page * (page.meta?.perPage ?? 20))
                        Align(
                          alignment: Alignment.center,
                          child: AppOutlineButton(
                            label: 'Load More',
                            urduLabel: 'مزید لوڈ کریں',
                            onPressed: () => setState(() => _page += 1),
                          ),
                        ),
                    ],
                  ],
                );
              },
            ),
          ),
        ),
      ],
    );
  }

  bool get _hasFilters =>
      _status != null ||
      _trackType != null ||
      _sessionLabel != null ||
      _searchQuery.isNotEmpty;
}

class _CreateExamAction extends StatelessWidget {
  const _CreateExamAction({required this.canManage, required this.writeLocked});

  final bool canManage;
  final bool writeLocked;

  @override
  Widget build(BuildContext context) {
    if (!canManage) return const SizedBox.shrink();
    return Tooltip(
      message: writeLocked
          ? 'Write actions are locked due to subscription status.'
          : '',
      child: AppPrimaryButton(
        label: 'Create New Exam',
        urduLabel: 'نیا امتحان بنائیں',
        icon: const Icon(Icons.add_rounded, size: 20),
        onPressed: writeLocked
            ? null
            : () => context.go(Routes.tenantExamCreate),
      ),
    );
  }
}

class _Filters extends StatelessWidget {
  const _Filters({
    required this.status,
    required this.trackType,
    required this.sessionLabel,
    required this.sessions,
    required this.showTrackFilter,
    required this.onStatusChanged,
    required this.onTrackChanged,
    required this.onSessionChanged,
    required this.onClear,
  });

  final String? status;
  final String? trackType;
  final String? sessionLabel;
  final List<String> sessions;
  final bool showTrackFilter;
  final ValueChanged<String?> onStatusChanged;
  final ValueChanged<String?> onTrackChanged;
  final ValueChanged<String?> onSessionChanged;
  final VoidCallback onClear;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.s4),
      decoration: AppSurfaces.card(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (showTrackFilter) ...[
            _ExamTrackSelector(value: trackType, onChanged: onTrackChanged),
            const SizedBox(height: AppSpacing.s3),
          ],
          AppDropdown<String?>(
            label: 'Academic Year',
            urduLabel: 'تعلیمی سیشن',
            value: sessionLabel,
            items: [
              const DropdownMenuItem(value: null, child: Text('All years')),
              for (final session in sessions)
                DropdownMenuItem(value: session, child: Text(session)),
            ],
            onChanged: onSessionChanged,
          ),
          const SizedBox(height: AppSpacing.s3),
          Wrap(
            spacing: AppSpacing.s2,
            runSpacing: AppSpacing.s2,
            children: [
              for (final item in const <(String?, String)>[
                (null, 'All'),
                ('draft', 'Draft'),
                ('scheduled', 'Scheduled'),
                ('active', 'Active'),
                ('completed', 'Completed'),
                ('cancelled', 'Cancelled'),
              ])
                ChoiceChip(
                  label: Text(item.$2),
                  selected: status == item.$1,
                  onSelected: (_) => onStatusChanged(item.$1),
                ),
            ],
          ),
          const SizedBox(height: AppSpacing.s2),
          AppTextButton(
            label: 'Clear All',
            urduLabel: 'سب صاف کریں',
            onPressed: onClear,
          ),
        ],
      ),
    );
  }
}

class _ExamTrackSelector extends StatelessWidget {
  const _ExamTrackSelector({required this.value, required this.onChanged});

  final String? value;
  final ValueChanged<String?> onChanged;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(3),
      decoration: BoxDecoration(
        color: AppColors.surfaceSunken,
        borderRadius: BorderRadius.circular(AppRadius.md),
      ),
      child: Row(
        children: [
          for (final option in const <(String?, String)>[
            (null, 'Combined'),
            ('madrasa', 'Madrasa'),
            ('school', 'School'),
          ])
            Expanded(
              child: InkWell(
                onTap: () => onChanged(option.$1),
                borderRadius: BorderRadius.circular(AppRadius.sm),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 150),
                  alignment: Alignment.center,
                  padding: const EdgeInsets.symmetric(vertical: 9),
                  decoration: BoxDecoration(
                    color: value == option.$1
                        ? AppColors.surfaceDefault
                        : Colors.transparent,
                    borderRadius: BorderRadius.circular(AppRadius.sm),
                    boxShadow: value == option.$1
                        ? AppElevation.restingCard
                        : null,
                  ),
                  child: Text(
                    option.$2,
                    style: AppTypography.caption.copyWith(
                      color: value == option.$1
                          ? AppColors.primary
                          : AppColors.textSecondary,
                      fontWeight: value == option.$1
                          ? FontWeight.w700
                          : FontWeight.w500,
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _ExamListCard extends ConsumerWidget {
  const _ExamListCard({
    required this.exam,
    required this.canManage,
    required this.writeLocked,
  });

  final ExamDto exam;
  final bool canManage;
  final bool writeLocked;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final completed = exam.status == 'completed';
    final statusColor = _statusColor(exam.status);

    return Container(
      decoration: AppSurfaces.card(),
      clipBehavior: Clip.antiAlias,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: () => context.go(
            completed || !canManage
                ? Routes.tenantExamDetail(exam.id)
                : Routes.tenantExamEdit(exam.id),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Container(
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.s4,
                  AppSpacing.s3,
                  AppSpacing.s2,
                  AppSpacing.s3,
                ),
                decoration: BoxDecoration(
                  color: statusColor.withValues(alpha: 0.04),
                  border: const Border(
                    bottom: BorderSide(color: AppColors.borderDefault),
                  ),
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      padding: const EdgeInsets.all(AppSpacing.s2),
                      decoration: BoxDecoration(
                        color: statusColor.withValues(alpha: 0.12),
                        borderRadius: BorderRadius.circular(AppRadius.lg),
                      ),
                      child: Icon(
                        Icons.description_rounded,
                        color: statusColor,
                        size: 24,
                      ),
                    ),
                    const SizedBox(width: AppSpacing.s3),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              _ExamStatusBadge(status: exam.status),
                              const Spacer(),
                              PopupMenuButton<_ExamCardAction>(
                                padding: EdgeInsets.zero,
                                tooltip: 'Exam actions',
                                icon: const Icon(
                                  Icons.more_vert_rounded,
                                  color: AppColors.textTertiary,
                                ),
                                onSelected: (action) =>
                                    _handleAction(context, ref, action),
                                itemBuilder: (_) => _menuItems,
                              ),
                            ],
                          ),
                          const SizedBox(height: AppSpacing.s1),
                          Text(
                            exam.name,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: AppTypography.h4.copyWith(
                              color: AppColors.textPrimary,
                              height: 1.3,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(AppSpacing.s4),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Wrap(
                      spacing: AppSpacing.s2,
                      runSpacing: AppSpacing.s2,
                      children: [
                        _ExamSummaryChip(
                          icon: Icons.category_rounded,
                          label: exam.examTypeLabel,
                        ),
                        _ExamSummaryChip(
                          icon: exam.trackType == 'school'
                              ? Icons.school_rounded
                              : Icons.account_balance_rounded,
                          label: exam.trackLabel,
                        ),
                        _ExamSummaryChip(
                          icon: Icons.calendar_month_rounded,
                          label: exam.sessionLabel,
                        ),
                        if (exam.phaseLabel != null)
                          _ExamSummaryChip(
                            icon: Icons.schedule_rounded,
                            label: exam.phaseLabel!,
                          ),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.s4),
                    Row(
                      children: [
                        Expanded(
                          child: _ExamDetailBox(
                            icon: Icons.date_range_rounded,
                            label: 'Date Range',
                            value: exam.dateRange,
                          ),
                        ),
                        const SizedBox(width: AppSpacing.s3),
                        Expanded(
                          child: _ExamDetailBox(
                            icon: Icons.layers_rounded,
                            label: 'Scopes',
                            value: _scopeSummary(exam),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.s4,
                  vertical: AppSpacing.s3,
                ),
                decoration: const BoxDecoration(
                  color: AppColors.surfaceSunken,
                  border: Border(
                    top: BorderSide(color: AppColors.borderDefault),
                  ),
                ),
                child: Wrap(
                  spacing: AppSpacing.s2,
                  runSpacing: AppSpacing.s2,
                  alignment: WrapAlignment.end,
                  children: [
                    AppSecondaryButton(
                      label: 'Details',
                      urduLabel: 'تفصیل',
                      isSmall: true,
                      icon: const Icon(Icons.info_outline_rounded, size: 18),
                      onPressed: () =>
                          context.go(Routes.tenantExamDetail(exam.id)),
                    ),
                    AppPrimaryButton(
                      label:
                          canManage &&
                              !writeLocked &&
                              exam.status != 'completed' &&
                              exam.status != 'cancelled'
                          ? 'Manage Timetable'
                          : 'View Timetable',
                      urduLabel: 'ٹائم ٹیبل',
                      isSmall: true,
                      icon: const Icon(
                        Icons.calendar_view_week_rounded,
                        size: 18,
                      ),
                      onPressed: () =>
                          context.go(Routes.tenantExamTimetable(exam.id)),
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

  List<PopupMenuEntry<_ExamCardAction>> get _menuItems {
    return [];
  }

  Future<void> _handleAction(
    BuildContext context,
    WidgetRef ref,
    _ExamCardAction action,
  ) async {}
}

enum _ExamCardAction { edit, timetable, details, cancel, delete }

class _ExamSummaryChip extends StatelessWidget {
  const _ExamSummaryChip({required this.icon, required this.label});
  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(
      horizontal: AppSpacing.s2 + 2,
      vertical: AppSpacing.s1 + 2,
    ),
    decoration: BoxDecoration(
      color: AppColors.surfaceDefault,
      border: Border.all(color: AppColors.borderDefault),
      borderRadius: BorderRadius.circular(AppRadius.pill),
    ),
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 14, color: AppColors.textSecondary),
        const SizedBox(width: AppSpacing.s1),
        Flexible(
          child: Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: AppTypography.caption.copyWith(
              color: AppColors.textSecondary,
              fontWeight: FontWeight.w500,
            ),
          ),
        ),
      ],
    ),
  );
}

class _ExamDetailBox extends StatelessWidget {
  const _ExamDetailBox({
    required this.icon,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          padding: const EdgeInsets.all(6),
          decoration: BoxDecoration(
            color: AppColors.surfaceSunken,
            borderRadius: BorderRadius.circular(AppRadius.sm),
          ),
          child: Icon(icon, size: 16, color: AppColors.textSecondary),
        ),
        const SizedBox(width: AppSpacing.s2),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: AppTypography.caption.copyWith(
                  color: AppColors.textTertiary,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                value,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: AppTypography.bodySmall.copyWith(
                  fontWeight: FontWeight.w500,
                  color: AppColors.textPrimary,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

String _scopeSummary(ExamDto exam) {
  final count = exam.applicableScopes.length;
  if (count == 0) return 'No Darja/Class selected';
  final label = exam.trackType == 'school' ? 'class' : 'Darja';
  if (count == 1) return exam.applicableScopes.single.label;
  return '$count ${label}s selected';
}

class _ExamStatusBadge extends StatelessWidget {
  const _ExamStatusBadge({required this.status});

  final String status;

  @override
  Widget build(BuildContext context) {
    return AppStatusBadge(label: _label, type: _type);
  }

  String get _label => switch (status) {
    'scheduled' => 'Scheduled',
    'active' => 'Active',
    'completed' => 'Completed',
    'cancelled' => 'Cancelled',
    _ => 'Draft',
  };

  BadgeType get _type => switch (status) {
    'scheduled' => BadgeType.info,
    'active' => BadgeType.success,
    'completed' => BadgeType.inactive,
    'cancelled' => BadgeType.error,
    _ => BadgeType.draft,
  };
}

Color _statusColor(String status) => switch (status) {
  'scheduled' => AppColors.info,
  'active' => AppColors.success,
  'completed' => AppColors.textSecondary,
  'cancelled' => AppColors.error,
  _ => AppColors.borderDefault,
};

class _ExamListLoading extends StatelessWidget {
  const _ExamListLoading();

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        for (var index = 0; index < 8; index++) ...[
          const AppSkeletonCard(),
          const SizedBox(height: AppSpacing.s3),
        ],
      ],
    );
  }
}
