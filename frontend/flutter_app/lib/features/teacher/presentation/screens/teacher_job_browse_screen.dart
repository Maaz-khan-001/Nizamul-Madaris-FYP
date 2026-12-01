import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/route_guards.dart';
import '../../../../core/config/env_config.dart';
import '../../../../shared/widgets/ui/ui.dart';
import '../../../../theme/app_theme_tokens.dart';
import '../providers/teacher_providers.dart';
import '../widgets/frozen_account_banner.dart';
import '../widgets/smart_match_badge.dart';
import '../widgets/teacher_subpage_header.dart';

class _MaslakChoiceChip extends StatelessWidget {
  const _MaslakChoiceChip({
    required this.label,
    required this.selected,
    required this.onSelected,
  });

  final String label;
  final bool selected;
  final VoidCallback onSelected;

  @override
  Widget build(BuildContext context) => ChoiceChip(
    label: Text(label),
    selected: selected,
    onSelected: (_) => onSelected(),
    backgroundColor: Colors.white,
    labelStyle: TextStyle(
      color: selected ? AppColors.textInverse : AppColors.textPrimary,
      fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
    ),
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(AppRadius.lg),
      side: BorderSide(
        color: selected ? AppColors.primary : AppColors.borderDefault,
        width: selected ? 1.5 : 1,
      ),
    ),
  );
}

class TeacherJobBrowseScreen extends ConsumerStatefulWidget {
  const TeacherJobBrowseScreen({super.key});

  @override
  ConsumerState<TeacherJobBrowseScreen> createState() =>
      _TeacherJobBrowseScreenState();
}

class _TeacherJobBrowseScreenState
    extends ConsumerState<TeacherJobBrowseScreen> {
  final _searchCtrl = TextEditingController();
  final _customMaslakCtrl = TextEditingController();
  final Set<String> _bookmarkedJobs = {};

  @override
  void dispose() {
    _searchCtrl.dispose();
    _customMaslakCtrl.dispose();
    super.dispose();
  }

  void _showFilterSheet(BuildContext context) {}

  Widget _buildMadrasaAvatar({
    required String? logoUrl,
    required String name,
    double radius = 24,
  }) {
    if (logoUrl != null && logoUrl.trim().isNotEmpty) {
      final resolvedUrl = logoUrl.startsWith('/')
          ? '${EnvConfig.apiBaseUrl}${logoUrl.trim()}'
          : logoUrl.trim();
      return ClipRRect(
        borderRadius: BorderRadius.circular(radius),
        child: Container(
          width: radius * 2,
          height: radius * 2,
          color: AppColors.primarySubtle,
          child: Image.network(
            resolvedUrl,
            fit: BoxFit.cover,
            errorBuilder: (context, error, stackTrace) {
              return Center(
                child: Text(
                  name.isNotEmpty ? name[0].toUpperCase() : 'M',
                  style: TextStyle(
                    color: AppColors.primary,
                    fontWeight: FontWeight.bold,
                    fontSize: radius * 0.8,
                  ),
                ),
              );
            },
          ),
        ),
      );
    }
    return Container(
      width: radius * 2,
      height: radius * 2,
      decoration: const BoxDecoration(
        color: AppColors.primarySubtle,
        shape: BoxShape.circle,
      ),
      child: Center(
        child: Text(
          name.isNotEmpty ? name[0].toUpperCase() : 'M',
          style: TextStyle(
            color: AppColors.primary,
            fontWeight: FontWeight.bold,
            fontSize: radius * 0.8,
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final jobsAsync = ref.watch(teacherJobBrowseProvider);
    final profileAsync = ref.watch(teacherProfileProvider);
    final filters = ref.watch(teacherJobFilterProvider);
    final filterNotifier = ref.read(teacherJobFilterProvider.notifier);
    final profile = profileAsync.asData?.value;

    return TeacherSubpageScaffold(
      header: const TeacherSubpageHeader(
        fallbackRoute: Routes.teacherDashboard,
        titleEn: 'Job Opportunities',
        titleUr: 'ملازمت کے مواقع',
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(AppSpacing.s6),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (profile != null &&
                (profile.status == 'frozen' ||
                    profile.status == 'suspended')) ...[
              FrozenAccountBanner(
                onReactivate: () => context.go(Routes.teacherProfileEdit),
              ),
              const SizedBox(height: AppSpacing.s2),
            ],

            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _searchCtrl,
                    decoration: InputDecoration(
                      hintText: 'Search by subject, madrasa...',
                      prefixIcon: const Icon(
                        Icons.search,
                        color: AppColors.textTertiary,
                      ),
                      suffixIcon: _searchCtrl.text.isNotEmpty
                          ? IconButton(
                              icon: const Icon(Icons.clear, size: 20),
                              onPressed: () {
                                _searchCtrl.clear();
                                filterNotifier.setSearchQuery('');
                              },
                            )
                          : null,
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: AppSpacing.s4,
                        vertical: AppSpacing.s3,
                      ),
                      filled: true,
                      fillColor: AppColors.surfaceCanvas,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(AppRadius.xl),
                        borderSide: const BorderSide(
                          color: AppColors.borderDefault,
                        ),
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(AppRadius.xl),
                        borderSide: const BorderSide(
                          color: AppColors.borderDefault,
                        ),
                      ),
                    ),
                    onChanged: (q) => filterNotifier.setSearchQuery(q),
                  ),
                ),
                const SizedBox(width: AppSpacing.s3),
                Container(
                  decoration: BoxDecoration(
                    color: AppColors.surfaceCanvas,
                    border: Border.all(color: AppColors.borderDefault),
                    borderRadius: BorderRadius.circular(AppRadius.xl),
                  ),
                  child: IconButton(
                    icon: const Icon(
                      Icons.tune_rounded,
                      color: AppColors.primary,
                      size: 24,
                    ),
                    tooltip: 'Filter Jobs',
                    onPressed: () => _showFilterSheet(context),
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.s3),

            if (filters.selectedCity != null ||
                filters.selectedMaslak != null ||
                filters.selectedSubjects.isNotEmpty ||
                (filters.matchCategory != null &&
                    filters.matchCategory != 'all')) ...[
              Wrap(
                spacing: AppSpacing.s2,
                runSpacing: AppSpacing.s2,
                children: [
                  if (filters.selectedCity != null)
                    Chip(
                      label: Text(filters.selectedCity!.split(',')[0]),
                      deleteIcon: const Icon(Icons.close, size: 16),
                      onDeleted: () => filterNotifier.setCity(null),
                      backgroundColor: AppColors.primarySubtle,
                      labelStyle: const TextStyle(
                        color: AppColors.primary,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  if (filters.selectedMaslak != null)
                    Chip(
                      label: Text(filters.selectedMaslak!),
                      deleteIcon: const Icon(Icons.close, size: 16),
                      onDeleted: () => filterNotifier.setMaslak(null),
                      backgroundColor: AppColors.primarySubtle,
                      labelStyle: const TextStyle(
                        color: AppColors.primary,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ...filters.selectedSubjects.map(
                    (subj) => Chip(
                      label: Text(subj),
                      deleteIcon: const Icon(Icons.close, size: 16),
                      onDeleted: () => filterNotifier.removeSubject(subj),
                      backgroundColor: AppColors.primarySubtle,
                      labelStyle: const TextStyle(
                        color: AppColors.primary,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  if (filters.matchCategory != null &&
                      filters.matchCategory != 'all')
                    Chip(
                      label: Text(
                        '${filters.matchCategory!.toUpperCase()} MATCH',
                      ),
                      deleteIcon: const Icon(Icons.close, size: 16),
                      onDeleted: () => filterNotifier.setMatchCategory(null),
                      backgroundColor: AppColors.primarySubtle,
                      labelStyle: const TextStyle(
                        color: AppColors.primary,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                ],
              ),
              const SizedBox(height: AppSpacing.s4),
            ],

            jobsAsync.when(
              data: (jobs) => Padding(
                padding: const EdgeInsets.only(bottom: AppSpacing.s4),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      '${jobs.length} Open Positions',
                      style: AppTypography.bodyLarge.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    Text(
                      'Sort: Best Match',
                      textAlign: TextAlign.right,
                      style: AppTypography.caption.copyWith(
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
              loading: () => const SizedBox.shrink(),
              error: (_, st) => const SizedBox.shrink(),
            ),

            jobsAsync.when(
              data: (jobs) {
                if (jobs.isEmpty) {
                  return AppCard(
                    child: Padding(
                      padding: const EdgeInsets.all(AppSpacing.s8),
                      child: Center(
                        child: Column(
                          children: [
                            const Icon(
                              Icons.work_off_outlined,
                              size: 48,
                              color: AppColors.textTertiary,
                            ),
                            const SizedBox(height: AppSpacing.s3),
                            Text(
                              'No job postings match your filters.',
                              style: AppTypography.h3,
                              textAlign: TextAlign.center,
                            ),
                            const SizedBox(height: AppSpacing.s1),
                            Text(
                              'آپ کے فلٹر سے کوئی نوکری نہیں ملی۔',
                              style: AppTypography.urduLabel.copyWith(
                                color: AppColors.primary,
                              ),
                              textDirection: TextDirection.rtl,
                              textAlign: TextAlign.center,
                            ),
                            const SizedBox(height: AppSpacing.s1),
                            Text(
                              'Try clearing search or location criteria.',
                              style: AppTypography.caption.copyWith(
                                color: AppColors.textSecondary,
                              ),
                              textAlign: TextAlign.center,
                            ),
                            const SizedBox(height: AppSpacing.s4),
                            OutlinedButton.icon(
                              onPressed: () {
                                _searchCtrl.clear();
                                filterNotifier.reset();
                              },
                              icon: const Icon(Icons.filter_alt_off, size: 16),
                              label: const Text('Reset Filters'),
                            ),
                          ],
                        ),
                      ),
                    ),
                  );
                }

                return ListView.separated(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: jobs.length,
                  separatorBuilder: (context, index) =>
                      const SizedBox(height: AppSpacing.s4),
                  itemBuilder: (ctx, idx) {
                    final job = jobs[idx];
                    final isBookmarked = _bookmarkedJobs.contains(job.id);

                    return AppCard(
                      onTap: () => context.go(Routes.teacherJobDetail(job.id)),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              _buildMadrasaAvatar(
                                logoUrl: job.tenantLogoUrl,
                                name: job.institutionName,
                                radius: 24,
                              ),
                              const SizedBox(width: AppSpacing.s3),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Row(
                                      children: [
                                        Flexible(
                                          child: Text(
                                            job.institutionName,
                                            style: AppTypography.h3.copyWith(
                                              fontWeight: FontWeight.w700,
                                            ),
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                          ),
                                        ),
                                        const SizedBox(width: 4),
                                        const Icon(
                                          Icons.verified,
                                          size: 16,
                                          color: AppColors.primary,
                                        ),
                                      ],
                                    ),
                                    const SizedBox(height: 2),
                                    Text(
                                      'Established 1984',
                                      style: AppTypography.caption.copyWith(
                                        color: AppColors.textSecondary,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              IconButton(
                                icon: Icon(
                                  isBookmarked
                                      ? Icons.bookmark
                                      : Icons.bookmark_border,
                                  color: isBookmarked
                                      ? AppColors.primary
                                      : AppColors.textTertiary,
                                ),
                                onPressed: () {
                                  setState(() {
                                    if (isBookmarked) {
                                      _bookmarkedJobs.remove(job.id);
                                    } else {
                                      _bookmarkedJobs.add(job.id);
                                    }
                                  });
                                },
                              ),
                            ],
                          ),
                          const SizedBox(height: AppSpacing.s3),

                          Text(
                            job.displayTitle,
                            style: AppTypography.h3.copyWith(
                              color: AppColors.textPrimary,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          const SizedBox(height: AppSpacing.s3),

                          Wrap(
                            spacing: AppSpacing.s2,
                            runSpacing: AppSpacing.s2,
                            children: [
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 10,
                                  vertical: 4,
                                ),
                                decoration: BoxDecoration(
                                  color: AppColors.surfaceSunken,
                                  borderRadius: BorderRadius.circular(
                                    AppRadius.sm,
                                  ),
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    const Icon(
                                      Icons.location_on_outlined,
                                      size: 14,
                                      color: AppColors.textSecondary,
                                    ),
                                    const SizedBox(width: 4),
                                    Flexible(
                                      child: Text(
                                        job.location,
                                        style: AppTypography.caption.copyWith(
                                          fontWeight: FontWeight.w500,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 10,
                                  vertical: 4,
                                ),
                                decoration: BoxDecoration(
                                  color: AppColors.primarySubtle.withValues(
                                    alpha: 0.5,
                                  ),
                                  borderRadius: BorderRadius.circular(
                                    AppRadius.sm,
                                  ),
                                ),
                                child: Text(
                                  job.maslak,
                                  style: AppTypography.caption.copyWith(
                                    color: AppColors.primary,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                              if (job.employmentType != null)
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 10,
                                    vertical: 4,
                                  ),
                                  decoration: BoxDecoration(
                                    color: AppColors.surfaceSunken,
                                    borderRadius: BorderRadius.circular(
                                      AppRadius.sm,
                                    ),
                                  ),
                                  child: Text(
                                    job.employmentType!,
                                    style: AppTypography.caption.copyWith(
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                                ),
                            ],
                          ),
                          const SizedBox(height: AppSpacing.s3),

                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: AppSpacing.s3,
                              vertical: AppSpacing.s2,
                            ),
                            decoration: BoxDecoration(
                              color: AppColors.infoSubtle,
                              borderRadius: BorderRadius.circular(AppRadius.sm),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const Icon(
                                  Icons.people_outline,
                                  size: 16,
                                  color: AppColors.info,
                                ),
                                const SizedBox(width: 6),
                                Flexible(
                                  child: Text(
                                    '${job.vacancies} Vacanc${job.vacancies > 1 ? "ies" : "y"} Available',
                                    style: AppTypography.caption.copyWith(
                                      color: AppColors.info,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: AppSpacing.s4),

                          Wrap(
                            alignment: WrapAlignment.spaceBetween,
                            spacing: AppSpacing.s2,
                            runSpacing: AppSpacing.s2,
                            children: [
                              Row(
                                children: [
                                  const Icon(
                                    Icons.calendar_today_outlined,
                                    size: 14,
                                    color: AppColors.textTertiary,
                                  ),
                                  const SizedBox(width: 4),
                                  Flexible(
                                    child: Text(
                                      'Posted 2 hours ago',
                                      style: AppTypography.caption.copyWith(
                                        color: AppColors.textSecondary,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              SmartMatchBadge(category: job.matchCategory),
                            ],
                          ),
                          const SizedBox(height: AppSpacing.s4),

                          SizedBox(
                            width: double.infinity,
                            child: OutlinedButton(
                              onPressed: () =>
                                  context.go(Routes.teacherJobDetail(job.id)),
                              style: OutlinedButton.styleFrom(
                                side: const BorderSide(
                                  color: AppColors.borderDefault,
                                  width: 1.2,
                                ),
                                padding: const EdgeInsets.symmetric(
                                  vertical: AppSpacing.s3,
                                ),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(
                                    AppRadius.lg,
                                  ),
                                ),
                              ),
                              child: Text(
                                'View Details',
                                style: AppTypography.buttonText.copyWith(
                                  color: AppColors.textPrimary,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    );
                  },
                );
              },
              loading: () => const Center(
                child: Padding(
                  padding: EdgeInsets.all(AppSpacing.s8),
                  child: CircularProgressIndicator(),
                ),
              ),
              error: (err, st) => Center(
                child: Padding(
                  padding: const EdgeInsets.all(AppSpacing.s8),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(
                        Icons.wifi_off_rounded,
                        size: 48,
                        color: AppColors.error,
                      ),
                      const SizedBox(height: AppSpacing.s4),
                      Text(
                        'Could not load job listings.',
                        style: AppTypography.h4,
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: AppSpacing.s2),
                      Text(
                        'نوکریوں کی فہرست لوڈ نہیں ہو سکی۔',
                        style: AppTypography.urduLabel.copyWith(
                          color: AppColors.textSecondary,
                        ),
                        textDirection: TextDirection.rtl,
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: AppSpacing.s4),
                      ElevatedButton.icon(
                        onPressed: () =>
                            ref.invalidate(teacherJobBrowseProvider),
                        icon: const Icon(Icons.refresh, size: 16),
                        label: const Text('Retry'),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
