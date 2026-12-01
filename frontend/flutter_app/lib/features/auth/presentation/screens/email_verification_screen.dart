import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../../../app/route_guards.dart';
import '../../../../core/enums/app_enums.dart';
import '../../../../shared/widgets/ui/ui.dart';
import '../../../../theme/app_theme_tokens.dart';
import '../../data/models/auth_dto.dart';
import '../providers/auth_notifier.dart';
import '../widgets/auth_bilingual_widgets.dart';
import '../widgets/auth_form_scaffold.dart';

class EmailVerificationPendingScreen extends ConsumerStatefulWidget {
  const EmailVerificationPendingScreen({super.key});

  @override
  ConsumerState<EmailVerificationPendingScreen> createState() =>
      _EmailVerificationPendingScreenState();
}

class _EmailVerificationPendingScreenState
    extends ConsumerState<EmailVerificationPendingScreen>
    with WidgetsBindingObserver {
  bool _loading = false;
  bool _rateLimited = false;
  bool _checkingStatus = false;
  int _resendCooldown = 0;
  Timer? _cooldownTimer;
  Timer? _pollTimer;

  PendingVerification? get _pending {
    final auth = ref.watch(authStateProvider).asData?.value;
    return auth is PendingVerification ? auth : null;
  }

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _startResendCooldown();
    _startStatusPolling();
  }

  void _startStatusPolling() {}

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (!kIsWeb) return;
    if (state == AppLifecycleState.resumed) {
      _checkVerificationStatus(showErrors: false);
    }
  }

  Future<void> _checkVerificationStatus({required bool showErrors}) async {}

  void _continueToLogin() {}

  void _startResendCooldown() {}

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _cooldownTimer?.cancel();
    _pollTimer?.cancel();
    super.dispose();
  }

  String _badgeLabel(AuthRegistrationKind kind) => switch (kind) {
    AuthRegistrationKind.studentPublic => 'Student Account',
    AuthRegistrationKind.institution =>
      'Madrasa Account — Awaiting Admin Approval',
    AuthRegistrationKind.teacher => 'Teacher Account — Awaiting Admin Approval',
  };

  Future<void> _openEmailApp() async {
    final uri = Uri(scheme: 'mailto');
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri);
    }
  }

  Future<void> _resend() async {}

  @override
  Widget build(BuildContext context) {
    final pending = _pending;

    return PopScope(
      canPop: false,
      child: AuthFormScaffold(
        title: 'Email Verification',
        urduTitle: 'ای میل تصدیق',
        showBackButton: false,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (pending != null)
              Center(
                child: AppStatusBadge(
                  label: _badgeLabel(pending.registrationKind),
                  type: BadgeType.info,
                ),
              ),
            if (pending != null) const SizedBox(height: AppSpacing.s4),
            AppCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Center(
                    child: Container(
                      width: 96,
                      height: 96,
                      decoration: const BoxDecoration(
                        color: AppColors.surfaceSunken,
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.mail_outline,
                        size: 40,
                        color: AppColors.primary,
                      ),
                    ),
                  ),
                  const SizedBox(height: AppSpacing.s4),
                  BilingualRow(
                    english: 'Verify Your Email',
                    urdu: 'اپنا ای میل تصدیق کریں',
                    englishStyle: AppTypography.h5,
                    urduStyle: AppTypography.h5.copyWith(
                      fontFamily: AppTypography.fontUrdu,
                      height: 26 / 16,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.s3),
                  Text(
                    "If this email can receive a message, we've sent a verification "
                    'link. Click the link in the email to activate your account. '
                    "Check your spam folder if you don't see it within a few minutes.",
                    style: AppTypography.body.copyWith(
                      color: AppColors.textSecondary,
                    ),
                  ),
                  Align(
                    alignment: Alignment.centerRight,
                    child: Text(
                      'اگر یہ ای میل پیغام وصول کر سکتا ہے، تو ہم نے تصدیقی لنک بھیج دیا ہے۔ '
                      'اپنا اکاؤنٹ فعال کرنے کے لیے ای میل میں موجود لنک پر کلک کریں۔ '
                      'اگر چند منٹ میں نظر نہ آئے تو سپیم فولڈر چیک کریں۔',
                      style: AppTypography.body.copyWith(
                        fontFamily: AppTypography.fontUrdu,
                        height: 24 / 14,
                        color: AppColors.textSecondary,
                      ),
                      textAlign: TextAlign.right,
                    ),
                  ),
                  if (pending?.showRegisteredEmail == true &&
                      (pending?.email.isNotEmpty ?? false)) ...[
                    const SizedBox(height: AppSpacing.s3),
                    Text(
                      pending!.email,
                      style: AppTypography.body,
                      textAlign: TextAlign.center,
                    ),
                  ],
                  const SizedBox(height: AppSpacing.s6),
                  AppPrimaryButton(
                    label: _checkingStatus
                        ? 'Checking status…'
                        : 'Continue to Login',
                    urduLabel: _checkingStatus ? null : 'لاگ ان پر جائیں',
                    onPressed: _checkingStatus ? null : _continueToLogin,
                  ),
                  const SizedBox(height: AppSpacing.s4),
                  if (!kIsWeb)
                    AppSecondaryButton(
                      label: 'Open Email App',
                      urduLabel: 'ای میل ایپ کھولیں',
                      onPressed: _openEmailApp,
                    )
                  else
                    AppTextButton(
                      label: _checkingStatus ? 'Checking…' : 'Refresh status',
                      urduLabel: _checkingStatus ? null : 'حالت ریفریش کریں',
                      onPressed: _checkingStatus
                          ? null
                          : () => _checkVerificationStatus(showErrors: true),
                    ),
                  const SizedBox(height: AppSpacing.s4),
                  Center(
                    child: _rateLimited
                        ? Text(
                            'Too many requests. Try again later.',
                            style: AppTypography.caption.copyWith(
                              color: AppColors.textTertiary,
                            ),
                          )
                        : _resendCooldown > 0
                        ? Text(
                            'Resend available in 0:${_resendCooldown.toString().padLeft(2, '0')}',
                            style: AppTypography.caption.copyWith(
                              color: AppColors.textTertiary,
                            ),
                          )
                        : AppTextButton(
                            label: 'Resend Email',
                            urduLabel: 'ای میل دوبارہ بھیجیں',
                            onPressed: _loading ? null : _resend,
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

class VerifyEmailScreen extends ConsumerStatefulWidget {
  const VerifyEmailScreen({super.key, this.token});

  final String? token;

  @override
  ConsumerState<VerifyEmailScreen> createState() => _VerifyEmailScreenState();
}

class _VerifyEmailScreenState extends ConsumerState<VerifyEmailScreen> {
  bool _loading = true;
  EmailVerifyResult? _result;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    final token = widget.token;
    if (token == null || token.isEmpty) {
      _loading = false;
      _errorMessage = 'This verification link is invalid or has expired.';
    } else {
      WidgetsBinding.instance.addPostFrameCallback((_) => _verify(token));
    }
  }

  Future<void> _verify(String token) async {}

  @override
  Widget build(BuildContext context) {
    return AuthFormScaffold(
      title: 'Email Verification',
      urduTitle: 'ای میل تصدیق',
      onBack: () => context.go(Routes.register),
      child: _loading
          ? const Center(child: CircularProgressIndicator())
          : _errorMessage != null
          ? AppErrorState(
              title: 'Verification failed',
              subtitle: _errorMessage!,
              onRetry: widget.token != null
                  ? () => _verify(widget.token!)
                  : null,
            )
          : _buildSuccess(context, _result!),
    );
  }

  Widget _buildSuccess(BuildContext context, EmailVerifyResult result) {
    final adminReview = result.requiresAdminReview;

    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Center(
            child: Container(
              width: 96,
              height: 96,
              decoration: const BoxDecoration(
                color: AppColors.successSubtle,
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.check_circle_outline,
                size: 48,
                color: AppColors.success,
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.s4),
          BilingualRow(
            english: 'Email Verified!',
            urdu: 'ای میل تصدیق ہو گیا!',
            englishStyle: AppTypography.h5,
            urduStyle: AppTypography.h5.copyWith(
              fontFamily: AppTypography.fontUrdu,
              height: 26 / 16,
            ),
          ),
          const SizedBox(height: AppSpacing.s3),
          if (adminReview) ...[
            Text(
              "Your registration is now awaiting admin review. You'll "
              'receive a notification once approved.',
              style: AppTypography.body.copyWith(
                color: AppColors.textSecondary,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: AppSpacing.s2),
            Text(
              'آپ کی رجسٹریشن اب انتظامی جائزے کے لیے بھیج دی گئی ہے۔ '
              'منظوری کے بعد آپ کو اطلاع موصول ہوگی۔',
              style: AppTypography.body.copyWith(
                fontFamily: AppTypography.fontUrdu,
                height: 24 / 14,
                color: AppColors.textSecondary,
              ),
              textAlign: TextAlign.right,
            ),
          ] else ...[
            Text(
              'You can now log in to your account.',
              style: AppTypography.body.copyWith(
                color: AppColors.textSecondary,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: AppSpacing.s2),
            Text(
              'اب آپ اپنے اکاؤنٹ میں لاگ ان کر سکتے ہیں۔',
              style: AppTypography.body.copyWith(
                fontFamily: AppTypography.fontUrdu,
                height: 24 / 14,
                color: AppColors.textSecondary,
              ),
              textAlign: TextAlign.right,
            ),
          ],
          const SizedBox(height: AppSpacing.s6),
          AppPrimaryButton(
            label: adminReview ? 'Back to Home' : 'Log In',
            urduLabel: adminReview ? 'ہوم پر واپس' : 'لاگ ان',
            onPressed: () => context.go(
              adminReview
                  ? Routes.register
                  : '${Routes.login}?audience=student',
            ),
          ),
        ],
      ),
    );
  }
}
