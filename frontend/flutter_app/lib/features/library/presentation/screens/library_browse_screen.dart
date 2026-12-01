import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/route_guards.dart';
import '../../../../localization/app_strings.dart';
import '../../../../features/auth/presentation/providers/auth_notifier.dart';
import '../../../../theme/app_theme_tokens.dart';
import '../../../../shared/widgets/navigation/app_subpage_header.dart';
import '../../data/models/library_dto.dart';
import '../providers/library_providers.dart';
import '../library_feedback.dart';
import '../widgets/library_document_card.dart';
import '../widgets/library_filter_bar.dart';
import '../../../../shared/widgets/form_pickers.dart';

class LibraryBrowseScreen extends ConsumerStatefulWidget {
  const LibraryBrowseScreen({
    super.key,
    this.fallbackRoute,
    this.detailRoutePrefix = '/library',
    this.myUploadsRoute = Routes.libraryMyUploads,
  });

  final String? fallbackRoute;

  final String detailRoutePrefix;

  final String myUploadsRoute;

  @override
  ConsumerState<LibraryBrowseScreen> createState() =>
      _LibraryBrowseScreenState();
}

class _LibraryBrowseScreenState extends ConsumerState<LibraryBrowseScreen> {
  final ScrollController _catalogScrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    _catalogScrollController.addListener(_loadNextPageNearBottom);
  }

  @override
  void dispose() {
    _catalogScrollController.dispose();
    super.dispose();
  }

  void _loadNextPageNearBottom() {
    if (!_catalogScrollController.hasClients) return;
    final position = _catalogScrollController.position;
    if (position.extentAfter > 320) return;
    ref.read(libraryCatalogProvider.notifier).loadMore();
  }

  void _showReportSheet(BuildContext context, LibraryDocumentDto document) {}

  Future<void> _handleDownload(
    BuildContext context,
    WidgetRef ref,
    LibraryDocumentDto document,
  ) async {}

  Future<void> _handleRead(
    BuildContext context,
    WidgetRef ref,
    LibraryDocumentDto document,
  ) async {}

  @override
  Widget build(BuildContext context) {
    final auth = ref.watch(authStateProvider).asData?.value;
    final user = auth is Authenticated ? auth.user : null;

    final catalog = ref.watch(libraryCatalogProvider);
    final filters = ref.watch(libraryFilterProvider);
    final filterNotifier = ref.read(libraryFilterProvider.notifier);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AppSubpageHeader(
          fallbackRoute:
              widget.fallbackRoute ??
              (user?.isTeacher ?? false
                  ? Routes.teacherDashboard
                  : Routes.tenantDashboard),
          titleEn: AppBilingualStrings.library.en,
          titleUr: AppBilingualStrings.library.ur,
        ),
        Expanded(
          child: ColoredBox(
            color: AppColors.surfaceCanvas,
            child: Column(
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(
                    AppSpacing.s4,
                    AppSpacing.s4,
                    AppSpacing.s4,
                    AppSpacing.s3,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      if (user != null) ...[
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            OutlinedButton.icon(
                              onPressed: () {
                                context.push(widget.myUploadsRoute);
                              },
                              style: OutlinedButton.styleFrom(
                                foregroundColor: AppColors.primary,
                                side: const BorderSide(
                                  color: AppColors.primary,
                                  width: 1.2,
                                ),
                                backgroundColor: AppColors.surfaceDefault,
                                padding: const EdgeInsets.symmetric(
                                  vertical: 11,
                                ),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(
                                    AppRadius.lg,
                                  ),
                                ),
                              ),
                              icon: const Icon(
                                Icons.bookmarks_outlined,
                                size: 18,
                              ),
                              label: const Text(
                                'My Uploads / میری فائلیں',
                                style: TextStyle(
                                  fontWeight: FontWeight.w700,
                                  fontSize: 13,
                                ),
                              ),
                            ),
                            const SizedBox(height: AppSpacing.s2),
                            FilledButton.icon(
                              onPressed: () {
                                showAppSheet(
                                  context: context,
                                  isScrollControlled: true,
                                  backgroundColor: Colors.transparent,
                                  builder: (ctx) =>
                                      const UploadLibraryDocumentSheet(),
                                );
                              },
                              style: FilledButton.styleFrom(
                                backgroundColor: AppColors.primary,
                                padding: const EdgeInsets.symmetric(
                                  vertical: 11,
                                ),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(
                                    AppRadius.lg,
                                  ),
                                ),
                              ),
                              icon: const Icon(
                                Icons.cloud_upload_outlined,
                                size: 18,
                              ),
                              label: const Text(
                                'Upload / دستاویز اپلوڈ',
                                style: TextStyle(
                                  fontWeight: FontWeight.w700,
                                  fontSize: 13,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: AppSpacing.s3),
                      ],

                      const LibraryFilterBar(),
                      const SizedBox(height: AppSpacing.s3),
                      if (!catalog.isInitialLoading &&
                          catalog.status != LibraryCatalogStatus.initialFailure)
                        Wrap(
                          alignment: WrapAlignment.spaceBetween,
                          crossAxisAlignment: WrapCrossAlignment.center,
                          spacing: AppSpacing.s2,
                          runSpacing: AppSpacing.s1,
                          children: [
                            Text(
                              'Showing ${catalog.items.length} of ${catalog.totalCount} resources',
                              style: AppTypography.caption.copyWith(
                                color: AppColors.textSecondary,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            if (filters.search.isNotEmpty ||
                                filters.category != 'all' ||
                                filters.language != 'all')
                              TextButton(
                                onPressed: () => filterNotifier.reset(),
                                child: const Text(
                                  'Reset Filters',
                                  style: TextStyle(fontSize: 12),
                                ),
                              ),
                          ],
                        ),
                    ],
                  ),
                ),
                const Divider(height: 1, color: AppColors.borderDefault),
                Expanded(
                  child: Builder(
                    builder: (context) {
                      if (catalog.status ==
                          LibraryCatalogStatus.initialFailure) {
                        return _LibraryCatalogError(
                          error: catalog.error!,
                          onRetry: () =>
                              ref.read(libraryCatalogProvider.notifier).retry(),
                        );
                      }
                      if (!catalog.isInitialLoading) {
                        return _LibraryResourceResults(
                          data: (
                            items: catalog.items,
                            totalCount: catalog.totalCount,
                            totalPages: catalog.totalPages,
                          ),
                          filters: filters,
                          currentPage: catalog.currentPage,
                          scrollController: _catalogScrollController,
                          onReset: filterNotifier.reset,
                          onOpen: (doc) => context.go(
                            '${widget.detailRoutePrefix}/${doc.id}',
                            extra: doc,
                          ),
                          onRead: (doc) => _handleRead(context, ref, doc),
                          onDownload: (doc) =>
                              _handleDownload(context, ref, doc),
                          onReport: (doc) => _showReportSheet(context, doc),
                          isLoadingNextPage: catalog.isLoadingMore,
                          nextPageError:
                              catalog.status ==
                                  LibraryCatalogStatus.loadMoreFailure
                              ? catalog.error
                              : null,
                          onRetryNextPage: () =>
                              ref.read(libraryCatalogProvider.notifier).retry(),
                        );
                      }
                      return const Center(
                        child: CircularProgressIndicator(
                          color: AppColors.primary,
                        ),
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _LibraryCatalogError extends StatelessWidget {
  const _LibraryCatalogError({required this.error, required this.onRetry});

  final Object error;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.s6),
        child: Container(
          padding: const EdgeInsets.all(AppSpacing.s6),
          decoration: BoxDecoration(
            color: AppColors.surfaceDefault,
            borderRadius: BorderRadius.circular(AppRadius.lg),
            border: Border.all(color: AppColors.borderDefault),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                Icons.error_outline_rounded,
                size: 40,
                color: AppColors.error,
              ),
              const SizedBox(height: AppSpacing.s2),
              Text(
                'Failed to load library catalog',
                style: AppTypography.bodySmall.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: AppSpacing.s1),
              Text(
                LibraryFeedback.load(error),
                style: AppTypography.caption.copyWith(
                  color: AppColors.textSecondary,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: AppSpacing.s3),
              OutlinedButton.icon(
                onPressed: onRetry,
                icon: const Icon(Icons.refresh_rounded, size: 16),
                label: Text(
                  AppBilingualStrings.inline(AppBilingualStrings.retry),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _LibraryResourceResults extends StatelessWidget {
  const _LibraryResourceResults({
    required this.data,
    required this.filters,
    required this.currentPage,
    required this.onReset,
    required this.scrollController,
    required this.onOpen,
    required this.onRead,
    required this.onDownload,
    required this.onReport,
    this.isLoadingNextPage = false,
    this.nextPageError,
    this.onRetryNextPage,
  });

  final ({List<LibraryDocumentDto> items, int totalCount, int totalPages}) data;
  final LibraryFilterState filters;
  final int currentPage;
  final VoidCallback onReset;
  final ScrollController scrollController;
  final ValueChanged<LibraryDocumentDto> onOpen;
  final ValueChanged<LibraryDocumentDto> onRead;
  final ValueChanged<LibraryDocumentDto> onDownload;
  final ValueChanged<LibraryDocumentDto> onReport;
  final bool isLoadingNextPage;
  final Object? nextPageError;
  final VoidCallback? onRetryNextPage;

  @override
  Widget build(BuildContext context) {
    if (data.items.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.s6),
          child: Container(
            padding: const EdgeInsets.all(AppSpacing.s6),
            decoration: BoxDecoration(
              color: AppColors.surfaceDefault,
              borderRadius: BorderRadius.circular(AppRadius.xl),
              border: Border.all(color: AppColors.borderDefault),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(
                  Icons.menu_book_outlined,
                  size: 56,
                  color: AppColors.textTertiary,
                ),
                const SizedBox(height: AppSpacing.s3),
                Text(
                  AppBilingualStrings.inline(
                    AppBilingualStrings.noLibraryResults,
                  ),
                  style: AppTypography.h4,
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: AppSpacing.s1),
                Text(
                  'Try adjusting your search query, language or category filter.',
                  textAlign: TextAlign.center,
                  style: AppTypography.bodySmall.copyWith(
                    color: AppColors.textSecondary,
                  ),
                ),
                const SizedBox(height: AppSpacing.s4),
                FilledButton.tonal(
                  onPressed: onReset,
                  child: Text(
                    AppBilingualStrings.inline(
                      AppBilingualStrings.clearFilters,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    }

    return LayoutBuilder(
      builder: (context, constraints) {
        final crossAxisCount = constraints.maxWidth >= 1100
            ? 3
            : (constraints.maxWidth >= 720 ? 2 : 1);
        final textScale = MediaQuery.textScalerOf(context).scale(1);
        final gridCardExtent = textScale > 1.3 ? 500.0 : 280.0;
        Widget itemBuilder(BuildContext context, int index) {
          final document = data.items[index];
          return LibraryDocumentCard(
            document: document,
            onTap: () => onOpen(document),
            onRead: () => onRead(document),
            onDownload: () => onDownload(document),
            onReport: () => onReport(document),
          );
        }

        return Scrollbar(
          controller: scrollController,
          thumbVisibility: true,
          child: CustomScrollView(
            controller: scrollController,
            slivers: [
              if (crossAxisCount > 1)
                SliverPadding(
                  padding: const EdgeInsets.all(AppSpacing.s4),
                  sliver: SliverGrid(
                    delegate: SliverChildBuilderDelegate(
                      itemBuilder,
                      childCount: data.items.length,
                    ),
                    gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: crossAxisCount,
                      crossAxisSpacing: AppSpacing.s3,
                      mainAxisSpacing: AppSpacing.s3,
                      mainAxisExtent: gridCardExtent,
                    ),
                  ),
                )
              else
                SliverPadding(
                  padding: const EdgeInsets.all(AppSpacing.s4),
                  sliver: SliverList(
                    delegate: SliverChildBuilderDelegate((context, index) {
                      if (index.isOdd) {
                        return const SizedBox(height: AppSpacing.s3);
                      }
                      return itemBuilder(context, index ~/ 2);
                    }, childCount: data.items.length * 2 - 1),
                  ),
                ),
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.only(top: AppSpacing.s5),
                  child: Builder(
                    builder: (context) {
                      if (nextPageError != null) {
                        return Center(
                          child: Padding(
                            padding: const EdgeInsets.all(AppSpacing.s3),
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(
                                  'Failed to load next page',
                                  style: AppTypography.caption.copyWith(
                                    color: AppColors.error,
                                  ),
                                ),
                                const SizedBox(height: AppSpacing.s2),
                                OutlinedButton(
                                  onPressed: onRetryNextPage,
                                  child: const Text('Retry'),
                                ),
                              ],
                            ),
                          ),
                        );
                      }
                      if (currentPage < data.totalPages || isLoadingNextPage) {
                        return const Center(
                          child: Padding(
                            padding: EdgeInsets.all(AppSpacing.s3),
                            child: CircularProgressIndicator(),
                          ),
                        );
                      }
                      return Padding(
                        padding: const EdgeInsets.all(AppSpacing.s3),
                        child: Text(
                          'All available resources are loaded.',
                          textAlign: TextAlign.center,
                          style: AppTypography.caption.copyWith(
                            color: AppColors.textSecondary,
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ),
              const SliverToBoxAdapter(child: SizedBox(height: AppSpacing.s4)),
            ],
          ),
        );
      },
    );
  }
}
