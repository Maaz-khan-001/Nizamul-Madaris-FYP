import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/route_guards.dart';

import '../../../../core/enums/app_enums.dart';
import '../../../../core/models/reference_dto.dart';
import '../../../../core/utils/board_name.dart';
import '../../../../core/utils/validators.dart';
import '../../../../features/auth/presentation/widgets/auth_bilingual_widgets.dart';
import '../../../../providers/app_providers.dart';
import '../../../../providers/platform_providers.dart';
import '../../../../shared/widgets/ui/ui.dart';
import '../module2_feedback.dart';
import '../../../../theme/app_theme_tokens.dart';
import '../../data/models/madrasa_profile_dto.dart';
import '../../data/models/module2_dto.dart';
import '../providers/tenant_notifier.dart';
import '../widgets/tenant_subpage_header.dart';
import '../../../../shared/widgets/form_pickers.dart';

part 'institution_profile_editor_sections.dart';

const _descriptionUrMaxLength = 500;

Icon _fieldIcon(IconData icon) => Icon(icon, color: AppColors.primary);

TextStyle get _primaryUrduTitleStyle =>
    AppTypography.urduHeading.copyWith(color: AppColors.primary, fontSize: 18);

TextStyle get _primaryUrduLabelStyle => AppTypography.urduLabel.copyWith(
  color: AppColors.primary,
  fontWeight: FontWeight.w400,
);

class _AdmissionSettings {
  const _AdmissionSettings({
    this.acceptingApplications = false,
    this.lastDate,
    this.entryTestDate,
    this.requiredDocuments = const [],
  });

  final bool acceptingApplications;
  final DateTime? lastDate;
  final DateTime? entryTestDate;
  final List<String> requiredDocuments;

  static DateTime? _parseDate(Object? value) {
    if (value == null) return null;
    if (value is String && value.isNotEmpty) {
      return DateTime.tryParse(value);
    }
    return null;
  }

  static String _formatDate(DateTime date) =>
      '${date.year.toString().padLeft(4, '0')}-'
      '${date.month.toString().padLeft(2, '0')}-'
      '${date.day.toString().padLeft(2, '0')}';

  static _AdmissionSettings fromRaw(String? raw) {
    throw UnimplementedError();
  }

  String toJson() => jsonEncode({
    'accepting_applications': acceptingApplications,
    if (lastDate != null) 'last_date': _formatDate(lastDate!),
    if (entryTestDate != null) 'entry_test_date': _formatDate(entryTestDate!),
    'required_documents': requiredDocuments,
  });

  _AdmissionSettings copyWith({
    bool? acceptingApplications,
    DateTime? lastDate,
    DateTime? entryTestDate,
    List<String>? requiredDocuments,
    bool clearLastDate = false,
    bool clearEntryTestDate = false,
  }) {
    return _AdmissionSettings(
      acceptingApplications:
          acceptingApplications ?? this.acceptingApplications,
      lastDate: clearLastDate ? null : (lastDate ?? this.lastDate),
      entryTestDate: clearEntryTestDate
          ? null
          : (entryTestDate ?? this.entryTestDate),
      requiredDocuments: requiredDocuments ?? this.requiredDocuments,
    );
  }
}

class InstitutionProfileEditorScreen extends ConsumerStatefulWidget {
  const InstitutionProfileEditorScreen({super.key});

  @override
  ConsumerState<InstitutionProfileEditorScreen> createState() =>
      _InstitutionProfileEditorScreenState();
}

class _InstitutionProfileEditorScreenState
    extends ConsumerState<InstitutionProfileEditorScreen> {
  final _formKey = GlobalKey<FormState>();
  MadrasaProfileDto? _baseline;
  InstitutionType? _institutionType;
  bool? _availabilityOpen;
  int? _foundingYearValue;
  String? _selectedMaslakId;
  Set<String> _selectedCategoryIds = {};
  String? _selectedCity;
  String? _locationId;

  final _name = TextEditingController();
  final _nameUrdu = TextEditingController();
  final _customMaslak = TextEditingController();
  final _fullAddress = TextEditingController();
  final _board = TextEditingController();
  final _headName = TextEditingController();
  final _headPhone = TextEditingController();
  final _phone = TextEditingController();
  final _whatsapp = TextEditingController();
  final _email = TextEditingController();
  final _descriptionUr = TextEditingController();
  _AdmissionSettings _admissionSettings = const _AdmissionSettings();
  String _baselineAdmissionJson = '';
  int _descriptionUrLength = 0;
  List<ProfileDocumentDto> _documents = [];
  List<ProfileDocumentDto> _galleryPhotos = [];
  final Map<String, Uint8List> _galleryPreviewBytes = {};
  String? _logoFileId;
  String? _logoUrl;
  Uint8List? _logoBytes;
  bool _uploadingDocument = false;
  bool _uploadingLogo = false;
  bool _uploadingGallery = false;
  bool _dirty = false;
  bool _saving = false;
  int _currentStep = 0;
  bool _formSubmitted = false;
  final ScrollController _stepperController = ScrollController();

  void _scrollToStep(int step) {}

  void _onStepContinue(bool canEdit, RegistrationReferenceData? refs) {}

  void _onStepCancel() {
    if (_currentStep > 0) {
      _scrollToStep(_currentStep - 1);
    }
  }

  @override
  void initState() {
    super.initState();
    _descriptionUrLength = _descriptionUr.text.characters.length;
    _descriptionUr.addListener(_onDescriptionUrChanged);
  }

  void _onDescriptionUrChanged() {
    final nextLength = _descriptionUr.text.characters.length;
    if (nextLength == _descriptionUrLength) return;
    setState(() => _descriptionUrLength = nextLength);
  }

  @override
  void dispose() {
    _name.dispose();
    _nameUrdu.dispose();
    _customMaslak.dispose();
    _fullAddress.dispose();
    _board.dispose();
    _headName.dispose();
    _headPhone.dispose();
    _phone.dispose();
    _whatsapp.dispose();
    _email.dispose();
    _descriptionUr.removeListener(_onDescriptionUrChanged);
    _descriptionUr.dispose();
    _stepperController.dispose();
    super.dispose();
  }

  String? _profileCity(MadrasaProfileDto profile) {
    final city = profile.location?.city.trim() ?? '';
    if (city.isNotEmpty) return city;
    final district = profile.location?.district.trim() ?? '';
    return district.isEmpty ? null : district;
  }

  String _locationCity(LocationReferenceDto l) {
    final city = l.city?.trim() ?? '';
    return city.isEmpty ? l.district : city;
  }

  List<String> _cities(List<LocationReferenceDto> locations) {
    return [];
  }

  void _syncLocationId(List<LocationReferenceDto> locations) {}

  void _bind(MadrasaProfileDto profile) {
    if (_baseline?.id == profile.id) return;
    _applyProfileState(profile);
  }

  void _applyProfileState(MadrasaProfileDto profile) {}

  String? _baselineMaslakId(
    RegistrationReferenceData refs,
    MadrasaProfileDto profile,
  ) {
    return null;
  }

  void _ensureMaslakSelection(
    RegistrationReferenceData refs,
    MadrasaProfileDto profile,
  ) {
    if (_selectedMaslakId != null) return;
    final id = _baselineMaslakId(refs, profile);
    if (id != null) _selectedMaslakId = id;
  }

  bool _isOtherMaslakSelected(RegistrationReferenceData refs) {
    return false;
  }

  void _markDirty() {
    if (!_dirty) setState(() => _dirty = true);
  }

  bool _categoryIdsChanged(MadrasaProfileDto base) {
    final baseline = base.categories.map((c) => c.id).toSet();
    return !_setEquals(baseline, _selectedCategoryIds);
  }

  bool _setEquals(Set<String> a, Set<String> b) {
    if (a.length != b.length) return false;
    for (final id in a) {
      if (!b.contains(id)) return false;
    }
    return true;
  }

  bool _galleryChanged(MadrasaProfileDto base) {
    final baseline = base.galleryPhotos.map((photo) => photo.id).toSet();
    final current = _galleryPhotos.map((photo) => photo.id).toSet();
    return !_setEquals(baseline, current);
  }

  bool _logoChanged(MadrasaProfileDto base) => _logoFileId != base.logoFileId;

  bool _documentsChanged(MadrasaProfileDto base) {
    final baseline = base.registrationDocuments.map((d) => d.id).toSet();
    final current = _documents.map((d) => d.id).toSet();
    return !_setEquals(baseline, current);
  }

  MadrasaProfileUpdateRequest _buildPatch(RegistrationReferenceData refs) {
    throw UnimplementedError();
  }

  Future<bool> _confirmHybridDowngrade() async {
    return false;
  }

  Future<bool> _confirmHybridUpgrade() async {
    return false;
  }

  Future<void> _onInstitutionTypeChanged(InstitutionType next) async {}

  Future<void> _pickLogo() async {}

  Future<void> _pickGalleryPhoto() async {}

  void _removeGalleryPhoto(String id) {
    setState(() {
      _galleryPhotos.removeWhere((photo) => photo.id == id);
      _galleryPreviewBytes.remove(id);
    });
    _markDirty();
  }

  void _reorderGalleryPhoto(int oldIndex, int newIndex) {}

  void _updateAdmissionSettings(_AdmissionSettings next) {
    setState(() => _admissionSettings = next);
    _markDirty();
  }

  Future<void> _promptRequiredDocument() async {}

  Future<void> _pickDocument() async {}

  void _removeDocument(String id) {
    setState(() => _documents.removeWhere((document) => document.id == id));
    _markDirty();
  }

  Future<void> _viewDocument(String id) async {}

  Future<void> _downloadDocument(String id) async {}

  Future<void> _requestExit() async {}

  Future<void> _deleteDarja(DarjaReferenceDto _) async {}

  Future<void> _manageSchoolClass({SchoolClassDto? schoolClass}) async {}

  bool _validateFieldFormats() {
    return false;
  }

  Future<void> _save(bool canEdit, RegistrationReferenceData refs) async {}

  @override
  Widget build(BuildContext context) {
    final profileAsync = ref.watch(tenantProfileProvider);
    final refsAsync = ref.watch(registrationReferenceDataProvider);
    final boardsAsync = ref.watch(boardReferenceProvider);
    final syllabusAsync = ref.watch(tenantSyllabusProvider);
    final rbac = ref.watch(rbacProvider);

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _requestExit();
      },
      child: profileAsync.when(
        loading: () => const _ProfileEditorSkeleton(),
        error: (e, _) => AppErrorState(
          title: 'Could not load profile',
          subtitle: Module2Feedback.load(e, record: 'institution profile'),
          onRetry: () => ref.invalidate(tenantProfileProvider),
        ),
        data: (profile) {
          if (profile == null) {
            return const Center(child: Text('Profile not available.'));
          }
          _bind(profile);
          final canManage = rbac.isOwnerAdmin;
          final canEdit =
              canManage &&
              !rbac.isTenantWriteLocked &&
              !profile.isTenantWriteLocked;
          final refs = refsAsync.asData?.value;
          const schoolClassesAsync = AsyncValue<List<SchoolClassDto>>.data([]);
          final boards =
              boardsAsync.asData?.value ??
              refs?.boards ??
              const <ReferenceItemDto>[];
          final media = MediaQuery.of(context);
          final compactSteps =
              media.size.width < 420 || media.textScaler.scale(16) > 21;
          if (refs != null) _ensureMaslakSelection(refs, profile);

          return Column(
            children: [
              TenantSubpageHeader(
                fallbackRoute: Routes.tenantProfile,
                titleEn: 'Edit Profile',
                titleUr:
                    '\u{067e}\u{0631}\u{0648}\u{0641}\u{0627}\u{0626}\u{0644} \u{0645}\u{06cc}\u{06ba} \u{062a}\u{0631}\u{0645}\u{06cc}\u{0645}',
                onBack: _requestExit,
                trailing: canManage
                    ? TextButton.icon(
                        icon: const Icon(Icons.check),
                        label: const Text('Save'),
                        style: TextButton.styleFrom(
                          foregroundColor: AppColors.primary,
                        ),
                        onPressed: _dirty && refs != null
                            ? () {
                                setState(() => _formSubmitted = true);
                                _save(canEdit, refs);
                              }
                            : null,
                      )
                    : null,
              ),
              if (profile.isTenantWriteLocked)
                Padding(
                  padding: const EdgeInsets.fromLTRB(
                    AppSpacing.s4,
                    AppSpacing.s2,
                    AppSpacing.s4,
                    0,
                  ),
                  child: Text(
                    'Write actions are locked due to subscription status.',
                    style: AppTypography.bodySmall.copyWith(
                      color: AppColors.warning,
                    ),
                  ),
                ),
              Expanded(
                child: Form(
                  key: _formKey,
                  autovalidateMode: _formSubmitted
                      ? AutovalidateMode.always
                      : AutovalidateMode.disabled,
                  child: Stepper(
                    controller: _stepperController,
                    type: StepperType.vertical,
                    currentStep: _currentStep,
                    onStepTapped: _scrollToStep,
                    onStepContinue: () => _onStepContinue(canEdit, refs),
                    onStepCancel: _onStepCancel,
                    controlsBuilder: (context, details) {
                      return Padding(
                        padding: const EdgeInsets.only(top: AppSpacing.s4),
                        child: Row(
                          children: [
                            if (_currentStep < 3)
                              Expanded(
                                child: AppPrimaryButton(
                                  label: 'Continue',
                                  isSmall: true,
                                  onPressed: details.onStepContinue,
                                ),
                              )
                            else if (canManage)
                              Expanded(
                                child: Tooltip(
                                  message: profile.isTenantWriteLocked
                                      ? 'Write actions are locked due to subscription status.'
                                      : '',
                                  child: AppPrimaryButton(
                                    label: 'Save Changes',
                                    isSmall: true,
                                    isLoading: _saving,
                                    onPressed: _dirty && refs != null
                                        ? () {
                                            setState(
                                              () => _formSubmitted = true,
                                            );
                                            _save(canEdit, refs);
                                          }
                                        : null,
                                  ),
                                ),
                              ),
                            if (_currentStep > 0) ...[
                              const SizedBox(width: AppSpacing.s2),
                              AppTextButton(
                                label: 'Back',
                                onPressed: details.onStepCancel,
                              ),
                            ],
                          ],
                        ),
                      );
                    },
                    steps: [
                      Step(
                        title: Text(
                          compactSteps
                              ? 'Basic\nInformation'
                              : 'Basic Information',
                          style: const TextStyle(fontWeight: FontWeight.bold),
                        ),
                        isActive: _currentStep >= 0,
                        state: _currentStep > 0
                            ? StepState.complete
                            : StepState.indexed,
                        content: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            if (profile.identityVerified)
                              Padding(
                                padding: const EdgeInsets.only(
                                  bottom: AppSpacing.s4,
                                ),
                                child: Row(
                                  children: const [AppVerifiedBadge()],
                                ),
                              ),
                            Center(
                              child: Stack(
                                clipBehavior: Clip.none,
                                children: [
                                  CircleAvatar(
                                    radius: 56,
                                    backgroundColor: AppColors.primarySubtle,
                                    backgroundImage: _logoBytes != null
                                        ? MemoryImage(_logoBytes!)
                                        : (_logoUrl != null &&
                                                  _logoUrl!.isNotEmpty
                                              ? NetworkImage(_logoUrl!)
                                              : null),
                                    child:
                                        (_logoBytes == null &&
                                            (_logoUrl == null ||
                                                _logoUrl!.isEmpty))
                                        ? _fieldIcon(Icons.business_rounded)
                                        : null,
                                  ),
                                  if (canEdit)
                                    Positioned(
                                      right: -2,
                                      bottom: -2,
                                      child: Material(
                                        color: AppColors.primary,
                                        shape: const CircleBorder(),
                                        child: InkWell(
                                          customBorder: const CircleBorder(),
                                          onTap: _uploadingLogo
                                              ? null
                                              : _pickLogo,
                                          child: Padding(
                                            padding: const EdgeInsets.all(
                                              AppSpacing.s2,
                                            ),
                                            child: _uploadingLogo
                                                ? const SizedBox(
                                                    width: 16,
                                                    height: 16,
                                                    child:
                                                        CircularProgressIndicator(
                                                          strokeWidth: 2,
                                                          color: AppColors
                                                              .textInverse,
                                                        ),
                                                  )
                                                : const Icon(
                                                    Icons.camera_alt_rounded,
                                                    size: 16,
                                                    color:
                                                        AppColors.textInverse,
                                                  ),
                                          ),
                                        ),
                                      ),
                                    ),
                                ],
                              ),
                            ),
                            const SizedBox(height: AppSpacing.s8),
                            _SectionCard(
                              title: 'Madrasa Categories',
                              urduTitle: 'مدرسہ کی اقسام',
                              child: refs == null
                                  ? const Center(
                                      child: CircularProgressIndicator(),
                                    )
                                  : _ProfileChipSelector(
                                      icon: Icons.category_outlined,
                                      titleEn: 'Select all that apply',
                                      titleUr: 'متعلقہ اقسام منتخب کریں',
                                      options: refs.categories
                                          .map((c) => (id: c.id, label: c.name))
                                          .toList(),
                                      selectedIds: _selectedCategoryIds,
                                      multiSelect: true,
                                      enabled: canEdit,
                                      onChanged: (next) {
                                        setState(
                                          () => _selectedCategoryIds = next,
                                        );
                                        _markDirty();
                                      },
                                    ),
                            ),
                            const SizedBox(height: AppSpacing.s8),

                            // ignore: dead_code
                            if (false) ...[
                              _SectionCard(
                                title: 'Offered Darja Levels',
                                urduTitle:
                                    'تعلیمی درجات / پڑھائے جانے والے درجات',
                                child: refs == null
                                    ? const Center(
                                        child: CircularProgressIndicator(),
                                      )
                                    : Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.stretch,
                                        children: [
                                          Text(
                                            'Configure and manage the Darja levels taught at this institution:',
                                            style: AppTypography.bodySmall
                                                .copyWith(
                                                  color:
                                                      AppColors.textSecondary,
                                                ),
                                          ),
                                          const SizedBox(height: AppSpacing.s3),
                                          if (refs.darjaLevels.isEmpty)
                                            Container(
                                              padding: const EdgeInsets.all(
                                                AppSpacing.s4,
                                              ),
                                              decoration: BoxDecoration(
                                                color: AppColors.primarySubtle,
                                                borderRadius:
                                                    BorderRadius.circular(
                                                      AppRadius.md,
                                                    ),
                                                border: Border.all(
                                                  color:
                                                      AppColors.borderDefault,
                                                ),
                                              ),
                                              child: Text(
                                                'ابھی تک کوئی درجہ شامل نہیں کیا گیا۔ نیچے دیے گئے بٹن سے درجہ شامل کریں۔',
                                                style: AppTypography.urduBody
                                                    .copyWith(
                                                      color: AppColors
                                                          .textSecondary,
                                                      fontSize: 13,
                                                    ),
                                                textAlign: TextAlign.center,
                                                textDirection:
                                                    TextDirection.rtl,
                                              ),
                                            )
                                          else
                                            Wrap(
                                              spacing: AppSpacing.s2,
                                              runSpacing: AppSpacing.s2,
                                              children: [
                                                for (final darja
                                                    in refs.darjaLevels)
                                                  Chip(
                                                    avatar: const Icon(
                                                      Icons.layers_outlined,
                                                      size: 16,
                                                      color: AppColors.primary,
                                                    ),
                                                    label: Text(
                                                      darja.localizedTitle,
                                                      style: const TextStyle(
                                                        fontWeight:
                                                            FontWeight.w600,
                                                        fontSize: 13,
                                                      ),
                                                    ),
                                                    backgroundColor:
                                                        AppColors.primarySubtle,
                                                    side: BorderSide(
                                                      color: AppColors.primary
                                                          .withValues(
                                                            alpha: 0.3,
                                                          ),
                                                    ),
                                                    deleteIcon: canEdit
                                                        ? const Icon(
                                                            Icons.close_rounded,
                                                            size: 16,
                                                          )
                                                        : null,
                                                    onDeleted: canEdit
                                                        ? () => _deleteDarja(
                                                            darja,
                                                          )
                                                        : null,
                                                  ),
                                              ],
                                            ),
                                          if (canEdit) ...[
                                            const SizedBox(
                                              height: AppSpacing.s4,
                                            ),
                                            Align(
                                              alignment: Alignment.centerLeft,
                                              child: ActionChip(
                                                avatar: const Icon(
                                                  Icons.add_rounded,
                                                  size: 16,
                                                  color: AppColors.primary,
                                                ),
                                                label: const Text(
                                                  'Add Darja',
                                                  style: TextStyle(
                                                    color: AppColors.primary,
                                                    fontWeight: FontWeight.bold,
                                                    fontSize: 12,
                                                  ),
                                                ),
                                                backgroundColor:
                                                    AppColors.primarySubtle,
                                                side: const BorderSide(
                                                  color: AppColors.primary,
                                                  width: 1,
                                                ),
                                                onPressed: () async {
                                                  final created =
                                                      await showAddDarjaModal(
                                                        context,
                                                      );
                                                  if (created != null &&
                                                      mounted) {
                                                    ref.invalidate(
                                                      registrationReferenceDataProvider,
                                                    );
                                                    setState(() {});
                                                  }
                                                },
                                              ),
                                            ),
                                          ],
                                        ],
                                      ),
                              ),
                              if (profile.isHybrid) ...[
                                const SizedBox(height: AppSpacing.s8),
                                _SectionCard(
                                  title: 'School Classes & Sections',
                                  urduTitle: 'اسکول کی جماعتیں اور سیکشنز',
                                  child: schoolClassesAsync.when(
                                    loading: () => const Center(
                                      child: CircularProgressIndicator(),
                                    ),
                                    error: (error, _) => Text(
                                      'Could not load school classes: $error',
                                      style: AppTypography.bodySmall.copyWith(
                                        color: AppColors.error,
                                      ),
                                    ),
                                    data: (classes) => Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.stretch,
                                      children: [
                                        Text(
                                          'Create your school classes and optionally add sections such as A, B, or C. These are visible only for this Hybrid institution.',
                                          style: AppTypography.bodySmall
                                              .copyWith(
                                                color: AppColors.textSecondary,
                                              ),
                                        ),
                                        const SizedBox(height: AppSpacing.s3),
                                        if (classes.isEmpty)
                                          Text(
                                            'No school classes have been added yet.',
                                            style: AppTypography.bodySmall
                                                .copyWith(
                                                  color:
                                                      AppColors.textSecondary,
                                                ),
                                          )
                                        else
                                          ...classes.map(
                                            (schoolClass) => Padding(
                                              padding: const EdgeInsets.only(
                                                bottom: AppSpacing.s2,
                                              ),
                                              child: ListTile(
                                                contentPadding:
                                                    const EdgeInsets.symmetric(
                                                      horizontal: AppSpacing.s3,
                                                      vertical: AppSpacing.s1,
                                                    ),
                                                shape: RoundedRectangleBorder(
                                                  borderRadius:
                                                      BorderRadius.circular(
                                                        AppRadius.md,
                                                      ),
                                                  side: const BorderSide(
                                                    color:
                                                        AppColors.borderDefault,
                                                  ),
                                                ),
                                                leading: const Icon(
                                                  Icons.class_outlined,
                                                  color: AppColors.primary,
                                                ),
                                                title: Text(
                                                  schoolClass.displayName,
                                                ),
                                                subtitle: Text(
                                                  schoolClass.sections.isEmpty
                                                      ? 'No sections'
                                                      : 'Sections: ${schoolClass.sections.map((section) => section.name).join(', ')}',
                                                ),
                                                trailing: canEdit
                                                    ? IconButton(
                                                        tooltip: 'Edit class',
                                                        onPressed: () =>
                                                            _manageSchoolClass(
                                                              schoolClass:
                                                                  schoolClass,
                                                            ),
                                                        icon: const Icon(
                                                          Icons.edit_outlined,
                                                        ),
                                                      )
                                                    : null,
                                              ),
                                            ),
                                          ),
                                        if (canEdit) ...[
                                          const SizedBox(height: AppSpacing.s2),
                                          Align(
                                            alignment: Alignment.centerLeft,
                                            child: ActionChip(
                                              avatar: const Icon(
                                                Icons.add_rounded,
                                                size: 16,
                                                color: AppColors.primary,
                                              ),
                                              label: const Text('Add Class'),
                                              backgroundColor:
                                                  AppColors.primarySubtle,
                                              side: const BorderSide(
                                                color: AppColors.primary,
                                              ),
                                              onPressed: () =>
                                                  _manageSchoolClass(),
                                            ),
                                          ),
                                        ],
                                      ],
                                    ),
                                  ),
                                ),
                              ],
                            ],
                          ],
                        ),
                      ),
                      Step(
                        title: Text(
                          compactSteps
                              ? 'Institution\nDetails'
                              : 'Institution Details',
                          style: const TextStyle(fontWeight: FontWeight.bold),
                        ),
                        isActive: _currentStep >= 1,
                        state: _currentStep > 1
                            ? StepState.complete
                            : StepState.indexed,
                        content: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            _SectionCard(
                              title: 'Institution Type',
                              urduTitle: 'ادارے کی قسم',
                              child: _TypeSection(
                                canEdit: canEdit,
                                type:
                                    _institutionType ?? profile.institutionType,
                                onTypeChanged: _onInstitutionTypeChanged,
                              ),
                            ),
                            const SizedBox(height: AppSpacing.s8),
                            _SectionCard(
                              title: 'Basic Information',
                              urduTitle: 'بنیادی معلومات',
                              child: Column(
                                children: [
                                  AppTextField(
                                    label: 'Institution Name',
                                    urduLabel: 'ادارے کا نام',
                                    leadingIcon: _fieldIcon(
                                      Icons.business_outlined,
                                    ),
                                    controller: _name,
                                    readOnly: !canEdit,
                                    validator:
                                        AppValidators.optionalInstitutionName,
                                    onChanged: (_) => _markDirty(),
                                  ),
                                  const SizedBox(height: AppSpacing.s4),
                                  AppTextField(
                                    label: 'Institution Name (Urdu)',
                                    urduLabel: 'مدرسے کا نام اردو میں',
                                    leadingIcon: _fieldIcon(
                                      Icons.translate_rounded,
                                    ),
                                    controller: _nameUrdu,
                                    readOnly: !canEdit,
                                    textDirection: TextDirection.rtl,
                                    validator:
                                        AppValidators.optionalInstitutionName,
                                    onChanged: (_) => _markDirty(),
                                  ),
                                  const SizedBox(height: AppSpacing.s4),
                                  AppYearPicker(
                                    label: 'Founding Year',
                                    urduLabel: 'قیام کا سال',
                                    value: _foundingYearValue,
                                    hint: 'e.g. 1985',
                                    validator:
                                        AppValidators.optionalFoundingYear,
                                    onChanged: canEdit
                                        ? (y) {
                                            setState(
                                              () => _foundingYearValue = y,
                                            );
                                            _markDirty();
                                          }
                                        : null,
                                  ),
                                  const SizedBox(height: AppSpacing.s4),
                                  AppSearchableDropdown<ReferenceItemDto>(
                                    label: 'Board / Wafaq',
                                    urduLabel: 'بورڈ / وفاق',
                                    leadingIcon: _fieldIcon(
                                      Icons.account_balance_outlined,
                                    ),
                                    items: boards,
                                    itemLabel: (board) => board.name,
                                    value: recognizedBoardForValue(
                                      boards,
                                      _board.text,
                                    ),
                                    hint: 'Select a recognized board',
                                    enabled: canEdit && boards.isNotEmpty,
                                    onChanged: canEdit
                                        ? (board) {
                                            if (board == null) return;
                                            setState(
                                              () => _board.text = board.name,
                                            );
                                            _markDirty();
                                          }
                                        : null,
                                  ),
                                  if (boardsAsync.isLoading) ...[
                                    const SizedBox(height: AppSpacing.s2),
                                    const LinearProgressIndicator(),
                                  ] else if (boardsAsync.hasError) ...[
                                    const SizedBox(height: AppSpacing.s2),
                                    Align(
                                      alignment: Alignment.centerLeft,
                                      child: AppTextButton(
                                        label: 'Retry Board List',
                                        urduLabel:
                                            'بورڈ کی فہرست دوبارہ لوڈ کریں',
                                        icon: const Icon(Icons.refresh_rounded),
                                        onPressed: () => ref.invalidate(
                                          boardReferenceProvider,
                                        ),
                                      ),
                                    ),
                                  ],
                                ],
                              ),
                            ),
                            const SizedBox(height: AppSpacing.s8),
                            _SectionCard(
                              title: 'Classification',
                              urduTitle: 'درجہ بندی',
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                children: [
                                  if (refs == null)
                                    const Center(
                                      child: CircularProgressIndicator(),
                                    )
                                  else ...[
                                    _ProfileChipSelector(
                                      icon: Icons.mosque_outlined,
                                      titleEn: 'Maslak',
                                      titleUr: 'مسلک',
                                      options: refs.maslak
                                          .map((m) => (id: m.id, label: m.name))
                                          .toList(),
                                      selectedIds: _selectedMaslakId == null
                                          ? <String>{}
                                          : {_selectedMaslakId!},
                                      multiSelect: false,
                                      enabled: canEdit,
                                      onChanged: (next) {
                                        setState(() {
                                          _selectedMaslakId = next.isEmpty
                                              ? null
                                              : next.first;
                                        });
                                        _markDirty();
                                      },
                                    ),
                                    if (_isOtherMaslakSelected(refs)) ...[
                                      const SizedBox(height: AppSpacing.s3),
                                      AppTextField(
                                        label:
                                            'Specify Maslak / Classification',
                                        urduLabel: 'مسلک / درجہ بندی درج کریں',
                                        leadingIcon: _fieldIcon(
                                          Icons.edit_note_outlined,
                                        ),
                                        controller: _customMaslak,
                                        readOnly: !canEdit,
                                        hint: 'e.g. Ahl-e-Sunnat, Salafi, etc.',
                                        onChanged: (_) => _markDirty(),
                                      ),
                                    ],
                                    const SizedBox(height: AppSpacing.s4),
                                  ],
                                  SwitchListTile(
                                    title: const BilingualRow(
                                      english: 'Open to all maslaks?',
                                      urdu: 'تمام مسالک کے لیے کھلا ہے؟',
                                    ),
                                    value:
                                        _availabilityOpen ??
                                        profile.availabilityOpen,
                                    onChanged: canEdit
                                        ? (v) {
                                            setState(
                                              () => _availabilityOpen = v,
                                            );
                                            _markDirty();
                                          }
                                        : null,
                                    contentPadding: EdgeInsets.zero,
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(height: AppSpacing.s8),
                            _SectionCard(
                              title: 'Location',
                              urduTitle: '\u{0645}\u{0642}\u{0627}\u{0645}',
                              child: refs == null
                                  ? const Center(
                                      child: CircularProgressIndicator(),
                                    )
                                  : Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.stretch,
                                      children: [
                                        AppTextField(
                                          label: 'Full Address',
                                          urduLabel:
                                              '\u{0645}\u{06a9}\u{0645}\u{0644} \u{067e}\u{062a}\u{06c1}',
                                          leadingIcon: _fieldIcon(
                                            Icons.home_outlined,
                                          ),
                                          controller: _fullAddress,
                                          readOnly: !canEdit,
                                          maxLines: 3,
                                          validator: (v) =>
                                              AppValidators.optionalMinLength(
                                                v,
                                                10,
                                                fieldName: 'Full address',
                                              ),
                                          onChanged: (_) => _markDirty(),
                                        ),
                                        const SizedBox(height: AppSpacing.s4),
                                        AppSearchableDropdown<String>(
                                          label: 'City',
                                          urduLabel: '\u{0634}\u{06c1}\u{0631}',
                                          leadingIcon: _fieldIcon(
                                            Icons.location_city_outlined,
                                          ),
                                          hint: 'Select city',
                                          value: _selectedCity,
                                          items: _cities(refs.locations),
                                          itemLabel: (d) => d,
                                          enabled: canEdit,
                                          onChanged: canEdit
                                              ? (v) {
                                                  setState(() {
                                                    _selectedCity = v;
                                                    _syncLocationId(
                                                      refs.locations,
                                                    );
                                                  });
                                                  _markDirty();
                                                }
                                              : null,
                                        ),
                                      ],
                                    ),
                            ),
                            const SizedBox(height: AppSpacing.s8),
                            _SectionCard(
                              title: 'Head / Muhtamim',
                              urduTitle:
                                  '\u{0633}\u{0631}\u{0628}\u{0631}\u{0627}\u{06c1} / \u{0645}\u{06c1}\u{062a}\u{0645}\u{0645}',
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                children: [
                                  AppTextField(
                                    label: 'Head / Muhtamim Full Name',
                                    urduLabel:
                                        '\u{0633}\u{0631}\u{0628}\u{0631}\u{0627}\u{06c1} / \u{0645}\u{06c1}\u{062a}\u{0645}\u{0645} \u{06a9}\u{0627} \u{067e}\u{0648}\u{0631}\u{0627} \u{0646}\u{0627}\u{0645}',
                                    leadingIcon: _fieldIcon(
                                      Icons.person_outline_rounded,
                                    ),
                                    controller: _headName,
                                    readOnly: !canEdit,
                                    validator: (v) =>
                                        AppValidators.optionalPersonName(
                                          v,
                                          fieldName: 'Head name',
                                        ),
                                    onChanged: (_) => _markDirty(),
                                  ),
                                  const SizedBox(height: AppSpacing.s4),
                                  AppTextField(
                                    label: 'Head / Muhtamim Phone',
                                    urduLabel:
                                        '\u{0633}\u{0631}\u{0628}\u{0631}\u{0627}\u{06c1} \u{06a9}\u{0627} \u{0641}\u{0648}\u{0646}',
                                    leadingIcon: _fieldIcon(
                                      Icons.phone_outlined,
                                    ),
                                    controller: _headPhone,
                                    readOnly: !canEdit,
                                    keyboardType: TextInputType.phone,
                                    validator:
                                        AppValidators.optionalPakistanPhone,
                                    onChanged: (_) => _markDirty(),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(height: AppSpacing.s8),
                            _SectionCard(
                              title: 'Contact',
                              urduTitle: 'رابطہ',
                              child: Column(
                                children: [
                                  AppTextField(
                                    label: 'Official Communication Phone',
                                    urduLabel: 'سرکاری رابطہ فون',
                                    leadingIcon: _fieldIcon(
                                      Icons.phone_outlined,
                                    ),
                                    controller: _phone,
                                    readOnly: !canEdit,
                                    keyboardType: TextInputType.phone,
                                    validator:
                                        AppValidators.optionalPakistanPhone,
                                    onChanged: (_) => _markDirty(),
                                  ),
                                  const SizedBox(height: AppSpacing.s4),
                                  AppTextField(
                                    label: 'WhatsApp Number',
                                    urduLabel: 'واٹس ایپ نمبر',
                                    leadingIcon: _fieldIcon(
                                      Icons.chat_outlined,
                                    ),
                                    controller: _whatsapp,
                                    readOnly: !canEdit,
                                    keyboardType: TextInputType.phone,
                                    validator: AppValidators.phone,
                                    onChanged: (_) => _markDirty(),
                                  ),
                                  const SizedBox(height: AppSpacing.s4),
                                  AppTextField(
                                    label: 'Official Communication Email',
                                    urduLabel: 'سرکاری رابطہ ای میل',
                                    leadingIcon: _fieldIcon(
                                      Icons.email_outlined,
                                    ),
                                    controller: _email,
                                    readOnly: !canEdit,
                                    keyboardType: TextInputType.emailAddress,
                                    validator: AppValidators.optionalEmail,
                                    onChanged: (_) => _markDirty(),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                      Step(
                        title: Text(
                          compactSteps
                              ? 'Profile &\nAdmissions'
                              : 'Profile & Admissions',
                          style: const TextStyle(fontWeight: FontWeight.bold),
                        ),
                        isActive: _currentStep >= 2,
                        state: _currentStep > 2
                            ? StepState.complete
                            : StepState.indexed,
                        content: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            _AboutMadrasaSection(
                              canEdit: canEdit,
                              controller: _descriptionUr,
                              characterCount: _descriptionUrLength,
                              onChanged: (_) => _markDirty(),
                            ),
                            const SizedBox(height: AppSpacing.s8),
                            _AdmissionsSection(
                              canEdit: canEdit,
                              settings: _admissionSettings,
                              onAcceptingChanged: (value) =>
                                  _updateAdmissionSettings(
                                    _admissionSettings.copyWith(
                                      acceptingApplications: value,
                                    ),
                                  ),
                              onLastDateChanged: (value) =>
                                  _updateAdmissionSettings(
                                    _admissionSettings.copyWith(
                                      lastDate: value,
                                    ),
                                  ),
                              onEntryTestDateChanged: (value) =>
                                  _updateAdmissionSettings(
                                    _admissionSettings.copyWith(
                                      entryTestDate: value,
                                    ),
                                  ),
                              onRemoveDocument: (document) =>
                                  _updateAdmissionSettings(
                                    _admissionSettings.copyWith(
                                      requiredDocuments: _admissionSettings
                                          .requiredDocuments
                                          .where((item) => item != document)
                                          .toList(),
                                    ),
                                  ),
                              onAddDocument: _promptRequiredDocument,
                            ),
                            const SizedBox(height: AppSpacing.s8),
                            _CampusGallerySection(
                              canEdit: canEdit,
                              photos: _galleryPhotos,
                              previewBytes: _galleryPreviewBytes,
                              uploading: _uploadingGallery,
                              onUpload: _pickGalleryPhoto,
                              onDelete: _removeGalleryPhoto,
                              onReorder: _reorderGalleryPhoto,
                            ),
                          ],
                        ),
                      ),
                      Step(
                        title: Text(
                          compactSteps
                              ? 'Academics &\nDocuments'
                              : 'Academics & Documents',
                          style: const TextStyle(fontWeight: FontWeight.bold),
                        ),
                        isActive: _currentStep >= 3,
                        state: _currentStep > 3
                            ? StepState.complete
                            : StepState.indexed,
                        content: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            _SectionCard(
                              title: 'Syllabus',
                              urduTitle: '\u{0646}\u{0635}\u{0627}\u{0628}',
                              child: _SyllabusSummary(
                                state: syllabusAsync,
                                isHybrid: profile.isHybrid,
                                onRetry: () =>
                                    ref.invalidate(tenantSyllabusProvider),
                              ),
                            ),
                            const SizedBox(height: AppSpacing.s8),
                            _SectionCard(
                              title: 'Documents',
                              urduTitle:
                                  '\u{062f}\u{0633}\u{062a}\u{0627}\u{0648}\u{06cc}\u{0632}\u{0627}\u{062a}',
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                children: [
                                  if (_documents.isEmpty)
                                    Text(
                                      'No registration documents are linked to this profile.',
                                      style: AppTypography.bodySmall.copyWith(
                                        color: AppColors.textSecondary,
                                      ),
                                    )
                                  else
                                    for (
                                      var index = 0;
                                      index < _documents.length;
                                      index++
                                    ) ...[
                                      UploadedFileCard(
                                        filename:
                                            _documents[index].originalFilename,
                                        fileSizeBytes:
                                            _documents[index].sizeBytes,
                                        onView: () =>
                                            _viewDocument(_documents[index].id),
                                        onDownload: () => _downloadDocument(
                                          _documents[index].id,
                                        ),
                                        onDelete: canEdit
                                            ? () => _removeDocument(
                                                _documents[index].id,
                                              )
                                            : null,
                                      ),
                                      if (index < _documents.length - 1)
                                        const SizedBox(height: AppSpacing.s3),
                                    ],
                                  if (canEdit) ...[
                                    const SizedBox(height: AppSpacing.s4),
                                    AppOutlineButton(
                                      label: _uploadingDocument
                                          ? 'Uploading...'
                                          : 'Upload New Document',
                                      urduLabel:
                                          '\u{0646}\u{06cc}\u{0627} \u{062f}\u{0633}\u{062a}\u{0627}\u{0648}\u{06cc}\u{0632} \u{0627}\u{067e} \u{0644}\u{0648}\u{0688} \u{06a9}\u{0631}\u{06cc}\u{06ba}',
                                      icon: _uploadingDocument
                                          ? const SizedBox(
                                              width: 18,
                                              height: 18,
                                              child: CircularProgressIndicator(
                                                strokeWidth: 2,
                                              ),
                                            )
                                          : const Icon(
                                              Icons.upload_file_outlined,
                                              size: 18,
                                            ),
                                      onPressed: _uploadingDocument
                                          ? null
                                          : _pickDocument,
                                    ),
                                  ],
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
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
