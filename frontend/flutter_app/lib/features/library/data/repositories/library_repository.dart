import '../../../../core/network/api_client.dart';
import '../models/library_dto.dart';

class LibraryRepository {
  final ApiClient api;

  LibraryRepository({required this.api});

  Future<({List<LibraryDocumentDto> items, int totalCount, int totalPages})>
  fetchDocuments({
    String? search,
    String? category,
    String? language,
    String? topic,
    String? subject,
    String? orderBy,
    int page = 1,
    int pageSize = 20,
  }) async {
    throw UnimplementedError();
  }

  Future<List<LibraryDocumentDto>> fetchMyUploads({
    int page = 1,
    int pageSize = 50,
  }) async {
    return [];
  }

  Future<List<LibraryDocumentDto>> fetchSavedDocuments({
    String? category,
    String? q,
    int page = 1,
    int pageSize = 50,
  }) async {
    return [];
  }

  Future<LibraryDocumentDto> fetchDocumentDetail(String documentId) async {
    final response = await api.get<Map<String, dynamic>>(
      '/api/v1/library/$documentId/',
      fromData: (d) => d as Map<String, dynamic>,
    );
    return LibraryDocumentDto.fromJson(response.data!);
  }

  Future<Map<String, dynamic>> downloadDocument(String documentId) async {
    final response = await api.get<Map<String, dynamic>>(
      '/api/v1/library/$documentId/download/',
      fromData: (d) => d as Map<String, dynamic>,
    );
    return response.data ?? {};
  }

  Future<Map<String, dynamic>> interactWithDocument(
    String documentId, {
    required String interactionType,
    String? reason,
  }) async {
    return {};
  }

  Future<void> removeInteraction(
    String documentId, {
    required String interactionType,
  }) async {
    await api.delete(
      '/api/v1/library/$documentId/interactions/$interactionType/',
    );
  }

  Future<LibraryDocumentDto> voteDocument(String documentId, int vote) async {
    return LibraryDocumentDto.fromJson(const <String, dynamic>{});
  }

  Future<LibraryDocumentDto> toggleSaveDocument(
    String documentId,
    bool save,
  ) async {
    return LibraryDocumentDto.fromJson(const <String, dynamic>{});
  }

  Future<String> downloadFile(
    String documentId,
    String fileId, {
    bool preview = false,
  }) async {
    return '';
  }

  Future<LibraryDocumentDto> uploadDocument({
    required String title,
    String? titleUr,
    String? titleEn,
    String? authorSource,
    required String category,
    String? subject,
    String? description,
    String? descriptionUr,
    String? descriptionEn,
    String language = 'ur',
    required bool complianceAcknowledged,
    String? fileId,
    String? localFilePath,
    List<int>? fileBytes,
    String? originalFilename,
  }) async {
    return LibraryDocumentDto.fromJson(const <String, dynamic>{});
  }

  Future<LibraryDocumentDto> updateDocument(
    String documentId,
    Map<String, dynamic> payload,
  ) async {
    return LibraryDocumentDto.fromJson(const <String, dynamic>{});
  }

  Future<void> deleteDocument(String documentId) async {
    await api.delete('/api/v1/library/$documentId/');
  }
}
