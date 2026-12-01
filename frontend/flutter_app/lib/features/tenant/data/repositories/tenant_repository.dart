import '../../../../core/network/api_client.dart';
import '../../../../core/storage/secure_storage.dart';
import '../models/madrasa_profile_dto.dart';

class TenantRepository {
  const TenantRepository({required this.api, this.storage});

  final ApiClient api;
  final AppSecureStorage? storage;

  Future<MadrasaProfileDto> getProfile() async {
    return MadrasaProfileDto.fromJson(const <String, dynamic>{});
  }

  Future<ProfileUpdateResult> updateProfile(
    MadrasaProfileUpdateRequest req,
  ) async {
    throw UnimplementedError();
  }

  Future<List<SyllabusDocumentDto>> getSyllabusDocuments() async {
    return [];
  }
}
