import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../app/route_guards.dart';
import '../../../../core/utils/date_formatter.dart';
import '../../../../providers/platform_providers.dart';
import '../../../../shared/widgets/ui/ui.dart';
import '../../../../theme/app_theme_tokens.dart';
import '../../../tenant/presentation/providers/tenant_notifier.dart';
import '../../../tenant/presentation/widgets/tenant_subpage_header.dart';
import '../../data/models/academic_dto.dart';
import '../providers/academic_providers.dart';
import '../../../../localization/app_strings.dart';
import '../academic_feedback.dart';

class AcademicSyllabusFilesScreen extends ConsumerStatefulWidget {
  const AcademicSyllabusFilesScreen({super.key});

  @override
  ConsumerState<AcademicSyllabusFilesScreen> createState() =>
      _AcademicSyllabusFilesScreenState();
}

class _AcademicSyllabusFilesScreenState
    extends ConsumerState<AcademicSyllabusFilesScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  final _searchController = TextEditingController();
  String _selectedTrackFilter = 'all';
  late final ScrollController _syllabusScrollController;
  late final ScrollController _resultsScrollController;
  bool _isHeaderCollapsed = false;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    _tabController.addListener(() {
      if (mounted) setState(() {});
    });
    _syllabusScrollController = ScrollController();
    _resultsScrollController = ScrollController();
    _syllabusScrollController.addListener(
      () => _handleScroll(_syllabusScrollController),
    );
    _resultsScrollController.addListener(
      () => _handleScroll(_resultsScrollController),
    );
  }

  void _handleScroll(ScrollController controller) {}

  @override
  void dispose() {
    _tabController.dispose();
    _searchController.dispose();
    _syllabusScrollController.dispose();
    _resultsScrollController.dispose();
    super.dispose();
  }

  Future<void> _showEditDocumentDialog(
    BuildContext context, {
    required String id,
    required String initialTitle,
    required bool isSyllabus,
    required String track,
  }) async {}

  void _showUploadSyllabusDialog(BuildContext context) {}

  void _showUploadResultPdfDialog(BuildContext context) {}

  Future<void> _confirmDeleteSyllabus(
    BuildContext context,
    MadrasaSyllabusDocumentDto doc,
  ) async {}

  Future<void> _confirmDeleteResultPdf(
    BuildContext context,
    ResultPdfUploadDto pdf,
  ) async {}

  @override
  Widget build(BuildContext context) {
    final syllabusAsync = ref.watch(academicSyllabusProvider);
    final resultFilesAsync = ref.watch(academicResultFilesProvider);
    final rbac = ref.watch(rbacProvider);
    final profile = ref.watch(tenantProfileProvider).asData?.value;
    final writeLocked = profile?.isTenantWriteLocked ?? false;
    final canManage =
        (rbac.isOwnerAdmin || rbac.isAcademicManager) && !writeLocked;

    final totalSyllabus = syllabusAsync.asData?.value.length ?? 0;
    final totalResultPdfs = resultFilesAsync.asData?.value.length ?? 0;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        TenantSubpageHeader(
          fallbackRoute: Routes.tenantAcademicsResults,
          titleEn: 'Syllabus & Result Documents',
          titleUr: 'نصاب تعلیم اور امتحانی دستاویزات',
        ),

        Container(
          decoration: const BoxDecoration(
            color: AppColors.surfaceDefault,
            border: Border(bottom: BorderSide(color: AppColors.borderDefault)),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.s4,
                  vertical: AppSpacing.s2,
                ),
                child: Row(
                  children: [
                    if (canManage)
                      Expanded(
                        child: FilledButton(
                          onPressed: () {
                            if (_tabController.index == 0) {
                              _showUploadSyllabusDialog(context);
                            } else {
                              _showUploadResultPdfDialog(context);
                            }
                          },
                          style: FilledButton.styleFrom(
                            backgroundColor: AppColors.primary,
                            foregroundColor: AppColors.textInverse,
                            padding: const EdgeInsets.symmetric(
                              vertical: AppSpacing.s3,
                              horizontal: AppSpacing.s4,
                            ),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(AppRadius.md),
                            ),
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              const Icon(Icons.upload_file_rounded, size: 20),
                              const SizedBox(width: AppSpacing.s2),
                              Flexible(
                                child: Text(
                                  _tabController.index == 0
                                      ? 'Upload Syllabus Document / نصاب اپلوڈ کریں'
                                      : 'Upload Result Gazette PDF / امتحانی گزٹ اپلوڈ کریں',
                                  textAlign: TextAlign.center,
                                  style: const TextStyle(
                                    fontSize: 14,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      )
                    else
                      Expanded(
                        child: Text(
                          _tabController.index == 0
                              ? 'Syllabus Documents ($totalSyllabus)'
                              : 'Exam Result Gazettes ($totalResultPdfs)',
                          style: AppTypography.h4.copyWith(
                            color: AppColors.primary,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    const SizedBox(width: AppSpacing.s2),
                    IconButton(
                      icon: Icon(
                        _isHeaderCollapsed
                            ? Icons.keyboard_arrow_down_rounded
                            : Icons.keyboard_arrow_up_rounded,
                        size: 26,
                        color: AppColors.primary,
                      ),
                      tooltip: _isHeaderCollapsed
                          ? 'Expand Filters & Tabs / فلٹرز دکھائیں'
                          : 'Collapse Filters & Tabs / فلٹرز چھپائیں',
                      onPressed: () => setState(
                        () => _isHeaderCollapsed = !_isHeaderCollapsed,
                      ),
                    ),
                  ],
                ),
              ),

              AnimatedCrossFade(
                firstChild: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Container(
                      color: AppColors.surfaceDefault,
                      child: TabBar(
                        controller: _tabController,
                        indicatorColor: AppColors.primary,
                        labelColor: AppColors.primary,
                        unselectedLabelColor: AppColors.textSecondary,
                        labelStyle: AppTypography.bodySmall.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                        onTap: (_) => setState(() {}),
                        tabs: [
                          Tab(
                            text:
                                'Syllabus Documents / نصاب تعلیم ($totalSyllabus)',
                            icon: const Icon(
                              Icons.menu_book_outlined,
                              size: 18,
                            ),
                          ),
                          Tab(
                            text:
                                'Exam Result Gazettes / امتحانی گزٹ ($totalResultPdfs)',
                            icon: const Icon(
                              Icons.picture_as_pdf_outlined,
                              size: 18,
                            ),
                          ),
                        ],
                      ),
                    ),

                    Padding(
                      padding: const EdgeInsets.fromLTRB(
                        AppSpacing.s4,
                        AppSpacing.s3,
                        AppSpacing.s4,
                        AppSpacing.s3,
                      ),
                      child: _buildFilterHeader(),
                    ),
                  ],
                ),
                secondChild: const SizedBox.shrink(),
                crossFadeState: _isHeaderCollapsed
                    ? CrossFadeState.showSecond
                    : CrossFadeState.showFirst,
                duration: const Duration(milliseconds: 250),
              ),
            ],
          ),
        ),

        Expanded(
          child: ColoredBox(
            color: AppColors.surfaceCanvas,
            child: TabBarView(
              controller: _tabController,
              children: [
                syllabusAsync.when(
                  loading: () => const Center(
                    child: CircularProgressIndicator(color: AppColors.primary),
                  ),
                  error: (err, _) => Center(
                    child: Padding(
                      padding: const EdgeInsets.all(AppSpacing.s6),
                      child: AppErrorState(
                        title: 'Failed to load syllabus documents',
                        subtitle: AcademicFeedback.load(
                          err,
                          record: 'syllabus files',
                        ),
                        onRetry: () => ref.invalidate(academicSyllabusProvider),
                      ),
                    ),
                  ),
                  data: (syllabusList) {
                    var items = List<MadrasaSyllabusDocumentDto>.from(
                      syllabusList,
                    );

                    if (_searchController.text.isNotEmpty) {
                      final q = _searchController.text.toLowerCase().trim();
                      items = items.where((s) {
                        final title = (s.darjaName ?? s.schoolClassName ?? '')
                            .toLowerCase();
                        final desc = (s.description ?? '').toLowerCase();
                        final year = s.academicYear.toLowerCase();
                        return title.contains(q) ||
                            desc.contains(q) ||
                            year.contains(q);
                      }).toList();
                    }

                    if (_selectedTrackFilter != 'all') {
                      items = items
                          .where((s) => s.track == _selectedTrackFilter)
                          .toList();
                    }

                    return RefreshIndicator(
                      onRefresh: () async =>
                          ref.invalidate(academicSyllabusProvider),
                      child: Scrollbar(
                        controller: _syllabusScrollController,
                        thumbVisibility: true,
                        trackVisibility: true,
                        interactive: true,
                        child: ListView(
                          controller: _syllabusScrollController,
                          padding: const EdgeInsets.all(AppSpacing.s4),
                          children: [
                            if (items.isEmpty)
                              _buildEmptyState(
                                title: 'No Syllabus Documents Found',
                                subtitle:
                                    'Upload curriculums and prescribed book lists for students and teachers.',
                                onAction: canManage
                                    ? () => _showUploadSyllabusDialog(context)
                                    : null,
                                actionLabel: 'Upload First Syllabus',
                              )
                            else
                              for (final doc in items) ...[
                                _SyllabusDocumentCard(
                                  doc: doc,
                                  onEdit: canManage
                                      ? () => _showEditDocumentDialog(
                                          context,
                                          id: doc.id,
                                          initialTitle:
                                              doc.darjaName ??
                                              doc.schoolClassName ??
                                              '',
                                          isSyllabus: true,
                                          track: doc.track,
                                        )
                                      : null,
                                  onDelete: canManage
                                      ? () =>
                                            _confirmDeleteSyllabus(context, doc)
                                      : null,
                                ),
                                const SizedBox(height: AppSpacing.s3),
                              ],
                          ],
                        ),
                      ),
                    );
                  },
                ),

                resultFilesAsync.when(
                  loading: () => const Center(
                    child: CircularProgressIndicator(color: AppColors.primary),
                  ),
                  error: (err, _) => Center(
                    child: Padding(
                      padding: const EdgeInsets.all(AppSpacing.s6),
                      child: AppErrorState(
                        title: 'Failed to load result files',
                        subtitle: AcademicFeedback.load(
                          err,
                          record: 'syllabus files',
                        ),
                        onRetry: () =>
                            ref.invalidate(academicResultFilesProvider),
                      ),
                    ),
                  ),
                  data: (pdfList) {
                    var items = List<ResultPdfUploadDto>.from(pdfList);

                    if (_searchController.text.isNotEmpty) {
                      final q = _searchController.text.toLowerCase().trim();
                      items = items.where((p) {
                        final title = p.title.toLowerCase();
                        final year = p.academicYear.toLowerCase();
                        final term = (p.term ?? '').toLowerCase();
                        final submitter = (p.uploadedByName ?? '')
                            .toLowerCase();
                        return title.contains(q) ||
                            year.contains(q) ||
                            term.contains(q) ||
                            submitter.contains(q);
                      }).toList();
                    }

                    if (_selectedTrackFilter != 'all') {
                      items = items
                          .where((p) => p.track == _selectedTrackFilter)
                          .toList();
                    }

                    return RefreshIndicator(
                      onRefresh: () async =>
                          ref.invalidate(academicResultFilesProvider),
                      child: Scrollbar(
                        controller: _resultsScrollController,
                        thumbVisibility: true,
                        trackVisibility: true,
                        interactive: true,
                        child: ListView(
                          controller: _resultsScrollController,
                          padding: const EdgeInsets.all(AppSpacing.s4),
                          children: [
                            if (items.isEmpty)
                              _buildEmptyState(
                                title: 'No Result Gazettes Found',
                                subtitle:
                                    'Upload scanned marks sheets, Hifz exam gazettes, or official PDF archives.',
                                onAction: canManage
                                    ? () => _showUploadResultPdfDialog(context)
                                    : null,
                                actionLabel: 'Upload First Gazette PDF',
                              )
                            else
                              for (final pdf in items) ...[
                                _ResultPdfCard(
                                  pdf: pdf,
                                  onEdit: canManage
                                      ? () => _showEditDocumentDialog(
                                          context,
                                          id: pdf.id,
                                          initialTitle: pdf.title,
                                          isSyllabus: false,
                                          track: pdf.track,
                                        )
                                      : null,
                                  onDelete: canManage
                                      ? () => _confirmDeleteResultPdf(
                                          context,
                                          pdf,
                                        )
                                      : null,
                                ),
                                const SizedBox(height: AppSpacing.s3),
                              ],
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  bool get _isHybrid => ref.read(isHybridInstitutionProvider);

  Widget _buildFilterHeader() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        AppTextField(
          label: 'Search Documents',
          urduLabel: 'دستاویزات تلاش کریں',
          controller: _searchController,
          hint: 'Search by title, darja, class, or year...',
          leadingIcon: const Icon(
            Icons.search_rounded,
            color: AppColors.textTertiary,
          ),
          trailingIcon: _searchController.text.isNotEmpty
              ? IconButton(
                  icon: const Icon(
                    Icons.clear_rounded,
                    color: AppColors.textTertiary,
                  ),
                  onPressed: () {
                    _searchController.clear();
                    setState(() {});
                  },
                )
              : null,
          onChanged: (_) => setState(() {}),
        ),
        if (_isHybrid) ...[
          const SizedBox(height: AppSpacing.s3),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                Text(
                  'TRACK: ',
                  style: AppTypography.caption.copyWith(
                    color: AppColors.textTertiary,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                _TrackChip(
                  label: 'All Tracks',
                  selected: _selectedTrackFilter == 'all',
                  onTap: () => setState(() => _selectedTrackFilter = 'all'),
                ),
                const SizedBox(width: AppSpacing.s2),
                _TrackChip(
                  label: 'Madrasa',
                  selected: _selectedTrackFilter == 'dars_e_nizami',
                  color: AppColors.primary,
                  onTap: () =>
                      setState(() => _selectedTrackFilter = 'dars_e_nizami'),
                ),
                if (_isHybrid) ...[
                  const SizedBox(width: AppSpacing.s2),
                  _TrackChip(
                    label: 'School Track',
                    selected: _selectedTrackFilter == 'school_track',
                    color: const Color(0xFF1E6091),
                    onTap: () =>
                        setState(() => _selectedTrackFilter = 'school_track'),
                  ),
                ],
              ],
            ),
          ),
        ],
      ],
    );
  }

  Widget _buildEmptyState({
    required String title,
    required String subtitle,
    VoidCallback? onAction,
    String? actionLabel,
  }) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.s8),
      decoration: BoxDecoration(
        color: AppColors.surfaceDefault,
        borderRadius: BorderRadius.circular(AppRadius.lg),
        border: Border.all(color: AppColors.borderDefault),
      ),
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.folder_open_rounded,
              size: 44,
              color: AppColors.textTertiary,
            ),
            const SizedBox(height: AppSpacing.s2),
            Text(
              title,
              style: AppTypography.h4.copyWith(
                fontWeight: FontWeight.w700,
                color: AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              subtitle,
              textAlign: TextAlign.center,
              style: AppTypography.caption.copyWith(
                color: AppColors.textSecondary,
              ),
            ),
            if (onAction != null && actionLabel != null) ...[
              const SizedBox(height: AppSpacing.s4),
              FilledButton.icon(
                onPressed: onAction,
                style: FilledButton.styleFrom(
                  backgroundColor: AppColors.primary,
                ),
                icon: const Icon(Icons.add_rounded, size: 16),
                label: Text(actionLabel),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _FileUploadZone extends StatelessWidget {
  const _FileUploadZone({
    required this.onTap,
    required this.title,
    required this.subtitle,
    required this.icon,
    this.color = AppColors.primary,
  });

  final VoidCallback onTap;
  final String title;
  final String subtitle;
  final IconData icon;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(AppRadius.lg),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(AppSpacing.s5),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.05),
          borderRadius: BorderRadius.circular(AppRadius.lg),
          border: Border.all(color: color.withValues(alpha: 0.35), width: 1.5),
        ),
        child: Column(
          children: [
            Container(
              padding: const EdgeInsets.all(AppSpacing.s3),
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.1),
                shape: BoxShape.circle,
              ),
              child: Icon(icon, size: 28, color: color),
            ),
            const SizedBox(height: AppSpacing.s2),
            Text(
              title,
              style: AppTypography.body.copyWith(
                fontWeight: FontWeight.w700,
                color: AppColors.textPrimary,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 2),
            Text(
              subtitle,
              style: AppTypography.caption.copyWith(
                color: AppColors.textSecondary,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: AppSpacing.s2),
            OutlinedButton.icon(
              onPressed: onTap,
              style: OutlinedButton.styleFrom(
                foregroundColor: color,
                side: BorderSide(color: color),
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.s3,
                  vertical: AppSpacing.s1,
                ),
                minimumSize: const Size(0, 32),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(AppRadius.md),
                ),
              ),
              icon: const Icon(Icons.folder_open_rounded, size: 14),
              label: const Text('Browse Device Files'),
            ),
          ],
        ),
      ),
    );
  }
}

class _SelectedFilePreviewCard extends StatelessWidget {
  const _SelectedFilePreviewCard({
    required this.file,
    this.onRemove,
    this.isPdfOnly = false,
  });

  final PlatformFile file;
  final VoidCallback? onRemove;
  final bool isPdfOnly;

  @override
  Widget build(BuildContext context) {
    final ext = file.extension?.toLowerCase() ?? '';
    final isPdf = ext == 'pdf' || isPdfOnly;
    final fileColor = isPdf ? AppColors.error : AppColors.primary;
    final fileIcon = isPdf
        ? Icons.picture_as_pdf_outlined
        : Icons.description_outlined;

    return Container(
      padding: const EdgeInsets.all(AppSpacing.s3),
      decoration: BoxDecoration(
        color: fileColor.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(AppRadius.md),
        border: Border.all(color: fileColor.withValues(alpha: 0.3)),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(AppSpacing.s2),
            decoration: BoxDecoration(
              color: fileColor.withValues(alpha: 0.15),
              borderRadius: BorderRadius.circular(AppRadius.sm),
            ),
            child: Icon(fileIcon, color: fileColor, size: 22),
          ),
          const SizedBox(width: AppSpacing.s3),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  file.name,
                  style: AppTypography.bodySmall.copyWith(
                    fontWeight: FontWeight.w700,
                    color: AppColors.textPrimary,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
                Text(
                  'Size: ${_formatBytes(file.size)} • ${ext.toUpperCase()}',
                  style: AppTypography.caption.copyWith(
                    color: AppColors.textSecondary,
                    fontSize: 11,
                  ),
                ),
              ],
            ),
          ),
          if (onRemove != null)
            IconButton(
              icon: const Icon(Icons.close_rounded, size: 18),
              color: AppColors.textSecondary,
              onPressed: onRemove,
              tooltip: 'Remove selected file',
            ),
        ],
      ),
    );
  }
}

String _formatBytes(int bytes) {
  if (bytes < 1024) return '$bytes B';
  if (bytes < 1024 * 1024) return '${(bytes / 1024).toStringAsFixed(1)} KB';
  return '${(bytes / (1024 * 1024)).toStringAsFixed(2)} MB';
}

Future<void> _viewDocument(
  BuildContext context, {
  required String title,
  required String fileUrl,
  String? fileId,
  String? fileName,
  int? fileSize,
}) async {}

Future<void> _downloadDocument(
  BuildContext context, {
  required String title,
  required String fileUrl,
  String? fileId,
  String? fileName,
}) async {}

class _TrackChip extends StatelessWidget {
  const _TrackChip({
    required this.label,
    required this.selected,
    required this.onTap,
    this.color = AppColors.primary,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return AppSelectionChip(
      label: label,
      selected: selected,
      onSelected: onTap,
    );
  }
}

class _SyllabusDocumentCard extends StatelessWidget {
  const _SyllabusDocumentCard({required this.doc, this.onDelete, this.onEdit});

  final MadrasaSyllabusDocumentDto doc;
  final VoidCallback? onDelete;
  final VoidCallback? onEdit;

  @override
  Widget build(BuildContext context) {
    final title = doc.darjaName ?? doc.schoolClassName ?? 'Syllabus';
    final isDars = doc.track == 'dars_e_nizami';
    final trackColor = isDars ? AppColors.primary : const Color(0xFF1E6091);
    final trackLabel = isDars ? 'Dars-e-Nizami' : 'School Track';
    final trackLabelUr = isDars ? 'درسِ نظامی' : 'اسکول سسٹم';

    return Container(
      decoration: BoxDecoration(
        color: AppColors.surfaceDefault,
        borderRadius: BorderRadius.circular(AppRadius.lg),
        border: Border.all(color: AppColors.borderDefault),
        boxShadow: AppElevation.restingCard,
      ),
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.s4),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: trackColor.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(AppRadius.md),
                    border: Border.all(
                      color: trackColor.withValues(alpha: 0.25),
                    ),
                  ),
                  child: Icon(
                    Icons.menu_book_rounded,
                    color: trackColor,
                    size: 22,
                  ),
                ),
                const SizedBox(width: AppSpacing.s3),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: AppTypography.h4.copyWith(
                          fontWeight: FontWeight.w700,
                          color: AppColors.textPrimary,
                        ),
                      ),
                      const SizedBox(height: AppSpacing.s1),
                      Wrap(
                        spacing: AppSpacing.s2,
                        runSpacing: AppSpacing.s1,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: AppSpacing.s2,
                              vertical: 2,
                            ),
                            decoration: BoxDecoration(
                              color: trackColor.withValues(alpha: 0.1),
                              borderRadius: BorderRadius.circular(
                                AppRadius.pill,
                              ),
                              border: Border.all(
                                color: trackColor.withValues(alpha: 0.3),
                              ),
                            ),
                            child: Text(
                              '$trackLabel ($trackLabelUr)',
                              style: AppTypography.caption.copyWith(
                                color: trackColor,
                                fontWeight: FontWeight.w700,
                                fontSize: 11,
                              ),
                            ),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: AppSpacing.s2,
                              vertical: 2,
                            ),
                            decoration: BoxDecoration(
                              color: AppColors.surfaceCanvas,
                              borderRadius: BorderRadius.circular(
                                AppRadius.pill,
                              ),
                              border: Border.all(
                                color: AppColors.borderDefault,
                              ),
                            ),
                            child: Text(
                              'Year: ${doc.academicYear}',
                              style: AppTypography.caption.copyWith(
                                color: AppColors.textSecondary,
                                fontWeight: FontWeight.w600,
                                fontSize: 11,
                              ),
                            ),
                          ),
                          if (doc.createdAt != null)
                            Wrap(
                              crossAxisAlignment: WrapCrossAlignment.center,
                              spacing: 3,
                              runSpacing: 2,
                              children: [
                                const Icon(
                                  Icons.calendar_today_outlined,
                                  size: 11,
                                  color: AppColors.textTertiary,
                                ),
                                Text(
                                  AppDateFormatter.formatDate(doc.createdAt!),
                                  style: AppTypography.caption.copyWith(
                                    color: AppColors.textTertiary,
                                    fontSize: 11,
                                  ),
                                ),
                              ],
                            ),
                        ],
                      ),
                    ],
                  ),
                ),
                if (onDelete != null) ...[
                  const SizedBox(width: AppSpacing.s2),
                  IconButton(
                    icon: const Icon(Icons.delete_outline_rounded, size: 20),
                    color: AppColors.error,
                    tooltip: 'Delete syllabus / نصاب حذف کریں',
                    style: IconButton.styleFrom(
                      backgroundColor: AppColors.error.withValues(alpha: 0.08),
                      padding: const EdgeInsets.all(AppSpacing.s2),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(AppRadius.md),
                      ),
                    ),
                    onPressed: onDelete,
                  ),
                ],
              ],
            ),

            if (doc.description != null &&
                doc.description!.trim().isNotEmpty) ...[
              const SizedBox(height: AppSpacing.s3),
              Text(
                doc.description!.trim(),
                style: AppTypography.bodySmall.copyWith(
                  color: AppColors.textSecondary,
                ),
              ),
            ],

            const SizedBox(height: AppSpacing.s3),

            Container(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.s3,
                vertical: AppSpacing.s2,
              ),
              decoration: BoxDecoration(
                color: AppColors.surfaceSunken,
                borderRadius: BorderRadius.circular(AppRadius.md),
                border: Border.all(color: AppColors.borderDefault),
              ),
              child: Row(
                children: [
                  const Icon(
                    Icons.description_outlined,
                    size: 18,
                    color: AppColors.primary,
                  ),
                  const SizedBox(width: AppSpacing.s2),
                  Expanded(
                    child: Text(
                      doc.fileName ??
                          (doc.fileUrl.split('/').last.isNotEmpty
                              ? doc.fileUrl.split('/').last
                              : doc.fileUrl),
                      overflow: TextOverflow.ellipsis,
                      style: AppTypography.bodySmall.copyWith(
                        fontWeight: FontWeight.w600,
                        color: AppColors.textPrimary,
                        fontSize: 12,
                      ),
                    ),
                  ),
                  if (doc.fileSize != null && doc.fileSize! > 0) ...[
                    const SizedBox(width: AppSpacing.s2),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppSpacing.s2,
                        vertical: 1,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.surfaceDefault,
                        borderRadius: BorderRadius.circular(AppRadius.sm),
                        border: Border.all(color: AppColors.borderDefault),
                      ),
                      child: Text(
                        _formatBytes(doc.fileSize!),
                        style: AppTypography.caption.copyWith(
                          color: AppColors.textSecondary,
                          fontWeight: FontWeight.w600,
                          fontSize: 10,
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ),

            const SizedBox(height: AppSpacing.s3),
            const Divider(color: AppColors.borderDefault, height: 1),
            const SizedBox(height: AppSpacing.s3),

            _ResponsiveDocumentActions(
              onEdit: onEdit,
              onView: () => _viewDocument(
                context,
                title: title,
                fileUrl: doc.fileUrl,
                fileId: doc.fileId,
                fileName: doc.fileName,
                fileSize: doc.fileSize,
              ),
              onDownload: () => _downloadDocument(
                context,
                title: title,
                fileUrl: doc.fileUrl,
                fileId: doc.fileId,
                fileName: doc.fileName,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ResultPdfCard extends StatelessWidget {
  const _ResultPdfCard({required this.pdf, this.onDelete, this.onEdit});

  final ResultPdfUploadDto pdf;
  final VoidCallback? onDelete;
  final VoidCallback? onEdit;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.surfaceDefault,
        borderRadius: BorderRadius.circular(AppRadius.lg),
        border: Border.all(color: AppColors.borderDefault),
        boxShadow: AppElevation.restingCard,
      ),
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.s4),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: AppColors.error.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(AppRadius.md),
                    border: Border.all(
                      color: AppColors.error.withValues(alpha: 0.25),
                    ),
                  ),
                  child: const Icon(
                    Icons.picture_as_pdf_rounded,
                    color: AppColors.error,
                    size: 22,
                  ),
                ),
                const SizedBox(width: AppSpacing.s3),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        pdf.title,
                        style: AppTypography.h4.copyWith(
                          fontWeight: FontWeight.w700,
                          color: AppColors.textPrimary,
                        ),
                      ),
                      const SizedBox(height: AppSpacing.s1),
                      Wrap(
                        spacing: AppSpacing.s2,
                        runSpacing: AppSpacing.s1,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          if (pdf.darjaName != null)
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: AppSpacing.s2,
                                vertical: 2,
                              ),
                              decoration: BoxDecoration(
                                color: AppColors.primarySubtle,
                                borderRadius: BorderRadius.circular(
                                  AppRadius.pill,
                                ),
                                border: Border.all(
                                  color: AppColors.primarySubtleBorder,
                                ),
                              ),
                              child: Text(
                                pdf.darjaName!,
                                style: AppTypography.caption.copyWith(
                                  color: AppColors.primary,
                                  fontWeight: FontWeight.w700,
                                  fontSize: 11,
                                ),
                              ),
                            ),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: AppSpacing.s2,
                              vertical: 2,
                            ),
                            decoration: BoxDecoration(
                              color: AppColors.surfaceCanvas,
                              borderRadius: BorderRadius.circular(
                                AppRadius.pill,
                              ),
                              border: Border.all(
                                color: AppColors.borderDefault,
                              ),
                            ),
                            child: Text(
                              pdf.academicYear,
                              style: AppTypography.caption.copyWith(
                                color: AppColors.textSecondary,
                                fontWeight: FontWeight.w600,
                                fontSize: 11,
                              ),
                            ),
                          ),
                          if (pdf.term != null && pdf.term!.isNotEmpty)
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: AppSpacing.s2,
                                vertical: 2,
                              ),
                              decoration: BoxDecoration(
                                color: AppColors.surfaceCanvas,
                                borderRadius: BorderRadius.circular(
                                  AppRadius.pill,
                                ),
                                border: Border.all(
                                  color: AppColors.borderDefault,
                                ),
                              ),
                              child: Text(
                                'Term: ${pdf.term!}',
                                style: AppTypography.caption.copyWith(
                                  color: AppColors.textSecondary,
                                  fontSize: 11,
                                ),
                              ),
                            ),
                          if (pdf.createdAt != null)
                            Wrap(
                              crossAxisAlignment: WrapCrossAlignment.center,
                              spacing: 3,
                              runSpacing: 2,
                              children: [
                                const Icon(
                                  Icons.calendar_today_outlined,
                                  size: 11,
                                  color: AppColors.textTertiary,
                                ),
                                Text(
                                  AppDateFormatter.formatDate(pdf.createdAt!),
                                  style: AppTypography.caption.copyWith(
                                    color: AppColors.textTertiary,
                                    fontSize: 11,
                                  ),
                                ),
                              ],
                            ),
                        ],
                      ),
                    ],
                  ),
                ),
                if (onDelete != null) ...[
                  const SizedBox(width: AppSpacing.s2),
                  IconButton(
                    icon: const Icon(Icons.delete_outline_rounded, size: 20),
                    color: AppColors.error,
                    tooltip: 'Delete gazette PDF / گزٹ حذف کریں',
                    style: IconButton.styleFrom(
                      backgroundColor: AppColors.error.withValues(alpha: 0.08),
                      padding: const EdgeInsets.all(AppSpacing.s2),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(AppRadius.md),
                      ),
                    ),
                    onPressed: onDelete,
                  ),
                ],
              ],
            ),

            const SizedBox(height: AppSpacing.s3),

            Container(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.s3,
                vertical: AppSpacing.s2,
              ),
              decoration: BoxDecoration(
                color: AppColors.surfaceSunken,
                borderRadius: BorderRadius.circular(AppRadius.md),
                border: Border.all(color: AppColors.borderDefault),
              ),
              child: Row(
                children: [
                  const Icon(
                    Icons.picture_as_pdf_outlined,
                    size: 18,
                    color: AppColors.error,
                  ),
                  const SizedBox(width: AppSpacing.s2),
                  Expanded(
                    child: Text(
                      pdf.fileName ??
                          (pdf.fileUrl.split('/').last.isNotEmpty
                              ? pdf.fileUrl.split('/').last
                              : pdf.fileUrl),
                      overflow: TextOverflow.ellipsis,
                      style: AppTypography.bodySmall.copyWith(
                        fontWeight: FontWeight.w600,
                        color: AppColors.textPrimary,
                        fontSize: 12,
                      ),
                    ),
                  ),
                  if (pdf.fileSize != null && pdf.fileSize! > 0) ...[
                    const SizedBox(width: AppSpacing.s2),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppSpacing.s2,
                        vertical: 1,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.surfaceDefault,
                        borderRadius: BorderRadius.circular(AppRadius.sm),
                        border: Border.all(color: AppColors.borderDefault),
                      ),
                      child: Text(
                        _formatBytes(pdf.fileSize!),
                        style: AppTypography.caption.copyWith(
                          color: AppColors.textSecondary,
                          fontWeight: FontWeight.w600,
                          fontSize: 10,
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ),

            const SizedBox(height: AppSpacing.s3),
            const Divider(color: AppColors.borderDefault, height: 1),
            const SizedBox(height: AppSpacing.s3),

            _ResponsiveDocumentActions(
              onEdit: onEdit,
              onView: () => _viewDocument(
                context,
                title: pdf.title,
                fileUrl: pdf.fileUrl,
                fileId: pdf.fileId,
                fileName: pdf.fileName,
                fileSize: pdf.fileSize,
              ),
              onDownload: () => _downloadDocument(
                context,
                title: pdf.title,
                fileUrl: pdf.fileUrl,
                fileId: pdf.fileId,
                fileName: pdf.fileName,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ResponsiveDocumentActions extends StatelessWidget {
  const _ResponsiveDocumentActions({
    required this.onView,
    required this.onDownload,
    this.onEdit,
  });

  final VoidCallback onView;
  final VoidCallback onDownload;
  final VoidCallback? onEdit;

  @override
  Widget build(BuildContext context) {
    final viewButton = OutlinedButton.icon(
      onPressed: onView,
      style: OutlinedButton.styleFrom(
        foregroundColor: AppColors.primary,
        side: const BorderSide(color: AppColors.primary),
        minimumSize: const Size(0, 44),
      ),
      icon: const Icon(Icons.visibility_outlined, size: 16),
      label: const Text('View'),
    );
    final downloadButton = FilledButton.icon(
      onPressed: onDownload,
      style: FilledButton.styleFrom(
        backgroundColor: AppColors.primary,
        foregroundColor: AppColors.textInverse,
        minimumSize: const Size(0, 44),
      ),
      icon: const Icon(Icons.download_rounded, size: 16),
      label: const Text('Download'),
    );

    final editButton = onEdit == null
        ? null
        : OutlinedButton.icon(
            onPressed: onEdit,
            style: OutlinedButton.styleFrom(
              foregroundColor: AppColors.primary,
              side: const BorderSide(color: AppColors.primary),
              minimumSize: const Size(0, 44),
            ),
            icon: const Icon(Icons.edit_outlined, size: 16),
            label: Text(AcademicStrings.edit.en),
          );

    return LayoutBuilder(
      builder: (context, constraints) {
        if (constraints.maxWidth < 520) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              viewButton,
              const SizedBox(height: AppSpacing.s2),
              downloadButton,
              if (editButton != null) ...[
                const SizedBox(height: AppSpacing.s2),
                editButton,
              ],
            ],
          );
        }
        return Row(
          children: [
            Expanded(child: viewButton),
            const SizedBox(width: AppSpacing.s3),
            Expanded(child: downloadButton),
            if (editButton != null) ...[
              const SizedBox(width: AppSpacing.s3),
              Expanded(child: editButton),
            ],
          ],
        );
      },
    );
  }
}
