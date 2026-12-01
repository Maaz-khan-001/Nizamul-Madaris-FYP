import '../../../../core/constants/api_endpoints.dart';
import '../../../../core/network/api_client.dart';
import '../../../../core/network/api_response.dart';
import '../../../../core/exceptions/app_exceptions.dart';
import '../../../../core/storage/secure_storage.dart';
import '../models/module2_dto.dart';

class Module2Repository {
  const Module2Repository({required this.api, this.storage});

  final ApiClient api;
  final AppSecureStorage? storage;

  Future<TenantAnalyticsDto> getAnalytics() async {
    return TenantAnalyticsDto.fromJson(const <String, dynamic>{});
  }

  Future<List<SchoolClassDto>> listSchoolClasses() async {
    return [];
  }

  Future<SchoolClassDto> createSchoolClass({
    required String name,
    required String code,
    required int sortOrder,
  }) async {
    return SchoolClassDto.fromJson(const <String, dynamic>{});
  }

  Future<SchoolClassDto> updateSchoolClass(
    String id, {
    required String name,
    required String code,
    required int sortOrder,
  }) async {
    return SchoolClassDto.fromJson(const <String, dynamic>{});
  }

  Future<SchoolSectionDto> createSchoolSection(
    String classId, {
    required String name,
  }) async {
    return SchoolSectionDto.fromJson(const <String, dynamic>{});
  }

  Future<SchoolSectionDto> updateSchoolSection(
    String classId,
    String sectionId, {
    required String name,
    String? status,
  }) async {
    return SchoolSectionDto.fromJson(const <String, dynamic>{});
  }

  Future<PagedList<StudentDto>> listStudents({
    String? search,
    String? enrollmentStatus,
    String? trackType,
    String? programmeId,
    String? darjaId,
    String? schoolClassId,
    String? schoolSectionId,
    bool detailsMissing = false,
    int page = 1,
    int perPage = 50,
  }) async {
    return const PagedList<StudentDto>(items: [], meta: null);
  }

  Future<StudentDto> getStudent(String id) async {
    return StudentDto.fromJson(const <String, dynamic>{});
  }

  Future<StudentDto> createStudent(Map<String, dynamic> data) async {
    return StudentDto.fromJson(const <String, dynamic>{});
  }

  Future<StudentDto> _lifecycleCall(
    String path,
    Map<String, dynamic> body,
  ) async {
    return StudentDto.fromJson(const <String, dynamic>{});
  }

  String _dateOnly(DateTime d) => d.toIso8601String().split('T').first;

  Future<StudentDto> withdrawStudent(
    String id, {
    required DateTime lastDay,
    required String reason,
  }) => _lifecycleCall(ApiEndpoints.studentWithdraw(id), {
    'last_day': _dateOnly(lastDay),
    'reason': reason,
  });

  Future<StudentDto> graduateStudent(
    String id, {
    required DateTime effectiveDate,
    String reason = '',
  }) => _lifecycleCall(ApiEndpoints.studentGraduate(id), {
    'effective_date': _dateOnly(effectiveDate),
    if (reason.trim().isNotEmpty) 'reason': reason.trim(),
  });

  Future<StudentDto> readmitStudent(
    String id, {
    required DateTime effectiveDate,
    String reason = '',
    List<Map<String, dynamic>> enrollments = const [],
  }) => _lifecycleCall(ApiEndpoints.studentReadmit(id), {
    'effective_date': _dateOnly(effectiveDate),
    if (reason.trim().isNotEmpty) 'reason': reason.trim(),
    if (enrollments.isNotEmpty) 'enrollments': enrollments,
  });

  Future<List<StudentLifecycleEventDto>> listStudentLifecycle(String id) async {
    return [];
  }

  Future<List<StudentAccountSearchResultDto>> searchStudentAccounts(
    String query,
  ) async {
    return [];
  }

  Future<List<StudentLinkRequestDto>> listStudentLinkRequests(
    String studentId,
  ) async {
    return [];
  }

  Future<StudentLinkRequestDto> requestStudentLink(
    String studentId,
    String accountId,
  ) async {
    return StudentLinkRequestDto.fromJson(const <String, dynamic>{});
  }

  Future<void> cancelStudentLinkRequest(String requestId) async {
    try {
      await api.post<dynamic>(ApiEndpoints.studentLinkRequestCancel(requestId));
    } on ApiException catch (error) {
      throw AppException.from(error);
    }
  }

  Future<List<StudentLinkRequestDto>> listMyStudentLinkRequests() async {
    return [];
  }

  Future<void> decideMyStudentLinkRequest(
    String id, {
    required bool approve,
  }) async {}

  Future<StudentDto> updateStudent(String id, Map<String, dynamic> data) async {
    return StudentDto.fromJson(const <String, dynamic>{});
  }

  Future<StudentEnrollmentDto> addEnrollment(
    String studentId,
    Map<String, dynamic> data,
  ) async {
    return StudentEnrollmentDto.fromJson(const <String, dynamic>{});
  }

  Future<PagedList<StaffAppointmentDto>> listStaff({
    String? search,
    String? status,
    String? assignedTrack,
    String? programmeId,
    String? darjaId,
    String? schoolClassId,
    bool? isPlatformLinked,
    int page = 1,
    int perPage = 25,
  }) async {
    return const PagedList<StaffAppointmentDto>(items: [], meta: null);
  }

  Future<StaffAppointmentDto> getStaff(String id) async {
    return StaffAppointmentDto.fromJson(const <String, dynamic>{});
  }

  Future<StaffAppointmentDto> createStaff(Map<String, dynamic> data) async {
    return StaffAppointmentDto.fromJson(const <String, dynamic>{});
  }

  Future<StaffAppointmentDto> addStaffAssignment(
    String staffId, {
    String? darjaId,
    String? classId,
    String? sectionId,
    String? subjectId,
  }) async {
    return StaffAppointmentDto.fromJson(const <String, dynamic>{});
  }

  Future<StaffAppointmentDto> removeStaffAssignment(
    String staffId,
    String assignmentId,
    String reason,
  ) async {
    return StaffAppointmentDto.fromJson(const <String, dynamic>{});
  }

  Future<StaffAppointmentDto> endStaffEmployment(
    String staffId,
    String reason,
  ) async {
    return StaffAppointmentDto.fromJson(const <String, dynamic>{});
  }

  Future<StaffAppointmentDto> unlinkStaff(String staffId, String reason) async {
    return StaffAppointmentDto.fromJson(const <String, dynamic>{});
  }

  Future<List<TeacherSearchResultDto>> searchTeachers(String query) async {
    return [];
  }

  Future<StaffLinkRequestDto> requestStaffLink(
    String teacherProfileId, {
    String? staffId,
  }) async {
    return StaffLinkRequestDto.fromJson(const <String, dynamic>{});
  }

  Future<List<StaffLinkRequestDto>> listMyLinkRequests() async {
    return [];
  }

  Future<void> decideLinkRequest(String id, {required bool approve}) async {}

  Future<StaffAppointmentDto> updateStaff(
    String id,
    Map<String, dynamic> data,
  ) async {
    return StaffAppointmentDto.fromJson(const <String, dynamic>{});
  }

  Future<PagedList<JobPostingDto>> listJobPostings({
    String? status,
    String? trackType,
    int page = 1,
    int perPage = 25,
  }) async {
    return const PagedList<JobPostingDto>(items: [], meta: null);
  }

  Future<JobPostingDto> getJobPosting(String id) async {
    final res = await api.get<JobPostingDto>(
      ApiEndpoints.tenantJobPostingDetail(id),
      fromData: (raw) => JobPostingDto.fromJson(raw as Map<String, dynamic>),
    );
    return res.data!;
  }

  Future<JobPostingDto> createJobPosting(Map<String, dynamic> data) async {
    return JobPostingDto.fromJson(const <String, dynamic>{});
  }

  Future<JobPostingDto> updateJobPosting(
    String id,
    Map<String, dynamic> data,
  ) async {
    return JobPostingDto.fromJson(const <String, dynamic>{});
  }

  Future<void> deleteJobPosting(String id) async {
    await api.delete<dynamic>(ApiEndpoints.tenantJobPostingDetail(id));
  }

  Future<PagedList<JobApplicationDto>> listTenantReceivedApplications({
    int page = 1,
    int perPage = 25,
    String? status,
    String? postingId,
    String? trackType,
    String? matchScore,
    String? search,
  }) async {
    return const PagedList<JobApplicationDto>(items: [], meta: null);
  }

  Future<PagedList<JobApplicationDto>> listApplications(
    String postingId, {
    int page = 1,
    int perPage = 25,
    String? status,
    String? matchScore,
  }) async {
    return const PagedList<JobApplicationDto>(items: [], meta: null);
  }

  Future<JobApplicationDto> getApplicationDetail({
    required String postingId,
    required String applicationId,
  }) async {
    return JobApplicationDto.fromJson(const <String, dynamic>{});
  }

  Future<JobApplicationDto> reviewApplication({
    required String postingId,
    required String applicationId,
    required String status,
    String? internalNotes,
    String? teacherMessage,
  }) async {
    return JobApplicationDto.fromJson(const <String, dynamic>{});
  }

  Future<JobApplicationNoteDto> addApplicationNote({
    required String postingId,
    required String applicationId,
    required String body,
  }) async {
    return JobApplicationNoteDto.fromJson(const <String, dynamic>{});
  }

  Future<JobApplicationNoteDto> sendApplicationNote({
    required String postingId,
    required String applicationId,
    required String noteId,
  }) async {
    return JobApplicationNoteDto.fromJson(const <String, dynamic>{});
  }

  Future<ApplicationCredentialAccessDto> getApplicationCredential({
    required String postingId,
    required String applicationId,
    required String credentialId,
  }) async {
    return ApplicationCredentialAccessDto.fromJson(const <String, dynamic>{});
  }
}
