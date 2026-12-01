import '../../core/utils/jwt_utils.dart';

class AuthTokens {
  const AuthTokens({
    required this.access,
    required this.refresh,
    this.expiresIn,
  });

  final String access;
  final String refresh;
  final int? expiresIn;

  factory AuthTokens.fromJson(Map<String, dynamic> json) => AuthTokens(
    access: json['access'] as String? ?? json['access_token'] as String,
    refresh: json['refresh'] as String? ?? json['refresh_token'] as String,
    expiresIn: json['expires_in'] as int?,
  );
}

class AuthUser {
  const AuthUser({
    required this.id,
    this.publicId = '',
    required this.email,
    required this.accountType,
    required this.emailVerified,
    this.fullName = '',
    this.fullNameUrdu = '',
    this.status,
    this.tenantId,
    this.platformRole,
    this.platformRoles = const [],
    this.tenantRole,
    this.isInstitutionOwner = false,
    this.institutionType,
  });

  final String id;
  final String publicId;
  final String email;
  final String accountType;
  final bool emailVerified;
  final String fullName;
  final String fullNameUrdu;
  final String? status;
  final String? tenantId;
  final String? platformRole;
  final List<String> platformRoles;
  final String? tenantRole;
  final bool isInstitutionOwner;
  final String? institutionType;

  bool get isAdmin => accountType == 'admin';
  bool get isStudentPublic => accountType == 'student_public';
  bool get isInstitutionRep =>
      accountType == 'institution_rep' ||
      ((isStudentPublic || isAdmin) && hasTenantStaffAccess);
  bool get isTeacher => accountType == 'teacher';

  bool hasPlatformRole(String role) =>
      platformRoles.contains(role) || platformRole == role;

  bool get hasTenantStaffAccess {
    if (isInstitutionOwner) return true;
    final role = tenantRole?.trim();
    return role != null && role.isNotEmpty;
  }

  factory AuthUser.fromJson(Map<String, dynamic> json) => AuthUser(
    id: json['id'] as String? ?? json['user_id'] as String? ?? '',
    publicId: json['public_id'] as String? ?? '',
    email: json['email'] as String? ?? '',
    accountType: json['account_type'] as String? ?? 'student_public',
    emailVerified: json['email_verified'] as bool? ?? false,
    fullName: json['full_name'] as String? ?? '',
    fullNameUrdu: json['full_name_ur'] as String? ?? '',
    status: json['status'] as String?,
    tenantId: json['tenant_id'] as String?,
    platformRole: json['platform_role'] as String?,
    platformRoles: _platformRolesFromJson(json),
    tenantRole: json['tenant_role'] as String?,
    isInstitutionOwner: json['is_institution_owner'] as bool? ?? false,
    institutionType: json['institution_type'] as String?,
  );

  static List<String> _platformRolesFromJson(Map<String, dynamic> json) {
    return [];
  }

  factory AuthUser.fromAccessToken({
    required String accessToken,
    required String email,
    String? status,
    String? tenantId,
  }) {
    final userId = JwtUtils.userIdFromAccessToken(accessToken) ?? '';
    final accountType =
        JwtUtils.accountTypeFromToken(accessToken) ?? 'student_public';
    return AuthUser(
      id: userId,
      email: JwtUtils.emailFromToken(accessToken) ?? email,
      accountType: accountType,
      emailVerified: true,
      status: status ?? 'active',
      tenantId: tenantId,
    );
  }
}

class LoginResult {
  const LoginResult({this.user, this.tokens});

  final AuthUser? user;
  final AuthTokens? tokens;

  factory LoginResult.fromJson(
    Map<String, dynamic> json, {
    String? loginEmail,
  }) {
    final tokens = AuthTokens.fromJson(json);
    AuthUser? user;
    if (json['user'] is Map<String, dynamic>) {
      user = AuthUser.fromJson(json['user'] as Map<String, dynamic>);
    } else if (tokens.access.isNotEmpty) {
      user = AuthUser.fromAccessToken(
        accessToken: tokens.access,
        email: loginEmail ?? '',
        status: json['status'] as String?,
      );
    }

    return LoginResult(user: user, tokens: tokens);
  }
}

class ReauthResult {
  const ReauthResult({required this.reauthToken, required this.expiresIn});

  final String reauthToken;
  final int expiresIn;

  factory ReauthResult.fromJson(Map<String, dynamic> json) => ReauthResult(
    reauthToken: json['reauth_token'] as String,
    expiresIn: json['expires_in'] as int? ?? 300,
  );
}
