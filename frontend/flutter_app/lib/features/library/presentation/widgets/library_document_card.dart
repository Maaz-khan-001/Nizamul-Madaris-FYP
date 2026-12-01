import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../theme/app_theme_tokens.dart';
import '../../data/models/library_dto.dart';

class LibraryDocumentCard extends ConsumerStatefulWidget {
  const LibraryDocumentCard({
    super.key,
    required this.document,
    this.onTap,
    this.onRead,
    this.onDownload,
    this.onReport,
  });

  final LibraryDocumentDto document;
  final VoidCallback? onTap;
  final VoidCallback? onRead;
  final VoidCallback? onDownload;
  final VoidCallback? onReport;

  @override
  ConsumerState<LibraryDocumentCard> createState() =>
      _LibraryDocumentCardState();
}

class _LibraryDocumentCardState extends ConsumerState<LibraryDocumentCard> {
  late UserInteractionDto _interaction;
  late LibraryStatsDto _stats;

  @override
  void initState() {
    super.initState();
    _interaction = widget.document.userInteraction;
    _stats = widget.document.stats;
  }

  @override
  void didUpdateWidget(covariant LibraryDocumentCard oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.document != widget.document) {
      _interaction = widget.document.userInteraction;
      _stats = widget.document.stats;
    }
  }

  Future<void> _toggleUpvote() async {}

  Future<void> _toggleSave() async {}

  IconData _getCategoryIcon(String category) {
    switch (category) {
      case 'pdf_book':
        return Icons.auto_stories_rounded;
      case 'islamic_literature':
        return Icons.menu_book_rounded;
      case 'educational_doc':
        return Icons.school_rounded;
      case 'reference_material':
        return Icons.collections_bookmark_rounded;
      case 'lecture_notes':
        return Icons.edit_note_rounded;
      case 'scholarly_article':
        return Icons.article_rounded;
      default:
        return Icons.library_books_rounded;
    }
  }

  Color _getCategoryColor(String category) {
    switch (category) {
      case 'pdf_book':
        return AppColors.primary;
      case 'islamic_literature':
        return const Color(0xFF0F766E);
      case 'educational_doc':
        return const Color(0xFF1D4ED8);
      case 'reference_material':
        return const Color(0xFF6D28D9);
      case 'lecture_notes':
        return const Color(0xFFB45309);
      case 'scholarly_article':
        return const Color(0xFF0369A1);
      default:
        return AppColors.primary;
    }
  }

  @override
  Widget build(BuildContext context) {
    final doc = widget.document;
    final catColor = _getCategoryColor(doc.category);
    final hasFiles = doc.files.isNotEmpty;
    final primaryFile = hasFiles ? doc.files.first : null;

    return Container(
      decoration: BoxDecoration(
        color: AppColors.surfaceDefault,
        borderRadius: BorderRadius.circular(AppRadius.xl),
        border: Border.all(color: AppColors.borderDefault),
        boxShadow: AppElevation.restingCard,
      ),
      clipBehavior: Clip.antiAlias,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: widget.onTap,
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.s4),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Wrap(
                  crossAxisAlignment: WrapCrossAlignment.center,
                  spacing: AppSpacing.s2,
                  runSpacing: AppSpacing.s1,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppSpacing.s2,
                        vertical: 3,
                      ),
                      decoration: BoxDecoration(
                        color: catColor.withValues(alpha: 0.12),
                        borderRadius: BorderRadius.circular(AppRadius.pill),
                        border: Border.all(
                          color: catColor.withValues(alpha: 0.3),
                        ),
                      ),
                      child: Wrap(
                        crossAxisAlignment: WrapCrossAlignment.center,
                        spacing: 4,
                        runSpacing: 2,
                        children: [
                          Icon(
                            _getCategoryIcon(doc.category),
                            size: 13,
                            color: catColor,
                          ),
                          Text(
                            doc.categoryShortLabel,
                            style: AppTypography.caption.copyWith(
                              color: catColor,
                              fontWeight: FontWeight.w700,
                              fontSize: 11,
                            ),
                          ),
                        ],
                      ),
                    ),
                    if (doc.language == 'ur')
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 6,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.surfaceSunken,
                          borderRadius: BorderRadius.circular(AppRadius.pill),
                        ),
                        child: const Text(
                          'اردو',
                          style: TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.w600,
                            color: AppColors.textSecondary,
                          ),
                        ),
                      ),
                    IconButton(
                      icon: Icon(
                        _interaction.isSaved
                            ? Icons.bookmark_rounded
                            : Icons.bookmark_outline_rounded,
                        color: _interaction.isSaved
                            ? AppColors.primary
                            : AppColors.textSecondary,
                        size: 20,
                      ),
                      tooltip: _interaction.isSaved ? 'Saved' : 'Save Document',
                      onPressed: _toggleSave,
                      constraints: const BoxConstraints(
                        minWidth: 32,
                        minHeight: 32,
                      ),
                      padding: EdgeInsets.zero,
                    ),
                    if (widget.onReport != null)
                      PopupMenuButton<String>(
                        icon: const Icon(
                          Icons.more_vert_rounded,
                          size: 18,
                          color: AppColors.textSecondary,
                        ),
                        tooltip: 'Options',
                        onSelected: (val) {
                          if (val == 'report' && widget.onReport != null) {
                            widget.onReport!();
                          }
                        },
                        itemBuilder: (ctx) => [
                          const PopupMenuItem(
                            value: 'report',
                            child: Row(
                              children: [
                                Icon(
                                  Icons.flag_outlined,
                                  size: 16,
                                  color: AppColors.error,
                                ),
                                SizedBox(width: 8),
                                Text('Report Content / شکایت درج کریں'),
                              ],
                            ),
                          ),
                        ],
                      ),
                  ],
                ),
                const SizedBox(height: AppSpacing.s2),

                Padding(
                  padding: const EdgeInsets.only(bottom: AppSpacing.s2),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        doc.displayTitle,
                        style: AppTypography.bodySmall.copyWith(
                          fontWeight: FontWeight.w700,
                          fontSize: 14,
                          color: AppColors.textPrimary,
                        ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                      if (doc.titleEn != null &&
                          doc.titleEn!.isNotEmpty &&
                          doc.titleEn != doc.titleUr) ...[
                        const SizedBox(height: 2),
                        Text(
                          doc.titleEn!,
                          style: AppTypography.caption.copyWith(
                            color: AppColors.textSecondary,
                            fontSize: 11,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                      const SizedBox(height: AppSpacing.s1),

                      Row(
                        children: [
                          if (doc.authorSource != null &&
                              doc.authorSource!.isNotEmpty) ...[
                            const Icon(
                              Icons.person_outline_rounded,
                              size: 13,
                              color: AppColors.textSecondary,
                            ),
                            const SizedBox(width: 4),
                            Expanded(
                              child: Text(
                                doc.authorSource!,
                                style: AppTypography.caption.copyWith(
                                  color: AppColors.textSecondary,
                                  fontWeight: FontWeight.w500,
                                  fontSize: 11,
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          ] else ...[
                            const Icon(
                              Icons.account_balance_outlined,
                              size: 13,
                              color: AppColors.textSecondary,
                            ),
                            const SizedBox(width: 4),
                            Expanded(
                              child: Text(
                                doc.uploaderName ?? 'Nizam-ul-Madaris',
                                style: AppTypography.caption.copyWith(
                                  color: AppColors.textSecondary,
                                  fontSize: 11,
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          ],
                          if (primaryFile != null)
                            Text(
                              primaryFile.formattedSize,
                              style: AppTypography.caption.copyWith(
                                color: AppColors.textTertiary,
                                fontSize: 10,
                              ),
                            ),
                        ],
                      ),
                    ],
                  ),
                ),

                const Divider(height: 1, color: AppColors.borderDefault),
                const SizedBox(height: AppSpacing.s2),
                Wrap(
                  alignment: WrapAlignment.spaceBetween,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  spacing: AppSpacing.s2,
                  runSpacing: AppSpacing.s2,
                  children: [
                    Wrap(
                      spacing: AppSpacing.s2,
                      runSpacing: AppSpacing.s2,
                      children: [
                        InkWell(
                          onTap: _toggleUpvote,
                          borderRadius: BorderRadius.circular(AppRadius.md),
                          child: Padding(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 4,
                              vertical: 4,
                            ),
                            child: Row(
                              children: [
                                Icon(
                                  _interaction.isUpvoted
                                      ? Icons.thumb_up_rounded
                                      : Icons.thumb_up_outlined,
                                  size: 15,
                                  color: _interaction.isUpvoted
                                      ? AppColors.primary
                                      : AppColors.textSecondary,
                                ),
                                const SizedBox(width: 4),
                                Text(
                                  '${_stats.upvoteCount}',
                                  style: AppTypography.caption.copyWith(
                                    fontWeight: FontWeight.w600,
                                    color: _interaction.isUpvoted
                                        ? AppColors.primary
                                        : AppColors.textSecondary,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),

                        Row(
                          children: [
                            const Icon(
                              Icons.download_rounded,
                              size: 15,
                              color: AppColors.textSecondary,
                            ),
                            const SizedBox(width: 4),
                            Text(
                              '${_stats.downloadCount}',
                              style: AppTypography.caption.copyWith(
                                color: AppColors.textSecondary,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),

                    Wrap(
                      spacing: AppSpacing.s2,
                      runSpacing: AppSpacing.s2,
                      children: [
                        OutlinedButton(
                          onPressed: widget.onRead,
                          style: OutlinedButton.styleFrom(
                            foregroundColor: AppColors.primary,
                            padding: const EdgeInsets.symmetric(
                              horizontal: AppSpacing.s2,
                              vertical: 6,
                            ),
                            minimumSize: const Size(0, 32),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(AppRadius.md),
                            ),
                          ),
                          child: const Text(
                            'Read',
                            style: TextStyle(fontSize: 12),
                          ),
                        ),

                        FilledButton.tonalIcon(
                          onPressed: widget.onDownload,
                          style: FilledButton.styleFrom(
                            padding: const EdgeInsets.symmetric(
                              horizontal: AppSpacing.s2,
                              vertical: 6,
                            ),
                            minimumSize: const Size(0, 32),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(AppRadius.md),
                            ),
                          ),
                          icon: const Icon(Icons.download_rounded, size: 14),
                          label: const Text(
                            'Download',
                            style: TextStyle(fontSize: 12),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
