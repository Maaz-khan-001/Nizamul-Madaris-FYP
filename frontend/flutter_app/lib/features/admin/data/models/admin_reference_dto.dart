import 'package:flutter/foundation.dart';

@immutable
class AdminReferenceItemDto {
  const AdminReferenceItemDto({
    required this.id,
    required this.refType,
    required this.code,
    required this.name,
    this.nameUr,
    this.displayName,
    this.label,
    this.active = true,
    this.sortOrder,
    this.minPercentage,
    this.maxPercentage,
    this.countryCode,
    this.province,
    this.district,
    this.city,
    this.family,
    this.programmeId,
    this.versionNumber,
    this.effectiveFrom,
    this.effectiveTo,
    this.createdAt,
    this.description,
  });

  factory AdminReferenceItemDto.fromJson(
    String refType,
    Map<String, dynamic> json,
  ) {
    return AdminReferenceItemDto(
      id: json['id']?.toString() ?? '',
      refType: refType,
      code: json['code'] as String? ?? '',
      name:
          json['name'] as String? ??
          json['display_name'] as String? ??
          json['label'] as String? ??
          '',
      nameUr: json['name_ur'] as String?,
      displayName: json['display_name'] as String?,
      label: json['label'] as String?,
      active: json['active'] as bool? ?? json['is_active'] as bool? ?? true,
      sortOrder: (json['sort_order'] as num?)?.toInt(),
      minPercentage: (json['min_percentage'] as num?)?.toDouble(),
      maxPercentage: (json['max_percentage'] as num?)?.toDouble(),
      countryCode: json['country_code'] as String?,
      province: json['province'] as String?,
      district: json['district'] as String?,
      city: json['city'] as String?,
      family: json['family'] as String?,
      programmeId: json['programme_id']?.toString(),
      versionNumber: (json['version_number'] as num?)?.toInt(),
      effectiveFrom: json['effective_from'] as String?,
      effectiveTo: json['effective_to'] as String?,
      createdAt: json['created_at'] != null
          ? DateTime.tryParse(json['created_at'] as String)
          : null,
      description: json['description'] as String?,
    );
  }

  final String id;
  final String refType;
  final String code;
  final String name;
  final String? nameUr;
  final String? displayName;
  final String? label;
  final bool active;
  final int? sortOrder;
  final double? minPercentage;
  final double? maxPercentage;
  final String? countryCode;
  final String? province;
  final String? district;
  final String? city;
  final String? family;
  final String? programmeId;
  final int? versionNumber;
  final String? effectiveFrom;
  final String? effectiveTo;
  final DateTime? createdAt;
  final String? description;

  String get title {
    if (displayName != null && displayName!.isNotEmpty) return displayName!;
    if (label != null && label!.isNotEmpty) return label!;
    if (name.isNotEmpty) return name;
    return code;
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'code': code,
    'name': name,
    if (nameUr != null) 'name_ur': nameUr,
    if (displayName != null) 'display_name': displayName,
    if (label != null) 'label': label,
    'active': active,
    if (sortOrder != null) 'sort_order': sortOrder,
    if (minPercentage != null) 'min_percentage': minPercentage,
    if (maxPercentage != null) 'max_percentage': maxPercentage,
    if (countryCode != null) 'country_code': countryCode,
    if (province != null) 'province': province,
    if (district != null) 'district': district,
    if (city != null) 'city': city,
    if (family != null) 'family': family,
    if (programmeId != null) 'programme_id': programmeId,
    if (versionNumber != null) 'version_number': versionNumber,
    if (effectiveFrom != null) 'effective_from': effectiveFrom,
    if (effectiveTo != null) 'effective_to': effectiveTo,
    if (description != null) 'description': description,
  };
}

enum ReferenceCategoryType {
  madrasaCategories(
    slug: 'madrasa-categories',
    title: 'Madrasa Categories',
    urduTitle: 'مدارس کی اقسام',
    description:
        'Institution operational categories (e.g. Jamia, Dar-ul-Uloom).',
  ),
  darjaLevels(
    slug: 'darja-levels',
    title: 'Darja Levels (Dars-e-Nizami)',
    urduTitle: 'درجات درس نظامی',
    description: 'Standard academic levels from Aidadia to Daura-e-Hadith.',
  ),
  gradeBands(
    slug: 'grade-bands',
    title: 'Grade Band Thresholds',
    urduTitle: 'گریڈ کے بینڈز اور حدود',
    description: 'Passing percentages and Mumtaz/Jayyid thresholds.',
  ),
  maslak(
    slug: 'maslak',
    title: 'Maslak Values',
    urduTitle: 'مسالک و نظریات',
    description: 'Recognized theological traditions for Madrasa registration.',
  ),
  locations(
    slug: 'locations',
    title: 'Cities & Districts',
    urduTitle: 'اضلاع اور شہر',
    description:
        'Geographic reference points for Pakistan and overseas branches.',
  ),
  subjects(
    slug: 'subjects',
    title: 'Subject Lists',
    urduTitle: 'مضامین کی فہرست',
    description: 'Core and elective canonical curriculum subjects.',
  ),
  programmes(
    slug: 'programmes',
    title: 'Programmes & Types',
    urduTitle: 'پروگرامز اور کیٹیگریز',
    description:
        'Academic and vocational programmes offered across the platform.',
  );

  const ReferenceCategoryType({
    required this.slug,
    required this.title,
    required this.urduTitle,
    required this.description,
  });

  final String slug;
  final String title;
  final String urduTitle;
  final String description;
}
