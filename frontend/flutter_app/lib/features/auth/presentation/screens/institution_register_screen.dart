import 'dart:math';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/route_guards.dart';
import '../../../../core/enums/app_enums.dart';
import '../../../../core/models/reference_dto.dart';
import '../../../../core/utils/location_reference.dart';
import '../../../../core/utils/validators.dart';
import '../../../../providers/app_providers.dart';
import '../../../../shared/widgets/patterns/app_stepper.dart';
import '../../../../shared/widgets/ui/ui.dart';
import '../../../../theme/app_theme_tokens.dart';
import '../../data/models/auth_dto.dart';
import '../providers/auth_notifier.dart';
import '../widgets/auth_registration_feedback.dart';
import '../widgets/auth_review_guidelines_card.dart';
import '../widgets/auth_bilingual_widgets.dart';
import '../widgets/auth_field_icons.dart';
import '../widgets/auth_form_scaffold.dart';
import '../widgets/registration_classification_widgets.dart';
import '../widgets/password_requirements_checklist.dart';
import '../../../../shared/widgets/form_pickers.dart';

class InstitutionRegisterScreen extends ConsumerStatefulWidget {
  const InstitutionRegisterScreen({super.key});

  @override
  ConsumerState<InstitutionRegisterScreen> createState() =>
      _InstitutionRegisterScreenState();
}

class _InstitutionRegisterScreenState
    extends ConsumerState<InstitutionRegisterScreen> {
  static const _establishmentProofTypes = {
    'proof_of_establishment',
    'government_registration_certificate',
  };

  static const _documentTypeOptions = <RegistrationDocumentTypeOption>[
    RegistrationDocumentTypeOption(
      value: 'government_registration_certificate',
      label: 'Government / DGRE Registration Certificate',
      urduLabel: 'سرکاری / ڈی جی آر ای رجسٹریشن سرٹیفکیٹ',
    ),
    RegistrationDocumentTypeOption(
      value: 'proof_of_establishment',
      label: 'Proof of Establishment',
      urduLabel: 'قیام کا ثبوت',
    ),
    RegistrationDocumentTypeOption(
      value: 'wafaq_board_affiliation_certificate',
      label: 'Wafaq / Board Affiliation Certificate',
      urduLabel: 'وفاق / بورڈ الحاق سرٹیفکیٹ',
    ),
    RegistrationDocumentTypeOption(
      value: 'registration_application_form',
      label: 'Registration Application Form',
      urduLabel: 'رجسٹریشن درخواست فارم',
    ),
    RegistrationDocumentTypeOption(
      value: 'affidavit',
      label: 'Affidavit',
      urduLabel: 'حلف نامہ',
    ),
    RegistrationDocumentTypeOption(
      value: 'official_stamp_letterhead',
      label: 'Official Madrasa Stamp / Letterhead',
      urduLabel: 'مدرسہ کی سرکاری مہر / لیٹر ہیڈ',
    ),
    RegistrationDocumentTypeOption(
      value: 'audit_report',
      label: 'Audit Report',
      urduLabel: 'آڈٹ رپورٹ',
    ),
    RegistrationDocumentTypeOption(
      value: 'bank_account_proof',
      label: 'Madrasa Bank Account Proof',
      urduLabel: 'مدرسہ بینک اکاؤنٹ کا ثبوت',
    ),
    RegistrationDocumentTypeOption(
      value: 'annual_education_report',
      label: 'Annual Educational Activity Report',
      urduLabel: 'سالانہ تعلیمی سرگرمی رپورٹ',
    ),
    RegistrationDocumentTypeOption(
      value: 'other_supporting_document',
      label: 'Other Supporting Document',
      urduLabel: 'دیگر متعلقہ دستاویز',
    ),
  ];

  static const _steps = [
    'Institution Type & Basic Info',
    'Classification',
    'Head & Contact',
    'Documents & Review',
  ];

  int _step = 0;
  final _scrollController = ScrollController();
  final _formKeys = List.generate(_steps.length, (_) => GlobalKey<FormState>());
  bool _showValidationErrors = false;
  bool _loadingRefs = true;
  String? _refsError;

  List<LocationReferenceDto> _locations = [];
  List<ReferenceItemDto> _maslakOptions = [];
  List<ReferenceItemDto> _categoryOptions = [];

  late String _draftId;

  InstitutionType _type = InstitutionType.madrasaOnly;
  bool _openToAllMaslaks = false;

  final _name = TextEditingController();
  final _nameUrdu = TextEditingController();
  int? _foundingYearValue;
  final _address = TextEditingController();
  final _boardAffiliation = TextEditingController();
  final _headName = TextEditingController();
  final _headPhone = TextEditingController();
  final _contactEmail = TextEditingController();
  final _contactPhone = TextEditingController();
  final _whatsapp = TextEditingController();
  final _customMaslak = TextEditingController();
  final _password = TextEditingController();
  final _confirmPassword = TextEditingController();

  String? _selectedCity;

  String? _selectedMaslakId;
  final Set<String> _selectedCategoryIds = {};

  final List<RegistrationDocumentRef> _documents = [];

  bool _acceptedTerms = false;

  String? _duplicateEmail;

  @override
  void initState() {
    super.initState();
    _password.addListener(_revalidatePasswordConfirmation);
    _draftId = _generateDraftId();
    _loadReferenceData();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _maybeLoadSavedRegistration();
    });
  }

  Future<void> _maybeLoadSavedRegistration() async {}

  @override
  void dispose() {
    _password.removeListener(_revalidatePasswordConfirmation);
    _name.dispose();
    _nameUrdu.dispose();
    _address.dispose();
    _boardAffiliation.dispose();
    _headName.dispose();
    _headPhone.dispose();
    _contactEmail.dispose();
    _contactPhone.dispose();
    _whatsapp.dispose();
    _customMaslak.dispose();
    _password.dispose();
    _confirmPassword.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  void _revalidatePasswordConfirmation() {
    if (!_showValidationErrors && _confirmPassword.text.isEmpty) return;
    _formKeys[_step].currentState?.validate();
  }

  String _generateDraftId() {
    final r = Random.secure();
    String hex(int len) =>
        List.generate(len, (_) => r.nextInt(16).toRadixString(16)).join();
    return '${hex(8)}-${hex(4)}-4${hex(3)}-${(8 + r.nextInt(4)).toRadixString(16)}${hex(3)}-${hex(12)}';
  }

  Future<void> _loadReferenceData() async {}

  void _retryReferenceLoad() {}

  List<LocationReferenceDto> get _cityLocations =>
      uniqueCityLocations(_locations);

  bool get _isOtherMaslakSelected {
    return false;
  }

  List<String> get _cities =>
      _cityLocations.map((location) => location.city!).toList();

  void _syncLocationId() {}

  RegisterInstitutionRequest _buildRequest() {
    throw UnimplementedError();
  }

  Future<bool> _uploadDocument(PlatformFile file, String documentType) async {
    return false;
  }

  Future<void> _openUploadedDocument(
    RegistrationDocumentRef document, {
    required bool download,
  }) async {}

  Future<void> _saveDraft() async {}

  void _next() {}

  void _back() {}

  void _jumpToStep(int step) {
    setState(() => _step = step);
    _scrollToStepStart();
  }

  void _scrollToStepStart() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || !_scrollController.hasClients) return;
      _scrollController.jumpTo(0);
    });
  }

  @override
  Widget build(BuildContext context) {
    final isLoading = ref.watch(authStateProvider).isLoading;

    return AuthFormScaffold(
      title: 'Institution Registration',
      urduTitle: 'ادارہ رجسٹریشن',
      onBack: _back,
      showBackButton: true,
      scrollController: _scrollController,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const AuthBrandingHeader(
            englishSubtitle: 'Register your madrasa or hybrid institution',
            urduSubtitle: 'اپنا مدرسہ یا ہائبرڈ ادارہ رجسٹر کریں',
          ),
          const SizedBox(height: AppSpacing.s6),
          AppStepper(steps: _steps, currentIndex: _step),
          const SizedBox(height: AppSpacing.s6),
          if (_loadingRefs)
            const Center(
              child: Padding(
                padding: EdgeInsets.all(AppSpacing.s8),
                child: CircularProgressIndicator(),
              ),
            )
          else if (_refsError != null)
            AppCard(
              child: Column(
                children: [
                  Text(
                    'Could not load reference data.',
                    style: AppTypography.body.copyWith(color: AppColors.error),
                  ),
                  const SizedBox(height: AppSpacing.s2),
                  AppOutlineButton(
                    label: 'Retry',
                    urduLabel: 'دوبارہ کوشش کریں',
                    onPressed: _retryReferenceLoad,
                  ),
                ],
              ),
            )
          else ...[
            Form(
              key: _formKeys[_step],
              child: AppCard(child: _stepContent()),
            ),
            const SizedBox(height: AppSpacing.s6),
            if (_step < _steps.length - 1) ...[
              AppPrimaryButton(
                label: 'Continue',
                urduLabel: 'جاری رکھیں',
                onPressed: _next,
              ),
              const SizedBox(height: AppSpacing.s2),
              AppOutlineButton(
                label: 'Save Draft',
                urduLabel: 'مسودہ محفوظ کریں',
                onPressed: isLoading ? null : _saveDraft,
              ),
            ] else
              AppPrimaryButton(
                label: 'Submit Application',
                urduLabel: 'درخواست جمع کروائیں',
                isLoading: isLoading,
                onPressed: _next,
              ),
          ],
          const SizedBox(height: AppSpacing.s6),
          const Divider(color: AppColors.borderDefault),
          const SizedBox(height: AppSpacing.s4),
          Center(
            child: Wrap(
              alignment: WrapAlignment.center,
              crossAxisAlignment: WrapCrossAlignment.center,
              spacing: AppSpacing.s1,
              children: [
                Text(
                  'Already registered?',
                  style: AppTypography.bodySmall.copyWith(
                    color: AppColors.textSecondary,
                  ),
                ),
                AppTextButton(
                  label: 'Log In',
                  onPressed: () => context.go(Routes.login),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _stepContent() {
    return switch (_step) {
      0 => _step1(),
      1 => _step2(),
      2 => _step3(),
      _ => _step4(),
    };
  }

  Widget _step1() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const BilingualFormLabel(
          label: 'Institution Type',
          urduLabel: 'ادارے کی قسم',
        ),
        const SizedBox(height: AppSpacing.s2),
        _typeCard(
          'Madrasa Only',
          InstitutionType.madrasaOnly,
          'Standard Islamic educational institution.',
        ),
        const SizedBox(height: AppSpacing.s2),
        _typeCard(
          'Madrasa + School (Hybrid)',
          InstitutionType.hybrid,
          'Operates both Madrasa and School tracks.',
        ),
        const SizedBox(height: AppSpacing.s4),
        AppTextField(
          label: 'Institution Name (English)',
          urduLabel: 'ادارے کا انگریزی نام',
          controller: _name,
          validator: AppValidators.institutionName,
          leadingIcon: AuthFieldIcons.institution,
          onChanged: (_) => setState(() {}),
        ),
        const SizedBox(height: AppSpacing.s4),
        AppTextField(
          label: 'Institution Name (Urdu)',
          urduLabel: 'مدرسے کا نام اردو میں',
          controller: _nameUrdu,
          validator: AppValidators.institutionName,
          leadingIcon: const Icon(Icons.translate_rounded),
          textDirection: TextDirection.rtl,
          onChanged: (_) => setState(() {}),
        ),
        const SizedBox(height: AppSpacing.s4),
        AppYearPicker(
          key: ValueKey('founding-year-$_foundingYearValue'),
          label: 'Founding Year',
          urduLabel: 'قیام کا سال',
          value: _foundingYearValue,
          hint: 'e.g. 1985',
          onChanged: (y) => setState(() => _foundingYearValue = y),
          validator: (year) {
            if (year == null) return 'قیام کا سال منتخب کرنا ضروری ہے';
            if (year < 1800 || year > DateTime.now().year) {
              return 'قیام کا درست سال منتخب کریں';
            }
            return null;
          },
        ),
        const SizedBox(height: AppSpacing.s4),
        AppTextField(
          label: 'Full Address',
          urduLabel: 'مکمل پتہ',
          controller: _address,
          maxLines: 3,
          leadingIcon: AuthFieldIcons.address,
          validator: (value) {
            final address = value?.trim() ?? '';
            if (address.isEmpty) return 'مکمل پتہ درج کرنا ضروری ہے';
            if (address.length < 10) {
              return 'مکمل پتہ کم از کم 10 حروف میں درج کریں';
            }
            if (address.length > 500) {
              return 'مکمل پتہ 500 حروف سے زیادہ نہیں ہو سکتا';
            }
            return null;
          },
        ),
        const SizedBox(height: AppSpacing.s4),
        AppSearchableDropdown<String>(
          key: ValueKey('institution-city-$_selectedCity'),
          label: 'City',
          urduLabel: 'شہر',
          hint: 'Select city',
          value: _selectedCity,
          items: _cities,
          itemLabel: (city) => city,
          leadingIcon: AuthFieldIcons.district,
          onChanged: (v) => setState(() {
            _selectedCity = v;
            _syncLocationId();
          }),
          validator: (value) =>
              value == null ? 'شہر منتخب کرنا ضروری ہے' : null,
        ),
      ],
    );
  }

  Widget _typeCard(String title, InstitutionType type, String desc) {
    final selected = _type == type;
    return InkWell(
      onTap: () => setState(() => _type = type),
      borderRadius: BorderRadius.circular(AppRadius.xl),
      child: Container(
        padding: const EdgeInsets.all(AppSpacing.s6),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(AppRadius.xl),
          border: Border.all(
            color: selected ? AppColors.primary : AppColors.borderDefault,
            width: selected ? 1.5 : 1,
          ),
          color: selected ? AppColors.primarySubtle : AppColors.surfaceDefault,
        ),
        child: Row(
          children: [
            if (selected)
              Container(
                width: 4,
                height: 40,
                color: AppColors.primary,
                margin: const EdgeInsets.only(right: AppSpacing.s3),
              ),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: AppTypography.h6),
                  Text(
                    desc,
                    style: AppTypography.bodySmall.copyWith(
                      color: AppColors.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _step2() {
    final bundledBoards =
        ref.watch(registrationReferenceDataProvider).asData?.value.boards ??
        const <ReferenceItemDto>[];
    final boardOptions = bundledBoards.isNotEmpty
        ? bundledBoards
        : ref.watch(boardReferenceProvider).asData?.value ??
              const <ReferenceItemDto>[];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const ClassificationStepHeader(),
        const SizedBox(height: AppSpacing.s5),
        RegistrationFormSection(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const ClassificationSectionLabel(
                label: 'Madrasa Types',
                urduLabel: 'مدرسہ کی اقسام',
                showInfoIcon: true,
              ),
              const SizedBox(height: AppSpacing.s3),
              ClassificationTypeChips(
                options: _categoryOptions,
                selectedIds: _selectedCategoryIds,
                onChanged: (ids) => setState(() {
                  _selectedCategoryIds
                    ..clear()
                    ..addAll(ids);
                }),
              ),
              if (_showValidationErrors && _selectedCategoryIds.isEmpty)
                const RegistrationFieldError(
                  message: 'کم از کم ایک مدرسہ قسم منتخب کرنا ضروری ہے',
                ),
            ],
          ),
        ),
        RegistrationFormSection(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const ClassificationSectionLabel(
                label: 'Maslak',
                urduLabel: 'مسلک',
              ),
              const SizedBox(height: AppSpacing.s3),
              MaslakRadioCardList(
                options: _maslakOptions,
                selectedId: _selectedMaslakId,
                onChanged: (id) => setState(() => _selectedMaslakId = id),
              ),
              if (_isOtherMaslakSelected) ...[
                const SizedBox(height: AppSpacing.s3),
                AppTextField(
                  label: 'Specify Maslak / Classification',
                  urduLabel: 'مسلک / مکتبہ فکر کی وضاحت کریں',
                  controller: _customMaslak,
                  leadingIcon: const Icon(Icons.edit_note_rounded),
                  hint: 'e.g. Ahl-e-Sunnat, Salafi, etc.',
                  validator: (v) => _isOtherMaslakSelected
                      ? AppValidators.required(
                          v,
                          fieldName: 'Maslak / Classification',
                        )
                      : null,
                  onChanged: (_) => setState(() {}),
                ),
              ],
              if (_showValidationErrors && _selectedMaslakId == null)
                const RegistrationFieldError(
                  message: 'مسلک منتخب کرنا ضروری ہے',
                ),
              const SizedBox(height: AppSpacing.s4),
              OpenToAllMaslaksRow(
                value: _openToAllMaslaks,
                onChanged: (v) => setState(() => _openToAllMaslaks = v),
              ),
            ],
          ),
        ),
        RegistrationFormSection(
          showDivider: false,
          child: BoardAffiliationField(
            controller: _boardAffiliation,
            boards: boardOptions,
            validator: (board) =>
                board == null ? 'بورڈ / وفاق منتخب کرنا ضروری ہے' : null,
          ),
        ),
        const ClassificationFooterNote(),
      ],
    );
  }

  Widget _step3() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AppTextField(
          label: 'Head / Muhtamim Full Name',
          urduLabel: 'سربراہ / متھمم کا پورا نام',
          controller: _headName,
          leadingIcon: AuthFieldIcons.person,
          validator: (value) {
            final name = value?.trim() ?? '';
            if (name.isEmpty) return 'سربراہ کا پورا نام درج کرنا ضروری ہے';
            if (name.length < 3) return 'نام کم از کم 3 حروف کا ہونا چاہیے';
            if (name.length > 80) return 'نام 80 حروف سے زیادہ نہیں ہو سکتا';
            return null;
          },
        ),
        const SizedBox(height: AppSpacing.s4),
        AppTextField(
          label: 'Head / Muhtamim Phone',
          urduLabel: 'سربراہ کا فون',
          controller: _headPhone,
          keyboardType: TextInputType.phone,
          hint: '03001234567 or +9203001234567',
          leadingIcon: AuthFieldIcons.phone,
          validator: (v) =>
              AppValidators.requiredPhone(v, fieldName: 'Head phone'),
        ),
        const SizedBox(height: AppSpacing.s4),
        AppTextField(
          label: 'Official Communication Email',
          urduLabel: 'سرکاری رابطہ ای میل',
          controller: _contactEmail,
          keyboardType: TextInputType.emailAddress,
          leadingIcon: AuthFieldIcons.email,
          validator: (v) {
            if (v != null &&
                v.trim().isNotEmpty &&
                v.trim() == _duplicateEmail) {
              return 'یہ ای میل پہلے سے رجسٹرڈ ہے';
            }
            return AppValidators.email(v);
          },
          onChanged: (v) {
            if (_duplicateEmail != null && v.trim() != _duplicateEmail) {
              setState(() => _duplicateEmail = null);
              _formKeys[2].currentState?.validate();
            }
          },
        ),
        const SizedBox(height: AppSpacing.s4),
        AppTextField(
          label: 'Official Communication Phone',
          urduLabel: 'سرکاری رابطہ فون',
          controller: _contactPhone,
          keyboardType: TextInputType.phone,
          hint: '03001234567 or +9203001234567',
          leadingIcon: AuthFieldIcons.phone,
          validator: (v) =>
              AppValidators.requiredPhone(v, fieldName: 'Official phone'),
        ),
        const SizedBox(height: AppSpacing.s4),
        AppTextField(
          label: 'WhatsApp Number (optional)',
          urduLabel: 'واٹس ایپ نمبر',
          controller: _whatsapp,
          keyboardType: TextInputType.phone,
          hint: '03001234567 or +9203001234567',
          leadingIcon: AuthFieldIcons.whatsapp,
          validator: AppValidators.optionalPakistanPhone,
        ),
        const SizedBox(height: AppSpacing.s4),
        AppPasswordField(
          label: 'Account Password',
          urduLabel: 'اکاؤنٹ پاس ورڈ',
          controller: _password,
          validator: AppValidators.password,
        ),
        const SizedBox(height: AppSpacing.s2),
        ListenableBuilder(
          listenable: _password,
          builder: (_, _) =>
              PasswordRequirementsChecklist(password: _password.text),
        ),
        const SizedBox(height: AppSpacing.s4),
        AppPasswordField(
          label: 'Confirm Password',
          urduLabel: 'پاس ورڈ کی تصدیق',
          controller: _confirmPassword,
          validator: (v) => AppValidators.confirmPassword(v, _password.text),
        ),
      ],
    );
  }

  Widget _step4() {
    final req = _buildRequest();
    final maslakName = _maslakOptions
        .where((m) => m.id == _selectedMaslakId)
        .map((m) => m.name)
        .firstOrNull;
    final categoryNames = _categoryOptions
        .where((c) => _selectedCategoryIds.contains(c.id))
        .map((c) => c.name)
        .join(', ');

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const Directionality(
          textDirection: TextDirection.rtl,
          child: Text(
            'اپنے مدرسے یا ادارے سے متعلق تمام ضروری سرکاری دستاویزات اپلوڈ کریں، مثلاً وفاق المدارس یا متعلقہ بورڈ کا رجسٹریشن سرٹیفکیٹ، قیام کا ثبوت اور دوسری متعلقہ دستاویزات۔ PDF، JPG یا PNG فائل اپلوڈ کی جا سکتی ہے اور ہر فائل کا زیادہ سے زیادہ سائز 5 MB ہے۔',
            style: AppTypography.urduBody,
            textAlign: TextAlign.right,
          ),
        ),
        const SizedBox(height: AppSpacing.s4),
        RegistrationDocumentPicker(
          label: 'Select a Madrasa Document',
          urduLabel: 'مدرسے کی دستاویز منتخب کریں',
          typeOptions: _documentTypeOptions,
          onUpload: _uploadDocument,
        ),
        if (_showValidationErrors &&
            !_documents.any(
              (document) => _establishmentProofTypes.contains(document.type),
            ))
          const RegistrationFieldError(
            message:
                'کم از کم قیام کا ثبوت یا سرکاری رجسٹریشن سرٹیفکیٹ اپلوڈ کرنا ضروری ہے',
          ),
        if (_documents.isNotEmpty) ...[
          const SizedBox(height: AppSpacing.s4),
          Text('Uploaded Documents', style: AppTypography.formLabel),
          const SizedBox(height: AppSpacing.s2),
          ..._documents.map(
            (document) => Padding(
              padding: const EdgeInsets.only(bottom: AppSpacing.s3),
              child: UploadedFileCard(
                filename: document.filename ?? document.fileId,
                subtitle: _documentTypeLabel(document.type),
                onView: () => _openUploadedDocument(document, download: false),
                onDownload: () =>
                    _openUploadedDocument(document, download: true),
                onDelete: () => setState(() => _documents.remove(document)),
              ),
            ),
          ),
        ],
        const SizedBox(height: AppSpacing.s6),
        Text('Review your application', style: AppTypography.h5),
        const SizedBox(height: AppSpacing.s4),
        _reviewRow('Type', req.institutionType.value, editStep: 0),
        _reviewRow('Name', req.name, editStep: 0),
        _reviewRow('Urdu name', req.nameUrdu, editStep: 0),
        _reviewRow('Founding Year', '${req.foundingYear ?? ''}', editStep: 0),
        _reviewRow('Address', req.address ?? '', editStep: 0),
        _reviewRow('City', _selectedCity ?? '', editStep: 0),
        _reviewRow('Categories', categoryNames, editStep: 1),
        _reviewRow('Maslak', maslakName ?? '', editStep: 1),
        _reviewRow(
          'Open to all maslaks',
          _openToAllMaslaks ? 'Yes' : 'No',
          editStep: 1,
        ),
        if ((req.boardAffiliation ?? '').isNotEmpty)
          _reviewRow('Board', req.boardAffiliation!, editStep: 1),
        _reviewRow('Head', req.headName ?? '', editStep: 2),
        _reviewRow('Head phone', req.headPhone ?? '', editStep: 2),
        _reviewRow('Email', req.contactEmail ?? '', editStep: 2),
        _reviewRow('Phone', req.contactPhone ?? '', editStep: 2),
        if ((req.whatsappNumber ?? '').isNotEmpty)
          _reviewRow('WhatsApp', req.whatsappNumber!, editStep: 2),
        if (_documents.isNotEmpty) ...[
          const SizedBox(height: AppSpacing.s2),
          Text('Documents', style: AppTypography.formLabel),
          const SizedBox(height: AppSpacing.s2),
          ..._documents.map(
            (document) => Padding(
              padding: const EdgeInsets.only(bottom: AppSpacing.s3),
              child: UploadedFileCard(
                filename: document.filename ?? document.fileId,
                subtitle: _documentTypeLabel(document.type),
                onView: () => _openUploadedDocument(document, download: false),
                onDownload: () =>
                    _openUploadedDocument(document, download: true),
                onDelete: null,
              ),
            ),
          ),
        ],
        const SizedBox(height: AppSpacing.s4),
        const AuthReviewGuidelinesCard(),
        const SizedBox(height: AppSpacing.s2),
        CheckboxListTile(
          value: _acceptedTerms,
          onChanged: (v) => setState(() => _acceptedTerms = v ?? false),
          title: const Directionality(
            textDirection: TextDirection.rtl,
            child: Text(
              AuthRegistrationMessages.reviewTermsAccepted,
              style: AppTypography.urduLabel,
            ),
          ),
          contentPadding: EdgeInsets.zero,
        ),
        if (_showValidationErrors && !_acceptedTerms)
          const RegistrationFieldError(message: 'شرائط سے اتفاق کرنا ضروری ہے'),
      ],
    );
  }

  Widget _reviewRow(String label, String value, {required int editStep}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.s2),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 120,
            child: Text(
              label,
              style: AppTypography.bodySmall.copyWith(
                color: AppColors.textSecondary,
              ),
            ),
          ),
          Expanded(child: Text(value, style: AppTypography.body)),
          IconButton(
            icon: const Icon(
              Icons.edit_outlined,
              size: 20,
              color: AppColors.primary,
            ),
            onPressed: () => _jumpToStep(editStep),
            padding: EdgeInsets.zero,
            constraints: const BoxConstraints(minWidth: 32, minHeight: 32),
          ),
        ],
      ),
    );
  }

  String _documentTypeLabel(String value) {
    return _documentTypeOptions
            .where((option) => option.value == value)
            .map((option) => '${option.label} / ${option.urduLabel}')
            .firstOrNull ??
        value;
  }
}

extension _FirstOrNull<E> on Iterable<E> {
  E? get firstOrNull {
    final it = iterator;
    if (!it.moveNext()) return null;
    return it.current;
  }
}
