import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../app/route_guards.dart';
import '../../../../core/enums/app_enums.dart';
import '../../../../core/utils/date_formatter.dart';
import '../../../../models/platform_models.dart';
import '../../../../shared/widgets/ui/ui.dart';
import '../../../../theme/app_theme_tokens.dart';
import '../providers/account_status_provider.dart';
import '../providers/auth_notifier.dart';
import '../widgets/auth_bilingual_widgets.dart';
import '../widgets/auth_form_scaffold.dart';
import '../widgets/auth_registration_feedback.dart';
import '../widgets/password_requirements_checklist.dart';

class AccountStatusInterstitialScreen extends ConsumerWidget {
  const AccountStatusInterstitialScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final variant = ref.watch(accountStatusVariantProvider);
    final auth = ref.watch(authStateProvider).asData?.value;
    final profileAsync = ref.watch(accountProfileProvider);

    if (variant == null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (context.mounted) _goHome(context, ref);
      });
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    if (auth is! Authenticated) {
      return _buildLocalVariant(context, ref, variant, auth);
    }

    return profileAsync.when(
      loading: () =>
          const Scaffold(body: Center(child: CircularProgressIndicator())),
      error: (_, _) => _shell(
        context,
        ref,
        variant: AccountStatusVariant.registrationUnderReview,
        badgeLabel: 'Under Review',
        badgeType: BadgeType.info,
        icon: Icons.hourglass_top_outlined,
        iconColor: AppColors.info,
        iconBg: AppColors.infoSubtle,
        headlineEn: 'Application Under Review',
        headlineUr: 'درخواست زیرِ جائزہ',
        descriptionEn:
            "Your registration is being reviewed by our admin team. You'll receive a notification and email once approved or if any changes are required. This typically takes 2–3 business days.",
        descriptionUr: AuthRegistrationMessages.accountUnderReviewDescription,
        primaryEn: 'Back to Home',
        primaryUr: AuthRegistrationMessages.backToHome,
        onPrimary: () => _backToAuthLanding(context, ref),
      ),
      data: (profile) => _buildVariant(context, ref, variant, profile),
    );
  }

  Widget _buildLocalVariant(
    BuildContext context,
    WidgetRef ref,
    AccountStatusVariant variant,
    AuthState? auth,
  ) {
    if (auth is RejectedRegistration) {
      return _shell(
        context,
        ref,
        variant: variant,
        badgeLabel: 'Rejected',
        badgeType: BadgeType.error,
        icon: Icons.cancel_outlined,
        iconColor: AppColors.error,
        iconBg: AppColors.errorSubtle,
        headlineEn: 'Application Not Approved',
        headlineUr: 'درخواست منظور نہیں ہوئی',
        descriptionEn: auth.reason?.isNotEmpty == true
            ? auth.reason!
            : 'Your registration was not approved. Please correct the issues and resubmit.',
        descriptionUr:
            'آپ کی رجسٹریشن منظور نہیں ہوئی۔ براہ کرم مسائل درست کر کے دوبارہ جمع کرائیں',
        caption: auth.email?.isNotEmpty == true ? auth.email : null,
        primaryEn: 'Resubmit Application',
        primaryUr: 'دوبارہ درخواست جمع کرائیں',
        onPrimary: () => context.push(
          '${_registrationRouteFromKind(auth.registrationKind)}?resubmit=true',
        ),
        secondaryEn: 'Contact Support',
        secondaryUr: 'سپورٹ سے رابطہ کریں',
        onSecondary: () => _contactSupport(context),
      );
    }

    if (auth is ChangesRequestedRegistration) {
      return _shell(
        context,
        ref,
        variant: variant,
        badgeLabel: 'Changes Requested',
        badgeType: BadgeType.warning,
        icon: Icons.edit_note_outlined,
        iconColor: AppColors.warning,
        iconBg: AppColors.warningSubtle,
        headlineEn: 'Changes Requested',
        headlineUr: 'تبدیلیاں مطلوب ہیں',
        descriptionEn:
            'Our admin team requested specific changes. Please update only the requested fields and resubmit.',
        descriptionUr:
            'انتظامیہ نے مخصوص تبدیلیاں طلب کی ہیں۔ براہ کرم صرف مطلوبہ خانے درست کر کے دوبارہ جمع کرائیں',
        caption: auth.email?.isNotEmpty == true ? auth.email : null,
        bulletPoints: auth.requestedFields.map(_fieldTitle).toList(),
        primaryEn: 'Update & Resubmit',
        primaryUr: 'ترمیم کر کے دوبارہ جمع کرائیں',
        onPrimary: () => context.push(
          '${_registrationRouteFromKind(auth.registrationKind)}?resubmit=true',
        ),
      );
    }

    if (auth is DraftRegistration) {
      return _shell(
        context,
        ref,
        variant: variant,
        badgeLabel: 'Draft',
        badgeType: BadgeType.draft,
        icon: Icons.description_outlined,
        iconColor: AppColors.textSecondary,
        iconBg: AppColors.surfaceSunken,
        headlineEn: 'Resume Registration',
        headlineUr: 'رجسٹریشن جاری رکھیں',
        descriptionEn: 'You have a saved institution registration draft.',
        descriptionUr: 'آپ کا محفوظ ادارہ رجسٹریشن مسودہ موجود ہے',
        caption: auth.email?.isNotEmpty == true ? auth.email : null,
        primaryEn: 'Continue Registration',
        primaryUr: 'رجسٹریشن جاری رکھیں',
        onPrimary: () =>
            context.push('${Routes.registerInstitution}?resumeDraft=true'),
      );
    }

    final pendingEmail = auth is PendingApproval ? auth.email : null;
    return _shell(
      context,
      ref,
      variant: variant,
      badgeLabel: 'Under Review',
      badgeType: BadgeType.info,
      icon: Icons.hourglass_top_outlined,
      iconColor: AppColors.info,
      iconBg: AppColors.infoSubtle,
      headlineEn: 'Application Under Review',
      headlineUr: 'درخواست زیرِ جائزہ',
      descriptionEn:
          "Your registration is being reviewed by our admin team. You'll receive a notification and email once approved or if any changes are required. This typically takes 2–3 business days.",
      descriptionUr: AuthRegistrationMessages.accountUnderReviewDescription,
      caption: pendingEmail?.isNotEmpty == true ? pendingEmail : null,
      primaryEn: 'Back to Home',
      primaryUr: AuthRegistrationMessages.backToHome,
      onPrimary: () => _backToAuthLanding(context, ref),
    );
  }

  Widget _buildVariant(
    BuildContext context,
    WidgetRef ref,
    AccountStatusVariant variant,
    AccountProfileDto profile,
  ) {
    return switch (variant) {
      AccountStatusVariant.tenantGrace => _shell(
        context,
        ref,
        variant: variant,
        badgeLabel: 'Grace Period',
        badgeType: BadgeType.warning,
        icon: Icons.hourglass_top_outlined,
        iconColor: AppColors.warning,
        iconBg: AppColors.warningSubtle,
        headlineEn: 'Subscription Grace Period',
        headlineUr: 'رکنیت کی مہلت کا دور',
        descriptionEn:
            'Your subscription is overdue. You have full access for 7 more days. Reminders will be sent on Day 1, Day 3, and Day 7.',
        descriptionUr: 'آپ کی رکنیت واجب الادا ہے۔',
        primaryEn: 'Manage Subscription',
        primaryUr: 'ابھی ادا کریں',
        onPrimary: () => _goAccountSettings(context, ref),
        secondaryEn: 'Continue',
        secondaryUr: 'جاری رکھیں',
        onSecondary: () => _dismiss(context, ref),
      ),
      AccountStatusVariant.tenantSuspended => _shell(
        context,
        ref,
        variant: variant,
        badgeLabel: 'Suspended',
        badgeType: BadgeType.error,
        icon: Icons.lock_outline,
        iconColor: AppColors.error,
        iconBg: AppColors.errorSubtle,
        headlineEn: 'Write Access Suspended',
        headlineUr: 'تحریری رسائی معطل ہے',
        descriptionEn:
            'Your subscription grace period has ended. Write actions are locked. Read access is retained.',
        descriptionUr: 'آپ کی سبسکرپشن گریس پیریڈ ختم ہو گئی ہے۔',
        bulletPoints: const [
          'No job postings',
          'No profile updates',
          'No student record edits',
          'No result entry',
          'No event posts',
          'No attendance marking',
        ],
        primaryEn: 'Manage Subscription',
        primaryUr: 'ابھی ادا کریں',
        onPrimary: () => _goAccountSettings(context, ref),
        secondaryEn: 'Continue read-only',
        secondaryUr: 'صرف پڑھنے کے لیے',
        onSecondary: () => _dismiss(context, ref),
        showLogout: true,
      ),
      AccountStatusVariant.tenantInactive => _shell(
        context,
        ref,
        variant: variant,
        badgeLabel: 'Inactive',
        badgeType: BadgeType.inactive,
        icon: Icons.domain_disabled_outlined,
        iconColor: AppColors.textSecondary,
        iconBg: AppColors.disabledBg,
        headlineEn: 'Profile Inactive',
        headlineUr: 'پروفائل غیر فعال ہے',
        descriptionEn:
            'Your subscription is 30+ days overdue. Your public profile has been removed from listings.',
        descriptionUr: 'آپ کی سبسکرپشن 30+ دنوں سے واجب الادا ہے۔',
        primaryEn: 'Manage Subscription',
        primaryUr: 'ابھی ادا کریں',
        onPrimary: () => _goAccountSettings(context, ref),
        secondaryEn: 'Continue read-only',
        secondaryUr: 'صرف پڑھنے کے لیے',
        onSecondary: () => _dismiss(context, ref),
        showLogout: true,
      ),
      AccountStatusVariant.registrationUnderReview => _shell(
        context,
        ref,
        variant: variant,
        badgeLabel: 'Under Review',
        badgeType: BadgeType.info,
        icon: Icons.hourglass_top_outlined,
        iconColor: AppColors.info,
        iconBg: AppColors.infoSubtle,
        headlineEn: 'Application Under Review',
        headlineUr: 'درخواست زیرِ جائزہ',
        descriptionEn:
            "Your registration is being reviewed by our admin team. You'll receive a notification and email once approved or if any changes are required. This typically takes 2–3 business days.",
        descriptionUr: AuthRegistrationMessages.accountUnderReviewDescription,
        caption: profile.registrationDetail?.submittedAt != null
            ? 'Submitted ${AppDateFormatter.formatDateTime(profile.registrationDetail!.submittedAt)}'
            : null,
        primaryEn: 'Back to Home',
        primaryUr: AuthRegistrationMessages.backToHome,
        onPrimary: () => _backToAuthLanding(context, ref),
      ),
      AccountStatusVariant.registrationRejected => _shell(
        context,
        ref,
        variant: variant,
        badgeLabel: 'Rejected',
        badgeType: BadgeType.error,
        icon: Icons.cancel_outlined,
        iconColor: AppColors.error,
        iconBg: AppColors.errorSubtle,
        headlineEn: 'Application Not Approved',
        headlineUr: 'درخواست منظور نہیں ہوئی',
        descriptionEn:
            'Your registration was not approved. Please review the reason below, correct the issues, and resubmit.',
        descriptionUr:
            'آپ کی رجسٹریشن منظور نہیں ہوئی۔ براہ کرم وجہ دیکھیں اور دوبارہ درخواست دیں۔',
        reasonCard: profile.registrationDetail?.rejection,
        primaryEn: 'Resubmit Application',
        primaryUr: 'دوبارہ درخواست جمع کریں',
        onPrimary: () =>
            context.push(_registrationRoute(profile.registrationDetail)),
        secondaryEn: 'Contact Support',
        secondaryUr: 'سپورٹ سے رابطہ کریں',
        onSecondary: () => _contactSupport(context),
      ),
      AccountStatusVariant.registrationChangesRequested => _shell(
        context,
        ref,
        variant: variant,
        badgeLabel: 'Changes Requested',
        badgeType: BadgeType.warning,
        icon: Icons.edit_note_outlined,
        iconColor: AppColors.warning,
        iconBg: AppColors.warningSubtle,
        headlineEn: 'Changes Requested',
        headlineUr: 'تبدیلیاں مطلوبہ',
        descriptionEn:
            'Our admin team has reviewed your application and requested specific changes. Please update only the requested fields and resubmit.',
        descriptionUr: 'ایڈمن ٹیم نے مخصوص تبدیلیاں درکار قرار دی ہیں۔',
        requestedChanges:
            profile.registrationDetail?.requestedChanges ?? const [],
        primaryEn: 'Update & Resubmit',
        primaryUr: 'ترمیم اور دوبارہ جمع کریں',
        onPrimary: () => context.push(
          '${_registrationRoute(profile.registrationDetail)}?resubmit=true',
        ),
      ),
      AccountStatusVariant.registrationDraft => _shell(
        context,
        ref,
        variant: variant,
        badgeLabel: 'Draft',
        badgeType: BadgeType.draft,
        icon: Icons.description_outlined,
        iconColor: AppColors.textSecondary,
        iconBg: AppColors.surfaceSunken,
        headlineEn: 'Resume Registration',
        headlineUr: 'رجسٹریشن جاری رکھیں',
        descriptionEn: 'You have a saved institution registration draft.',
        descriptionUr: 'آپ کی محفوظ شدہ رجسٹریشن ڈرافٹ موجود ہے۔',
        primaryEn: 'Continue Registration',
        primaryUr: 'رجسٹریشن جاری رکھیں',
        onPrimary: () =>
            context.push('${Routes.registerInstitution}?resumeDraft=true'),
      ),
    };
  }

  Widget _shell(
    BuildContext context,
    WidgetRef ref, {
    required AccountStatusVariant variant,
    required String badgeLabel,
    required BadgeType badgeType,
    required IconData icon,
    required Color iconColor,
    required Color iconBg,
    required String headlineEn,
    required String headlineUr,
    required String descriptionEn,
    required String descriptionUr,
    required String primaryEn,
    required String primaryUr,
    required VoidCallback onPrimary,
    String? secondaryEn,
    String? secondaryUr,
    VoidCallback? onSecondary,
    String? caption,
    List<String>? bulletPoints,
    RegistrationRejectionDetail? reasonCard,
    List<RequestedChangeDetail>? requestedChanges,
    bool showLogout = false,
    bool urduOnly = false,
  }) {
    return AuthFormScaffold(
      title: 'Account Status',
      urduTitle: 'اکاؤنٹ کی صورتحال',
      showBackButton: false,
      child: AppCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Center(
              child: AuthIllustrationCircle(
                icon: icon,
                iconColor: iconColor,
                backgroundColor: iconBg,
              ),
            ),
            const SizedBox(height: AppSpacing.s4),
            if (urduOnly) ...[
              Text(
                headlineUr,
                style: AppTypography.h4.copyWith(
                  fontFamily: AppTypography.fontUrdu,
                  height: 32 / 20,
                ),
                textAlign: TextAlign.center,
                textDirection: TextDirection.rtl,
              ),
            ] else
              BilingualRow(
                english: headlineEn,
                urdu: headlineUr,
                englishStyle: AppTypography.h4,
                urduStyle: AppTypography.h4.copyWith(
                  fontFamily: AppTypography.fontUrdu,
                  height: 32 / 20,
                ),
              ),
            const SizedBox(height: AppSpacing.s2),
            Align(
              alignment: Alignment.center,
              child: AppStatusBadge(label: badgeLabel, type: badgeType),
            ),
            const SizedBox(height: AppSpacing.s3),
            if (urduOnly)
              Text(
                descriptionUr,
                style: AppTypography.urduLabel.copyWith(
                  color: AppColors.textSecondary,
                ),
                textAlign: TextAlign.center,
                textDirection: TextDirection.rtl,
              )
            else ...[
              Text(
                descriptionEn,
                style: AppTypography.body.copyWith(
                  color: AppColors.textSecondary,
                ),
                textAlign: TextAlign.center,
              ),
              Align(
                alignment: Alignment.centerRight,
                child: Text(descriptionUr, style: AppTypography.urduLabel),
              ),
            ],
            if (caption != null) ...[
              const SizedBox(height: AppSpacing.s2),
              Text(
                caption,
                style: AppTypography.caption.copyWith(
                  color: AppColors.textTertiary,
                ),
                textAlign: TextAlign.center,
              ),
            ],
            if (bulletPoints != null && bulletPoints.isNotEmpty) ...[
              const SizedBox(height: AppSpacing.s4),
              ...bulletPoints.map(
                (b) => Padding(
                  padding: const EdgeInsets.only(bottom: AppSpacing.s1),
                  child: Text(
                    '• $b',
                    style: AppTypography.bodySmall.copyWith(
                      color: AppColors.textSecondary,
                    ),
                  ),
                ),
              ),
            ],
            if (reasonCard != null) ...[
              const SizedBox(height: AppSpacing.s4),
              Container(
                padding: const EdgeInsets.all(AppSpacing.s4),
                decoration: BoxDecoration(
                  color: AppColors.errorSubtle,
                  borderRadius: BorderRadius.circular(AppRadius.lg),
                  border: const Border(
                    left: BorderSide(color: AppColors.error, width: 4),
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (reasonCard.reasonCode.isNotEmpty)
                      Text(
                        reasonCard.reasonCode,
                        style: AppTypography.caption.copyWith(
                          color: AppColors.error,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    Text(reasonCard.reason, style: AppTypography.bodySmall),
                  ],
                ),
              ),
            ],
            if (requestedChanges != null && requestedChanges.isNotEmpty) ...[
              const SizedBox(height: AppSpacing.s4),
              ...requestedChanges.map(
                (c) => Padding(
                  padding: const EdgeInsets.only(bottom: AppSpacing.s2),
                  child: AppCard(
                    padding: const EdgeInsets.all(AppSpacing.s3),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(_fieldTitle(c.field), style: AppTypography.h6),
                        if (c.reason.isNotEmpty || c.description.isNotEmpty)
                          Text(
                            c.reason.isNotEmpty ? c.reason : c.description,
                            style: AppTypography.bodySmall.copyWith(
                              color: AppColors.textSecondary,
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
            const SizedBox(height: AppSpacing.s6),
            AppPrimaryButton(
              label: urduOnly ? primaryUr : primaryEn,
              urduLabel: urduOnly ? null : primaryUr,
              onPressed: onPrimary,
            ),
            if (secondaryEn != null && onSecondary != null) ...[
              const SizedBox(height: AppSpacing.s3),
              AppOutlineButton(
                label: secondaryEn,
                urduLabel: secondaryUr,
                onPressed: onSecondary,
              ),
            ],
            if (showLogout) ...[
              const SizedBox(height: AppSpacing.s3),
              AppTextButton(
                label: 'Log Out',
                urduLabel: 'لاگ آؤٹ',
                onPressed: () async {
                  final router = GoRouter.of(context);
                  final logout = ref.read(authStateProvider.notifier).logout();
                  router.go(Routes.login);
                  await logout;
                },
              ),
            ],
          ],
        ),
      ),
    );
  }

  Future<void> _backToAuthLanding(BuildContext context, WidgetRef ref) async {}

  void _dismiss(BuildContext context, WidgetRef ref) {
    ref.read(accountStatusDismissedProvider.notifier).dismiss();
    _goHome(context, ref);
  }

  void _goAccountSettings(BuildContext context, WidgetRef ref) {}

  void _goHome(BuildContext context, WidgetRef ref) {}

  String _registrationRoute(RegistrationStatusDetail? detail) =>
      detail?.subjectType == 'teacher_registration'
      ? Routes.registerTeacher
      : Routes.registerInstitution;

  String _registrationRouteFromKind(AuthRegistrationKind kind) =>
      kind == AuthRegistrationKind.teacher
      ? Routes.registerTeacher
      : Routes.registerInstitution;

  void _contactSupport(BuildContext context) {
    AppToast.show(
      context,
      'Contact support@example.com for registration assistance.',
      type: ToastType.neutral,
    );
  }
}

String _fieldTitle(String field) {
  return '';
}
