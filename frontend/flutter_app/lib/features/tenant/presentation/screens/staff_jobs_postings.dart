part of 'staff_jobs_screen.dart';

class JobPostingsScreen extends ConsumerStatefulWidget {
  const JobPostingsScreen({super.key});

  @override
  ConsumerState<JobPostingsScreen> createState() => _JobPostingsScreenState();
}

class _JobPostingsScreenState extends ConsumerState<JobPostingsScreen> {
  String? _status;
  String? _track;

  Future<void> _apply() async {
    await ref
        .read(jobPostingListProvider.notifier)
        .setFilters(status: _status, track: _track);
  }

  Future<void> _setStatus(String? status) async {
    setState(() => _status = status);
    await _apply();
  }

  Future<void> _setTrack(String? track) async {
    setState(() => _track = _track == track ? null : track);
    await _apply();
  }

  bool get _hasFilters => _status != null || _track != null;

  Future<void> _clearFilters() async {
    setState(() {
      _status = null;
      _track = null;
    });
    await _apply();
  }

  Future<void> _deleteJob(JobPostingDto job) async {}

  @override
  Widget build(BuildContext context) {
    final rbac = ref.watch(rbacProvider);
    final jobsAsync = ref.watch(jobPostingListProvider);
    final refsAsync = ref.watch(registrationReferenceDataProvider);
    final profile = ref.watch(tenantProfileProvider).asData?.value;
    final isHybrid = profile?.isHybrid ?? rbac.isHybridTenant;
    final writeLocked = profile?.isTenantWriteLocked ?? false;

    if (!rbac.canViewStaffAndJobs) {
      return const AppErrorState(
        title: 'Job postings unavailable',
        subtitle: 'Your tenant role does not include job posting access.',
      );
    }

    Future<void> onRefresh() =>
        ref.read(jobPostingListProvider.notifier).refresh();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const TenantSubpageHeader(
          fallbackRoute: Routes.tenantDashboard,
          titleEn: 'Job Postings',
          titleUr: 'ملازمت کے اعلانات',
        ),
        Expanded(
          child: ColoredBox(
            color: AppColors.surfaceCanvas,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(
                    AppSpacing.s4,
                    AppSpacing.s3,
                    AppSpacing.s4,
                    0,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      if (writeLocked) ...[
                        const SizedBox(height: AppSpacing.s2),
                        Text(
                          'Write actions are locked due to subscription status.',
                          style: AppTypography.bodySmall.copyWith(
                            color: AppColors.warning,
                          ),
                        ),
                      ],
                      if (rbac.canManageStaffAndJobs) ...[
                        const SizedBox(height: AppSpacing.s4),
                        AppPrimaryButton(
                          isSmall: true,
                          label: 'Create Posting',
                          icon: const Icon(Icons.add_rounded, size: 18),
                          onPressed: writeLocked
                              ? null
                              : () => context.go(Routes.tenantJobCreate),
                        ),
                        const SizedBox(height: AppSpacing.s2),
                        AppOutlineButton(
                          isSmall: true,
                          primary: true,
                          label: 'Applications',
                          icon: const Icon(Icons.inbox_outlined, size: 18),
                          onPressed: () =>
                              context.go(Routes.tenantReceivedApplications),
                        ),
                      ],
                      const SizedBox(height: AppSpacing.s4),
                      AppCard(
                        padding: const EdgeInsets.all(AppSpacing.s4),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            SingleChildScrollView(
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
                                    selected: _status == 'open',
                                    onTap: () => _setStatus('open'),
                                  ),
                                  const SizedBox(width: AppSpacing.s2),
                                  _FilterChip(
                                    label: 'Draft',
                                    selected: _status == 'draft',
                                    onTap: () => _setStatus('draft'),
                                  ),
                                  const SizedBox(width: AppSpacing.s2),
                                  _FilterChip(
                                    label: 'Closed',
                                    selected: _status == 'closed',
                                    onTap: () => _setStatus('closed'),
                                  ),
                                  const SizedBox(width: AppSpacing.s2),
                                  _FilterChip(
                                    label: 'Expired',
                                    selected: _status == 'expired',
                                    onTap: () => _setStatus('expired'),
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
                                ],
                              ),
                            ),
                            if (_hasFilters) ...[
                              const SizedBox(height: AppSpacing.s3),
                              Align(
                                alignment: Alignment.centerLeft,
                                child: AppTextButton(
                                  label: 'Clear All',
                                  urduLabel: 'صاف کریں',
                                  onPressed: _clearFilters,
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
                      const SizedBox(height: AppSpacing.s4),
                      Text(
                        'Posted Jobs',
                        style: AppTypography.h6.copyWith(
                          color: AppColors.textPrimary,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: AppSpacing.s2),
                      const Divider(
                        color: AppColors.borderStrong,
                        thickness: 1.5,
                        height: 1.5,
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: AppSpacing.s1),
                Expanded(
                  child: refsAsync.when(
                    loading: () =>
                        const Center(child: CircularProgressIndicator()),
                    error: (e, _) => AppErrorState(
                      title: 'Reference data unavailable',
                      subtitle: Module2Feedback.load(e, record: 'job postings'),
                      onRetry: onRefresh,
                    ),
                    data: (refs) => RefreshIndicator(
                      onRefresh: onRefresh,
                      child: jobsAsync.when(
                        loading: () => ListView(
                          physics: const AlwaysScrollableScrollPhysics(),
                          padding: const EdgeInsets.symmetric(
                            horizontal: AppSpacing.s4,
                          ),
                          children: List.generate(
                            3,
                            (_) => const Padding(
                              padding: EdgeInsets.only(bottom: AppSpacing.s3),
                              child: AppSkeletonCard(),
                            ),
                          ),
                        ),
                        error: (e, _) => ListView(
                          physics: const AlwaysScrollableScrollPhysics(),
                          children: [
                            AppErrorState(
                              title: 'Could not load postings',
                              subtitle: Module2Feedback.load(
                                e,
                                record: 'job postings',
                              ),
                              onRetry: onRefresh,
                            ),
                          ],
                        ),
                        data: (page) {
                          if (page.items.isEmpty) {
                            return ListView(
                              physics: const AlwaysScrollableScrollPhysics(),
                              padding: const EdgeInsets.symmetric(
                                horizontal: AppSpacing.s4,
                              ),
                              children: [
                                AppEmptyState(
                                  title: 'No Job Postings Yet',
                                  subtitle:
                                      'Create a posting to receive teacher applications.',
                                  icon: Icons.work_outline,
                                  actionLabel:
                                      rbac.canManageStaffAndJobs && !writeLocked
                                      ? 'Create Posting'
                                      : null,
                                  onAction:
                                      rbac.canManageStaffAndJobs && !writeLocked
                                      ? () => context.go(Routes.tenantJobCreate)
                                      : null,
                                ),
                              ],
                            );
                          }
                          return ListView(
                            physics: const AlwaysScrollableScrollPhysics(),
                            children: [
                              _JobPostingsSlider(
                                jobs: page.items,
                                refs: refs,
                                canManage:
                                    rbac.canManageStaffAndJobs && !writeLocked,
                                onEdit: (job) => context.go(
                                  Routes.tenantJobDetail(job.id),
                                  extra: job,
                                ),
                                onDelete: _deleteJob,
                              ),
                              const SizedBox(height: AppSpacing.s8),
                            ],
                          );
                        },
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _JobPostingsSlider extends StatelessWidget {
  const _JobPostingsSlider({
    required this.jobs,
    required this.refs,
    required this.canManage,
    required this.onEdit,
    required this.onDelete,
  });

  final List<JobPostingDto> jobs;
  final RegistrationReferenceData refs;
  final bool canManage;
  final ValueChanged<JobPostingDto> onEdit;
  final Future<void> Function(JobPostingDto) onDelete;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.s4),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (final job in jobs)
            Padding(
              padding: const EdgeInsets.only(bottom: AppSpacing.s3),
              child: _JobPostingCard(
                job: job,
                refs: refs,
                canManage: canManage,
                onEdit: () => onEdit(job),
                onDelete: () => onDelete(job),
              ),
            ),
        ],
      ),
    );
  }
}

class _JobPostingCard extends StatelessWidget {
  const _JobPostingCard({
    required this.job,
    required this.refs,
    required this.canManage,
    required this.onEdit,
    required this.onDelete,
  });

  final JobPostingDto job;
  final RegistrationReferenceData refs;
  final bool canManage;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final statusType = _statusBadge(job.status);
    final subjectNames = job.subjectRequirements.isNotEmpty
        ? job.subjectRequirements
        : _resolveSubjectNames(job.subjectIds, refs.subjects);
    final maslakName = _resolveMaslakName(job.maslakPreference, refs.maslak);
    final locationLabel = _resolveLocationLabel(job.location, refs.locations);

    return Material(
      color: AppColors.surfaceDefault,
      elevation: 0,
      shadowColor: const Color(0x14161B1A),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppRadius.xl),
        side: const BorderSide(color: AppColors.borderStrong, width: 1.5),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onEdit,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Container(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.s4,
                vertical: AppSpacing.s2,
              ),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.centerLeft,
                  end: Alignment.centerRight,
                  colors: [
                    _accentFor(statusType).withValues(alpha: 0.14),
                    AppColors.surfaceDefault,
                  ],
                ),
                border: const Border(
                  bottom: BorderSide(color: AppColors.borderDefault),
                ),
              ),
              child: Wrap(
                alignment: WrapAlignment.spaceBetween,
                crossAxisAlignment: WrapCrossAlignment.center,
                spacing: AppSpacing.s2,
                runSpacing: AppSpacing.s2,
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.s2,
                      vertical: AppSpacing.s1,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.primarySubtle,
                      borderRadius: BorderRadius.circular(AppRadius.pill),
                      border: Border.all(color: AppColors.primarySubtleBorder),
                    ),
                    child: Text(
                      '${_titleCase(job.trackType)} Track',
                      style: AppTypography.caption.copyWith(
                        color: AppColors.primary,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  AppStatusBadge(
                    label: _titleCase(job.status),
                    type: statusType,
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(AppSpacing.s4),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    job.displayTitle,
                    style: AppTypography.bodyLarge.copyWith(
                      color: AppColors.textPrimary,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  if (subjectNames.isNotEmpty) ...[
                    const SizedBox(height: AppSpacing.s2),
                    Wrap(
                      spacing: AppSpacing.s2,
                      runSpacing: AppSpacing.s2,
                      children: subjectNames
                          .map(
                            (name) => Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: AppSpacing.s3,
                                vertical: AppSpacing.s1,
                              ),
                              decoration: BoxDecoration(
                                color: AppColors.infoSubtle,
                                borderRadius: BorderRadius.circular(
                                  AppRadius.pill,
                                ),
                                border: Border.all(
                                  color: AppColors.borderDefault,
                                ),
                              ),
                              child: Text(
                                name,
                                style: AppTypography.caption.copyWith(
                                  color: AppColors.info,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                          )
                          .toList(),
                    ),
                  ],
                  const SizedBox(height: AppSpacing.s3),
                  Row(
                    children: [
                      Expanded(
                        child: _JobMetaInline(
                          icon: Icons.people_outline_rounded,
                          label: 'Vacancies',
                          value: '${job.vacancies}',
                        ),
                      ),
                      const SizedBox(width: AppSpacing.s3),
                      Expanded(
                        child: _JobMetaInline(
                          icon: Icons.inbox_outlined,
                          label: 'Applications',
                          value: '${job.applicationCount}',
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.s2),
                  _JobMetaTile(
                    icon: Icons.event_outlined,
                    label: 'Deadline',
                    value: AppDateFormatter.formatDate(job.deadline),
                  ),
                  if (maslakName != null || locationLabel != null) ...[
                    const SizedBox(height: AppSpacing.s2),
                    _JobMetaTile(
                      icon: Icons.place_outlined,
                      label: 'Preference',
                      value: [?maslakName, ?locationLabel].join(' · '),
                    ),
                  ],
                  if (canManage) ...[
                    const SizedBox(height: AppSpacing.s3),
                    const Divider(color: AppColors.borderDefault, height: 1),
                    const SizedBox(height: AppSpacing.s3),
                    AppOutlineButton(
                      label: 'Edit Post',
                      isSmall: true,
                      primary: true,
                      onPressed: () =>
                          context.go(Routes.tenantJobEdit(job.id), extra: job),
                    ),
                    const SizedBox(height: AppSpacing.s2),
                    SizedBox(
                      height: AppDimensions.buttonHeightSmall,
                      child: OutlinedButton.icon(
                        onPressed: onDelete,
                        style: OutlinedButton.styleFrom(
                          foregroundColor: AppColors.error,
                          side: const BorderSide(
                            color: AppColors.error,
                            width: 1.5,
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(AppRadius.lg),
                          ),
                        ),
                        icon: const Icon(
                          Icons.delete_outline,
                          size: 18,
                          color: AppColors.error,
                        ),
                        label: Text(
                          'Delete',
                          style: AppTypography.buttonText.copyWith(
                            color: AppColors.error,
                          ),
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Color _accentFor(BadgeType type) => switch (type) {
    BadgeType.success => AppColors.success,
    BadgeType.warning => AppColors.warning,
    BadgeType.error => AppColors.error,
    BadgeType.info => AppColors.info,
    _ => AppColors.borderDefault,
  };
}

class _JobMetaInline extends StatelessWidget {
  const _JobMetaInline({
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
      children: [
        Icon(icon, size: 16, color: AppColors.primary),
        const SizedBox(width: AppSpacing.s1),
        Flexible(
          child: Text(
            '$label: $value',
            style: AppTypography.caption.copyWith(
              color: AppColors.textPrimary,
              fontWeight: FontWeight.w500,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ],
    );
  }
}

class _JobMetaTile extends StatelessWidget {
  const _JobMetaTile({
    required this.icon,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final labelWidget = Text(
      '$label: ',
      style: AppTypography.caption.copyWith(
        color: AppColors.textSecondary,
        fontWeight: FontWeight.w600,
      ),
    );
    final valueWidget = Text(
      value,
      style: AppTypography.bodySmall.copyWith(
        color: AppColors.textPrimary,
        fontWeight: FontWeight.w500,
      ),
    );
    if (MediaQuery.textScalerOf(context).scale(14) > 21) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 18, color: AppColors.primary),
          labelWidget,
          valueWidget,
        ],
      );
    }
    return Row(
      children: [
        Icon(icon, size: 18, color: AppColors.primary),
        const SizedBox(width: AppSpacing.s2),
        labelWidget,
        Expanded(child: valueWidget),
      ],
    );
  }
}

List<String> _resolveSubjectNames(
  List<String> ids,
  List<ReferenceItemDto> subjects,
) {
  return [];
}

String? _resolveMaslakName(String? raw, List<ReferenceItemDto> maslak) {
  return null;
}

String? _resolveLocationLabel(
  String? raw,
  List<LocationReferenceDto> locations,
) {
  return null;
}

class JobPostingViewScreen extends ConsumerWidget {
  const JobPostingViewScreen({
    super.key,
    required this.postingId,
    this.initial,
  });

  final String postingId;
  final JobPostingDto? initial;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final detail = initial == null
        ? ref.watch(jobPostingDetailProvider(postingId))
        : AsyncValue.data(initial!);
    final refsAsync = ref.watch(registrationReferenceDataProvider);
    final canManage = ref.watch(rbacProvider).canManageStaffAndJobs;
    return detail.when(
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (error, _) => AppErrorState(
        title: 'Could not load posting',
        subtitle: Module2Feedback.load(error, record: 'job posting'),
        onRetry: () => ref.invalidate(jobPostingDetailProvider(postingId)),
      ),
      data: (job) => refsAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, _) => AppErrorState(
          title: 'Reference data unavailable',
          subtitle: Module2Feedback.load(error, record: 'reference data'),
        ),
        data: (refs) {
          final subjects = job.subjectRequirements.isNotEmpty
              ? job.subjectRequirements
              : _resolveSubjectNames(job.subjectIds, refs.subjects);
          final maslak = _resolveMaslakName(job.maslakPreference, refs.maslak);
          final city = _resolveLocationLabel(job.location, refs.locations);
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              TenantSubpageHeader(
                fallbackRoute: Routes.tenantJobs,
                titleEn: 'Job Posting Details',
                titleUr: 'ملازمت کے اشتہار کی تفصیل',
              ),
              Expanded(
                child: TenantScrollBody(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      _StaffEditorSectionCard(
                        icon: Icons.work_outline_rounded,
                        titleEn: 'POSITION OVERVIEW',
                        titleUr: 'عہدے کا خلاصہ',
                        children: [
                          _JobMetaTile(
                            icon: Icons.badge_outlined,
                            label: 'Position',
                            value: job.displayTitle,
                          ),
                          const SizedBox(height: AppSpacing.s2),
                          _JobMetaTile(
                            icon: Icons.swap_horiz_rounded,
                            label: 'Track',
                            value: '${_titleCase(job.trackType)} Track',
                          ),
                          const SizedBox(height: AppSpacing.s2),
                          _JobMetaTile(
                            icon: Icons.people_outline_rounded,
                            label: 'Vacancies',
                            value: '${job.vacancies}',
                          ),
                          const SizedBox(height: AppSpacing.s2),
                          _JobMetaTile(
                            icon: Icons.inbox_outlined,
                            label: 'Applications',
                            value: '${job.applicationCount}',
                          ),
                          const SizedBox(height: AppSpacing.s2),
                          _JobMetaTile(
                            icon: Icons.event_outlined,
                            label: 'Deadline',
                            value: AppDateFormatter.formatDate(job.deadline),
                          ),
                          const SizedBox(height: AppSpacing.s2),
                          _JobMetaTile(
                            icon: Icons.info_outline,
                            label: 'Status',
                            value: _titleCase(job.status),
                          ),
                        ],
                      ),
                      const SizedBox(height: AppSpacing.s4),
                      _StaffEditorSectionCard(
                        icon: Icons.school_outlined,
                        titleEn: 'SUBJECTS & PREFERENCES',
                        titleUr: 'مضامین اور ترجیحات',
                        children: [
                          _ReadOnlyDetail(
                            label: 'Subjects',
                            value: subjects.isEmpty
                                ? 'Not specified'
                                : subjects.join(', '),
                          ),
                          _ReadOnlyDetail(
                            label: 'Maslak preference',
                            value: maslak ?? 'Any maslak',
                          ),
                          _ReadOnlyDetail(
                            label: 'Preferred city',
                            value: city ?? 'Not specified',
                          ),
                          _ReadOnlyDetail(
                            label: 'Full address',
                            value: job.fullAddress.trim().isEmpty
                                ? 'Not specified'
                                : job.fullAddress,
                          ),
                        ],
                      ),
                      const SizedBox(height: AppSpacing.s4),
                      _StaffEditorSectionCard(
                        icon: Icons.description_outlined,
                        titleEn: 'REQUIREMENTS',
                        titleUr: 'ضروریات',
                        children: [
                          Text(
                            job.additionalRequirements.trim().isEmpty
                                ? 'No additional requirements.'
                                : job.additionalRequirements,
                            style: AppTypography.body,
                          ),
                        ],
                      ),
                      if (canManage) ...[
                        const SizedBox(height: AppSpacing.s4),
                        AppOutlineButton(
                          primary: true,
                          label: 'Edit Posting',
                          icon: const Icon(Icons.edit_outlined, size: 18),
                          onPressed: () => context.go(
                            Routes.tenantJobEdit(job.id),
                            extra: job,
                          ),
                        ),
                      ],
                      const SizedBox(height: AppSpacing.s8),
                    ],
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _ReadOnlyDetail extends StatelessWidget {
  const _ReadOnlyDetail({required this.label, required this.value});
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: AppSpacing.s3),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: AppTypography.caption.copyWith(color: AppColors.textSecondary),
        ),
        const SizedBox(height: AppSpacing.s1),
        Text(value, style: AppTypography.bodyLarge),
      ],
    ),
  );
}

class JobPostingEditorScreen extends ConsumerStatefulWidget {
  const JobPostingEditorScreen({super.key, this.postingId, this.initial});

  final String? postingId;
  final JobPostingDto? initial;

  @override
  ConsumerState<JobPostingEditorScreen> createState() =>
      _JobPostingEditorScreenState();
}

class _JobPostingEditorScreenState
    extends ConsumerState<JobPostingEditorScreen> {
  final _formKey = GlobalKey<FormState>();
  final _requirements = TextEditingController();
  final _fullAddress = TextEditingController();
  final _vacancies = TextEditingController(text: '1');
  final _subjectInput = TextEditingController();
  final _customPositionTitle = TextEditingController();
  String _trackType = 'madrasa';
  String _status = 'draft';
  String _positionType = 'subject_teacher';
  String? _maslakPreferenceId;
  String? _locationId;
  DateTime? _deadline;
  final List<String> _subjectRequirements = [];
  String? _positionError;
  bool _bound = false;
  bool _saving = false;

  static final _uuidPattern = RegExp(
    r'^[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}$',
    caseSensitive: false,
  );

  bool get _editing => widget.postingId != null;
  bool get _isSubjectTeacher => _positionType == 'subject_teacher';
  bool get _isOtherPosition => _positionType == 'other';

  @override
  void dispose() {
    _requirements.dispose();
    _fullAddress.dispose();
    _vacancies.dispose();
    _subjectInput.dispose();
    _customPositionTitle.dispose();
    super.dispose();
  }

  void _bind(JobPostingDto job, RegistrationReferenceData refs) {}

  void _addSubjectRequirement() {}

  String? _resolveReferenceId(String? raw, List<ReferenceItemDto> options) {
    return null;
  }

  String? _resolveLocationId(
    String? raw,
    List<LocationReferenceDto> locations,
  ) {
    return null;
  }

  LocationReferenceDto? _selectedLocation(
    List<LocationReferenceDto> locations,
  ) {
    if (_locationId == null) return null;
    for (final location in locations) {
      if (location.id == _locationId) return location;
    }
    return null;
  }

  Future<void> _save(RegistrationReferenceData refs) async {}

  @override
  Widget build(BuildContext context) {
    final rbac = ref.watch(rbacProvider);
    final refsAsync = ref.watch(registrationReferenceDataProvider);
    if (!rbac.canViewStaffAndJobs) {
      return const AppErrorState(
        title: 'Access denied',
        subtitle: 'Job postings are not available for this role.',
      );
    }
    final canEdit = rbac.canManageStaffAndJobs;
    if (widget.initial == null && widget.postingId != null) {
      final detail = ref.watch(jobPostingDetailProvider(widget.postingId!));
      return detail.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => AppErrorState(
          title: 'Could not load posting',
          subtitle: Module2Feedback.load(e, record: 'job posting'),
        ),
        data: (job) => refsAsync.when(
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (e, _) => AppErrorState(
            title: 'Reference data unavailable',
            subtitle: Module2Feedback.load(e, record: 'reference data'),
          ),
          data: (refs) =>
              _buildJobEditor(refs: refs, job: job, canEdit: canEdit),
        ),
      );
    }
    return refsAsync.when(
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (e, _) => AppErrorState(
        title: 'Reference data unavailable',
        subtitle: Module2Feedback.load(e, record: 'reference data'),
      ),
      data: (refs) =>
          _buildJobEditor(refs: refs, job: widget.initial, canEdit: canEdit),
    );
  }

  Widget _buildJobEditor({
    required RegistrationReferenceData refs,
    required JobPostingDto? job,
    required bool canEdit,
  }) {
    if (job != null) _bind(job, refs);
    final citiesByName = <String, LocationReferenceDto>{};
    for (final location in refs.locations) {
      final city = location.city?.trim() ?? '';
      if (city.isNotEmpty) citiesByName.putIfAbsent(city, () => location);
    }
    final sortedLocations = citiesByName.values.toList()
      ..sort((a, b) => (a.city ?? '').compareTo(b.city ?? ''));
    return Form(
      key: _formKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          TenantSubpageHeader(
            fallbackRoute: Routes.tenantJobs,
            titleEn: _editing ? 'Edit Job Posting' : 'Create Job Posting',
            titleUr: _editing
                ? '\u{0645}\u{0644}\u{0627}\u{0632}\u{0645}\u{062a} \u{06a9}\u{0627} \u{0627}\u{0634}\u{062a}\u{06c1}\u{0627}\u{0631} \u{0645}\u{06cc}\u{06ba} \u{062a}\u{0631}\u{0645}\u{06cc}\u{0645}'
                : '\u{0645}\u{0644}\u{0627}\u{0632}\u{0645}\u{062a} \u{06a9}\u{0627} \u{0627}\u{0634}\u{062a}\u{06c1}\u{0627}\u{0631} \u{0628}\u{0646}\u{0627}\u{0626}\u{06cc}\u{06ba}',
          ),
          Expanded(
            child: TenantScrollBody(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.s4,
                AppSpacing.s3,
                AppSpacing.s4,
                AppSpacing.s8,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (ref.watch(isHybridInstitutionProvider)) ...[
                    _StaffEditorSectionCard(
                      icon: Icons.work_outline_rounded,
                      titleEn: 'POSITION & TRACK',
                      titleUr:
                          '\u{0639}\u{0647}\u{062f}\u{06c1} \u{0627}\u{0648}\u{0631} \u{0679}\u{0631}\u{06cc}\u{06a9}',
                      children: [
                        AppDropdown<String>(
                          label: 'Track',
                          urduLabel: '\u{0679}\u{0631}\u{06cc}\u{06a9}',
                          value: _trackType,
                          leadingIcon: const Icon(Icons.swap_horiz_rounded),
                          items: const [
                            DropdownMenuItem(
                              value: 'madrasa',
                              child: Text('Madrasa Track'),
                            ),
                            DropdownMenuItem(
                              value: 'school',
                              child: Text('School Track'),
                            ),
                            DropdownMenuItem(
                              value: 'both',
                              child: Text('Both Tracks'),
                            ),
                          ],
                          validator: (v) => v == null || v.isEmpty
                              ? 'Track is required'
                              : null,
                          onChanged: canEdit
                              ? (v) =>
                                    setState(() => _trackType = v ?? 'madrasa')
                              : null,
                        ),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.s4),
                  ],
                  _StaffEditorSectionCard(
                    icon: Icons.school_outlined,
                    titleEn: 'POSITION, SUBJECTS & PREFERENCES',
                    titleUr:
                        '\u{0645}\u{0636}\u{0627}\u{0645}\u{06cc}\u{0646} \u{0627}\u{0648}\u{0631} \u{062a}\u{0631}\u{062c}\u{06cc}\u{062d}\u{0627}\u{062a}',
                    children: [
                      AppDropdown<String>(
                        label: 'Position Needed',
                        urduLabel: 'درکار عہدہ',
                        value: _positionType,
                        leadingIcon: const Icon(Icons.badge_outlined),
                        items: const [
                          DropdownMenuItem(
                            value: 'subject_teacher',
                            child: Text('Teaching · Subject Teacher'),
                          ),
                          DropdownMenuItem(
                            value: 'qari_hifz_instructor',
                            child: Text('Teaching · Qari / Hifz Instructor'),
                          ),
                          DropdownMenuItem(
                            value: 'nazra_instructor',
                            child: Text('Teaching · Nazra Instructor'),
                          ),
                          DropdownMenuItem(
                            value: 'academic_coordinator',
                            child: Text('Academic · Academic Coordinator'),
                          ),
                          DropdownMenuItem(
                            value: 'principal',
                            child: Text('Leadership · Principal'),
                          ),
                          DropdownMenuItem(
                            value: 'vice_principal',
                            child: Text('Leadership · Vice Principal'),
                          ),
                          DropdownMenuItem(
                            value: 'admin_officer',
                            child: Text('Administration · Admin Officer'),
                          ),
                          DropdownMenuItem(
                            value: 'finance_manager',
                            child: Text(
                              'Administration · Finance Manager / Accountant',
                            ),
                          ),
                          DropdownMenuItem(
                            value: 'admissions_officer',
                            child: Text('Administration · Admissions Officer'),
                          ),
                          DropdownMenuItem(
                            value: 'office_assistant',
                            child: Text(
                              'Administration · Office Assistant / Data Entry',
                            ),
                          ),
                          DropdownMenuItem(
                            value: 'librarian',
                            child: Text('Academic Support · Librarian'),
                          ),
                          DropdownMenuItem(
                            value: 'lab_assistant',
                            child: Text(
                              'Academic Support · Lab / Computer Lab Assistant',
                            ),
                          ),
                          DropdownMenuItem(
                            value: 'it_support',
                            child: Text(
                              'Academic Support · IT Support Technician',
                            ),
                          ),
                          DropdownMenuItem(
                            value: 'student_counsellor',
                            child: Text('Student Support · Student Counsellor'),
                          ),
                          DropdownMenuItem(
                            value: 'hostel_warden',
                            child: Text('Hostel · Hostel Warden'),
                          ),
                          DropdownMenuItem(
                            value: 'assistant_warden',
                            child: Text('Hostel · Assistant Warden'),
                          ),
                          DropdownMenuItem(
                            value: 'cook',
                            child: Text('Hostel / Kitchen · Cook'),
                          ),
                          DropdownMenuItem(
                            value: 'kitchen_helper',
                            child: Text('Hostel / Kitchen · Kitchen Helper'),
                          ),
                          DropdownMenuItem(
                            value: 'cleaner',
                            child: Text('Facilities · Cleaner / Housekeeper'),
                          ),
                          DropdownMenuItem(
                            value: 'security_guard',
                            child: Text('Facilities · Security Guard'),
                          ),
                          DropdownMenuItem(
                            value: 'driver',
                            child: Text('Facilities · Driver'),
                          ),
                          DropdownMenuItem(
                            value: 'maintenance_technician',
                            child: Text('Facilities · Maintenance Technician'),
                          ),
                          DropdownMenuItem(
                            value: 'other',
                            child: Text('Other · Enter a custom job title'),
                          ),
                        ],
                        onChanged: canEdit
                            ? (value) => setState(() {
                                _positionType = value ?? 'subject_teacher';
                                _positionError = null;
                              })
                            : null,
                      ),
                      if (_isOtherPosition) ...[
                        const SizedBox(height: AppSpacing.s4),
                        AppTextField(
                          label: 'Custom Job Title',
                          urduLabel: 'اپنا عہدہ لکھیں',
                          hint: 'For example: Plumber, Sports Coach, Matron',
                          controller: _customPositionTitle,
                          readOnly: !canEdit,
                          leadingIcon: const Icon(Icons.edit_outlined),
                          validator: (value) =>
                              _isOtherPosition &&
                                  (value == null || value.trim().isEmpty)
                              ? 'Enter the job title'
                              : null,
                        ),
                      ],
                      if (_isSubjectTeacher) ...[
                        const SizedBox(height: AppSpacing.s4),
                        Text('Subjects', style: AppTypography.formLabel),
                        const SizedBox(height: AppSpacing.s1),
                        Text(
                          'مضامین خود شامل کریں۔ ملازمت کے اعلانات کے لیے پہلے سے طے شدہ مضامین استعمال نہیں ہوتے۔',
                          style: AppTypography.caption.copyWith(
                            color: AppColors.textSecondary,
                            fontFamily: AppTypography.fontUrdu,
                            fontSize: 18,
                          ),
                          textDirection: TextDirection.rtl,
                        ),
                        const SizedBox(height: AppSpacing.s2),
                        AppTextField(
                          label: 'Add Subject',
                          urduLabel: 'مضمون شامل کریں',
                          hint: 'For example: Arabic, Mathematics',
                          controller: _subjectInput,
                          readOnly: !canEdit,
                          leadingIcon: const Icon(Icons.add_circle_outline),
                          trailingIcon: Padding(
                            padding: const EdgeInsets.only(right: 8.0),
                            child: IconButton.filledTonal(
                              tooltip: 'Add subject',
                              onPressed: canEdit
                                  ? _addSubjectRequirement
                                  : null,
                              icon: const Icon(Icons.add),
                            ),
                          ),
                          onFieldSubmitted: canEdit
                              ? (_) => _addSubjectRequirement()
                              : null,
                        ),
                        if (_subjectRequirements.isNotEmpty) ...[
                          const SizedBox(height: AppSpacing.s2),
                          Wrap(
                            spacing: AppSpacing.s2,
                            runSpacing: AppSpacing.s2,
                            children: _subjectRequirements
                                .map(
                                  (subject) => InputChip(
                                    label: Text(subject),
                                    onDeleted: canEdit
                                        ? () => setState(
                                            () => _subjectRequirements.remove(
                                              subject,
                                            ),
                                          )
                                        : null,
                                  ),
                                )
                                .toList(),
                          ),
                        ],
                      ],
                      if (_positionError != null) ...[
                        const SizedBox(height: AppSpacing.s2),
                        Text(
                          _positionError!,
                          style: AppTypography.caption.copyWith(
                            color: AppColors.error,
                          ),
                        ),
                      ],
                      const SizedBox(height: AppSpacing.s4),
                      AppDropdown<String?>(
                        label: 'Maslak Preference',
                        urduLabel:
                            '\u{0645}\u{0633}\u{0644}\u{06a9} \u{062a}\u{0631}\u{062c}\u{06cc}\u{062d}',
                        hint: 'Any maslak',
                        value: _maslakPreferenceId,
                        leadingIcon: const Icon(Icons.account_balance_outlined),
                        items: [
                          const DropdownMenuItem<String?>(
                            value: null,
                            child: Text('Any maslak'),
                          ),
                          ...refs.maslak.map(
                            (m) => DropdownMenuItem<String?>(
                              value: m.id,
                              child: Text(m.name),
                            ),
                          ),
                        ],
                        onChanged: canEdit
                            ? (v) => setState(() => _maslakPreferenceId = v)
                            : null,
                      ),
                      const SizedBox(height: AppSpacing.s4),
                      AppSearchableDropdown<LocationReferenceDto>(
                        label: 'Preferred Location',
                        urduLabel:
                            '\u{0645}\u{0641}\u{0636}\u{0644} \u{0644}\u{0648}\u{06a9}\u{06cc}\u{0634}\u{0646}',
                        hint: 'Select city',
                        items: sortedLocations,
                        itemLabel: (location) => location.city ?? '',
                        value: _selectedLocation(sortedLocations),
                        leadingIcon: const Icon(Icons.location_on_outlined),
                        enabled: canEdit,
                        onChanged: canEdit
                            ? (location) =>
                                  setState(() => _locationId = location?.id)
                            : null,
                      ),
                      const SizedBox(height: AppSpacing.s4),
                      AppTextField(
                        label: 'Full Address',
                        urduLabel: 'مکمل پتہ',
                        hint: 'Street, area, landmark',
                        controller: _fullAddress,
                        readOnly: !canEdit,
                        maxLines: 3,
                        leadingIcon: const Icon(Icons.home_outlined),
                        validator: (value) => AppValidators.optionalMinLength(
                          value,
                          10,
                          fieldName: 'Full address',
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.s4),
                  _StaffEditorSectionCard(
                    icon: Icons.description_outlined,
                    titleEn: 'POSTING DETAILS',
                    titleUr:
                        '\u{0627}\u{0634}\u{062a}\u{06c1}\u{0627}\u{0631} \u{06a9}\u{06cc} \u{062a}\u{0641}\u{0635}\u{06cc}\u{0644}\u{0627}\u{062a}',
                    children: [
                      AppTextField(
                        label: 'Additional Requirements',
                        urduLabel:
                            '\u{0627}\u{0636}\u{0627}\u{0641}\u{06cc} \u{0636}\u{0631}\u{0648}\u{0631}\u{06cc}\u{0627}\u{062a}',
                        controller: _requirements,
                        readOnly: !canEdit,
                        maxLines: 4,
                        leadingIcon: const Icon(Icons.notes_outlined),
                        validator: (v) {
                          final trimmed = v?.trim() ?? '';
                          if (trimmed.isEmpty) return null;
                          return AppValidators.minLength(
                            trimmed,
                            3,
                            fieldName: 'Additional requirements',
                          );
                        },
                      ),
                      const SizedBox(height: AppSpacing.s4),
                      AppTextField(
                        label: 'Vacancies',
                        urduLabel:
                            '\u{062e}\u{0627}\u{0644}\u{06cc}\u{0627}\u{06ba}',
                        controller: _vacancies,
                        readOnly: !canEdit,
                        keyboardType: TextInputType.number,
                        leadingIcon: const Icon(Icons.people_outline),
                        validator: (v) {
                          if (v == null || v.trim().isEmpty) {
                            return 'Vacancies is required';
                          }
                          final count = int.tryParse(v.trim());
                          if (count == null || count < 1) {
                            return 'Enter at least 1 vacancy';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: AppSpacing.s4),
                      AppDatePicker(
                        label: 'Deadline',
                        urduLabel:
                            '\u{0622}\u{062e}\u{0631}\u{06cc} \u{062a}\u{0627}\u{0631}\u{06cc}\u{062e}',
                        value: _deadline,
                        firstDate: DateTime.now(),
                        onChanged: canEdit
                            ? (v) => setState(() => _deadline = v)
                            : null,
                        validator: (v) =>
                            v == null ? 'Deadline is required' : null,
                      ),
                      const SizedBox(height: AppSpacing.s4),
                      AppDropdown<String>(
                        label: 'Status',
                        urduLabel: '\u{062d}\u{06cc}\u{062b}\u{06cc}\u{062a}',
                        value: _status,
                        leadingIcon: const Icon(Icons.flag_outlined),
                        items: [
                          const DropdownMenuItem(
                            value: 'draft',
                            child: Text('Draft'),
                          ),
                          const DropdownMenuItem(
                            value: 'open',
                            child: Text('Open'),
                          ),
                          const DropdownMenuItem(
                            value: 'closed',
                            child: Text('Closed'),
                          ),

                          if (_status == 'removed')
                            const DropdownMenuItem(
                              value: 'removed',
                              child: Text('Removed'),
                            ),
                        ],
                        validator: (v) => v == null || v.isEmpty
                            ? 'Status is required'
                            : null,
                        onChanged: canEdit
                            ? (v) => setState(() => _status = v ?? 'draft')
                            : null,
                      ),
                      if (_editing) ...[
                        const SizedBox(height: AppSpacing.s4),
                        AppOutlineButton(
                          label: 'Review Applications',
                          onPressed: () => context.go(
                            Routes.tenantJobApplications(widget.postingId!),
                          ),
                        ),
                      ],
                    ],
                  ),
                  if (canEdit) ...[
                    const SizedBox(height: AppSpacing.s8),
                    AppPrimaryButton(
                      label: _editing ? 'Save Changes' : 'Save Job Posting',
                      urduLabel: _editing
                          ? '\u{062a}\u{0628}\u{062f}\u{06cc}\u{0644}\u{06cc}\u{0627}\u{06ba} \u{0645}\u{062d}\u{0641}\u{0648}\u{0638} \u{06a9}\u{0631}\u{06cc}\u{06ba}'
                          : '\u{0627}\u{0634}\u{062a}\u{06c1}\u{0627}\u{0631} \u{0645}\u{062d}\u{0641}\u{0648}\u{0638} \u{06a9}\u{0631}\u{06cc}\u{06ba}',
                      isLoading: _saving,
                      icon: const Icon(Icons.save_outlined, size: 18),
                      onPressed: () => _save(refs),
                    ),
                    const SizedBox(height: AppSpacing.s3),
                    AppOutlineButton(
                      primary: true,
                      label: 'Cancel',
                      urduLabel:
                          '\u{0645}\u{0646}\u{0633}\u{0648}\u{062e} \u{06a9}\u{0631}\u{06cc}\u{06ba}',
                      onPressed: () => context.go(Routes.tenantJobs),
                    ),
                  ],
                  const SizedBox(height: AppSpacing.s4),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
