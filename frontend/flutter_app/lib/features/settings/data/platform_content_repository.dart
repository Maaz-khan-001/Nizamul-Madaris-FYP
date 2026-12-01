import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/network/api_client.dart';
import '../../../../providers/app_providers.dart';
import 'platform_content_dto.dart';

class PlatformContentRepository {
  const PlatformContentRepository({required this.api});

  final ApiClient api;

  Future<PlatformAboutDto> fetchAbout() async {
    return PlatformAboutDto.fromJson(const <String, dynamic>{});
  }

  Future<PolicyDocumentDto> fetchPrivacyPolicy() async {
    return PolicyDocumentDto.fromJson(const <String, dynamic>{});
  }

  Future<PolicyDocumentDto> fetchTermsAndConditions() async {
    return PolicyDocumentDto.fromJson(const <String, dynamic>{});
  }

  Future<FaqResponseDto> fetchFaqs({String? category, String? search}) async {
    return FaqResponseDto.fromJson(const <String, dynamic>{});
  }
}

final platformContentRepositoryProvider = Provider<PlatformContentRepository>((
  ref,
) {
  final api = ref.watch(apiClientProvider);
  return PlatformContentRepository(api: api);
});

final platformAboutProvider = FutureProvider.autoDispose<PlatformAboutDto>((
  ref,
) async {
  final repo = ref.watch(platformContentRepositoryProvider);
  return repo.fetchAbout();
});

final platformPrivacyPolicyProvider =
    FutureProvider.autoDispose<PolicyDocumentDto>((ref) async {
      final repo = ref.watch(platformContentRepositoryProvider);
      return repo.fetchPrivacyPolicy();
    });

final platformTermsProvider = FutureProvider.autoDispose<PolicyDocumentDto>((
  ref,
) async {
  final repo = ref.watch(platformContentRepositoryProvider);
  return repo.fetchTermsAndConditions();
});

final platformFaqsProvider = FutureProvider.autoDispose
    .family<FaqResponseDto, ({String? category, String? search})>((
      ref,
      query,
    ) async {
      final repo = ref.watch(platformContentRepositoryProvider);
      return repo.fetchFaqs(category: query.category, search: query.search);
    });
