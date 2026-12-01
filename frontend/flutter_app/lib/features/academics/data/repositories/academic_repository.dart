import '../../../../core/constants/api_endpoints.dart';
import '../../../../core/network/api_client.dart';
import '../../../../core/storage/secure_storage.dart';
import '../../../tenant/data/models/module2_dto.dart' show PagedList;
import '../models/academic_dto.dart';

class AcademicRepository {
  const AcademicRepository({required this.api, this.storage});

  final ApiClient api;
  final AppSecureStorage? storage;

  Future<PagedList<AcademicResultSubmissionDto>> listDarsENizamiResults({
    String? academicYear,
    String? term,
    String? darjaId,
    int page = 1,
    int perPage = 50,
  }) => _listResults(
    track: 'madrasa',
    extra: {'darja_id': darjaId},
    page: page,
    perPage: perPage,
  );

  Future<PagedList<AcademicResultSubmissionDto>> listSchoolTrackResults({
    String? academicYear,
    String? term,
    String? schoolClassId,
    String? section,
    int page = 1,
    int perPage = 50,
  }) => _listResults(
    track: 'school',
    extra: {'school_class_id': schoolClassId},
    page: page,
    perPage: perPage,
  );

  Future<PagedList<AcademicResultSubmissionDto>> _listResults({
    required String track,
    required Map<String, dynamic> extra,
    required int page,
    required int perPage,
  }) async {
    return const PagedList<AcademicResultSubmissionDto>(items: [], meta: null);
  }

  Future<AcademicResultSubmissionDto> getDarsENizamiResult(String id) async {
    return _getResult(
      id,
      track: 'dars_e_nizami',
      path: ApiEndpoints.academicDarsENizamiResultDetail(id),
    );
  }

  Future<AcademicResultSubmissionDto> getSchoolTrackResult(String id) async {
    return _getResult(
      id,
      track: 'school_track',
      path: ApiEndpoints.academicSchoolTrackResultDetail(id),
    );
  }

  Future<void> loadDefaultGradeBands() async {
    await api.post<dynamic>(
      ApiEndpoints.academicGradeBandDefaults,
      data: const <String, dynamic>{},
      fromData: (d) => d,
    );
  }

  Future<void> updateResultFile(String id, Map<String, dynamic> data) async {
    await api.patch<dynamic>(
      '${ApiEndpoints.academicResultFiles}$id/',
      data: data,
      fromData: (d) => d,
    );
  }

  Future<void> updateSyllabus(String id, Map<String, dynamic> data) async {
    await api.patch<dynamic>(
      '${ApiEndpoints.tenantSyllabus}$id/',
      data: data,
      fromData: (d) => d,
    );
  }

  Future<List<TenantGradeBandSetDto>> listGradeBands() async {
    return [];
  }

  Future<TenantGradeBandSetDto> getGradeBand(String id) async {
    return TenantGradeBandSetDto.fromJson(const <String, dynamic>{});
  }

  Future<TenantGradeBandSetDto> createGradeBand(
    Map<String, dynamic> data,
  ) async {
    return TenantGradeBandSetDto.fromJson(const <String, dynamic>{});
  }

  Future<List<AcademicRosterStudentDto>> getDarsENizamiRoster({
    required String darjaId,
    required String academicYear,
  }) async {
    return [];
  }

  Future<List<AcademicRosterStudentDto>> getSchoolTrackRoster({
    required String schoolClassId,
    required String academicYear,
    String? schoolSectionId,
  }) async {
    return [];
  }

  Future<AcademicResultSubmissionDto> submitDarsENizamiResults(
    Map<String, dynamic> data,
  ) async {
    return AcademicResultSubmissionDto.fromJson(const <String, dynamic>{});
  }

  Future<AcademicResultSubmissionDto> submitSchoolTrackResults(
    Map<String, dynamic> data,
  ) async {
    return AcademicResultSubmissionDto.fromJson(const <String, dynamic>{});
  }

  Future<AcademicResultSubmissionDto> saveResultDraft({
    required bool isSchoolTrack,
    required Map<String, dynamic> data,
  }) async {
    return AcademicResultSubmissionDto.fromJson(const <String, dynamic>{});
  }

  Future<List<ResultPdfUploadDto>> listResultFiles({
    String? track,
    String? academicYear,
  }) async {
    return [];
  }

  Future<ResultPdfUploadDto> uploadResultPdf(Map<String, dynamic> data) async {
    return ResultPdfUploadDto.fromJson(const <String, dynamic>{});
  }

  Future<List<MadrasaSyllabusDocumentDto>> listSyllabus({
    String? track,
    String? academicYear,
  }) async {
    return [];
  }

  Future<MadrasaSyllabusDocumentDto> uploadSyllabus(
    Map<String, dynamic> data,
  ) async {
    return MadrasaSyllabusDocumentDto.fromJson(const <String, dynamic>{});
  }

  Future<void> deleteSyllabus(String id) async {
    await api.delete('${ApiEndpoints.tenantSyllabus}$id/');
  }

  Future<void> deleteResultPdf(String id) async {
    await api.delete('${ApiEndpoints.academicResultFiles}$id/');
  }

  Future<AcademicResultSubmissionDto> getOfficialResultCardData(
    String id,
  ) async {
    return AcademicResultSubmissionDto.fromJson(const <String, dynamic>{});
  }

  Future<AcademicResultSubmissionDto> _getResult(
    String id, {
    required String track,
    required String path,
  }) async {
    return AcademicResultSubmissionDto.fromJson(const <String, dynamic>{});
  }
}
