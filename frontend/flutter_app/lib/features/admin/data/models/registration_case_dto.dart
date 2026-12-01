import '../../../../core/enums/app_enums.dart';
import '../../../../core/utils/date_formatter.dart';

class RegistrationCaseDto {
  const RegistrationCaseDto({
    required this.id,
    required this.caseType,
    required this.subjectType,
    required this.subjectId,
    required this.status,
    required this.priority,
    required this.payload,
    this.assignedToId,
    this.slaDueAt,
    this.createdById,
    this.createdAt,
    this.updatedAt,
    this.closedAt,
    this.decisions = const [],
  });

  final String id;
  final String caseType;
  final String subjectType;
  final String subjectId;
  final ReviewCaseStatus status;
  final String priority;
  final Map<String, dynamic> payload;
  final String? assignedToId;
  final DateTime? slaDueAt;
  final String? createdById;
  final DateTime? createdAt;
  final DateTime? updatedAt;
  final DateTime? closedAt;
  final List<RegistrationDecisionDto> decisions;

  bool get isOpen => !status.isTerminal;
  bool get isInstitution => subjectType == 'institution_registration';
  bool get isTeacher => subjectType == 'teacher_registration';
  bool get canBulkReject =>
      status == ReviewCaseStatus.draft ||
      status == ReviewCaseStatus.submitted ||
      status == ReviewCaseStatus.open;

  String get applicantName =>
      payload['contact_full_name'] as String? ??
      payload['full_name'] as String? ??
      '';
  String get institutionName => payload['name'] as String? ?? '';
  String get institutionType => payload['institution_type'] as String? ?? '';
  String get displayName =>
      institutionName.isNotEmpty ? institutionName : applicantName;
  String get displayType => isTeacher
      ? 'Teacher'
      : institutionType == 'hybrid'
      ? 'Hybrid Institution'
      : 'Madrasa Institution';
  // ignore: unintended_html_in_doc_comment
  String get applicantEmail =>
      payload['contact_email'] as String? ?? payload['email'] as String? ?? '';
  String get locationLabel {
    return '';
  }

  List<RegistrationDocumentDto> get documents {
    return [];
  }

  String get submittedDateLabel => AppDateFormatter.formatDate(createdAt);
  String get slaDateLabel => AppDateFormatter.formatDateTime(slaDueAt);
  String get updatedDateLabel => AppDateFormatter.formatDateTime(updatedAt);

  bool get isSlaOverdue {
    final due = slaDueAt;
    return due != null && DateTime.now().isAfter(due);
  }

  bool get isSlaApproaching {
    final due = slaDueAt;
    if (due == null || isSlaOverdue) return false;
    return due.difference(DateTime.now()).inHours <= 24;
  }

  factory RegistrationCaseDto.fromJson(Map<String, dynamic> json) =>
      RegistrationCaseDto(
        id: json['id'] as String,
        caseType: json['case_type'] as String? ?? '',
        subjectType: json['subject_type'] as String? ?? '',
        subjectId: json['subject_id'] as String? ?? '',
        status: ReviewCaseStatus.fromString(
          json['status'] as String? ?? 'open',
        ),
        priority: json['priority'] as String? ?? 'normal',
        payload: json['payload'] as Map<String, dynamic>? ?? {},
        assignedToId: json['assigned_to'] as String?,
        slaDueAt: AppDateFormatter.parseUtc(json['sla_due_at'] as String?),
        createdById: json['created_by'] as String?,
        createdAt: AppDateFormatter.parseUtc(json['created_at'] as String?),
        updatedAt: AppDateFormatter.parseUtc(json['updated_at'] as String?),
        closedAt: AppDateFormatter.parseUtc(json['closed_at'] as String?),
        decisions: (json['decisions'] as List<dynamic>? ?? [])
            .whereType<Map<String, dynamic>>()
            .map(RegistrationDecisionDto.fromJson)
            .toList(),
      );
}

class RegistrationDecisionDto {
  const RegistrationDecisionDto({
    required this.decision,
    this.reasonCode,
    this.notes,
    this.decidedBy,
    this.decidedAt,
  });

  final String decision;
  final String? reasonCode;
  final String? notes;
  final String? decidedBy;
  final DateTime? decidedAt;

  factory RegistrationDecisionDto.fromJson(Map<String, dynamic> json) =>
      RegistrationDecisionDto(
        decision: json['decision'] as String? ?? '',
        reasonCode: json['reason_code'] as String?,
        notes: json['notes'] as String?,
        decidedBy: json['decided_by'] as String?,
        decidedAt: AppDateFormatter.parseUtc(json['decided_at'] as String?),
      );
}

class RegistrationDocumentDto {
  const RegistrationDocumentDto({
    required this.fileId,
    this.label,
    this.filename,
    this.contentType,
    this.sizeBytes,
  });

  final String fileId;
  final String? label;
  final String? filename;
  final String? contentType;
  final int? sizeBytes;

  String get displayName => filename ?? label ?? fileId;

  factory RegistrationDocumentDto.fromJson(Map<String, dynamic> json) =>
      RegistrationDocumentDto(
        fileId: json['file_id'] as String? ?? json['id'] as String? ?? '',
        label: json['label'] as String? ?? json['document_type'] as String?,
        filename:
            json['filename'] as String? ??
            json['original_filename'] as String? ??
            json['name'] as String?,
        contentType: json['content_type'] as String?,
        sizeBytes: json['size_bytes'] as int?,
      );
}

class RegistrationDecisionRequest {
  const RegistrationDecisionRequest({
    required this.decision,
    this.reason,
    this.reasonCode,
    this.notes,
    this.requiredChanges = const [],
    this.fieldReasons = const {},
    this.visibleComment,
  });

  final ReviewDecisionType decision;
  final String? reason;
  final String? reasonCode;
  final String? notes;
  final List<String> requiredChanges;

  final Map<String, String> fieldReasons;

  final String? visibleComment;

  Map<String, dynamic> toJson() => {
    'action': decision.value,
    if (reason != null && reason!.isNotEmpty) 'reason': reason,
    if (reasonCode != null && reasonCode!.isNotEmpty) 'reason_code': reasonCode,
    if (notes != null && notes!.isNotEmpty) 'notes': notes,
    if (decision == ReviewDecisionType.requestChanges)
      'required_changes': requiredChanges,
    if (decision == ReviewDecisionType.requestChanges &&
        fieldReasons.isNotEmpty)
      'field_reasons': fieldReasons,
    if (visibleComment != null && visibleComment!.isNotEmpty)
      'visible_comment': visibleComment,
  };
}

class BulkRejectRequest {
  const BulkRejectRequest({
    required this.caseIds,
    required this.reasonCode,
    this.notes,
  });

  final List<String> caseIds;
  final String reasonCode;
  final String? notes;

  Map<String, dynamic> toJson() => {
    'case_ids': caseIds,
    'reason_code': reasonCode,
    if (notes != null && notes!.isNotEmpty) 'reason': notes,
  };
}
