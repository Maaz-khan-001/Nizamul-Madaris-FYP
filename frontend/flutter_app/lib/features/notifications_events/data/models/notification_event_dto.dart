import 'package:flutter_app/core/utils/date_formatter.dart';

class AppNotificationDto {
  const AppNotificationDto({
    required this.id,
    required this.eventType,
    required this.title,
    required this.body,
    required this.data,
    required this.isCritical,
    required this.status,
    required this.createdAt,
    this.tenantId,
    this.readAt,
    this.sentAt,
  });

  final String id;
  final String? tenantId;
  final String eventType;
  final String title;
  final String body;
  final Map<String, dynamic> data;
  final bool isCritical;
  final String status;
  final DateTime createdAt;
  final DateTime? readAt;
  final DateTime? sentAt;

  bool get isRead => readAt != null;

  AppNotificationDto copyWith({DateTime? readAt}) => AppNotificationDto(
    id: id,
    tenantId: tenantId,
    eventType: eventType,
    title: title,
    body: body,
    data: data,
    isCritical: isCritical,
    status: status,
    createdAt: createdAt,
    readAt: readAt ?? this.readAt,
    sentAt: sentAt,
  );

  factory AppNotificationDto.fromJson(Map<String, dynamic> json) {
    return AppNotificationDto(
      id: json['id'] as String? ?? '',
      tenantId: json['tenant_id'] as String?,
      eventType: json['event_type'] as String? ?? 'general',
      title: json['title'] as String? ?? 'Notification',
      body: json['body'] as String? ?? '',
      data: Map<String, dynamic>.from(json['data_json'] as Map? ?? const {}),
      isCritical: json['is_critical'] as bool? ?? false,
      status: json['status'] as String? ?? 'pending',
      createdAt:
          AppDateFormatter.parseUtc(json['created_at'] as String?) ??
          DateTime.fromMillisecondsSinceEpoch(0, isUtc: true),
      readAt: AppDateFormatter.parseUtc(json['read_at'] as String?),
      sentAt: AppDateFormatter.parseUtc(json['sent_at'] as String?),
    );
  }
}

class EventEngagementDto {
  const EventEngagementDto({
    this.upvotes = 0,
    this.downvotes = 0,
    this.saves = 0,
    this.reports = 0,
  });

  final int upvotes;
  final int downvotes;
  final int saves;
  final int reports;

  factory EventEngagementDto.fromJson(Map<String, dynamic> json) {
    return EventEngagementDto(
      upvotes: json['upvote_count'] as int? ?? 0,
      downvotes: json['downvote_count'] as int? ?? 0,
      saves: json['save_count'] as int? ?? 0,
      reports: json['report_count'] as int? ?? 0,
    );
  }
}

class TenantEventDto {
  const TenantEventDto({
    required this.id,
    required this.tenantId,
    required this.title,
    required this.description,
    required this.language,
    required this.locationType,
    required this.audience,
    required this.status,
    required this.createdAt,
    required this.updatedAt,
    this.titleUr,
    this.titleEn,
    this.descriptionUr,
    this.descriptionEn,
    this.eventDate,
    this.eventTime,
    this.locationText,
    this.eventLink,
    this.targetCityId,
    this.targetCityName,
    this.pinnedUntil,
    this.publishedAt,
    this.engagement = const EventEngagementDto(),
    this.userInteractions = const [],
  });

  final String id;
  final String tenantId;
  final String title;
  final String description;
  final String language;
  final String? titleUr;
  final String? titleEn;
  final String? descriptionUr;
  final String? descriptionEn;
  final DateTime? eventDate;
  final String? eventTime;
  final String locationType;
  final String? locationText;
  final String? eventLink;
  final String? targetCityId;
  final String? targetCityName;
  final String audience;
  final String status;
  final DateTime? pinnedUntil;
  final DateTime? publishedAt;
  final DateTime createdAt;
  final DateTime updatedAt;
  final EventEngagementDto engagement;
  final List<String> userInteractions;

  bool get isPinned => pinnedUntil?.isAfter(DateTime.now()) == true;
  bool get isPublished => status == 'published';
  bool get canEdit => status != 'removed' && status != 'deleted';
  String get displayTime {
    return '';
  }

  factory TenantEventDto.fromJson(Map<String, dynamic> json) {
    final engagement = Map<String, dynamic>.from(
      json['engagement'] as Map? ?? const {},
    );
    return TenantEventDto(
      id: json['id'] as String? ?? '',
      tenantId: json['tenant_id'] as String? ?? '',
      title: json['title'] as String? ?? '',
      description: json['description'] as String? ?? '',
      language: json['language'] as String? ?? 'ur',
      titleUr: json['title_ur'] as String?,
      titleEn: json['title_en'] as String?,
      descriptionUr: json['description_ur'] as String?,
      descriptionEn: json['description_en'] as String?,
      eventDate: DateTime.tryParse(json['event_date'] as String? ?? ''),
      eventTime: json['event_time'] as String?,
      locationType: json['location_type'] as String? ?? 'not_applicable',
      locationText: json['location_text'] as String?,
      eventLink: json['event_link'] as String?,
      targetCityId: json['target_city'] as String?,
      targetCityName: json['target_city_name'] as String?,
      audience: json['audience'] as String? ?? 'open_to_all',
      status: json['status'] as String? ?? 'draft',
      pinnedUntil: AppDateFormatter.parseUtc(json['pinned_until'] as String?),
      publishedAt: AppDateFormatter.parseUtc(json['published_at'] as String?),
      createdAt:
          AppDateFormatter.parseUtc(json['created_at'] as String?) ??
          DateTime.fromMillisecondsSinceEpoch(0, isUtc: true),
      updatedAt:
          AppDateFormatter.parseUtc(json['updated_at'] as String?) ??
          DateTime.fromMillisecondsSinceEpoch(0, isUtc: true),
      engagement: EventEngagementDto.fromJson(engagement),
      userInteractions: (json['user_interaction'] as List? ?? const [])
          .map((value) => value.toString())
          .toList(),
    );
  }
}

class PlatformAnnouncementDto {
  const PlatformAnnouncementDto({
    required this.id,
    required this.title,
    required this.body,
    required this.targetAudience,
    required this.status,
    required this.createdAt,
    required this.updatedAt,
    this.sendAt,
    this.sentAt,
    this.cancelledAt,
    this.targetCityId,
    this.targetCityName,
  });

  final String id;
  final String title;
  final String body;
  final String targetAudience;
  final String status;
  final DateTime? sendAt;
  final DateTime? sentAt;
  final DateTime? cancelledAt;
  final String? targetCityId;
  final String? targetCityName;
  final DateTime createdAt;
  final DateTime updatedAt;

  factory PlatformAnnouncementDto.fromJson(Map<String, dynamic> json) {
    return PlatformAnnouncementDto(
      id: json['id'] as String? ?? '',
      title: json['title'] as String? ?? '',
      body: json['body'] as String? ?? '',
      targetAudience: json['target_audience'] as String? ?? 'all',
      status: json['status'] as String? ?? 'sent',
      sendAt: AppDateFormatter.parseUtc(json['send_at'] as String?),
      sentAt: AppDateFormatter.parseUtc(json['sent_at'] as String?),
      cancelledAt: AppDateFormatter.parseUtc(json['cancelled_at'] as String?),
      targetCityId: json['target_city'] as String?,
      targetCityName: json['target_city_name'] as String?,
      createdAt:
          AppDateFormatter.parseUtc(json['created_at'] as String?) ??
          DateTime.fromMillisecondsSinceEpoch(0, isUtc: true),
      updatedAt:
          AppDateFormatter.parseUtc(json['updated_at'] as String?) ??
          DateTime.fromMillisecondsSinceEpoch(0, isUtc: true),
    );
  }
}

class EventFeedItem {
  const EventFeedItem({
    required this.event,
    required this.institutionName,
    required this.isFavouritedInstitution,
  });

  final TenantEventDto event;
  final String institutionName;
  final bool isFavouritedInstitution;
}

class PublicEventFeedState {
  const PublicEventFeedState({required this.items, this.failedSources = 0});

  final List<EventFeedItem> items;
  final int failedSources;

  bool get isPartial => failedSources > 0;
}
