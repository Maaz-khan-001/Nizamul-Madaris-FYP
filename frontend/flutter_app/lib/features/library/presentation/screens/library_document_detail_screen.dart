import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../app/route_guards.dart';
import '../../../../localization/app_strings.dart';
import '../../../../core/utils/date_formatter.dart';
import '../../../../theme/app_theme_tokens.dart';
import '../../../../shared/widgets/navigation/app_subpage_header.dart';
import '../../data/models/library_dto.dart';
import '../providers/library_providers.dart';
import '../library_feedback.dart';

class LibraryDocumentDetailScreen extends ConsumerStatefulWidget {
  const LibraryDocumentDetailScreen({
    super.key,
    required this.documentId,
    this.initialDocument,
    this.fallbackRoute = Routes.libraryBrowse,
  });

  final String documentId;
  final LibraryDocumentDto? initialDocument;
  final String fallbackRoute;

  @override
  ConsumerState<LibraryDocumentDetailScreen> createState() =>
      _LibraryDocumentDetailScreenState();
}

class _LibraryDocumentDetailScreenState
    extends ConsumerState<LibraryDocumentDetailScreen> {
  late LibraryDocumentDto? _doc = widget.initialDocument;
  bool _isActionInProgress = false;

  @override
  Widget build(BuildContext context) {
    final detailAsync = ref.watch(
      libraryDocumentDetailProvider(widget.documentId),
    );

    return Scaffold(
      backgroundColor: AppColors.surfaceSunken,
      body: Column(
        children: [
          AppSubpageHeader(
            fallbackRoute: widget.fallbackRoute,
            titleEn: _doc == null
                ? AppBilingualStrings.documentDetails.en
                : _englishTitle(_doc!),
            titleUr: _doc == null
                ? AppBilingualStrings.documentDetails.ur
                : _urduTitle(_doc!),
          ),
          Expanded(
            child: detailAsync.when(
              data: (doc) {
                _doc = doc;
                return _buildContent(context, doc);
              },
              loading: () {
                if (_doc != null) {
                  return _buildContent(context, _doc!);
                }
                return const Center(
                  child: CircularProgressIndicator(color: AppColors.primary),
                );
              },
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
                        'Failed to load document / لوڈ کرنے میں خرابی',
                        style: AppTypography.h4.copyWith(
                          color: AppColors.textPrimary,
                        ),
                      ),
                      const SizedBox(height: AppSpacing.s2),
                      Text(
                        LibraryFeedback.load(err, record: 'document'),
                        style: AppTypography.caption.copyWith(
                          color: AppColors.textSecondary,
                        ),
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: AppSpacing.s4),
                      FilledButton.icon(
                        onPressed: () => ref.invalidate(
                          libraryDocumentDetailProvider(widget.documentId),
                        ),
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
            ),
          ),
        ],
      ),
    );
  }

  String _englishTitle(LibraryDocumentDto doc) {
    final english = doc.titleEn?.trim() ?? '';
    return english.isNotEmpty ? english : doc.title;
  }

  String? _urduTitle(LibraryDocumentDto doc) {
    final urdu = doc.titleUr?.trim() ?? '';
    return urdu.isNotEmpty && urdu != _englishTitle(doc) ? urdu : null;
  }

  Widget _buildContent(BuildContext context, LibraryDocumentDto doc) {
    return RefreshIndicator(
      color: AppColors.primary,
      onRefresh: () async {
        ref.invalidate(libraryDocumentDetailProvider(widget.documentId));
      },
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.all(AppSpacing.s4),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildHeroAndDescriptionCard(context, doc),
            const SizedBox(height: AppSpacing.s3),

            _buildEngagementBar(context, doc),
            const SizedBox(height: AppSpacing.s3),

            _buildFilesAndSpecsCard(context, doc),
          ],
        ),
      ),
    );
  }

  Widget _buildHeroAndDescriptionCard(
    BuildContext context,
    LibraryDocumentDto doc,
  ) {
    final catColor = _getCategoryColor(doc.category);
    final catLabel = _getCategoryLabel(doc.category);
    final desc = doc.description ?? doc.descriptionUr ?? doc.descriptionEn;

    return Container(
      width: double.infinity,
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
                  color: catColor.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(AppRadius.md),
                ),
                child: Icon(
                  _getCategoryIcon(doc.category),
                  color: catColor,
                  size: 24,
                ),
              ),
              const SizedBox(width: AppSpacing.s3),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Wrap(
                      spacing: AppSpacing.s2,
                      runSpacing: AppSpacing.s1,
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 2,
                          ),
                          decoration: BoxDecoration(
                            color: catColor.withValues(alpha: 0.1),
                            borderRadius: BorderRadius.circular(AppRadius.pill),
                          ),
                          child: Text(
                            catLabel,
                            style: AppTypography.caption.copyWith(
                              color: catColor,
                              fontWeight: FontWeight.w600,
                              fontSize: 10.5,
                            ),
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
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
                              fontSize: 10,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.s1),
                    Text(
                      _englishTitle(doc),
                      style: AppTypography.h4.copyWith(
                        fontWeight: FontWeight.w700,
                        color: AppColors.textPrimary,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    if (_urduTitle(doc) != null) ...[
                      const SizedBox(height: 2),
                      Text(
                        _urduTitle(doc)!,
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
          if (doc.authorSource != null && doc.authorSource!.isNotEmpty) ...[
            const SizedBox(height: AppSpacing.s3),
            Container(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.s3,
                vertical: AppSpacing.s2,
              ),
              decoration: BoxDecoration(
                color: AppColors.surfaceCanvas,
                borderRadius: BorderRadius.circular(AppRadius.md),
                border: Border.all(color: AppColors.borderDefault),
              ),
              child: Wrap(
                crossAxisAlignment: WrapCrossAlignment.center,
                spacing: AppSpacing.s2,
                runSpacing: AppSpacing.s1,
                children: [
                  const Icon(
                    Icons.person_outline_rounded,
                    size: 15,
                    color: AppColors.textSecondary,
                  ),
                  Text(
                    'Author / Source: ',
                    style: AppTypography.caption.copyWith(
                      color: AppColors.textTertiary,
                      fontSize: 11,
                    ),
                  ),
                  Text(
                    doc.authorSource!,
                    style: AppTypography.bodySmall.copyWith(
                      fontWeight: FontWeight.w600,
                      color: AppColors.textPrimary,
                      fontSize: 12,
                    ),
                    softWrap: true,
                  ),
                ],
              ),
            ),
          ],
          const SizedBox(height: AppSpacing.s3),
          const Divider(height: 1, color: AppColors.borderDefault),
          const SizedBox(height: AppSpacing.s3),
          Text(
            'OVERVIEW & DESCRIPTION / خلاصہ',
            style: AppTypography.caption.copyWith(
              color: AppColors.textTertiary,
              fontWeight: FontWeight.w700,
              letterSpacing: 0.5,
            ),
          ),
          const SizedBox(height: AppSpacing.s2),
          if (desc != null && desc.isNotEmpty) ...[
            Text(
              desc,
              style: AppTypography.bodySmall.copyWith(
                color: AppColors.textPrimary,
                height: 1.5,
              ),
            ),
          ] else ...[
            Text(
              'No extended description available for this document.',
              style: AppTypography.caption.copyWith(
                color: AppColors.textTertiary,
                fontStyle: FontStyle.italic,
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildEngagementBar(BuildContext context, LibraryDocumentDto doc) {
    final interaction = doc.userInteraction;
    final isUpvoted = interaction.isUpvoted;
    final isDownvoted = interaction.isDownvoted;
    final isSaved = interaction.isSaved;

    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.s3,
        vertical: AppSpacing.s2,
      ),
      decoration: BoxDecoration(
        color: AppColors.surfaceDefault,
        borderRadius: BorderRadius.circular(AppRadius.lg),
        border: Border.all(color: AppColors.borderDefault),
        boxShadow: AppElevation.restingCard,
      ),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final isNarrow =
              constraints.maxWidth < 380 ||
              MediaQuery.textScalerOf(context).scale(1) > 1.3;

          final voteGroup = Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              IconButton.filledTonal(
                icon: Icon(
                  isUpvoted
                      ? Icons.thumb_up_alt_rounded
                      : Icons.thumb_up_alt_outlined,
                  size: 16,
                  color: isUpvoted
                      ? AppColors.primary
                      : AppColors.textSecondary,
                ),
                style: IconButton.styleFrom(
                  backgroundColor: isUpvoted
                      ? AppColors.primarySubtle
                      : AppColors.surfaceCanvas,
                  padding: const EdgeInsets.all(6),
                  minimumSize: const Size(34, 34),
                ),
                onPressed: _isActionInProgress ? null : () => _vote(doc, 1),
                tooltip: 'Upvote',
              ),
              const SizedBox(width: 4),
              Text(
                '${doc.stats.netScore}',
                style: AppTypography.bodySmall.copyWith(
                  fontWeight: FontWeight.w700,
                  color: doc.stats.netScore >= 0
                      ? AppColors.primary
                      : AppColors.error,
                ),
              ),
              const SizedBox(width: 4),
              IconButton.filledTonal(
                icon: Icon(
                  isDownvoted
                      ? Icons.thumb_down_alt_rounded
                      : Icons.thumb_down_alt_outlined,
                  size: 16,
                  color: isDownvoted
                      ? AppColors.error
                      : AppColors.textSecondary,
                ),
                style: IconButton.styleFrom(
                  backgroundColor: isDownvoted
                      ? AppColors.error.withValues(alpha: 0.1)
                      : AppColors.surfaceCanvas,
                  padding: const EdgeInsets.all(6),
                  minimumSize: const Size(34, 34),
                ),
                onPressed: _isActionInProgress ? null : () => _vote(doc, -1),
                tooltip: 'Downvote',
              ),
              const SizedBox(width: 4),
              IconButton(
                icon: const Icon(
                  Icons.flag_outlined,
                  size: 16,
                  color: AppColors.textTertiary,
                ),
                style: IconButton.styleFrom(
                  padding: const EdgeInsets.all(6),
                  minimumSize: const Size(32, 32),
                ),
                tooltip: 'Report Document / شکایت درج کریں',
                onPressed: () => _showReportSheet(doc),
              ),
            ],
          );

          final saveBtn = OutlinedButton.icon(
            onPressed: _isActionInProgress ? null : () => _toggleSave(doc),
            style: OutlinedButton.styleFrom(
              foregroundColor: isSaved
                  ? AppColors.primary
                  : AppColors.textSecondary,
              side: BorderSide(
                color: isSaved ? AppColors.primary : AppColors.borderDefault,
              ),
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.s2,
                vertical: 6,
              ),
              minimumSize: const Size(0, 34),
            ),
            icon: Icon(
              isSaved ? Icons.bookmark_rounded : Icons.bookmark_border_rounded,
              size: 16,
            ),
            label: Text(
              isSaved ? 'Saved' : 'Save',
              style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 12),
            ),
          );

          final downloadBtn = doc.files.isNotEmpty
              ? FilledButton.icon(
                  onPressed: () => _downloadFile(context, doc.files.first, doc),
                  style: FilledButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.s3,
                      vertical: 6,
                    ),
                    minimumSize: const Size(0, 34),
                  ),
                  icon: const Icon(Icons.download_rounded, size: 16),
                  label: Text(
                    'Download (${doc.stats.downloadCount})',
                    style: const TextStyle(
                      fontWeight: FontWeight.w700,
                      fontSize: 12,
                    ),
                  ),
                )
              : null;

          if (isNarrow) {
            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                voteGroup,
                const SizedBox(height: AppSpacing.s2),
                Align(
                  alignment: AlignmentDirectional.centerStart,
                  child: saveBtn,
                ),
                if (downloadBtn != null) ...[
                  const SizedBox(height: AppSpacing.s2),
                  downloadBtn,
                ],
              ],
            );
          }

          return Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              voteGroup,
              const SizedBox(width: AppSpacing.s2),
              saveBtn,
              if (downloadBtn != null) ...[
                const SizedBox(width: AppSpacing.s2),
                downloadBtn,
              ],
            ],
          );
        },
      ),
    );
  }

  Widget _buildFilesAndSpecsCard(BuildContext context, LibraryDocumentDto doc) {
    return Container(
      width: double.infinity,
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
          Wrap(
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: AppSpacing.s2,
            runSpacing: AppSpacing.s1,
            children: [
              const Icon(
                Icons.attachment_rounded,
                size: 18,
                color: AppColors.primary,
              ),
              Text(
                'FILE ATTACHMENTS (${doc.files.length}) / منسلک فائلیں',
                style: AppTypography.caption.copyWith(
                  color: AppColors.textTertiary,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 0.5,
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.s2),
          if (doc.files.isEmpty) ...[
            Container(
              padding: const EdgeInsets.all(AppSpacing.s3),
              decoration: BoxDecoration(
                color: AppColors.surfaceCanvas,
                borderRadius: BorderRadius.circular(AppRadius.md),
              ),
              child: Row(
                children: [
                  const Icon(
                    Icons.info_outline_rounded,
                    size: 15,
                    color: AppColors.textTertiary,
                  ),
                  const SizedBox(width: AppSpacing.s2),
                  Expanded(
                    child: Text(
                      'No attached files for this catalog entry.',
                      style: AppTypography.caption.copyWith(
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ] else ...[
            for (final file in doc.files) ...[
              Container(
                margin: const EdgeInsets.only(bottom: AppSpacing.s2),
                padding: const EdgeInsets.all(AppSpacing.s3),
                decoration: BoxDecoration(
                  color: AppColors.surfaceCanvas,
                  borderRadius: BorderRadius.circular(AppRadius.md),
                  border: Border.all(color: AppColors.borderDefault),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          width: 32,
                          height: 32,
                          decoration: BoxDecoration(
                            color: AppColors.primarySubtle,
                            borderRadius: BorderRadius.circular(AppRadius.sm),
                          ),
                          child: const Icon(
                            Icons.picture_as_pdf_rounded,
                            color: AppColors.primary,
                            size: 18,
                          ),
                        ),
                        const SizedBox(width: AppSpacing.s2),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                file.originalFilename,
                                style: AppTypography.bodySmall.copyWith(
                                  fontWeight: FontWeight.w700,
                                  color: AppColors.textPrimary,
                                ),
                                overflow: TextOverflow.ellipsis,
                              ),
                              const SizedBox(height: 1),
                              Text(
                                '${file.formattedSize} • ${file.contentType}',
                                style: AppTypography.caption.copyWith(
                                  color: AppColors.textSecondary,
                                  fontSize: 10.5,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.s2),
                    Wrap(
                      alignment: WrapAlignment.end,
                      spacing: AppSpacing.s2,
                      runSpacing: AppSpacing.s2,
                      children: [
                        OutlinedButton(
                          onPressed: () => _viewFile(context, file, doc),
                          style: OutlinedButton.styleFrom(
                            foregroundColor: AppColors.primary,
                            side: const BorderSide(color: AppColors.primary),
                            padding: const EdgeInsets.symmetric(
                              horizontal: AppSpacing.s2,
                              vertical: 2,
                            ),
                            minimumSize: const Size(0, 30),
                            visualDensity: VisualDensity.compact,
                          ),
                          child: const Text(
                            'Read',
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                        FilledButton(
                          onPressed: () => _downloadFile(context, file, doc),
                          style: FilledButton.styleFrom(
                            backgroundColor: AppColors.primary,
                            padding: const EdgeInsets.symmetric(
                              horizontal: AppSpacing.s2,
                              vertical: 2,
                            ),
                            minimumSize: const Size(0, 30),
                            visualDensity: VisualDensity.compact,
                          ),
                          child: const Text(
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
              ),
            ],
          ],
          const SizedBox(height: AppSpacing.s3),
          const Divider(height: 1, color: AppColors.borderDefault),
          const SizedBox(height: AppSpacing.s3),

          Wrap(
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: AppSpacing.s2,
            runSpacing: AppSpacing.s1,
            children: [
              const Icon(
                Icons.info_outline_rounded,
                size: 18,
                color: AppColors.primary,
              ),
              Text(
                'DOCUMENT SPECIFICATIONS / تفصیلات',
                style: AppTypography.caption.copyWith(
                  color: AppColors.textTertiary,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 0.5,
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.s2),
          _buildMetaRow('Category / زمرہ', _getCategoryLabel(doc.category)),
          if (doc.subject != null)
            _buildMetaRow('Subject / مضمون', doc.subject!),
          _buildMetaRow('Language / زبان', doc.language.toUpperCase()),
          _buildMetaRow('Status / حالت', doc.status.toUpperCase()),
          if (doc.uploaderName != null)
            _buildMetaRow('Uploader / اپلوڈ کنندہ', doc.uploaderName!),
          if (doc.publishedAt != null)
            _buildMetaRow(
              'Published Date / اشاعت',
              AppDateFormatter.formatDate(doc.publishedAt!),
            ),
        ],
      ),
    );
  }

  Widget _buildMetaRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 140,
            child: Text(
              label,
              style: AppTypography.caption.copyWith(
                color: AppColors.textSecondary,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: AppTypography.bodySmall.copyWith(
                color: AppColors.textPrimary,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _vote(LibraryDocumentDto doc, int vote) async {}

  Future<void> _toggleSave(LibraryDocumentDto doc) async {}

  Future<void> _downloadFile(
    BuildContext context,
    LibraryFileDto file,
    LibraryDocumentDto doc,
  ) async {}

  Future<void> _viewFile(
    BuildContext context,
    LibraryFileDto file,
    LibraryDocumentDto doc,
  ) async {}

  void _showReportSheet(LibraryDocumentDto doc) {}

  Color _getCategoryColor(String cat) {
    switch (cat.toLowerCase()) {
      case 'pdf_book':
        return AppColors.primary;
      case 'research_paper':
        return const Color(0xFF2A9D8F);
      case 'lecture_notes':
        return const Color(0xFFE76F51);
      case 'past_papers':
        return const Color(0xFFE9C46A);
      case 'audio_lecture':
      case 'video_lecture':
        return const Color(0xFF9D4EDD);
      default:
        return AppColors.primary;
    }
  }

  IconData _getCategoryIcon(String cat) {
    switch (cat.toLowerCase()) {
      case 'pdf_book':
        return Icons.menu_book_rounded;
      case 'research_paper':
        return Icons.article_outlined;
      case 'lecture_notes':
        return Icons.edit_note_rounded;
      case 'past_papers':
        return Icons.history_edu_rounded;
      case 'audio_lecture':
        return Icons.headphones_rounded;
      case 'video_lecture':
        return Icons.ondemand_video_rounded;
      default:
        return Icons.library_books_rounded;
    }
  }

  String _getCategoryLabel(String cat) {
    return '';
  }
}
