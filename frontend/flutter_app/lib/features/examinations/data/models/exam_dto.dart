import '../../../../core/utils/date_formatter.dart';

class ExamApplicableScopeDto {
  const ExamApplicableScopeDto({
    required this.id,
    this.darjaId,
    this.darjaName,
    this.schoolClassId,
    this.schoolClassName,
  });

  final String id;
  final String? darjaId;
  final String? darjaName;
  final String? schoolClassId;
  final String? schoolClassName;

  String get label => darjaName ?? schoolClassName ?? '—';

  factory ExamApplicableScopeDto.fromJson(Map<String, dynamic> json) {
    return ExamApplicableScopeDto(
      id: json['id'] as String? ?? '',
      darjaId: json['darja_id'] as String?,
      darjaName: json['darja_name'] as String?,
      schoolClassId: json['school_class_id'] as String?,
      schoolClassName: json['school_class_name'] as String?,
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'darja_id': darjaId,
    'darja_name': darjaName,
    'school_class_id': schoolClassId,
    'school_class_name': schoolClassName,
  };
}

class ExamTimetableEntryDto {
  const ExamTimetableEntryDto({
    required this.id,
    required this.subjectId,
    required this.subjectName,
    required this.examDate,
    this.startTime,
    this.endTime,
    this.roomNumber,
    this.darjaId,
    this.darjaName,
    this.schoolClassId,
    this.schoolClassName,
  });

  final String id;
  final String subjectId;
  final String subjectName;
  final DateTime? examDate;
  final String? startTime;
  final String? endTime;
  final String? roomNumber;
  final String? darjaId;
  final String? darjaName;
  final String? schoolClassId;
  final String? schoolClassName;

  String get scopeLabel => darjaName ?? schoolClassName ?? '—';

  factory ExamTimetableEntryDto.fromJson(Map<String, dynamic> json) {
    return ExamTimetableEntryDto(
      id: json['id'] as String? ?? '',
      subjectId: json['subject_id'] as String? ?? '',
      subjectName: json['subject_name'] as String? ?? 'Unnamed subject',
      examDate: DateTime.tryParse(json['exam_date'] as String? ?? ''),
      startTime: json['start_time'] as String?,
      endTime: json['end_time'] as String?,
      roomNumber: json['room_number'] as String?,
      darjaId: json['darja_id'] as String?,
      darjaName: json['darja_name'] as String?,
      schoolClassId: json['school_class_id'] as String?,
      schoolClassName: json['school_class_name'] as String?,
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'subject_id': subjectId,
    'subject_name': subjectName,
    'exam_date': examDate?.toIso8601String().substring(0, 10),
    'start_time': startTime,
    'end_time': endTime,
    'room_number': roomNumber,
    'darja_id': darjaId,
    'darja_name': darjaName,
    'school_class_id': schoolClassId,
    'school_class_name': schoolClassName,
  };
}

class ExamResultSubmissionSummaryDto {
  const ExamResultSubmissionSummaryDto({
    required this.id,
    required this.trackType,
    required this.studentCount,
    required this.passCount,
    required this.failCount,
    required this.status,
    this.darjaName,
    this.schoolClassName,
    this.submittedAt,
    this.submittedByName,
  });

  final String id;
  final String trackType;
  final String? darjaName;
  final String? schoolClassName;
  final DateTime? submittedAt;
  final String? submittedByName;
  final int studentCount;
  final int passCount;
  final int failCount;
  final String status;

  String get scopeLabel => darjaName ?? schoolClassName ?? '—';

  factory ExamResultSubmissionSummaryDto.fromJson(Map<String, dynamic> json) {
    return ExamResultSubmissionSummaryDto(
      id: json['id'] as String? ?? '',
      trackType: json['track_type'] as String? ?? 'madrasa',
      darjaName: json['darja_name'] as String?,
      schoolClassName: json['school_class_name'] as String?,
      submittedAt: AppDateFormatter.parseUtc(json['submitted_at'] as String?),
      submittedByName: json['submitted_by_name'] as String?,
      studentCount: json['student_count'] as int? ?? 0,
      passCount: json['pass_count'] as int? ?? 0,
      failCount: json['fail_count'] as int? ?? 0,
      status: json['status'] as String? ?? '',
    );
  }
}

class ExamSubjectOptionDto {
  const ExamSubjectOptionDto({
    required this.id,
    required this.name,
    this.nameUr = '',
  });

  final String id;
  final String name;
  final String nameUr;

  String get localizedTitle {
    if (nameUr.isNotEmpty && name.isNotEmpty) {
      return '$name ($nameUr)';
    }
    return name.isNotEmpty ? name : nameUr;
  }
}

class ExamDto {
  const ExamDto({
    required this.id,
    required this.name,
    required this.examType,
    required this.trackType,
    required this.sessionLabel,
    required this.status,
    this.phase = 'unscheduled',
    this.cancelReason = '',
    this.acceptsResults = false,
    this.timetableNoticePending = false,
    this.missingForPublish = const [],
    this.startDate,
    this.endDate,
    this.timetablePublishedAt,
    this.applicableScopes = const [],
    this.timetableEntries = const [],
    this.linkedResultSubmissions = const [],
    this.timetableEntryCount = 0,
    this.linkedResultSubmissionCount = 0,
    this.updatedAt,
  });

  final String id;
  final String name;
  final String examType;
  final String trackType;
  final String sessionLabel;
  final String status;

  final String phase;
  final String cancelReason;

  final bool acceptsResults;

  final bool timetableNoticePending;

  final List<String> missingForPublish;
  final DateTime? startDate;
  final DateTime? endDate;
  final DateTime? timetablePublishedAt;
  final List<ExamApplicableScopeDto> applicableScopes;
  final List<ExamTimetableEntryDto> timetableEntries;
  final List<ExamResultSubmissionSummaryDto> linkedResultSubmissions;
  final int timetableEntryCount;
  final int linkedResultSubmissionCount;
  final DateTime? updatedAt;

  String get examTypeLabel {
    return '';
  }

  String? get phaseLabel {
    return null;
  }

  String get trackLabel =>
      trackType == 'school' ? 'School Track' : 'Madrasa Track';

  String get statusLabel => switch (status) {
    'scheduled' => 'Scheduled',
    'active' => 'Active',
    'completed' => 'Completed',
    'cancelled' => 'Cancelled',
    _ => 'Draft',
  };

  String get dateRange {
    return '';
  }

  String get applicableScopeLabel => applicableScopes.isEmpty
      ? 'No applicable scopes'
      : applicableScopes.map((scope) => scope.label).join(', ');

  factory ExamDto.fromJson(Map<String, dynamic> json) {
    final scopes = (json['applicable_scopes'] as List? ?? const [])
        .whereType<Map>()
        .map(
          (scope) =>
              ExamApplicableScopeDto.fromJson(Map<String, dynamic>.from(scope)),
        )
        .toList();
    final timetableEntries =
        (json['timetable_entries'] as List? ?? const [])
            .whereType<Map>()
            .map(
              (entry) => ExamTimetableEntryDto.fromJson(
                Map<String, dynamic>.from(entry),
              ),
            )
            .toList()
          ..sort((a, b) {
            final dateOrder = (a.examDate ?? DateTime(9999)).compareTo(
              b.examDate ?? DateTime(9999),
            );
            return dateOrder != 0
                ? dateOrder
                : (a.startTime ?? '').compareTo(b.startTime ?? '');
          });
    final linkedResults =
        (json['linked_result_submissions'] as List? ?? const [])
            .whereType<Map>()
            .map(
              (result) => ExamResultSubmissionSummaryDto.fromJson(
                Map<String, dynamic>.from(result),
              ),
            )
            .toList();
    return ExamDto(
      id: json['id'] as String? ?? '',
      name: json['name'] as String? ?? '',
      examType: json['exam_type'] as String? ?? 'custom',
      trackType: json['track_type'] as String? ?? 'madrasa',
      sessionLabel: json['session_label'] as String? ?? '',
      status: json['status'] as String? ?? 'draft',
      phase: json['phase'] as String? ?? 'unscheduled',
      cancelReason: json['cancel_reason'] as String? ?? '',
      acceptsResults: json['accepts_results'] as bool? ?? false,
      timetableNoticePending:
          json['timetable_notice_pending'] as bool? ?? false,
      missingForPublish: (json['missing_for_publish'] as List? ?? const [])
          .map((item) => item.toString())
          .toList(),
      startDate: DateTime.tryParse(json['start_date'] as String? ?? ''),
      endDate: DateTime.tryParse(json['end_date'] as String? ?? ''),
      timetablePublishedAt: AppDateFormatter.parseUtc(
        json['timetable_published_at'] as String?,
      ),
      applicableScopes: scopes,
      timetableEntries: timetableEntries,
      timetableEntryCount: timetableEntries.length,
      linkedResultSubmissions: linkedResults,
      linkedResultSubmissionCount: linkedResults.length,
      updatedAt: AppDateFormatter.parseUtc(json['updated_at'] as String?),
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'exam_type': examType,
    'track_type': trackType,
    'session_label': sessionLabel,
    'phase': phase,
    'cancel_reason': cancelReason,
    'accepts_results': acceptsResults,
    'timetable_notice_pending': timetableNoticePending,
    'missing_for_publish': missingForPublish,
    'status': status,
    'start_date': startDate?.toIso8601String().substring(0, 10),
    'end_date': endDate?.toIso8601String().substring(0, 10),
    'timetable_published_at': timetablePublishedAt?.toIso8601String(),
    'updated_at': updatedAt?.toIso8601String(),
    'applicable_scopes': applicableScopes
        .map((scope) => scope.toJson())
        .toList(),
    'timetable_entries': timetableEntries
        .map((entry) => entry.toJson())
        .toList(),
  };
}
