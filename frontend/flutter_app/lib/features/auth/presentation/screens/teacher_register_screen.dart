import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/route_guards.dart';
import '../../../../core/models/reference_dto.dart';
import '../../../../core/utils/validators.dart';
import '../../../../shared/widgets/patterns/app_stepper.dart';
import '../../../../shared/widgets/ui/ui.dart';
import '../../../../theme/app_theme_tokens.dart';
import '../../data/models/auth_dto.dart';
import '../providers/auth_notifier.dart';
import '../widgets/auth_registration_feedback.dart';
import '../widgets/auth_bilingual_widgets.dart';
import '../widgets/auth_review_guidelines_card.dart';
import '../widgets/auth_field_icons.dart';
import '../widgets/auth_form_scaffold.dart';
import '../widgets/registration_classification_widgets.dart';
import '../widgets/password_requirements_checklist.dart';
import '../../../../shared/widgets/form_pickers.dart';

class TeacherRegisterScreen extends ConsumerStatefulWidget {
  const TeacherRegisterScreen({super.key});

  @override
  ConsumerState<TeacherRegisterScreen> createState() =>
      _TeacherRegisterScreenState();
}

class _TeacherRegisterScreenState extends ConsumerState<TeacherRegisterScreen> {
  static const _credentialTypeOptions = <RegistrationDocumentTypeOption>[
    RegistrationDocumentTypeOption(
      value: 'degree',
      label: 'Degree / Deeni Sanad',
      urduLabel: 'ڈگری / دینی سند',
    ),
    RegistrationDocumentTypeOption(
      value: 'certificate',
      label: 'Certificate / Diploma',
      urduLabel: 'سرٹیفکیٹ / ڈپلومہ',
    ),
    RegistrationDocumentTypeOption(
      value: 'ijazah',
      label: 'Ijazah',
      urduLabel: 'اجازہ',
    ),
    RegistrationDocumentTypeOption(
      value: 'other',
      label: 'Other Credential',
      urduLabel: 'دیگر تعلیمی دستاویز',
    ),
  ];

  static const _steps = [
    'Personal & Professional',
    'Credentials & Documents',
    'Review & Confirm',
  ];

  int _step = 0;
  final _scrollController = ScrollController();
  final _formKeys = List.generate(_steps.length, (_) => GlobalKey<FormState>());
  bool _showValidationErrors = false;
  bool _loadingRefs = true;
  String? _refsError;

  List<ReferenceItemDto> _maslakOptions = [];
  List<LocationReferenceDto> _locations = [];
  String? _locationId;

  final _name = TextEditingController();
  final _nameUrdu = TextEditingController();
  final _email = TextEditingController();
  final _password = TextEditingController();
  final _confirmPassword = TextEditingController();
  final _customMaslak = TextEditingController();
  final _qualifications = TextEditingController();
  final _yearsExperience = TextEditingController();
  final _bio = TextEditingController();

  final _newSubjectNameEn = TextEditingController();
  final _newSubjectNameUr = TextEditingController();
  final List<EnteredTeacherSubject> _enteredSubjects = [];

  String? _selectedMaslakId;
  bool _acceptedTerms = false;
  bool _isResubmitMode = false;

  List<({String field, String reason})> _requested = const [];
  String _reviewerMessage = '';

  final List<RegistrationDocumentRef> _credentialDocs = [];

  @override
  void initState() {
    super.initState();
    _password.addListener(_revalidatePasswordConfirmation);
    _loadReferenceData();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _maybeLoadResubmit();
    });
  }

  Future<void> _maybeLoadResubmit() async {}

  @override
  void dispose() {
    _password.removeListener(_revalidatePasswordConfirmation);
    _name.dispose();
    _nameUrdu.dispose();
    _email.dispose();
    _password.dispose();
    _confirmPassword.dispose();
    _customMaslak.dispose();
    _qualifications.dispose();
    _yearsExperience.dispose();
    _bio.dispose();
    _newSubjectNameEn.dispose();
    _newSubjectNameUr.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  void _addEnteredSubject() {}

  void _revalidatePasswordConfirmation() {
    if (!_showValidationErrors && _confirmPassword.text.isEmpty) return;
    _formKeys[_step].currentState?.validate();
  }

  bool get _isOtherMaslakSelected {
    return false;
  }

  Future<void> _loadReferenceData() async {}

  void _retryReferenceLoad() {}

  RegisterTeacherRequest _buildRequest() {
    throw UnimplementedError();
  }

  Future<bool> _uploadCredential(PlatformFile file, String documentType) async {
    return false;
  }

  Future<void> _openUploadedCredential(
    RegistrationDocumentRef document, {
    required bool download,
  }) async {}

  void _next() {}

  void _back() {}

  int _stepForField(String field) => field == 'credential_documents' ? 1 : 0;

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
      title: 'Teacher Registration',
      urduTitle: 'استاد کے طور پر رجسٹریشن',
      onBack: _back,
      showBackButton: true,
      scrollController: _scrollController,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const AuthBrandingHeader(
            englishSubtitle: 'Register as Teacher / Aalim-Qari',
            urduSubtitle: 'استاد / عالم قاری کے طور پر رجسٹر کریں',
          ),
          const SizedBox(height: AppSpacing.s6),
          AppStepper(steps: _steps, currentIndex: _step),
          const SizedBox(height: AppSpacing.s6),
          if (_isResubmitMode &&
              (_requested.isNotEmpty || _reviewerMessage.isNotEmpty)) ...[
            _RequestedChangesBanner(
              requested: _requested,
              reviewerMessage: _reviewerMessage,
              onOpen: (field) => _jumpToStep(_stepForField(field)),
            ),
            const SizedBox(height: AppSpacing.s4),
          ],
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
                    'حوالہ ڈیٹا لوڈ نہیں ہو سکا۔',
                    style: AppTypography.body.copyWith(
                      fontFamily: AppTypography.fontUrdu,
                      height: 24 / 14,
                      color: AppColors.error,
                    ),
                    textAlign: TextAlign.right,
                    textDirection: TextDirection.rtl,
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
            if (_step < _steps.length - 1)
              AppPrimaryButton(
                label: 'Continue',
                urduLabel: 'جاری رکھیں',
                onPressed: _next,
              )
            else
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
      _ => _step3(),
    };
  }

  Widget _step1() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        RegistrationFormSection(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              AppTextField(
                label: 'Full Name (English)',
                urduLabel: 'پورا نام انگریزی میں',
                controller: _name,
                leadingIcon: AuthFieldIcons.person,
                onChanged: (_) => setState(() {}),
                validator: (value) {
                  final name = value?.trim() ?? '';
                  if (name.isEmpty) return 'پورا نام درج کرنا ضروری ہے';
                  if (name.length < 3) {
                    return 'نام کم از کم 3 حروف کا ہونا چاہیے';
                  }
                  if (name.length > 80) {
                    return 'نام 80 حروف سے زیادہ نہیں ہو سکتا';
                  }
                  return null;
                },
              ),
              const SizedBox(height: AppSpacing.s4),
              AppTextField(
                label: 'Full Name (Urdu)',
                urduLabel: 'پورا نام اردو میں',
                controller: _nameUrdu,
                leadingIcon: const Icon(Icons.translate_rounded),
                textDirection: TextDirection.rtl,
                onChanged: (_) => setState(() {}),
                validator: (value) =>
                    AppValidators.personName(value, fieldName: 'Urdu name'),
              ),
              const SizedBox(height: AppSpacing.s4),
              AppSearchableDropdown<String>(
                key: ValueKey('teacher-city-$_locationId'),
                label: 'City',
                urduLabel: 'شہر',
                hint: 'Select city',
                value: _locationId,
                items: _locations.map((l) => l.id).toList(),
                itemLabel: (id) {
                  for (final l in _locations) {
                    if (l.id == id) return l.city ?? '';
                  }
                  return id;
                },
                leadingIcon: AuthFieldIcons.district,
                onChanged: (v) => setState(() => _locationId = v),
                validator: (value) =>
                    value == null ? 'شہر منتخب کرنا ضروری ہے' : null,
              ),
              const SizedBox(height: AppSpacing.s4),
              if (!_isResubmitMode) ...[
                AppTextField(
                  label: 'Email Address',
                  urduLabel: 'ای میل ایڈریس',
                  controller: _email,
                  keyboardType: TextInputType.emailAddress,
                  leadingIcon: AuthFieldIcons.email,
                  validator: AppValidators.email,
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
                  validator: (v) =>
                      AppValidators.confirmPassword(v, _password.text),
                ),
              ],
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
                  urduLabel: 'مسلک / درجہ بندی کی وضاحت کریں',
                  controller: _customMaslak,
                  leadingIcon: const Icon(Icons.edit_note_rounded),
                  hint: 'e.g. Ahl-e-Sunnat, Salafi, etc.',
                  validator: (v) => _isOtherMaslakSelected
                      ? AppValidators.required(v, fieldName: 'Maslak')
                      : null,
                ),
              ],
              if (_showValidationErrors && _selectedMaslakId == null)
                const RegistrationFieldError(
                  message: 'مسلک منتخب کرنا ضروری ہے',
                ),
            ],
          ),
        ),
        RegistrationFormSection(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const ClassificationSectionLabel(
                label: 'Subjects Capable of Teaching',
                urduLabel: 'تدریس کے قابل مضامین',
                showInfoIcon: true,
              ),
              const SizedBox(height: AppSpacing.s2),
              Text(
                'Add subjects you are capable of teaching one by one (English, Urdu, or both):',
                style: AppTypography.bodySmall.copyWith(
                  color: AppColors.textSecondary,
                ),
              ),
              const SizedBox(height: AppSpacing.s3),
              Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  AppTextField(
                    label: 'Subject Name (English)',
                    urduLabel: 'مضمون کا نام (انگریزی)',
                    hint: 'e.g. Fiqh, Hadith, Arabic Grammar',
                    controller: _newSubjectNameEn,
                    textInputAction: TextInputAction.next,
                  ),
                  const SizedBox(height: AppSpacing.s3),
                  Directionality(
                    textDirection: TextDirection.rtl,
                    child: AppTextField(
                      label: 'Subject Name (Urdu)',
                      urduLabel: 'مضمون کا نام (اردو)',
                      hint: 'مثال: فقہ، حدیث، علم النحو',
                      controller: _newSubjectNameUr,
                      textDirection: TextDirection.rtl,
                      textInputAction: TextInputAction.done,
                      onFieldSubmitted: (_) => _addEnteredSubject(),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.s2),
              SizedBox(
                width: double.infinity,
                child: AppPrimaryButton(
                  label: '+ Add Subject',
                  isSmall: false,
                  onPressed: _addEnteredSubject,
                ),
              ),
              if (_enteredSubjects.isNotEmpty) ...[
                const SizedBox(height: AppSpacing.s3),
                Wrap(
                  spacing: AppSpacing.s2,
                  runSpacing: AppSpacing.s2,
                  children: _enteredSubjects.map((sub) {
                    return Chip(
                      label: Text(
                        sub.displayLabel,
                        style: const TextStyle(fontWeight: FontWeight.w600),
                      ),
                      backgroundColor: AppColors.primarySubtle,
                      deleteIcon: const Icon(Icons.close_rounded, size: 18),
                      onDeleted: () =>
                          setState(() => _enteredSubjects.remove(sub)),
                    );
                  }).toList(),
                ),
              ],
              if (_showValidationErrors && _enteredSubjects.isEmpty)
                const RegistrationFieldError(
                  message: 'کم از کم ایک مضمون شامل کرنا ضروری ہے',
                ),
            ],
          ),
        ),
        RegistrationFormSection(
          showDivider: false,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              AppTextField(
                label: 'Qualifications / Educational Background',
                urduLabel: 'تعلیمی قابلیت',
                controller: _qualifications,
                maxLines: 4,
                hint: 'Degrees, ijazahs, Dars-e-Nizami completion…',
                leadingIcon: AuthFieldIcons.qualifications,
                onChanged: (_) => setState(() {}),
                validator: (value) {
                  final text = value?.trim() ?? '';
                  if (text.isEmpty) return 'تعلیمی قابلیت درج کرنا ضروری ہے';
                  if (text.length < 10) {
                    return 'تعلیمی قابلیت کم از کم 10 حروف میں درج کریں';
                  }
                  if (text.length > 1000) {
                    return 'تعلیمی قابلیت 1000 حروف سے زیادہ نہیں ہو سکتی';
                  }
                  return null;
                },
              ),
              Align(
                alignment: Alignment.centerRight,
                child: Text(
                  '${_qualifications.text.length}/1000',
                  style: AppTypography.bodySmall.copyWith(
                    color: AppColors.textSecondary,
                  ),
                ),
              ),
              const SizedBox(height: AppSpacing.s4),
              AppTextField(
                label: 'Years of Teaching Experience',
                urduLabel: 'تدریسی تجربہ (سال)',
                controller: _yearsExperience,
                keyboardType: TextInputType.number,
                hint: 'e.g. 5',
                leadingIcon: AuthFieldIcons.experience,
                validator: (value) {
                  final years = int.tryParse(value?.trim() ?? '');
                  if ((value?.trim() ?? '').isEmpty) {
                    return 'تدریسی تجربہ درج کرنا ضروری ہے';
                  }
                  if (years == null || years < 0 || years > 70) {
                    return 'تدریسی تجربہ 0 سے 70 سال کے درمیان درج کریں';
                  }
                  return null;
                },
              ),
              const SizedBox(height: AppSpacing.s4),
              AppTextField(
                label: 'Brief Bio (optional)',
                urduLabel: 'تعارف (اختیاری)',
                leadingIcon: AuthFieldIcons.bio,
                controller: _bio,
                maxLines: 3,
                showLanguageToggle: true,
                hint: 'Introduce yourself to madrasas…',
                onChanged: (_) => setState(() {}),
                validator: (value) => (value?.length ?? 0) > 500
                    ? 'تعارف 500 حروف سے زیادہ نہیں ہو سکتا'
                    : null,
              ),
              Align(
                alignment: Alignment.centerRight,
                child: Text(
                  '${_bio.text.length}/500',
                  style: AppTypography.bodySmall.copyWith(
                    color: AppColors.textSecondary,
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _step2() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const _TeacherDocumentGuidance(),
        const SizedBox(height: AppSpacing.s4),
        RegistrationDocumentPicker(
          label: 'Select a Credential Document',
          urduLabel: 'سند کی دستاویز منتخب کریں',
          typeOptions: _credentialTypeOptions,
          onUpload: _uploadCredential,
          maxFilesReached: _credentialDocs.length >= 10,
        ),
        const SizedBox(height: AppSpacing.s2),
        Text(
          'PDF, JPG, or PNG. Max 5 MB per file. Up to 10 files.',
          style: AppTypography.bodySmall.copyWith(
            color: AppColors.textSecondary,
          ),
        ),
        if (_credentialDocs.isNotEmpty) ...[
          const SizedBox(height: AppSpacing.s4),
          ..._credentialDocs.map(
            (doc) => Padding(
              padding: const EdgeInsets.only(bottom: AppSpacing.s3),
              child: UploadedFileCard(
                filename: doc.filename ?? doc.fileId,
                subtitle: _credentialTypeLabel(doc.type),
                onView: () => _openUploadedCredential(doc, download: false),
                onDownload: () => _openUploadedCredential(doc, download: true),
                onDelete: () => setState(() => _credentialDocs.remove(doc)),
              ),
            ),
          ),
        ],
        if (_showValidationErrors && _credentialDocs.isEmpty) ...[
          const SizedBox(height: AppSpacing.s2),
          const RegistrationFieldError(
            message: 'کم از کم ایک دستاویز اپلوڈ کرنا ضروری ہے',
          ),
        ],
      ],
    );
  }

  Widget _step3() {
    final req = _buildRequest();
    final maslakName = _maslakOptions
        .where((m) => m.id == _selectedMaslakId)
        .map((m) => m.name)
        .firstOrNull;
    final locationLabel = _locations
        .where((l) => l.id == _locationId)
        .map((l) => l.city ?? '')
        .firstOrNull;
    final subjectNames = _enteredSubjects.map((s) => s.displayLabel).join(', ');

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const AuthReviewGuidelinesCard(),
        const SizedBox(height: AppSpacing.s4),
        Align(
          alignment: Alignment.centerRight,
          child: Text(
            'اپنی درخواست کا جائزہ لیں',
            style: AppTypography.h5.copyWith(
              fontFamily: AppTypography.fontUrdu,
              height: 26 / 16,
            ),
            textDirection: TextDirection.rtl,
          ),
        ),
        const SizedBox(height: AppSpacing.s4),
        _reviewRow('Full Name', req.fullName, editStep: 0),
        _reviewRow('Urdu Name', req.fullNameUrdu, editStep: 0),
        _reviewRow('City', locationLabel ?? '', editStep: 0),
        _reviewRow('Email', req.email, editStep: 0),
        _reviewRow('Maslak', maslakName ?? '', editStep: 0),
        _reviewRow('Subjects', subjectNames, editStep: 0),
        _reviewRow('Qualifications', req.qualifications, editStep: 0),
        _reviewRow('Experience', '${req.yearsExperience} years', editStep: 0),
        if ((req.bio ?? '').isNotEmpty)
          _reviewRow('Bio', req.bio!, editStep: 0),
        const SizedBox(height: AppSpacing.s4),
        Text('Credentials', style: AppTypography.formLabel),
        const SizedBox(height: AppSpacing.s2),
        ..._credentialDocs.map(
          (doc) => Padding(
            padding: const EdgeInsets.only(bottom: AppSpacing.s3),
            child: UploadedFileCard(
              filename: doc.filename ?? doc.fileId,
              subtitle: _credentialTypeLabel(doc.type),
              showSuccess: true,
              onView: () => _openUploadedCredential(doc, download: false),
              onDownload: () => _openUploadedCredential(doc, download: true),
              onDelete: null,
            ),
          ),
        ),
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

  String _credentialTypeLabel(String value) {
    return _credentialTypeOptions
            .where((option) => option.value == value)
            .map((option) => '${option.label} / ${option.urduLabel}')
            .firstOrNull ??
        value;
  }
}

class _TeacherDocumentGuidance extends StatelessWidget {
  const _TeacherDocumentGuidance();

  @override
  Widget build(BuildContext context) {
    final style = AppTypography.body.copyWith(
      fontFamily: AppTypography.fontUrdu,
      height: 1.8,
      color: AppColors.textPrimary,
    );
    return Container(
      padding: const EdgeInsets.all(AppSpacing.s4),
      decoration: BoxDecoration(
        color: AppColors.primarySubtle,
        borderRadius: BorderRadius.circular(AppRadius.lg),
        border: Border.all(color: AppColors.primary.withValues(alpha: 0.25)),
      ),
      child: Directionality(
        textDirection: TextDirection.rtl,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              'براہِ کرم اپنی تعلیمی یا دینی قابلیت کی تصدیق کے لیے درج ذیل میں سے کم از کم ایک دستاویز اپلوڈ کریں:',
              style: style,
              textAlign: TextAlign.right,
            ),
            const SizedBox(height: AppSpacing.s2),
            Text(
              'شہادۃ العالمیہ کی سند، حفظِ قرآن کی سند، قراءت یا تجوید کی سند، اجازت نامہ (Ijazah)، یونیورسٹی ڈگری، تدریسی ڈپلومہ، یا متعلقہ مضمون کا سرٹیفکیٹ۔',
              style: style.copyWith(fontWeight: FontWeight.w700),
              textAlign: TextAlign.right,
            ),
            const SizedBox(height: AppSpacing.s2),
            Text(
              'دستاویز واضح، مکمل اور قابلِ مطالعہ ہونی چاہیے۔',
              style: style,
              textAlign: TextAlign.right,
            ),
          ],
        ),
      ),
    );
  }
}

extension _FirstOrNull<E> on Iterable<E> {
  E? get firstOrNull {
    final it = iterator;
    if (!it.moveNext()) return null;
    return it.current;
  }
}

class EnteredTeacherSubject {
  EnteredTeacherSubject({required this.name, required this.nameUr});
  final String name;
  final String nameUr;

  String get displayLabel {
    return '';
  }

  Map<String, dynamic> toJson() => {
    'name': name.isNotEmpty ? name : nameUr,
    'name_ur': nameUr.isNotEmpty ? nameUr : name,
  };
}

const _teacherFieldLabels = <String, (String, String)>{
  'full_name': ('Full name (English)', 'پورا نام انگریزی میں'),
  'full_name_ur': ('Full name (Urdu)', 'پورا نام اردو میں'),
  'location_id': ('City', 'شہر'),
  'maslak_id': ('Maslak', 'مسلک'),
  'custom_maslak': ('Maslak', 'مسلک'),
  'qualifications': ('Qualifications', 'تعلیمی قابلیت'),
  'years_experience': ('Years of experience', 'تدریسی تجربہ (سال)'),
  'subjects': ('Subjects', 'مضامین'),
  'bio': ('Bio', 'مختصر تعارف'),
  'credential_documents': ('Credential documents', 'اسناد کی دستاویزات'),
};

class _RequestedChangesBanner extends StatelessWidget {
  const _RequestedChangesBanner({
    required this.requested,
    required this.reviewerMessage,
    required this.onOpen,
  });

  final List<({String field, String reason})> requested;
  final String reviewerMessage;
  final ValueChanged<String> onOpen;

  @override
  Widget build(BuildContext context) {
    return Container(
      key: const Key('requested-changes-banner'),
      padding: const EdgeInsets.all(AppSpacing.s4),
      decoration: BoxDecoration(
        color: AppColors.warningSubtle,
        borderRadius: BorderRadius.circular(AppRadius.lg),
        border: Border.all(color: AppColors.warning),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text('Changes requested', style: AppTypography.h6),
          Text(
            'پلیٹ فارم نے نیچے دی گئی معلومات میں تبدیلی مانگی ہے۔ صرف یہی حصے بدلیں اور دوبارہ جمع کریں۔',
            style: AppTypography.urduBody.copyWith(
              color: AppColors.textPrimary,
            ),
            textAlign: TextAlign.right,
            textDirection: TextDirection.rtl,
          ),
          if (reviewerMessage.isNotEmpty) ...[
            const SizedBox(height: AppSpacing.s2),
            Text(
              reviewerMessage,
              style: AppTypography.bodySmall.copyWith(
                color: AppColors.textSecondary,
                fontStyle: FontStyle.italic,
              ),
            ),
          ],
          for (final item in requested) ...[
            const Divider(height: AppSpacing.s5),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Text(
                        _teacherFieldLabels[item.field]?.$1 ?? item.field,
                        style: AppTypography.body.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      if (_teacherFieldLabels[item.field] != null)
                        Text(
                          _teacherFieldLabels[item.field]!.$2,
                          style: AppTypography.urduLabel,
                          textAlign: TextAlign.right,
                          textDirection: TextDirection.rtl,
                        ),
                      if (item.reason.isNotEmpty)
                        Text(
                          item.reason,
                          style: AppTypography.bodySmall.copyWith(
                            color: AppColors.textSecondary,
                          ),
                        ),
                    ],
                  ),
                ),
                if (_teacherFieldLabels.containsKey(item.field))
                  AppTextButton(
                    label: 'Open',
                    onPressed: () => onOpen(item.field),
                  ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}
