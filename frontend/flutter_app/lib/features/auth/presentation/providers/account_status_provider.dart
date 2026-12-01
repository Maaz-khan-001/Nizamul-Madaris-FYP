import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/enums/app_enums.dart';
import '../../../../models/platform_models.dart';
import '../../../../providers/app_providers.dart';
import '../providers/auth_notifier.dart';

enum AccountStatusVariant {
  tenantGrace,
  tenantSuspended,
  tenantInactive,
  registrationUnderReview,
  registrationRejected,
  registrationChangesRequested,
  registrationDraft,
}

final accountProfileProvider = FutureProvider<AccountProfileDto>((ref) async {
  final auth = ref.watch(authStateProvider).asData?.value;
  if (auth is! Authenticated) {
    throw StateError('Not authenticated');
  }
  return ref.watch(authRepositoryProvider).fetchMe();
});

final accountStatusDismissedProvider =
    NotifierProvider<AccountStatusDismissedNotifier, bool>(
      AccountStatusDismissedNotifier.new,
    );

class AccountStatusDismissedNotifier extends Notifier<bool> {
  @override
  bool build() => false;

  void dismiss() => state = true;
}

final accountStatusVariantProvider = Provider<AccountStatusVariant?>((ref) {
  if (ref.watch(accountStatusDismissedProvider)) return null;

  final auth = ref.watch(authStateProvider).asData?.value;
  if (auth is PendingApproval) {
    return AccountStatusVariant.registrationUnderReview;
  }
  if (auth is DraftRegistration) {
    return AccountStatusVariant.registrationDraft;
  }
  if (auth is ChangesRequestedRegistration) {
    return AccountStatusVariant.registrationChangesRequested;
  }
  if (auth is RejectedRegistration) {
    return AccountStatusVariant.registrationRejected;
  }
  if (auth is! Authenticated) return null;

  final reg =
      auth.registrationDetail ??
      ref.watch(accountProfileProvider).asData?.value.registrationDetail;
  if (reg != null) {
    return switch (reg.status) {
      RegistrationWorkflowStatus.draft =>
        AccountStatusVariant.registrationDraft,
      RegistrationWorkflowStatus.underReview ||
      RegistrationWorkflowStatus.submitted =>
        AccountStatusVariant.registrationUnderReview,
      RegistrationWorkflowStatus.rejected =>
        AccountStatusVariant.registrationRejected,
      RegistrationWorkflowStatus.changesRequested =>
        AccountStatusVariant.registrationChangesRequested,
      _ => null,
    };
  }

  if (auth.user.status == UserStatus.pendingApproval.value) {
    return AccountStatusVariant.registrationUnderReview;
  }

  final profile = ref.watch(accountProfileProvider).asData?.value;
  final tenantStatus =
      auth.tenantSubscriptionStatus ?? profile?.tenantSubscriptionStatus;
  if (tenantStatus != null &&
      (auth.user.isInstitutionRep || profile?.isInstitutionOwner == true)) {
    return switch (tenantStatus) {
      'grace_period' => AccountStatusVariant.tenantGrace,
      'suspended' => AccountStatusVariant.tenantSuspended,
      'inactive' => AccountStatusVariant.tenantInactive,
      _ => null,
    };
  }

  return null;
});
