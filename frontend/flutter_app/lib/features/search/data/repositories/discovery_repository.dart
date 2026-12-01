import '../../../../core/constants/api_endpoints.dart';
import '../../../../core/network/api_client.dart';
import '../../../../core/network/api_response.dart';
import '../models/discovery_dto.dart';

class DiscoveryRepository {
  const DiscoveryRepository(this._api);

  final ApiClient _api;

  Future<ApiResponse<List<PublicMadrasaDto>>> searchInstitutions({
    String? q,
    String? locationId,
    String? district,
    String? city,
    String? province,
    String? maslak,
    String? institutionType,
    String? category,
    String? syllabus,
    String? teacherSubject,
    int page = 1,
    int perPage = 25,
  }) async {
    throw UnimplementedError();
  }

  Future<ApiResponse<PublicMadrasaDto>> getPublicInstitutionDetail(
    String tenantId,
  ) async {
    return _api.get<PublicMadrasaDto>(
      ApiEndpoints.publicInstitutionDetail(tenantId),
      fromData: (data) =>
          PublicMadrasaDto.fromJson(data as Map<String, dynamic>),
    );
  }

  Future<ApiResponse<List<UserFavouriteDto>>> getFavourites({
    int page = 1,
    int perPage = 25,
  }) async {
    throw UnimplementedError();
  }

  Future<ApiResponse<Map<String, dynamic>>> addFavourite(
    String tenantId,
  ) async {
    return _api.post<Map<String, dynamic>>(
      ApiEndpoints.favourites,
      data: {'tenant_id': tenantId},
      fromData: (data) => (data as Map<String, dynamic>? ?? {}),
    );
  }

  Future<ApiResponse<void>> removeFavourite(String tenantId) async {
    return _api.delete<void>(
      ApiEndpoints.favouriteDetail(tenantId),
      fromData: (_) {},
    );
  }
}
