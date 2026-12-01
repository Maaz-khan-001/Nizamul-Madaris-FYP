import '../../../../core/utils/date_formatter.dart';

int _asInt(dynamic value, [int fallback = 0]) {
  if (value is int) return value;
  if (value is num) return value.toInt();
  if (value is String) return int.tryParse(value) ?? fallback;
  return fallback;
}

double _asDouble(dynamic value, [double fallback = 0.0]) {
  if (value is double) return value;
  if (value is num) return value.toDouble();
  if (value is String) return double.tryParse(value) ?? fallback;
  return fallback;
}

class TenantGradeBandItemDto {
  const TenantGradeBandItemDto({
    this.id,
    required this.name,
    this.code,
    this.nameUrdu,
    required this.minPercentage,
    required this.maxPercentage,
    required this.gpaValue,
    required this.isPassing,
    required this.displayOrder,
  });

  final String? id;
  final String name;
  final String? code;
  final String? nameUrdu;
  final double minPercentage;
  final double maxPercentage;
  final double gpaValue;
  final bool isPassing;
  final int displayOrder;

  factory TenantGradeBandItemDto.fromJson(Map<String, dynamic> json) {
    return TenantGradeBandItemDto(
      id: json['id'] as String?,
      name:
          json['name'] as String? ??
          json['label'] as String? ??
          json['code'] as String? ??
          '',
      code: json['code'] as String?,
      nameUrdu: (json['label_ur'] ?? json['name_urdu']) as String?,
      minPercentage: _asDouble(json['min_percentage']),
      maxPercentage: _asDouble(json['max_percentage']),
      gpaValue: _asDouble(json['points'] ?? json['gpa_value']),
      isPassing: json['is_passing'] as bool? ?? true,
      displayOrder: _asInt(json['display_order'] ?? json['sort_order']),
    );
  }

  Map<String, dynamic> toJson() => {
    if (id != null) 'id': id,
    'name': name,
    if (code != null) 'code': code,
    if (nameUrdu != null) 'name_urdu': nameUrdu,
    'min_percentage': minPercentage,
    'max_percentage': maxPercentage,
    'gpa_value': gpaValue,
    'is_passing': isPassing,
    'display_order': displayOrder,
  };
}

class TenantGradeBandSetDto {
  const TenantGradeBandSetDto({
    required this.id,
    required this.name,
    required this.track,
    required this.version,
    required this.isCurrent,
    this.ownerType,
    this.status,
    this.passThresholdPct,
    this.effectiveFrom,
    this.effectiveTo,
    this.items = const [],
  });

  final String id;
  final String name;
  final String track;
  final int version;
  final bool isCurrent;
  final String? ownerType;
  final String? status;
  final double? passThresholdPct;
  final String? effectiveFrom;
  final String? effectiveTo;
  final List<TenantGradeBandItemDto> items;

  factory TenantGradeBandSetDto.fromJson(Map<String, dynamic> json) {
    final rawItems = json['items'] as List? ?? const [];
    return TenantGradeBandSetDto(
      id: json['id'] as String? ?? '',
      name: json['name'] as String? ?? '',
      track:
          json['track'] as String? ??
          json['owner_type'] as String? ??
          'school_track',
      version: _asInt(json['version'] ?? json['version_number'], 1),
      isCurrent: json['is_current'] as bool? ?? json['status'] == 'active',
      ownerType: json['owner_type'] as String?,
      status: json['status'] as String?,
      passThresholdPct: json['pass_threshold_pct'] == null
          ? null
          : _asDouble(json['pass_threshold_pct']),
      effectiveFrom: json['effective_from'] as String?,
      effectiveTo: json['effective_to'] as String?,
      items: rawItems
          .whereType<Map<String, dynamic>>()
          .map(TenantGradeBandItemDto.fromJson)
          .toList(),
    );
  }
}

class AcademicSubjectDto {
  const AcademicSubjectDto({
    this.id,
    this.subjectId,
    required this.subjectName,
    this.subjectNameUrdu,
    required this.totalMarks,
    required this.passingMarks,
    required this.isElective,
    required this.displayOrder,
  });

  final String? id;
  final String? subjectId;
  final String subjectName;
  final String? subjectNameUrdu;
  final double totalMarks;
  final double passingMarks;
  final bool isElective;
  final int displayOrder;

  factory AcademicSubjectDto.fromJson(Map<String, dynamic> json) {
    return AcademicSubjectDto(
      id: json['id'] as String?,
      subjectId: json['subject_id'] as String?,
      subjectName: json['subject_name'] as String? ?? '',
      subjectNameUrdu: json['subject_name_urdu'] as String?,
      totalMarks: _asDouble(json['total_marks'], 100.0),
      passingMarks: _asDouble(json['passing_marks'], 50.0),
      isElective: json['is_elective'] as bool? ?? false,
      displayOrder: _asInt(json['display_order']),
    );
  }

  Map<String, dynamic> toJson() => {
    if (id != null) 'id': id,
    if (subjectId != null) 'subject_id': subjectId,
    'subject_name': subjectName,
    if (subjectNameUrdu != null) 'subject_name_urdu': subjectNameUrdu,
    'total_marks': totalMarks,
    'passing_marks': passingMarks,
    'is_elective': isElective,
    'display_order': displayOrder,
  };
}

class AcademicResultEntryMarkDto {
  const AcademicResultEntryMarkDto({
    this.id,
    this.subjectId,
    required this.subjectName,
    this.subjectNameUrdu,
    required this.marksObtained,
    required this.totalMarks,
    required this.isPassing,
    this.isAbsent = false,
  });

  final String? id;

  final String? subjectId;

  final bool isAbsent;
  final String subjectName;
  final String? subjectNameUrdu;
  final double marksObtained;
  final double totalMarks;
  final bool isPassing;

  double get percentage =>
      totalMarks > 0 ? (marksObtained / totalMarks) * 100 : 0.0;

  factory AcademicResultEntryMarkDto.fromJson(Map<String, dynamic> json) {
    return AcademicResultEntryMarkDto(
      id: json['id'] as String?,
      subjectId: json['subject_id'] as String?,
      isAbsent: json['is_absent'] as bool? ?? false,
      subjectName: json['subject_name'] as String? ?? '',
      subjectNameUrdu: json['subject_name_urdu'] as String?,
      marksObtained: _asDouble(
        json['marks_obtained'] ?? json['obtained_marks'],
      ),
      totalMarks: _asDouble(json['total_marks'], 100.0),
      isPassing: json['is_passing'] as bool? ?? true,
    );
  }

  Map<String, dynamic> toJson() => {
    if (id != null) 'id': id,
    if (subjectId != null) 'subject_id': subjectId,
    if (isAbsent) 'is_absent': true,
    'subject_name': subjectName,
    if (subjectNameUrdu != null) 'subject_name_urdu': subjectNameUrdu,
    'marks_obtained': marksObtained,
    'total_marks': totalMarks,
    'is_passing': isPassing,
  };
}

class AcademicResultEntryDto {
  const AcademicResultEntryDto({
    required this.id,
    required this.tenantStudentId,
    this.studentIdentityId,
    required this.studentName,
    this.fatherName = '',
    this.studentRollNumber,
    required this.totalMarksObtained,
    required this.totalMarksPossible,
    required this.percentage,
    this.platformGradeBand,
    this.tenantGradeBand,
    required this.isPassed,
    this.positionInClass,
    this.remarks,
    this.marks = const [],
  });

  final String id;
  final String tenantStudentId;
  final String? studentIdentityId;
  final String studentName;

  final String fatherName;
  final String? studentRollNumber;
  final double totalMarksObtained;
  final double totalMarksPossible;
  final double percentage;
  final String? platformGradeBand;
  final String? tenantGradeBand;
  final bool isPassed;
  final int? positionInClass;
  final String? remarks;
  final List<AcademicResultEntryMarkDto> marks;

  String get effectiveGrade =>
      platformGradeBand ?? tenantGradeBand ?? (isPassed ? 'Passed' : 'Failed');

  factory AcademicResultEntryDto.fromJson(Map<String, dynamic> json) {
    final rawMarks = json['marks'] as List? ?? const [];
    return AcademicResultEntryDto(
      id: json['id'] as String? ?? '',
      tenantStudentId: json['tenant_student_id'] as String? ?? '',
      studentIdentityId: json['student_identity_id'] as String?,
      studentName: json['student_name'] as String? ?? '',
      fatherName: json['father_name'] as String? ?? '',
      studentRollNumber: json['student_roll_number'] as String?,
      totalMarksObtained: _asDouble(
        json['total_marks_obtained'] ?? json['total_obtained'],
      ),
      totalMarksPossible: _asDouble(
        json['total_marks_possible'] ?? json['total_marks'],
      ),
      percentage: _asDouble(json['percentage'] ?? json['overall_percentage']),
      platformGradeBand:
          json['platform_grade_band'] as String? ??
          json['division_code'] as String?,
      tenantGradeBand: json['tenant_grade_band'] as String?,
      isPassed:
          json['is_passed'] as bool? ??
          (json['pass_status']?.toString().toLowerCase() == 'pass'),
      positionInClass: json['position_in_class'] != null
          ? _asInt(json['position_in_class'])
          : null,
      remarks: json['remarks'] as String?,
      marks: rawMarks
          .whereType<Map<String, dynamic>>()
          .map(AcademicResultEntryMarkDto.fromJson)
          .toList(),
    );
  }
}

class AcademicResultSubmissionDto {
  const AcademicResultSubmissionDto({
    required this.id,
    required this.track,
    this.darjaId,
    this.darjaName,
    this.schoolClassId,
    this.schoolClassName,
    this.section,
    required this.academicYear,
    required this.term,
    required this.isLocked,
    this.lockedAt,
    this.status,
    this.isOldRecord = false,
    this.submittedByName,
    this.entriesCount = 0,
    this.averagePercentage = 0.0,
    this.entries = const [],
    this.createdAt,
  });

  final String id;
  final String track;
  final String? darjaId;
  final String? darjaName;
  final String? schoolClassId;
  final String? schoolClassName;
  final String? section;
  final String academicYear;
  final String term;
  final bool isLocked;
  final DateTime? lockedAt;
  final String? status;

  final bool isOldRecord;
  final String? submittedByName;
  final int entriesCount;
  final double averagePercentage;
  final List<AcademicResultEntryDto> entries;
  final DateTime? createdAt;

  String get targetTitle {
    return '';
  }

  bool get isCardEligible =>
      const {'submitted', 'locked'}.contains(status?.toLowerCase());

  factory AcademicResultSubmissionDto.fromJson(Map<String, dynamic> json) {
    final rawEntries = json['entries'] as List? ?? const [];
    return AcademicResultSubmissionDto(
      id: json['id'] as String? ?? '',
      track:
          json['track'] as String? ??
          json['track_type'] as String? ??
          'dars_e_nizami',
      darjaId: json['darja_id'] as String?,
      darjaName:
          json['darja_name'] as String? ??
          (json['track_type'] == 'madrasa'
              ? json['scope_name'] as String?
              : null),
      schoolClassId: json['school_class_id'] as String?,
      schoolClassName:
          json['school_class_name'] as String? ??
          (json['track_type'] == 'school'
              ? json['scope_name'] as String?
              : null),
      section: json['section'] as String? ?? json['section_name'] as String?,
      academicYear:
          json['academic_year'] as String? ??
          json['session_label'] as String? ??
          '',
      term: json['term'] as String? ?? json['exam_period'] as String? ?? '',
      isLocked:
          json['is_locked'] as bool? ??
          (json['status']?.toString().toLowerCase() == 'locked'),
      lockedAt: AppDateFormatter.parseUtc(json['locked_at'] as String?),
      status: json['status'] as String?,
      isOldRecord: json['is_old_record'] as bool? ?? false,
      submittedByName: json['submitted_by_name'] as String?,
      entriesCount: _asInt(json['entries_count']),
      averagePercentage: _asDouble(json['average_percentage']),
      entries: rawEntries
          .whereType<Map<String, dynamic>>()
          .map(AcademicResultEntryDto.fromJson)
          .toList(),
      createdAt: AppDateFormatter.parseUtc(json['created_at'] as String?),
    );
  }
}

class ResultPdfUploadDto {
  const ResultPdfUploadDto({
    required this.id,
    required this.title,
    required this.track,
    this.darjaName,
    required this.academicYear,
    this.term,
    this.fileId,
    required this.fileUrl,
    this.fileName,
    this.fileSize,
    this.uploadedByName,
    this.createdAt,
  });

  final String id;
  final String title;
  final String track;
  final String? darjaName;
  final String academicYear;
  final String? term;
  final String? fileId;
  final String fileUrl;
  final String? fileName;
  final int? fileSize;
  final String? uploadedByName;
  final DateTime? createdAt;

  factory ResultPdfUploadDto.fromJson(Map<String, dynamic> json) {
    return ResultPdfUploadDto(
      id: json['id'] as String? ?? '',
      title: json['title'] as String? ?? '',
      track: json['track'] as String? ?? 'hifz',
      darjaName: json['darja_name'] as String?,
      academicYear: json['academic_year'] as String? ?? '',
      term: json['term'] as String?,
      fileId: json['file_id'] as String?,
      fileUrl: json['file_url'] as String? ?? '',
      fileName: json['file_name'] as String?,
      fileSize: json['file_size'] != null ? _asInt(json['file_size']) : null,
      uploadedByName: json['uploaded_by_name'] as String?,
      createdAt: AppDateFormatter.parseUtc(json['created_at'] as String?),
    );
  }
}

class MadrasaSyllabusDocumentDto {
  const MadrasaSyllabusDocumentDto({
    required this.id,
    required this.track,
    this.darjaName,
    this.schoolClassName,
    required this.academicYear,
    this.fileId,
    required this.fileUrl,
    this.fileName,
    this.fileSize,
    this.description,
    this.isActive = true,
    this.createdAt,
  });

  final String id;
  final String track;
  final String? darjaName;
  final String? schoolClassName;
  final String academicYear;
  final String? fileId;
  final String fileUrl;
  final String? fileName;
  final int? fileSize;
  final String? description;
  final bool isActive;
  final DateTime? createdAt;

  factory MadrasaSyllabusDocumentDto.fromJson(Map<String, dynamic> json) {
    return MadrasaSyllabusDocumentDto(
      id: json['id'] as String? ?? '',
      track: json['track'] as String? ?? 'dars_e_nizami',
      darjaName: json['darja_name'] as String?,
      schoolClassName: json['school_class_name'] as String?,
      academicYear: json['academic_year'] as String? ?? '',
      fileId: json['file_id'] as String?,
      fileUrl: json['file_url'] as String? ?? '',
      fileName: json['file_name'] as String?,
      fileSize: json['file_size'] != null ? _asInt(json['file_size']) : null,
      description: json['description'] as String?,
      isActive: json['is_active'] as bool? ?? true,
      createdAt: AppDateFormatter.parseUtc(json['created_at'] as String?),
    );
  }
}

class AcademicRosterStudentDto {
  const AcademicRosterStudentDto({
    required this.tenantStudentId,
    this.studentIdentityId,
    required this.fullName,
    this.fatherName = '',
    this.rollNumber,
    this.darjaId,
    this.schoolClassId,
    this.section,
  });

  final String tenantStudentId;
  final String? studentIdentityId;
  final String fullName;

  final String fatherName;
  final String? rollNumber;
  final String? darjaId;
  final String? schoolClassId;
  final String? section;

  factory AcademicRosterStudentDto.fromJson(Map<String, dynamic> json) {
    return AcademicRosterStudentDto(
      tenantStudentId:
          json['tenant_student_id'] as String? ?? json['id'] as String? ?? '',
      studentIdentityId: json['student_identity_id'] as String?,
      fullName: json['full_name'] as String? ?? '',
      fatherName: json['father_name'] as String? ?? '',
      rollNumber: json['roll_number'] as String?,
      darjaId: json['darja_id'] as String?,
      schoolClassId: json['school_class_id'] as String?,
      section: json['section'] as String?,
    );
  }
}
