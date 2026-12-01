part of 'staff_jobs_screen.dart';

class ApplicationReviewListScreen extends ConsumerStatefulWidget {
  const ApplicationReviewListScreen({super.key, required this.postingId});

  final String postingId;

  @override
  ConsumerState<ApplicationReviewListScreen> createState() =>
      _ApplicationReviewListScreenState();
}

class _ApplicationReviewListScreenState
    extends ConsumerState<ApplicationReviewListScreen> {
  final _search = TextEditingController();
  String? _status;
  String? _matchScore;

  ApplicationListQuery get _query => ApplicationListQuery(
    postingId: widget.postingId,
    status: _status,
    matchScore: _matchScore,
  );

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  void _setStatus(String? status) => setState(() => _status = status);

  void _setMatchScore(String? matchScore) =>
      setState(() => _matchScore = matchScore);

  void _clear() {
    setState(() {
      _status = null;
      _matchScore = null;
      _search.clear();
    });
  }

  List<JobApplicationDto> _filtered(List<JobApplicationDto> items) {
    return [];
  }

  @override
  Widget build(BuildContext context) {
    final rbac = ref.watch(rbacProvider);
    final postingAsync = ref.watch(jobPostingDetailProvider(widget.postingId));
    final appsAsync = ref.watch(applicationListProvider(_query));
    if (!rbac.canReviewApplications) {
      return const AppErrorState(
        title: 'Access denied',
        subtitle: 'Only Owner_Admin and Staff_Manager can review applications.',
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        TenantSubpageHeader(
          fallbackRoute: Routes.tenantJobDetail(widget.postingId),
          titleEn: 'Application Review',
          titleUr: 'درخواستوں کا جائزہ',
          subtitleEn: 'Review teacher applications for this posting.',
        ),
        Expanded(
          child: RefreshIndicator(
            onRefresh: () async => ref.invalidate(applicationListProvider),
            child: ListView(
              padding: const EdgeInsets.all(AppSpacing.s4),
              children: [
                postingAsync.when(
                  loading: () => const AppSkeletonCard(),
                  error: (_, _) => const SizedBox.shrink(),
                  data: (posting) => Padding(
                    padding: const EdgeInsets.only(bottom: AppSpacing.s4),
                    child: AppCard(
                      padding: const EdgeInsets.all(AppSpacing.s4),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Text(posting.title, style: AppTypography.h3),
                          const SizedBox(height: AppSpacing.s2),
                          Wrap(
                            spacing: AppSpacing.s2,
                            runSpacing: AppSpacing.s2,
                            children: [
                              AppStatusBadge(
                                label: _titleCase(posting.status),
                                type: _statusBadge(posting.status),
                              ),
                              AppStatusBadge(
                                label: _titleCase(posting.trackType),
                                type: BadgeType.info,
                              ),
                              AppStatusBadge(
                                label:
                                    '${posting.applicationCount} applications',
                                type: BadgeType.info,
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                AppCard(
                  padding: const EdgeInsets.all(AppSpacing.s4),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      AppTextField(
                        label: 'Search Applications',
                        urduLabel:
                            '\u{062f}\u{0631}\u{062e}\u{0648}\u{0627}\u{0633}\u{062a}\u{06cc}\u{06ba} \u{062a}\u{0644}\u{0627}\u{0634} \u{06a9}\u{0631}\u{06cc}\u{06ba}',
                        hint:
                            'Teacher name, maslak, location, or match summary',
                        controller: _search,
                        leadingIcon: const Icon(Icons.search_rounded),
                        onChanged: (_) => setState(() {}),
                      ),
                      const SizedBox(height: AppSpacing.s3),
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
                              label: 'Submitted',
                              selected: _status == 'submitted',
                              onTap: () => _setStatus('submitted'),
                            ),
                            const SizedBox(width: AppSpacing.s2),
                            _FilterChip(
                              label: 'Viewed',
                              selected: _status == 'viewed',
                              onTap: () => _setStatus('viewed'),
                            ),
                            const SizedBox(width: AppSpacing.s2),
                            _FilterChip(
                              label: 'Shortlisted',
                              selected: _status == 'shortlisted',
                              onTap: () => _setStatus('shortlisted'),
                            ),
                            const SizedBox(width: AppSpacing.s2),
                            _FilterChip(
                              label: 'Offered',
                              selected: _status == 'offered',
                              onTap: () => _setStatus('offered'),
                            ),
                            const SizedBox(width: AppSpacing.s2),
                            _FilterChip(
                              label: 'Accepted',
                              selected: _status == 'accepted',
                              onTap: () => _setStatus('accepted'),
                            ),
                            const SizedBox(width: AppSpacing.s2),
                            _FilterChip(
                              label: 'Declined',
                              selected: _status == 'declined',
                              onTap: () => _setStatus('declined'),
                            ),
                            const SizedBox(width: AppSpacing.s2),
                            _FilterChip(
                              label: 'Rejected',
                              selected: _status == 'rejected',
                              onTap: () => _setStatus('rejected'),
                            ),
                            const SizedBox(width: AppSpacing.s2),
                            _FilterChip(
                              label: 'Withdrawn',
                              selected: _status == 'withdrawn',
                              onTap: () => _setStatus('withdrawn'),
                            ),
                            const SizedBox(width: AppSpacing.s2),
                            _FilterChip(
                              label: 'Expired',
                              selected: _status == 'expired',
                              onTap: () => _setStatus('expired'),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: AppSpacing.s3),
                      SingleChildScrollView(
                        scrollDirection: Axis.horizontal,
                        child: Row(
                          children: [
                            _FilterChip(
                              label: 'All Matches',
                              selected: _matchScore == null,
                              onTap: () => _setMatchScore(null),
                            ),
                            const SizedBox(width: AppSpacing.s2),
                            _FilterChip(
                              label: 'High Match',
                              selected: _matchScore == 'high',
                              onTap: () => _setMatchScore('high'),
                            ),
                            const SizedBox(width: AppSpacing.s2),
                            _FilterChip(
                              label: 'Medium Match',
                              selected: _matchScore == 'medium',
                              onTap: () => _setMatchScore('medium'),
                            ),
                            const SizedBox(width: AppSpacing.s2),
                            _FilterChip(
                              label: 'Low Match',
                              selected: _matchScore == 'low',
                              onTap: () => _setMatchScore('low'),
                            ),
                          ],
                        ),
                      ),
                      if (_status != null ||
                          _matchScore != null ||
                          _search.text.trim().isNotEmpty) ...[
                        const SizedBox(height: AppSpacing.s3),
                        Align(
                          alignment: Alignment.centerLeft,
                          child: AppTextButton(
                            label: 'Clear Filters',
                            urduLabel:
                                '\u{0641}\u{0644}\u{0679}\u{0631} \u{0635}\u{0627}\u{0641} \u{06a9}\u{0631}\u{06cc}\u{06ba}',
                            onPressed: _clear,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
                const SizedBox(height: AppSpacing.s4),
                appsAsync.when(
                  loading: () => Column(
                    children: List.generate(
                      5,
                      (_) => const Padding(
                        padding: EdgeInsets.only(bottom: AppSpacing.s3),
                        child: AppSkeletonCard(),
                      ),
                    ),
                  ),
                  error: (e, _) => AppErrorState(
                    title: 'Could not load applications',
                    subtitle: Module2Feedback.load(e, record: 'applications'),
                    onRetry: () => ref.invalidate(applicationListProvider),
                  ),
                  data: (page) {
                    final items = _filtered(page.items);
                    final counts = <String, int>{};
                    final matchCounts = <String, int>{};
                    for (final app in page.items) {
                      counts[app.status] = (counts[app.status] ?? 0) + 1;
                      matchCounts[app.matchCategory] =
                          (matchCounts[app.matchCategory] ?? 0) + 1;
                    }
                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Wrap(
                          spacing: AppSpacing.s3,
                          runSpacing: AppSpacing.s3,
                          children: [
                            _SummaryPill(
                              label: 'Total',
                              value: '${page.items.length}',
                            ),
                            _SummaryPill(
                              label: 'New',
                              value: '${counts['submitted'] ?? 0}',
                            ),
                            _SummaryPill(
                              label: 'Shortlisted',
                              value: '${counts['shortlisted'] ?? 0}',
                            ),
                            _SummaryPill(
                              label: 'High Match',
                              value: '${matchCounts['high'] ?? 0}',
                            ),
                          ],
                        ),
                        const SizedBox(height: AppSpacing.s4),
                        if (page.items.isEmpty)
                          const AppEmptyState(
                            title: 'No Applications Yet',
                            subtitle:
                                'Applications will appear here after teachers apply.',
                            icon: Icons.fact_check_outlined,
                          )
                        else if (items.isEmpty)
                          AppEmptyState(
                            title: 'No Matching Applications',
                            subtitle:
                                'Adjust search or filters to widen the queue.',
                            icon: Icons.filter_alt_off_outlined,
                            actionLabel: 'Clear Filters',
                            onAction: _clear,
                          )
                        else
                          ...items.map(
                            (app) => Padding(
                              padding: const EdgeInsets.only(
                                bottom: AppSpacing.s3,
                              ),
                              child: _ApplicationReviewCard(
                                app: app,
                                onTap: () => context.go(
                                  Routes.tenantJobApplicationDetail(
                                    widget.postingId,
                                    app.id,
                                  ),
                                  extra: app,
                                ),
                              ),
                            ),
                          ),
                      ],
                    );
                  },
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class ApplicationDecisionScreen extends ConsumerStatefulWidget {
  const ApplicationDecisionScreen({
    super.key,
    required this.postingId,
    required this.applicationId,
    this.initial,
  });

  final String postingId;
  final String applicationId;
  final JobApplicationDto? initial;

  @override
  ConsumerState<ApplicationDecisionScreen> createState() =>
      _ApplicationDecisionScreenState();
}

const _applicationFinalStatuses = {
  'accepted',
  'declined',
  'withdrawn',
  'expired',
  'rejected',
};

Set<String> _allowedApplicationTransitions(String status) => switch (status) {
  'submitted' => {'viewed', 'shortlisted', 'rejected'},
  'viewed' => {'shortlisted', 'rejected'},
  'shortlisted' => {'offered', 'rejected'},
  _ => <String>{},
};

class _ApplicationDecisionScreenState
    extends ConsumerState<ApplicationDecisionScreen> {
  final _newNote = TextEditingController();
  final _message = TextEditingController();
  bool _saving = false;
  bool _addingNote = false;
  String? _sendingNoteId;
  String? _loadingCredentialId;

  ApplicationDetailQuery get _detailQuery => ApplicationDetailQuery(
    postingId: widget.postingId,
    applicationId: widget.applicationId,
  );

  @override
  void dispose() {
    _newNote.dispose();
    _message.dispose();
    super.dispose();
  }

  Future<void> _review(String status) async {}

  Future<void> _addNote() async {}

  Future<void> _sendNote(String noteId) async {}

  Future<void> _openCredential(
    String credentialId, {
    required bool download,
  }) async {}

  @override
  Widget build(BuildContext context) {
    final rbac = ref.watch(rbacProvider);
    final profile = ref.watch(tenantProfileProvider).asData?.value;
    final writeLocked =
        rbac.isTenantWriteLocked || (profile?.isTenantWriteLocked ?? false);
    final canReview = rbac.canReviewApplications && !writeLocked;

    if (!rbac.canReviewApplications) {
      return const AppErrorState(
        title: 'Access denied',
        subtitle: 'Only Owner_Admin and Staff_Manager can review applications.',
      );
    }

    final detailAsync = ref.watch(applicationDetailProvider(_detailQuery));

    return detailAsync.when(
      loading: () => widget.initial == null
          ? const Center(child: CircularProgressIndicator())
          : _buildContent(
              context,
              widget.initial!,
              canReview: canReview,
              writeLocked: writeLocked,
            ),
      error: (e, _) => AppErrorState(
        title: 'Could not load application',
        subtitle: Module2Feedback.load(e, record: 'application'),
        onRetry: () => ref.invalidate(applicationDetailProvider(_detailQuery)),
      ),
      data: (app) => _buildContent(
        context,
        app,
        canReview: canReview,
        writeLocked: writeLocked,
      ),
    );
  }

  Widget _buildContent(
    BuildContext context,
    JobApplicationDto app, {
    required bool canReview,
    required bool writeLocked,
  }) {
    final teacher = app.teacherProfileSummary;
    final isFinal = _applicationFinalStatuses.contains(app.status);
    final allowed = _allowedApplicationTransitions(app.status);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        TenantSubpageHeader(
          fallbackRoute: Routes.tenantJobApplications(widget.postingId),
          titleEn: 'Application Details',
          titleUr: 'درخواست کی تفصیل',
          subtitleEn: teacher?.fullName,
        ),
        Expanded(
          child: ListView(
            padding: const EdgeInsets.all(AppSpacing.s4),
            children: [
              if (writeLocked) ...[
                const SizedBox(height: AppSpacing.s3),
                Text(
                  'Write actions are locked due to subscription status.',
                  style: AppTypography.bodySmall.copyWith(
                    color: AppColors.warning,
                  ),
                ),
              ],
              const SizedBox(height: AppSpacing.s4),
              _ApplicationReviewCard(app: app, onTap: null),
              if (teacher != null) ...[
                const SizedBox(height: AppSpacing.s4),
                AppCard(
                  padding: const EdgeInsets.all(AppSpacing.s4),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Text(
                        AppStrings.applicantProfileTitle.en,
                        style: AppTypography.h3,
                      ),
                      const SizedBox(height: AppSpacing.s3),
                      for (final row in <(String, String)>[
                        (AppStrings.applicantPlatformId.en, teacher.publicId),
                        (
                          AppStrings.applicantMaslak.en,
                          teacher.maslakName ?? '',
                        ),
                        (
                          AppStrings.applicantLocation.en,
                          teacher.locationLabel ?? '',
                        ),
                        (
                          AppStrings.applicantExperience.en,
                          teacher.yearsExperience == null
                              ? ''
                              : AppStrings.applicantYears(
                                  teacher.yearsExperience!,
                                ),
                        ),
                        (
                          AppStrings.applicantQualifications.en,
                          teacher.qualifications,
                        ),
                        (
                          AppStrings.applicantSubjects.en,
                          teacher.subjectNames.join(', '),
                        ),
                        (AppStrings.applicantAbout.en, teacher.bio),
                      ])
                        if (row.$2.trim().isNotEmpty)
                          Padding(
                            padding: const EdgeInsets.only(
                              bottom: AppSpacing.s3,
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  row.$1,
                                  style: AppTypography.caption.copyWith(
                                    color: AppColors.textSecondary,
                                  ),
                                ),
                                const SizedBox(height: AppSpacing.s1),
                                Text(row.$2, style: AppTypography.bodyLarge),
                              ],
                            ),
                          ),
                    ],
                  ),
                ),
              ],
              if (isFinal) ...[
                const SizedBox(height: AppSpacing.s4),
                AppCard(
                  padding: const EdgeInsets.all(AppSpacing.s4),
                  child: Row(
                    children: [
                      const Icon(
                        Icons.info_outline,
                        color: AppColors.textSecondary,
                      ),
                      const SizedBox(width: AppSpacing.s2),
                      Expanded(
                        child: Text(
                          'This application is in a terminal status (${_titleCase(app.status)}).',
                          style: AppTypography.bodySmall.copyWith(
                            color: AppColors.textSecondary,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
              if (app.staffAppointment != null) ...[
                const SizedBox(height: AppSpacing.s4),
                AppOutlineButton(
                  label: 'View Staff Record',
                  icon: const Icon(Icons.badge_outlined, size: 18),
                  onPressed: () => context.go(
                    Routes.tenantStaffDetail(app.staffAppointment!),
                  ),
                ),
              ],
              const SizedBox(height: AppSpacing.s4),
              AppCard(
                padding: const EdgeInsets.all(AppSpacing.s4),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text('Credentials', style: AppTypography.h3),
                    const SizedBox(height: AppSpacing.s3),
                    if (app.credentials.isEmpty)
                      Text(
                        'No credentials attached to this application.',
                        style: AppTypography.bodySmall.copyWith(
                          color: AppColors.textSecondary,
                        ),
                      )
                    else
                      ...app.credentials.map(
                        (credential) => Padding(
                          padding: const EdgeInsets.only(bottom: AppSpacing.s3),
                          child: Container(
                            padding: const EdgeInsets.all(AppSpacing.s3),
                            decoration: BoxDecoration(
                              color: AppColors.surfaceDefault,
                              border: Border.all(
                                color: AppColors.borderDefault,
                              ),
                              borderRadius: BorderRadius.circular(AppRadius.md),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    const Icon(
                                      Icons.description_outlined,
                                      color: AppColors.primary,
                                    ),
                                    const SizedBox(width: AppSpacing.s2),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            credential.title.isNotEmpty
                                                ? credential.title
                                                : credential.credentialType,
                                            style: AppTypography.body.copyWith(
                                              fontWeight: FontWeight.w600,
                                            ),
                                          ),
                                          Text(
                                            credential.filename.isNotEmpty
                                                ? credential.filename
                                                : 'Credential document',
                                            style: AppTypography.bodySmall
                                                .copyWith(
                                                  color:
                                                      AppColors.textSecondary,
                                                ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: AppSpacing.s2),
                                Wrap(
                                  spacing: AppSpacing.s2,
                                  runSpacing: AppSpacing.s2,
                                  children: [
                                    AppOutlineButton(
                                      label:
                                          _loadingCredentialId == credential.id
                                          ? 'Opening...'
                                          : 'Preview',
                                      isSmall: true,
                                      onPressed:
                                          _loadingCredentialId == credential.id
                                          ? null
                                          : () => _openCredential(
                                              credential.id,
                                              download: false,
                                            ),
                                    ),
                                    AppOutlineButton(
                                      label: 'Download',
                                      isSmall: true,
                                      onPressed:
                                          _loadingCredentialId == credential.id
                                          ? null
                                          : () => _openCredential(
                                              credential.id,
                                              download: true,
                                            ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.s4),
              AppCard(
                padding: const EdgeInsets.all(AppSpacing.s4),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text('Internal Notes', style: AppTypography.h3),
                    const SizedBox(height: AppSpacing.s3),
                    if (app.notes.isEmpty)
                      Text(
                        'No internal notes yet.',
                        style: AppTypography.bodySmall.copyWith(
                          color: AppColors.textSecondary,
                        ),
                      )
                    else
                      ...app.notes.map(
                        (note) => Padding(
                          padding: const EdgeInsets.only(bottom: AppSpacing.s3),
                          child: DecoratedBox(
                            decoration: BoxDecoration(
                              border: Border.all(
                                color: AppColors.borderDefault,
                              ),
                              borderRadius: BorderRadius.circular(AppRadius.md),
                            ),
                            child: Padding(
                              padding: const EdgeInsets.all(AppSpacing.s3),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                children: [
                                  Row(
                                    children: [
                                      Expanded(
                                        child: Text(
                                          note.authorName.isNotEmpty
                                              ? note.authorName
                                              : note.authorRole,
                                          style: AppTypography.bodySmall
                                              .copyWith(
                                                fontWeight: FontWeight.w600,
                                              ),
                                        ),
                                      ),
                                      if (note.isSentToTeacher)
                                        const AppStatusBadge(
                                          label: 'Sent',
                                          type: BadgeType.success,
                                        ),
                                    ],
                                  ),
                                  const SizedBox(height: AppSpacing.s2),
                                  Text(
                                    note.body,
                                    style: AppTypography.bodySmall,
                                  ),
                                  if (note.createdAt != null) ...[
                                    const SizedBox(height: AppSpacing.s1),
                                    Text(
                                      AppDateFormatter.formatDateTime(
                                        note.createdAt!,
                                      ),
                                      style: AppTypography.caption.copyWith(
                                        color: AppColors.textTertiary,
                                      ),
                                    ),
                                  ],
                                  if (!note.isSentToTeacher && canReview) ...[
                                    const SizedBox(height: AppSpacing.s2),
                                    Align(
                                      alignment: Alignment.centerRight,
                                      child: AppOutlineButton(
                                        label: _sendingNoteId == note.id
                                            ? 'Sending...'
                                            : 'Send to Teacher',
                                        isSmall: true,
                                        onPressed: _sendingNoteId == note.id
                                            ? null
                                            : () => _sendNote(note.id),
                                      ),
                                    ),
                                  ],
                                ],
                              ),
                            ),
                          ),
                        ),
                      ),
                    if (canReview) ...[
                      const SizedBox(height: AppSpacing.s4),
                      AppTextField(
                        label: 'Add Internal Note',
                        controller: _newNote,
                        maxLines: 3,
                        readOnly: _addingNote,
                      ),
                      const SizedBox(height: AppSpacing.s3),
                      AppOutlineButton(
                        label: _addingNote ? 'Adding...' : 'Add Note',
                        icon: const Icon(Icons.note_add_outlined, size: 18),
                        onPressed: _addingNote ? null : _addNote,
                      ),
                    ],
                  ],
                ),
              ),
              if (!isFinal) ...[
                const SizedBox(height: AppSpacing.s4),
                AppCard(
                  padding: const EdgeInsets.all(AppSpacing.s4),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              'Review Decision',
                              style: AppTypography.h3,
                            ),
                          ),
                          AppStatusBadge(
                            label: _titleCase(app.status),
                            type: _statusBadge(app.status),
                          ),
                        ],
                      ),
                      const SizedBox(height: AppSpacing.s3),
                      Text(
                        'Teacher message is shared with the applicant when notes are sent or offers are made.',
                        style: AppTypography.bodySmall.copyWith(
                          color: AppColors.textSecondary,
                        ),
                      ),
                      const SizedBox(height: AppSpacing.s4),
                      AppTextField(
                        label: 'Teacher Message',
                        urduLabel: 'استاد کے لیے پیغام',
                        controller: _message,
                        maxLines: 3,
                        readOnly: _saving || !canReview,
                      ),
                      if (canReview) ...[
                        const SizedBox(height: AppSpacing.s6),
                        Wrap(
                          spacing: AppSpacing.s2,
                          runSpacing: AppSpacing.s2,
                          children: [
                            if (allowed.contains('viewed'))
                              _DecisionButton(
                                label: 'Mark Viewed',
                                icon: Icons.visibility_outlined,
                                busy: _saving,
                                onPressed: () => _review('viewed'),
                              ),
                            if (allowed.contains('shortlisted'))
                              _DecisionButton(
                                label: 'Shortlist',
                                icon: Icons.star_border_rounded,
                                busy: _saving,
                                isPrimary: true,
                                onPressed: () => _review('shortlisted'),
                              ),
                            if (allowed.contains('offered'))
                              _DecisionButton(
                                label: 'Offer',
                                icon: Icons.local_offer_outlined,
                                busy: _saving,
                                isPrimary: true,
                                onPressed: () => _review('offered'),
                              ),
                            if (allowed.contains('rejected'))
                              AppDangerButton(
                                label: 'Reject',
                                isSmall: true,
                                onPressed: _saving
                                    ? null
                                    : () => _review('rejected'),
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
    );
  }
}

class _ApplicationReviewCard extends StatelessWidget {
  const _ApplicationReviewCard({required this.app, required this.onTap});

  final JobApplicationDto app;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final teacher = app.teacherProfileSummary;
    final name = teacher?.fullName ?? 'Teacher Application';
    final location = teacher?.locationLabel ?? 'Location not set';
    final details = <String>[
      if (teacher?.maslakName?.isNotEmpty ?? false) teacher!.maslakName!,
      if (teacher?.yearsExperience != null)
        '${teacher!.yearsExperience} years experience',
      if (teacher?.availability.isNotEmpty ?? false)
        _titleCase(teacher!.availability),
    ];
    return AppCard(
      padding: EdgeInsets.zero,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppRadius.lg),
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.s4),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  CircleAvatar(
                    backgroundColor: AppColors.primarySubtle,
                    foregroundColor: AppColors.primary,
                    child: Text(_initials(name)),
                  ),
                  const SizedBox(height: AppSpacing.s2),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(name, style: AppTypography.h3),
                      const SizedBox(height: AppSpacing.s1),
                      Text(
                        location,
                        style: AppTypography.bodySmall.copyWith(
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.s2),
                  Wrap(
                    spacing: AppSpacing.s2,
                    runSpacing: AppSpacing.s2,
                    children: [
                      AppStatusBadge(
                        label: '${_titleCase(app.matchCategory)} Match',
                        type: _matchBadge(app.matchCategory),
                      ),
                      AppStatusBadge(
                        label: _titleCase(app.status),
                        type: _statusBadge(app.status),
                      ),
                    ],
                  ),
                ],
              ),
              if (details.isNotEmpty) ...[
                const SizedBox(height: AppSpacing.s3),
                Wrap(
                  spacing: AppSpacing.s2,
                  runSpacing: AppSpacing.s2,
                  children: details
                      .map(
                        (detail) =>
                            AppStatusBadge(label: detail, type: BadgeType.info),
                      )
                      .toList(),
                ),
              ],
              if (app.matchExplanation?.summary.isNotEmpty ?? false) ...[
                const SizedBox(height: AppSpacing.s3),
                Text(
                  app.matchExplanation!.summary,
                  style: AppTypography.bodySmall.copyWith(
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
              const SizedBox(height: AppSpacing.s3),
              Row(
                children: [
                  Icon(
                    Icons.schedule_rounded,
                    size: 16,
                    color: AppColors.textSecondary,
                  ),
                  const SizedBox(width: AppSpacing.s1),
                  Expanded(
                    child: Text(
                      'Submitted ${AppDateFormatter.formatDate(app.submittedAt)}',
                      style: AppTypography.bodySmall.copyWith(
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ),
                  if (onTap != null)
                    Icon(
                      Icons.chevron_right_rounded,
                      color: AppColors.textSecondary,
                    ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SummaryPill extends StatelessWidget {
  const _SummaryPill({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.s3,
        vertical: AppSpacing.s2,
      ),
      child: Wrap(
        crossAxisAlignment: WrapCrossAlignment.center,
        spacing: AppSpacing.s2,
        runSpacing: AppSpacing.s1,
        children: [
          Text(value, style: AppTypography.h3),
          Text(
            label,
            style: AppTypography.bodySmall.copyWith(
              color: AppColors.textSecondary,
            ),
          ),
        ],
      ),
    );
  }
}

class _DecisionButton extends StatelessWidget {
  const _DecisionButton({
    required this.label,
    required this.icon,
    required this.busy,
    required this.onPressed,
    this.isPrimary = false,
  });

  final String label;
  final IconData icon;
  final bool busy;
  final VoidCallback onPressed;
  final bool isPrimary;

  @override
  Widget build(BuildContext context) {
    if (isPrimary) {
      return AppPrimaryButton(
        label: label,
        isSmall: true,
        icon: Icon(icon, size: 18),
        onPressed: busy ? null : onPressed,
      );
    }
    return AppOutlineButton(
      label: label,
      isSmall: true,
      icon: Icon(icon, size: 18),
      onPressed: busy ? null : onPressed,
    );
  }
}

class _SubjectSelector extends StatelessWidget {
  const _SubjectSelector({
    required this.titleEn,
    required this.titleUr,
    required this.subjects,
    required this.selected,
    required this.enabled,
    required this.onChanged,
    this.icon = Icons.menu_book_outlined,
  });

  final IconData icon;
  final String titleEn;
  final String titleUr;
  final List<ReferenceItemDto> subjects;
  final Set<String> selected;
  final bool enabled;
  final VoidCallback onChanged;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Icon(icon, size: 20, color: AppColors.primary),
            const SizedBox(width: AppSpacing.s2),
            Expanded(child: Text(titleEn, style: AppTypography.formLabel)),
          ],
        ),
        Text(
          titleUr,
          style: AppTypography.urduLabel.copyWith(
            color: AppColors.textSecondary,
          ),
          textAlign: TextAlign.right,
          textDirection: TextDirection.rtl,
        ),
        const SizedBox(height: AppSpacing.s2),

        if (subjects.isEmpty)
          Text(
            'No subjects available.',
            style: AppTypography.bodySmall.copyWith(
              color: AppColors.textSecondary,
            ),
          )
        else
          Wrap(
            spacing: AppSpacing.s2,
            runSpacing: AppSpacing.s2,
            children: [
              ...subjects.map(
                (subject) => AppSelectionChip(
                  compact: true,
                  label: subject.localizedTitle,
                  selected: selected.contains(subject.id),
                  onSelected: () {
                    if (!enabled) return;
                    if (!selected.add(subject.id)) selected.remove(subject.id);
                    onChanged();
                  },
                ),
              ),

              ...selected
                  .where((id) => !subjects.any((s) => s.id == id))
                  .map(
                    (id) => AppSelectionChip(
                      compact: true,
                      label: 'Unknown subject',
                      selected: true,
                      onSelected: () {
                        if (!enabled) return;
                        selected.remove(id);
                        onChanged();
                      },
                    ),
                  ),
            ],
          ),
      ],
    );
  }
}

class _ProgrammeSelector extends StatelessWidget {
  const _ProgrammeSelector({
    required this.programmes,
    required this.selected,
    required this.enabled,
    required this.onChanged,
  });

  final List<ReferenceItemDto> programmes;
  final Set<String> selected;
  final bool enabled;
  final VoidCallback onChanged;

  @override
  Widget build(BuildContext context) {
    return _ChipSelectorShell(
      icon: Icons.menu_book_outlined,
      title: 'Assigned Madrasa Programmes',
      urduTitle: 'تفویض شدہ مدرسہ پروگرام',
      enabled: enabled,
      disabledText: 'Available for madrasa or both-track staff.',
      children: programmes
          .map(
            (item) => _AssignChip(
              label: item.localizedTitle,
              selected: selected.contains(item.id),
              enabled: enabled,
              onSelected: (value) {
                if (value) {
                  selected.add(item.id);
                } else {
                  selected.remove(item.id);
                }
                onChanged();
              },
            ),
          )
          .toList(),
    );
  }
}

class _AssignChip extends StatelessWidget {
  const _AssignChip({
    required this.label,
    required this.selected,
    required this.enabled,
    required this.onSelected,
  });

  final String label;
  final bool selected;
  final bool enabled;
  final ValueChanged<bool> onSelected;

  @override
  Widget build(BuildContext context) {
    return FilterChip(
      label: Text(
        label,
        style: AppTypography.bodySmall.copyWith(
          color: selected ? AppColors.textInverse : AppColors.textSecondary,
          fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
        ),
      ),
      selected: selected,
      backgroundColor: AppColors.surfaceDefault,
      side: BorderSide(
        color: selected ? AppColors.primary : AppColors.borderStrong,
      ),
      onSelected: enabled ? onSelected : null,
    );
  }
}

class _ChipSelectorShell extends StatelessWidget {
  const _ChipSelectorShell({
    required this.title,
    required this.enabled,
    required this.disabledText,
    required this.children,
    this.urduTitle,
    this.icon,
  });

  final IconData? icon;
  final String title;
  final String? urduTitle;
  final bool enabled;
  final String disabledText;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            if (icon != null) ...[
              Icon(icon, size: 20, color: AppColors.primary),
              const SizedBox(width: AppSpacing.s2),
            ],
            Expanded(child: Text(title, style: AppTypography.formLabel)),
          ],
        ),
        if (urduTitle != null)
          Text(
            urduTitle!,
            style: AppTypography.urduLabel.copyWith(
              color: AppColors.textSecondary,
            ),
            textAlign: TextAlign.right,
            textDirection: TextDirection.rtl,
          ),
        const SizedBox(height: AppSpacing.s2),
        if (!enabled)
          Text(
            disabledText,
            style: AppTypography.bodySmall.copyWith(
              color: AppColors.textSecondary,
            ),
          )
        else if (children.isEmpty)
          Text(
            'No reference data available.',
            style: AppTypography.bodySmall.copyWith(
              color: AppColors.textSecondary,
            ),
          )
        else
          Wrap(
            spacing: AppSpacing.s2,
            runSpacing: AppSpacing.s2,
            children: children,
          ),
      ],
    );
  }
}

Map<String, dynamic> _compact(Map<String, dynamic> values) {
  return {};
}

String? _date(DateTime? value) => value?.toIso8601String().split('T').first;
String _initials(String name) =>
    name.trim().isEmpty ? '?' : name.trim().substring(0, 1);

String? _staffUrduName({required String displayName, String? teacherFullName}) {
  final display = displayName.trim();
  if (_containsArabicScript(display)) return display;
  final fullName = (teacherFullName ?? '').trim();
  if (_containsArabicScript(fullName)) return fullName;
  return null;
}

bool _containsArabicScript(String value) =>
    RegExp(r'[\u0600-\u06FF]').hasMatch(value);

String _titleCase(String value) => value
    .split('_')
    .map((w) => w.isEmpty ? w : '${w[0].toUpperCase()}${w.substring(1)}')
    .join(' ');
BadgeType _statusBadge(String status) => switch (status) {
  'active' || 'open' || 'accepted' => BadgeType.success,
  'inactive' || 'closed' || 'expired' || 'withdrawn' => BadgeType.inactive,
  'rejected' || 'removed' => BadgeType.error,
  'draft' => BadgeType.draft,
  _ => BadgeType.warning,
};
BadgeType _matchBadge(String category) => switch (category) {
  'high' => BadgeType.success,
  'medium' => BadgeType.warning,
  _ => BadgeType.inactive,
};
