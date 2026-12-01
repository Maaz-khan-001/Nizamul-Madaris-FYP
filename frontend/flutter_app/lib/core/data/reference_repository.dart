import 'package:dio/dio.dart';
import 'package:file_picker/file_picker.dart';

import '../constants/api_endpoints.dart';
import '../models/reference_dto.dart';
import '../network/api_client.dart';
import '../storage/secure_storage.dart';

class ReferenceRepository {
  const ReferenceRepository({required this.api, this.storage});

  final ApiClient api;
  final AppSecureStorage? storage;

  Future<List<ReferenceItemDto>> fetchMaslak() => _fetchItems('maslak');

  Future<List<ReferenceItemDto>> fetchCategories() =>
      _fetchItems('madrasa-categories');

  Future<List<ReferenceItemDto>> fetchSubjects() async =>
      _tenantOwned(await _fetchItems('subjects'));

  Future<List<ReferenceItemDto>> fetchProgrammes() => _fetchItems('programmes');

  Future<List<ReferenceItemDto>> fetchProgrammeTypes() =>
      _fetchItems('programme-types');

  Future<List<ReferenceItemDto>> fetchBoards() => _fetchItems('boards');

  Future<List<DarjaReferenceDto>> fetchDarjaLevels() async {
    return [];
  }

  Future<List<LocationReferenceDto>> fetchLocations() async {
    return [];
  }

  Future<UploadedFileDto> uploadRegistrationFile({
    required PlatformFile file,
    required String documentType,
    required String ownerId,
    String ownerType = 'institution_registration',
    ProgressCallback? onSendProgress,
  }) async {
    return UploadedFileDto.fromJson(const <String, dynamic>{});
  }

  Future<List<ReferenceItemDto>> _fetchItems(String type) async {
    return [];
  }

  List<T> _tenantOwned<T extends dynamic>(List<T> items) {
    return [];
  }

  Future<DarjaReferenceDto> createDarjaLevel({
    required String name,
    required String nameUr,
    String? code,
    int? sortOrder,
  }) async {
    return DarjaReferenceDto.fromJson(const <String, dynamic>{});
  }

  Future<void> deleteDarjaLevel(String id) async {}

  Future<ReferenceItemDto> createSubject({
    required String name,
    required String nameUr,
    String? code,
  }) async {
    return ReferenceItemDto.fromJson(const <String, dynamic>{});
  }

  Future<void> deleteSubject(String id) async {
    await api.delete<dynamic>(
      '${ApiEndpoints.referenceList('subjects')}$id/',
      fromData: (d) => d,
    );
  }
}
