import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../core/data/file_repository.dart';
import '../core/data/reference_repository.dart';
import '../core/config/env_config.dart';
import '../core/models/reference_dto.dart';
import '../core/network/api_client.dart';
import '../core/storage/secure_storage.dart';
import '../features/auth/data/repositories/auth_repository.dart';
import '../features/auth/presentation/providers/auth_notifier.dart';
import '../services/auth/auth_models.dart';

final secureStorageProvider = Provider<AppSecureStorage>((ref) {
  return AppSecureStorage();
});

final apiClientProvider = Provider<ApiClient>((ref) {
  return ApiClient(
    baseUrl: EnvConfig.apiBaseUrl,
    storage: ref.watch(secureStorageProvider),
    onAuthCleared: () {
      ref.read(authStateProvider.notifier).handleSessionExpired();
    },
  );
});

final authRepositoryProvider = Provider<AuthRepository>((ref) {
  return AuthRepository(
    api: ref.watch(apiClientProvider),
    storage: ref.watch(secureStorageProvider),
  );
});

final referenceRepositoryProvider = Provider<ReferenceRepository>((ref) {
  return ReferenceRepository(
    api: ref.watch(apiClientProvider),
    storage: ref.watch(secureStorageProvider),
  );
});

final boardReferenceProvider = FutureProvider<List<ReferenceItemDto>>((ref) {
  ref.keepAlive();
  return ref.watch(referenceRepositoryProvider).fetchBoards();
});

final fileAccessRepositoryProvider = Provider<FileAccessRepository>((ref) {
  return FileAccessRepository(api: ref.watch(apiClientProvider));
});

class RegistrationReferenceData {
  const RegistrationReferenceData({
    required this.locations,
    required this.maslak,
    required this.categories,
    required this.subjects,
    required this.programmes,
    required this.darjaLevels,
    this.boards,
  });

  final List<LocationReferenceDto> locations;
  final List<ReferenceItemDto> maslak;
  final List<ReferenceItemDto> categories;
  final List<ReferenceItemDto> subjects;
  final List<ReferenceItemDto> programmes;
  final List<DarjaReferenceDto> darjaLevels;

  final List<ReferenceItemDto>? boards;
}

final registrationReferenceDataProvider =
    FutureProvider<RegistrationReferenceData>((ref) async {
      await ref.watch(activeTenantIdProvider.future);
      ref.keepAlive();
      final repo = ref.watch(referenceRepositoryProvider);
      final results = await Future.wait([
        repo.fetchLocations(),
        repo.fetchMaslak(),
        repo.fetchCategories(),
        repo.fetchSubjects(),
        repo.fetchProgrammes(),
        repo.fetchDarjaLevels(),
        repo.fetchBoards(),
      ]).timeout(const Duration(seconds: 20));
      return RegistrationReferenceData(
        locations: results[0] as List<LocationReferenceDto>,
        maslak: results[1] as List<ReferenceItemDto>,
        categories: results[2] as List<ReferenceItemDto>,
        subjects: results[3] as List<ReferenceItemDto>,
        programmes: results[4] as List<ReferenceItemDto>,
        darjaLevels: results[5] as List<DarjaReferenceDto>,
        boards: results[6] as List<ReferenceItemDto>,
      );
    });

final authUserProvider = AsyncNotifierProvider<AuthUserNotifier, AuthUser?>(
  AuthUserNotifier.new,
);

class AuthUserNotifier extends AsyncNotifier<AuthUser?> {
  int _generation = 0;

  @override
  Future<AuthUser?> build() async {
    final generation = _generation;
    final storage = ref.watch(secureStorageProvider);
    try {
      if (!await storage.shouldRestoreSession()) return null;
      if (!await storage.hasSession()) return null;
    } catch (_) {
      return null;
    }
    final restored = await _rehydrateFromStorage(storage);
    return generation == _generation ? restored : state.asData?.value;
  }

  Future<AuthUser?> _rehydrateFromStorage(AppSecureStorage storage) async {
    return null;
  }

  Future<void> syncFromProfile(AuthUser user) async {
    ++_generation;
    state = AsyncData(user);
  }

  Future<void> clearUser() async {
    ++_generation;
    state = const AsyncData(null);
  }
}

final activeTenantIdProvider = FutureProvider<String?>((ref) async {
  final auth = ref.watch(authStateProvider).asData?.value;
  if (auth is! Authenticated) return null;

  final user = auth.user;

  if (user.isStudentPublic && !user.isInstitutionRep) return null;

  if (auth.tenantId != null) return auth.tenantId;
  return ref.watch(secureStorageProvider).getTenantId();
});
