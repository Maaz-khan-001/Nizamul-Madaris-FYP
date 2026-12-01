import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/exceptions/app_exceptions.dart';
import '../../../../core/network/api_response.dart';
import '../../../../providers/app_providers.dart';
import '../../../auth/presentation/providers/auth_notifier.dart';
import '../../data/models/madrasa_profile_dto.dart';
import '../../data/repositories/tenant_repository.dart';

final tenantRepositoryProvider = Provider<TenantRepository>((ref) {
  ref.watch(activeTenantIdProvider);
  return TenantRepository(
    api: ref.watch(apiClientProvider),
    storage: ref.watch(secureStorageProvider),
  );
});

final tenantProfileProvider =
    AsyncNotifierProvider<TenantProfileNotifier, MadrasaProfileDto?>(
      TenantProfileNotifier.new,
    );

final tenantSyllabusProvider = FutureProvider<List<SyllabusDocumentDto>>((
  ref,
) async {
  await ref.watch(activeTenantIdProvider.future);
  return ref.watch(tenantRepositoryProvider).getSyllabusDocuments();
});

class TenantProfileNotifier extends AsyncNotifier<MadrasaProfileDto?> {
  TenantRepository get _repo => ref.read(tenantRepositoryProvider);

  @override
  Future<MadrasaProfileDto?> build() async {
    final auth = ref.watch(authStateProvider).asData?.value;
    if (auth is! Authenticated) return null;
    if (auth.user.isStudentPublic && !auth.user.isInstitutionRep) return null;

    final tenantId = ref.watch(activeTenantIdProvider).asData?.value;
    if (tenantId == null) return null;
    try {
      final profile = await _repo.getProfile();
      await ref
          .read(secureStorageProvider)
          .saveIsHybridTenant(profile.isHybrid);
      return profile;
    } on ApiException catch (e) {
      throw AppException.from(e);
    }
  }

  Future<void> refresh() async {
    ref.invalidateSelf();
    await future;
  }

  Future<ProfileUpdateResult> patchProfile(
    MadrasaProfileUpdateRequest req,
  ) async {
    throw UnimplementedError();
  }
}
