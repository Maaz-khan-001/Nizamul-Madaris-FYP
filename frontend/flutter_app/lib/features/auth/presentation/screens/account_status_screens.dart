import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../app/route_guards.dart';
import '../../../../shared/widgets/ui/ui.dart';
import '../../../../theme/app_theme_tokens.dart';
import '../providers/auth_notifier.dart';
import '../widgets/auth_form_scaffold.dart';

class PendingApprovalScreen extends ConsumerWidget {
  const PendingApprovalScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final email = switch (ref.watch(authStateProvider).asData?.value) {
      PendingApproval(:final email) => email,
      _ => '',
    };

    return AuthFormScaffold(
      title: 'Awaiting Approval',
      onBack: () => context.go(Routes.register),
      child: AppCard(
        child: Column(
          children: [
            const Icon(
              Icons.hourglass_top_outlined,
              size: 48,
              color: AppColors.warning,
            ),
            const SizedBox(height: AppSpacing.s4),
            Text(
              'Your application is under review',
              style: AppTypography.h5,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: AppSpacing.s2),
            Text(
              'We will notify $email when a decision is made.',
              style: AppTypography.body.copyWith(
                color: AppColors.textSecondary,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: AppSpacing.s6),
            AppPrimaryButton(
              label: 'Back to Home',
              onPressed: () => context.go(Routes.register),
            ),
          ],
        ),
      ),
    );
  }
}

class RegisterDraftScreen extends ConsumerWidget {
  const RegisterDraftScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return AuthFormScaffold(
      title: 'Resume Registration',
      child: AppCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              'You have a saved institution registration draft.',
              style: AppTypography.body,
            ),
            const SizedBox(height: AppSpacing.s6),
            AppPrimaryButton(
              label: 'Continue Registration',
              onPressed: () => context.push(Routes.registerInstitution),
            ),
          ],
        ),
      ),
    );
  }
}

class ChangesRequestedScreen extends ConsumerWidget {
  const ChangesRequestedScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(authStateProvider).asData?.value;
    final fields = state is ChangesRequestedRegistration
        ? state.requestedFields
        : <String>[];

    return AuthFormScaffold(
      title: 'Changes Requested',
      child: AppCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Please update the following fields and resubmit:',
              style: AppTypography.body,
            ),
            const SizedBox(height: AppSpacing.s4),
            ...fields.map(
              (f) => Padding(
                padding: const EdgeInsets.only(bottom: AppSpacing.s1),
                child: Text('• $f', style: AppTypography.bodySmall),
              ),
            ),
            const SizedBox(height: AppSpacing.s6),
            AppPrimaryButton(
              label: 'Update & Resubmit',
              onPressed: () => context.push(Routes.registerInstitution),
            ),
          ],
        ),
      ),
    );
  }
}

class RejectedRegistrationScreen extends ConsumerWidget {
  const RejectedRegistrationScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(authStateProvider).asData?.value;
    final reason = state is RejectedRegistration ? state.reason : null;

    return AuthFormScaffold(
      title: 'Registration Not Approved',
      child: AppCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Icon(Icons.info_outline, size: 48, color: AppColors.error),
            const SizedBox(height: AppSpacing.s4),
            Text(
              'Your registration was not approved.',
              style: AppTypography.h5,
              textAlign: TextAlign.center,
            ),
            if (reason != null && reason.isNotEmpty) ...[
              const SizedBox(height: AppSpacing.s2),
              Text(
                reason,
                style: AppTypography.bodySmall.copyWith(
                  color: AppColors.textSecondary,
                ),
                textAlign: TextAlign.center,
              ),
            ],
            const SizedBox(height: AppSpacing.s6),
            AppPrimaryButton(
              label: 'Correct & Resubmit',
              onPressed: () => context.push(Routes.registerInstitution),
            ),
            AppTextButton(
              label: 'Back to Home',
              onPressed: () => context.go(Routes.register),
            ),
          ],
        ),
      ),
    );
  }
}
