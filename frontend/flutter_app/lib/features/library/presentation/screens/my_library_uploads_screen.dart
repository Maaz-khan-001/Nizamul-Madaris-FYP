import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../app/route_guards.dart';
import '../../../../localization/app_strings.dart';
import '../../../../core/utils/date_formatter.dart';
import '../../../../shared/widgets/ui/ui.dart';
import '../../../../theme/app_theme_tokens.dart';
import '../../../../shared/widgets/navigation/app_subpage_header.dart';
import '../../data/models/library_dto.dart';
import '../providers/library_providers.dart';
import '../library_feedback.dart';

class MyLibraryUploadsScreen extends ConsumerStatefulWidget {
  const MyLibraryUploadsScreen({
    super.key,
    this.fallbackRoute = Routes.libraryBrowse,
  });

  final String fallbackRoute;

  @override
  ConsumerState<MyLibraryUploadsScreen> createState() =>
      _MyLibraryUploadsScreenState();
}

class _MyLibraryUploadsScreenState
    extends ConsumerState<MyLibraryUploadsScreen> {
  String _searchQuery = '';
  String _selectedStatus = 'all';
  String _sortBy = 'newest';

  @override
  Widget build(BuildContext context) {
    final uploadsAsync = ref.watch(myLibraryUploadsProvider);

    return Scaffold(
      backgroundColor: AppColors.surfaceSunken,
      body: Column(
        children: [
          AppSubpageHeader(
            fallbackRoute: widget.fallbackRoute,
            titleEn: AppBilingualStrings.myUploads.en,
            titleUr: AppBilingualStrings.myUploads.ur,
          ),
          Padding(
            padding: const EdgeInsets.all(AppSpacing.s4),
            child: SizedBox(
              width: double.infinity,
              child: FilledButton.icon(
                onPressed: () => _openUploadSheet(context),
                style: FilledButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(AppRadius.lg),
                  ),
                  padding: const EdgeInsets.symmetric(vertical: AppSpacing.s3),
                  minimumSize: const Size.fromHeight(
                    AppDimensions.touchTargetMin,
                  ),
                ),
                icon: const Icon(Icons.upload_file_rounded, size: 18),
                label: const Text(
                  'Upload a document',
                  style: TextStyle(fontWeight: FontWeight.w700),
                ),
              ),
            ),
          ),
          Expanded(
            child: uploadsAsync.when(
              data: (documents) => _buildBody(context, documents),
              loading: () => const Center(
                child: CircularProgressIndicator(color: AppColors.primary),
              ),
              error: (err, _) => Center(
                child: AppEmptyState(
                  title: 'Failed to load uploads',
                  subtitle: LibraryFeedback.load(err, record: 'uploads'),
                  actionLabel: 'Retry',
                  onAction: () => ref.refresh(myLibraryUploadsProvider),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBody(BuildContext context, List<LibraryDocumentDto> documents) {
    final filtered = documents.where((doc) {
      if (_selectedStatus != 'all' &&
          doc.status.toLowerCase() != _selectedStatus.toLowerCase()) {
        return false;
      }
      if (_searchQuery.isNotEmpty) {
        final query = _searchQuery.toLowerCase();
        final matchTitle = doc.title.toLowerCase().contains(query);
        final matchUr = doc.titleUr?.contains(_searchQuery) ?? false;
        final matchAuthor =
            doc.authorSource?.toLowerCase().contains(query) ?? false;
        if (!matchTitle && !matchUr && !matchAuthor) return false;
      }
      return true;
    }).toList();
    filtered.sort((a, b) {
      switch (_sortBy) {
        case 'downloads':
          return b.stats.downloadCount.compareTo(a.stats.downloadCount);
        case 'rating':
          return b.stats.netScore.compareTo(a.stats.netScore);
        default:
          return (b.createdAt ?? DateTime.fromMillisecondsSinceEpoch(0))
              .compareTo(a.createdAt ?? DateTime.fromMillisecondsSinceEpoch(0));
      }
    });

    final totalUploads = documents.length;
    final totalDownloads = documents.fold<int>(
      0,
      (sum, d) => sum + d.stats.downloadCount,
    );
    final totalUpvotes = documents.fold<int>(
      0,
      (sum, d) => sum + d.stats.upvoteCount,
    );

    return RefreshIndicator(
      color: AppColors.primary,
      onRefresh: () async {
        ref.invalidate(myLibraryUploadsProvider);
      },
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.all(AppSpacing.s4),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildKpiRow(
              totalUploads: totalUploads,
              totalDownloads: totalDownloads,
              totalUpvotes: totalUpvotes,
            ),
            const SizedBox(height: AppSpacing.s4),

            _buildFilterRow(),
            const SizedBox(height: AppSpacing.s4),

            if (filtered.isEmpty) ...[
              AppEmptyState(
                title: documents.isEmpty
                    ? 'No Uploaded Documents Yet'
                    : 'No Matching Documents',
                subtitle: documents.isEmpty
                    ? 'You have not uploaded any books, articles, or lecture notes yet.'
                    : 'Try changing your search keywords or status filter.',
                actionLabel: documents.isEmpty
                    ? 'Upload Your First Document'
                    : 'Clear Filters',
                onAction: () {
                  if (documents.isEmpty) {
                    _openUploadSheet(context);
                  } else {
                    setState(() {
                      _searchQuery = '';
                      _selectedStatus = 'all';
                    });
                  }
                },
              ),
            ] else ...[
              ListView.separated(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: filtered.length,
                separatorBuilder: (_, _) =>
                    const SizedBox(height: AppSpacing.s3),
                itemBuilder: (context, index) {
                  final doc = filtered[index];
                  return _buildUploadCard(context, doc);
                },
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildKpiRow({
    required int totalUploads,
    required int totalDownloads,
    required int totalUpvotes,
  }) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final textScale = MediaQuery.textScalerOf(context).scale(1);
        final isWide = constraints.maxWidth >= 600 && textScale <= 1.3;

        final uploadsCard = _buildKpiCard(
          title: 'Total Uploads',
          titleUrdu: 'کل اپلوڈز',
          badgeText: 'Live',
          badgeTextUrdu: 'شائع شدہ',
          value: '$totalUploads',
          icon: Icons.cloud_upload_rounded,
          color: AppColors.primary,
          isWide: isWide,
        );

        final downloadsCard = _buildKpiCard(
          title: 'Total Downloads',
          titleUrdu: 'ڈاؤنلوڈز',
          badgeText: 'Reads',
          badgeTextUrdu: 'مطالعہ',
          value: '$totalDownloads',
          icon: Icons.download_rounded,
          color: const Color(0xFF0284C7),
          isWide: isWide,
        );

        final upvotesCard = _buildKpiCard(
          title: 'Total Upvotes',
          titleUrdu: 'پسندیدگی',
          badgeText: 'Likes',
          badgeTextUrdu: 'پسند',
          value: '$totalUpvotes',
          icon: Icons.thumb_up_rounded,
          color: const Color(0xFFE76F51),
          isWide: isWide,
        );

        return Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(child: uploadsCard),
            SizedBox(width: isWide ? AppSpacing.s3 : AppSpacing.s2),
            Expanded(child: downloadsCard),
            SizedBox(width: isWide ? AppSpacing.s3 : AppSpacing.s2),
            Expanded(child: upvotesCard),
          ],
        );
      },
    );
  }

  Widget _buildKpiCard({
    required String title,
    required String titleUrdu,
    required String badgeText,
    required String badgeTextUrdu,
    required String value,
    required IconData icon,
    required Color color,
    required bool isWide,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.surfaceDefault,
        borderRadius: BorderRadius.circular(AppRadius.lg),
        border: Border.all(color: color.withValues(alpha: 0.22), width: 1.2),
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [AppColors.surfaceDefault, color.withValues(alpha: 0.04)],
        ),
        boxShadow: [
          BoxShadow(
            color: color.withValues(alpha: 0.07),
            blurRadius: 10,
            offset: const Offset(0, 3),
          ),
          ...AppElevation.restingCard,
        ],
      ),
      clipBehavior: Clip.antiAlias,
      child: Stack(
        children: [
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            child: Container(
              height: 3.5,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [color, color.withValues(alpha: 0.45)],
                ),
              ),
            ),
          ),
          Padding(
            padding: EdgeInsets.symmetric(
              horizontal: isWide ? AppSpacing.s4 : 10,
              vertical: isWide ? AppSpacing.s4 : 10,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                const SizedBox(height: 2),

                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Container(
                      width: isWide ? 38 : 30,
                      height: isWide ? 38 : 30,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: color.withValues(alpha: 0.12),
                        borderRadius: BorderRadius.circular(AppRadius.md),
                        border: Border.all(
                          color: color.withValues(alpha: 0.2),
                          width: 1,
                        ),
                      ),
                      child: Icon(icon, size: isWide ? 20 : 16, color: color),
                    ),
                    if (isWide)
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 3,
                        ),
                        decoration: BoxDecoration(
                          color: color.withValues(alpha: 0.09),
                          borderRadius: BorderRadius.circular(AppRadius.pill),
                        ),
                        child: Text(
                          '$badgeText • $badgeTextUrdu',
                          style: TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.w700,
                            color: color,
                          ),
                        ),
                      ),
                  ],
                ),
                SizedBox(height: isWide ? AppSpacing.s3 : 8),

                FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.centerLeft,
                  child: Text(
                    value,
                    style: TextStyle(
                      fontSize: isWide ? 26 : 20,
                      fontWeight: FontWeight.w900,
                      color: AppColors.textPrimary,
                      letterSpacing: -0.5,
                      height: 1.1,
                    ),
                  ),
                ),
                SizedBox(height: isWide ? 6 : 4),

                Text(
                  title,
                  style: TextStyle(
                    fontSize: isWide ? 13 : 11,
                    fontWeight: FontWeight.w700,
                    color: AppColors.textPrimary,
                    height: 1.2,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),

                Text(
                  titleUrdu,
                  style: TextStyle(
                    fontSize: isWide ? 11 : 10,
                    fontWeight: FontWeight.w500,
                    color: AppColors.textSecondary,
                    height: 1.2,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFilterRow() {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.s3),
      decoration: BoxDecoration(
        color: AppColors.surfaceDefault,
        borderRadius: BorderRadius.circular(AppRadius.lg),
        border: Border.all(color: AppColors.borderDefault),
      ),
      child: Column(
        children: [
          TextField(
            onChanged: (val) => setState(() => _searchQuery = val),
            decoration: InputDecoration(
              hintText:
                  'Search title, author, or keywords... / عنوان یا مصنف تلاش کریں',
              hintStyle: AppTypography.bodySmall.copyWith(
                color: AppColors.textTertiary,
              ),
              prefixIcon: const Icon(
                Icons.search_rounded,
                color: AppColors.primary,
                size: 20,
              ),
              suffixIcon: _searchQuery.isNotEmpty
                  ? IconButton(
                      icon: const Icon(Icons.clear_rounded, size: 18),
                      onPressed: () => setState(() => _searchQuery = ''),
                    )
                  : null,
              contentPadding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.s3,
                vertical: AppSpacing.s2,
              ),
              filled: true,
              fillColor: AppColors.surfaceCanvas,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(AppRadius.md),
                borderSide: const BorderSide(color: AppColors.borderDefault),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(AppRadius.md),
                borderSide: const BorderSide(color: AppColors.borderDefault),
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.s2),

          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                _buildStatusChip('all', 'All / تمام'),
                _buildStatusChip('published', 'Published / شائع شدہ'),
                const SizedBox(width: AppSpacing.s2),
                _buildSortChip('newest', 'Newest', Icons.schedule_rounded),
                _buildSortChip(
                  'downloads',
                  'Most downloaded',
                  Icons.download_rounded,
                ),
                _buildSortChip(
                  'rating',
                  'Highest rated',
                  Icons.thumb_up_alt_outlined,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatusChip(String status, String label) {
    final selected = _selectedStatus == status;
    return Padding(
      padding: const EdgeInsets.only(right: 6),
      child: ChoiceChip(
        label: Text(
          label,
          style: TextStyle(
            fontSize: 11,
            fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
            color: selected ? Colors.white : AppColors.textSecondary,
          ),
        ),
        selected: selected,
        backgroundColor: AppColors.surfaceCanvas,
        onSelected: (val) {
          if (val) setState(() => _selectedStatus = status);
        },
      ),
    );
  }

  Widget _buildSortChip(String value, String label, IconData icon) {
    final selected = _sortBy == value;
    return Padding(
      padding: const EdgeInsets.only(right: 6),
      child: ChoiceChip(
        avatar: Icon(
          icon,
          size: 14,
          color: selected ? Colors.white : AppColors.textSecondary,
        ),
        label: Text(
          label,
          style: TextStyle(
            fontSize: 11,
            fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
            color: selected ? Colors.white : AppColors.textSecondary,
          ),
        ),
        selected: selected,
        backgroundColor: AppColors.surfaceCanvas,
        onSelected: (_) => setState(() => _sortBy = value),
      ),
    );
  }

  Widget _buildUploadCard(BuildContext context, LibraryDocumentDto doc) {
    final statusColor = _getStatusColor(doc.status);
    final statusLabel = _getStatusLabel(doc.status);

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
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: AppColors.primarySubtle,
                  borderRadius: BorderRadius.circular(AppRadius.md),
                ),
                child: const Icon(
                  Icons.menu_book_rounded,
                  color: AppColors.primary,
                  size: 24,
                ),
              ),
              const SizedBox(width: AppSpacing.s3),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Wrap(
                      alignment: WrapAlignment.spaceBetween,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      spacing: AppSpacing.s2,
                      runSpacing: AppSpacing.s1,
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: AppSpacing.s2,
                            vertical: 2,
                          ),
                          decoration: BoxDecoration(
                            color: statusColor.withValues(alpha: 0.12),
                            borderRadius: BorderRadius.circular(AppRadius.pill),
                          ),
                          child: Text(
                            statusLabel,
                            style: AppTypography.caption.copyWith(
                              color: statusColor,
                              fontWeight: FontWeight.w700,
                              fontSize: 11,
                            ),
                          ),
                        ),
                        if (doc.createdAt != null)
                          Text(
                            AppDateFormatter.formatDate(doc.createdAt!),
                            style: AppTypography.caption.copyWith(
                              color: AppColors.textTertiary,
                              fontSize: 11,
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      doc.title,
                      style: AppTypography.h4.copyWith(
                        fontWeight: FontWeight.w700,
                        color: AppColors.textPrimary,
                      ),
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
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.s3),

          Wrap(
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: AppSpacing.s2,
            runSpacing: AppSpacing.s2,
            children: [
              Wrap(
                spacing: AppSpacing.s3,
                children: [
                  Wrap(
                    crossAxisAlignment: WrapCrossAlignment.center,
                    spacing: 4,
                    children: [
                      const Icon(
                        Icons.download_rounded,
                        size: 14,
                        color: AppColors.textSecondary,
                      ),
                      Text(
                        '${doc.stats.downloadCount} downloads',
                        style: AppTypography.caption.copyWith(
                          color: AppColors.textSecondary,
                          fontSize: 11,
                        ),
                      ),
                    ],
                  ),
                  Wrap(
                    crossAxisAlignment: WrapCrossAlignment.center,
                    spacing: 4,
                    children: [
                      const Icon(
                        Icons.thumb_up_alt_outlined,
                        size: 14,
                        color: AppColors.textSecondary,
                      ),
                      Text(
                        '${doc.stats.netScore} score',
                        style: AppTypography.caption.copyWith(
                          color: AppColors.textSecondary,
                          fontSize: 11,
                        ),
                      ),
                    ],
                  ),
                  Wrap(
                    crossAxisAlignment: WrapCrossAlignment.center,
                    spacing: 4,
                    children: [
                      const Icon(
                        Icons.attachment_rounded,
                        size: 14,
                        color: AppColors.textSecondary,
                      ),
                      Text(
                        '${doc.files.length} files',
                        style: AppTypography.caption.copyWith(
                          color: AppColors.textSecondary,
                          fontSize: 11,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
              Wrap(
                spacing: AppSpacing.s2,
                runSpacing: AppSpacing.s1,
                children: [
                  OutlinedButton.icon(
                    onPressed: () => _readDocument(context, doc),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: AppColors.primary,
                      side: const BorderSide(color: AppColors.primary),
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppSpacing.s2,
                        vertical: 4,
                      ),
                      minimumSize: const Size(0, 32),
                    ),
                    label: const Text('Read', style: TextStyle(fontSize: 11)),
                  ),
                  IconButton(
                    icon: const Icon(Icons.delete_outline_rounded, size: 18),
                    color: AppColors.error,
                    tooltip: 'Delete upload / حذف کریں',
                    onPressed: () => _confirmDelete(context, doc),
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }

  void _openUploadSheet(BuildContext context) {}

  Future<void> _readDocument(
    BuildContext context,
    LibraryDocumentDto document,
  ) async {}

  Future<void> _confirmDelete(
    BuildContext context,
    LibraryDocumentDto doc,
  ) async {}

  Color _getStatusColor(String status) {
    switch (status.toLowerCase()) {
      case 'published':
        return AppColors.success;
      case 'under_review':
      case 'pending':
        return AppColors.warning;
      case 'draft':
        return AppColors.textSecondary;
      case 'rejected':
        return AppColors.error;
      case 'archived':
        return AppColors.textTertiary;
      default:
        return AppColors.primary;
    }
  }

  String _getStatusLabel(String status) {
    return '';
  }
}
