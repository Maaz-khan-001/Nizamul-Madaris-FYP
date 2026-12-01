part of 'staff_jobs_screen.dart';

class StaffEditorScreen extends ConsumerStatefulWidget {
  const StaffEditorScreen({super.key, this.staffId, this.initial});

  final String? staffId;
  final StaffAppointmentDto? initial;

  @override
  ConsumerState<StaffEditorScreen> createState() => _StaffEditorScreenState();
}

class _StaffEditorScreenState extends ConsumerState<StaffEditorScreen> {
  final _formKey = GlobalKey<FormState>();
  final _displayName = TextEditingController();
  final _displayNameUrdu = TextEditingController();
  final _contactPhone = TextEditingController();
  final _address = TextEditingController();
  final _contactEmail = TextEditingController();
  final _qualifications = TextEditingController();
  final _yearsExperience = TextEditingController();
  final _bio = TextEditingController();
  String _assignedTrack = 'madrasa';
  String _status = 'active';
  bool _publicVisibility = false;
  bool _platformLinked = false;
  DateTime? _startDate = DateTime.now();
  final Set<String> _programmes = {};
  final Set<String> _capableSubjects = {};
  String? _maslakId;
  String? _locationId;
  String? _photoFileId;
  String? _photoUrl;
  PlatformFile? _pickedPhoto;
  final List<String> _credentialFileIds = [];
  bool _uploadingPhoto = false;
  double _photoUploadProgress = 0;
  bool _bound = false;
  bool _saving = false;
  bool get _editing => widget.staffId != null;

  void _refresh() {
    ref.invalidate(staffListProvider);
    if (widget.staffId != null) {
      ref.invalidate(staffDetailProvider(widget.staffId!));
    }
  }

  @override
  void dispose() {
    _displayName.dispose();
    _displayNameUrdu.dispose();
    _contactPhone.dispose();
    _address.dispose();
    _contactEmail.dispose();
    _qualifications.dispose();
    _yearsExperience.dispose();
    _bio.dispose();
    super.dispose();
  }

  void _bind(StaffAppointmentDto staff) {}

  Future<void> _pickPhoto() async {}

  Future<void> _uploadStaffPhoto(String staffId) async {}

  Future<void> _save(List<ReferenceItemDto> subjects) async {}

  @override
  Widget build(BuildContext context) {
    final rbac = ref.watch(rbacProvider);
    final refsAsync = ref.watch(registrationReferenceDataProvider);
    final classAsync = ref.watch(schoolClassListProvider);
    final isHybrid = ref.watch(isHybridInstitutionProvider);
    if (!rbac.canViewStaffAndJobs) {
      return const AppErrorState(
        title: 'Access denied',
        subtitle: 'Staff records are not available for this role.',
      );
    }
    var staff = widget.initial;
    if (staff == null && widget.staffId != null) {
      final detail = ref.watch(staffDetailProvider(widget.staffId!));
      return detail.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => AppErrorState(
          title: 'Could not load staff',
          subtitle: Module2Feedback.load(e, record: 'staff'),
        ),
        data: (loaded) => _buildStaffEditor(
          context,
          rbac: rbac,
          refsAsync: refsAsync,
          classAsync: classAsync,
          isHybrid: isHybrid,
          staff: loaded,
        ),
      );
    }
    if (staff != null) _bind(staff);
    return _buildStaffEditor(
      context,
      rbac: rbac,
      refsAsync: refsAsync,
      classAsync: classAsync,
      isHybrid: isHybrid,
      staff: staff,
    );
  }

  Widget _buildStaffEditor(
    BuildContext context, {
    required RbacHelper rbac,
    required AsyncValue<RegistrationReferenceData> refsAsync,
    required AsyncValue<List<SchoolClassDto>> classAsync,
    required bool isHybrid,
    required StaffAppointmentDto? staff,
  }) {
    if (staff != null) _bind(staff);
    final canEdit = rbac.canManageStaffAndJobs;
    final canEditPhoto = canEdit && !_platformLinked;

    return refsAsync.when(
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (e, _) => AppErrorState(
        title: 'Reference data unavailable',
        subtitle: Module2Feedback.load(e, record: 'reference data'),
      ),
      data: (refs) {
        final classes = classAsync.asData?.value ?? const <SchoolClassDto>[];
        final cityLocations = uniqueCityLocations(refs.locations);
        final currentLocation = locationById(refs.locations, _locationId);
        final selectedCityId = currentLocation?.city == null
            ? null
            : cityLocations
                  .where(
                    (location) =>
                        location.city!.trim().toLowerCase() ==
                        currentLocation!.city!.trim().toLowerCase(),
                  )
                  .map((location) => location.id)
                  .firstOrNull;
        final pickedPhotoProvider = platformFileImageProvider(_pickedPhoto);
        return Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              TenantSubpageHeader(
                fallbackRoute: Routes.tenantStaff,
                titleEn: _editing
                    ? (_displayName.text.trim().isEmpty
                          ? 'Staff Record'
                          : _displayName.text.trim())
                    : 'Add Staff Member',
                titleUr: _editing
                    ? (_displayNameUrdu.text.trim().isNotEmpty
                          ? _displayNameUrdu.text.trim()
                          : (_displayName.text.trim().isEmpty
                                ? 'اساتذہ ریکارڈ'
                                : _displayName.text.trim()))
                    : '\u{0646}\u{06cc}\u{0627} \u{0627}\u{0633}\u{062a}\u{0627}\u{062f} \u{0634}\u{0627}\u{0645}\u{0644} \u{06a9}\u{0631}\u{06cc}\u{06ba}',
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
                      _StaffEditorSectionCard(
                        icon: Icons.account_circle_outlined,
                        titleEn: 'PROFILE PICTURE',
                        titleUr: 'پروفائل تصویر',
                        children: [
                          Center(
                            child: Stack(
                              clipBehavior: Clip.none,
                              children: [
                                CircleAvatar(
                                  radius: 52,
                                  backgroundColor: AppColors.primarySubtle,
                                  backgroundImage:
                                      pickedPhotoProvider ??
                                      (_photoUrl != null &&
                                              _photoUrl!.isNotEmpty
                                          ? NetworkImage(_photoUrl!)
                                          : null),
                                  child:
                                      (pickedPhotoProvider == null &&
                                          (_photoUrl == null ||
                                              _photoUrl!.isEmpty))
                                      ? Text(
                                          _initials(_displayName.text),
                                          style: AppTypography.h2.copyWith(
                                            color: AppColors.primary,
                                          ),
                                        )
                                      : null,
                                ),
                                if (canEditPhoto)
                                  Positioned(
                                    right: -2,
                                    bottom: -2,
                                    child: Material(
                                      color: AppColors.primary,
                                      shape: const CircleBorder(),
                                      child: InkWell(
                                        customBorder: const CircleBorder(),
                                        onTap: _uploadingPhoto || _saving
                                            ? null
                                            : _pickPhoto,
                                        child: const Padding(
                                          padding: EdgeInsets.all(
                                            AppSpacing.s2,
                                          ),
                                          child: Icon(
                                            Icons.camera_alt_rounded,
                                            size: 18,
                                            color: AppColors.textInverse,
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),
                              ],
                            ),
                          ),
                          if (canEditPhoto) ...[
                            const SizedBox(height: AppSpacing.s3),
                            Center(
                              child: AppSecondaryButton(
                                label: _pickedPhoto == null
                                    ? 'Choose Photo'
                                    : 'Change Photo',
                                urduLabel: _pickedPhoto == null
                                    ? 'تصویر منتخب کریں'
                                    : 'تصویر تبدیل کریں',
                                isSmall: true,
                                icon: const Icon(
                                  Icons.upload_rounded,
                                  size: 18,
                                ),
                                onPressed: _uploadingPhoto || _saving
                                    ? null
                                    : _pickPhoto,
                              ),
                            ),
                          ],
                          if (_pickedPhoto != null) ...[
                            const SizedBox(height: AppSpacing.s2),
                            Text(
                              _pickedPhoto!.name,
                              textAlign: TextAlign.center,
                              style: AppTypography.caption.copyWith(
                                color: AppColors.textSecondary,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ],
                          if (_uploadingPhoto) ...[
                            const SizedBox(height: AppSpacing.s3),
                            LinearProgressIndicator(
                              value: _photoUploadProgress,
                            ),
                            const SizedBox(height: AppSpacing.s1),
                            Text(
                              'تصویر اپ لوڈ ہو رہی ہے ${(_photoUploadProgress * 100).round()}٪',
                              textAlign: TextAlign.center,
                              textDirection: TextDirection.rtl,
                              style: AppTypography.urduLabel,
                            ),
                          ] else if (canEditPhoto) ...[
                            const SizedBox(height: AppSpacing.s2),
                            Text(
                              'تصویر ریکارڈ محفوظ کرتے وقت اپ لوڈ ہوگی۔ JPG، PNG یا WebP، زیادہ سے زیادہ 5 MB۔',
                              textAlign: TextAlign.center,
                              textDirection: TextDirection.rtl,
                              style: AppTypography.urduLabel.copyWith(
                                color: AppColors.textSecondary,
                              ),
                            ),
                          ],
                        ],
                      ),
                      const SizedBox(height: AppSpacing.s4),

                      if (!_editing) ...[
                        _StaffEditorSectionCard(
                          icon: Icons.link_rounded,
                          titleEn: AppStrings.staffAlreadyOnPlatform.en,
                          titleUr: AppStrings.staffAlreadyOnPlatform.ur,
                          children: [
                            AppSecondaryButton(
                              label: 'Yes: find them',
                              isSmall: true,
                              icon: const Icon(Icons.search_rounded, size: 18),
                              onPressed: canEdit
                                  ? () async {
                                      final sent = await showTeacherSearchSheet(
                                        context,
                                      );
                                      if (sent == true && context.mounted) {
                                        ref.invalidate(staffListProvider);
                                        context.go(Routes.tenantStaff);
                                      }
                                    }
                                  : null,
                            ),
                            const SizedBox(height: AppSpacing.s2),
                            Text(
                              'No: fill in the form below. The record will show "${AppStrings.staffNoLoginYet.en}".',
                              style: AppTypography.bodySmall.copyWith(
                                color: AppColors.textSecondary,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: AppSpacing.s4),
                      ],

                      _StaffEditorSectionCard(
                        icon: Icons.person_outline_rounded,
                        titleEn: 'PERSONAL INFORMATION',
                        titleUr:
                            '\u{0630}\u{0627}\u{062a}\u{06cc} \u{0645}\u{0639}\u{0644}\u{0648}\u{0645}\u{0627}\u{062a}',
                        children: [
                          if (!canEdit) const _ReadOnlyNote(),
                          if (_platformLinked)
                            Padding(
                              padding: const EdgeInsets.only(
                                bottom: AppSpacing.s3,
                              ),
                              child: Text(
                                "Name, photo and email come from the teacher's account and cannot be edited here.",
                                style: AppTypography.bodySmall.copyWith(
                                  color: AppColors.textSecondary,
                                ),
                              ),
                            ),
                          AppTextField(
                            label: 'Teacher Full Name',
                            urduLabel:
                                '\u{0627}\u{0633}\u{062a}\u{0627}\u{062f} \u{06a9}\u{0627} \u{067e}\u{0648}\u{0631}\u{0627} \u{0646}\u{0627}\u{0645}',
                            leadingIcon: const Icon(
                              Icons.person_outline_rounded,
                            ),
                            controller: _displayName,
                            readOnly: !canEdit || _platformLinked,
                            validator: (v) => _platformLinked
                                ? null
                                : AppValidators.personName(
                                    v,
                                    fieldName: 'Teacher full name',
                                  ),
                            onChanged: (_) => setState(() {}),
                          ),
                          const SizedBox(height: AppSpacing.s4),
                          AppTextField(
                            label: 'Full Name (Urdu)',
                            urduLabel:
                                '\u{0646}\u{0627}\u{0645} (\u{0627}\u{0631}\u{062f}\u{0648})',
                            leadingIcon: const Icon(Icons.translate_rounded),
                            controller: _displayNameUrdu,
                            readOnly: !canEdit || _platformLinked,
                            textDirection: TextDirection.rtl,
                            style: AppTypography.urduBody,
                            onChanged: (_) => setState(() {}),
                          ),
                          const SizedBox(height: AppSpacing.s4),
                          AppTextField(
                            label: 'Contact Phone',
                            urduLabel:
                                '\u{0631}\u{0627}\u{0628}\u{0637}\u{06c1} \u{0641}\u{0648}\u{0646}',
                            leadingIcon: const Icon(Icons.phone_outlined),
                            controller: _contactPhone,
                            readOnly: !canEdit,
                            keyboardType: TextInputType.phone,
                          ),
                          const SizedBox(height: AppSpacing.s4),
                          AppTextField(
                            label: 'Address',
                            urduLabel: '\u{067e}\u{062a}\u{06c1}',
                            leadingIcon: const Icon(Icons.home_outlined),
                            controller: _address,
                            readOnly: !canEdit,
                            maxLines: 2,
                          ),
                          const SizedBox(height: AppSpacing.s4),
                          AppTextField(
                            label: _platformLinked
                                ? 'Account email'
                                : 'Email (optional)',
                            urduLabel:
                                '\u{0627}\u{06cc} \u{0645}\u{06cc}\u{0644} (\u{0627}\u{062e}\u{062a}\u{06cc}\u{0627}\u{0631}\u{06cc})',
                            leadingIcon: const Icon(Icons.email_outlined),
                            controller: _contactEmail,
                            readOnly: !canEdit || _platformLinked,
                            keyboardType: TextInputType.emailAddress,
                          ),
                          if (!_platformLinked) ...[
                            const SizedBox(height: AppSpacing.s4),
                            AppDropdown<String>(
                              label: 'Maslak',
                              urduLabel: '\u{0645}\u{0633}\u{0644}\u{06a9}',
                              leadingIcon: const Icon(Icons.mosque_outlined),
                              value: _maslakId,
                              items: refs.maslak
                                  .map(
                                    (m) => DropdownMenuItem(
                                      value: m.id,
                                      child: Text(
                                        m.name,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                    ),
                                  )
                                  .toList(),
                              onChanged: canEdit
                                  ? (v) => setState(() => _maslakId = v)
                                  : null,
                              validator: (v) =>
                                  v == null ? 'Maslak is required' : null,
                            ),
                            const SizedBox(height: AppSpacing.s4),
                            AppSearchableDropdown<LocationReferenceDto>(
                              label: 'City',
                              urduLabel: 'شہر',
                              leadingIcon: const Icon(
                                Icons.location_on_outlined,
                              ),
                              value: cityLocations
                                  .where((l) => l.id == selectedCityId)
                                  .firstOrNull,
                              items: cityLocations.toList(),
                              itemLabel: (loc) => loc.city ?? '',
                              onChanged: canEdit
                                  ? (v) => setState(() => _locationId = v?.id)
                                  : null,
                              validator: (value) => value == null
                                  ? 'شہر منتخب کرنا ضروری ہے'
                                  : null,
                            ),
                            const SizedBox(height: AppSpacing.s4),
                            AppTextField(
                              label: 'Qualifications',
                              urduLabel:
                                  '\u{062a}\u{0639}\u{0644}\u{06cc}\u{0645}\u{06cc} \u{0642}\u{0627}\u{0628}\u{0644}\u{06cc}\u{062a}',
                              leadingIcon: const Icon(Icons.school_outlined),
                              controller: _qualifications,
                              readOnly: !canEdit,
                              maxLines: 3,
                              validator: (v) => AppValidators.required(
                                v,
                                fieldName: 'Qualifications',
                              ),
                            ),
                            const SizedBox(height: AppSpacing.s4),
                            AppTextField(
                              label: 'Years of Teaching Experience',
                              urduLabel:
                                  '\u{062a}\u{062f}\u{0631}\u{06cc}\u{0633}\u{06cc} \u{062a}\u{062c}\u{0631}\u{0628}\u{06c1} (\u{0633}\u{0627}\u{0644})',
                              leadingIcon: const Icon(Icons.timeline_outlined),
                              controller: _yearsExperience,
                              readOnly: !canEdit,
                              keyboardType: TextInputType.number,
                              validator: (v) {
                                if ((v ?? '').trim().isEmpty) {
                                  return 'Years of experience is required';
                                }
                                if (int.tryParse(v!.trim()) == null) {
                                  return 'Enter a valid number';
                                }
                                return null;
                              },
                            ),
                            const SizedBox(height: AppSpacing.s4),
                            AppTextField(
                              label: 'Brief Bio (optional)',
                              urduLabel:
                                  '\u{062a}\u{0639}\u{0627}\u{0631}\u{0641} (\u{0627}\u{062e}\u{062a}\u{06cc}\u{0627}\u{0631}\u{06cc})',
                              leadingIcon: const Icon(Icons.notes_outlined),
                              controller: _bio,
                              readOnly: !canEdit,
                              maxLines: 3,
                              showLanguageToggle: true,
                            ),
                          ],
                        ],
                      ),
                      const SizedBox(height: AppSpacing.s4),

                      if (_editing && staff != null) ...[
                        _AccountConnectionSection(
                          staff: staff,
                          canEdit: canEdit,
                          onChanged: _refresh,
                        ),
                        const SizedBox(height: AppSpacing.s4),
                      ],

                      _StaffEditorSectionCard(
                        icon: Icons.menu_book_outlined,
                        titleEn: 'CAN TEACH',
                        titleUr:
                            '\u{067e}\u{0691}\u{06be}\u{0627} \u{0633}\u{06a9}\u{062a}\u{0627} \u{06c1}\u{06d2}',
                        children: [
                          if (!canEdit) const _ReadOnlyNote(),
                          if (_platformLinked)
                            Text(
                              staff != null && staff.canTeachNames.isNotEmpty
                                  ? staff.canTeachNames.join(', ')
                                  : "Subjects come from the teacher's own profile.",
                              style: AppTypography.bodySmall,
                            )
                          else
                            _SubjectSelector(
                              icon: Icons.menu_book_outlined,
                              titleEn: 'Pick from the subject list',
                              titleUr:
                                  '\u{0645}\u{0636}\u{0627}\u{0645}\u{06cc}\u{0646} \u{062c}\u{0648} \u{067e}\u{0691}\u{06be}\u{0627} \u{0633}\u{06a9}\u{062a}\u{06d2} \u{06c1}\u{0648}',
                              subjects: refs.subjects,
                              selected: _capableSubjects,
                              enabled: canEdit,
                              onChanged: () => setState(() {}),
                            ),
                        ],
                      ),
                      const SizedBox(height: AppSpacing.s4),

                      if (_editing && staff != null)
                        _AssignmentsSection(
                          staff: staff,
                          canEdit: canEdit,
                          isHybrid: isHybrid,
                          track: staff.assignedTrack,
                          subjects: refs.subjects,
                          darjaLevels: refs.darjaLevels,
                          classes: classes,
                          onChanged: _refresh,
                        )
                      else
                        _StaffEditorSectionCard(
                          icon: Icons.school_outlined,
                          titleEn: 'TEACHING ASSIGNMENTS',
                          titleUr: 'تدریسی تفویض',
                          children: [
                            Text(
                              '${AppStrings.staffSaveFirst.en}\n${AppStrings.staffSaveFirst.ur}',
                              style: AppTypography.bodySmall,
                            ),
                          ],
                        ),
                      const SizedBox(height: AppSpacing.s4),

                      _StaffEditorSectionCard(
                        icon: Icons.badge_outlined,
                        titleEn: 'EMPLOYMENT',
                        titleUr:
                            '\u{0645}\u{0644}\u{0627}\u{0632}\u{0645}\u{062a}',
                        children: [
                          if (!canEdit) const _ReadOnlyNote(),

                          if (isHybrid) ...[
                            AppDropdown<String>(
                              label: 'Assigned Track',
                              urduLabel:
                                  '\u{062a}\u{0641}\u{0648}\u{06cc}\u{0636} \u{0634}\u{062f}\u{06c1} \u{0679}\u{0631}\u{06cc}\u{06a9}',
                              leadingIcon: const Icon(Icons.alt_route_rounded),
                              value: _assignedTrack,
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
                              onChanged: canEdit
                                  ? (v) => setState(
                                      () => _assignedTrack = v ?? 'madrasa',
                                    )
                                  : null,
                              validator: (v) => v == null
                                  ? 'Assigned track is required'
                                  : null,
                            ),
                            const SizedBox(height: AppSpacing.s2),
                            Text(
                              AppStrings.staffTrackHint.en,
                              style: AppTypography.caption.copyWith(
                                color: AppColors.textSecondary,
                              ),
                            ),
                            const SizedBox(height: AppSpacing.s4),
                          ],
                          AppDatePicker(
                            label: 'Date of Joining',
                            urduLabel:
                                '\u{0634}\u{0645}\u{0648}\u{0644}\u{06cc}\u{062a} \u{06a9}\u{06cc} \u{062a}\u{0627}\u{0631}\u{06cc}\u{062e}',
                            value: _startDate,
                            firstDate: DateTime(DateTime.now().year - 50),
                            lastDate: DateTime.now(),
                            onChanged: canEdit
                                ? (v) => setState(() => _startDate = v)
                                : null,
                            validator: AppValidators.joiningDate,
                          ),
                          const SizedBox(height: AppSpacing.s4),
                          if (_status == 'ended')
                            Text(
                              'Employment ended',
                              style: AppTypography.body.copyWith(
                                color: AppColors.error,
                              ),
                            )
                          else ...[
                            AppDropdown<String>(
                              label: 'Employment Status',
                              urduLabel:
                                  '\u{0645}\u{0644}\u{0627}\u{0632}\u{0645}\u{062a} \u{06a9}\u{06cc} \u{062d}\u{06cc}\u{062b}\u{06cc}\u{062a}',
                              leadingIcon: const Icon(Icons.badge_outlined),
                              value: _status,
                              items: const [
                                DropdownMenuItem(
                                  value: 'active',
                                  child: Text('فعال'),
                                ),
                                DropdownMenuItem(
                                  value: 'inactive',
                                  child: Text('غیر فعال'),
                                ),
                              ],
                              onChanged: canEdit
                                  ? (v) =>
                                        setState(() => _status = v ?? 'active')
                                  : null,
                            ),
                            const SizedBox(height: AppSpacing.s2),
                            Text(
                              AppStrings.staffInactiveHint.en,
                              style: AppTypography.caption.copyWith(
                                color: AppColors.textSecondary,
                              ),
                            ),
                          ],
                          if (refs.programmes.isNotEmpty &&
                              (!isHybrid || _assignedTrack != 'school')) ...[
                            const SizedBox(height: AppSpacing.s4),
                            _ProgrammeSelector(
                              programmes: refs.programmes,
                              selected: _programmes,
                              enabled: canEdit,
                              onChanged: () => setState(() {}),
                            ),
                          ],
                          const SizedBox(height: AppSpacing.s3),
                          SwitchListTile(
                            title: const Text('Public Visibility'),
                            subtitle: Text(
                              'When ON, this staff member\'s name and subjects appear on your madrasa\'s public profile.',
                              style: AppTypography.caption.copyWith(
                                color: AppColors.textSecondary,
                              ),
                            ),
                            secondary: Icon(
                              _publicVisibility
                                  ? Icons.visibility
                                  : Icons.visibility_off_outlined,
                              color: AppColors.primary,
                            ),
                            value: _publicVisibility,
                            onChanged: canEdit
                                ? (v) => setState(() => _publicVisibility = v)
                                : null,
                            contentPadding: EdgeInsets.zero,
                          ),
                          if (_editing && canEdit && _status != 'ended') ...[
                            const SizedBox(height: AppSpacing.s3),
                            AppOutlineButton(
                              label: 'End employment',
                              onPressed: () async {
                                final done = await _endEmployment(
                                  context,
                                  ref,
                                  widget.staffId!,
                                );
                                if (done && context.mounted) {
                                  ref.invalidate(staffListProvider);
                                  context.go(Routes.tenantStaff);
                                }
                              },
                            ),
                          ],
                        ],
                      ),
                      if (canEdit) ...[
                        const SizedBox(height: AppSpacing.s8),
                        AppPrimaryButton(
                          label: _editing ? 'Save Changes' : 'Save Staff',
                          urduLabel: _editing
                              ? '\u{062a}\u{0628}\u{062f}\u{06cc}\u{0644}\u{06cc}\u{0627}\u{06ba} \u{0645}\u{062d}\u{0641}\u{0648}\u{0638} \u{06a9}\u{0631}\u{06cc}\u{06ba}'
                              : '\u{0627}\u{0633}\u{062a}\u{0627}\u{062f} \u{0645}\u{062d}\u{0641}\u{0648}\u{0638} \u{06a9}\u{0631}\u{06cc}\u{06ba}',
                          isLoading: _saving,
                          icon: const Icon(Icons.save_outlined, size: 18),
                          onPressed: () => _save(refs.subjects),
                        ),
                        const SizedBox(height: AppSpacing.s3),
                        AppOutlineButton(
                          primary: true,
                          label: 'Cancel',
                          urduLabel:
                              '\u{0645}\u{0646}\u{0633}\u{0648}\u{062e} \u{06a9}\u{0631}\u{06cc}\u{06ba}',
                          onPressed: () => context.go(Routes.tenantStaff),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _StaffEditorSectionCard extends StatelessWidget {
  const _StaffEditorSectionCard({
    required this.icon,
    required this.titleEn,
    required this.titleUr,
    required this.children,
  });

  final IconData icon;
  final String titleEn;
  final String titleUr;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      floating: true,
      padding: const EdgeInsets.all(AppSpacing.s6),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  color: AppColors.primarySubtle,
                  borderRadius: BorderRadius.circular(AppRadius.md),
                ),
                child: Icon(icon, size: 20, color: AppColors.primary),
              ),
              const SizedBox(width: AppSpacing.s3),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      titleEn,
                      style: AppTypography.h6.copyWith(
                        color: AppColors.textSecondary,
                        letterSpacing: 0.4,
                      ),
                    ),
                    Text(
                      titleUr,
                      style: AppTypography.urduBody.copyWith(
                        color: AppColors.textSecondary,
                      ),
                      textAlign: TextAlign.right,
                      textDirection: TextDirection.rtl,
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.s4),
          Divider(height: 1, color: AppColors.primary.withValues(alpha: 0.35)),
          const SizedBox(height: AppSpacing.s4),
          ...children,
        ],
      ),
    );
  }
}
