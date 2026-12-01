import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../app/route_guards.dart';
import '../../../../core/utils/validators.dart';
import '../../../../shared/widgets/ui/ui.dart';
import '../../../../theme/app_theme_tokens.dart';
import '../widgets/auth_bilingual_widgets.dart';
import '../widgets/auth_field_icons.dart';
import '../widgets/auth_form_scaffold.dart';
import '../widgets/password_requirements_checklist.dart';

class ForgotPasswordScreen extends ConsumerStatefulWidget {
  const ForgotPasswordScreen({super.key});

  @override
  ConsumerState<ForgotPasswordScreen> createState() =>
      _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends ConsumerState<ForgotPasswordScreen> {
  final _formKey = GlobalKey<FormState>();
  final _email = TextEditingController();
  bool _submitted = false;
  bool _loading = false;
  bool _canSubmit = false;
  int _rateLimitSeconds = 0;
  Timer? _rateLimitTimer;

  @override
  void initState() {
    super.initState();
    _email.addListener(_updateCanSubmit);
  }

  void _updateCanSubmit() {
    final valid = AppValidators.email(_email.text) == null;
    if (valid != _canSubmit) setState(() => _canSubmit = valid);
  }

  @override
  void dispose() {
    _rateLimitTimer?.cancel();
    _email.removeListener(_updateCanSubmit);
    _email.dispose();
    super.dispose();
  }

  String _formatCooldown(int totalSeconds) {
    final m = totalSeconds ~/ 60;
    final s = totalSeconds % 60;
    return '$m:${s.toString().padLeft(2, '0')}';
  }

  Future<void> _submit() async {}

  @override
  Widget build(BuildContext context) {
    return AuthFormScaffold(
      title: 'Forgot Password',
      urduTitle: 'پاس ورڈ بھول گئے؟',
      onBack: () => context.pop(),
      child: _submitted ? _confirmation() : _form(),
    );
  }

  Widget _form() {
    return AppCard(
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const AuthIllustrationCircle(icon: Icons.lock_outline),
            const SizedBox(height: AppSpacing.s4),
            BilingualRow(
              english: 'Reset Your Password',
              urdu: 'اپنا پاس ورڈ دوبارہ سیٹ کریں',
              englishStyle: AppTypography.h5,
              urduStyle: AppTypography.h5.copyWith(
                fontFamily: AppTypography.fontUrdu,
                height: 26 / 16,
              ),
            ),
            const SizedBox(height: AppSpacing.s3),
            Text(
              "Enter your registered email and we'll send you a secure "
              'password reset link if an account exists.',
              style: AppTypography.body.copyWith(
                color: AppColors.textSecondary,
              ),
            ),
            Align(
              alignment: Alignment.centerRight,
              child: Text(
                'اپنا رجسٹرڈ ای میل درج کریں۔ اگر اکاؤنٹ موجود ہے تو ہم آپ کو '
                'پاس ورڈ ری سیٹ کرنے کا محفوظ لنک بھیج دیں گے۔',
                style: AppTypography.body.copyWith(
                  fontFamily: AppTypography.fontUrdu,
                  height: 24 / 14,
                  color: AppColors.textSecondary,
                ),
                textAlign: TextAlign.right,
              ),
            ),
            if (_rateLimitSeconds > 0) ...[
              const SizedBox(height: AppSpacing.s4),
              Container(
                padding: const EdgeInsets.all(AppSpacing.s3),
                decoration: BoxDecoration(
                  color: AppColors.warningSubtle,
                  borderRadius: BorderRadius.circular(AppRadius.lg),
                ),
                child: Text(
                  'Too many reset requests. Try again in ${_formatCooldown(_rateLimitSeconds)}.',
                  style: AppTypography.bodySmall.copyWith(
                    color: AppColors.warning,
                  ),
                  textAlign: TextAlign.center,
                ),
              ),
            ],
            const SizedBox(height: AppSpacing.s6),
            AppTextField(
              label: 'Email Address',
              urduLabel: 'ای میل ایڈریس',
              hint: 'you@example.com',
              controller: _email,
              keyboardType: TextInputType.emailAddress,
              validator: AppValidators.email,
              readOnly: _loading,
              leadingIcon: AuthFieldIcons.email,
            ),
            const SizedBox(height: AppSpacing.s6),
            AppPrimaryButton(
              label: 'Send Reset Link',
              urduLabel: 'ری سیٹ لنک بھیجیں',
              isLoading: _loading,
              onPressed: _canSubmit && _rateLimitSeconds == 0 && !_loading
                  ? _submit
                  : null,
            ),
            Center(
              child: AppTextButton(
                label: 'Back to Login',
                urduLabel: 'لاگ ان پر واپس',
                onPressed: () => context.go(Routes.login),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _confirmation() {
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const AuthIllustrationCircle(
            icon: Icons.mail_outline,
            backgroundColor: AppColors.infoSubtle,
            iconColor: AppColors.info,
          ),
          const SizedBox(height: AppSpacing.s4),
          BilingualRow(
            english: 'Check Your Email',
            urdu: 'اپنا ای میل چیک کریں',
            englishStyle: AppTypography.h5,
            urduStyle: AppTypography.h5.copyWith(
              fontFamily: AppTypography.fontUrdu,
              height: 26 / 16,
            ),
          ),
          const SizedBox(height: AppSpacing.s3),
          Text(
            'If an account with this email exists, a reset link has been sent to '
            'your inbox. Check your spam folder if you don\'t see it within a few '
            'minutes. The link will expire after a limited time and can be used '
            'only once.',
            style: AppTypography.body.copyWith(color: AppColors.textSecondary),
          ),
          Align(
            alignment: Alignment.centerRight,
            child: Text(
              'اگر اس ای میل کے ساتھ اکاؤنٹ موجود ہے تو آپ کے ان باکس میں '
              'ری سیٹ لنک بھیج دیا گیا ہے۔',
              style: AppTypography.body.copyWith(
                fontFamily: AppTypography.fontUrdu,
                height: 24 / 14,
                color: AppColors.textSecondary,
              ),
              textAlign: TextAlign.right,
            ),
          ),
          const SizedBox(height: AppSpacing.s6),
          AppPrimaryButton(
            label: 'Back to Login',
            urduLabel: 'لاگ ان پر واپس',
            onPressed: () => context.go(Routes.login),
          ),
          Center(
            child: AppTextButton(
              label: "Didn't receive it? Try again",
              urduLabel: 'دوبارہ کوشش کریں',
              onPressed: () => setState(() => _submitted = false),
            ),
          ),
        ],
      ),
    );
  }
}

class ResetPasswordScreen extends ConsumerStatefulWidget {
  const ResetPasswordScreen({super.key, this.token});

  final String? token;

  @override
  ConsumerState<ResetPasswordScreen> createState() =>
      _ResetPasswordScreenState();
}

class _ResetPasswordScreenState extends ConsumerState<ResetPasswordScreen> {
  final _formKey = GlobalKey<FormState>();
  final _password = TextEditingController();
  final _confirm = TextEditingController();
  bool _loading = false;
  final bool _done = false;
  bool _tokenExpired = false;

  @override
  void initState() {
    super.initState();
    _password.addListener(() => setState(() {}));
    _confirm.addListener(() => setState(() {}));
    if (widget.token == null || widget.token!.isEmpty) {
      _tokenExpired = true;
    }
  }

  @override
  void dispose() {
    _password.dispose();
    _confirm.dispose();
    super.dispose();
  }

  bool get _canSubmit {
    if (!AppValidators.passwordMeetsAllRules(_password.text)) return false;
    if (_confirm.text != _password.text) return false;
    return true;
  }

  Future<void> _submit() async {}

  @override
  Widget build(BuildContext context) {
    if (_tokenExpired) {
      return AuthFormScaffold(
        title: 'Set New Password',
        urduTitle: 'نیا پاس ورڈ سیٹ کریں',
        showBackButton: false,
        child: AppCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Container(
                padding: const EdgeInsets.all(AppSpacing.s4),
                decoration: BoxDecoration(
                  color: AppColors.errorSubtle,
                  borderRadius: BorderRadius.circular(AppRadius.lg),
                ),
                child: Text(
                  'This reset link has expired or is invalid.',
                  style: AppTypography.body.copyWith(color: AppColors.error),
                  textAlign: TextAlign.center,
                ),
              ),
              const SizedBox(height: AppSpacing.s6),
              AppPrimaryButton(
                label: 'Request a New Link',
                urduLabel: 'نیا لنک مانگیں',
                onPressed: () => context.go(Routes.forgotPassword),
              ),
            ],
          ),
        ),
      );
    }

    if (_done) {
      return AuthFormScaffold(
        title: 'Set New Password',
        urduTitle: 'نیا پاس ورڈ سیٹ کریں',
        showBackButton: false,
        child: AppCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const AuthIllustrationCircle(
                icon: Icons.check_circle_outline,
                backgroundColor: AppColors.successSubtle,
                iconColor: AppColors.success,
              ),
              const SizedBox(height: AppSpacing.s4),
              BilingualRow(
                english: 'Password Reset Successfully!',
                urdu: 'پاس ورڈ کامیابی سے ری سیٹ ہو گیا!',
                englishStyle: AppTypography.h5,
                urduStyle: AppTypography.h5.copyWith(
                  fontFamily: AppTypography.fontUrdu,
                  height: 26 / 16,
                ),
              ),
              const SizedBox(height: AppSpacing.s3),
              Text(
                'All your previous sessions have been signed out. '
                'Please log in with your new password.',
                style: AppTypography.body.copyWith(
                  color: AppColors.textSecondary,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: AppSpacing.s6),
              AppPrimaryButton(
                label: 'Log In',
                urduLabel: 'لاگ ان',
                onPressed: () => context.go(Routes.login),
              ),
            ],
          ),
        ),
      );
    }

    return AuthFormScaffold(
      title: 'Set New Password',
      urduTitle: 'نیا پاس ورڈ سیٹ کریں',
      showBackButton: false,
      child: AppCard(
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const AuthIllustrationCircle(icon: Icons.shield_outlined),
              const SizedBox(height: AppSpacing.s4),
              BilingualRow(
                english: 'Set New Password',
                urdu: 'نیا پاس ورڈ سیٹ کریں',
                englishStyle: AppTypography.h5,
                urduStyle: AppTypography.h5.copyWith(
                  fontFamily: AppTypography.fontUrdu,
                  height: 26 / 16,
                ),
              ),
              const SizedBox(height: AppSpacing.s3),
              Text(
                'Choose a strong password. After saving, all existing sessions '
                'on your account will be signed out for security.',
                style: AppTypography.body.copyWith(
                  color: AppColors.textSecondary,
                ),
              ),
              Align(
                alignment: Alignment.centerRight,
                child: Text(
                  'محفوظ پاس ورڈ منتخب کریں۔ محفوظیت کے لیے محفوظ ہونے کے بعد '
                  'تمام سیشنز بند ہو جائیں گے۔',
                  style: AppTypography.body.copyWith(
                    fontFamily: AppTypography.fontUrdu,
                    height: 24 / 14,
                    color: AppColors.textSecondary,
                  ),
                  textAlign: TextAlign.right,
                ),
              ),
              const SizedBox(height: AppSpacing.s6),
              AppPasswordField(
                label: 'New Password',
                urduLabel: 'نیا پاس ورڈ',
                controller: _password,
                helperText:
                    'Minimum 8 characters, 1 uppercase letter, 1 number',
                validator: AppValidators.password,
              ),
              const SizedBox(height: AppSpacing.s3),
              PasswordRequirementsChecklist(password: _password.text),
              const SizedBox(height: AppSpacing.s4),
              AppPasswordField(
                label: 'Confirm Password',
                urduLabel: 'پاس ورڈ کی تصدیق کریں',
                controller: _confirm,
                onFieldSubmitted: (_) => _submit(),
                validator: (v) {
                  if (v == null || v.isEmpty) return 'Confirm your password';
                  if (v != _password.text) return 'Passwords do not match';
                  return null;
                },
              ),
              const SizedBox(height: AppSpacing.s6),
              AppPrimaryButton(
                label: 'Save Password',
                urduLabel: 'محفوظ کریں',
                isLoading: _loading,
                onPressed: _canSubmit && !_loading ? _submit : null,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
