import '../../../../core/enums/app_enums.dart';
import '../../../../core/models/reference_dto.dart';

export '../../../../services/auth/auth_models.dart';

class RegisterStudentRequest {
  const RegisterStudentRequest({
    required this.fullName,
    required this.fullNameUrdu,
    required this.email,
    required this.password,
  });

  final String fullName;
  final String fullNameUrdu;
  final String email;
  final String password;

  Map<String, dynamic> toJson() => {
    'full_name': fullName,
    'full_name_ur': fullNameUrdu,
    'email': email,
    'password': password,
  };
}

class RegisterInstitutionRequest {
  const RegisterInstitutionRequest({
    required this.institutionType,
    required this.name,
    required this.nameUrdu,
    required this.contactFullName,
    required this.contactPassword,
    this.contactEmail,
    this.contactPhone,
    this.headName,
    this.headPhone,
    this.whatsappNumber,
    this.address,
    this.locationId,
    this.foundingYear,
    this.maslakIds = const [],
    this.categoryIds = const [],
    this.openToAllMaslaks = false,
    this.boardAffiliation,
    this.documents = const [],
    this.draftId,
  });

  final InstitutionType institutionType;
  final String name;
  final String nameUrdu;
  final String contactFullName;
  final String contactPassword;
  final String? contactEmail;
  final String? contactPhone;
  final String? headName;
  final String? headPhone;
  final String? whatsappNumber;
  final String? address;
  final String? locationId;
  final int? foundingYear;
  final List<String> maslakIds;
  final List<String> categoryIds;
  final bool openToAllMaslaks;
  final String? boardAffiliation;
  final List<RegistrationDocumentRef> documents;
  final String? draftId;

  Map<String, dynamic> toJson() => {
    'institution_type': institutionType.value,
    'name': name,
    'name_ur': nameUrdu,
    'contact_full_name': contactFullName,
    if (contactPassword.isNotEmpty) 'contact_password': contactPassword,
    if (contactEmail != null && contactEmail!.isNotEmpty)
      'contact_email': contactEmail,
    if (contactPhone != null && contactPhone!.isNotEmpty)
      'contact_phone': contactPhone,
    if (headName != null && headName!.isNotEmpty) 'head_name': headName,
    if (headPhone != null && headPhone!.isNotEmpty) 'head_phone': headPhone,
    if (whatsappNumber != null && whatsappNumber!.isNotEmpty)
      'whatsapp_number': whatsappNumber,
    if (address != null && address!.isNotEmpty) 'address': address,
    if (locationId != null) 'location_id': locationId,
    if (foundingYear != null) 'founding_year': foundingYear,
    'maslak_ids': maslakIds,
    'category_ids': categoryIds,
    'open_to_all_maslaks': openToAllMaslaks,
    if (boardAffiliation != null && boardAffiliation!.isNotEmpty)
      'board_affiliation': boardAffiliation,
    'documents': documents.map((d) => d.toJson()).toList(),
    if (draftId != null) 'draft_id': draftId,
  };
}

class RegisterTeacherRequest {
  const RegisterTeacherRequest({
    required this.fullName,
    required this.fullNameUrdu,
    required this.email,
    required this.password,
    this.locationId,
    required this.maslakId,
    required this.qualifications,
    required this.yearsExperience,
    this.customMaslak,
    this.bio,
    this.subjects = const [],
    this.credentialDocuments = const [],
  });

  final String fullName;
  final String fullNameUrdu;
  final String email;
  final String password;
  final String? locationId;
  final String maslakId;
  final String? customMaslak;
  final String qualifications;
  final int yearsExperience;
  final String? bio;
  final List<dynamic> subjects;
  final List<RegistrationDocumentRef> credentialDocuments;

  Map<String, dynamic> toJson() => {
    'full_name': fullName,
    'full_name_ur': fullNameUrdu,
    'email': email,
    'password': password,
    if (locationId != null) 'location_id': locationId,
    'maslak_id': maslakId,
    if (customMaslak != null && customMaslak!.isNotEmpty)
      'custom_maslak': customMaslak,
    'qualifications': qualifications,
    'years_experience': yearsExperience,
    'subjects': subjects
        .map((s) => s is String ? s : (s is Map ? s : (s as dynamic).toJson()))
        .toList(),
    'credential_documents': credentialDocuments.map((d) => d.toJson()).toList(),
    if (bio != null && bio!.isNotEmpty) 'bio': bio,
  };
}

class SessionDto {
  const SessionDto({
    required this.id,
    required this.createdAt,
    this.deviceId,
    this.deviceLabel,
    this.ipAddress,
    this.lastActiveAt,
    this.revokedAt,
    this.isCurrent = false,
    this.signedInAt,
    this.endedAt,
    this.status = 'active',
    this.deviceUnknown = false,
  });

  final String id;
  final DateTime createdAt;
  final String? deviceId;
  final String? deviceLabel;
  final String? ipAddress;

  final DateTime? lastActiveAt;
  final DateTime? revokedAt;
  final bool isCurrent;

  final DateTime? signedInAt;
  final DateTime? endedAt;

  final String status;

  final bool deviceUnknown;

  bool get isActive => status == 'active';

  factory SessionDto.fromJson(Map<String, dynamic> json) {
    DateTime? parse(String? v) =>
        v != null ? DateTime.tryParse(v)?.toLocal() : null;
    final createdAt = parse(json['created_at'] as String?) ?? DateTime.now();
    return SessionDto(
      id: json['id'] as String,
      createdAt: createdAt,
      deviceId: json['device_id'] as String?,
      deviceLabel: json['device_label'] as String?,
      ipAddress: json['ip_address'] as String?,
      lastActiveAt: parse(json['last_active_at'] as String?) ?? createdAt,
      revokedAt: parse(json['revoked_at'] as String?),
      isCurrent: json['is_current'] as bool? ?? false,
      signedInAt: parse(json['signed_in_at'] as String?) ?? createdAt,
      endedAt: parse(json['ended_at'] as String?),
      status: json['status'] as String? ?? 'active',
      deviceUnknown: json['device_unknown'] as bool? ?? false,
    );
  }
}

enum SessionPeriod {
  week('week'),
  month('month');

  const SessionPeriod(this.query);
  final String query;
}

class NotificationPreferencesDto {
  const NotificationPreferencesDto({
    required this.masterEnabled,
    required this.prefsJson,
    this.criticalTypes = const [],
  });

  final bool masterEnabled;
  final Map<String, dynamic> prefsJson;
  final List<String> criticalTypes;

  factory NotificationPreferencesDto.fromJson(Map<String, dynamic> json) =>
      NotificationPreferencesDto(
        masterEnabled: json['master_enabled'] as bool? ?? true,
        prefsJson: Map<String, dynamic>.from(
          json['prefs_json'] as Map? ?? const {},
        ),
        criticalTypes: (json['critical_types'] as List<dynamic>? ?? [])
            .map((e) => e as String)
            .toList(),
      );

  Map<String, dynamic> toPatchJson({
    bool? masterEnabled,
    Map<String, dynamic>? prefsJson,
  }) => {'master_enabled': ?masterEnabled, 'prefs_json': ?prefsJson};
}

class StoredAuthState {
  const StoredAuthState({
    required this.userId,
    required this.email,
    required this.accountType,
    required this.userStatus,
    this.tenantId,
  });

  final String userId;
  final String email;
  final AccountType accountType;
  final UserStatus userStatus;
  final String? tenantId;

  bool get isFullyActive => userStatus == UserStatus.active;
}

class EmailVerifyResult {
  const EmailVerifyResult({
    required this.status,
    required this.accountType,
    required this.userStatus,
  });

  final String status;
  final AccountType accountType;
  final UserStatus userStatus;

  factory EmailVerifyResult.fromJson(Map<String, dynamic> json) =>
      EmailVerifyResult(
        status: json['status'] as String? ?? 'verified',
        accountType: AccountType.fromString(
          json['account_type'] as String? ?? 'student_public',
        ),
        userStatus: UserStatus.fromString(
          json['user_status'] as String? ?? 'active',
        ),
      );

  bool get requiresAdminReview =>
      accountType == AccountType.teacher ||
      userStatus == UserStatus.pendingApproval;
}
