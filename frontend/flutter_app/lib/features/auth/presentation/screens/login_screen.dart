import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../app/route_guards.dart';
import '../../../../core/config/env_config.dart';
import '../../../../core/utils/validators.dart';
import '../../../../providers/platform_providers.dart';
import '../../../../shared/widgets/ui/ui.dart';
import '../../../../theme/app_theme_tokens.dart';
import '../providers/auth_notifier.dart';
import '../widgets/auth_bilingual_widgets.dart';
import '../widgets/auth_field_icons.dart';
import '../widgets/auth_form_scaffold.dart';
import '../widgets/auth_google_sign_in_section.dart';

class LoginScreen extends ConsumerStatefulWidget {
  const LoginScreen({super.key});

  @override
  ConsumerState<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends ConsumerState<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _email = TextEditingController();
  final _password = TextEditingController();

  bool _rememberMe = false;
  bool _canSubmit = false;
  bool _googleLoading = false;
  bool _loadedRememberedEmail = false;

  bool _isStudentAudience(BuildContext context) {
    final audience = GoRouterState.of(context).uri.queryParameters['audience'];
    return audience == 'student';
  }

  @override
  void initState() {
    super.initState();
    _email.addListener(_updateCanSubmit);
    _password.addListener(_updateCanSubmit);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_loadedRememberedEmail) {
      _loadedRememberedEmail = true;
      _loadRememberedEmail();
    }
  }

  Future<void> _loadRememberedEmail() async {}

  void _updateCanSubmit() {
    final next = _email.text.trim().isNotEmpty && _password.text.isNotEmpty;
    if (next != _canSubmit) setState(() => _canSubmit = next);
  }

  @override
  void dispose() {
    _email.removeListener(_updateCanSubmit);
    _password.removeListener(_updateCanSubmit);
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _submit() async {}

  Future<void> _googleSignIn() async {}

  Future<void> _editServerAddress() async {}

  @override
  Widget build(BuildContext context) {
    final isLoading = ref.watch(authStateProvider).isLoading;
    final flagsAsync = ref.watch(featureFlagsProvider);
    final studentAudience = _isStudentAudience(context);
    final showGoogle =
        studentAudience && isStudentGoogleOAuthAvailable(flagsAsync);

    return AuthFormScaffold(
      title: 'Log In',
      hideAppBarTitle: true,
      showBackButton: true,
      onBack: () => context.go(Routes.register),
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const AuthBrandingHeader(
              englishSubtitle: 'Log in to your account',
              centerEnglish: true,
            ),
            if (!EnvConfig.isProduction)
              Align(
                alignment: Alignment.centerRight,
                child: TextButton.icon(
                  onPressed: _editServerAddress,
                  icon: const Icon(Icons.dns_outlined, size: 18),
                  label: const Text('Server address (testing)'),
                ),
              ),
            Container(
              margin: const EdgeInsets.only(
                top: AppSpacing.s4,
                bottom: AppSpacing.s2,
              ),
              padding: const EdgeInsets.all(AppSpacing.s3),
              decoration: BoxDecoration(
                color: const Color(0xFFF0FDF4),
                borderRadius: BorderRadius.circular(AppRadius.md),
                border: Border.all(color: const Color(0xFF86EFAC), width: 1),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Icon(
                    Icons.info_outline_rounded,
                    color: Color(0xFF16A34A),
                    size: 20,
                  ),
                  const SizedBox(width: AppSpacing.s3),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Text(
                          'نوٹ: گوگل لاگ ان صرف طلباء اور عوام کے لیے ہے۔ اساتذہ اور مدارس کو رجسٹرڈ ای میل اور پاس ورڈ استعمال کرنا ہوگا۔',
                          style: AppTypography.urduBody.copyWith(
                            color: const Color(0xFF14532D),
                            fontWeight: FontWeight.w600,
                            height: 1.45,
                          ),
                          textDirection: TextDirection.rtl,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.s4),
            AppTextField(
              label: 'Email Address',
              urduLabel: 'ای میل ایڈریس',
              hint: 'you@example.com',
              controller: _email,
              keyboardType: TextInputType.emailAddress,
              textInputAction: TextInputAction.next,
              validator: AppValidators.email,
              leadingIcon: AuthFieldIcons.email,
            ),
            const SizedBox(height: AppSpacing.s4),
            AppPasswordField(
              label: 'Password',
              urduLabel: 'پاس ورڈ',
              controller: _password,
              validator: (v) =>
                  (v == null || v.isEmpty) ? 'پاس ورڈ درج کرنا ضروری ہے' : null,
              textInputAction: TextInputAction.done,
              onFieldSubmitted: (_) => _submit(),
            ),
            const SizedBox(height: AppSpacing.s2),

            Wrap(
              alignment: WrapAlignment.spaceBetween,
              spacing: AppSpacing.s3,
              runSpacing: AppSpacing.s2,
              children: [
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    SizedBox(
                      width: 20,
                      height: 20,
                      child: Checkbox(
                        value: _rememberMe,
                        activeColor: AppColors.primary,
                        materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                        visualDensity: VisualDensity.compact,
                        onChanged: (v) =>
                            setState(() => _rememberMe = v ?? false),
                      ),
                    ),
                    const SizedBox(width: AppSpacing.s2),
                    Flexible(
                      child: GestureDetector(
                        onTap: () => setState(() => _rememberMe = !_rememberMe),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('Remember me', style: AppTypography.bodySmall),
                            Text(
                              'مجھے یاد رکھیں',
                              style: AppTypography.bodySmall.copyWith(
                                fontFamily: AppTypography.fontUrdu,
                                height: 22 / 13,
                                color: AppColors.textSecondary,
                              ),
                              textDirection: TextDirection.rtl,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
                GestureDetector(
                  onTap: () => context.push(Routes.forgotPassword),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(
                        'Forgot Password?',
                        style: AppTypography.bodySmall.copyWith(
                          color: AppColors.primary,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      Text(
                        'پاس ورڈ بھول گئے؟',
                        style: AppTypography.bodySmall.copyWith(
                          fontFamily: AppTypography.fontUrdu,
                          height: 22 / 13,
                          color: AppColors.primary,
                        ),
                        textDirection: TextDirection.rtl,
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.s4),
            AppPrimaryButton(
              label: 'Log In',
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
                    "Don't have an account?",
                    style: AppTypography.bodySmall.copyWith(
                      color: AppColors.textSecondary,
                    ),
                  ),
                  AppTextButton(
                    label: 'Register',
                    onPressed: () => context.go(
                      studentAudience
                          ? Routes.registerStudent
                          : Routes.register,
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
}
