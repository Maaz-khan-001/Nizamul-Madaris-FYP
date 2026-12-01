import 'package:flutter/foundation.dart';

@immutable
class AdminUserDto {
  const AdminUserDto({
    required this.id,
    required this.email,
    required this.phone,
    required this.accountType,
    required this.status,
    required this.platformRoles,
    required this.tenantMemberships,
    required this.createdAt,
    this.emailVerifiedAt,
    this.lastLoginAt,
    this.fullName,
    this.institutionName,
    this.institutionType,
    this.maskedCnic,
    this.publicId = '',
  });

  factory AdminUserDto.fromJson(Map<String, dynamic> json) {
    final memberships = (json['tenant_memberships'] as List<dynamic>? ?? [])
        .map(
          (e) => AdminTenantMembershipDto.fromJson(e as Map<String, dynamic>),
        )
        .toList();

    final roles = (json['platform_roles'] as List<dynamic>? ?? [])
        .map((e) => e.toString())
        .toList();

    String? tenantName;
    if (memberships.isNotEmpty) {
      tenantName = memberships.first.tenantName;
    }

    return AdminUserDto(
      id: json['id'] as String,
      email: json['email'] as String? ?? '',
      phone: json['phone'] as String? ?? '',
      accountType: json['account_type'] as String? ?? 'student_public',
      status: json['status'] as String? ?? 'pending_approval',
      emailVerifiedAt: json['email_verified_at'] != null
          ? DateTime.tryParse(json['email_verified_at'] as String)
          : null,
      platformRoles: roles,
      tenantMemberships: memberships,
      lastLoginAt: json['last_login_at'] != null
          ? DateTime.tryParse(json['last_login_at'] as String)
          : null,
      createdAt:
          DateTime.tryParse(json['created_at'] as String? ?? '') ??
          DateTime.now(),
      fullName: json['full_name'] as String?,
      institutionName: tenantName ?? json['institution_name'] as String?,
      institutionType:
          json['institution_type'] as String? ??
          (memberships.isNotEmpty ? memberships.first.institutionType : null),
      maskedCnic: json['masked_cnic'] as String?,
      publicId: json['public_id'] as String? ?? '',
    );
  }

  final String id;
  final String email;
  final String phone;
  final String accountType;
  final String status;
  final DateTime? emailVerifiedAt;
  final List<String> platformRoles;
  final List<AdminTenantMembershipDto> tenantMemberships;
  final DateTime? lastLoginAt;
  final DateTime createdAt;
  final String? fullName;
  final String? institutionName;
  final String? institutionType;
  final String? maskedCnic;

  final String publicId;

  String get displayName {
    return '';
  }

  bool get isActive => status == 'active';
  bool get isSuspended => status == 'suspended';
  bool get isDeleted => status == 'deleted';
  bool get isFrozen => status == 'frozen';
  bool get isInstitution => accountType == 'institution_rep';
  bool get isStudent => accountType == 'student_public';
  bool get isTeacher => accountType == 'teacher';
  bool get isHybridInstitution => isInstitution && institutionType == 'hybrid';

  String get accountTypeLabel {
    return '';
  }

  String get statusLabel {
    return '';
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'email': email,
    'phone': phone,
    'account_type': accountType,
    'status': status,
    'email_verified_at': emailVerifiedAt?.toIso8601String(),
    'platform_roles': platformRoles,
    'tenant_memberships': tenantMemberships.map((e) => e.toJson()).toList(),
    'last_login_at': lastLoginAt?.toIso8601String(),
    'created_at': createdAt.toIso8601String(),
    'full_name': fullName,
    'institution_name': institutionName,
    'institution_type': institutionType,
    'masked_cnic': maskedCnic,
    'public_id': publicId,
  };
}

@immutable
class AdminTenantMembershipDto {
  const AdminTenantMembershipDto({
    required this.tenantId,
    this.tenantName,
    this.institutionType,
    this.status,
  });

  factory AdminTenantMembershipDto.fromJson(Map<String, dynamic> json) =>
      AdminTenantMembershipDto(
        tenantId: json['tenant_id'] as String? ?? '',
        tenantName:
            json['tenant__name'] as String? ?? json['tenant_name'] as String?,
        institutionType:
            json['tenant__institution_type'] as String? ??
            json['institution_type'] as String?,
        status: json['status'] as String?,
      );

  final String tenantId;
  final String? tenantName;
  final String? institutionType;
  final String? status;

  Map<String, dynamic> toJson() => {
    'tenant_id': tenantId,
    'tenant__name': tenantName,
    'tenant__institution_type': institutionType,
    'status': status,
  };
}

@immutable
class AdminInstitutionSubscriptionDto {
  const AdminInstitutionSubscriptionDto({
    required this.id,
    required this.tenantId,
    required this.status,
    this.currentPeriodEnd,
    this.trialEndsAt,
  });

  factory AdminInstitutionSubscriptionDto.fromJson(Map<String, dynamic> json) =>
      AdminInstitutionSubscriptionDto(
        id: json['id'] as String? ?? '',
        tenantId:
            json['subject_id'] as String? ?? json['tenant_id'] as String? ?? '',
        status: json['status'] as String? ?? '',
        currentPeriodEnd: json['current_period_end'] == null
            ? null
            : DateTime.tryParse(json['current_period_end'] as String),
        trialEndsAt: json['trial_ends_at'] == null
            ? null
            : DateTime.tryParse(json['trial_ends_at'] as String),
      );

  final String id;
  final String tenantId;
  final String status;
  final DateTime? currentPeriodEnd;
  final DateTime? trialEndsAt;
}

@immutable
class InstitutionSubscriptionOverrideRequest {
  const InstitutionSubscriptionOverrideRequest({
    required this.action,
    required this.reason,
    this.newPeriodEnd,
  });

  final String action;
  final String reason;
  final DateTime? newPeriodEnd;

  Map<String, dynamic> toJson() => {
    'action': action,
    'reason': reason,
    if (newPeriodEnd != null) 'new_period_end': newPeriodEnd!.toIso8601String(),
  };
}

@immutable
class UserStatusUpdateRequest {
  const UserStatusUpdateRequest({
    required this.status,
    required this.reason,
    this.reauthToken,
  });

  final String status;
  final String reason;
  final String? reauthToken;

  Map<String, dynamic> toJson() => {
    'status': status,
    'reason': reason,
    if (reauthToken != null) 'reauth_token': reauthToken,
  };
}
