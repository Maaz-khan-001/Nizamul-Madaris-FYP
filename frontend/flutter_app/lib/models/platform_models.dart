import '../../core/enums/app_enums.dart';

class FeatureFlags {
  const FeatureFlags({
    this.academicResultsEnabled = true,
    this.attendanceEnabled = true,
    this.billingMadrasaEnabled = true,
    this.libraryUploadsEnabled = true,
    this.crossMadrasaLookupEnabled = false,
    this.trustTierAutopublishEnabled = false,
    this.smartMatchingEnabled = false,
    this.hybridInstitutionEnabled = false,
    this.financeModuleEnabled = false,
    this.feeManagementEnabled = false,
    this.examinationManagementEnabled = false,
    this.parentCommunicationEnabled = false,
    this.smsNotificationsEnabled = false,
    this.schoolTrackResultsEnabled = false,
    this.studentPortfolioEnabled = false,
    this.googleOAuthEnabled = false,
  });

  final bool academicResultsEnabled;
  final bool attendanceEnabled;
  final bool billingMadrasaEnabled;
  final bool libraryUploadsEnabled;
  final bool crossMadrasaLookupEnabled;
  final bool trustTierAutopublishEnabled;
  final bool smartMatchingEnabled;
  final bool hybridInstitutionEnabled;
  final bool financeModuleEnabled;
  final bool feeManagementEnabled;
  final bool examinationManagementEnabled;
  final bool parentCommunicationEnabled;
  final bool smsNotificationsEnabled;
  final bool schoolTrackResultsEnabled;
  final bool studentPortfolioEnabled;
  final bool googleOAuthEnabled;

  factory FeatureFlags.fromJson(Map<String, dynamic> json) => FeatureFlags(
    academicResultsEnabled: json['academic_results_enabled'] as bool? ?? true,
    attendanceEnabled: json['attendance_enabled'] as bool? ?? true,
    billingMadrasaEnabled: json['billing_madrasa_enabled'] as bool? ?? true,
    libraryUploadsEnabled: json['library_uploads_enabled'] as bool? ?? true,
    crossMadrasaLookupEnabled:
        json['cross_madrasa_lookup_enabled'] as bool? ?? false,
    trustTierAutopublishEnabled:
        json['trust_tier_autopublish_enabled'] as bool? ?? false,
    smartMatchingEnabled: json['smart_matching_enabled'] as bool? ?? false,
    hybridInstitutionEnabled:
        json['hybrid_institution_enabled'] as bool? ?? false,
    financeModuleEnabled: json['finance_module_enabled'] as bool? ?? false,
    feeManagementEnabled: json['fee_management_enabled'] as bool? ?? false,
    examinationManagementEnabled:
        json['examination_management_enabled'] as bool? ?? false,
    parentCommunicationEnabled:
        json['parent_communication_enabled'] as bool? ?? false,
    smsNotificationsEnabled:
        json['sms_notifications_enabled'] as bool? ?? false,
    schoolTrackResultsEnabled:
        json['school_track_results_enabled'] as bool? ?? false,
    studentPortfolioEnabled:
        json['student_portfolio_enabled'] as bool? ?? false,
    googleOAuthEnabled: json['google_oauth_enabled'] as bool? ?? false,
  );

  static const defaults = FeatureFlags();
}

class EffectivePermissionsDto {
  const EffectivePermissionsDto({
    this.platformRole,
    this.platformRoles = const [],
    this.tenantRole,
    this.scopedPermissions = const {},
    this.deniedPermissions = const {},
    this.entitlements = const {},
    this.tenantSubscriptionStatus,
    this.institutionType,
  });

  final String? platformRole;
  final List<String> platformRoles;
  final String? tenantRole;
  final Map<String, Set<String>> scopedPermissions;
  final Set<String> deniedPermissions;
  final Map<String, bool> entitlements;
  final String? tenantSubscriptionStatus;
  final String? institutionType;

  factory EffectivePermissionsDto.fromJson(Map<String, dynamic> json) {
    final perms = <String, Set<String>>{};
    void addAll(Object? raw) {
      if (raw is! Map) return;
      raw.forEach((k, v) {
        final code = k.toString();
        if (v is List) {
          perms.putIfAbsent(code, () => <String>{}).addAll(v.map((e) => '$e'));
        } else if (v is String && v.isNotEmpty) {
          perms.putIfAbsent(code, () => <String>{}).add(v);
        }
      });
    }

    addAll(json['scoped_permissions']);
    addAll(json['permissions']);

    final rawDenies = json['denied_permissions'] as List<dynamic>?;
    final denies = rawDenies != null
        ? Set<String>.from(rawDenies.cast<String>())
        : <String>{};

    final rawEnt = json['entitlements'] as Map<String, dynamic>?;
    final entitlements = <String, bool>{};
    rawEnt?.forEach((k, v) {
      if (v is bool) entitlements[k] = v;
    });

    return EffectivePermissionsDto(
      platformRole: json['platform_role'] as String?,
      platformRoles: _platformRolesFromJson(json),
      tenantRole: (json['tenant_role'] ?? json['active_role']) as String?,
      scopedPermissions: perms,
      deniedPermissions: denies,
      entitlements: entitlements,
      tenantSubscriptionStatus: json['tenant_subscription_status'] as String?,
      institutionType: json['institution_type'] as String?,
    );
  }
}

class RegistrationStatusDetail {
  const RegistrationStatusDetail({
    required this.status,
    required this.caseId,
    this.subjectType,
    this.submittedAt,
    this.rejection,
    this.requestedChanges = const [],
    this.draftPayload,
    this.reviewerMessage = '',
  });

  final RegistrationWorkflowStatus status;
  final String caseId;
  final String? subjectType;
  final DateTime? submittedAt;
  final RegistrationRejectionDetail? rejection;
  final List<RequestedChangeDetail> requestedChanges;
  final Map<String, dynamic>? draftPayload;

  final String reviewerMessage;

  factory RegistrationStatusDetail.fromJson(Map<String, dynamic> json) =>
      RegistrationStatusDetail(
        status: RegistrationWorkflowStatus.fromString(
          json['status'] as String? ?? 'draft',
        ),
        caseId: json['case_id'] as String? ?? '',
        subjectType: json['subject_type'] as String?,
        submittedAt: json['submitted_at'] != null
            ? DateTime.tryParse(json['submitted_at'] as String)
            : null,
        rejection: json['rejection'] is Map<String, dynamic>
            ? RegistrationRejectionDetail.fromJson(
                json['rejection'] as Map<String, dynamic>,
              )
            : null,
        requestedChanges: (json['requested_changes'] as List<dynamic>? ?? [])
            .whereType<Map<String, dynamic>>()
            .map(RequestedChangeDetail.fromJson)
            .toList(),
        draftPayload: json['draft_payload'] is Map<String, dynamic>
            ? Map<String, dynamic>.from(json['draft_payload'] as Map)
            : null,
        reviewerMessage: json['reviewer_message'] as String? ?? '',
      );
}

class RegistrationRejectionDetail {
  const RegistrationRejectionDetail({
    required this.reason,
    required this.reasonCode,
  });

  final String reason;
  final String reasonCode;

  factory RegistrationRejectionDetail.fromJson(Map<String, dynamic> json) =>
      RegistrationRejectionDetail(
        reason: json['reason'] as String? ?? '',
        reasonCode: json['reason_code'] as String? ?? '',
      );
}

class RequestedChangeDetail {
  const RequestedChangeDetail({
    required this.field,
    required this.description,
    this.reason = '',
  });

  final String field;
  final String description;

  final String reason;

  factory RequestedChangeDetail.fromJson(Map<String, dynamic> json) =>
      RequestedChangeDetail(
        field: json['field'] as String? ?? '',
        description: json['description'] as String? ?? '',
        reason: json['reason'] as String? ?? '',
      );
}

class AccountProfileDto {
  const AccountProfileDto({
    required this.id,
    this.publicId = '',
    required this.email,
    this.fullName = '',
    this.fullNameUrdu = '',
    required this.accountType,
    required this.status,
    this.emailVerified = false,
    this.tenantId,
    this.tenantRole,
    this.platformRole,
    this.platformRoles = const [],
    this.registrationDetail,
    this.tenantSubscriptionStatus,
    this.isInstitutionOwner = false,
    this.institutionType,
  });

  final String id;
  final String publicId;
  final String email;
  final String fullName;
  final String fullNameUrdu;
  final AccountType accountType;
  final UserStatus status;
  final bool emailVerified;
  final String? tenantId;
  final String? tenantRole;
  final String? platformRole;
  final List<String> platformRoles;

  final RegistrationStatusDetail? registrationDetail;
  final String? tenantSubscriptionStatus;
  final bool isInstitutionOwner;
  final InstitutionType? institutionType;

  factory AccountProfileDto.fromJson(Map<String, dynamic> json) {
    RegistrationStatusDetail? registration;
    final rawReg = json['registration_status'];
    if (rawReg is Map<String, dynamic>) {
      registration = RegistrationStatusDetail.fromJson(rawReg);
    } else if (rawReg is String) {
      registration = RegistrationStatusDetail(
        status: RegistrationWorkflowStatus.fromString(rawReg),
        caseId: '',
      );
    }

    return AccountProfileDto(
      id: json['id'] as String,
      publicId: json['public_id'] as String? ?? '',
      email: json['email'] as String? ?? '',
      fullName: json['full_name'] as String? ?? '',
      fullNameUrdu: json['full_name_ur'] as String? ?? '',
      accountType: AccountType.fromString(
        json['account_type'] as String? ?? 'student_public',
      ),
      status: UserStatus.fromString(json['status'] as String? ?? 'active'),
      emailVerified: json['email_verified'] as bool? ?? false,
      tenantId: json['tenant_id'] as String?,
      tenantRole: json['tenant_role'] as String?,
      platformRole: json['platform_role'] as String?,
      platformRoles: _platformRolesFromJson(json),
      registrationDetail: registration,
      tenantSubscriptionStatus: json['tenant_subscription_status'] as String?,
      isInstitutionOwner: json['is_institution_owner'] as bool? ?? false,
      institutionType: json['institution_type'] != null
          ? InstitutionType.fromString(json['institution_type'] as String)
          : null,
    );
  }
}

List<String> _platformRolesFromJson(Map<String, dynamic> json) {
  return [];
}
