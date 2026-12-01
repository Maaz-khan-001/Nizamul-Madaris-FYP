import '../../../../core/utils/date_formatter.dart';

class LocationDto {
  const LocationDto({
    required this.id,
    required this.province,
    required this.district,
    this.city,
    required this.countryCode,
  });

  final String id;
  final String province;
  final String district;
  final String? city;
  final String countryCode;

  String get displayLocation {
    final parts = <String>[];
    if (city != null && city!.isNotEmpty) parts.add(city!);
    if (district.isNotEmpty && district != city) parts.add(district);
    if (province.isNotEmpty) parts.add(province);
    return parts.isEmpty ? 'Pakistan' : parts.join(', ');
  }

  factory LocationDto.fromJson(Map<String, dynamic> json) {
    return LocationDto(
      id: json['id'] as String? ?? '',
      province: json['province'] as String? ?? '',
      district: json['district'] as String? ?? '',
      city: json['city'] as String?,
      countryCode: json['country_code'] as String? ?? 'PK',
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'province': province,
    'district': district,
    'city': city,
    'country_code': countryCode,
  };
}

class MaslakDto {
  const MaslakDto({required this.id, required this.code, required this.name});

  final String id;
  final String code;
  final String name;

  factory MaslakDto.fromJson(Map<String, dynamic> json) {
    return MaslakDto(
      id: json['id'] as String? ?? '',
      code: json['code'] as String? ?? '',
      name: json['name'] as String? ?? '',
    );
  }

  Map<String, dynamic> toJson() => {'id': id, 'code': code, 'name': name};
}

class CategoryDto {
  const CategoryDto({
    required this.id,
    required this.code,
    required this.name,
    this.nameUr = '',
  });

  final String id;
  final String code;
  final String name;
  final String nameUr;

  factory CategoryDto.fromJson(Map<String, dynamic> json) {
    return CategoryDto(
      id: json['id'] as String? ?? '',
      code: json['code'] as String? ?? '',
      name: json['name'] as String? ?? '',
      nameUr: json['name_ur'] as String? ?? '',
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'code': code,
    'name': name,
    'name_ur': nameUr,
  };
}

class SyllabusItemDto {
  const SyllabusItemDto({
    required this.id,
    required this.trackType,
    required this.title,
    this.description = '',
    this.academicYear = '',
    this.programmeId,
    this.programmeName,
    this.programmeCode,
    this.fileId,
    this.fileName,
    this.fileUrl,
    this.fileSize,
  });

  final String id;
  final String trackType;
  final String title;
  final String description;
  final String academicYear;
  final String? programmeId;
  final String? programmeName;
  final String? programmeCode;
  final String? fileId;
  final String? fileName;
  final String? fileUrl;
  final int? fileSize;

  String get track => trackType;

  factory SyllabusItemDto.fromJson(Map<String, dynamic> json) {
    return SyllabusItemDto(
      id: json['id'] as String? ?? '',
      trackType: json['track_type'] as String? ?? 'madrasa',
      title: json['title'] as String? ?? '',
      description: json['description'] as String? ?? '',
      academicYear: json['academic_year'] as String? ?? '',
      programmeId: json['programme_id'] as String?,
      programmeName: json['programme_name'] as String?,
      programmeCode: json['programme_code'] as String?,
      fileId: json['file_id'] as String?,
      fileName: json['file_name'] as String?,
      fileUrl: json['file_url'] as String?,
      fileSize: json['file_size'] as int?,
    );
  }
}

class PublicDarjaLevelDto {
  const PublicDarjaLevelDto({
    required this.id,
    required this.code,
    required this.name,
    required this.displayName,
    this.nameUr = '',
    this.sortOrder = 0,
    this.programmeId,
  });

  final String id;
  final String code;
  final String name;
  final String displayName;
  final String nameUr;
  final int sortOrder;
  final String? programmeId;

  factory PublicDarjaLevelDto.fromJson(Map<String, dynamic> json) {
    return PublicDarjaLevelDto(
      id: json['id'] as String? ?? '',
      code: json['code'] as String? ?? '',
      name: json['name'] as String? ?? json['display_name'] as String? ?? '',
      displayName:
          json['display_name'] as String? ?? json['name'] as String? ?? '',
      nameUr: json['name_ur'] as String? ?? '',
      sortOrder: (json['sort_order'] as num?)?.toInt() ?? 0,
      programmeId: json['programme_id'] as String?,
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'code': code,
    'name': name,
    'display_name': displayName,
    'name_ur': nameUr,
    'sort_order': sortOrder,
    'programme_id': programmeId,
  };
}

class PublicSchoolClassDto {
  const PublicSchoolClassDto({
    required this.id,
    required this.name,
    this.code = '',
    this.sections = const [],
  });

  final String id;
  final String name;
  final String code;
  final List<String> sections;

  factory PublicSchoolClassDto.fromJson(Map<String, dynamic> json) =>
      PublicSchoolClassDto(
        id: json['id'] as String? ?? '',
        name: json['name'] as String? ?? '',
        code: json['code'] as String? ?? '',
        sections: (json['sections'] as List? ?? const [])
            .whereType<Map<String, dynamic>>()
            .map((section) => section['name'] as String? ?? '')
            .where((name) => name.isNotEmpty)
            .toList(),
      );
}

class StaffSubjectDto {
  const StaffSubjectDto({
    required this.id,
    required this.code,
    required this.name,
  });

  final String id;
  final String code;
  final String name;

  factory StaffSubjectDto.fromJson(Map<String, dynamic> json) {
    return StaffSubjectDto(
      id: json['id'] as String? ?? '',
      code: json['code'] as String? ?? '',
      name: json['name'] as String? ?? '',
    );
  }
}

class StaffItemDto {
  const StaffItemDto({
    required this.id,
    required this.displayName,
    required this.assignedTrack,
    this.displayNameUrdu = '',
    this.photoUrl,
    this.yearsExperience = 0,
    this.bio = '',
    this.subjects = const <StaffSubjectDto>[],
  });

  final String id;
  final String displayName;
  final String displayNameUrdu;
  final String assignedTrack;
  final String? photoUrl;
  final int yearsExperience;
  final String bio;
  final List<StaffSubjectDto> subjects;

  factory StaffItemDto.fromJson(Map<String, dynamic> json) {
    final rawSubjs = json['subjects'] as List<dynamic>? ?? [];
    return StaffItemDto(
      id: json['id'] as String? ?? '',
      displayName: json['display_name'] as String? ?? '',
      displayNameUrdu: json['display_name_urdu'] as String? ?? '',
      assignedTrack: json['assigned_track'] as String? ?? 'madrasa',
      photoUrl: json['photo_url'] as String?,
      yearsExperience: json['years_experience'] as int? ?? 0,
      bio: json['bio'] as String? ?? '',
      subjects: rawSubjs
          .whereType<Map<String, dynamic>>()
          .map(StaffSubjectDto.fromJson)
          .toList(),
    );
  }
}

class PublicProgrammeDto {
  const PublicProgrammeDto({
    required this.id,
    required this.name,
    this.nameUr,
    this.tag = 'Madrasa',
  });

  final String id;
  final String name;
  final String? nameUr;
  final String tag;

  factory PublicProgrammeDto.fromJson(Map<String, dynamic> json) {
    return PublicProgrammeDto(
      id: json['id'] as String? ?? '',
      name: json['name'] as String? ?? '',
      nameUr: json['name_ur'] as String?,
      tag: json['tag'] as String? ?? 'Madrasa',
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'name_ur': nameUr,
    'tag': tag,
  };
}

class PublicMadrasaDto {
  const PublicMadrasaDto({
    required this.id,
    required this.tenantId,
    required this.publicName,
    this.publicNameUr = '',
    required this.institutionType,
    this.foundingYear,
    this.location,
    this.fullAddress,
    this.maslak,
    this.availabilityOpen = false,
    this.categories = const <CategoryDto>[],
    this.identityVerified = false,
    this.identityVerifiedAt,
    this.logoUrl,
    this.visibilityStatus = 'listed',
    this.isFavourited = false,
    this.headName,
    this.boardAffiliation,
    this.contactPhone,
    this.contactWhatsapp,
    this.contactEmail,
    this.description,
    this.descriptionUr,
    this.admissionCardDetails,
    this.darjaLevels = const <PublicDarjaLevelDto>[],
    this.schoolClasses = const <PublicSchoolClassDto>[],
    this.syllabus = const <SyllabusItemDto>[],
    this.staff = const <StaffItemDto>[],
    this.studentCount = 0,
    this.programmeCount = 0,
    this.programmes = const <PublicProgrammeDto>[],
  });

  const PublicMadrasaDto.empty()
    : id = '',
      tenantId = '',
      publicName = '',
      publicNameUr = '',
      institutionType = 'madrasa_only',
      foundingYear = null,
      location = null,
      fullAddress = null,
      maslak = null,
      availabilityOpen = false,
      categories = const <CategoryDto>[],
      identityVerified = false,
      identityVerifiedAt = null,
      logoUrl = null,
      visibilityStatus = 'listed',
      isFavourited = false,
      headName = null,
      boardAffiliation = null,
      contactPhone = null,
      contactWhatsapp = null,
      contactEmail = null,
      description = null,
      descriptionUr = null,
      admissionCardDetails = null,
      darjaLevels = const <PublicDarjaLevelDto>[],
      schoolClasses = const <PublicSchoolClassDto>[],
      syllabus = const <SyllabusItemDto>[],
      staff = const <StaffItemDto>[],
      studentCount = 0,
      programmeCount = 0,
      programmes = const <PublicProgrammeDto>[];

  final String id;
  final String tenantId;
  final String publicName;
  final String publicNameUr;
  final String institutionType;
  final int? foundingYear;
  final LocationDto? location;
  final String? fullAddress;
  final MaslakDto? maslak;
  final bool availabilityOpen;
  final List<CategoryDto> categories;
  final bool identityVerified;
  final DateTime? identityVerifiedAt;
  final String? logoUrl;
  final String visibilityStatus;
  final bool isFavourited;

  final String? headName;
  final String? boardAffiliation;
  final String? contactPhone;
  final String? contactWhatsapp;
  final String? contactEmail;
  final String? description;
  final String? descriptionUr;
  final String? admissionCardDetails;
  final List<PublicDarjaLevelDto> darjaLevels;
  final List<PublicSchoolClassDto> schoolClasses;
  final List<SyllabusItemDto> syllabus;
  final List<StaffItemDto> staff;
  final int studentCount;
  final int programmeCount;
  final List<PublicProgrammeDto> programmes;

  String get institutionTypeLabel {
    if (institutionType.toLowerCase() == 'hybrid') {
      return 'Madrasa + School (Hybrid)';
    }
    return 'Madrasa Only';
  }

  PublicMadrasaDto copyWith({
    bool? isFavourited,
    List<PublicDarjaLevelDto>? darjaLevels,
    List<PublicSchoolClassDto>? schoolClasses,
    List<SyllabusItemDto>? syllabus,
    List<StaffItemDto>? staff,
    int? studentCount,
    int? programmeCount,
    List<PublicProgrammeDto>? programmes,
  }) {
    return PublicMadrasaDto(
      id: id,
      tenantId: tenantId,
      publicName: publicName,
      publicNameUr: publicNameUr,
      institutionType: institutionType,
      foundingYear: foundingYear,
      location: location,
      fullAddress: fullAddress,
      maslak: maslak,
      availabilityOpen: availabilityOpen,
      categories: categories,
      identityVerified: identityVerified,
      identityVerifiedAt: identityVerifiedAt,
      logoUrl: logoUrl,
      visibilityStatus: visibilityStatus,
      isFavourited: isFavourited ?? this.isFavourited,
      headName: headName,
      boardAffiliation: boardAffiliation,
      contactPhone: contactPhone,
      contactWhatsapp: contactWhatsapp,
      contactEmail: contactEmail,
      description: description,
      descriptionUr: descriptionUr,
      admissionCardDetails: admissionCardDetails,
      darjaLevels: darjaLevels ?? this.darjaLevels,
      schoolClasses: schoolClasses ?? this.schoolClasses,
      syllabus: syllabus ?? this.syllabus,
      staff: staff ?? this.staff,
      studentCount: studentCount ?? this.studentCount,
      programmeCount: programmeCount ?? this.programmeCount,
      programmes: programmes ?? this.programmes,
    );
  }

  factory PublicMadrasaDto.fromJson(Map<String, dynamic> json) {
    final rawLoc = json['location'];
    final rawMaslak = json['maslak'];
    final rawCats = json['categories'] as List<dynamic>? ?? [];
    final rawDarjas = json['darja_levels'] as List<dynamic>? ?? [];
    final rawSchoolClasses = json['school_classes'] as List<dynamic>? ?? [];
    final rawSyllabus = json['syllabus'] as List<dynamic>? ?? [];
    final rawStaff = json['staff'] as List<dynamic>? ?? [];
    final rawProgrammes = json['programmes'] as List<dynamic>? ?? [];

    return PublicMadrasaDto(
      id: json['id'] as String? ?? json['tenant_id'] as String? ?? '',
      tenantId: json['tenant_id'] as String? ?? json['id'] as String? ?? '',
      publicName: json['public_name'] as String? ?? '',
      publicNameUr: json['public_name_ur'] as String? ?? '',
      institutionType: json['institution_type'] as String? ?? 'madrasa_only',
      foundingYear: json['founding_year'] as int?,
      location: rawLoc is Map<String, dynamic>
          ? LocationDto.fromJson(rawLoc)
          : null,
      fullAddress: json['full_address'] as String?,
      maslak: rawMaslak is Map<String, dynamic>
          ? MaslakDto.fromJson(rawMaslak)
          : null,
      availabilityOpen: json['availability_open'] as bool? ?? false,
      categories: rawCats
          .whereType<Map<String, dynamic>>()
          .map(CategoryDto.fromJson)
          .toList(),
      identityVerified: json['identity_verified'] as bool? ?? false,
      identityVerifiedAt: AppDateFormatter.parseUtc(
        json['identity_verified_at'] as String?,
      ),
      logoUrl: json['logo_url'] as String?,
      visibilityStatus: json['visibility_status'] as String? ?? 'listed',
      isFavourited: json['is_favourited'] as bool? ?? false,
      headName: json['head_name'] as String?,
      boardAffiliation: json['board_affiliation'] as String?,
      contactPhone: json['contact_phone'] as String?,
      contactWhatsapp: json['contact_whatsapp'] as String?,
      contactEmail: json['contact_email'] as String?,
      description: json['description'] as String?,
      descriptionUr: json['description_ur'] as String?,
      admissionCardDetails: json['admission_card_details'] as String?,
      darjaLevels: rawDarjas
          .whereType<Map<String, dynamic>>()
          .map(PublicDarjaLevelDto.fromJson)
          .toList(),
      schoolClasses: rawSchoolClasses
          .whereType<Map<String, dynamic>>()
          .map(PublicSchoolClassDto.fromJson)
          .toList(),
      syllabus: rawSyllabus
          .whereType<Map<String, dynamic>>()
          .map(SyllabusItemDto.fromJson)
          .toList(),
      staff: rawStaff
          .whereType<Map<String, dynamic>>()
          .map(StaffItemDto.fromJson)
          .toList(),
      studentCount: (json['student_count'] as num?)?.toInt() ?? 0,
      programmeCount: (json['programme_count'] as num?)?.toInt() ?? 0,
      programmes: rawProgrammes
          .whereType<Map<String, dynamic>>()
          .map(PublicProgrammeDto.fromJson)
          .toList(),
    );
  }
}

class UserFavouriteDto {
  const UserFavouriteDto({
    required this.id,
    required this.tenantId,
    required this.isActive,
    this.institution,
    this.createdAt,
  });

  final String id;
  final String tenantId;
  final bool isActive;
  final PublicMadrasaDto? institution;
  final DateTime? createdAt;

  factory UserFavouriteDto.fromJson(Map<String, dynamic> json) {
    final rawInst = json['institution'];
    return UserFavouriteDto(
      id: json['id'] as String? ?? '',
      tenantId: json['tenant_id'] as String? ?? '',
      isActive: json['is_active'] as bool? ?? true,
      institution: rawInst is Map<String, dynamic>
          ? PublicMadrasaDto.fromJson(rawInst)
          : null,
      createdAt: AppDateFormatter.parseUtc(json['created_at'] as String?),
    );
  }
}
