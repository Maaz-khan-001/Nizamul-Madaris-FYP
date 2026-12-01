import '../../../../core/enums/app_enums.dart';
import '../../../../core/utils/date_formatter.dart';

class MadrasaProfileDto {
  const MadrasaProfileDto({
    required this.id,
    required this.tenantId,
    required this.institutionType,
    this.schoolFeeEnabled = false,
    required this.tenantStatus,
    required this.publicName,
    this.publicNameUr = '',
    required this.visibilityStatus,
    required this.identityVerified,
    required this.availabilityOpen,
    this.foundingYear,
    this.fullAddress = '',
    this.location,
    this.maslakCode,
    this.maslakName,
    this.headName = '',
    this.headPhone = '',
    this.boardAffiliation = '',
    this.contactPhone = '',
    this.contactWhatsapp = '',
    this.contactEmail = '',
    this.description = '',
    this.descriptionUr = '',
    this.admissionCardDetails = '',
    this.logoUrl,
    this.logoFileId,
    this.identityVerifiedAt,
    this.categories = const [],
    this.registrationDocuments = const [],
    this.galleryPhotos = const [],
    this.createdAt,
    this.updatedAt,
  });

  final String id;
  final String tenantId;
  final InstitutionType institutionType;
  final bool schoolFeeEnabled;
  final TenantStatus tenantStatus;
  final String publicName;
  final String publicNameUr;
  final ProfileVisibility visibilityStatus;
  final bool identityVerified;
  final bool availabilityOpen;
  final int? foundingYear;
  final String fullAddress;
  final LocationDto? location;
  final String? maslakCode;
  final String? maslakName;
  final String headName;
  final String headPhone;
  final String boardAffiliation;
  final String contactPhone;
  final String contactWhatsapp;
  final String contactEmail;
  final String description;
  final String descriptionUr;
  final String admissionCardDetails;
  final String? logoUrl;
  final String? logoFileId;
  final DateTime? identityVerifiedAt;
  final List<CategoryDto> categories;
  final List<ProfileDocumentDto> registrationDocuments;
  final List<ProfileDocumentDto> galleryPhotos;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  bool get isHybrid => institutionType == InstitutionType.hybrid;
  bool get isListed => visibilityStatus == ProfileVisibility.listed;
  bool get isTenantWriteLocked => tenantStatus.isWriteLocked;

  factory MadrasaProfileDto.fromJson(Map<String, dynamic> json) {
    return MadrasaProfileDto(
      id: json['id'] as String,
      tenantId: json['tenant_id'] as String,
      institutionType: InstitutionType.fromString(
        json['institution_type'] as String,
      ),
      schoolFeeEnabled: json['school_fee_enabled'] as bool? ?? false,
      tenantStatus: TenantStatus.fromString(
        json['tenant_status'] as String? ?? 'active',
      ),
      publicName: json['public_name'] as String? ?? '',
      publicNameUr: json['public_name_ur'] as String? ?? '',
      visibilityStatus: ProfileVisibility.fromString(
        json['visibility_status'] as String? ?? 'unlisted',
      ),
      identityVerified: json['identity_verified'] as bool? ?? false,
      availabilityOpen: json['availability_open'] as bool? ?? true,
      foundingYear: json['founding_year'] as int?,
      fullAddress: json['full_address'] as String? ?? '',
      location: json['location'] != null
          ? LocationDto.fromJson(json['location'] as Map<String, dynamic>)
          : null,
      maslakCode: json['maslak_code'] as String?,
      maslakName: json['maslak_name'] as String?,
      headName: json['head_name'] as String? ?? '',
      headPhone: json['head_phone'] as String? ?? '',
      boardAffiliation: json['board_affiliation'] as String? ?? '',
      contactPhone: json['contact_phone'] as String? ?? '',
      contactWhatsapp: json['contact_whatsapp'] as String? ?? '',
      contactEmail: json['contact_email'] as String? ?? '',
      description: json['description'] as String? ?? '',
      descriptionUr: json['description_ur'] as String? ?? '',
      admissionCardDetails: json['admission_card_details'] as String? ?? '',
      logoUrl: json['logo_url'] as String?,
      logoFileId: json['logo_file_id'] as String?,
      identityVerifiedAt: AppDateFormatter.parseUtc(
        json['identity_verified_at'] as String?,
      ),
      categories: (json['categories'] as List? ?? [])
          .map((e) => CategoryDto.fromJson(e as Map<String, dynamic>))
          .toList(),
      registrationDocuments: (json['registration_documents'] as List? ?? [])
          .map((e) => ProfileDocumentDto.fromJson(e as Map<String, dynamic>))
          .toList(),
      galleryPhotos: (json['gallery_photos'] as List? ?? [])
          .map((e) => ProfileDocumentDto.fromJson(e as Map<String, dynamic>))
          .toList(),
      createdAt: AppDateFormatter.parseUtc(json['created_at'] as String?),
      updatedAt: AppDateFormatter.parseUtc(json['updated_at'] as String?),
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'tenant_id': tenantId,
    'institution_type': institutionType.value,
    'school_fee_enabled': schoolFeeEnabled,
    'tenant_status': tenantStatus.value,
    'public_name': publicName,
    'public_name_ur': publicNameUr,
    'visibility_status': visibilityStatus.value,
    'identity_verified': identityVerified,
    'availability_open': availabilityOpen,
    'founding_year': foundingYear,
    'full_address': fullAddress,
    'location': location?.toJson(),
    'maslak_code': maslakCode,
    'maslak_name': maslakName,
    'head_name': headName,
    'head_phone': headPhone,
    'board_affiliation': boardAffiliation,
    'contact_phone': contactPhone,
    'contact_whatsapp': contactWhatsapp,
    'contact_email': contactEmail,
    'description': description,
    'description_ur': descriptionUr,
    'admission_card_details': admissionCardDetails,
    'logo_url': logoUrl,
    'logo_file_id': logoFileId,
    'identity_verified_at': identityVerifiedAt?.toUtc().toIso8601String(),
    'categories': categories.map((item) => item.toJson()).toList(),
    'registration_documents': registrationDocuments
        .map((item) => item.toJson())
        .toList(),
    'gallery_photos': galleryPhotos.map((item) => item.toJson()).toList(),
    'created_at': createdAt?.toUtc().toIso8601String(),
    'updated_at': updatedAt?.toUtc().toIso8601String(),
  };
}

class LocationDto {
  const LocationDto({
    required this.id,
    required this.province,
    required this.district,
    required this.city,
    this.countryCode = 'PK',
  });

  final String id;
  final String province;
  final String district;
  final String city;
  final String countryCode;

  factory LocationDto.fromJson(Map<String, dynamic> json) => LocationDto(
    id: json['id'] as String,
    province: json['province'] as String? ?? '',
    district: json['district'] as String? ?? '',
    city: json['city'] as String? ?? '',
    countryCode: json['country_code'] as String? ?? 'PK',
  );

  Map<String, dynamic> toJson() => {
    'id': id,
    'province': province,
    'district': district,
    'city': city,
    'country_code': countryCode,
  };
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

  factory CategoryDto.fromJson(Map<String, dynamic> json) => CategoryDto(
    id: json['id'] as String,
    code: json['code'] as String? ?? '',
    name: json['name'] as String? ?? '',
    nameUr: json['name_ur'] as String? ?? '',
  );

  Map<String, dynamic> toJson() => {
    'id': id,
    'code': code,
    'name': name,
    'name_ur': nameUr,
  };
}

class SyllabusDocumentDto {
  const SyllabusDocumentDto({
    required this.id,
    required this.trackType,
    required this.title,
    required this.status,
    this.academicYear = '',
    this.originalFilename,
    this.downloadUrl,
    this.fileSizeBytes,
    this.createdAt,
  });

  final String id;
  final String trackType;
  final String title;
  final String status;
  final String academicYear;
  final String? originalFilename;
  final String? downloadUrl;
  final int? fileSizeBytes;
  final DateTime? createdAt;

  String get track => trackType;

  factory SyllabusDocumentDto.fromJson(Map<String, dynamic> json) {
    return SyllabusDocumentDto(
      id: json['id'] as String? ?? '',
      trackType: json['track_type'] as String? ?? 'madrasa',
      title: json['title'] as String? ?? '',
      status: json['status'] as String? ?? 'active',
      academicYear: json['academic_year'] as String? ?? '',
      originalFilename:
          json['original_filename'] as String? ?? json['file_name'] as String?,
      downloadUrl:
          json['download_url'] as String? ?? json['file_url'] as String?,
      fileSizeBytes:
          (json['file_size_bytes'] as num?)?.toInt() ??
          (json['file_size'] as num?)?.toInt(),
      createdAt: AppDateFormatter.parseUtc(json['created_at'] as String?),
    );
  }
}

class ProfileDocumentDto {
  const ProfileDocumentDto({
    required this.id,
    required this.originalFilename,
    required this.sizeBytes,
    this.contentType = '',
    this.createdAt,
    this.downloadUrl,
  });

  final String id;
  final String originalFilename;
  final int sizeBytes;
  final String contentType;
  final DateTime? createdAt;
  final String? downloadUrl;

  factory ProfileDocumentDto.fromJson(Map<String, dynamic> json) {
    return ProfileDocumentDto(
      id: json['id'] as String,
      originalFilename: json['original_filename'] as String? ?? 'Document',
      sizeBytes: json['size_bytes'] as int? ?? 0,
      contentType: json['content_type'] as String? ?? '',
      createdAt: AppDateFormatter.parseUtc(json['created_at'] as String?),
      downloadUrl: json['download_url'] as String?,
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'original_filename': originalFilename,
    'size_bytes': sizeBytes,
    'content_type': contentType,
    'created_at': createdAt?.toUtc().toIso8601String(),
    'download_url': downloadUrl,
  };
}

class MadrasaProfileUpdateRequest {
  const MadrasaProfileUpdateRequest({
    this.contactPhone,
    this.contactWhatsapp,
    this.contactEmail,
    this.description,
    this.descriptionUr,
    this.admissionCardDetails,
    this.availabilityOpen,
    this.publicName,
    this.publicNameUr,
    this.foundingYear,
    this.fullAddress,
    this.locationId,
    this.maslakId,
    this.boardAffiliation,
    this.headName,
    this.headPhone,
    this.institutionType,
    this.schoolFeeEnabled,
    this.categoryIds,
    this.documentIds,
    this.galleryPhotoIds,
    this.logoFileId,
  });

  final String? contactPhone;
  final String? contactWhatsapp;
  final String? contactEmail;
  final String? description;
  final String? descriptionUr;
  final String? admissionCardDetails;
  final bool? availabilityOpen;
  final List<String>? categoryIds;
  final List<String>? documentIds;
  final List<String>? galleryPhotoIds;
  final String? logoFileId;

  final String? publicName;
  final String? publicNameUr;
  final int? foundingYear;
  final String? fullAddress;
  final String? locationId;
  final String? maslakId;
  final String? boardAffiliation;
  final String? headName;
  final String? headPhone;
  final InstitutionType? institutionType;
  final bool? schoolFeeEnabled;

  Map<String, dynamic> toJson() {
    final m = <String, dynamic>{};
    if (contactPhone != null) m['contact_phone'] = contactPhone;
    if (contactWhatsapp != null) m['contact_whatsapp'] = contactWhatsapp;
    if (contactEmail != null) m['contact_email'] = contactEmail;
    if (description != null) m['description'] = description;
    if (descriptionUr != null) m['description_ur'] = descriptionUr;
    if (admissionCardDetails != null) {
      m['admission_card_details'] = admissionCardDetails;
    }
    if (availabilityOpen != null) m['availability_open'] = availabilityOpen;
    if (categoryIds != null) m['category_ids'] = categoryIds;
    if (documentIds != null) m['document_ids'] = documentIds;
    if (galleryPhotoIds != null) m['gallery_photo_ids'] = galleryPhotoIds;
    if (logoFileId != null) m['logo_file_id'] = logoFileId;
    if (publicName != null) m['public_name'] = publicName;
    if (publicNameUr != null) m['public_name_ur'] = publicNameUr;
    if (foundingYear != null) m['founding_year'] = foundingYear;
    if (fullAddress != null) m['full_address'] = fullAddress;
    if (locationId != null) m['location_id'] = locationId;
    if (maslakId != null) m['maslak_id'] = maslakId;
    if (boardAffiliation != null) m['board_affiliation'] = boardAffiliation;
    if (headName != null) m['head_name'] = headName;
    if (headPhone != null) m['head_phone'] = headPhone;
    if (institutionType != null) m['institution_type'] = institutionType!.value;
    if (schoolFeeEnabled != null) m['school_fee_enabled'] = schoolFeeEnabled;
    return m;
  }
}

class ProfileUpdateResult {
  const ProfileUpdateResult({required this.profile});

  final MadrasaProfileDto profile;
}
