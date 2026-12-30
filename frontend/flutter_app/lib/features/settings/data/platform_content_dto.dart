class PlatformAboutDto {
  const PlatformAboutDto({
    required this.appName,
    required this.appNameUr,
    required this.tagline,
    required this.taglineUr,
    required this.version,
    required this.badge,
    required this.purposeTitle,
    required this.purposeTitleUr,
    required this.purposeDescription,
    required this.purposeDescriptionUr,
    required this.features,
    required this.trustPillars,
    required this.copyright,
    required this.copyrightUr,
  });

  final String appName;
  final String appNameUr;
  final String tagline;
  final String taglineUr;
  final String version;
  final String badge;
  final String purposeTitle;
  final String purposeTitleUr;
  final String purposeDescription;
  final String purposeDescriptionUr;
  final List<PlatformFeatureItem> features;
  final List<PlatformTrustPillarItem> trustPillars;
  final String copyright;
  final String copyrightUr;

  factory PlatformAboutDto.fromJson(Map<String, dynamic> json) {
    final purpose = json['purpose'] as Map<String, dynamic>? ?? {};
    return PlatformAboutDto(
      appName: json['app_name'] as String? ?? 'Nizam ul Madaris',
      appNameUr: json['app_name_ur'] as String? ?? 'نظام المدارس',
      tagline: json['tagline'] as String? ?? '',
      taglineUr: json['tagline_ur'] as String? ?? '',
      version: json['version'] as String? ?? '0.1.0',
      badge: json['badge'] as String? ?? 'Development version 0.1.0',
      purposeTitle: purpose['title'] as String? ?? '',
      purposeTitleUr: purpose['title_ur'] as String? ?? '',
      purposeDescription: purpose['description'] as String? ?? '',
      purposeDescriptionUr: purpose['description_ur'] as String? ?? '',
      features: (json['features'] as List<dynamic>? ?? [])
          .map((f) => PlatformFeatureItem.fromJson(f as Map<String, dynamic>))
          .toList(),
      trustPillars: (json['trust_pillars'] as List<dynamic>? ?? [])
          .map(
            (p) => PlatformTrustPillarItem.fromJson(p as Map<String, dynamic>),
          )
          .toList(),
      copyright: json['copyright'] as String? ?? '',
      copyrightUr: json['copyright_ur'] as String? ?? '',
    );
  }
}

class PlatformFeatureItem {
  const PlatformFeatureItem({
    required this.icon,
    required this.title,
    required this.titleUr,
    required this.description,
  });

  final String icon;
  final String title;
  final String titleUr;
  final String description;

  factory PlatformFeatureItem.fromJson(Map<String, dynamic> json) {
    return PlatformFeatureItem(
      icon: json['icon'] as String? ?? '▥',
      title: json['title'] as String? ?? '',
      titleUr: json['title_ur'] as String? ?? '',
      description: json['description'] as String? ?? '',
    );
  }
}

class PlatformTrustPillarItem {
  const PlatformTrustPillarItem({
    required this.label,
    required this.labelUr,
    required this.value,
  });

  final String label;
  final String labelUr;
  final String value;

  factory PlatformTrustPillarItem.fromJson(Map<String, dynamic> json) {
    return PlatformTrustPillarItem(
      label: json['label'] as String? ?? '',
      labelUr: json['label_ur'] as String? ?? '',
      value: json['value'] as String? ?? '',
    );
  }
}

class PolicyDocumentDto {
  const PolicyDocumentDto({
    required this.title,
    required this.titleUr,
    required this.effectiveDate,
    this.lastUpdated,
    required this.version,
    required this.notice,
    required this.noticeUr,
    required this.sections,
  });

  final String title;
  final String titleUr;
  final String effectiveDate;
  final String? lastUpdated;
  final String version;
  final String notice;
  final String noticeUr;
  final List<PolicySectionItem> sections;

  factory PolicyDocumentDto.fromJson(Map<String, dynamic> json) {
    return PolicyDocumentDto(
      title: json['title'] as String? ?? '',
      titleUr: json['title_ur'] as String? ?? '',
      effectiveDate: json['effective_date'] as String? ?? '01 July 2026',
      lastUpdated: json['last_updated'] as String?,
      version: json['version'] as String? ?? '1.0',
      notice: json['notice'] as String? ?? '',
      noticeUr: json['notice_ur'] as String? ?? '',
      sections: (json['sections'] as List<dynamic>? ?? [])
          .map((s) => PolicySectionItem.fromJson(s as Map<String, dynamic>))
          .toList(),
    );
  }
}

class PolicySectionItem {
  const PolicySectionItem({
    required this.id,
    required this.number,
    required this.title,
    required this.titleUr,
    required this.content,
    required this.bullets,
  });

  final String id;
  final String number;
  final String title;
  final String titleUr;
  final String content;
  final List<String> bullets;

  factory PolicySectionItem.fromJson(Map<String, dynamic> json) {
    return PolicySectionItem(
      id: json['id'] as String? ?? '',
      number: json['number'] as String? ?? '',
      title: json['title'] as String? ?? '',
      titleUr: json['title_ur'] as String? ?? '',
      content: json['content'] as String? ?? '',
      bullets: (json['bullets'] as List<dynamic>? ?? [])
          .map((b) => b.toString())
          .toList(),
    );
  }
}

class FaqCategoryItem {
  const FaqCategoryItem({
    required this.id,
    required this.name,
    required this.nameUr,
    required this.description,
    required this.icon,
  });

  final String id;
  final String name;
  final String nameUr;
  final String description;
  final String icon;

  factory FaqCategoryItem.fromJson(Map<String, dynamic> json) {
    return FaqCategoryItem(
      id: json['id'] as String? ?? '',
      name: json['name'] as String? ?? '',
      nameUr: json['name_ur'] as String? ?? '',
      description: json['description'] as String? ?? '',
      icon: json['icon'] as String? ?? '?',
    );
  }
}

class FaqItemDto {
  const FaqItemDto({
    required this.id,
    required this.category,
    required this.question,
    required this.questionUr,
    required this.answer,
    required this.answerUr,
  });

  final String id;
  final String category;
  final String question;
  final String questionUr;
  final String answer;
  final String answerUr;

  factory FaqItemDto.fromJson(Map<String, dynamic> json) {
    return FaqItemDto(
      id: json['id'] as String? ?? '',
      category: json['category'] as String? ?? '',
      question: json['question'] as String? ?? '',
      questionUr: json['question_ur'] as String? ?? '',
      answer: json['answer'] as String? ?? '',
      answerUr: json['answer_ur'] as String? ?? '',
    );
  }
}

class FaqResponseDto {
  const FaqResponseDto({
    required this.categories,
    required this.items,
    required this.total,
  });

  final List<FaqCategoryItem> categories;
  final List<FaqItemDto> items;
  final int total;

  factory FaqResponseDto.fromJson(Map<String, dynamic> json) {
    return FaqResponseDto(
      categories: (json['categories'] as List<dynamic>? ?? [])
          .map((c) => FaqCategoryItem.fromJson(c as Map<String, dynamic>))
          .toList(),
      items: (json['items'] as List<dynamic>? ?? [])
          .map((i) => FaqItemDto.fromJson(i as Map<String, dynamic>))
          .toList(),
      total: json['total'] as int? ?? 0,
    );
  }
}
