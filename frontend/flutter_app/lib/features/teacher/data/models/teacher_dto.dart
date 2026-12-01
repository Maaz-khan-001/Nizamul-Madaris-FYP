import '../../../../core/utils/date_formatter.dart';

class TeacherCredentialDto {
  const TeacherCredentialDto({
    required this.id,
    required this.credentialType,
    required this.title,
    required this.status,
    required this.versionNumber,
    this.fileId,
    this.originalFilename,
    this.reviewedAt,
    this.reviewNotes,
  });

  final String id;
  final String credentialType;
  final String title;
  final String status;
  final int versionNumber;
  final String? fileId;
  final String? originalFilename;
  final DateTime? reviewedAt;
  final String? reviewNotes;

  factory TeacherCredentialDto.fromJson(Map<String, dynamic> json) {
    return TeacherCredentialDto(
      id: json['id'] as String? ?? '',
      credentialType: json['credential_type'] as String? ?? '',
      title: json['title'] as String? ?? '',
      status: json['status'] as String? ?? 'pending',
      versionNumber: json['version_number'] as int? ?? 1,
      fileId: json['file_id'] as String? ?? json['file'] as String?,
      originalFilename:
          json['original_filename'] as String? ?? json['filename'] as String?,
      reviewedAt: AppDateFormatter.parseUtc(json['reviewed_at'] as String?),
      reviewNotes: json['review_notes'] as String?,
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'credential_type': credentialType,
    'title': title,
    'status': status,
    'version_number': versionNumber,
    'file_id': fileId,
    'original_filename': originalFilename,
    'reviewed_at': reviewedAt?.toUtc().toIso8601String(),
    'review_notes': reviewNotes,
  };
}

class TeacherProfileDto {
  const TeacherProfileDto({
    required this.id,
    required this.fullName,
    this.fullNameUr = '',
    this.photoUrl,
    this.maslakId,
    this.maslakName,
    this.locationId,
    this.locationLabel,
    required this.qualifications,
    required this.yearsExperience,
    required this.bio,
    required this.availability,
    required this.status,
    this.subjectIds = const <String>[],
    this.subjectNames = const <String>[],
    this.credentials = const <TeacherCredentialDto>[],
    this.nextUpdateAllowedAt,
    required this.updateCount,
    this.approvedAt,
    this.createdAt,
    this.updatedAt,
    this.publicId = '',
  });

  final String id;
  final String fullName;
  final String fullNameUr;
  final String? photoUrl;
  final String? maslakId;
  final String? maslakName;
  final String? locationId;
  final String? locationLabel;
  final String qualifications;
  final int yearsExperience;
  final String bio;
  final bool availability;
  final String status;
  final List<String> subjectIds;
  final List<String> subjectNames;
  final List<TeacherCredentialDto> credentials;
  final DateTime? nextUpdateAllowedAt;
  final int updateCount;
  final DateTime? approvedAt;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  final String publicId;

  String get highestSanadTitle =>
      qualifications.isNotEmpty ? qualifications : 'Madrasa Educator';
  String get maslakTitle => maslakName ?? maslakId ?? 'Deobandi';
  String get cityLocation => locationLabel ?? 'Pakistan';

  bool get isUpdateLocked {
    if (nextUpdateAllowedAt == null) return false;
    return nextUpdateAllowedAt!.isAfter(DateTime.now().toUtc());
  }

  factory TeacherProfileDto.fromJson(Map<String, dynamic> json) {
    final rawSubjIds = json['subject_ids'] is List
        ? (json['subject_ids'] as List)
        : const [];
    final rawSubjNames = json['subject_names'] is List
        ? (json['subject_names'] as List)
        : const [];
    final rawCreds = json['credentials'] is List
        ? (json['credentials'] as List)
        : const [];

    return TeacherProfileDto(
      id: json['id']?.toString() ?? '',
      fullName: json['full_name']?.toString() ?? '',
      fullNameUr: json['full_name_ur']?.toString() ?? '',
      photoUrl:
          json['photo_url']?.toString() ??
          json['avatar_url']?.toString() ??
          json['profile_photo']?.toString(),
      maslakId: json['maslak_id']?.toString(),
      maslakName: json['maslak_name']?.toString(),
      locationId: json['location_id']?.toString(),
      locationLabel: json['location_label']?.toString(),
      qualifications: json['qualifications']?.toString() ?? '',
      yearsExperience: (json['years_experience'] is int)
          ? json['years_experience'] as int
          : (int.tryParse(json['years_experience']?.toString() ?? '') ?? 0),
      bio: json['bio']?.toString() ?? '',
      availability: json['availability'] as bool? ?? true,
      status: json['status']?.toString() ?? 'pending',
      subjectIds: List<String>.from(rawSubjIds.map((e) => e.toString())),
      subjectNames: List<String>.from(rawSubjNames.map((e) => e.toString())),
      credentials: rawCreds
          .whereType<Map<String, dynamic>>()
          .map(TeacherCredentialDto.fromJson)
          .toList(),
      nextUpdateAllowedAt: AppDateFormatter.parseUtc(
        json['next_update_allowed_at']?.toString(),
      ),
      updateCount: (json['update_count'] is int)
          ? json['update_count'] as int
          : (int.tryParse(json['update_count']?.toString() ?? '') ?? 0),
      approvedAt: AppDateFormatter.parseUtc(json['approved_at']?.toString()),
      createdAt: AppDateFormatter.parseUtc(json['created_at']?.toString()),
      updatedAt: AppDateFormatter.parseUtc(json['updated_at']?.toString()),
      publicId: json['public_id']?.toString() ?? '',
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'full_name': fullName,
    'full_name_ur': fullNameUr,
    'photo_url': photoUrl,
    'maslak_id': maslakId,
    'maslak_name': maslakName,
    'location_id': locationId,
    'location_label': locationLabel,
    'qualifications': qualifications,
    'years_experience': yearsExperience,
    'bio': bio,
    'availability': availability,
    'status': status,
    'subject_ids': subjectIds,
    'subject_names': subjectNames,
    'credentials': credentials
        .map((credential) => credential.toJson())
        .toList(),
    'next_update_allowed_at': nextUpdateAllowedAt?.toUtc().toIso8601String(),
    'update_count': updateCount,
    'approved_at': approvedAt?.toUtc().toIso8601String(),
    'created_at': createdAt?.toUtc().toIso8601String(),
    'updated_at': updatedAt?.toUtc().toIso8601String(),
    'public_id': publicId,
  };
}

class SmartMatchExplanationDto {
  const SmartMatchExplanationDto({
    this.matchedSubjects = const <String>[],
    required this.locationMatched,
    required this.maslakMatched,
    required this.summary,
  });

  final List<String> matchedSubjects;
  final bool locationMatched;
  final bool maslakMatched;
  final String summary;

  factory SmartMatchExplanationDto.fromJson(Map<String, dynamic> json) {
    final rawSubjs = json['matched_subjects'] is List
        ? (json['matched_subjects'] as List)
        : [];
    return SmartMatchExplanationDto(
      matchedSubjects: List<String>.from(rawSubjs.map((e) => e.toString())),
      locationMatched: json['location_matched'] as bool? ?? false,
      maslakMatched: json['maslak_matched'] as bool? ?? false,
      summary: json['summary']?.toString() ?? '',
    );
  }
}

class TeacherJobPostingDto {
  const TeacherJobPostingDto({
    required this.id,
    required this.tenantId,
    this.tenantName,
    this.tenantPublicName,
    this.tenantLogoUrl,
    this.foundingYear,
    this.isVerified = false,
    this.programs = const <String>['Dars-e-Nizami', 'Hifz'],
    this.tenantStatus = 'active',
    required this.title,
    required this.description,
    this.trackType,
    this.positionType = 'subject_teacher',
    this.positionLabel = 'Subject Teacher',
    this.subjectRequirements = const <String>[],
    this.subjectIds = const <String>[],
    this.subjectNames = const <String>[],
    this.maslakPreferenceId,
    this.maslakName,
    this.locationId,
    this.locationName,
    required this.fullAddress,
    required this.additionalRequirements,
    this.deadline,
    required this.vacancies,
    required this.status,
    required this.applicationCount,
    this.createdAt,
    this.updatedAt,
    required this.matchCategory,
    this.matchExplanation,
  });

  final String id;
  final String tenantId;
  final String? tenantName;
  final String? tenantPublicName;
  final String? tenantLogoUrl;
  final int? foundingYear;
  final bool isVerified;
  final List<String> programs;
  final String tenantStatus;
  final String title;
  final String description;
  final String? trackType;
  final String positionType;
  final String positionLabel;
  final List<String> subjectRequirements;
  final List<String> subjectIds;
  final List<String> subjectNames;
  final String? maslakPreferenceId;
  final String? maslakName;
  final String? locationId;
  final String? locationName;
  final String fullAddress;
  final String additionalRequirements;
  final DateTime? deadline;
  final int vacancies;
  final String status;
  final int applicationCount;
  final DateTime? createdAt;
  final DateTime? updatedAt;
  final String matchCategory;
  final SmartMatchExplanationDto? matchExplanation;

  bool get isSubjectTeacher => positionType == 'subject_teacher';
  String get displayTitle => title.trim().isNotEmpty ? title : positionLabel;

  String get institutionName =>
      (tenantPublicName != null && tenantPublicName!.trim().isNotEmpty)
      ? tenantPublicName!
      : ((tenantName != null && tenantName!.trim().isNotEmpty)
            ? tenantName!
            : 'Jamia Ashrafia');
  String get location =>
      (locationName != null && locationName!.trim().isNotEmpty)
      ? locationName!
      : (fullAddress.isNotEmpty ? fullAddress : 'Lahore, Punjab');
  String get maslak {
    return '';
  }

  String get displayedSubjects {
    return '';
  }

  String? get primarySubject {
    if (subjectRequirements.isNotEmpty) return subjectRequirements.first;
    if (subjectNames.isNotEmpty) {
      return subjectNames.first;
    }
    return null;
  }

  String? get employmentType => trackType ?? 'Dars-e-Nizami';

  factory TeacherJobPostingDto.fromJson(Map<String, dynamic> json) {
    final rawSubjIds = json['subject_ids'] is List
        ? (json['subject_ids'] as List)
        : const [];
    final rawSubjNames = json['subject_names'] is List
        ? (json['subject_names'] as List)
        : const [];
    final rawPrograms = json['programs'] is List
        ? (json['programs'] as List)
        : const [];
    final rawExplanation = json['match_explanation'];

    return TeacherJobPostingDto(
      id: json['id']?.toString() ?? '',
      tenantId: json['tenant_id']?.toString() ?? '',
      tenantName: json['tenant_name']?.toString(),
      tenantPublicName: json['tenant_public_name']?.toString(),
      tenantLogoUrl: json['tenant_logo_url']?.toString(),
      foundingYear: json['founding_year'] is int
          ? json['founding_year'] as int
          : int.tryParse(json['founding_year']?.toString() ?? ''),
      isVerified: json['is_verified'] as bool? ?? false,
      programs: rawPrograms.isNotEmpty
          ? List<String>.from(rawPrograms.map((e) => e.toString()))
          : const <String>['Dars-e-Nizami', 'Hifz'],
      tenantStatus: json['tenant_status']?.toString() ?? 'active',
      title: json['title']?.toString() ?? '',
      description: json['description']?.toString() ?? '',
      trackType: json['track_type']?.toString(),
      positionType: json['position_type']?.toString() ?? 'subject_teacher',
      positionLabel: json['position_label']?.toString() ?? 'Subject Teacher',
      subjectRequirements: json['subject_requirements'] is List
          ? List<String>.from(
              (json['subject_requirements'] as List).map((e) => e.toString()),
            )
          : const <String>[],
      subjectIds: List<String>.from(rawSubjIds.map((e) => e.toString())),
      subjectNames: List<String>.from(rawSubjNames.map((e) => e.toString())),
      maslakPreferenceId: json['maslak_preference']?.toString(),
      maslakName: json['maslak_name']?.toString(),
      locationId: json['location']?.toString(),
      locationName: json['location_name']?.toString(),
      fullAddress: json['full_address']?.toString() ?? '',
      additionalRequirements: json['additional_requirements']?.toString() ?? '',
      deadline: AppDateFormatter.parseUtc(json['deadline']?.toString()),
      vacancies: (json['vacancies'] is int)
          ? json['vacancies'] as int
          : (int.tryParse(json['vacancies']?.toString() ?? '') ?? 1),
      status: json['status']?.toString() ?? 'open',
      applicationCount: (json['application_count'] is int)
          ? json['application_count'] as int
          : (int.tryParse(json['application_count']?.toString() ?? '') ?? 0),
      createdAt: AppDateFormatter.parseUtc(json['created_at']?.toString()),
      updatedAt: AppDateFormatter.parseUtc(json['updated_at']?.toString()),
      matchCategory: json['match_category']?.toString() ?? 'low',
      matchExplanation: rawExplanation is Map<String, dynamic>
          ? SmartMatchExplanationDto.fromJson(rawExplanation)
          : null,
    );
  }
}

class TeacherApplicationMessageDto {
  const TeacherApplicationMessageDto({
    required this.id,
    required this.body,
    this.sentToTeacherAt,
  });

  final String id;
  final String body;
  final DateTime? sentToTeacherAt;

  factory TeacherApplicationMessageDto.fromJson(Map<String, dynamic> json) {
    return TeacherApplicationMessageDto(
      id: json['id'] as String? ?? '',
      body: json['body'] as String? ?? '',
      sentToTeacherAt: AppDateFormatter.parseUtc(
        json['sent_to_teacher_at'] as String?,
      ),
    );
  }
}

class TeacherJobApplicationDto {
  const TeacherJobApplicationDto({
    required this.id,
    required this.tenantId,
    required this.jobPostingId,
    required this.teacherProfileId,
    required this.status,
    this.teacherMessage,
    this.teacherMessages = const [],
    this.staffAppointmentId,
    this.submittedAt,
    this.updatedAt,
    this.jobPosting,
  });

  final String id;
  final String tenantId;
  final String jobPostingId;
  final String teacherProfileId;
  final String status;
  final String? teacherMessage;
  final List<TeacherApplicationMessageDto> teacherMessages;
  final String? staffAppointmentId;
  final DateTime? submittedAt;
  final DateTime? updatedAt;
  final TeacherJobPostingDto? jobPosting;

  factory TeacherJobApplicationDto.fromJson(Map<String, dynamic> json) {
    final rawMessages = json['teacher_messages'] as List<dynamic>? ?? [];
    final rawPosting = json['job_posting'];

    return TeacherJobApplicationDto(
      id: json['id'] as String? ?? '',
      tenantId: json['tenant_id'] as String? ?? '',
      jobPostingId: json['job_posting'] is String
          ? json['job_posting'] as String
          : (json['job_posting'] as Map<String, dynamic>?)?['id'] as String? ??
                '',
      teacherProfileId: json['teacher_profile'] is String
          ? json['teacher_profile'] as String
          : (json['teacher_profile'] as Map<String, dynamic>?)?['id']
                    as String? ??
                '',
      status: json['status'] as String? ?? 'submitted',
      teacherMessage: json['teacher_message'] as String?,
      teacherMessages: rawMessages
          .whereType<Map<String, dynamic>>()
          .map(TeacherApplicationMessageDto.fromJson)
          .toList(),
      staffAppointmentId: json['staff_appointment'] is String
          ? json['staff_appointment'] as String
          : (json['staff_appointment'] as Map<String, dynamic>?)?['id']
                    as String? ??
                json['staff_appointment_id'] as String?,
      submittedAt: AppDateFormatter.parseUtc(json['submitted_at'] as String?),
      updatedAt: AppDateFormatter.parseUtc(json['updated_at'] as String?),
      jobPosting: rawPosting is Map<String, dynamic>
          ? TeacherJobPostingDto.fromJson(rawPosting)
          : null,
    );
  }
}
