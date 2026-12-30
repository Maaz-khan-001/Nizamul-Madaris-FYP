import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/route_guards.dart';
import '../../../../core/utils/validators.dart';
import '../../../../providers/platform_providers.dart';
import '../../../../shared/widgets/ui/ui.dart';
import '../../../../theme/app_theme_tokens.dart';
import '../providers/auth_notifier.dart';
import '../widgets/auth_bilingual_widgets.dart';
import '../widgets/auth_field_icons.dart';
import '../widgets/auth_form_scaffold.dart';
import '../widgets/auth_google_sign_in_section.dart';
import '../widgets/password_requirements_checklist.dart';

class StudentRegisterScreen extends ConsumerStatefulWidget {
  const StudentRegisterScreen({super.key});

  @override
  ConsumerState<StudentRegisterScreen> createState() =>
      _StudentRegisterScreenState();
}

class _StudentRegisterScreenState extends ConsumerState<StudentRegisterScreen> {
  final _formKey = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _nameUrdu = TextEditingController();
  final _email = TextEditingController();
  final _password = TextEditingController();
  final _confirm = TextEditingController();

  bool _acceptedTerms = false;
  bool _canSubmit = false;
  bool _googleLoading = false;
  String? _emailServerError;

  @override
  void initState() {
    super.initState();
    _name.addListener(_updateCanSubmit);
    _nameUrdu.addListener(_updateCanSubmit);
    _email.addListener(_updateCanSubmit);
    _password.addListener(_updateCanSubmit);
    _confirm.addListener(_updateCanSubmit);
  }

  @override
  void dispose() {
    _name.removeListener(_updateCanSubmit);
    _nameUrdu.removeListener(_updateCanSubmit);
    _email.removeListener(_updateCanSubmit);
    _password.removeListener(_updateCanSubmit);
    _confirm.removeListener(_updateCanSubmit);
    _name.dispose();
    _nameUrdu.dispose();
    _email.dispose();
    _password.dispose();
    _confirm.dispose();
    super.dispose();
  }

  void _updateCanSubmit() {}

  void _back() {
    if (context.canPop()) {
      context.pop();
    } else {
      context.go(Routes.register);
    }
  }

  Future<void> _submit() async {}

  Future<void> _googleSignIn() async {}

  @override
  Widget build(BuildContext context) {
    final isLoading = ref.watch(authStateProvider).isLoading;
    final flagsAsync = ref.watch(featureFlagsProvider);
    final showGoogle = isStudentGoogleOAuthAvailable(flagsAsync);

    return AuthFormScaffold(
      title: 'Create Account',
      urduTitle: 'اکاؤنٹ بنائیں',
      onBack: _back,
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const AuthBrandingHeader(
              englishSubtitle: 'Create your student or public account',
              urduSubtitle: 'اپنا طالب علم یا عوامی اکاؤنٹ بنائیں',
            ),
            const SizedBox(height: AppSpacing.s8),
            AppTextField(
              label: 'Full Name (English)',
              urduLabel: 'پورا نام انگریزی میں',
              controller: _name,
              textInputAction: TextInputAction.next,
              validator: AppValidators.personName,
              leadingIcon: AuthFieldIcons.person,
            ),
            const SizedBox(height: AppSpacing.s4),
            AppTextField(
              label: 'Full Name (Urdu)',
              urduLabel: 'پورا نام اردو میں',
              controller: _nameUrdu,
              textDirection: TextDirection.rtl,
              textInputAction: TextInputAction.next,
              validator: (value) =>
                  AppValidators.personName(value, fieldName: 'Urdu name'),
              leadingIcon: const Icon(Icons.translate_rounded),
            ),
            const SizedBox(height: AppSpacing.s4),
            AppTextField(
              label: 'Email Address',
              urduLabel: 'ای میل ایڈریس',
              hint: 'you@example.com',
              controller: _email,
              keyboardType: TextInputType.emailAddress,
              textInputAction: TextInputAction.next,
              validator: (v) {
                if (_emailServerError != null) return _emailServerError;
                return AppValidators.email(v);
              },
              leadingIcon: AuthFieldIcons.email,
            ),
            if (_emailServerError != null)
              Padding(
                padding: const EdgeInsets.only(
                  top: AppSpacing.s1,
                  bottom: AppSpacing.s1,
                ),
                child: Align(
                  alignment: AlignmentDirectional.centerEnd,
                  child: AppTextButton(
                    label: 'Already have an account? Log in',
                    onPressed: () =>
                        context.go('${Routes.login}?audience=student'),
                  ),
                ),
              ),
            const SizedBox(height: AppSpacing.s4),
            AppPasswordField(
              label: 'Password',
              urduLabel: 'پاس ورڈ',
              controller: _password,
              helperText: 'Minimum 8 characters, 1 uppercase letter, 1 number',
              validator: AppValidators.password,
              textInputAction: TextInputAction.next,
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
              controller: _confirm,
              validator: (v) =>
                  AppValidators.confirmPassword(v, _password.text),
              textInputAction: TextInputAction.done,
            ),
            const SizedBox(height: AppSpacing.s4),
            CheckboxListTile(
              value: _acceptedTerms,
              onChanged: (v) {
                setState(() => _acceptedTerms = v ?? false);
                _updateCanSubmit();
              },
              title: const Text(
                'I agree to the Nizam ul Madaris Terms & Conditions.',
              ),
              controlAffinity: ListTileControlAffinity.leading,
              contentPadding: EdgeInsets.zero,
            ),
            const SizedBox(height: AppSpacing.s4),
            AppPrimaryButton(
              label: 'Create Account',
              urduLabel: 'اکاؤنٹ بنائیں',
              isLoading: isLoading,
              onPressed: _canSubmit && !isLoading ? _submit : null,
            ),
            AuthGoogleSignInSection(
              visible: showGoogle,
              loading: _googleLoading,
              disabled: isLoading || _googleLoading,
              onPressed: _googleSignIn,
            ),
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
                    onPressed: () =>
                        context.go('${Routes.login}?audience=student'),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
