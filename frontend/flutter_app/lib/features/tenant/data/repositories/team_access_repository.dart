import '../../../../core/constants/api_endpoints.dart';
import '../../../../core/network/api_client.dart';

class TeamMemberAccessDto {
  const TeamMemberAccessDto({
    required this.id,
    required this.userId,
    required this.displayName,
    required this.email,
    required this.phone,
    required this.status,
    this.photoUrl,
    this.activeRole,
  });

  final String id;
  final String userId;
  final String displayName;
  final String email;
  final String phone;
  final String status;
  final String? photoUrl;
  final String? activeRole;

  factory TeamMemberAccessDto.fromJson(Map<String, dynamic> json) =>
      TeamMemberAccessDto(
        id: json['id'] as String? ?? '',
        userId: json['user_id'] as String? ?? '',
        displayName: json['display_name'] as String? ?? '',
        email: json['email'] as String? ?? '',
        phone: json['phone'] as String? ?? '',
        status: json['status'] as String? ?? '',
        photoUrl: json['photo_url'] as String?,
        activeRole: json['active_role'] as String?,
      );
}

class TeamPermissionGrantDto {
  const TeamPermissionGrantDto({
    required this.id,
    required this.subjectId,
    required this.permissionCode,
    required this.scopeType,
    this.scopeId,
  });

  final String id;
  final String subjectId;
  final String permissionCode;
  final String scopeType;
  final String? scopeId;

  factory TeamPermissionGrantDto.fromJson(Map<String, dynamic> json) =>
      TeamPermissionGrantDto(
        id: json['id'] as String? ?? '',
        subjectId: json['subject_id'] as String? ?? '',
        permissionCode: json['permission_code'] as String? ?? '',
        scopeType: json['scope_type'] as String? ?? 'ALL',
        scopeId: json['scope_id'] as String?,
      );
}

class TeamRoleTaskDto {
  const TeamRoleTaskDto({
    required this.code,
    required this.scopes,
    required this.hybridOnly,
  });

  final String code;
  final List<String> scopes;
  final bool hybridOnly;

  factory TeamRoleTaskDto.fromJson(Map<String, dynamic> json) =>
      TeamRoleTaskDto(
        code: json['code'] as String? ?? '',
        scopes: (json['scopes'] as List<dynamic>? ?? const [])
            .map((e) => e.toString())
            .toList(),
        hybridOnly: json['hybrid_only'] as bool? ?? false,
      );
}

class TeamRoleDto {
  const TeamRoleDto({
    required this.code,
    required this.name,
    required this.nameUr,
    required this.description,
    required this.assignable,
    required this.tasks,
  });

  final String code;
  final String name;
  final String nameUr;
  final String description;
  final bool assignable;
  final List<TeamRoleTaskDto> tasks;

  factory TeamRoleDto.fromJson(Map<String, dynamic> json) => TeamRoleDto(
    code: json['code'] as String? ?? '',
    name: json['name'] as String? ?? '',
    nameUr: json['name_ur'] as String? ?? '',
    description: json['description'] as String? ?? '',
    assignable: json['assignable'] as bool? ?? true,
    tasks: (json['tasks'] as List<dynamic>? ?? const [])
        .map((e) => TeamRoleTaskDto.fromJson(e as Map<String, dynamic>))
        .toList(),
  );
}

class TeamAccessRepository {
  const TeamAccessRepository({required this.api});

  final ApiClient api;

  Future<List<TeamMemberAccessDto>> listMembers() async {
    return [];
  }

  Future<List<TeamPermissionGrantDto>> listGrants() async {
    return [];
  }

  Future<List<TeamRoleDto>> roleMatrix() async {
    return [];
  }

  Future<void> transferOwnership(
    String membershipId, {
    required String password,
    required String reason,
  }) async {
    await api.post<Object?>(
      ApiEndpoints.tenantTransferOwnership(membershipId),
      data: {'password': password, 'reason': reason, 'confirm': true},
      fromData: (data) => data,
    );
  }

  Future<void> invite({required String email, required String role}) async {
    await api.post<Object?>(
      ApiEndpoints.tenantMembers,
      data: {'email': email.trim(), 'role': role},
      fromData: (data) => data,
    );
  }

  Future<void> assignRole(
    String membershipId,
    String role, {
    required String reason,
  }) async {
    await api.patch<Object?>(
      ApiEndpoints.tenantMemberRole(membershipId),
      data: {'role': role, 'reason': reason},
      fromData: (data) => data,
    );
  }

  Future<void> grant({
    required String userId,
    required String permissionCode,
    required String scopeType,
    String? scopeId,
    required String reason,
  }) async {}

  Future<void> revoke(String grantId, {required String reason}) async {
    await api.delete<Object?>(
      '${ApiEndpoints.tenantPermissionOverride(grantId)}'
      '?reason=${Uri.encodeQueryComponent(reason)}',
      fromData: (data) => data,
    );
  }
}
