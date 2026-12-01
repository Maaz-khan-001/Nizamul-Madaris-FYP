import '../../../../core/enums/app_enums.dart';
import '../../../../core/utils/date_formatter.dart';

class AdminCredentialDto {
  const AdminCredentialDto({
    required this.id,
    required this.teacherProfileId,
    required this.teacherUserId,
    required this.teacherName,
    required this.credentialType,
    required this.title,
    required this.fileId,
    required this.status,
    required this.versionNumber,
    this.reviewedBy,
    this.reviewedAt,
    this.reviewNotes,
    this.createdAt,
  });

  final String id;
  final String teacherProfileId;
  final String teacherUserId;
  final String teacherName;
  final String credentialType;
  final String title;
  final String fileId;
  final String status;
  final int versionNumber;
  final String? reviewedBy;
  final DateTime? reviewedAt;
  final String? reviewNotes;
  final DateTime? createdAt;

  bool get isUpdate => versionNumber > 1;
  bool get canDecide => status == 'pending' || status == 'under_review';
  String get submissionType =>
      isUpdate ? 'Update Submission' : 'Initial Submission';
  String get submittedDateLabel => AppDateFormatter.formatDate(createdAt);

  factory AdminCredentialDto.fromJson(Map<String, dynamic> json) {
    return AdminCredentialDto(
      id: json['id'] as String? ?? '',
      teacherProfileId: json['teacher_profile_id'] as String? ?? '',
      teacherUserId: json['teacher_user_id'] as String? ?? '',
      teacherName: json['teacher_name'] as String? ?? '',
      credentialType: json['credential_type'] as String? ?? '',
      title: json['title'] as String? ?? '',
      fileId: json['file_id'] as String? ?? '',
      status: json['status'] as String? ?? 'pending',
      versionNumber: json['version_number'] as int? ?? 1,
      reviewedBy: json['reviewed_by'] as String?,
      reviewedAt: AppDateFormatter.parseUtc(json['reviewed_at'] as String?),
      reviewNotes: json['review_notes'] as String?,
      createdAt: AppDateFormatter.parseUtc(json['created_at'] as String?),
    );
  }
}

class ContentReportDto {
  const ContentReportDto({
    required this.id,
    required this.caseType,
    required this.status,
    required this.priority,
    required this.contentType,
    required this.contentId,
    required this.title,
    required this.reason,
    required this.reportCount,
    this.contentStatus,
    this.ownerUserId,
    this.reporterUserId,
    this.assignedTo,
    this.createdAt,
    this.updatedAt,
    this.closedAt,
  });

  final String id;
  final String caseType;
  final ReviewCaseStatus status;
  final String priority;
  final String contentType;
  final String contentId;
  final String title;
  final String? contentStatus;
  final String? ownerUserId;
  final String? reporterUserId;
  final String reason;
  final int reportCount;
  final String? assignedTo;
  final DateTime? createdAt;
  final DateTime? updatedAt;
  final DateTime? closedAt;

  String get contentTypeLabel => contentType == 'tenant_event'
      ? 'Event / Announcement'
      : 'Library Document';
  String get reporterLabel =>
      reporterUserId == null ? 'Anonymous' : reporterUserId!;
  String get reportedDateLabel => AppDateFormatter.formatDate(createdAt);

  factory ContentReportDto.fromJson(Map<String, dynamic> json) {
    return ContentReportDto(
      id: json['id'] as String? ?? '',
      caseType: json['case_type'] as String? ?? '',
      status: ReviewCaseStatus.fromString(json['status'] as String? ?? 'open'),
      priority: json['priority'] as String? ?? 'normal',
      contentType: json['content_type'] as String? ?? '',
      contentId: json['content_id'] as String? ?? '',
      title: json['title'] as String? ?? '',
      contentStatus: json['content_status'] as String?,
      ownerUserId: json['owner_user_id'] as String?,
      reporterUserId: json['reporter_user_id'] as String?,
      reason: json['reason'] as String? ?? '',
      reportCount: json['report_count'] as int? ?? 0,
      assignedTo: json['assigned_to'] as String?,
      createdAt: AppDateFormatter.parseUtc(json['created_at'] as String?),
      updatedAt: AppDateFormatter.parseUtc(json['updated_at'] as String?),
      closedAt: AppDateFormatter.parseUtc(json['closed_at'] as String?),
    );
  }
}

class AdminPlatformAnalyticsDto {
  const AdminPlatformAnalyticsDto({
    required this.institutions,
    required this.users,
    required this.students,
    required this.teachers,
    required this.jobPostings,
    required this.events,
    required this.results,
    required this.library,
    required this.subscriptions,
    required this.snapshotComputedPkr,
    required this.snapshotAdjustedPkr,
    this.generatedAt,
  });

  final AdminMetricGroup institutions;
  final AdminMetricGroup users;
  final AdminMetricGroup students;
  final AdminMetricGroup teachers;
  final AdminMetricGroup jobPostings;
  final AdminMetricGroup events;
  final AdminMetricGroup results;
  final AdminMetricGroup library;
  final AdminMetricGroup subscriptions;
  final double snapshotComputedPkr;
  final double snapshotAdjustedPkr;
  final DateTime? generatedAt;

  factory AdminPlatformAnalyticsDto.fromJson(Map<String, dynamic> json) {
    AdminMetricGroup group(String key) => AdminMetricGroup.fromJson(
      json[key] as Map<String, dynamic>? ?? const {},
    );

    return AdminPlatformAnalyticsDto(
      institutions: group('institutions'),
      users: group('users'),
      students: group('students'),
      teachers: group('teachers'),
      jobPostings: group('job_postings'),
      events: group('events'),
      results: group('results'),
      library: group('library'),
      subscriptions: group('subscriptions'),
      snapshotComputedPkr:
          double.tryParse(
            (json['revenue'] as Map?)?['snapshot_computed_pkr']?.toString() ??
                '',
          ) ??
          0,
      snapshotAdjustedPkr:
          double.tryParse(
            (json['revenue'] as Map?)?['snapshot_adjusted_pkr']?.toString() ??
                '',
          ) ??
          0,
      generatedAt: AppDateFormatter.parseUtc(json['generated_at']?.toString()),
    );
  }
}

class AdminMetricGroup {
  const AdminMetricGroup({required this.total, required this.breakdowns});

  final int total;
  final Map<String, Map<String, int>> breakdowns;

  int count(String group, String key) => breakdowns[group]?[key] ?? 0;

  factory AdminMetricGroup.fromJson(Map<String, dynamic> json) {
    final breakdowns = <String, Map<String, int>>{};
    for (final entry in json.entries) {
      if (entry.value is Map) {
        breakdowns[entry.key] = (entry.value as Map).map(
          (key, value) =>
              MapEntry(key.toString(), (value as num?)?.toInt() ?? 0),
        );
      }
    }
    final total =
        (json['total'] as num?)?.toInt() ??
        (json['entry_total'] as num?)?.toInt() ??
        0;
    return AdminMetricGroup(total: total, breakdowns: breakdowns);
  }
}

class CredentialDecisionRequest {
  const CredentialDecisionRequest({
    required this.decision,
    required this.reason,
  });

  final String decision;
  final String reason;

  Map<String, dynamic> toJson() => {'decision': decision, 'reason': reason};
}

class ContentModerationDecisionRequest {
  const ContentModerationDecisionRequest({
    required this.action,
    required this.reason,
  });

  final String action;
  final String reason;

  Map<String, dynamic> toJson() => {'action': action, 'reason': reason};
}
