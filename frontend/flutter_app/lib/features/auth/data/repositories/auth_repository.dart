import '../../../../core/constants/api_endpoints.dart';
import '../../../../core/network/api_client.dart';
import '../../../../core/storage/secure_storage.dart';
import '../../../../models/platform_models.dart';
import '../models/auth_dto.dart';

class AuthRepository {
  const AuthRepository({required this.api, required this.storage});

  final ApiClient api;
  final AppSecureStorage storage;

  Future<AccountProfileDto> fetchMe() async {
    return AccountProfileDto.fromJson(const <String, dynamic>{});
  }

  Future<AuthUser> registerStudent(RegisterStudentRequest req) async {
    return AuthUser.fromJson(const <String, dynamic>{});
  }

  Future<LoginResult> registerStudentWithGoogle(String idToken) async {
    return LoginResult.fromJson(const <String, dynamic>{});
  }

  Future<Map<String, dynamic>> registerInstitution(
    RegisterInstitutionRequest req,
  ) async {
    return {};
  }

  Future<Map<String, dynamic>> saveInstitutionDraft(
    RegisterInstitutionRequest req,
  ) async {
    return {};
  }

  Future<Map<String, dynamic>> resubmitInstitution({
    required Map<String, dynamic> fields,
  }) async {
    return {};
  }

  Future<Map<String, dynamic>> resubmitTeacher({
    required Map<String, dynamic> fields,
  }) async {
    return {};
  }

  Future<Map<String, dynamic>> registerTeacher(
    RegisterTeacherRequest req,
  ) async {
    return {};
  }

  Future<EmailVerifyResult> verifyEmail(String token) async {
    return EmailVerifyResult.fromJson(const <String, dynamic>{});
  }

  Future<void> resendVerification(String email) async {
    await api.post(ApiEndpoints.resendVerification, data: {'email': email});
  }

  Future<bool> checkEmailVerificationStatus(String email) async {
    return false;
  }

  Future<LoginResult> login({
    required String email,
    required String password,
    bool persistSession = true,
  }) async {
    return LoginResult.fromJson(const <String, dynamic>{});
  }

  Future<ReauthResult> reauthenticate({String? password}) async {
    return ReauthResult.fromJson(const <String, dynamic>{});
  }

  Future<void> clearReauth() => storage.clearReauthToken();

  Future<void> requestPasswordReset(String email) async {
    await api.post(ApiEndpoints.passwordResetRequest, data: {'email': email});
  }

  Future<void> confirmPasswordReset({
    required String token,
    required String newPassword,
  }) async {
    await api.post(
      ApiEndpoints.passwordResetConfirm,
      data: {'token': token, 'new_password': newPassword},
    );
    await storage.clearAuth();
  }

  Future<List<SessionDto>> listSessions({SessionPeriod? period}) async {
    return [];
  }

  Future<void> revokeSession(String sessionId) async {
    await api.delete(ApiEndpoints.sessionDetail(sessionId));
  }

  Future<int> revokeOtherSessions() async {
    final res = await api.post<Map<String, dynamic>>(
      ApiEndpoints.sessionsRevokeOthers,
      fromData: (d) => d as Map<String, dynamic>,
    );
    return (res.data?['revoked'] as num?)?.toInt() ?? 0;
  }

  Future<void> logout() async {}

  Future<LoginResult> loginWithGoogle(String idToken) async {
    return LoginResult.fromJson(const <String, dynamic>{});
  }

  Future<NotificationPreferencesDto> fetchNotificationPreferences() async {
    return NotificationPreferencesDto.fromJson(const <String, dynamic>{});
  }

  Future<NotificationPreferencesDto> updateNotificationPreferences({
    bool? masterEnabled,
    Map<String, dynamic>? prefsJson,
  }) async {
    return NotificationPreferencesDto.fromJson(const <String, dynamic>{});
  }

  Future<EffectivePermissionsDto> fetchEffectivePermissions() async {
    return EffectivePermissionsDto.fromJson(const <String, dynamic>{});
  }

  Future<AuthUser> hydrateUserFromMe() async {
    return AuthUser.fromJson(const <String, dynamic>{});
  }

  Future<FeatureFlags> fetchFeatureFlags() async {
    return FeatureFlags.fromJson(const <String, dynamic>{});
  }

  Future<void> changePassword({
    required String currentPassword,
    required String newPassword,
    required String confirmPassword,
  }) async {}
}

typedef AuthFeatureRepository = AuthRepository;
