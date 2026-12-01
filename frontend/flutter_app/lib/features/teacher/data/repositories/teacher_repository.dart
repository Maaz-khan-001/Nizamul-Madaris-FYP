import '../../../../core/constants/api_endpoints.dart';
import '../../../../core/network/api_client.dart';
import '../../../../core/network/api_response.dart';
import '../../../../core/storage/secure_storage.dart';
import '../models/teacher_dto.dart';

class TeacherRepository {
  const TeacherRepository(this._api, {this.storage});

  final ApiClient _api;
  final AppSecureStorage? storage;

  Future<ApiResponse<TeacherProfileDto>> getProfile() async {
    throw UnimplementedError();
  }

  Future<ApiResponse<Map<String, dynamic>>> updateProfile(
    Map<String, dynamic> payload,
  ) async {
    throw UnimplementedError();
  }

  Future<ApiResponse<Map<String, dynamic>>> uploadCredential({
    required String credentialType,
    String? title,
    required String fileId,
  }) async {
    throw UnimplementedError();
  }

  Future<ApiResponse<List<TeacherJobPostingDto>>> getJobPostings({
    String? matchCategory,
    String? subjectId,
    String? locationId,
    String? maslakId,
    int page = 1,
    int perPage = 20,
  }) async {
    throw UnimplementedError();
  }

  Future<ApiResponse<TeacherJobPostingDto>> getJobPostingDetail(
    String postingId,
  ) async {
    throw UnimplementedError();
  }

  Future<ApiResponse<TeacherJobApplicationDto>> applyToJob(
    String postingId, {
    String? coverNote,
  }) async {
    throw UnimplementedError();
  }

  Future<ApiResponse<List<TeacherJobApplicationDto>>> getApplications({
    String? status,
    int page = 1,
    int perPage = 20,
  }) async {
    throw UnimplementedError();
  }

  Future<ApiResponse<Map<String, dynamic>>> withdrawApplication(
    String applicationId,
  ) async {
    return _api.delete<Map<String, dynamic>>(
      ApiEndpoints.teacherApplicationWithdraw(applicationId),
      fromData: (data) => (data as Map<String, dynamic>? ?? {}),
    );
  }

  Future<ApiResponse<Map<String, dynamic>>> acceptOffer(
    String applicationId,
  ) async {
    return _api.post<Map<String, dynamic>>(
      ApiEndpoints.teacherApplicationAction(applicationId, 'accept-offer'),
      data: {},
      fromData: (data) => (data as Map<String, dynamic>? ?? {}),
    );
  }

  Future<ApiResponse<TeacherJobApplicationDto>> declineOffer(
    String applicationId,
  ) async {
    throw UnimplementedError();
  }
}
