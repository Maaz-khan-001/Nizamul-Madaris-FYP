import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/route_guards.dart';
import '../../../../core/utils/date_formatter.dart';
import '../../../../core/utils/student_name_label.dart';
import '../../../../localization/app_strings.dart';
import '../../../../providers/app_providers.dart';
import '../../../../providers/platform_providers.dart';
import '../../../../shared/widgets/ui/ui.dart';
import '../../../../theme/app_theme_tokens.dart';
import '../module2_feedback.dart';
import '../../data/models/module2_dto.dart';
import '../providers/module2_notifier.dart';
import '../providers/tenant_notifier.dart';
import '../widgets/tenant_layout.dart';
import '../widgets/tenant_record_card.dart';

class StudentRecordsScreen extends ConsumerStatefulWidget {
  const StudentRecordsScreen({super.key});

  @override
  ConsumerState<StudentRecordsScreen> createState() =>
      _StudentRecordsScreenState();
}

class _StudentRecordsScreenState extends ConsumerState<StudentRecordsScreen> {
  final _search = TextEditingController();
  final _scrollController = ScrollController();
  String? _status;
  bool _detailsMissing = false;
  String? _track;
  String? _programmeId;
  String? _darjaId;
  String? _schoolClassId;
  String? _schoolSectionId;
  Timer? _searchDebounce;
  bool _loadingMore = false;

  bool _filterExpanded = true;
  double _lastScrollOffset = 0;

  bool? _globalExpand;

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
  }

  void _onScroll() {
    final offset = _scrollController.offset;
    if (offset > _lastScrollOffset + 20 && _filterExpanded) {
      setState(() => _filterExpanded = false);
    }
    _lastScrollOffset = offset;
  }

  @override
  void dispose() {
    _searchDebounce?.cancel();
    _search.dispose();
    _scrollController.removeListener(_onScroll);
    _scrollController.dispose();
    super.dispose();
  }

  void _toggleFilterPanel() =>
      setState(() => _filterExpanded = !_filterExpanded);

  void _toggleGlobalExpand() {
    setState(() {
      _globalExpand = (_globalExpand ?? true) ? false : true;
    });
  }

  Future<void> _apply() async {}

  void _onSearchChanged(String value) {
    setState(() {});
    _searchDebounce?.cancel();
    _searchDebounce = Timer(const Duration(milliseconds: 400), _apply);
  }

  Future<void> _setStatus(String? status) async {
    setState(() => _status = status);
    await _apply();
  }

  Future<void> _setTrack(String? track) async {}

  Future<void> _setMadrasaScope(String? value) async {}

  Future<void> _setSchoolScope(
    String? key,
    List<SchoolClassScopeDto> scopes,
  ) async {}

  Future<void> _clearFilters() async {}

  Future<void> _loadMore() async {
    if (_loadingMore) return;
    setState(() => _loadingMore = true);
    await ref.read(studentListProvider.notifier).loadMore();
    if (mounted) setState(() => _loadingMore = false);
  }

  bool get _hasFilters {
    return false;
  }

  @override
  Widget build(BuildContext context) {
    final listAsync = ref.watch(studentListProvider);
    final refsAsync = ref.watch(registrationReferenceDataProvider);
    final rbac = ref.watch(rbacProvider);
    final profile = ref.watch(tenantProfileProvider).asData?.value;
    final isHybrid = profile?.isHybrid ?? rbac.isHybridTenant;
    final writeLocked = profile?.isTenantWriteLocked ?? false;
    final programmes = refsAsync.asData?.value.programmes ?? const [];
    final darjas = refsAsync.asData?.value.darjaLevels ?? const [];
    final schoolClasses =
        ref.watch(schoolClassListProvider).asData?.value ??
        const <SchoolClassDto>[];
    final schoolScopes = schoolClassScopes(schoolClasses);

    if (!rbac.canViewStudents) {
      return const AppErrorState(
        title: 'Student records unavailable',
        subtitle: 'Your tenant role does not include student record access.',
      );
    }

    final page = listAsync.asData?.value;
    final hasItems = page != null && page.items.isNotEmpty;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const TenantSubpageHeader(
          fallbackRoute: Routes.tenantDashboard,
          titleEn: 'Student Records',
          titleUr:
              '\u0637\u0644\u0628\u0627\u0621 \u06a9\u06d2 \u0631\u06cc\u06a9\u0627\u0631\u062f',
        ),
        ColoredBox(
          color: AppColors.surfaceCanvas,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.s4,
              AppSpacing.s3,
              AppSpacing.s4,
              0,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _StudentRecordsHeader(
                  canAdd: rbac.canManageStudents && !writeLocked,
                  onAdd: () => context.go(Routes.tenantStudentCreate),
                ),
                if (writeLocked) ...[
                  const SizedBox(height: AppSpacing.s2),
                  Text(
                    'Write actions are locked due to subscription status.',
                    style: AppTypography.bodySmall.copyWith(
                      color: AppColors.warning,
                    ),
                  ),
                ],
                const SizedBox(height: AppSpacing.s3),

                AppCollapsibleFilterPanel(
                  expanded: _filterExpanded,
                  onToggle: _toggleFilterPanel,
                  hasFilters: _hasFilters,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      _StudentSearchField(
                        controller: _search,
                        onChanged: _onSearchChanged,
                        onSubmitted: (_) => _apply(),
                      ),
                      const SizedBox(height: AppSpacing.s4),
                      Row(
                        children: [
                          Text(
                            'FILTERS',
                            style: AppTypography.caption.copyWith(
                              color: AppColors.textTertiary,
                              fontWeight: FontWeight.w600,
                              letterSpacing: 0.6,
                            ),
                          ),
                          const Spacer(),
                          if (_hasFilters)
                            AppTextButton(
                              label: 'Clear All',
                              urduLabel:
                                  '\u0635\u0627\u0641 \u06a9\u0631\u06cc\u06ba',
                              onPressed: _clearFilters,
                            ),
                        ],
                      ),
                      const SizedBox(height: AppSpacing.s2),
                      SingleChildScrollView(
                        scrollDirection: Axis.horizontal,
                        child: Row(
                          children: [
                            _FilterChip(
                              label: 'All Status',
                              selected: _status == null,
                              onTap: () => _setStatus(null),
                            ),
                            const SizedBox(width: AppSpacing.s2),
                            _FilterChip(
                              label: 'Active',
                              selected: _status == 'active',
                              onTap: () => _setStatus('active'),
                            ),
                            const SizedBox(width: AppSpacing.s2),
                            _FilterChip(
                              label: 'Inactive',
                              selected: _status == 'inactive',
                              onTap: () => _setStatus('inactive'),
                            ),
                            const SizedBox(width: AppSpacing.s2),
                            _FilterChip(
                              label: 'Withdrawn',
                              selected: _status == 'withdrawn',
                              onTap: () => _setStatus('withdrawn'),
                            ),
                            const SizedBox(width: AppSpacing.s2),
                            _FilterChip(
                              label: 'Graduated',
                              selected: _status == 'graduated',
                              onTap: () => _setStatus('graduated'),
                            ),
                            const SizedBox(width: AppSpacing.s2),
                            _FilterChip(
                              label: AppStrings.studentDetailsMissing.en,
                              selected: _detailsMissing,
                              onTap: () {
                                setState(
                                  () => _detailsMissing = !_detailsMissing,
                                );
                                _apply();
                              },
                            ),
                          ],
                        ),
                      ),
                      if (isHybrid) ...[
                        const SizedBox(height: AppSpacing.s2),
                        SingleChildScrollView(
                          scrollDirection: Axis.horizontal,
                          child: Row(
                            children: [
                              _FilterChip(
                                label: 'Madrasa Track',
                                selected: _track == 'madrasa',
                                onTap: () => _setTrack('madrasa'),
                              ),
                              const SizedBox(width: AppSpacing.s2),
                              _FilterChip(
                                label: 'School Track',
                                selected: _track == 'school',
                                onTap: () => _setTrack('school'),
                              ),
                              const SizedBox(width: AppSpacing.s2),
                            ],
                          ),
                        ),
                      ],
                      if ((!isHybrid || _track == 'madrasa') &&
                          (programmes.isNotEmpty || darjas.isNotEmpty)) ...[
                        const SizedBox(height: AppSpacing.s3),
                        DropdownButtonFormField<String>(
                          initialValue: _programmeId != null
                              ? 'programme:$_programmeId'
                              : (_darjaId != null ? 'darja:$_darjaId' : null),
                          isExpanded: true,
                          decoration: const InputDecoration(
                            labelText: 'Madrasa programme or Darja',
                            prefixIcon: Icon(Icons.layers_outlined),
                          ),
                          items: [
                            const DropdownMenuItem<String>(
                              value: null,
                              child: Text('All Madrasa programmes'),
                            ),
                            ...programmes.map(
                              (programme) => DropdownMenuItem(
                                value: 'programme:${programme.id}',
                                child: Text(programme.name),
                              ),
                            ),
                            ...darjas.map(
                              (darja) => DropdownMenuItem(
                                value: 'darja:${darja.id}',
                                child: Text(darja.localizedTitle),
                              ),
                            ),
                          ],
                          onChanged: _setMadrasaScope,
                        ),
                      ],
                      if (isHybrid && _track == 'school') ...[
                        const SizedBox(height: AppSpacing.s3),
                        DropdownButtonFormField<String>(
                          initialValue: _schoolClassId == null
                              ? null
                              : '$_schoolClassId:${_schoolSectionId ?? ''}',
                          isExpanded: true,
                          decoration: const InputDecoration(
                            labelText: 'School class',
                            prefixIcon: Icon(Icons.class_outlined),
                          ),
                          items: [
                            const DropdownMenuItem<String>(
                              value: null,
                              child: Text('All school classes'),
                            ),
                            ...schoolScopes.map(
                              (scope) => DropdownMenuItem(
                                value: scope.key,
                                child: Text(
                                  scope.label,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                            ),
                          ],
                          onChanged: (value) =>
                              _setSchoolScope(value, schoolScopes),
                        ),
                      ],
                      const SizedBox(height: AppSpacing.s2),
                    ],
                  ),
                ),
                if (hasItems) ...[
                  const SizedBox(height: AppSpacing.s3),
                  _StudentSummaryBar(
                    page: page,
                    isHybrid: isHybrid,
                    globalExpand: _globalExpand,
                    onToggleGlobal: _toggleGlobalExpand,
                  ),
                ],
              ],
            ),
          ),
        ),
        Expanded(
          child: ColoredBox(
            color: AppColors.surfaceCanvas,
            child: RefreshIndicator(
              onRefresh: () => ref.read(studentListProvider.notifier).refresh(),
              child: listAsync.when(
                loading: () => ListView(
                  padding: const EdgeInsets.fromLTRB(
                    AppSpacing.s4,
                    AppSpacing.s3,
                    AppSpacing.s4,
                    AppSpacing.s8,
                  ),
                  children: List.generate(
                    6,
                    (index) => const Padding(
                      padding: EdgeInsets.only(bottom: AppSpacing.s3),
                      child: AppSkeletonCard(),
                    ),
                  ),
                ),
                error: (e, _) => ListView(
                  padding: const EdgeInsets.fromLTRB(
                    AppSpacing.s4,
                    AppSpacing.s3,
                    AppSpacing.s4,
                    AppSpacing.s8,
                  ),
                  children: [
                    AppErrorState(
                      title: 'Could not load students',
                      subtitle: Module2Feedback.load(e, record: 'students'),
                      onRetry: () =>
                          ref.read(studentListProvider.notifier).refresh(),
                    ),
                  ],
                ),
                data: (page) {
                  if (page.items.isEmpty) {
                    return ListView(
                      padding: const EdgeInsets.fromLTRB(
                        AppSpacing.s4,
                        AppSpacing.s3,
                        AppSpacing.s4,
                        AppSpacing.s8,
                      ),
                      children: [
                        AppEmptyState(
                          title: _hasFilters
                              ? 'No Students Found'
                              : 'No Student Records Yet',
                          subtitle: _hasFilters
                              ? 'Try adjusting search or filters.'
                              : 'Add your first student to start managing enrollment, attendance, and academic records.',
                          icon: Icons.school_outlined,
                          actionLabel:
                              rbac.canManageStudents &&
                                  !writeLocked &&
                                  !_hasFilters
                              ? 'Add Student'
                              : null,
                          onAction:
                              rbac.canManageStudents &&
                                  !writeLocked &&
                                  !_hasFilters
                              ? () => context.go(Routes.tenantStudentCreate)
                              : null,
                        ),
                        if (_hasFilters) ...[
                          const SizedBox(height: AppSpacing.s3),
                          AppOutlineButton(
                            label: 'Clear All Filters',
                            urduLabel:
                                '\u0635\u0627\u0641 \u06a9\u0631\u06cc\u06ba',
                            onPressed: _clearFilters,
                          ),
                        ],
                      ],
                    );
                  }
                  final meta = page.meta;
                  final canLoadMore =
                      meta != null && meta.page < meta.totalPages;
                  final repeated = repeatedStudentNames(
                    page.items.map((s) => s.fullName),
                  );
                  return ListView(
                    controller: _scrollController,
                    padding: const EdgeInsets.fromLTRB(
                      AppSpacing.s4,
                      AppSpacing.s3,
                      AppSpacing.s4,
                      AppSpacing.s8,
                    ),
                    children: [
                      ...page.items.map(
                        (student) => Padding(
                          padding: const EdgeInsets.only(bottom: AppSpacing.s3),
                          child: _StudentRecordCard(
                            key: ValueKey(student.id),
                            student: student,
                            repeatedNames: repeated,
                            onEdit: () => context.go(
                              Routes.tenantStudentDetail(student.id),
                            ),
                            onViewProfile: () => context.go(
                              Routes.tenantStudentPortfolio(student.id),
                            ),
                            globalExpand: _globalExpand,
                          ),
                        ),
                      ),
                      if (canLoadMore)
                        Padding(
                          padding: const EdgeInsets.only(top: AppSpacing.s2),
                          child: AppOutlineButton(
                            label: _loadingMore ? 'Loading...' : 'Load More',
                            urduLabel: _loadingMore
                                ? null
                                : '\u0645\u0632\u06cc\u062f \u0644\u0648\u0686\u06cc\u06ba',
                            onPressed: _loadingMore ? null : _loadMore,
                          ),
                        ),
                    ],
                  );
                },
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _StudentRecordsHeader extends StatelessWidget {
  const _StudentRecordsHeader({required this.canAdd, required this.onAdd});

  final bool canAdd;
  final VoidCallback onAdd;

  @override
  Widget build(BuildContext context) {
    if (!canAdd) return const SizedBox.shrink();
    return Material(
      color: AppColors.surfaceDefault,
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppRadius.lg),
        side: const BorderSide(color: AppColors.primarySubtleBorder),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onAdd,
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.s4,
            vertical: AppSpacing.s3,
          ),
          child: Row(
            children: [
              Container(
                width: 36,
                height: 36,
                decoration: const BoxDecoration(
                  color: AppColors.primary,
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.add,
                  color: AppColors.textInverse,
                  size: 20,
                ),
              ),
              const SizedBox(width: AppSpacing.s3),
              Expanded(
                child: Text(
                  'Add Student',
                  style: AppTypography.h5.copyWith(
                    color: AppColors.textPrimary,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              const SizedBox(width: AppSpacing.s2),
              Flexible(
                child: Text(
                  '\u{0637}\u{0627}\u{0644}\u{0628} \u{0639}\u{0644}\u{0645} \u{0634}\u{0627}\u{0645}\u{0644} \u{06a9}\u{0631}\u{06cc}\u{06ba}',
                  style: AppTypography.urduBody.copyWith(
                    color: AppColors.textSecondary,
                  ),
                  textDirection: TextDirection.rtl,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _StudentSearchField extends StatelessWidget {
  const _StudentSearchField({
    required this.controller,
    required this.onChanged,
    required this.onSubmitted,
  });

  final TextEditingController controller;
  final ValueChanged<String> onChanged;
  final ValueChanged<String> onSubmitted;

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: controller,
      onChanged: onChanged,
      onSubmitted: onSubmitted,
      textInputAction: TextInputAction.search,
      style: AppTypography.body.copyWith(color: AppColors.textPrimary),
      decoration: InputDecoration(
        hintText: 'Search by name, CNIC or phone...',
        hintStyle: AppTypography.body.copyWith(color: AppColors.textTertiary),
        prefixIcon: const Icon(
          Icons.search_rounded,
          color: AppColors.textSecondary,
        ),
        filled: true,
        fillColor: AppColors.surfaceDefault,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.s4,
          vertical: AppSpacing.s3,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadius.lg),
          borderSide: const BorderSide(color: AppColors.borderStrong),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadius.lg),
          borderSide: const BorderSide(
            color: AppColors.borderStrong,
            width: 1.5,
          ),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadius.lg),
          borderSide: const BorderSide(color: AppColors.primary, width: 1.5),
        ),
      ),
    );
  }
}

class _StudentSummaryBar extends StatelessWidget {
  const _StudentSummaryBar({
    required this.page,
    required this.isHybrid,
    required this.globalExpand,
    required this.onToggleGlobal,
  });

  final PagedList<StudentDto> page;
  final bool isHybrid;
  final bool? globalExpand;
  final VoidCallback onToggleGlobal;

  @override
  Widget build(BuildContext context) {
    final items = page.items;
    final total = page.meta?.total ?? items.length;
    final active = items.where((s) => s.enrollmentStatus == 'active').length;
    final inactive = items
        .where((s) => s.enrollmentStatus == 'inactive')
        .length;
    final withdrawn = items
        .where((s) => s.enrollmentStatus == 'withdrawn')
        .length;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Container(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.s3,
            vertical: AppSpacing.s2,
          ),
          decoration: BoxDecoration(
            color: AppColors.primarySubtle,
            borderRadius: BorderRadius.circular(AppRadius.md),
          ),
          child: Wrap(
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: AppSpacing.s2,
            runSpacing: AppSpacing.s1,
            children: [
              Text.rich(
                TextSpan(
                  text: 'Total: ',
                  style: AppTypography.bodySmall.copyWith(
                    color: AppColors.textSecondary,
                  ),
                  children: [
                    TextSpan(
                      text: '$total',
                      style: AppTypography.bodySmall.copyWith(
                        fontWeight: FontWeight.w700,
                        color: AppColors.textPrimary,
                      ),
                    ),
                  ],
                ),
              ),
              Text(
                withdrawn > 0
                    ? '$active Active  $inactive Inactive  $withdrawn Withdrawn'
                    : '$active Active  $inactive Inactive',
                style: AppTypography.caption.copyWith(
                  color: AppColors.textTertiary,
                ),
                textAlign: TextAlign.end,
              ),
              const SizedBox(width: AppSpacing.s2),
              InkWell(
                onTap: onToggleGlobal,
                borderRadius: BorderRadius.circular(AppRadius.sm),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 6,
                    vertical: 4,
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      AnimatedRotation(
                        turns: (globalExpand ?? true) ? 0.0 : 0.5,
                        duration: const Duration(milliseconds: 220),
                        child: const Icon(
                          Icons.unfold_less_rounded,
                          size: 15,
                          color: AppColors.primary,
                        ),
                      ),
                      const SizedBox(width: 2),
                      Text(
                        (globalExpand ?? true) ? 'Collapse' : 'Expand',
                        style: AppTypography.caption.copyWith(
                          color: AppColors.primary,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
        if (isHybrid) ...[
          const SizedBox(height: AppSpacing.s1),
          Text(
            _hybridBreakdown(items),
            style: AppTypography.caption.copyWith(
              color: AppColors.textTertiary,
            ),
          ),
        ],
      ],
    );
  }

  String _hybridBreakdown(List<StudentDto> items) {
    return '';
  }
}

Color _accentFor(BadgeType type) => switch (type) {
  BadgeType.success => AppColors.success,
  BadgeType.error => AppColors.error,
  BadgeType.warning => AppColors.warning,
  BadgeType.info => AppColors.info,
  BadgeType.draft => AppColors.borderDefault,
  BadgeType.inactive => AppColors.textTertiary,
};

class _StudentRecordCard extends StatelessWidget {
  const _StudentRecordCard({
    super.key,
    required this.student,
    required this.onEdit,
    required this.onViewProfile,
    this.repeatedNames = const {},
    this.globalExpand,
  });

  final Set<String> repeatedNames;
  final StudentDto student;
  final VoidCallback onEdit;
  final VoidCallback onViewProfile;
  final bool? globalExpand;

  @override
  Widget build(BuildContext context) {
    final statusType = _statusBadge(student.enrollmentStatus);
    final programmeLabel = _programmeLabel(student);
    final scopeLabel = _scopeColumnLabel(student);
    final darjaLabel = _darjaOrClassLabel(student);
    final contact = _contactPhone(student);
    final admission = AppDateFormatter.formatDate(student.admissionDate);
    final guardian = student.guardianName.trim().isEmpty
        ? 'Not set'
        : student.guardianName.trim();

    return TenantRecordCard(
      name: studentListName(
        name: student.fullName,
        fatherName: student.fatherName,
        gender: student.gender,
        repeated: repeatedNames,
      ),
      urduName: student.fullNameUr.trim().isNotEmpty
          ? studentListName(
              name: student.fullNameUr,
              fatherName: student.fatherName,
              gender: student.gender,
              repeated: repeatedNames,
              urdu: true,
            )
          : null,
      photoUrl: student.photoUrl,
      statusColor: _accentFor(statusType),
      globalExpand: globalExpand,
      actions: [
        IconButton.filledTonal(
          onPressed: () => context.push(
            '${Routes.tenantGuardianContacts}?studentId=${student.id}',
          ),
          tooltip: 'Guardian Contacts & Outreach',
          icon: const Icon(Icons.contact_phone_outlined, size: 18),
          style: IconButton.styleFrom(
            backgroundColor: AppColors.primarySubtle,
            foregroundColor: AppColors.primary,
          ),
          visualDensity: VisualDensity.compact,
        ),
        const SizedBox(width: AppSpacing.s1),
        IconButton.filledTonal(
          onPressed: onEdit,
          tooltip: 'Edit student',
          icon: const Icon(Icons.edit_outlined, size: 18),
          style: IconButton.styleFrom(
            backgroundColor: AppColors.primarySubtle,
            foregroundColor: AppColors.primary,
          ),
          visualDensity: VisualDensity.compact,
        ),
      ],
      expandedBody: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Divider(height: 1, color: AppColors.borderDefault),
          Padding(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.s4,
              AppSpacing.s2,
              AppSpacing.s4,
              0,
            ),
            child: Wrap(
              spacing: AppSpacing.s2,
              runSpacing: AppSpacing.s2,
              children: [
                AppStatusBadge(
                  label: _titleCase(student.enrollmentStatus),
                  type: statusType,
                ),
                if (programmeLabel != null)
                  AppStatusBadge(label: programmeLabel, type: BadgeType.info),
                if (student.linkedUserId != null)
                  const AppStatusBadge(
                    label: 'Account Linked',
                    type: BadgeType.success,
                  ),
                if (student.detailsMissing)
                  AppStatusBadge(
                    label: AppStrings.studentDetailsMissing.en,
                    type: BadgeType.warning,
                  ),
              ],
            ),
          ),
          InkWell(
            onTap: onViewProfile,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.s4,
                AppSpacing.s3,
                AppSpacing.s4,
                AppSpacing.s4,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: _StudentInfoCell(
                          label: 'GUARDIAN',
                          icon: Icons.person_outline_rounded,
                          value: guardian,
                        ),
                      ),
                      const SizedBox(width: AppSpacing.s3),
                      Expanded(
                        child: _StudentInfoCell(
                          label: 'CONTACT',
                          icon: Icons.phone_outlined,
                          value: contact,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.s3),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: _StudentInfoCell(
                          label: 'ADMISSION',
                          icon: Icons.calendar_today_outlined,
                          value: admission,
                        ),
                      ),
                      const SizedBox(width: AppSpacing.s3),
                      Expanded(
                        child: _StudentInfoCell(
                          label: scopeLabel,
                          icon: Icons.menu_book_outlined,
                          value: darjaLabel,
                        ),
                      ),
                    ],
                  ),
                  if (student.publicId.isNotEmpty ||
                      student.localStudentCode.isNotEmpty) ...[
                    const SizedBox(height: AppSpacing.s3),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        if (student.publicId.isNotEmpty)
                          Expanded(
                            child: _StudentInfoCell(
                              label: 'STUDENT ID',
                              icon: Icons.badge_outlined,
                              value: student.publicId,
                            ),
                          ),
                        if (student.publicId.isNotEmpty &&
                            student.localStudentCode.isNotEmpty)
                          const SizedBox(width: AppSpacing.s3),
                        if (student.localStudentCode.isNotEmpty)
                          Expanded(
                            child: _StudentInfoCell(
                              label: 'ROLL CODE',
                              icon: Icons.tag_outlined,
                              value: student.localStudentCode,
                            ),
                          ),
                      ],
                    ),
                  ],
                  const SizedBox(height: AppSpacing.s3),
                  Wrap(
                    alignment: WrapAlignment.end,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      const Icon(
                        Icons.open_in_new_rounded,
                        size: 13,
                        color: AppColors.primary,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        'View Full Profile',
                        style: AppTypography.caption.copyWith(
                          color: AppColors.primary,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  String? _programmeLabel(StudentDto student) {
    return null;
  }

  String _scopeColumnLabel(StudentDto student) {
    final tracks = student.enrollments.map((e) => e.trackType).toSet();
    if (tracks.contains('madrasa') && tracks.contains('school')) return 'TRACK';
    if (tracks.contains('school')) return 'CLASS';
    return 'DARJA';
  }

  String _darjaOrClassLabel(StudentDto student) {
    return '';
  }

  String _contactPhone(StudentDto student) {
    final phone = student.contactPhone.trim().isNotEmpty
        ? student.contactPhone.trim()
        : student.guardianPhone.trim();
    return phone.isEmpty ? 'Not set' : phone;
  }
}

class _StudentInfoCell extends StatelessWidget {
  const _StudentInfoCell({
    required this.label,
    required this.icon,
    required this.value,
  });

  final String label;
  final IconData icon;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: AppTypography.caption.copyWith(
            color: AppColors.textTertiary,
            fontWeight: FontWeight.w600,
            letterSpacing: 0.4,
          ),
        ),
        const SizedBox(height: AppSpacing.s1),
        Row(
          children: [
            Icon(icon, size: 14, color: AppColors.textTertiary),
            const SizedBox(width: AppSpacing.s1),
            Expanded(
              child: Text(
                value,
                style: AppTypography.bodySmall.copyWith(
                  color: AppColors.textPrimary,
                  fontWeight: FontWeight.w500,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _FilterChip extends StatelessWidget {
  const _FilterChip({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return AppSelectionChip(
      compact: true,
      label: label,
      selected: selected,
      onSelected: onTap,
    );
  }
}

String _titleCase(String value) {
  if (value.isEmpty) return value;
  final words = value.split('_');
  return words
      .map((w) => w.isEmpty ? w : '${w[0].toUpperCase()}${w.substring(1)}')
      .join(' ');
}

BadgeType _statusBadge(String status) => switch (status) {
  'active' || 'open' || 'accepted' => BadgeType.success,
  'inactive' || 'closed' || 'expired' => BadgeType.inactive,
  'withdrawn' => BadgeType.error,
  'graduated' => BadgeType.info,
  'rejected' || 'removed' => BadgeType.error,
  'draft' => BadgeType.draft,
  _ => BadgeType.warning,
};
