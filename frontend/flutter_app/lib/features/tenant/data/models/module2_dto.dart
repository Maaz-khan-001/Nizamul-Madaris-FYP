import '../../../../core/network/api_response.dart';
import '../../../../core/utils/date_formatter.dart';

class PagedList<T> {
  const PagedList({required this.items, required this.meta});

  final List<T> items;
  final PaginationMeta? meta;
}

class TenantAnalyticsDto {
  const TenantAnalyticsDto({
    required this.activeStudentsTotal,
    required this.activeStudentsMadrasa,
    required this.activeStudentsSchool,
    required this.activeStaffCount,
    required this.jobPostings,
    required this.profileViews,
    required this.tenantStatus,
    required this.institutionType,
    this.trialEndsAt,
    this.attendanceSummary,
    this.recentActivity = const [],
  });

  final int activeStudentsTotal;
  final int activeStudentsMadrasa;
  final int activeStudentsSchool;
  final int activeStaffCount;
  final Map<String, int> jobPostings;
  final int profileViews;
  final String tenantStatus;
  final String institutionType;
  final DateTime? trialEndsAt;
  final TenantAttendanceSummaryDto? attendanceSummary;
  final List<TenantActivityDto> recentActivity;

  int get totalJobPostings =>
      jobPostings.values.fold<int>(0, (sum, count) => sum + count);

  factory TenantAnalyticsDto.fromJson(Map<String, dynamic> json) {
    final subscription = json['subscription'] as Map<String, dynamic>? ?? {};
    final rawJobs = json['job_postings'] as Map<String, dynamic>? ?? {};
    final rawAttendance = json['attendance_summary'];
    return TenantAnalyticsDto(
      activeStudentsTotal: _asInt(json['active_students_total']),
      activeStudentsMadrasa: _asInt(json['active_students_madrasa']),
      activeStudentsSchool: _asInt(json['active_students_school']),
      activeStaffCount: _asInt(json['active_staff_count']),
      jobPostings: rawJobs.map((key, value) => MapEntry(key, _asInt(value))),
      profileViews: _asInt(json['profile_views']),
      tenantStatus: subscription['tenant_status'] as String? ?? '',
      institutionType: json['institution_type'] as String? ?? '',
      trialEndsAt: AppDateFormatter.parseUtc(
        subscription['trial_ends_at'] as String?,
      ),
      attendanceSummary: rawAttendance is Map<String, dynamic>
          ? TenantAttendanceSummaryDto.fromJson(rawAttendance)
          : null,
      recentActivity: (json['recent_activity'] as List? ?? const [])
          .whereType<Map<String, dynamic>>()
          .map(TenantActivityDto.fromJson)
          .toList(),
    );
  }
}

class TenantAttendanceSummaryDto {
  const TenantAttendanceSummaryDto({
    required this.overallRate,
    this.madrasaRate,
    this.schoolRate,
    this.metricDate,
    this.totalSessions,
    this.presentCount,
    this.absentCount,
    this.leaveCount,
  });

  final double overallRate;
  final double? madrasaRate;
  final double? schoolRate;
  final DateTime? metricDate;
  final int? totalSessions;
  final int? presentCount;
  final int? absentCount;
  final int? leaveCount;

  factory TenantAttendanceSummaryDto.fromJson(Map<String, dynamic> json) {
    return TenantAttendanceSummaryDto(
      overallRate: _asDouble(json['overall_rate']),
      madrasaRate: _asNullableDouble(json['madrasa_rate']),
      schoolRate: _asNullableDouble(json['school_rate']),
      metricDate: AppDateFormatter.parseUtc(json['metric_date'] as String?),
      totalSessions: json['total_sessions'] as int?,
      presentCount: json['present_count'] as int?,
      absentCount: json['absent_count'] as int?,
      leaveCount: json['leave_count'] as int?,
    );
  }
}

class TenantActivityDto {
  const TenantActivityDto({
    required this.id,
    required this.eventType,
    required this.payload,
    this.createdAt,
  });

  final String id;
  final String eventType;
  final Map<String, dynamic> payload;
  final DateTime? createdAt;

  factory TenantActivityDto.fromJson(Map<String, dynamic> json) {
    return TenantActivityDto(
      id: json['id'] as String? ?? '',
      eventType: json['event_type'] as String? ?? '',
      payload: json['payload'] as Map<String, dynamic>? ?? const {},
      createdAt: AppDateFormatter.parseUtc(json['created_at'] as String?),
    );
  }
}

class StudentDto {
  const StudentDto({
    required this.id,
    required this.fullName,
    this.fullNameUr = '',
    this.fatherName = '',
    this.gender,
    this.isBoarder = false,
    this.boarderNote = '',
    this.detailsMissing = false,
    this.photoFileId,
    this.photoUrl,
    required this.enrollmentStatus,
    required this.hasIdentity,
    this.tenantId,
    this.dob,
    this.homeAddress = '',
    this.contactPhone = '',
    this.guardianName = '',
    this.guardianPhone = '',
    this.localStudentCode = '',
    this.publicId = '',
    this.admissionDate,
    this.linkedUserId,
    this.enrollments = const [],
    this.createdAt,
    this.updatedAt,
  });

  final String id;
  final String? tenantId;
  final String fullName;
  final String fullNameUr;
  final String fatherName;
  final String? gender;
  final bool isBoarder;
  final String boarderNote;
  final bool detailsMissing;
  final String? photoFileId;
  final String? photoUrl;
  final DateTime? dob;
  final bool hasIdentity;
  final String homeAddress;
  final String contactPhone;
  final String guardianName;
  final String guardianPhone;
  final String localStudentCode;

  final String publicId;
  final DateTime? admissionDate;
  final String enrollmentStatus;
  final String? linkedUserId;
  final List<StudentEnrollmentDto> enrollments;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  factory StudentDto.fromJson(Map<String, dynamic> json) => StudentDto(
    id: json['id'] as String? ?? '',
    tenantId: json['tenant_id'] as String?,
    fullName: json['full_name'] as String? ?? '',
    fullNameUr: json['full_name_ur'] as String? ?? '',
    fatherName: json['father_name'] as String? ?? '',
    gender: json['gender'] as String?,
    isBoarder: json['is_boarder'] as bool? ?? false,
    boarderNote: json['boarder_note'] as String? ?? '',
    detailsMissing: json['details_missing'] as bool? ?? false,
    photoFileId: json['photo_file'] as String?,
    photoUrl: json['photo_url'] as String?,
    dob: AppDateFormatter.parseUtc(json['dob'] as String?),
    hasIdentity: json['has_identity'] as bool? ?? false,
    homeAddress: json['home_address'] as String? ?? '',
    contactPhone: json['contact_phone'] as String? ?? '',
    guardianName: json['guardian_name'] as String? ?? '',
    guardianPhone: json['guardian_phone'] as String? ?? '',
    localStudentCode: json['local_student_code'] as String? ?? '',
    publicId: json['public_id'] as String? ?? '',
    admissionDate: AppDateFormatter.parseUtc(json['admission_date'] as String?),
    enrollmentStatus: json['enrollment_status'] as String? ?? 'active',
    linkedUserId: json['linked_user_id'] as String?,
    enrollments: (json['enrollments'] as List? ?? [])
        .map((e) => StudentEnrollmentDto.fromJson(e as Map<String, dynamic>))
        .toList(),
    createdAt: AppDateFormatter.parseUtc(json['created_at'] as String?),
    updatedAt: AppDateFormatter.parseUtc(json['updated_at'] as String?),
  );

  Map<String, dynamic> toJson() => {
    'id': id,
    'tenant_id': tenantId,
    'full_name': fullName,
    'full_name_ur': fullNameUr,
    'father_name': fatherName,
    'gender': gender,
    'is_boarder': isBoarder,
    'boarder_note': boarderNote,
    'details_missing': detailsMissing,
    'photo_file': photoFileId,
    'photo_url': photoUrl,
    'dob': dob?.toIso8601String().split('T').first,
    'has_identity': hasIdentity,
    'home_address': homeAddress,
    'contact_phone': contactPhone,
    'guardian_name': guardianName,
    'guardian_phone': guardianPhone,
    'local_student_code': localStudentCode,
    'public_id': publicId,
    'admission_date': admissionDate?.toIso8601String().split('T').first,
    'enrollment_status': enrollmentStatus,
    'linked_user_id': linkedUserId,
    'enrollments': enrollments.map((item) => item.toJson()).toList(),
    'created_at': createdAt?.toUtc().toIso8601String(),
    'updated_at': updatedAt?.toUtc().toIso8601String(),
  };
}

class StudentEnrollmentDto {
  const StudentEnrollmentDto({
    required this.id,
    required this.trackType,
    required this.enrollmentKind,
    required this.enrollmentStatus,
    this.programme,
    this.programmeName,
    this.darja,
    this.darjaName,
    this.schoolClass,
    this.schoolClassName,
    this.schoolSection,
    this.schoolSectionName,
    this.tenantProgrammeId,
    this.tenantProgrammeLevelId,
    this.admissionDate,
    this.withdrawalReason = '',
  });

  final String id;
  final String trackType;
  final String enrollmentKind;
  final String enrollmentStatus;
  final String? programme;
  final String? programmeName;
  final String? darja;
  final String? darjaName;
  final String? schoolClass;
  final String? schoolClassName;
  final String? schoolSection;
  final String? schoolSectionName;
  final String? tenantProgrammeId;
  final String? tenantProgrammeLevelId;
  final DateTime? admissionDate;
  final String withdrawalReason;

  factory StudentEnrollmentDto.fromJson(Map<String, dynamic> json) =>
      StudentEnrollmentDto(
        id: json['id'] as String? ?? '',
        trackType: json['track_type'] as String? ?? 'madrasa',
        enrollmentKind: json['enrollment_kind'] as String? ?? 'standard',
        enrollmentStatus: json['enrollment_status'] as String? ?? 'active',
        programme: json['programme'] as String?,
        programmeName: json['programme_name'] as String?,
        darja: json['darja'] as String?,
        darjaName: json['darja_name'] as String?,
        schoolClass: json['school_class'] as String?,
        schoolClassName: json['school_class_name'] as String?,
        schoolSection: json['school_section'] as String?,
        schoolSectionName: json['school_section_name'] as String?,
        tenantProgrammeId: json['tenant_programme_id'] as String?,
        tenantProgrammeLevelId: json['tenant_programme_level_id'] as String?,
        admissionDate: AppDateFormatter.parseUtc(
          json['admission_date'] as String?,
        ),
        withdrawalReason: json['withdrawal_reason'] as String? ?? '',
      );

  Map<String, dynamic> toJson() => {
    'id': id,
    'track_type': trackType,
    'enrollment_kind': enrollmentKind,
    'enrollment_status': enrollmentStatus,
    'programme': programme,
    'programme_name': programmeName,
    'darja': darja,
    'darja_name': darjaName,
    'school_class': schoolClass,
    'school_class_name': schoolClassName,
    'school_section': schoolSection,
    'school_section_name': schoolSectionName,
    'tenant_programme_id': tenantProgrammeId,
    'tenant_programme_level_id': tenantProgrammeLevelId,
    'admission_date': admissionDate?.toIso8601String().split('T').first,
    'withdrawal_reason': withdrawalReason,
  };
}

class StaffAssignmentDto {
  const StaffAssignmentDto({
    required this.id,
    this.darjaName,
    this.className,
    this.sectionName,
    this.subjectName,
  });

  final String id;
  final String? darjaName;
  final String? className;
  final String? sectionName;
  final String? subjectName;

  String get unitLabel {
    if (darjaName != null) return darjaName!;
    final cls = className ?? '';
    return sectionName == null ? cls : '$cls / $sectionName';
  }

  factory StaffAssignmentDto.fromJson(Map<String, dynamic> json) =>
      StaffAssignmentDto(
        id: json['id'] as String? ?? '',
        darjaName: json['darja_name'] as String?,
        className: json['class_name'] as String?,
        sectionName: json['section_name'] as String?,
        subjectName: json['subject_name'] as String?,
      );
}

class TeacherSearchResultDto {
  const TeacherSearchResultDto({
    required this.teacherProfileId,
    required this.publicId,
    required this.fullName,
    this.fullNameUr = '',
    this.city = '',
    this.maslakName = '',
    this.subjectNames = const [],
    this.alreadyStaff = false,
  });

  final String teacherProfileId;
  final String publicId;
  final String fullName;
  final String fullNameUr;
  final String city;
  final String maslakName;
  final List<String> subjectNames;
  final bool alreadyStaff;

  factory TeacherSearchResultDto.fromJson(Map<String, dynamic> json) =>
      TeacherSearchResultDto(
        teacherProfileId: json['teacher_profile_id'] as String? ?? '',
        publicId: json['public_id'] as String? ?? '',
        fullName: json['full_name'] as String? ?? '',
        fullNameUr: json['full_name_ur'] as String? ?? '',
        city: json['city'] as String? ?? '',
        maslakName: json['maslak_name'] as String? ?? '',
        subjectNames: _stringList(json['subject_names']),
        alreadyStaff: json['already_staff'] as bool? ?? false,
      );
}

class StaffLinkRequestDto {
  const StaffLinkRequestDto({
    required this.id,
    required this.status,
    required this.staffName,
    required this.madrasaName,
  });

  final String id;
  final String status;
  final String staffName;
  final String madrasaName;

  factory StaffLinkRequestDto.fromJson(Map<String, dynamic> json) =>
      StaffLinkRequestDto(
        id: json['id'] as String? ?? '',
        status: json['status'] as String? ?? 'pending',
        staffName: json['staff_name'] as String? ?? '',
        madrasaName: json['madrasa_name'] as String? ?? '',
      );
}

class StaffAppointmentDto {
  const StaffAppointmentDto({
    required this.id,
    required this.displayName,
    required this.assignedTrack,
    required this.isPlatformLinked,
    required this.publicVisibility,
    required this.status,
    this.tenantId,
    this.displayNameUrdu = '',
    this.photoFileId,
    this.photoUrl,
    this.contactPhone = '',
    this.address = '',
    this.contactEmail = '',
    this.maslakId,
    this.maslakName,
    this.locationId,
    this.locationLabel,
    this.qualifications = '',
    this.yearsExperience = 0,
    this.bio = '',
    this.capableSubjectIds = const [],
    this.credentialFileIds = const [],
    this.teacherProfile,
    this.teacherProfileSummary,
    this.assignedSubjectIds = const [],
    this.assignedProgrammeIds = const [],
    this.assignedDarjaIds = const [],
    this.assignedClassIds = const [],
    this.teachingAssignments = const [],
    this.canTeachNames = const [],
    this.hasLogin = false,
    this.pendingLinkRequest = false,
    this.startDate,
    this.endedAt,
    this.createdAt,
    this.updatedAt,
  });

  final String id;
  final String? tenantId;
  final String displayName;
  final String displayNameUrdu;
  final String? photoFileId;
  final String? photoUrl;
  final String contactPhone;
  final String address;
  final String contactEmail;
  final String? maslakId;
  final String? maslakName;
  final String? locationId;
  final String? locationLabel;
  final String qualifications;
  final int yearsExperience;
  final String bio;
  final List<String> capableSubjectIds;
  final List<String> credentialFileIds;
  final String assignedTrack;
  final bool isPlatformLinked;
  final bool publicVisibility;
  final String status;
  final String? teacherProfile;
  final TeacherProfileSummaryDto? teacherProfileSummary;
  final List<String> assignedSubjectIds;
  final List<String> assignedProgrammeIds;
  final List<String> assignedDarjaIds;
  final List<String> assignedClassIds;
  final List<StaffAssignmentDto> teachingAssignments;

  final List<String> canTeachNames;

  final bool hasLogin;
  final bool pendingLinkRequest;
  final DateTime? startDate;
  final DateTime? endedAt;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  factory StaffAppointmentDto.fromJson(Map<String, dynamic> json) =>
      StaffAppointmentDto(
        id: json['id'] as String? ?? '',
        tenantId: json['tenant_id'] as String?,
        displayName: json['display_name'] as String? ?? '',
        displayNameUrdu: json['display_name_urdu'] as String? ?? '',
        photoFileId: json['photo_file'] as String?,
        photoUrl: json['photo_url'] as String?,
        contactPhone: json['contact_phone'] as String? ?? '',
        address: json['address'] as String? ?? '',
        contactEmail: json['contact_email'] as String? ?? '',
        maslakId: json['maslak'] as String?,
        maslakName: json['maslak_name'] as String?,
        locationId: json['location'] as String?,
        locationLabel: json['location_label'] as String?,
        qualifications: json['qualifications'] as String? ?? '',
        yearsExperience: _asInt(json['years_experience']),
        bio: json['bio'] as String? ?? '',
        capableSubjectIds: _stringList(json['capable_subject_ids']),
        credentialFileIds: _stringList(json['credential_file_ids']),
        assignedTrack: json['assigned_track'] as String? ?? 'madrasa',
        isPlatformLinked: json['is_platform_linked'] as bool? ?? false,
        publicVisibility: _asBool(json['public_visibility']),
        status: json['status'] as String? ?? 'active',
        teacherProfile: json['teacher_profile'] as String?,
        teacherProfileSummary:
            json['teacher_profile_summary'] is Map<String, dynamic>
            ? TeacherProfileSummaryDto.fromJson(
                json['teacher_profile_summary'] as Map<String, dynamic>,
              )
            : null,
        assignedSubjectIds: _stringList(json['assigned_subject_ids']),
        assignedProgrammeIds: _stringList(json['assigned_programme_ids']),
        assignedDarjaIds: _stringList(json['assigned_darja_ids']),
        assignedClassIds: _stringList(json['assigned_class_ids']),
        teachingAssignments: (json['teaching_assignments'] as List? ?? const [])
            .whereType<Map<String, dynamic>>()
            .map(StaffAssignmentDto.fromJson)
            .toList(),
        canTeachNames: _stringList(json['can_teach_names']),
        hasLogin: json['has_login'] as bool? ?? false,
        pendingLinkRequest: json['pending_link_request'] as bool? ?? false,
        startDate: AppDateFormatter.parseUtc(json['start_date'] as String?),
        endedAt: AppDateFormatter.parseUtc(json['ended_at'] as String?),
        createdAt: AppDateFormatter.parseUtc(json['created_at'] as String?),
        updatedAt: AppDateFormatter.parseUtc(json['updated_at'] as String?),
      );

  Map<String, dynamic> toJson() => {
    'id': id,
    'tenant_id': tenantId,
    'display_name': displayName,
    'display_name_urdu': displayNameUrdu,
    'photo_file': photoFileId,
    'photo_url': photoUrl,
    'contact_phone': contactPhone,
    'address': address,
    'contact_email': contactEmail,
    'maslak': maslakId,
    'maslak_name': maslakName,
    'location': locationId,
    'location_label': locationLabel,
    'qualifications': qualifications,
    'years_experience': yearsExperience,
    'bio': bio,
    'capable_subject_ids': capableSubjectIds,
    'credential_file_ids': credentialFileIds,
    'assigned_track': assignedTrack,
    'is_platform_linked': isPlatformLinked,
    'public_visibility': publicVisibility,
    'status': status,
    'teacher_profile': teacherProfile,
    'teacher_profile_summary': teacherProfileSummary?.toJson(),
    'assigned_subject_ids': assignedSubjectIds,
    'assigned_programme_ids': assignedProgrammeIds,
    'assigned_darja_ids': assignedDarjaIds,
    'assigned_class_ids': assignedClassIds,
    'start_date': startDate?.toIso8601String().split('T').first,
    'ended_at': endedAt?.toUtc().toIso8601String(),
    'created_at': createdAt?.toUtc().toIso8601String(),
    'updated_at': updatedAt?.toUtc().toIso8601String(),
  };
}

class JobPostingDto {
  const JobPostingDto({
    required this.id,
    required this.trackType,
    required this.status,
    required this.vacancies,
    this.title = '',
    this.positionType = 'subject_teacher',
    this.positionLabel = 'Subject Teacher',
    this.subjectRequirements = const [],
    this.applicationCount = 0,
    this.subjectIds = const [],
    this.maslakPreference,
    this.location,
    this.fullAddress = '',
    this.additionalRequirements = '',
    this.deadline,
    this.createdAt,
    this.updatedAt,
  });

  final String id;
  final String title;
  final String positionType;
  final String positionLabel;
  final List<String> subjectRequirements;
  final String trackType;
  final List<String> subjectIds;
  final String? maslakPreference;
  final String? location;
  final String fullAddress;
  final String additionalRequirements;
  final DateTime? deadline;
  final int vacancies;
  final int applicationCount;
  final String status;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  String get displayTitle => title.trim().isNotEmpty ? title : positionLabel;

  factory JobPostingDto.fromJson(Map<String, dynamic> json) => JobPostingDto(
    id: json['id'] as String? ?? '',
    title: json['title'] as String? ?? '',
    positionType: json['position_type'] as String? ?? 'subject_teacher',
    positionLabel: json['position_label'] as String? ?? 'Subject Teacher',
    subjectRequirements: _stringList(json['subject_requirements']),
    trackType: json['track_type'] as String? ?? 'both',
    subjectIds: _stringList(json['subject_ids']),
    maslakPreference: json['maslak_preference'] as String?,
    location: json['location'] as String?,
    fullAddress: json['full_address'] as String? ?? '',
    additionalRequirements: json['additional_requirements'] as String? ?? '',
    deadline: AppDateFormatter.parseUtc(json['deadline'] as String?),
    vacancies: _asInt(json['vacancies']),
    applicationCount: _asInt(json['application_count']),
    status: json['status'] as String? ?? 'draft',
    createdAt: AppDateFormatter.parseUtc(json['created_at'] as String?),
    updatedAt: AppDateFormatter.parseUtc(json['updated_at'] as String?),
  );
}

class JobApplicationMatchExplanationDto {
  const JobApplicationMatchExplanationDto({
    this.matchedSubjects = const [],
    this.locationMatched = false,
    this.maslakMatched = false,
    this.summary = '',
  });

  final List<String> matchedSubjects;
  final bool locationMatched;
  final bool maslakMatched;
  final String summary;

  factory JobApplicationMatchExplanationDto.fromJson(
    Map<String, dynamic> json,
  ) => JobApplicationMatchExplanationDto(
    matchedSubjects: _stringList(json['matched_subjects']),
    locationMatched: json['location_matched'] as bool? ?? false,
    maslakMatched: json['maslak_matched'] as bool? ?? false,
    summary: json['summary'] as String? ?? '',
  );
}

class JobApplicationDto {
  const JobApplicationDto({
    required this.id,
    required this.jobPosting,
    required this.status,
    this.jobPostingTitle = '',
    this.jobPostingTrackType = 'madrasa',
    this.teacherProfileSummary,
    this.internalNotes = '',
    this.teacherMessage = '',
    this.staffAppointment,
    this.submittedAt,
    this.updatedAt,
    this.matchCategory = 'low',
    this.matchExplanation,
    this.credentials = const [],
    this.notes = const [],
  });

  final String id;
  final String jobPosting;
  final String jobPostingTitle;
  final String jobPostingTrackType;
  final String status;
  final TeacherProfileSummaryDto? teacherProfileSummary;
  final String internalNotes;
  final String teacherMessage;
  final String? staffAppointment;
  final DateTime? submittedAt;
  final DateTime? updatedAt;
  final String matchCategory;
  final JobApplicationMatchExplanationDto? matchExplanation;
  final List<TeacherCredentialSummaryDto> credentials;
  final List<JobApplicationNoteDto> notes;

  factory JobApplicationDto.fromJson(Map<String, dynamic> json) =>
      JobApplicationDto(
        id: json['id'] as String? ?? '',
        jobPosting: json['job_posting'] as String? ?? '',
        jobPostingTitle: json['job_posting_title'] as String? ?? '',
        jobPostingTrackType:
            json['job_posting_track_type'] as String? ?? 'madrasa',
        status: json['status'] as String? ?? 'submitted',
        teacherProfileSummary:
            json['teacher_profile_summary'] is Map<String, dynamic>
            ? TeacherProfileSummaryDto.fromJson(
                json['teacher_profile_summary'] as Map<String, dynamic>,
              )
            : null,
        internalNotes: json['internal_notes'] as String? ?? '',
        teacherMessage: json['teacher_message'] as String? ?? '',
        staffAppointment: json['staff_appointment'] as String?,
        submittedAt: AppDateFormatter.parseUtc(json['submitted_at'] as String?),
        updatedAt: AppDateFormatter.parseUtc(json['updated_at'] as String?),
        matchCategory: json['match_category'] as String? ?? 'low',
        matchExplanation: json['match_explanation'] is Map<String, dynamic>
            ? JobApplicationMatchExplanationDto.fromJson(
                json['match_explanation'] as Map<String, dynamic>,
              )
            : null,
        credentials: (json['credentials'] as List? ?? const [])
            .whereType<Map<String, dynamic>>()
            .map(TeacherCredentialSummaryDto.fromJson)
            .toList(),
        notes: (json['notes'] as List? ?? const [])
            .whereType<Map<String, dynamic>>()
            .map(JobApplicationNoteDto.fromJson)
            .toList(),
      );
}

class TeacherCredentialSummaryDto {
  const TeacherCredentialSummaryDto({
    required this.id,
    required this.credentialType,
    required this.title,
    required this.status,
    this.versionNumber = 1,
    this.fileId,
    this.filename = '',
    this.sizeBytes = 0,
    this.uploadedAt,
  });

  final String id;
  final String credentialType;
  final String title;
  final String status;
  final int versionNumber;
  final String? fileId;
  final String filename;
  final int sizeBytes;
  final DateTime? uploadedAt;

  factory TeacherCredentialSummaryDto.fromJson(Map<String, dynamic> json) =>
      TeacherCredentialSummaryDto(
        id: json['id'] as String? ?? '',
        credentialType: json['credential_type'] as String? ?? '',
        title: json['title'] as String? ?? '',
        status: json['status'] as String? ?? '',
        versionNumber: _asInt(json['version_number']),
        fileId: json['file_id'] as String?,
        filename: json['filename'] as String? ?? '',
        sizeBytes: _asInt(json['size_bytes']),
        uploadedAt: AppDateFormatter.parseUtc(json['uploaded_at'] as String?),
      );
}

class JobApplicationNoteDto {
  const JobApplicationNoteDto({
    required this.id,
    this.authorName = '',
    this.authorRole = '',
    required this.body,
    this.sentToTeacherAt,
    this.createdAt,
  });

  final String id;
  final String authorName;
  final String authorRole;
  final String body;
  final DateTime? sentToTeacherAt;
  final DateTime? createdAt;

  bool get isSentToTeacher => sentToTeacherAt != null;

  factory JobApplicationNoteDto.fromJson(Map<String, dynamic> json) =>
      JobApplicationNoteDto(
        id: json['id'] as String? ?? '',
        authorName: json['author_name'] as String? ?? '',
        authorRole: json['author_role'] as String? ?? '',
        body: json['body'] as String? ?? '',
        sentToTeacherAt: AppDateFormatter.parseUtc(
          json['sent_to_teacher_at'] as String?,
        ),
        createdAt: AppDateFormatter.parseUtc(json['created_at'] as String?),
      );
}

class ApplicationCredentialAccessDto {
  const ApplicationCredentialAccessDto({
    required this.credentialId,
    required this.fileId,
    required this.filename,
    required this.contentType,
    required this.sizeBytes,
    required this.status,
    required this.downloadUrl,
    required this.previewUrl,
  });

  final String credentialId;
  final String fileId;
  final String filename;
  final String contentType;
  final int sizeBytes;
  final String status;
  final String downloadUrl;
  final String previewUrl;

  factory ApplicationCredentialAccessDto.fromJson(Map<String, dynamic> json) =>
      ApplicationCredentialAccessDto(
        credentialId: json['credential_id'] as String? ?? '',
        fileId: json['file_id'] as String? ?? '',
        filename: json['filename'] as String? ?? '',
        contentType: json['content_type'] as String? ?? '',
        sizeBytes: _asInt(json['size_bytes']),
        status: json['status'] as String? ?? '',
        downloadUrl: json['download_url'] as String? ?? '',
        previewUrl:
            json['preview_url'] as String? ??
            json['download_url'] as String? ??
            '',
      );
}

class TeacherProfileSummaryDto {
  const TeacherProfileSummaryDto({
    required this.id,
    required this.fullName,
    this.maslakName,
    this.locationLabel,
    this.qualifications = '',
    this.subjectNames = const [],
    this.yearsExperience,
    this.bio = '',
    this.status = '',
    this.availability = '',
    this.photoUrl,
    this.publicId = '',
  });

  final String id;
  final String fullName;
  final String? maslakName;
  final String? locationLabel;
  final String qualifications;
  final List<String> subjectNames;
  final int? yearsExperience;
  final String bio;
  final String status;
  final String availability;
  final String? photoUrl;

  final String publicId;

  factory TeacherProfileSummaryDto.fromJson(Map<String, dynamic> json) =>
      TeacherProfileSummaryDto(
        id: json['id'] as String? ?? '',
        fullName: json['full_name'] as String? ?? '',
        maslakName: json['maslak_name'] as String?,
        locationLabel: json['location_label'] as String?,
        qualifications: json['qualifications'] as String? ?? '',
        subjectNames: _stringList(json['subject_names']),
        yearsExperience: _asInt(json['years_experience']),
        bio: json['bio'] as String? ?? '',
        status: json['status'] as String? ?? '',
        availability: json['availability'] is bool
            ? ((json['availability'] as bool) ? 'Available' : 'Unavailable')
            : (json['availability']?.toString() ?? ''),
        photoUrl: json['photo_url'] as String?,
        publicId: json['public_id'] as String? ?? '',
      );

  Map<String, dynamic> toJson() => {
    'id': id,
    'full_name': fullName,
    'maslak_name': maslakName,
    'location_label': locationLabel,
    'qualifications': qualifications,
    'subject_names': subjectNames,
    'years_experience': yearsExperience,
    'bio': bio,
    'status': status,
    'availability': availability,
    'photo_url': photoUrl,
    'public_id': publicId,
  };
}

class SchoolSectionDto {
  const SchoolSectionDto({
    required this.id,
    required this.name,
    this.status = 'active',
  });

  final String id;
  final String name;
  final String status;

  factory SchoolSectionDto.fromJson(Map<String, dynamic> json) =>
      SchoolSectionDto(
        id: json['id'] as String? ?? '',
        name: json['name'] as String? ?? '',
        status: json['status'] as String? ?? 'active',
      );

  Map<String, dynamic> toJson() => {'id': id, 'name': name, 'status': status};
}

class SchoolClassDto {
  const SchoolClassDto({
    required this.id,
    required this.displayName,
    this.code = '',
    this.sortOrder = 0,
    this.status = 'active',
    this.sections = const [],
  });

  final String id;
  final String displayName;
  final String code;
  final int sortOrder;
  final String status;
  final List<SchoolSectionDto> sections;

  factory SchoolClassDto.fromJson(Map<String, dynamic> json) => SchoolClassDto(
    id: json['id'] as String? ?? '',
    displayName:
        json['display_name'] as String? ?? json['code'] as String? ?? '',
    code: json['code'] as String? ?? '',
    sortOrder: _asInt(json['sort_order']),
    status: json['status'] as String? ?? 'active',
    sections: (json['sections'] as List? ?? const [])
        .whereType<Map<String, dynamic>>()
        .map(SchoolSectionDto.fromJson)
        .toList(),
  );

  Map<String, dynamic> toJson() => {
    'id': id,
    'display_name': displayName,
    'code': code,
    'sort_order': sortOrder,
    'status': status,
    'sections': sections.map((item) => item.toJson()).toList(),
  };
}

class SchoolClassScopeDto {
  const SchoolClassScopeDto({required this.schoolClass, this.section});

  final SchoolClassDto schoolClass;
  final SchoolSectionDto? section;

  String get key => '${schoolClass.id}:${section?.id ?? ''}';
  String get label {
    final sectionName = section?.name.trim() ?? '';
    return sectionName.isEmpty
        ? schoolClass.displayName
        : '${schoolClass.displayName} $sectionName';
  }
}

List<SchoolClassScopeDto> schoolClassScopes(Iterable<SchoolClassDto> classes) {
  return [];
}

double _asDouble(Object? value) {
  if (value is num) return value.toDouble();
  return double.tryParse(value?.toString() ?? '') ?? 0;
}

double? _asNullableDouble(Object? value) {
  if (value == null) return null;
  if (value is num) return value.toDouble();
  return double.tryParse(value.toString());
}

int _asInt(Object? value) {
  if (value is int) return value;
  if (value is num) return value.toInt();
  return int.tryParse(value?.toString() ?? '') ?? 0;
}

bool _asBool(Object? value) {
  if (value is bool) return value;
  if (value is num) return value != 0;
  final text = value?.toString().trim().toLowerCase() ?? '';
  return text == 'true' || text == '1' || text == 'visible' || text == 'yes';
}

List<String> _stringList(Object? value) {
  if (value is! List) return const [];
  return value.whereType<Object>().map((e) => e.toString()).toList();
}

class StudentLifecycleEventDto {
  const StudentLifecycleEventDto({
    required this.id,
    required this.kind,
    this.effectiveDate,
    this.reason = '',
    this.createdAt,
  });

  final String id;
  final String kind;
  final DateTime? effectiveDate;
  final String reason;
  final DateTime? createdAt;

  factory StudentLifecycleEventDto.fromJson(Map<String, dynamic> json) =>
      StudentLifecycleEventDto(
        id: json['id']?.toString() ?? '',
        kind: json['kind'] as String? ?? '',
        effectiveDate: AppDateFormatter.parseUtc(
          json['effective_date'] as String?,
        ),
        reason: json['reason'] as String? ?? '',
        createdAt: AppDateFormatter.parseUtc(json['created_at'] as String?),
      );
}

class StudentAccountSearchResultDto {
  const StudentAccountSearchResultDto({
    required this.accountId,
    required this.publicId,
    required this.fullName,
    this.fullNameUr = '',
    this.alreadyLinked = false,
  });

  final String accountId;
  final String publicId;
  final String fullName;
  final String fullNameUr;
  final bool alreadyLinked;

  factory StudentAccountSearchResultDto.fromJson(Map<String, dynamic> json) =>
      StudentAccountSearchResultDto(
        accountId: json['account_id'] as String? ?? '',
        publicId: json['public_id'] as String? ?? '',
        fullName: json['full_name'] as String? ?? '',
        fullNameUr: json['full_name_ur'] as String? ?? '',
        alreadyLinked: json['already_linked'] as bool? ?? false,
      );
}

class StudentLinkRequestDto {
  const StudentLinkRequestDto({
    required this.id,
    required this.status,
    this.studentName = '',
    this.madrasaName = '',
    this.accountName = '',
    this.createdAt,
  });

  final String id;
  final String status;
  final String studentName;
  final String madrasaName;
  final String accountName;
  final DateTime? createdAt;

  bool get isPending => status == 'pending';

  factory StudentLinkRequestDto.fromJson(Map<String, dynamic> json) =>
      StudentLinkRequestDto(
        id: json['id'] as String? ?? '',
        status: json['status'] as String? ?? 'pending',
        studentName: json['student_name'] as String? ?? '',
        madrasaName: json['madrasa_name'] as String? ?? '',
        accountName: json['account_name'] as String? ?? '',
        createdAt: AppDateFormatter.parseUtc(json['created_at'] as String?),
      );
}
