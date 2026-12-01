import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../providers/app_providers.dart';
import '../../data/models/library_dto.dart';
import '../../data/repositories/library_repository.dart';

final libraryRepositoryProvider = Provider<LibraryRepository>((ref) {
  ref.watch(activeTenantIdProvider);
  final api = ref.watch(apiClientProvider);
  return LibraryRepository(api: api);
});

class LibraryFilterState {
  final String search;
  final String category;
  final String language;
  final String? subject;
  final String topic;
  final String orderBy;
  final int page;
  final int pageSize;

  const LibraryFilterState({
    this.search = '',
    this.category = 'all',
    this.language = 'all',
    this.subject,
    this.topic = 'all',
    this.orderBy = 'downloads',
    this.page = 1,
    this.pageSize = 10,
  });

  LibraryFilterState copyWith({
    String? search,
    String? category,
    String? language,
    String? subject,
    String? topic,
    String? orderBy,
    int? page,
    int? pageSize,
  }) {
    return LibraryFilterState(
      search: search ?? this.search,
      category: category ?? this.category,
      language: language ?? this.language,
      subject: subject ?? this.subject,
      topic: topic ?? this.topic,
      orderBy: orderBy ?? this.orderBy,
      page: page ?? this.page,
      pageSize: pageSize ?? this.pageSize,
    );
  }
}

class LibraryFilterNotifier extends Notifier<LibraryFilterState> {
  @override
  LibraryFilterState build() => const LibraryFilterState();

  void setSearch(String query) {
    state = state.copyWith(search: query, page: 1);
  }

  void setCategory(String category) {
    state = state.copyWith(category: category, page: 1);
  }

  void setLanguage(String language) {
    state = state.copyWith(language: language, page: 1);
  }

  void setOrderBy(String orderBy) {
    state = state.copyWith(orderBy: orderBy, page: 1);
  }

  void setTopic(String topic) {
    state = state.copyWith(topic: topic, page: 1);
  }

  void setPage(int page) {
    state = state.copyWith(page: page);
  }

  void reset() {
    state = const LibraryFilterState();
  }
}

final libraryFilterProvider =
    NotifierProvider<LibraryFilterNotifier, LibraryFilterState>(
      LibraryFilterNotifier.new,
    );

enum LibraryCatalogStatus {
  initialLoading,
  ready,
  loadingMore,
  retrying,
  loadMoreFailure,
  initialFailure,
  completed,
}

class LibraryCatalogState {
  const LibraryCatalogState({
    this.status = LibraryCatalogStatus.initialLoading,
    this.items = const [],
    this.currentPage = 0,
    this.totalPages = 1,
    this.totalCount = 0,
    this.error,
  });

  final LibraryCatalogStatus status;
  final List<LibraryDocumentDto> items;
  final int currentPage;
  final int totalPages;
  final int totalCount;
  final Object? error;

  bool get hasMore => currentPage < totalPages;
  bool get isInitialLoading =>
      status == LibraryCatalogStatus.initialLoading ||
      (status == LibraryCatalogStatus.retrying && items.isEmpty);
  bool get isLoadingMore =>
      status == LibraryCatalogStatus.loadingMore ||
      (status == LibraryCatalogStatus.retrying && items.isNotEmpty);

  LibraryCatalogState copyWith({
    LibraryCatalogStatus? status,
    List<LibraryDocumentDto>? items,
    int? currentPage,
    int? totalPages,
    int? totalCount,
    Object? error,
    bool clearError = false,
  }) {
    return LibraryCatalogState(
      status: status ?? this.status,
      items: items ?? this.items,
      currentPage: currentPage ?? this.currentPage,
      totalPages: totalPages ?? this.totalPages,
      totalCount: totalCount ?? this.totalCount,
      error: clearError ? null : (error ?? this.error),
    );
  }
}

class LibraryCatalogNotifier extends Notifier<LibraryCatalogState> {
  int _requestSerial = 0;

  @override
  LibraryCatalogState build() {
    ref.watch(libraryRepositoryProvider);
    ref.watch(libraryFilterProvider);
    final requestSerial = ++_requestSerial;
    Future.microtask(() => _loadFirstPage(requestSerial));
    return const LibraryCatalogState();
  }

  Future<void> refresh() async {
    final requestSerial = ++_requestSerial;
    state = const LibraryCatalogState();
    await _loadFirstPage(requestSerial);
  }

  Future<void> loadMore() async {}

  Future<void> retry() async {}

  Future<void> _loadFirstPage(int requestSerial) =>
      _loadPage(1, requestSerial, append: false);

  Future<void> _loadPage(
    int page,
    int requestSerial, {
    required bool append,
  }) async {}
}

final libraryCatalogProvider =
    NotifierProvider<LibraryCatalogNotifier, LibraryCatalogState>(
      LibraryCatalogNotifier.new,
    );

final myLibraryUploadsProvider =
    FutureProvider.autoDispose<List<LibraryDocumentDto>>((ref) async {
      ref.keepAlive();
      final repo = ref.watch(libraryRepositoryProvider);
      return repo.fetchMyUploads();
    });

final libraryDocumentDetailProvider = FutureProvider.family
    .autoDispose<LibraryDocumentDto, String>((ref, documentId) async {
      final repo = ref.watch(libraryRepositoryProvider);
      return repo.fetchDocumentDetail(documentId);
    });

final savedLibraryDocumentsProvider =
    FutureProvider.autoDispose<List<LibraryDocumentDto>>((ref) async {
      ref.keepAlive();
      final repo = ref.watch(libraryRepositoryProvider);
      return repo.fetchSavedDocuments();
    });
