import '../../../../core/utils/date_formatter.dart';

enum SupportCaseType {
  complaint('complaint', 'Complaint', 'شکایت'),
  featureRequest('feature_request', 'Feature Request', 'خصوصیت کی درخواست'),
  generalFeedback('general_feedback', 'General Feedback', 'عام رائے');

  const SupportCaseType(this.value, this.label, this.urduLabel);

  final String value;
  final String label;
  final String urduLabel;

  static SupportCaseType? fromValue(String? value) {
    for (final type in values) {
      if (type.value == value) return type;
    }
    return null;
  }
}

class SupportCaseAttachmentDto {
  const SupportCaseAttachmentDto({
    required this.id,
    required this.fileId,
    required this.filename,
    required this.sizeBytes,
    this.createdAt,
  });

  final String id;
  final String fileId;
  final String filename;
  final int sizeBytes;
  final DateTime? createdAt;

  String get sizeLabel {
    if (sizeBytes < 1024) return '$sizeBytes B';
    final kb = sizeBytes / 1024;
    if (kb < 1024) return '${kb.toStringAsFixed(1)} KB';
    return '${(kb / 1024).toStringAsFixed(1)} MB';
  }

  factory SupportCaseAttachmentDto.fromJson(Map<String, dynamic> json) {
    return SupportCaseAttachmentDto(
      id: json['id'] as String? ?? '',
      fileId: json['file_id'] as String? ?? '',
      filename: json['filename'] as String? ?? 'Attachment',
      sizeBytes: json['size_bytes'] as int? ?? 0,
      createdAt: AppDateFormatter.parseUtc(json['created_at'] as String?),
    );
  }
}

class SupportCaseMessageDto {
  const SupportCaseMessageDto({
    required this.id,
    required this.visibility,
    required this.body,
    required this.createdByUserId,
    this.createdAt,
  });

  final String id;
  final String visibility;
  final String body;
  final String createdByUserId;
  final DateTime? createdAt;

  factory SupportCaseMessageDto.fromJson(Map<String, dynamic> json) {
    return SupportCaseMessageDto(
      id: json['id'] as String? ?? '',
      visibility: json['visibility'] as String? ?? 'user_visible',
      body: json['body'] as String? ?? '',
      createdByUserId: json['created_by_user_id'] as String? ?? '',
      createdAt: AppDateFormatter.parseUtc(json['created_at'] as String?),
    );
  }
}

class SupportCaseDto {
  const SupportCaseDto({
    required this.id,
    required this.createdByUserId,
    required this.submitterType,
    required this.caseType,
    required this.subject,
    required this.description,
    required this.priority,
    required this.status,
    required this.referenceNumber,
    required this.attachments,
    required this.messages,
    this.tenantId,
    this.assignedToId,
    this.linkedEntityType,
    this.linkedEntityId,
    this.slaDueAt,
    this.createdAt,
    this.updatedAt,
    this.closedAt,
  });

  final String id;
  final String? tenantId;
  final String createdByUserId;
  final String submitterType;
  final String caseType;
  final String subject;
  final String description;
  final String priority;
  final String status;
  final String? assignedToId;
  final String? linkedEntityType;
  final String? linkedEntityId;
  final String referenceNumber;
  final DateTime? slaDueAt;
  final DateTime? createdAt;
  final DateTime? updatedAt;
  final DateTime? closedAt;
  final List<SupportCaseAttachmentDto> attachments;
  final List<SupportCaseMessageDto> messages;

  SupportCaseType? get supportedType => SupportCaseType.fromValue(caseType);

  String get typeLabel => supportedType?.label ?? _humanize(caseType);

  String get submitterLabel => switch (submitterType) {
    'madrasa' => 'Madrasa / Hybrid Institution',
    'teacher' => 'Teacher',
    'student' => 'Student',
    _ => _humanize(submitterType),
  };

  String get adminStatusLabel => _humanize(status);

  String get submitterStatus => switch (status) {
    'open' => 'pending',
    'resolved' || 'rejected' || 'archived' => 'resolved',
    _ => 'in_progress',
  };

  String get submitterStatusLabel => switch (submitterStatus) {
    'pending' => 'Pending',
    'resolved' => 'Resolved',
    _ => 'In Progress',
  };

  bool get acceptsSubmitterFollowUp =>
      status != 'resolved' && status != 'rejected' && status != 'archived';

  String get submittedLabel => AppDateFormatter.formatDate(createdAt);

  factory SupportCaseDto.fromJson(Map<String, dynamic> json) {
    return SupportCaseDto(
      id: json['id'] as String? ?? '',
      tenantId: json['tenant_id'] as String?,
      createdByUserId: json['created_by_user_id'] as String? ?? '',
      submitterType: json['submitter_type'] as String? ?? '',
      caseType: json['case_type'] as String? ?? '',
      subject: json['subject'] as String? ?? '',
      description: json['description'] as String? ?? '',
      priority: json['priority'] as String? ?? 'normal',
      status: json['status'] as String? ?? 'open',
      assignedToId: json['assigned_to_id'] as String?,
      linkedEntityType: json['linked_entity_type'] as String?,
      linkedEntityId: json['linked_entity_id'] as String?,
      referenceNumber: json['reference_number'] as String? ?? '',
      slaDueAt: AppDateFormatter.parseUtc(json['sla_due_at'] as String?),
      createdAt: AppDateFormatter.parseUtc(json['created_at'] as String?),
      updatedAt: AppDateFormatter.parseUtc(json['updated_at'] as String?),
      closedAt: AppDateFormatter.parseUtc(json['closed_at'] as String?),
      attachments: (json['attachments'] as List? ?? const [])
          .whereType<Map>()
          .map(
            (item) => SupportCaseAttachmentDto.fromJson(
              Map<String, dynamic>.from(item),
            ),
          )
          .toList(),
      messages: (json['messages'] as List? ?? const [])
          .whereType<Map>()
          .map(
            (item) =>
                SupportCaseMessageDto.fromJson(Map<String, dynamic>.from(item)),
          )
          .toList(),
    );
  }
}

class SupportCaseReceipt {
  const SupportCaseReceipt({
    required this.caseId,
    required this.referenceNumber,
    required this.type,
    required this.subject,
    required this.description,
    required this.attachmentCount,
    required this.submittedAt,
  });

  final String caseId;
  final String referenceNumber;
  final SupportCaseType type;
  final String subject;
  final String description;
  final int attachmentCount;
  final DateTime submittedAt;
}

String _humanize(String value) {
  return '';
}
