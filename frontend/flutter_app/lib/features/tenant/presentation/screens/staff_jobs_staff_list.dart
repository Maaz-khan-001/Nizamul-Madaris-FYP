part of 'staff_jobs_screen.dart';

class StaffListScreen extends ConsumerStatefulWidget {
  const StaffListScreen({super.key});

  @override
  ConsumerState<StaffListScreen> createState() => _StaffListScreenState();
}

class _StaffListScreenState extends ConsumerState<StaffListScreen> {
  final _search = TextEditingController();
  final _filterScroll = ScrollController();
  final _filterPanelScroll = ScrollController();
  final _cardsScroll = ScrollController();
  Timer? _searchDebounce;
  String? _status;
  String? _track;
  String? _staffType;
  String? _programmeId;
  String? _darjaId;
  String? _schoolClassId;

  bool _filterExpanded = true;

  bool? _globalExpand;

  @override
  void dispose() {
    _searchDebounce?.cancel();
    _search.dispose();
    _filterScroll.dispose();
    _filterPanelScroll.dispose();
    _cardsScroll.dispose();
    super.dispose();
  }

  void _toggleFilterPanel() {}

  void _toggleGlobalExpand() {
    setState(() {
      _globalExpand = (_globalExpand ?? true) ? false : true;
    });
  }

  Future<void> _apply() async {}

  Future<void> _setStatus(String? status) async {
    setState(() => _status = status);
    await _apply();
  }

  Future<void> _setTrack(String? track) async {}

  Future<void> _setMadrasaScope(String? value) async {}

  Future<void> _setSchoolClass(String? value) async {
    setState(() => _schoolClassId = value);
    await _apply();
  }

  Future<void> _setStaffType(String? type) async {
    setState(() => _staffType = _staffType == type ? null : type);
    await _apply();
  }

  bool get _hasFilters {
    return false;
  }

  void _onSearchChanged(String value) {
    setState(() {});
    _searchDebounce?.cancel();
    _searchDebounce = Timer(const Duration(milliseconds: 400), _apply);
  }

  Future<void> _clearFilters() async {}

  @override
  Widget build(BuildContext context) {
    final rbac = ref.watch(rbacProvider);
    final staffAsync = ref.watch(staffListProvider);
    final profile = ref.watch(tenantProfileProvider).asData?.value;
    final isHybrid = profile?.isHybrid ?? rbac.isHybridTenant;
    final writeLocked = profile?.isTenantWriteLocked ?? false;
    final refs = ref.watch(registrationReferenceDataProvider).asData?.value;
    final schoolClasses =
        ref.watch(schoolClassListProvider).asData?.value ??
        const <SchoolClassDto>[];

    if (!rbac.canViewStaffAndJobs) {
      return const AppErrorState(
        title: 'Staff unavailable',
        subtitle: 'Your tenant role does not include staff access.',
      );
    }

    final staffData = staffAsync.asData?.value;
    final filtered = staffData != null
        ? _filtered(staffData.items)
        : <StaffAppointmentDto>[];
    final hasItems = filtered.isNotEmpty;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        TenantSubpageHeader(
          fallbackRoute: Routes.tenantDashboard,
          titleEn: 'Teaching Staff',
          titleUr: '\u0627\u0633\u0627\u062a\u0630\u06c1',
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
                _StaffListHeader(
                  canAdd: rbac.canManageStaffAndJobs && !writeLocked,
                  onAdd: () => context.go(Routes.tenantStaffCreate),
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
              ],
            ),
          ),
        ),
        ConstrainedBox(
          constraints: BoxConstraints(
            maxHeight: MediaQuery.of(context).size.height * 0.45,
          ),
          child: SingleChildScrollView(
            controller: _filterPanelScroll,
            child: ColoredBox(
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
                    AppCollapsibleFilterPanel(
                      expanded: _filterExpanded,
                      onToggle: _toggleFilterPanel,
                      hasFilters: _hasFilters,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          _StaffSearchField(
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
                          Scrollbar(
                            controller: _filterScroll,
                            thumbVisibility: true,
                            trackVisibility: true,
                            scrollbarOrientation: ScrollbarOrientation.bottom,
                            child: Padding(
                              padding: const EdgeInsets.only(
                                bottom: AppSpacing.s3,
                              ),
                              child: SingleChildScrollView(
                                controller: _filterScroll,
                                scrollDirection: Axis.horizontal,
                                child: Row(
                                  children: [
                                    _FilterChip(
                                      label: 'All',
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
                                    if (isHybrid) ...[
                                      const SizedBox(width: AppSpacing.s2),
                                      _FilterChip(
                                        label: 'Madrasa',
                                        selected: _track == 'madrasa',
                                        onTap: () => _setTrack('madrasa'),
                                      ),
                                      const SizedBox(width: AppSpacing.s2),
                                      _FilterChip(
                                        label: 'School',
                                        selected: _track == 'school',
                                        onTap: () => _setTrack('school'),
                                      ),
                                    ],
                                    const SizedBox(width: AppSpacing.s2),
                                    _FilterChip(
                                      label: 'Platform-Verified',
                                      selected: _staffType == 'platform',
                                      onTap: () => _setStaffType(
                                        _staffType == 'platform'
                                            ? null
                                            : 'platform',
                                      ),
                                    ),
                                    const SizedBox(width: AppSpacing.s2),
                                    _FilterChip(
                                      label: 'External',
                                      selected: _staffType == 'external',
                                      onTap: () => _setStaffType(
                                        _staffType == 'external'
                                            ? null
                                            : 'external',
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                          if ((!isHybrid || _track == 'madrasa') &&
                              refs != null) ...[
                            const SizedBox(height: AppSpacing.s3),
                            DropdownButtonFormField<String>(
                              initialValue: _programmeId != null
                                  ? 'programme:$_programmeId'
                                  : (_darjaId != null
                                        ? 'darja:$_darjaId'
                                        : null),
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
                                ...refs.programmes.map(
                                  (programme) => DropdownMenuItem(
                                    value: 'programme:${programme.id}',
                                    child: Text(programme.name),
                                  ),
                                ),
                                ...refs.darjaLevels.map(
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
                              initialValue: _schoolClassId,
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
                                ...schoolClasses.map(
                                  (schoolClass) => DropdownMenuItem(
                                    value: schoolClass.id,
                                    child: Text(schoolClass.displayName),
                                  ),
                                ),
                              ],
                              onChanged: _setSchoolClass,
                            ),
                          ],
                        ],
                      ),
                    ),
                    if (hasItems) ...[
                      const SizedBox(height: AppSpacing.s3),
                      _StaffSummaryBar(
                        items: filtered,
                        isHybrid: isHybrid,
                        globalExpand: _globalExpand,
                        onToggleGlobal: _toggleGlobalExpand,
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ),
        ),
        Expanded(
          child: ColoredBox(
            color: AppColors.surfaceCanvas,
            child: RefreshIndicator(
              onRefresh: () => ref.read(staffListProvider.notifier).refresh(),
              child: staffAsync.when(
                loading: () => ListView(
                  padding: const EdgeInsets.fromLTRB(
                    AppSpacing.s4,
                    AppSpacing.s3,
                    AppSpacing.s4,
                    AppSpacing.s3,
                  ),
                  children: List.generate(
                    6,
                    (_) => const Padding(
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
                    AppSpacing.s3,
                  ),
                  children: [
                    AppErrorState(
                      title: 'Could not load staff',
                      subtitle: Module2Feedback.load(e, record: 'staff'),
                      onRetry: () =>
                          ref.read(staffListProvider.notifier).refresh(),
                    ),
                  ],
                ),
                data: (page) {
                  final items = _filtered(page.items);
                  if (items.isEmpty) {
                    return ListView(
                      padding: const EdgeInsets.fromLTRB(
                        AppSpacing.s4,
                        AppSpacing.s3,
                        AppSpacing.s4,
                        AppSpacing.s3,
                      ),
                      children: [
                        AppEmptyState(
                          title: _hasFilters
                              ? 'No Staff Found'
                              : 'No Staff Records Yet',
                          subtitle: _hasFilters
                              ? 'Try adjusting search or filters.'
                              : 'Add staff manually or accept a teacher application.',
                          icon: Icons.badge_outlined,
                          actionLabel:
                              rbac.canManageStaffAndJobs && !writeLocked
                              ? 'Add Staff'
                              : null,
                          onAction: rbac.canManageStaffAndJobs && !writeLocked
                              ? () => context.go(Routes.tenantStaffCreate)
                              : null,
                        ),
                      ],
                    );
                  }
                  return ListView(
                    controller: _cardsScroll,
                    physics: const AlwaysScrollableScrollPhysics(),
                    padding: const EdgeInsets.fromLTRB(
                      AppSpacing.s4,
                      AppSpacing.s3,
                      AppSpacing.s4,
                      AppSpacing.s3,
                    ),
                    children: [
                      ...items.map(
                        (staff) => Padding(
                          padding: const EdgeInsets.only(bottom: AppSpacing.s3),
                          child: _StaffRecordCard(
                            key: ValueKey(staff.id),
                            staff: staff,
                            globalExpand: _globalExpand,
                            onTap: () => context.go(
                              Routes.tenantStaffDetail(staff.id),
                              extra: staff,
                            ),
                          ),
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

  List<StaffAppointmentDto> _filtered(List<StaffAppointmentDto> items) => items;
}

class _StaffSummaryBar extends StatelessWidget {
  const _StaffSummaryBar({
    required this.items,
    required this.isHybrid,
    required this.globalExpand,
    required this.onToggleGlobal,
  });

  final List<StaffAppointmentDto> items;
  final bool isHybrid;
  final bool? globalExpand;
  final VoidCallback onToggleGlobal;

  @override
  Widget build(BuildContext context) {
    final active = items.where((s) => s.status == 'active').length;
    final inactive = items.where((s) => s.status == 'inactive').length;
    final madrasa = isHybrid
        ? items.where((s) => s.assignedTrack == 'madrasa').length
        : 0;
    final school = isHybrid
        ? items.where((s) => s.assignedTrack == 'school').length
        : 0;
    final both = isHybrid
        ? items.where((s) => s.assignedTrack == 'both').length
        : 0;

    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.s3,
        vertical: AppSpacing.s2,
      ),
      decoration: BoxDecoration(
        color: AppColors.primarySubtle,
        borderRadius: BorderRadius.circular(AppRadius.md),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Wrap(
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
                      text: '${items.length}',
                      style: AppTypography.bodySmall.copyWith(
                        fontWeight: FontWeight.w700,
                        color: AppColors.textPrimary,
                      ),
                    ),
                  ],
                ),
              ),
              Text(
                '$active Active  $inactive Inactive',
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
          if (isHybrid) ...[
            const SizedBox(height: AppSpacing.s1),
            Text(
              'Madrasa: $madrasa \u00b7 School: $school \u00b7 Both: $both',
              style: AppTypography.caption.copyWith(
                color: AppColors.textTertiary,
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _StaffListHeader extends StatelessWidget {
  const _StaffListHeader({required this.canAdd, required this.onAdd});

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
          child: Wrap(
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: AppSpacing.s3,
            runSpacing: AppSpacing.s2,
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
              Text(
                'Add Staff',
                style: AppTypography.h5.copyWith(color: AppColors.textPrimary),
              ),
              Text(
                '\u{0646}\u{06cc}\u{0627} \u{0627}\u{0633}\u{062a}\u{0627}\u{062f} \u{0634}\u{0627}\u{0645}\u{0644} \u{06a9}\u{0631}\u{06cc}\u{06ba}',
                style: AppTypography.urduBody.copyWith(
                  color: AppColors.textSecondary,
                ),
                textDirection: TextDirection.rtl,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _StaffSearchField extends StatelessWidget {
  const _StaffSearchField({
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
        hintText: 'Search by teacher name, subject, or maslak',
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

class _StaffRecordCard extends StatelessWidget {
  const _StaffRecordCard({
    super.key,
    required this.staff,
    required this.onTap,
    this.globalExpand,
  });

  final StaffAppointmentDto staff;
  final VoidCallback onTap;
  final bool? globalExpand;

  @override
  Widget build(BuildContext context) {
    final statusType = _statusBadge(staff.status);
    final teacher = staff.teacherProfileSummary;
    final trackLabel = '${_titleCase(staff.assignedTrack)} Track';
    final subjectsLabel = staff.assignedSubjectIds.isEmpty
        ? 'Not assigned'
        : '${staff.assignedSubjectIds.length} assigned';
    final scopeLabel = _scopeLabel(staff);
    final scopeValue = _scopeValue(staff);
    final maslakLabel =
        (staff.maslakName ?? teacher?.maslakName ?? '').trim().isEmpty
        ? 'Not set'
        : (staff.maslakName ?? teacher!.maslakName!).trim();
    final locationLabel = (staff.locationLabel ?? teacher?.locationLabel ?? '')
        .trim();
    final urduName = staff.displayNameUrdu.trim().isNotEmpty
        ? staff.displayNameUrdu.trim()
        : _staffUrduName(
            displayName: staff.displayName,
            teacherFullName: teacher?.fullName,
          );

    return TenantRecordCard(
      name: staff.displayName,
      urduName: urduName,
      photoUrl: staff.photoUrl,
      statusColor: _accentFor(statusType),
      globalExpand: globalExpand,
      onTapCard: onTap,
      actions: [
        IconButton.filledTonal(
          onPressed: onTap,
          tooltip: 'View staff detail',
          icon: const Icon(Icons.open_in_new_rounded, size: 16),
          style: IconButton.styleFrom(
            backgroundColor: AppColors.primarySubtle,
            foregroundColor: AppColors.primary,
          ),
          visualDensity: VisualDensity.compact,
        ),
      ],
      expandedBody: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.s4,
            0,
            AppSpacing.s4,
            AppSpacing.s3,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Divider(height: 1, color: AppColors.borderDefault),
              const SizedBox(height: AppSpacing.s2),
              Wrap(
                spacing: AppSpacing.s2,
                runSpacing: AppSpacing.s2,
                children: [
                  AppStatusBadge(
                    label: _titleCase(staff.status),
                    type: statusType,
                  ),
                  if (staff.isPlatformLinked) const AppVerifiedBadge(),
                  if (!staff.isPlatformLinked)
                    const AppStatusBadge(
                      label: 'External/Unverified',
                      type: BadgeType.warning,
                    ),
                ],
              ),
              if (locationLabel.isNotEmpty) ...[
                const SizedBox(height: AppSpacing.s2),
                Row(
                  children: [
                    const Icon(
                      Icons.location_on_outlined,
                      size: 14,
                      color: AppColors.primary,
                    ),
                    const SizedBox(width: AppSpacing.s1),
                    Expanded(
                      child: Text(
                        locationLabel,
                        style: AppTypography.caption.copyWith(
                          color: AppColors.textSecondary,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
              ],
              const SizedBox(height: AppSpacing.s3),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: _StaffInfoCell(
                      label: 'TRACK',
                      icon: Icons.layers_outlined,
                      value: trackLabel,
                    ),
                  ),
                  const SizedBox(width: AppSpacing.s3),
                  Expanded(
                    child: _StaffInfoCell(
                      label: 'SUBJECTS',
                      icon: Icons.menu_book_outlined,
                      value: subjectsLabel,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.s3),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: _StaffInfoCell(
                      label: scopeLabel,
                      icon: Icons.school_outlined,
                      value: scopeValue,
                    ),
                  ),
                  const SizedBox(width: AppSpacing.s3),
                  Expanded(
                    child: _StaffInfoCell(
                      label: 'MASLAK',
                      icon: Icons.account_balance_outlined,
                      value: maslakLabel,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.s3),
              const Divider(height: 1, color: AppColors.borderDefault),
              const SizedBox(height: AppSpacing.s2),
              Row(
                children: [
                  Icon(
                    staff.publicVisibility
                        ? Icons.public
                        : Icons.public_off_outlined,
                    size: 16,
                    color: AppColors.primary,
                  ),
                  const SizedBox(width: AppSpacing.s1),
                  Expanded(
                    child: Text(
                      'Public Visibility: ${staff.publicVisibility ? 'ON' : 'OFF'}',
                      style: AppTypography.caption.copyWith(
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ),
                  Flexible(
                    child: Text(
                      'Tap to view',
                      style: AppTypography.caption.copyWith(
                        color: AppColors.textTertiary,
                        fontStyle: FontStyle.italic,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  String _scopeLabel(StaffAppointmentDto staff) {
    final hasDarja = staff.assignedDarjaIds.isNotEmpty;
    final hasClass = staff.assignedClassIds.isNotEmpty;
    if (hasDarja && hasClass) return 'SCOPE';
    if (hasClass || staff.assignedTrack == 'school') return 'CLASSES';
    return 'DARJAAT';
  }

  String _scopeValue(StaffAppointmentDto staff) {
    return '';
  }

  Color _accentFor(BadgeType type) => switch (type) {
    BadgeType.success => AppColors.success,
    BadgeType.warning => AppColors.warning,
    BadgeType.error => AppColors.error,
    BadgeType.info => AppColors.info,
    _ => AppColors.borderDefault,
  };
}

class _StaffInfoCell extends StatelessWidget {
  const _StaffInfoCell({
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
        Row(
          children: [
            Icon(icon, size: 14, color: AppColors.primary),
            const SizedBox(width: AppSpacing.s1),
            Expanded(
              child: Text(
                label,
                style: AppTypography.caption.copyWith(
                  color: AppColors.textTertiary,
                  fontWeight: FontWeight.w600,
                  letterSpacing: 0.4,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.s1),
        Text(
          value,
          style: AppTypography.bodySmall.copyWith(
            color: AppColors.textPrimary,
            fontWeight: FontWeight.w500,
          ),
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

  final bool selected;
  final String label;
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
