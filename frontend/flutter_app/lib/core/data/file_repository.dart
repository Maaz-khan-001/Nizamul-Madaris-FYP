import '../constants/api_endpoints.dart';
import '../network/api_client.dart';

class FileAccessRepository {
  const FileAccessRepository({required this.api});

  final ApiClient api;

  Future<FileAccessDto> fetchFile(String fileId) async {
    final res = await api.get<FileAccessDto>(
      ApiEndpoints.fileDetail(fileId),
      fromData: (d) => FileAccessDto.fromJson(d as Map<String, dynamic>),
    );
    return res.data!;
  }
}

class FileAccessDto {
  const FileAccessDto({
    required this.id,
    required this.originalFilename,
    required this.contentType,
    required this.sizeBytes,
    required this.status,
    required this.scanStatus,
    required this.visibility,
    required this.downloadUrl,
    required this.previewUrl,
  });

  final String id;
  final String originalFilename;
  final String contentType;
  final int sizeBytes;
  final String status;
  final String scanStatus;
  final String visibility;
  final String downloadUrl;
  final String previewUrl;

  factory FileAccessDto.fromJson(Map<String, dynamic> json) => FileAccessDto(
    id: json['id'] as String? ?? '',
    originalFilename: json['original_filename'] as String? ?? 'Document',
    contentType: json['content_type'] as String? ?? '',
    sizeBytes: json['size_bytes'] as int? ?? 0,
    status: json['status'] as String? ?? '',
    scanStatus: json['scan_status'] as String? ?? '',
    visibility: json['visibility'] as String? ?? '',
    downloadUrl: json['download_url'] as String? ?? '',
    previewUrl:
        json['preview_url'] as String? ?? json['download_url'] as String? ?? '',
  );

  String get sizeLabel {
    if (sizeBytes <= 0) return 'Unknown size';
    if (sizeBytes < 1024) return '$sizeBytes B';
    final kb = sizeBytes / 1024;
    if (kb < 1024) return '${kb.toStringAsFixed(1)} KB';
    return '${(kb / 1024).toStringAsFixed(1)} MB';
  }
}
