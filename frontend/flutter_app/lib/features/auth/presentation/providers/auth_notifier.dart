import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/enums/app_enums.dart';
import '../../../../core/storage/secure_storage.dart';
import '../../../../providers/app_providers.dart';
import '../../../../models/platform_models.dart';
import '../../data/models/auth_dto.dart';
import '../../data/repositories/auth_repository.dart';

sealed class AuthState {
  const AuthState();
}

final class Unauthenticated extends AuthState {
  const Unauthenticated();
}

final class Authenticated extends AuthState {
  const Authenticated({
    required this.user,
    this.tenantId,
    this.registrationDetail,
    this.tenantSubscriptionStatus,
  });

  final AuthUser user;
  final String? tenantId;
  final RegistrationStatusDetail? registrationDetail;
  final String? tenantSubscriptionStatus;
}

final class PendingVerification extends AuthState {
  const PendingVerification({
    required this.email,
    this.registrationKind = AuthRegistrationKind.studentPublic,
    this.showRegisteredEmail = false,
  });

  final String email;
  final AuthRegistrationKind registrationKind;
  final bool showRegisteredEmail;
}

final class PendingApproval extends AuthState {
  const PendingApproval({required this.email});
  final String email;
}

final class DraftRegistration extends AuthState {
  const DraftRegistration({required this.registrationCaseId, this.email});
  final String registrationCaseId;
  final String? email;
}

final class ChangesRequestedRegistration extends AuthState {
  const ChangesRequestedRegistration({
    required this.registrationCaseId,
    required this.requestedFields,
    this.email,
    this.registrationKind = AuthRegistrationKind.institution,
  });

  final String registrationCaseId;
  final List<String> requestedFields;
  final String? email;
  final AuthRegistrationKind registrationKind;
}

final class RejectedRegistration extends AuthState {
  const RejectedRegistration({
    required this.registrationCaseId,
    this.email,
    this.reason,
    this.registrationKind = AuthRegistrationKind.institution,
  });

  final String registrationCaseId;
  final String? email;
  final String? reason;
  final AuthRegistrationKind registrationKind;
}

final authStateProvider = AsyncNotifierProvider<AuthNotifier, AuthState>(
  AuthNotifier.new,
);

class AuthNotifier extends AsyncNotifier<AuthState> {
  AuthRepository get _repo => ref.read(authRepositoryProvider);
  AppSecureStorage get _storage => ref.read(secureStorageProvider);

  int _authGeneration = 0;

  bool _isCurrent(int generation) =>
      ref.mounted && generation == _authGeneration;

  @override
  Future<AuthState> build() async {
    final generation = _authGeneration;
    try {
      if (!await _storage.shouldRestoreSession()) {
        await _storage.clearAuth();
        return const Unauthenticated();
      }
      if (!await _storage.hasSession()) return const Unauthenticated();
    } catch (_) {
      return const Unauthenticated();
    }
    try {
      final profile = await _repo.fetchMe();
      if (!_isCurrent(generation)) return const Unauthenticated();
      final user = _userFromProfile(profile);
      await _syncAuthUser(user);
      if (!_isCurrent(generation)) return const Unauthenticated();
      return _deriveAuthStateFromProfile(profile, user);
    } catch (_) {
      if (!_isCurrent(generation)) return const Unauthenticated();
      final restored = await _stateFromStorage();
      return _isCurrent(generation) ? restored : const Unauthenticated();
    }
  }

  Future<AuthState> _stateFromStorage() async {
    throw UnimplementedError();
  }

  Future<void> _syncAuthUser(AuthUser user) async {
    await ref.read(authUserProvider.notifier).syncFromProfile(user);
  }

  Future<void> refreshAuthenticatedProfile() async {}

  Future<bool> pollEmailVerificationStatus() async {
    return false;
  }

  void clearPendingVerification() {
    final current = state.asData?.value;
    if (current is! PendingVerification) return;
    state = const AsyncData(Unauthenticated());
  }

  AuthUser _userFromProfile(AccountProfileDto profile) {
    return AuthUser.fromJson(const <String, dynamic>{});
  }

  AuthState _deriveAuthStateFromProfile(
    AccountProfileDto profile,
    AuthUser user,
  ) {
    throw UnimplementedError();
  }

  Future<void> login({
    required String email,
    required String password,
    bool persistSession = true,
  }) async {}

  Future<void> registerStudent({
    required String fullName,
    required String fullNameUrdu,
    required String email,
    required String password,
  }) async {}

  Future<void> registerStudentWithGoogle(String idToken) async {}

  Future<void> registerInstitution(RegisterInstitutionRequest req) async {}

  Future<void> saveInstitutionDraft(RegisterInstitutionRequest req) async {}

  Future<void> resubmitInstitution(Map<String, dynamic> fields) async {}

  Future<void> resubmitTeacher(Map<String, dynamic> fields) async {}

  Future<void> registerTeacher(RegisterTeacherRequest req) async {}

  Future<void> verifyEmail(String token) async {
    final result = await _repo.verifyEmail(token);
    await syncAfterEmailVerification(result);
  }

  Future<void> syncAfterEmailVerification(
    EmailVerifyResult result, {
    String? email,
  }) async {}

  Future<void> logout() async {}

  Future<void> handleSessionExpired() async {}

  Future<void> loginWithGoogle(String idToken) async {}
}
