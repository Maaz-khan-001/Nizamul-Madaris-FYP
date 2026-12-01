import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../providers/app_providers.dart';
import '../../data/models/discovery_dto.dart';
import '../../data/repositories/discovery_repository.dart';

final discoveryRepositoryProvider = Provider<DiscoveryRepository>((ref) {
  return DiscoveryRepository(ref.watch(apiClientProvider));
});

class DiscoveryFilterState {
  const DiscoveryFilterState({
    this.q = '',
    this.city,
    this.district,
    this.province,
    this.maslak,
    this.institutionType,
    this.category,
    this.availabilityOpen,
    this.syllabus,
    this.teacherSubject,
  });

  final String q;
  final String? city;
  final String? district;
  final String? province;
  final String? maslak;
  final String? institutionType;
  final String? category;
  final bool? availabilityOpen;
  final String? syllabus;
  final String? teacherSubject;

  int get activeFilterCount {
    return 0;
  }

  bool get hasFilters => activeFilterCount > 0 || q.trim().isNotEmpty;

  DiscoveryFilterState copyWith({
    String? q,
    String? city,
    bool clearCity = false,
    String? district,
    bool clearDistrict = false,
    String? province,
    bool clearProvince = false,
    String? maslak,
    bool clearMaslak = false,
    String? institutionType,
    bool clearInstitutionType = false,
    String? category,
    bool clearCategory = false,
    bool? availabilityOpen,
    bool clearAvailabilityOpen = false,
    String? syllabus,
    bool clearSyllabus = false,
    String? teacherSubject,
    bool clearTeacherSubject = false,
  }) {
    return DiscoveryFilterState(
      q: q ?? this.q,
      city: clearCity ? null : (city ?? this.city),
      district: clearDistrict ? null : (district ?? this.district),
      province: clearProvince ? null : (province ?? this.province),
      maslak: clearMaslak ? null : (maslak ?? this.maslak),
      institutionType: clearInstitutionType
          ? null
          : (institutionType ?? this.institutionType),
      category: clearCategory ? null : (category ?? this.category),
      availabilityOpen: clearAvailabilityOpen
          ? null
          : (availabilityOpen ?? this.availabilityOpen),
      syllabus: clearSyllabus ? null : (syllabus ?? this.syllabus),
      teacherSubject: clearTeacherSubject
          ? null
          : (teacherSubject ?? this.teacherSubject),
    );
  }
}

final discoveryFilterProvider =
    NotifierProvider<DiscoveryFilterNotifier, DiscoveryFilterState>(
      DiscoveryFilterNotifier.new,
    );

class DiscoveryFilterNotifier extends Notifier<DiscoveryFilterState> {
  @override
  DiscoveryFilterState build() => const DiscoveryFilterState();

  void setQuery(String q) {
    state = state.copyWith(q: q);
  }

  void setCity(String? city) {
    if (city == null || city.isEmpty) {
      state = state.copyWith(clearCity: true);
    } else {
      state = state.copyWith(city: city);
    }
  }

  void setLocationFromCityString(String? locationString) {}

  void setDistrict(String? district) {
    if (district == null || district.isEmpty) {
      state = state.copyWith(clearDistrict: true);
    } else {
      state = state.copyWith(district: district);
    }
  }

  void setProvince(String? province) {
    if (province == null || province.isEmpty) {
      state = state.copyWith(clearProvince: true);
    } else {
      state = state.copyWith(province: province);
    }
  }

  void setMaslak(String? maslak) {
    if (maslak == null || maslak.isEmpty) {
      state = state.copyWith(clearMaslak: true);
    } else {
      state = state.copyWith(maslak: maslak);
    }
  }

  void setInstitutionType(String? type) {
    if (type == null || type.isEmpty) {
      state = state.copyWith(clearInstitutionType: true);
    } else {
      state = state.copyWith(institutionType: type);
    }
  }

  void setCategory(String? category) {
    if (category == null || category.isEmpty) {
      state = state.copyWith(clearCategory: true);
    } else {
      state = state.copyWith(category: category);
    }
  }

  void toggleAvailabilityOpen() {
    if (state.availabilityOpen == true) {
      state = state.copyWith(clearAvailabilityOpen: true);
    } else {
      state = state.copyWith(availabilityOpen: true);
    }
  }

  void reset() {
    state = const DiscoveryFilterState();
  }
}

final discoveryListProvider =
    AsyncNotifierProvider<DiscoveryListNotifier, List<PublicMadrasaDto>>(
      DiscoveryListNotifier.new,
    );

class DiscoveryListNotifier extends AsyncNotifier<List<PublicMadrasaDto>> {
  int _page = 1;
  int _totalCount = 0;
  bool _hasMore = false;
  bool _isLoadingMore = false;

  int get totalCount => _totalCount;
  bool get hasMore => _hasMore;
  bool get isLoadingMore => _isLoadingMore;

  @override
  Future<List<PublicMadrasaDto>> build() async {
    final filter = ref.watch(discoveryFilterProvider);
    _page = 1;

    final response = await ref
        .read(discoveryRepositoryProvider)
        .searchInstitutions(
          q: filter.q,
          city: filter.city,
          district: filter.district,
          province: filter.province,
          maslak: filter.maslak,
          institutionType: filter.institutionType,
          category: filter.category,
          syllabus: filter.syllabus,
          teacherSubject: filter.teacherSubject,
          page: _page,
          perPage: 10,
        );

    if (response.success) {
      final items = response.data ?? [];
      _totalCount = response.meta?.total ?? items.length;
      _hasMore = items.length < _totalCount;
      return items;
    } else {
      throw Exception(
        response.error?.message ?? 'Failed to load institutions list',
      );
    }
  }

  Future<void> refresh() async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(() => build());
  }

  Future<void> loadMore() async {}

  void updateFavouriteStatus(String tenantId, bool isFavourited) {}

  Future<bool> toggleFavourite(String tenantId) async {
    return false;
  }
}

final publicMadrasaDetailProvider =
    FutureProvider.family<PublicMadrasaDto, String>((ref, tenantId) async {
      final repo = ref.watch(discoveryRepositoryProvider);
      final response = await repo.getPublicInstitutionDetail(tenantId);
      if (response.success && response.data != null) {
        return response.data!;
      }
      throw Exception(
        response.error?.message ?? 'Failed to load public madrasa profile',
      );
    });

final favouritesListProvider =
    AsyncNotifierProvider<FavouritesListNotifier, List<UserFavouriteDto>>(
      FavouritesListNotifier.new,
    );

class FavouritesListNotifier extends AsyncNotifier<List<UserFavouriteDto>> {
  @override
  Future<List<UserFavouriteDto>> build() async {
    final repo = ref.watch(discoveryRepositoryProvider);
    final response = await repo.getFavourites();
    if (response.success) {
      return response.data ?? [];
    } else {
      throw Exception(
        response.error?.message ?? 'Failed to load favourites list',
      );
    }
  }

  Future<void> refresh() async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(() => build());
  }

  Future<bool> remove(String tenantId) async {
    return false;
  }
}
