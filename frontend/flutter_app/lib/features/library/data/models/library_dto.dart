import 'package:flutter/foundation.dart';

@immutable
class LibraryFileDto {
  const LibraryFileDto({
    required this.id,
    required this.fileId,
    required this.originalFilename,
    required this.sizeBytes,
    required this.contentType,
    this.createdAt,
  });

  final String id;
  final String fileId;
  final String originalFilename;
  final int sizeBytes;
  final String contentType;
  final DateTime? createdAt;

  factory LibraryFileDto.fromJson(Map<String, dynamic> json) {
    return LibraryFileDto(
      id: json['id'] as String? ?? '',
      fileId: json['file_id'] as String? ?? '',
      originalFilename: json['original_filename'] as String? ?? '',
      sizeBytes: (json['size_bytes'] as num?)?.toInt() ?? 0,
      contentType: json['content_type'] as String? ?? '',
      createdAt: json['created_at'] != null
          ? DateTime.tryParse(json['created_at'] as String)
          : null,
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'file_id': fileId,
    'original_filename': originalFilename,
    'size_bytes': sizeBytes,
    'content_type': contentType,
    'created_at': createdAt?.toIso8601String(),
  };

  String get formattedSize {
    if (sizeBytes < 1024) return '$sizeBytes B';
    if (sizeBytes < 1024 * 1024) {
      return '${(sizeBytes / 1024).toStringAsFixed(1)} KB';
    }
    return '${(sizeBytes / (1024 * 1024)).toStringAsFixed(1)} MB';
  }
}

@immutable
class LibraryStatsDto {
  const LibraryStatsDto({
    this.downloadCount = 0,
    this.viewCount = 0,
    this.upvoteCount = 0,
    this.downvoteCount = 0,
    this.reportCount = 0,
    this.saveCount = 0,
    this.updatedAt,
  });

  final int downloadCount;
  final int viewCount;
  final int upvoteCount;
  final int downvoteCount;
  final int reportCount;
  final int saveCount;
  final DateTime? updatedAt;

  factory LibraryStatsDto.fromJson(Map<String, dynamic> json) {
    return LibraryStatsDto(
      downloadCount: (json['download_count'] as num?)?.toInt() ?? 0,
      viewCount: (json['view_count'] as num?)?.toInt() ?? 0,
      upvoteCount: (json['upvote_count'] as num?)?.toInt() ?? 0,
      downvoteCount: (json['downvote_count'] as num?)?.toInt() ?? 0,
      reportCount: (json['report_count'] as num?)?.toInt() ?? 0,
      saveCount: (json['save_count'] as num?)?.toInt() ?? 0,
      updatedAt: json['updated_at'] != null
          ? DateTime.tryParse(json['updated_at'] as String)
          : null,
    );
  }

  Map<String, dynamic> toJson() => {
    'download_count': downloadCount,
    'view_count': viewCount,
    'upvote_count': upvoteCount,
    'downvote_count': downvoteCount,
    'report_count': reportCount,
    'save_count': saveCount,
    'updated_at': updatedAt?.toIso8601String(),
  };

  int get netScore => upvoteCount - downvoteCount;
}

@immutable
class UserInteractionDto {
  const UserInteractionDto({
    this.isUpvoted = false,
    this.isDownvoted = false,
    this.isSaved = false,
    this.isMuted = false,
    this.isReported = false,
  });

  final bool isUpvoted;
  final bool isDownvoted;
  final bool isSaved;
  final bool isMuted;
  final bool isReported;

  factory UserInteractionDto.fromJson(Map<String, dynamic> json) {
    return UserInteractionDto(
      isUpvoted: json['is_upvoted'] as bool? ?? false,
      isDownvoted: json['is_downvoted'] as bool? ?? false,
      isSaved: json['is_saved'] as bool? ?? false,
      isMuted: json['is_muted'] as bool? ?? false,
      isReported: json['is_reported'] as bool? ?? false,
    );
  }

  UserInteractionDto copyWith({
    bool? isUpvoted,
    bool? isDownvoted,
    bool? isSaved,
    bool? isMuted,
    bool? isReported,
  }) {
    return UserInteractionDto(
      isUpvoted: isUpvoted ?? this.isUpvoted,
      isDownvoted: isDownvoted ?? this.isDownvoted,
      isSaved: isSaved ?? this.isSaved,
      isMuted: isMuted ?? this.isMuted,
      isReported: isReported ?? this.isReported,
    );
  }
}

@immutable
class LibraryDocumentDto {
  const LibraryDocumentDto({
    required this.id,
    this.tenantId,
    this.uploaderUserId,
    this.uploaderName,
    required this.title,
    this.titleUr,
    this.titleEn,
    this.authorSource,
    required this.category,
    this.subject,
    this.description,
    this.descriptionUr,
    this.descriptionEn,
    this.language = 'ur',
    this.status = 'published',
    this.publishedAt,
    this.createdAt,
    this.updatedAt,
    this.stats = const LibraryStatsDto(),
    this.files = const [],
    this.userInteraction = const UserInteractionDto(),
  });

  final String id;
  final String? tenantId;
  final String? uploaderUserId;
  final String? uploaderName;
  final String title;
  final String? titleUr;
  final String? titleEn;
  final String? authorSource;
  final String category;
  final String? subject;
  final String? description;
  final String? descriptionUr;
  final String? descriptionEn;
  final String language;
  final String status;
  final DateTime? publishedAt;
  final DateTime? createdAt;
  final DateTime? updatedAt;
  final LibraryStatsDto stats;
  final List<LibraryFileDto> files;
  final UserInteractionDto userInteraction;

  factory LibraryDocumentDto.fromJson(Map<String, dynamic> json) {
    return LibraryDocumentDto(
      id: json['id'] as String? ?? '',
      tenantId: json['tenant_id'] as String?,
      uploaderUserId: json['uploader_user_id'] as String?,
      uploaderName: json['uploader_name'] as String?,
      title: json['title'] as String? ?? '',
      titleUr: json['title_ur'] as String?,
      titleEn: json['title_en'] as String?,
      authorSource: json['author_source'] as String?,
      category: json['category'] as String? ?? 'pdf_book',
      subject: json['subject'] as String?,
      description: json['description'] as String?,
      descriptionUr: json['description_ur'] as String?,
      descriptionEn: json['description_en'] as String?,
      language: json['language'] as String? ?? 'ur',
      status: json['status'] as String? ?? 'published',
      publishedAt: json['published_at'] != null
          ? DateTime.tryParse(json['published_at'] as String)
          : null,
      createdAt: json['created_at'] != null
          ? DateTime.tryParse(json['created_at'] as String)
          : null,
      updatedAt: json['updated_at'] != null
          ? DateTime.tryParse(json['updated_at'] as String)
          : null,
      stats: json['stats'] is Map<String, dynamic>
          ? LibraryStatsDto.fromJson(json['stats'] as Map<String, dynamic>)
          : const LibraryStatsDto(),
      files:
          (json['files'] as List<dynamic>?)
              ?.whereType<Map<String, dynamic>>()
              .map(LibraryFileDto.fromJson)
              .toList() ??
          const [],
      userInteraction: json['user_interaction'] is Map<String, dynamic>
          ? UserInteractionDto.fromJson(
              json['user_interaction'] as Map<String, dynamic>,
            )
          : const UserInteractionDto(),
    );
  }

  LibraryDocumentDto copyWith({
    LibraryStatsDto? stats,
    UserInteractionDto? userInteraction,
    String? status,
  }) {
    return LibraryDocumentDto(
      id: id,
      tenantId: tenantId,
      uploaderUserId: uploaderUserId,
      uploaderName: uploaderName,
      title: title,
      titleUr: titleUr,
      titleEn: titleEn,
      authorSource: authorSource,
      category: category,
      subject: subject,
      description: description,
      descriptionUr: descriptionUr,
      descriptionEn: descriptionEn,
      language: language,
      status: status ?? this.status,
      publishedAt: publishedAt,
      createdAt: createdAt,
      updatedAt: updatedAt,
      stats: stats ?? this.stats,
      files: files,
      userInteraction: userInteraction ?? this.userInteraction,
    );
  }

  String get displayTitle =>
      (titleUr != null && titleUr!.isNotEmpty) ? titleUr! : title;

  String get categoryLabel {
    return '';
  }

  String get categoryShortLabel {
    return '';
  }
}
