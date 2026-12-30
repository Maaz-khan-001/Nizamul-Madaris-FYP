part of 'staff_jobs_screen.dart';

Future<String?> _askReason(
  BuildContext context, {
  required String title,
  required String bodyUrdu,
  required String confirmLabel,
}) async {
  final controller = TextEditingController();
  final result = await Future<dynamic>.value();
  controller.dispose();
  return result;
}

class _ReadOnlyNote extends StatelessWidget {
  const _ReadOnlyNote();

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: AppSpacing.s3),
    child: Text(
      '${AppStrings.staffReadOnlyRole.en}\n${AppStrings.staffReadOnlyRole.ur}',
      style: AppTypography.bodySmall.copyWith(color: AppColors.info),
    ),
  );
}

class _AccountConnectionSection extends ConsumerWidget {
  const _AccountConnectionSection({
    required this.staff,
    required this.canEdit,
    required this.onChanged,
  });

  final StaffAppointmentDto staff;
  final bool canEdit;
  final VoidCallback onChanged;

  Future<void> _unlink(BuildContext context, WidgetRef ref) async {}

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final linked = staff.isPlatformLinked && staff.teacherProfile != null;
    return _StaffEditorSectionCard(
      icon: Icons.link_rounded,
      titleEn: 'ACCOUNT CONNECTION',
      titleUr: 'اکاؤنٹ سے ربط',
      children: [
        if (!canEdit) const _ReadOnlyNote(),
        Wrap(
          spacing: AppSpacing.s2,
          runSpacing: AppSpacing.s2,
          children: [
            AppStatusBadge(
              label: linked ? 'Linked' : 'Not linked',
              type: linked ? BadgeType.success : BadgeType.inactive,
            ),
            if (!staff.hasLogin)
              AppStatusBadge(
                label: AppStrings.staffNoLoginYet.en,
                type: BadgeType.warning,
              ),
            if (staff.pendingLinkRequest)
              AppStatusBadge(
                label: AppStrings.staffLinkPending.en,
                type: BadgeType.info,
              ),
          ],
        ),
        if (linked && staff.teacherProfileSummary != null) ...[
          const SizedBox(height: AppSpacing.s2),
          Text(
            '${staff.teacherProfileSummary!.fullName} · ${staff.teacherProfileSummary!.publicId}',
            style: AppTypography.bodySmall,
          ),
        ],
        if (canEdit) ...[
          const SizedBox(height: AppSpacing.s3),
          if (!linked && !staff.pendingLinkRequest)
            AppSecondaryButton(
              label: 'Find on Nizam ul Madaris',
              isSmall: true,
              icon: const Icon(Icons.search_rounded, size: 18),
              onPressed: () async {
                final sent = await showTeacherSearchSheet(
                  context,
                  staffId: staff.id,
                );
                if (sent == true) onChanged();
              },
            ),
          if (linked)
            AppOutlineButton(
              label: 'Unlink account',
              onPressed: () => _unlink(context, ref),
            ),
        ],
      ],
    );
  }
}

Future<bool?> showTeacherSearchSheet(BuildContext context, {String? staffId}) {
  return Future.value();
}

class _TeacherSearchSheet extends ConsumerStatefulWidget {
  const _TeacherSearchSheet() : staffId = null;

  final String? staffId;

  @override
  ConsumerState<_TeacherSearchSheet> createState() =>
      _TeacherSearchSheetState();
}

class _TeacherSearchSheetState extends ConsumerState<_TeacherSearchSheet> {
  final _query = TextEditingController();
  List<TeacherSearchResultDto>? _results;
  TeacherSearchResultDto? _picked;
  bool _busy = false;

  @override
  void dispose() {
    _query.dispose();
    super.dispose();
  }

  void _toast(Object e) {}

  Future<void> _search() async {}

  Future<void> _send(TeacherSearchResultDto teacher) async {}

  @override
  Widget build(BuildContext context) {
    final picked = _picked;
    return Padding(
      padding: EdgeInsets.only(
        left: AppSpacing.s4,
        right: AppSpacing.s4,
        top: AppSpacing.s4,
        bottom: MediaQuery.of(context).viewInsets.bottom + AppSpacing.s4,
      ),
      child: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(AppStrings.staffAlreadyOnPlatform.en, style: AppTypography.h5),
            Text(
              AppStrings.staffAlreadyOnPlatform.ur,
              textDirection: TextDirection.rtl,
              style: AppTypography.urduBody,
            ),
            const SizedBox(height: AppSpacing.s3),
            if (picked == null) ...[
              TextField(
                controller: _query,
                textInputAction: TextInputAction.search,
                onSubmitted: (_) => _search(),
                decoration: InputDecoration(
                  hintText: AppStrings.staffSearchHint.en,
                  suffixIcon: IconButton(
                    icon: const Icon(Icons.search_rounded),
                    onPressed: _busy ? null : _search,
                  ),
                ),
              ),
              const SizedBox(height: AppSpacing.s3),
              if (_busy) const LinearProgressIndicator(),
              if (_results != null && _results!.isEmpty)
                Text(
                  '${AppStrings.staffNoResults.en}\n${AppStrings.staffNoResults.ur}',
                  style: AppTypography.bodySmall,
                ),
              ...?_results?.map(
                (t) => Card(
                  child: ListTile(
                    title: Text(t.fullName),
                    subtitle: Text(
                      [
                        t.publicId,
                        if (t.city.isNotEmpty) t.city,
                        if (t.alreadyStaff) 'Already on your staff',
                      ].join(' · '),
                    ),
                    trailing: const Icon(Icons.chevron_right_rounded),
                    onTap: t.alreadyStaff
                        ? null
                        : () => setState(() => _picked = t),
                  ),
                ),
              ),
            ] else ...[
              Text(picked.fullName, style: AppTypography.h5),
              if (picked.fullNameUr.isNotEmpty)
                Text(
                  picked.fullNameUr,
                  textDirection: TextDirection.rtl,
                  style: AppTypography.urduBody,
                ),
              const SizedBox(height: AppSpacing.s2),
              Text('ID: ${picked.publicId}', style: AppTypography.bodySmall),
              if (picked.city.isNotEmpty)
                Text('City: ${picked.city}', style: AppTypography.bodySmall),
              if (picked.maslakName.isNotEmpty)
                Text(
                  'Maslak: ${picked.maslakName}',
                  style: AppTypography.bodySmall,
                ),
              if (picked.subjectNames.isNotEmpty)
                Text(
                  'Subjects: ${picked.subjectNames.join(', ')}',
                  style: AppTypography.bodySmall,
                ),
              const SizedBox(height: AppSpacing.s4),
              AppPrimaryButton(
                label: 'Send link request',
                isLoading: _busy,
                onPressed: () => _send(picked),
              ),
              const SizedBox(height: AppSpacing.s2),
              AppOutlineButton(
                label: 'Back',
                onPressed: () => setState(() => _picked = null),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _AssignmentsSection extends ConsumerWidget {
  const _AssignmentsSection({
    required this.staff,
    required this.canEdit,
    required this.isHybrid,
    required this.track,
    required this.subjects,
    required this.darjaLevels,
    required this.classes,
    required this.onChanged,
  });

  final StaffAppointmentDto staff;
  final bool canEdit;
  final bool isHybrid;
  final String track;
  final List<ReferenceItemDto> subjects;
  final List<DarjaReferenceDto> darjaLevels;
  final List<SchoolClassDto> classes;
  final VoidCallback onChanged;

  Future<void> _remove(
    BuildContext context,
    WidgetRef ref,
    StaffAssignmentDto card,
  ) async {}

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return _StaffEditorSectionCard(
      icon: Icons.school_outlined,
      titleEn: 'TEACHING ASSIGNMENTS',
      titleUr: 'تدریسی تفویض',
      children: [
        Text(
          '${AppStrings.staffAssignmentsHelp.en}\n${AppStrings.staffAssignmentsHelp.ur}',
          style: AppTypography.bodySmall.copyWith(
            color: AppColors.textSecondary,
          ),
        ),
        const SizedBox(height: AppSpacing.s3),
        if (!canEdit) const _ReadOnlyNote(),
        if (staff.status == 'inactive')
          Padding(
            padding: const EdgeInsets.only(bottom: AppSpacing.s3),
            child: Text(
              AppStrings.staffInactiveHint.en,
              style: AppTypography.bodySmall.copyWith(color: AppColors.warning),
            ),
          ),
        if (staff.teachingAssignments.isEmpty)
          Text(
            '${AppStrings.staffNoAssignments.en}\n${AppStrings.staffNoAssignments.ur}',
            style: AppTypography.bodySmall,
          ),
        ...staff.teachingAssignments.map(
          (card) => Card(
            child: ListTile(
              leading: Icon(
                card.darjaName != null
                    ? Icons.layers_outlined
                    : Icons.class_outlined,
                color: AppColors.primary,
              ),
              title: Text(card.unitLabel),
              subtitle: Text(
                card.subjectName ?? AppStrings.staffAllSubjects.en,
              ),
              trailing: canEdit
                  ? IconButton(
                      tooltip: 'Remove',
                      icon: const Icon(Icons.delete_outline_rounded),
                      onPressed: () => _remove(context, ref, card),
                    )
                  : null,
            ),
          ),
        ),
        if (canEdit) ...[
          const SizedBox(height: AppSpacing.s2),
          AppSecondaryButton(
            label: '+ Add assignment',
            isSmall: true,
            onPressed: () async {
              final added = await Future<dynamic>.value();
              if (added == true) onChanged();
            },
          ),
        ],
      ],
    );
  }
}

({bool darja, bool schoolClass}) _unitKindsFor({
  required bool isHybrid,
  required String track,
}) {
  if (!isHybrid) return (darja: true, schoolClass: false);
  return (darja: track != 'school', schoolClass: track != 'madrasa');
}

class _AddAssignmentSheet extends ConsumerStatefulWidget {
  const _AddAssignmentSheet({
    required this.staffId,
    required this.isHybrid,
    required this.track,
    required this.subjects,
    required this.darjaLevels,
    required this.classes,
  });

  final String staffId;
  final bool isHybrid;
  final String track;
  final List<ReferenceItemDto> subjects;
  final List<DarjaReferenceDto> darjaLevels;
  final List<SchoolClassDto> classes;

  @override
  ConsumerState<_AddAssignmentSheet> createState() =>
      _AddAssignmentSheetState();
}

class _AddAssignmentSheetState extends ConsumerState<_AddAssignmentSheet> {
  late bool _useClass;
  String? _darjaId;
  String? _classId;
  String? _sectionId;
  final Set<String> _subjectIds = {};
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    final kinds = _unitKindsFor(isHybrid: widget.isHybrid, track: widget.track);
    _useClass = !kinds.darja && kinds.schoolClass;
  }

  Future<void> _add() async {}

  @override
  Widget build(BuildContext context) {
    final kinds = _unitKindsFor(isHybrid: widget.isHybrid, track: widget.track);
    final unitChosen = _useClass ? _classId != null : _darjaId != null;
    final selectedClass = widget.classes
        .where((c) => c.id == _classId)
        .firstOrNull;
    return Padding(
      padding: EdgeInsets.only(
        left: AppSpacing.s4,
        right: AppSpacing.s4,
        top: AppSpacing.s4,
        bottom: MediaQuery.of(context).viewInsets.bottom + AppSpacing.s4,
      ),
      child: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('Add assignment', style: AppTypography.h5),
            const SizedBox(height: AppSpacing.s3),

            if (widget.isHybrid && kinds.darja && kinds.schoolClass)
              Wrap(
                spacing: AppSpacing.s2,
                children: [
                  AppSelectionChip(
                    compact: true,
                    label: 'Darja',
                    selected: !_useClass,
                    onSelected: () => setState(() => _useClass = false),
                  ),
                  AppSelectionChip(
                    compact: true,
                    label: 'Class',
                    selected: _useClass,
                    onSelected: () => setState(() => _useClass = true),
                  ),
                ],
              ),
            const SizedBox(height: AppSpacing.s3),
            if (!_useClass)
              Wrap(
                spacing: AppSpacing.s2,
                runSpacing: AppSpacing.s2,
                children: widget.darjaLevels
                    .map(
                      (d) => AppSelectionChip(
                        compact: true,
                        label: d.localizedTitle,
                        selected: _darjaId == d.id,
                        onSelected: () => setState(() => _darjaId = d.id),
                      ),
                    )
                    .toList(),
              )
            else ...[
              Wrap(
                spacing: AppSpacing.s2,
                runSpacing: AppSpacing.s2,
                children: widget.classes
                    .map(
                      (c) => AppSelectionChip(
                        compact: true,
                        label: c.displayName,
                        selected: _classId == c.id,
                        onSelected: () => setState(() {
                          _classId = c.id;
                          _sectionId = null;
                        }),
                      ),
                    )
                    .toList(),
              ),
              if (selectedClass != null &&
                  selectedClass.sections.isNotEmpty) ...[
                const SizedBox(height: AppSpacing.s2),
                Wrap(
                  spacing: AppSpacing.s2,
                  runSpacing: AppSpacing.s2,
                  children: [
                    AppSelectionChip(
                      compact: true,
                      label: 'Whole class',
                      selected: _sectionId == null,
                      onSelected: () => setState(() => _sectionId = null),
                    ),
                    ...selectedClass.sections.map(
                      (s) => AppSelectionChip(
                        compact: true,
                        label: 'Section ${s.name}',
                        selected: _sectionId == s.id,
                        onSelected: () => setState(() => _sectionId = s.id),
                      ),
                    ),
                  ],
                ),
              ],
            ],
            const SizedBox(height: AppSpacing.s4),
            Text(
              'Subjects (leave empty for all subjects)',
              style: AppTypography.formLabel,
            ),
            const SizedBox(height: AppSpacing.s2),
            Wrap(
              spacing: AppSpacing.s2,
              runSpacing: AppSpacing.s2,
              children: widget.subjects
                  .map(
                    (s) => AppSelectionChip(
                      compact: true,
                      label: s.localizedTitle,
                      selected: _subjectIds.contains(s.id),
                      onSelected: () => setState(() {
                        if (!_subjectIds.add(s.id)) _subjectIds.remove(s.id);
                      }),
                    ),
                  )
                  .toList(),
            ),
            const SizedBox(height: AppSpacing.s4),
            AppPrimaryButton(
              label: 'Add',
              isLoading: _busy,
              onPressed: unitChosen && !_busy ? _add : null,
            ),
          ],
        ),
      ),
    );
  }
}

Future<bool> _endEmployment(
  BuildContext context,
  WidgetRef ref,
  String staffId,
) async {
  return false;
}
