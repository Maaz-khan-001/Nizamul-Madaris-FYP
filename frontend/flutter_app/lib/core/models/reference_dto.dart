class ReferenceItemDto {
  const ReferenceItemDto({
    required this.id,
    required this.code,
    required this.name,
    this.nameUr = '',
    this.tenantId,
  });

  final String id;
  final String code;
  final String name;
  final String nameUr;
  final String? tenantId;

  String get localizedTitle {
    if (nameUr.isNotEmpty && name.isNotEmpty) {
      return '$name ($nameUr)';
    }
    return name.isNotEmpty ? name : nameUr;
  }

  factory ReferenceItemDto.fromJson(Map<String, dynamic> json) =>
      ReferenceItemDto(
        id: json['id'] as String,
        code: json['code'] as String? ?? '',
        name: json['name'] as String? ?? '',
        nameUr: json['name_ur'] as String? ?? '',
        tenantId: json['tenant_id'] as String?,
      );

  Map<String, dynamic> toJson() => {
    'id': id,
    'code': code,
    'name': name,
    'name_ur': nameUr,
    if (tenantId != null) 'tenant_id': tenantId,
  };
}

class LocationReferenceDto {
  const LocationReferenceDto({
    required this.id,
    required this.countryCode,
    required this.province,
    required this.district,
    this.city,
    required this.label,
  });

  final String id;
  final String countryCode;
  final String province;
  final String district;
  final String? city;
  final String label;

  factory LocationReferenceDto.fromJson(Map<String, dynamic> json) =>
      LocationReferenceDto(
        id: json['id'] as String,
        countryCode: json['country_code'] as String? ?? 'PK',
        province: json['province'] as String? ?? '',
        district: json['district'] as String? ?? '',
        city: json['city'] as String?,
        label: json['label'] as String? ?? '',
      );

  Map<String, dynamic> toJson() => {
    'id': id,
    'country_code': countryCode,
    'province': province,
    'district': district,
    'city': city,
    'label': label,
  };
}

class UploadedFileDto {
  const UploadedFileDto({
    required this.id,
    required this.originalFilename,
    required this.sizeBytes,
    this.downloadUrl,
    this.previewUrl,
  });

  final String id;
  final String originalFilename;
  final int sizeBytes;
  final String? downloadUrl;
  final String? previewUrl;

  factory UploadedFileDto.fromJson(Map<String, dynamic> json) =>
      UploadedFileDto(
        id: json['id'] as String,
        originalFilename: json['original_filename'] as String? ?? '',
        sizeBytes: json['size_bytes'] as int? ?? 0,
        downloadUrl: json['download_url'] as String?,
        previewUrl: json['preview_url'] as String?,
      );
}

class RegistrationDocumentRef {
  const RegistrationDocumentRef({
    required this.type,
    required this.fileId,
    this.filename,
    this.downloadUrl,
    this.previewUrl,
  });

  final String type;
  final String fileId;
  final String? filename;
  final String? downloadUrl;
  final String? previewUrl;

  Map<String, dynamic> toJson() => {'type': type, 'file_id': fileId};
}

class DarjaReferenceDto {
  const DarjaReferenceDto({
    required this.id,
    required this.code,
    required this.name,
    this.nameUr = '',
    this.displayName = '',
    required this.programmeId,
    required this.sortOrder,
    this.tenantId,
  });

  final String id;
  final String code;
  final String name;
  final String nameUr;
  final String displayName;
  final String programmeId;
  final int sortOrder;
  final String? tenantId;

  String get localizedTitle {
    final primary = displayName.isNotEmpty ? displayName : name;
    if (nameUr.isNotEmpty && primary.isNotEmpty) {
      return '$primary ($nameUr)';
    }
    return primary.isNotEmpty ? primary : nameUr;
  }

  factory DarjaReferenceDto.fromJson(Map<String, dynamic> json) =>
      DarjaReferenceDto(
        id: json['id'] as String? ?? '',
        code: json['code'] as String? ?? '',
        name:
            json['name'] as String? ?? (json['display_name'] as String? ?? ''),
        nameUr: json['name_ur'] as String? ?? '',
        displayName:
            json['display_name'] as String? ?? (json['name'] as String? ?? ''),
        programmeId: json['programme_id'] as String? ?? '',
        sortOrder: json['sort_order'] as int? ?? 0,
        tenantId: json['tenant_id'] as String?,
      );

  Map<String, dynamic> toJson() => {
    'id': id,
    'code': code,
    'name': name,
    'name_ur': nameUr,
    'display_name': displayName,
    'programme_id': programmeId,
    'sort_order': sortOrder,
    if (tenantId != null) 'tenant_id': tenantId,
  };
}
