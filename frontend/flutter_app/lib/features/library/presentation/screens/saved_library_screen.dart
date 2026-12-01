import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/route_guards.dart';
import '../../../../localization/app_strings.dart';
import '../../../../theme/app_theme_tokens.dart';
import '../../../../shared/widgets/navigation/app_subpage_header.dart';
import '../../data/models/library_dto.dart';
import '../providers/library_providers.dart';
import '../library_feedback.dart';

class SavedLibraryScreen extends ConsumerStatefulWidget {
  const SavedLibraryScreen({
    super.key,
    this.fallbackRoute,
    this.detailRoutePrefix,
  });

  final String? fallbackRoute;
  final String? detailRoutePrefix;

  @override
  ConsumerState<SavedLibraryScreen> createState() => _SavedLibraryScreenState();
}

class _SavedLibraryScreenState extends ConsumerState<SavedLibraryScreen> {
  String _searchQuery = '';
  String _selectedCategory = 'all';

  static const List<({String id, String labelEn, String labelUr})>
  _categories = [
    (id: 'all', labelEn: 'All Material', labelUr: 'تمام مواد'),
    (id: 'pdf_book', labelEn: 'Books', labelUr: 'کتب'),
    (id: 'islamic_literature', labelEn: 'Islamic Lit', labelUr: 'اسلامی مواد'),
    (id: 'educational_doc', labelEn: 'Curriculum', labelUr: 'نصاب و دستاویزات'),
    (
      id: 'reference_material',
      labelEn: 'Reference',
      labelUr: 'حوالہ جاتی مواد',
    ),
    (id: 'lecture_notes', labelEn: 'Lecture Notes', labelUr: 'لیکچر نوٹس'),
    (
      id: 'scholarly_article',
      labelEn: 'Articles',
      labelUr: 'مضامین و مقالہ جات',
    ),
  ];

  Future<void> _removeSaved(LibraryDocumentDto doc) async {}

  Future<void> _directDownload(LibraryDocumentDto doc) async {}

  @override
  Widget build(BuildContext context) {
    final savedAsync = ref.watch(savedLibraryDocumentsProvider);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AppSubpageHeader(
          fallbackRoute: widget.fallbackRoute ?? Routes.libraryBrowse,
          titleEn: AppBilingualStrings.savedResources.en,
          titleUr: AppBilingualStrings.savedResources.ur,
        ),
        Expanded(
          child: ColoredBox(
            color: AppColors.surfaceCanvas,
            child: savedAsync.when(
              loading: () => const Center(
                child: CircularProgressIndicator(color: AppColors.primary),
              ),
              error: (err, _) => Center(
                child: Padding(
                  padding: const EdgeInsets.all(AppSpacing.s6),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(
                        Icons.error_outline_rounded,
                        color: AppColors.error,
                        size: 48,
                      ),
                      const SizedBox(height: AppSpacing.s3),
                      Text(
                        'Failed to load saved documents / لوڈ کرنے میں خرابی',
                        style: AppTypography.h4.copyWith(
                          color: AppColors.textPrimary,
                        ),
                      ),
                      const SizedBox(height: AppSpacing.s2),
                      Text(
                        LibraryFeedback.load(err, record: 'saved documents'),
                        style: AppTypography.caption.copyWith(
                          color: AppColors.textSecondary,
                        ),
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: AppSpacing.s4),
                      FilledButton.icon(
                        onPressed: () =>
                            ref.invalidate(savedLibraryDocumentsProvider),
                        style: FilledButton.styleFrom(
                          backgroundColor: AppColors.primary,
                        ),
                        icon: const Icon(Icons.refresh_rounded),
                        label: const Text('Try Again'),
                      ),
                    ],
                  ),
                ),
              ),
              data: (docs) {
                final filtered = docs.where((doc) {
                  if (_selectedCategory != 'all' &&
                      doc.category != _selectedCategory) {
                    return false;
                  }
                  if (_searchQuery.trim().isNotEmpty) {
                    final q = _searchQuery.trim().toLowerCase();
                    final title = doc.title.toLowerCase();
                    final titleUr = (doc.titleUr ?? '').toLowerCase();
                    final author = (doc.authorSource ?? '').toLowerCase();
                    final subject = (doc.subject ?? '').toLowerCase();
                    if (!title.contains(q) &&
                        !titleUr.contains(q) &&
                        !author.contains(q) &&
                        !subject.contains(q)) {
                      return false;
                    }
                  }
                  return true;
                }).toList();

                return RefreshIndicator(
                  color: AppColors.primary,
                  onRefresh: () async {
                    ref.invalidate(savedLibraryDocumentsProvider);
                  },
                  child: ListView(
                    padding: const EdgeInsets.all(AppSpacing.s4),
                    children: [
                      _buildSummaryCard(docs.length),
                      const SizedBox(height: AppSpacing.s4),

                      _buildSearchAndFilters(),
                      const SizedBox(height: AppSpacing.s4),

                      if (filtered.isEmpty)
                        _buildEmptyState(docs.isEmpty)
                      else
                        for (final doc in filtered) ...[
                          _buildSavedDocumentCard(doc),
                          const SizedBox(height: AppSpacing.s3),
                        ],
                    ],
                  ),
                );
              },
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildSummaryCard(int totalCount) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.s4),
      decoration: BoxDecoration(
        color: AppColors.surfaceDefault,
        borderRadius: BorderRadius.circular(AppRadius.lg),
        border: Border.all(color: AppColors.borderDefault),
        boxShadow: AppElevation.restingCard,
      ),
      child: Row(
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: AppColors.primarySubtle,
              borderRadius: BorderRadius.circular(AppRadius.md),
            ),
            child: const Icon(
              Icons.bookmarks_rounded,
              color: AppColors.primary,
              size: 24,
            ),
          ),
          const SizedBox(width: AppSpacing.s3),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '$totalCount Bookmarked Items',
                  style: AppTypography.h4.copyWith(
                    fontWeight: FontWeight.w700,
                    color: AppColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  'Quick access to your saved books & materials / آپ کی محفوظ کردہ کتب',
                  style: AppTypography.caption.copyWith(
                    color: AppColors.textSecondary,
                    fontSize: 11.5,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSearchAndFilters() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        TextField(
          decoration: InputDecoration(
            hintText: 'Search saved books / محفوظ مواد تلاش کریں...',
            prefixIcon: const Icon(Icons.search_rounded, size: 20),
            suffixIcon: _searchQuery.isNotEmpty
                ? IconButton(
                    icon: const Icon(Icons.clear_rounded, size: 18),
                    onPressed: () {
                      setState(() => _searchQuery = '');
                    },
                  )
                : null,
            filled: true,
            fillColor: AppColors.surfaceDefault,
            contentPadding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.s3,
              vertical: AppSpacing.s2,
            ),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(AppRadius.lg),
              borderSide: const BorderSide(color: AppColors.borderDefault),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(AppRadius.lg),
              borderSide: const BorderSide(color: AppColors.borderDefault),
            ),
          ),
          onChanged: (val) {
            setState(() => _searchQuery = val);
          },
        ),
        const SizedBox(height: AppSpacing.s2),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: [
              for (final cat in _categories) ...[
                Padding(
                  padding: const EdgeInsets.only(right: AppSpacing.s2),
                  child: FilterChip(
                    label: Text('${cat.labelEn} (${cat.labelUr})'),
                    selected: _selectedCategory == cat.id,
                    onSelected: (sel) {
                      setState(() {
                        _selectedCategory = sel ? cat.id : 'all';
                      });
                    },
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(AppRadius.md),
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildSavedDocumentCard(LibraryDocumentDto doc) {
    final prefix = widget.detailRoutePrefix ?? '/library';

    return Container(
      padding: const EdgeInsets.all(AppSpacing.s4),
      decoration: BoxDecoration(
        color: AppColors.surfaceDefault,
        borderRadius: BorderRadius.circular(AppRadius.lg),
        border: Border.all(color: AppColors.borderDefault),
        boxShadow: AppElevation.restingCard,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: AppColors.primarySubtle,
                  borderRadius: BorderRadius.circular(AppRadius.md),
                ),
                child: const Icon(
                  Icons.menu_book_rounded,
                  color: AppColors.primary,
                  size: 22,
                ),
              ),
              const SizedBox(width: AppSpacing.s3),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Wrap(
                      spacing: AppSpacing.s1,
                      runSpacing: AppSpacing.s1,
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 6,
                            vertical: 2,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.primary.withValues(alpha: 0.1),
                            borderRadius: BorderRadius.circular(AppRadius.pill),
                          ),
                          child: Text(
                            doc.category.toUpperCase(),
                            style: AppTypography.caption.copyWith(
                              color: AppColors.primary,
                              fontWeight: FontWeight.w700,
                              fontSize: 10,
                            ),
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 6,
                            vertical: 2,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.surfaceCanvas,
                            borderRadius: BorderRadius.circular(AppRadius.pill),
                            border: Border.all(color: AppColors.borderDefault),
                          ),
                          child: Text(
                            doc.language.toUpperCase(),
                            style: AppTypography.caption.copyWith(
                              color: AppColors.textSecondary,
                              fontSize: 9.5,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      doc.title,
                      style: AppTypography.body.copyWith(
                        fontWeight: FontWeight.w700,
                        color: AppColors.textPrimary,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    if (doc.titleUr != null && doc.titleUr!.isNotEmpty) ...[
                      const SizedBox(height: 2),
                      Text(
                        doc.titleUr!,
                        textDirection: TextDirection.rtl,
                        style: AppTypography.bodySmall.copyWith(
                          color: AppColors.textSecondary,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                    if (doc.authorSource != null &&
                        doc.authorSource!.isNotEmpty) ...[
                      const SizedBox(height: 2),
                      Text(
                        'Author: ${doc.authorSource}',
                        style: AppTypography.caption.copyWith(
                          color: AppColors.textTertiary,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              IconButton(
                icon: const Icon(
                  Icons.bookmark_remove_rounded,
                  color: AppColors.primary,
                  size: 22,
                ),
                tooltip: 'Remove from Saved / محفوظ سے ہٹائیں',
                onPressed: () => _removeSaved(doc),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.s3),
          const Divider(height: 1, color: AppColors.borderDefault),
          const SizedBox(height: AppSpacing.s2),
          Wrap(
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: AppSpacing.s2,
            runSpacing: AppSpacing.s2,
            children: [
              Text(
                '${doc.files.length} file${doc.files.length == 1 ? '' : 's'} • ${doc.stats.downloadCount} downloads',
                style: AppTypography.caption.copyWith(
                  color: AppColors.textTertiary,
                ),
              ),
              Wrap(
                spacing: AppSpacing.s2,
                runSpacing: AppSpacing.s1,
                children: [
                  OutlinedButton.icon(
                    onPressed: () {
                      context.go('$prefix/${doc.id}', extra: doc);
                    },
                    style: OutlinedButton.styleFrom(
                      foregroundColor: AppColors.primary,
                      side: const BorderSide(color: AppColors.primary),
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppSpacing.s2,
                        vertical: 4,
                      ),
                      minimumSize: const Size(0, 32),
                      visualDensity: VisualDensity.compact,
                    ),
                    icon: const Icon(Icons.menu_book_rounded, size: 14),
                    label: const Text(
                      'Read',
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  FilledButton.icon(
                    onPressed: () => _directDownload(doc),
                    style: FilledButton.styleFrom(
                      backgroundColor: AppColors.primary,
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppSpacing.s2,
                        vertical: 4,
                      ),
                      minimumSize: const Size(0, 32),
                      visualDensity: VisualDensity.compact,
                    ),
                    icon: const Icon(Icons.download_rounded, size: 14),
                    label: const Text(
                      'Download',
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState(bool isCompletelyEmpty) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.s8),
      decoration: BoxDecoration(
        color: AppColors.surfaceDefault,
        borderRadius: BorderRadius.circular(AppRadius.lg),
        border: Border.all(color: AppColors.borderDefault),
      ),
      child: Column(
        children: [
          const Icon(
            Icons.bookmarks_outlined,
            size: 56,
            color: AppColors.textTertiary,
          ),
          const SizedBox(height: AppSpacing.s3),
          Text(
            isCompletelyEmpty
                ? 'No Saved Documents Yet'
                : 'No Matching Saved Documents',
            style: AppTypography.h4.copyWith(
              fontWeight: FontWeight.w700,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            isCompletelyEmpty
                ? 'کوئی محفوظ دستاویز نہیں ملی'
                : 'تلاش کے مطابق کوئی محفوظ دستاویز نہیں ملی',
            textDirection: TextDirection.rtl,
            style: AppTypography.urduLabel.copyWith(
              color: AppColors.textSecondary,
            ),
          ),
          const SizedBox(height: AppSpacing.s2),
          Text(
            isCompletelyEmpty
                ? 'Bookmark documents from the Digital Library to easily access them later.'
                : 'Try adjusting your search query or category filter.',
            textAlign: TextAlign.center,
            style: AppTypography.caption.copyWith(
              color: AppColors.textTertiary,
            ),
          ),
          if (isCompletelyEmpty) ...[
            const SizedBox(height: AppSpacing.s4),
            FilledButton.icon(
              onPressed: () {
                final browseRoute =
                    widget.fallbackRoute ?? Routes.libraryBrowse;
                context.go(browseRoute);
              },
              style: FilledButton.styleFrom(backgroundColor: AppColors.primary),
              icon: const Icon(Icons.library_books_rounded, size: 16),
              label: const Text('Browse Library'),
            ),
          ],
        ],
      ),
    );
  }
}
