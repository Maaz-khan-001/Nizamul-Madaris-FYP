import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/route_guards.dart';
import '../../../../core/models/reference_dto.dart';
import '../../../../core/utils/platform_file_image_provider.dart';
import '../../../../core/utils/urdu_transliteration.dart';
import '../../../../core/utils/validators.dart';
import '../../../../localization/app_strings.dart';
import '../../../../providers/app_providers.dart';
import '../../../../providers/platform_providers.dart';
import '../../../../shared/widgets/ui/ui.dart';
import '../../../../theme/app_theme_tokens.dart';
import '../../data/models/module2_dto.dart';
import '../module2_feedback.dart';
import '../providers/module2_notifier.dart';
import '../providers/tenant_notifier.dart';
import '../widgets/student_lifecycle_section.dart';
import '../widgets/student_link_section.dart';
import '../widgets/tenant_layout.dart';

class StudentEditorScreen extends ConsumerStatefulWidget {
  const StudentEditorScreen({super.key, this.studentId});

  final String? studentId;

  @override
  ConsumerState<StudentEditorScreen> createState() =>
      _StudentEditorScreenState();
}

class _StudentEditorScreenState extends ConsumerState<StudentEditorScreen> {
  final _formKey = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _nameUr = TextEditingController();
  final _identity = TextEditingController();
  final _homeAddress = TextEditingController();
  final _contactPhone = TextEditingController();
  final _guardianName = TextEditingController();
  final _guardianPhone = TextEditingController();
  final _localCode = TextEditingController();
  final _fatherName = TextEditingController();
  final _boarderNote = TextEditingController();
  String? _gender;
  bool _isBoarder = false;
  final _reason = TextEditingController();
  DateTime? _dob;
  DateTime? _admissionDate = DateTime.now();
  String _status = 'active';
  String _trackType = 'madrasa';
  String? _programmeId;
  String? _darjaId;
  String? _schoolClassId;
  String? _schoolSectionId;
  bool _bound = false;
  bool _saving = false;
  PlatformFile? _pickedPhoto;

  bool _uploadingPhoto = false;
  double _photoUploadProgress = 0;

  bool get _editing => widget.studentId != null;

  @override
  void dispose() {
    _name.dispose();
    _nameUr.dispose();
    _identity.dispose();
    _homeAddress.dispose();
    _contactPhone.dispose();
    _guardianName.dispose();
    _guardianPhone.dispose();
    _localCode.dispose();
    _fatherName.dispose();
    _boarderNote.dispose();
    _reason.dispose();
    super.dispose();
  }

  void _bind(StudentDto student) {}

  Future<void> _save(
    RegistrationReferenceData refs,
    List<SchoolClassDto> classes, {
    StudentDto? baseline,
  }) async {}

  Future<void> _pickPhoto() async {}

  @override
  Widget build(BuildContext context) {
    final rbac = ref.watch(rbacProvider);
    final refsAsync = ref.watch(registrationReferenceDataProvider);
    final classAsync = ref.watch(schoolClassListProvider);
    final studentAsync = _editing
        ? ref.watch(studentDetailProvider(widget.studentId!))
        : const AsyncValue<StudentDto?>.data(null);

    if (!rbac.canViewStudents) {
      return const AppErrorState(
        title: 'Access denied',
        subtitle: 'Student records are not available for this role.',
      );
    }

    return refsAsync.when(
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (e, _) => AppErrorState(
        title: 'Reference data unavailable',
        subtitle: Module2Feedback.load(e, record: 'reference data'),
      ),
      data: (refs) {
        final classes = classAsync.asData?.value ?? const <SchoolClassDto>[];
        final profile = ref.watch(tenantProfileProvider).asData?.value;
        final isHybrid =
            profile?.isHybrid ?? ref.watch(rbacProvider).isHybridTenant;
        final darjaOptions = _darjaOptionsForProgramme(refs.darjaLevels);
        final cnicRequired = _isDarsENizamiProgramme(refs.programmes);

        return studentAsync.when(
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (e, _) => AppErrorState(
            title: 'Could not load student',
            subtitle: Module2Feedback.load(e, record: 'student'),
          ),
          data: (student) {
            if (student != null) _bind(student);
            final pickedPhotoProvider = platformFileImageProvider(_pickedPhoto);
            final canEdit = rbac.canManageStudents;
            final showMadrasaEnrollment =
                !_editing && (_trackType == 'madrasa' || _trackType == 'both');
            final showSchoolEnrollment =
                !_editing && (_trackType == 'school' || _trackType == 'both');

            return Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  TenantSubpageHeader(
                    fallbackRoute: Routes.tenantStudents,
                    titleEn: _editing
                        ? (_name.text.isEmpty ? 'Student' : _name.text)
                        : 'Add New Student',
                    titleUr: _editing
                        ? (_nameUr.text.trim().isEmpty
                              ? null
                              : _nameUr.text.trim())
                        : 'نیا طالب علم شامل کریں',
                    subtitleEn:
                        _editing && (student?.publicId.isNotEmpty ?? false)
                        ? 'Student ID: ${student!.publicId}'
                        : null,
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
                          _EditorSectionCard(
                            icon: Icons.account_circle_outlined,
                            titleEn: 'PROFILE PHOTO',
                            titleUr: 'پروفائل تصویر',
                            children: [
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.center,
                                children: [
                                  CircleAvatar(
                                    radius: 52,
                                    backgroundColor: AppColors.primarySubtle,
                                    backgroundImage:
                                        pickedPhotoProvider ??
                                        ((student?.photoUrl?.isNotEmpty ??
                                                false)
                                            ? NetworkImage(student!.photoUrl!)
                                            : null),
                                    child:
                                        pickedPhotoProvider == null &&
                                            !(student?.photoUrl?.isNotEmpty ??
                                                false)
                                        ? const Icon(
                                            Icons.person_outline_rounded,
                                            size: 46,
                                            color: AppColors.primary,
                                          )
                                        : null,
                                  ),
                                  if (canEdit) ...[
                                    const SizedBox(height: AppSpacing.s3),
                                    AppOutlineButton(
                                      label: 'Upload Photo',
                                      urduLabel: 'تصویر اپ لوڈ کریں',
                                      isSmall: true,
                                      onPressed: _saving ? null : _pickPhoto,
                                    ),
                                    if (_uploadingPhoto) ...[
                                      const SizedBox(height: AppSpacing.s3),
                                      SizedBox(
                                        width: 220,
                                        child: LinearProgressIndicator(
                                          value: _photoUploadProgress,
                                        ),
                                      ),
                                      const SizedBox(height: AppSpacing.s1),
                                      Text(
                                        'تصویر اپ لوڈ ہو رہی ہے ${(_photoUploadProgress * 100).round()}٪',
                                        style: AppTypography.urduLabel,
                                        textDirection: TextDirection.rtl,
                                      ),
                                    ],
                                  ],
                                ],
                              ),
                            ],
                          ),
                          const SizedBox(height: AppSpacing.s4),
                          if (_editing && student != null) ...[
                            _StudentEditorSummary(student: student),
                            const SizedBox(height: AppSpacing.s4),
                          ],

                          _EditorSectionCard(
                            icon: Icons.badge_outlined,
                            titleEn: 'IDENTITY',
                            titleUr: 'شناخت',
                            children: [
                              AppTextField(
                                label: 'Full Name',
                                urduLabel: 'پورا نام',
                                leadingIcon: const Icon(
                                  Icons.person_outline_rounded,
                                ),
                                controller: _name,
                                readOnly: !canEdit,
                                textInputAction: TextInputAction.next,
                                validator: (v) => AppValidators.personName(
                                  v,
                                  fieldName: 'Full name',
                                ),
                                onChanged: (v) {
                                  if (canEdit) {
                                    final autoUr = UrduTransliteration.toUrdu(
                                      v,
                                    );
                                    if (autoUr.isNotEmpty) {
                                      _nameUr.text = autoUr;
                                    }
                                  }
                                  setState(() {});
                                },
                              ),
                              const SizedBox(height: AppSpacing.s4),
                              AppTextField(
                                label: 'Full Name (Urdu)',
                                urduLabel: 'پورا نام اردو میں',
                                controller: _nameUr,
                                readOnly: !canEdit,
                                textDirection: TextDirection.rtl,
                                validator: (v) =>
                                    AppValidators.optionalPersonName(
                                      v,
                                      fieldName: 'Urdu name',
                                    ),
                                onChanged: (v) {
                                  if (canEdit && _name.text.trim().isEmpty) {
                                    final autoEn =
                                        UrduTransliteration.toEnglish(v);
                                    if (autoEn.isNotEmpty) {
                                      _name.text = autoEn;
                                    }
                                  }
                                  setState(() {});
                                },
                              ),
                              const SizedBox(height: AppSpacing.s4),
                              AppTextField(
                                label: AppStrings.studentFatherName.en,
                                urduLabel: AppStrings.studentFatherName.ur,
                                leadingIcon: const Icon(
                                  Icons.person_outline_rounded,
                                ),
                                controller: _fatherName,
                                readOnly: !canEdit,
                                textInputAction: TextInputAction.next,
                                validator: (v) =>
                                    (v == null || v.trim().isEmpty)
                                    ? AppStrings.studentFatherRequired.en
                                    : null,
                                onChanged: (_) => setState(() {}),
                              ),
                              const SizedBox(height: AppSpacing.s4),
                              BilingualLabel(
                                english: AppStrings.studentGender.en,
                                urdu: AppStrings.studentGender.ur,
                              ),
                              const SizedBox(height: AppSpacing.s2),
                              Wrap(
                                spacing: AppSpacing.s2,
                                runSpacing: AppSpacing.s2,
                                children: [
                                  for (final option in [
                                    ('male', AppStrings.studentGenderMale),
                                    ('female', AppStrings.studentGenderFemale),
                                  ])
                                    AppSelectionChip(
                                      label: option.$2.en,
                                      selected: _gender == option.$1,
                                      onSelected: () {
                                        if (!canEdit) return;
                                        setState(
                                          () => _gender = _gender == option.$1
                                              ? null
                                              : option.$1,
                                        );
                                      },
                                    ),
                                ],
                              ),
                              const SizedBox(height: AppSpacing.s4),
                              SwitchListTile(
                                contentPadding: EdgeInsetsDirectional.zero,
                                title: Text(AppStrings.studentBoarder.en),
                                subtitle: Text(
                                  AppStrings.studentBoarder.ur,
                                  textDirection: TextDirection.rtl,
                                ),
                                value: _isBoarder,
                                onChanged: canEdit
                                    ? (v) => setState(() => _isBoarder = v)
                                    : null,
                              ),
                              if (_isBoarder) ...[
                                const SizedBox(height: AppSpacing.s2),
                                AppTextField(
                                  label: AppStrings.studentBoarderNote.en,
                                  urduLabel: AppStrings.studentBoarderNote.ur,
                                  controller: _boarderNote,
                                  readOnly: !canEdit,
                                  textInputAction: TextInputAction.next,
                                ),
                              ],
                              const SizedBox(height: AppSpacing.s4),
                              AppTextField(
                                label: 'CNIC (18+) / B-Form (under 18)',
                                urduLabel: 'شناختی کارڈ / ب فارم',
                                leadingIcon: const Icon(
                                  Icons.credit_card_outlined,
                                ),
                                helperText: _editing
                                    ? 'Leave blank unless changing identity. A reason is required.'
                                    : AppStrings.studentOptionalIdentityHelp.en,
                                hint: 'XXXXX-XXXXXXX-X',
                                controller: _identity,
                                readOnly: !canEdit,
                                keyboardType: TextInputType.number,
                                textInputAction: TextInputAction.next,
                                validator: (v) => AppValidators.cnicOrBform(
                                  v,
                                  required: false,
                                ),
                                onChanged: (_) => setState(() {}),
                              ),
                              const SizedBox(height: AppSpacing.s4),
                              AppDatePicker(
                                label: 'Date of Birth',
                                urduLabel: 'تاریخ پیدائش',
                                value: _dob,
                                firstDate: DateTime(DateTime.now().year - 120),
                                lastDate: DateTime.now().subtract(
                                  const Duration(days: 1),
                                ),
                                onChanged: canEdit
                                    ? (v) => setState(() => _dob = v)
                                    : null,
                                validator: AppValidators.dateOfBirth,
                              ),
                              const SizedBox(height: AppSpacing.s4),
                              AppTextField(
                                label: 'Local Student Code',
                                urduLabel: 'مقامی طالب علم کوڈ',
                                leadingIcon: const Icon(Icons.tag_rounded),
                                helperText:
                                    "Your institution's internal student ID, if used.",
                                controller: _localCode,
                                readOnly: !canEdit,
                                textInputAction: TextInputAction.next,
                                validator: AppValidators.optionalLocalCode,
                                onChanged: (_) => setState(() {}),
                              ),
                            ],
                          ),
                          const SizedBox(height: AppSpacing.s4),

                          _EditorSectionCard(
                            icon: Icons.school_outlined,
                            titleEn: 'ENROLLMENT',
                            titleUr: 'داخلہ',
                            children: [
                              if (!_editing) ...[
                                if (isHybrid)
                                  AppDropdown<String>(
                                    label: 'Enrolled Track',
                                    urduLabel: 'داخلہ شدہ ٹریک',
                                    value: _trackType,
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
                                        ? (v) => setState(() {
                                            _trackType = v ?? 'madrasa';
                                            if (_trackType == 'school') {
                                              _programmeId = null;
                                              _darjaId = null;
                                            }
                                            if (_trackType == 'madrasa') {
                                              _schoolClassId = null;
                                            }
                                          })
                                        : null,
                                  )
                                else
                                  _ReadOnlyTrackChip(
                                    label: 'Madrasa Track',
                                    urduLabel: 'مدرسہ ٹریک',
                                  ),
                                if (showMadrasaEnrollment) ...[
                                  const SizedBox(height: AppSpacing.s4),
                                  if (refs.programmes.isEmpty)
                                    Padding(
                                      padding: const EdgeInsets.only(
                                        bottom: AppSpacing.s3,
                                      ),
                                      child: Text(
                                        'Programme list is not available yet. '
                                        'Please contact your administrator.',
                                        style: AppTypography.bodySmall.copyWith(
                                          color: AppColors.warning,
                                        ),
                                      ),
                                    ),
                                  AppDropdown<String>(
                                    label: 'Enrolled Programme',
                                    urduLabel: 'داخلہ شدہ پروگرام',
                                    hint: refs.programmes.isEmpty
                                        ? 'No programmes available'
                                        : 'Select programme',
                                    value:
                                        refs.programmes.any(
                                          (p) => p.id == _programmeId,
                                        )
                                        ? _programmeId
                                        : null,
                                    items: [
                                      for (final programme in refs.programmes)
                                        DropdownMenuItem(
                                          value: programme.id,
                                          child: Text(programme.name),
                                        ),
                                    ],
                                    onChanged:
                                        canEdit && refs.programmes.isNotEmpty
                                        ? (v) => setState(() {
                                            _programmeId = v;
                                            if (!_isDarsENizamiProgramme(
                                              refs.programmes,
                                            )) {
                                              _darjaId = null;
                                              return;
                                            }
                                            final validDarja = refs.darjaLevels
                                                .where(
                                                  (d) =>
                                                      (d.programmeId == v ||
                                                          d
                                                              .programmeId
                                                              .isEmpty) &&
                                                      d.id == _darjaId,
                                                )
                                                .isNotEmpty;
                                            if (!validDarja) _darjaId = null;
                                          })
                                        : null,
                                    validator: (v) => v == null
                                        ? 'Programme is required'
                                        : null,
                                  ),

                                  if (showMadrasaEnrollment &&
                                      cnicRequired) ...[
                                    const SizedBox(height: AppSpacing.s4),
                                    Row(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.end,
                                      children: [
                                        Expanded(
                                          child: AppDropdown<String>(
                                            label: 'Enrolled Darja',
                                            urduLabel: 'داخلہ شدہ درجہ',
                                            hint: darjaOptions.isEmpty
                                                ? 'No darja added yet'
                                                : 'Select darja',
                                            value:
                                                darjaOptions.any(
                                                  (d) => d.id == _darjaId,
                                                )
                                                ? _darjaId
                                                : null,
                                            items: [
                                              for (final darja in darjaOptions)
                                                DropdownMenuItem(
                                                  value: darja.id,
                                                  child: Text(
                                                    darja.localizedTitle,
                                                  ),
                                                ),
                                            ],
                                            onChanged:
                                                canEdit &&
                                                    darjaOptions.isNotEmpty
                                                ? (v) => setState(
                                                    () => _darjaId = v,
                                                  )
                                                : null,
                                            validator: (v) => v == null
                                                ? (darjaOptions.isEmpty
                                                      ? 'No Darja is available for this programme'
                                                      : 'Darja is required')
                                                : null,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ],
                                ],
                                if (showSchoolEnrollment) ...[
                                  const SizedBox(height: AppSpacing.s4),
                                  Builder(
                                    builder: (context) {
                                      final scopes = schoolClassScopes(classes);
                                      final selectedScopeKey = scopes
                                          .where(
                                            (s) =>
                                                s.schoolClass.id ==
                                                    _schoolClassId &&
                                                s.section?.id ==
                                                    _schoolSectionId,
                                          )
                                          .map((s) => s.key)
                                          .firstOrNull;
                                      return AppDropdown<String>(
                                        label: 'Enrolled Class',
                                        urduLabel: 'داخلہ شدہ کلاس',
                                        hint: 'Select class',
                                        value: selectedScopeKey,
                                        items: [
                                          for (final scope in scopes)
                                            DropdownMenuItem(
                                              value: scope.key,
                                              child: Text(scope.label),
                                            ),
                                        ],
                                        onChanged: canEdit
                                            ? (v) => setState(() {
                                                if (v != null) {
                                                  final scope = scopes
                                                      .firstWhere(
                                                        (s) => s.key == v,
                                                      );
                                                  _schoolClassId =
                                                      scope.schoolClass.id;
                                                  _schoolSectionId =
                                                      scope.section?.id;
                                                }
                                              })
                                            : null,
                                        validator: (v) => v == null
                                            ? 'Class is required'
                                            : null,
                                      );
                                    },
                                  ),
                                ],
                                const SizedBox(height: AppSpacing.s4),
                              ],
                              AppDatePicker(
                                label: 'Date of Admission',
                                urduLabel: 'داخلے کی تاریخ',
                                value: _admissionDate,
                                firstDate: DateTime(DateTime.now().year - 50),
                                lastDate: DateTime.now(),
                                onChanged: canEdit
                                    ? (v) => setState(() => _admissionDate = v)
                                    : null,
                                validator: AppValidators.admissionDate,
                              ),
                              const SizedBox(height: AppSpacing.s4),
                              if (_status == 'withdrawn' ||
                                  _status == 'graduated')
                                Text(
                                  '${_status == 'graduated' ? AppStrings.lifecycleKindGraduated.en : AppStrings.lifecycleKindWithdrawn.en} (${_status == 'graduated' ? AppStrings.lifecycleKindGraduated.ur : AppStrings.lifecycleKindWithdrawn.ur})',
                                  style: AppTypography.bodySmall,
                                )
                              else
                                AppDropdown<String>(
                                  label: 'Enrollment Status',
                                  urduLabel: 'داخلہ کی حیثیت',
                                  value: _status,
                                  items: const [
                                    DropdownMenuItem(
                                      value: 'active',
                                      child: Text('Active / فعال'),
                                    ),
                                    DropdownMenuItem(
                                      value: 'inactive',
                                      child: Text('Inactive / غیر فعال'),
                                    ),
                                  ],
                                  onChanged: canEdit
                                      ? (v) => setState(
                                          () => _status = v ?? 'active',
                                        )
                                      : null,
                                ),
                            ],
                          ),
                          const SizedBox(height: AppSpacing.s4),

                          _EditorSectionCard(
                            icon: Icons.home_outlined,
                            titleEn: 'CONTACT INFORMATION',
                            titleUr: 'رابطہ معلومات',
                            children: [
                              AppTextField(
                                label: 'Home Address',
                                urduLabel: 'گھر کا پتہ',
                                leadingIcon: const Icon(
                                  Icons.location_on_outlined,
                                ),
                                controller: _homeAddress,
                                readOnly: !canEdit,
                                maxLines: 3,
                                textInputAction: TextInputAction.next,
                                validator: AppValidators.homeAddress,
                                onChanged: (_) => setState(() {}),
                              ),
                              const SizedBox(height: AppSpacing.s4),
                              AppTextField(
                                label: 'Contact Phone',
                                urduLabel: 'رابطہ فون',
                                leadingIcon: const Icon(Icons.phone_outlined),
                                hint: '03XXXXXXXXX',
                                controller: _contactPhone,
                                readOnly: !canEdit,
                                keyboardType: TextInputType.phone,
                                textInputAction: TextInputAction.next,
                                validator: (v) => AppValidators.requiredPhone(
                                  v,
                                  fieldName: 'Contact phone',
                                ),
                                onChanged: (_) => setState(() {}),
                              ),
                            ],
                          ),
                          const SizedBox(height: AppSpacing.s4),

                          _EditorSectionCard(
                            icon: Icons.family_restroom_outlined,
                            titleEn: 'PARENT / GUARDIAN',
                            titleUr: 'والد / سرپرست',
                            children: [
                              AppTextField(
                                label: 'Parent / Guardian Full Name',
                                urduLabel: 'والد / سرپرست کا پورا نام',
                                leadingIcon: const Icon(
                                  Icons.person_outline_rounded,
                                ),
                                controller: _guardianName,
                                readOnly: !canEdit,
                                textInputAction: TextInputAction.next,
                                validator: (v) =>
                                    AppValidators.optionalPersonName(
                                      v,
                                      fieldName: 'Guardian name',
                                    ),
                                onChanged: (_) => setState(() {}),
                              ),
                              const SizedBox(height: AppSpacing.s4),
                              AppTextField(
                                label: 'Parent / Guardian Phone',
                                urduLabel: 'والد / سرپرست کا فون',
                                leadingIcon: const Icon(Icons.phone_outlined),
                                hint: '03XXXXXXXXX',
                                controller: _guardianPhone,
                                readOnly: !canEdit,
                                keyboardType: TextInputType.phone,
                                textInputAction: TextInputAction.done,
                                validator: AppValidators.optionalPakistanPhone,
                                onChanged: (_) => setState(() {}),
                              ),
                            ],
                          ),

                          if (_editing && widget.studentId != null) ...[
                            const SizedBox(height: AppSpacing.s4),
                            AppCard(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                children: [
                                  Text(
                                    'ACADEMIC PORTFOLIO / پورٹفولیو',
                                    style: AppTypography.caption.copyWith(
                                      color: AppColors.textTertiary,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                  const SizedBox(height: AppSpacing.s3),
                                  AppOutlineButton(
                                    label: 'View Student Portfolio',
                                    urduLabel: 'پورٹفولیو دیکھیں',
                                    icon: const Icon(
                                      Icons.person_pin_rounded,
                                      size: 18,
                                    ),
                                    onPressed: () => context.go(
                                      Routes.tenantStudentPortfolio(
                                        widget.studentId!,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],

                          if (_editing && student != null) ...[
                            const SizedBox(height: AppSpacing.s4),
                            StudentLifecycleSection(
                              student: student,
                              canEdit: canEdit,
                              isHybrid: isHybrid,
                              darjas: refs.darjaLevels,
                              classes: classes,
                              onChanged: () => setState(() {
                                _bound = false;
                              }),
                            ),
                            const SizedBox(height: AppSpacing.s4),
                            StudentLinkSection(
                              student: student,
                              canEdit: canEdit,
                            ),
                          ],

                          if (canEdit && _editing) ...[
                            const SizedBox(height: AppSpacing.s4),
                            AppTextField(
                              label: 'Identity Change Reason',
                              urduLabel: 'شناختی تبدیلی کی وجہ',
                              leadingIcon: const Icon(Icons.notes_outlined),
                              controller: _reason,
                              readOnly: !canEdit,
                              maxLines: 3,
                              helperText:
                                  'Required when name, CNIC/B-Form, or DOB changes.',
                            ),
                          ],

                          if (canEdit) ...[
                            const SizedBox(height: AppSpacing.s8),
                            if (_editing) ...[
                              AppPrimaryButton(
                                label: 'Save Changes',
                                urduLabel: 'تبدیلیاں محفوظ کریں',
                                isLoading: _saving,
                                icon: const Icon(Icons.save_outlined, size: 18),
                                onPressed: () =>
                                    _save(refs, classes, baseline: student),
                              ),
                            ] else ...[
                              AppPrimaryButton(
                                label: 'Save Student',
                                urduLabel: 'طالب علم محفوظ کریں',
                                isLoading: _saving,
                                icon: const Icon(Icons.save_outlined, size: 18),
                                onPressed: () =>
                                    _save(refs, classes, baseline: student),
                              ),
                            ],
                            const SizedBox(height: AppSpacing.s3),
                            Center(
                              child: AppTextButton(
                                label: 'Cancel',
                                urduLabel: 'منسوخ کریں',
                                onPressed: _cancel,
                              ),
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
      },
    );
  }

  bool _isDarsENizamiProgramme(List<ReferenceItemDto> programmes) {
    return false;
  }

  Future<void> _cancel() async {}

  List<DarjaReferenceDto> _darjaOptionsForProgramme(
    List<DarjaReferenceDto> all,
  ) {
    return [];
  }
}

class _StudentEditorSummary extends StatelessWidget {
  const _StudentEditorSummary({required this.student});

  final StudentDto student;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              CircleAvatar(
                radius: 32,
                backgroundColor: AppColors.primarySubtle,
                child: Text(
                  _initials(student.fullName),
                  style: AppTypography.h4.copyWith(color: AppColors.primary),
                ),
              ),
              const SizedBox(width: AppSpacing.s4),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(student.fullName, style: AppTypography.h4),
                    const SizedBox(height: AppSpacing.s2),
                    Wrap(
                      spacing: AppSpacing.s2,
                      runSpacing: AppSpacing.s2,
                      children: [
                        AppStatusBadge(
                          label: _titleCase(student.enrollmentStatus),
                          type: _statusBadge(student.enrollmentStatus),
                        ),
                        AppStatusBadge(
                          label: student.linkedUserId == null
                              ? 'Account Not Linked'
                              : 'Account Linked',
                          type: student.linkedUserId == null
                              ? BadgeType.inactive
                              : BadgeType.success,
                        ),
                        if (student.hasIdentity)
                          const AppStatusBadge(
                            label: 'Identity Stored',
                            type: BadgeType.info,
                          ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
          if (student.enrollments.isNotEmpty) ...[
            const SizedBox(height: AppSpacing.s4),
            Wrap(
              spacing: AppSpacing.s2,
              runSpacing: AppSpacing.s2,
              children: student.enrollments
                  .map(
                    (e) => Chip(
                      label: Text(_enrollmentChip(e)),
                      visualDensity: VisualDensity.compact,
                    ),
                  )
                  .toList(),
            ),
          ],
        ],
      ),
    );
  }

  String _enrollmentChip(StudentEnrollmentDto e) {
    if (e.trackType == 'school') {
      return 'School ? ${e.schoolClassName ?? 'Class not set'}';
    }
    return 'Madrasa ? ${e.programmeName ?? 'Programme'} ${e.darjaName ?? ''}'
        .trim();
  }
}

class _EditorSectionCard extends StatelessWidget {
  const _EditorSectionCard({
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
          const Divider(height: 1, color: AppColors.borderDefault),
          const SizedBox(height: AppSpacing.s4),
          ...children,
        ],
      ),
    );
  }
}

class _ReadOnlyTrackChip extends StatelessWidget {
  const _ReadOnlyTrackChip({required this.label, required this.urduLabel});

  final String label;
  final String urduLabel;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          'Enrolled Track',
          style: AppTypography.formLabel.copyWith(
            color: AppColors.textSecondary,
          ),
        ),
        Text(
          urduLabel,
          style: AppTypography.urduLabel.copyWith(
            color: AppColors.textSecondary,
          ),
          textAlign: TextAlign.right,
          textDirection: TextDirection.rtl,
        ),
        const SizedBox(height: AppSpacing.s2),
        Container(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.s3,
            vertical: AppSpacing.s2,
          ),
          decoration: BoxDecoration(
            color: AppColors.primarySubtle,
            borderRadius: BorderRadius.circular(AppRadius.pill),
          ),
          child: Wrap(
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: AppSpacing.s2,
            runSpacing: AppSpacing.s1,
            children: [
              const Icon(
                Icons.mosque_outlined,
                size: 16,
                color: AppColors.primary,
              ),
              Text(
                label,
                style: AppTypography.bodySmall.copyWith(
                  color: AppColors.primary,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

String _initials(String name) =>
    name.trim().isEmpty ? '?' : name.trim().characters.first;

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
  'rejected' || 'removed' => BadgeType.error,
  'draft' => BadgeType.draft,
  _ => BadgeType.warning,
};
