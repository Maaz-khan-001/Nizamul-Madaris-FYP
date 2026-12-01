import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/route_guards.dart';
import '../../../../providers/platform_providers.dart';
import '../../../../shared/widgets/ui/ui.dart';
import '../../../../theme/app_theme_tokens.dart';
import '../../../tenant/presentation/providers/tenant_notifier.dart';
import '../../../tenant/presentation/widgets/tenant_subpage_header.dart';
import '../providers/academic_providers.dart';
import '../widgets/academic_results_hub_widgets.dart';

class AcademicResultsHubScreen extends ConsumerStatefulWidget {
  const AcademicResultsHubScreen({super.key});

  @override
  ConsumerState<AcademicResultsHubScreen> createState() =>
      _AcademicResultsHubScreenState();
}

class _AcademicResultsHubScreenState
    extends ConsumerState<AcademicResultsHubScreen> {
  final _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _onSearchChanged(String value) {
    ref.read(academicResultsListProvider.notifier).setSearch(value.trim());
  }

  void _setTrack(String track) {
    final current = ref.read(academicResultsListProvider).filter;
    ref
        .read(academicResultsListProvider.notifier)
        .setFilter(current.copyWith(track: track));
  }

  void _setStatus(String status) {
    ref.read(academicResultsListProvider.notifier).setStatus(status);
  }

  void _clearFilters() {
    _searchController.clear();
    ref.read(academicResultsListProvider.notifier).clearFilters();
  }

  void _showNewResultDialog(BuildContext context, bool isHybrid) {
    Future<dynamic>.value();
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(academicResultsListProvider);
    final rbac = ref.watch(rbacProvider);
    final profile = ref.watch(tenantProfileProvider).asData?.value;
    final isHybrid = profile?.isHybrid ?? rbac.isHybridTenant;
    final writeLocked = profile?.isTenantWriteLocked ?? false;
    final canSubmit = rbac.canEnterResults && !writeLocked;
    final canManageConfigs =
        (rbac.isOwnerAdmin || rbac.isAcademicManager) && !writeLocked;

    final filteredItems = state.filteredSubmissions;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const TenantSubpageHeader(
          fallbackRoute: Routes.tenantDashboard,
          titleEn: 'Academic Results',
          titleUr: 'تعلیمی نتائج',
        ),
        Expanded(
          child: ColoredBox(
            color: AppColors.surfaceCanvas,
            child: RefreshIndicator(
              onRefresh: () =>
                  ref.read(academicResultsListProvider.notifier).loadResults(),
              child: ListView(
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.s4,
                  AppSpacing.s3,
                  AppSpacing.s4,
                  AppSpacing.s8,
                ),
                children: [
                  LayoutBuilder(
                    builder: (context, constraints) {
                      final isWide = constraints.maxWidth > 600;
                      final cards = [
                        AcademicStatCard(
                          labelEn: 'Total Sheets',
                          labelUr: 'کل رزلٹ شیٹس',
                          value: state.submissions.length.toString(),
                          icon: Icons.assignment_outlined,
                          accentColor: AppColors.primary,
                        ),
                        AcademicStatCard(
                          labelEn: 'Students Graded',
                          labelUr: 'درجہ بند طلباء',
                          value: state.totalGradedStudents.toString(),
                          icon: Icons.people_outline_rounded,
                          accentColor: const Color(0xFF1E6091),
                        ),
                        AcademicStatCard(
                          labelEn: 'Class Average',
                          labelUr: 'اوسط فیصد',
                          value:
                              '${state.overallAveragePercentage.toStringAsFixed(1)}%',
                          icon: Icons.trending_up_rounded,
                          accentColor: AppColors.success,
                        ),
                      ];

                      if (isWide) {
                        return Row(
                          children: [
                            for (var i = 0; i < cards.length; i++) ...[
                              if (i > 0) const SizedBox(width: AppSpacing.s3),
                              Expanded(child: cards[i]),
                            ],
                          ],
                        );
                      }

                      return Column(
                        children: [
                          Row(
                            children: [
                              Expanded(child: cards[0]),
                              const SizedBox(width: AppSpacing.s3),
                              Expanded(child: cards[1]),
                            ],
                          ),
                          const SizedBox(height: AppSpacing.s3),
                          Row(children: [Expanded(child: cards[2])]),
                        ],
                      );
                    },
                  ),
                  const SizedBox(height: AppSpacing.s4),

                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: [
                        if (canSubmit) ...[
                          FilledButton.icon(
                            onPressed: () =>
                                _showNewResultDialog(context, isHybrid),
                            style: FilledButton.styleFrom(
                              backgroundColor: AppColors.primary,
                              foregroundColor: AppColors.textInverse,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(
                                  AppRadius.md,
                                ),
                              ),
                            ),
                            icon: const Icon(Icons.edit_note_rounded, size: 18),
                            label: const Text('Enter Student Marks'),
                          ),
                          const SizedBox(width: AppSpacing.s2),
                        ],
                        OutlinedButton.icon(
                          onPressed: () =>
                              context.push('/tenant/academics/syllabus-files'),
                          style: OutlinedButton.styleFrom(
                            foregroundColor: AppColors.textPrimary,
                            side: const BorderSide(
                              color: AppColors.borderDefault,
                            ),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(AppRadius.md),
                            ),
                          ),
                          icon: const Icon(
                            Icons.picture_as_pdf_outlined,
                            size: 16,
                            color: AppColors.error,
                          ),
                          label: const Text('Result PDFs & Syllabus'),
                        ),
                        if (canManageConfigs) ...[
                          const SizedBox(width: AppSpacing.s2),
                          OutlinedButton.icon(
                            onPressed: () =>
                                context.push('/tenant/academics/grade-bands'),
                            style: OutlinedButton.styleFrom(
                              foregroundColor: AppColors.textPrimary,
                              side: const BorderSide(
                                color: AppColors.borderDefault,
                              ),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(
                                  AppRadius.md,
                                ),
                              ),
                            ),
                            icon: const Icon(
                              Icons.grade_outlined,
                              size: 16,
                              color: Color(0xFF2A9D8F),
                            ),
                            label: const Text('Grade Bands (گریڈز)'),
                          ),
                        ],
                      ],
                    ),
                  ),
                  const SizedBox(height: AppSpacing.s4),

                  AppTextField(
                    label: 'Search Results',
                    urduLabel: 'نتائج تلاش کریں',
                    controller: _searchController,
                    hint: 'Search by Darja, Class, Year, Term, or Submitter...',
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
                              _onSearchChanged('');
                            },
                          )
                        : null,
                    onChanged: _onSearchChanged,
                  ),
                  const SizedBox(height: AppSpacing.s3),

                  Wrap(
                    alignment: WrapAlignment.spaceBetween,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    spacing: AppSpacing.s2,
                    runSpacing: AppSpacing.s1,
                    children: [
                      Text(
                        'FILTER TRACK:',
                        style: AppTypography.caption.copyWith(
                          color: AppColors.textTertiary,
                          fontWeight: FontWeight.w600,
                          letterSpacing: 0.6,
                        ),
                      ),
                      if (state.filter.hasActiveFilters)
                        TextButton(
                          onPressed: _clearFilters,
                          style: TextButton.styleFrom(
                            padding: EdgeInsets.zero,
                            minimumSize: const Size(0, 0),
                            tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                          ),
                          child: Text(
                            'Clear Filters',
                            style: AppTypography.caption.copyWith(
                              color: AppColors.primary,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.s2),
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: [
                        if (isHybrid) ...[
                          _FilterChip(
                            label: 'All Tracks (تمام)',
                            selected: state.filter.track == 'all',
                            onTap: () => _setTrack('all'),
                          ),
                          const SizedBox(width: AppSpacing.s2),
                          _FilterChip(
                            label: 'Madrasa (مدرسہ)',
                            selected: state.filter.track == 'dars_e_nizami',
                            onTap: () => _setTrack('dars_e_nizami'),
                          ),
                          const SizedBox(width: AppSpacing.s2),
                          _FilterChip(
                            label: 'School Track (سکول)',
                            selected: state.filter.track == 'school_track',
                            onTap: () => _setTrack('school_track'),
                          ),
                          const SizedBox(width: AppSpacing.s4),
                          Container(
                            width: 1,
                            height: 20,
                            color: AppColors.borderDefault,
                          ),
                          const SizedBox(width: AppSpacing.s4),
                        ],
                        _FilterChip(
                          label: 'All Status',
                          selected: state.filter.status == 'all',
                          onTap: () => _setStatus('all'),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: AppSpacing.s4),

                  if (state.isLoading)
                    const Padding(
                      padding: EdgeInsets.symmetric(vertical: AppSpacing.s12),
                      child: Center(
                        child: CircularProgressIndicator(
                          color: AppColors.primary,
                        ),
                      ),
                    )
                  else if (state.errorMessage != null)
                    AppErrorState(
                      title: 'Failed to load results',
                      subtitle: state.errorMessage!,
                      onRetry: () => ref
                          .read(academicResultsListProvider.notifier)
                          .loadResults(),
                    )
                  else if (filteredItems.isEmpty)
                    _EmptyResultsState(
                      hasFilter: state.filter.hasActiveFilters,
                      canSubmit: canSubmit,
                      onEnterResult: () =>
                          _showNewResultDialog(context, isHybrid),
                      onClearFilters: _clearFilters,
                    )
                  else ...[
                    Text(
                      'PUBLISHED RESULT SHEETS (${filteredItems.length})',
                      style: AppTypography.caption.copyWith(
                        color: AppColors.textTertiary,
                        fontWeight: FontWeight.w600,
                        letterSpacing: 0.6,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.s3),
                    for (final submission in filteredItems)
                      AcademicResultSubmissionCard(
                        submission: submission,
                        onView: () => context.push(
                          '/tenant/academics/results/${submission.id}?track=${submission.track}',
                        ),
                      ),
                  ],
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _FilterChip extends StatelessWidget {
  const _FilterChip({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return FilterChip(
      label: Text(label),
      selected: selected,
      onSelected: (_) => onTap(),
      backgroundColor: AppColors.surfaceDefault,
      labelStyle: AppTypography.caption.copyWith(
        color: selected ? AppColors.textInverse : AppColors.textSecondary,
        fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
      ),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppRadius.md),
        side: BorderSide(
          color: selected ? AppColors.primary : AppColors.borderDefault,
        ),
      ),
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.s3,
        vertical: AppSpacing.s1,
      ),
    );
  }
}

class _EmptyResultsState extends StatelessWidget {
  const _EmptyResultsState({
    required this.hasFilter,
    required this.canSubmit,
    required this.onEnterResult,
    required this.onClearFilters,
  });

  final bool hasFilter;
  final bool canSubmit;
  final VoidCallback onEnterResult;
  final VoidCallback onClearFilters;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.s8),
      decoration: BoxDecoration(
        color: AppColors.surfaceDefault,
        borderRadius: BorderRadius.circular(AppRadius.xl),
        border: Border.all(color: AppColors.borderDefault),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            padding: const EdgeInsets.all(AppSpacing.s5),
            decoration: const BoxDecoration(
              color: AppColors.primarySubtle,
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.school_outlined,
              size: 48,
              color: AppColors.primary,
            ),
          ),
          const SizedBox(height: AppSpacing.s4),
          Text(
            hasFilter
                ? 'No Result Sheets Match Your Filter'
                : 'No Academic Results Published Yet',
            style: AppTypography.h4.copyWith(
              color: AppColors.textPrimary,
              fontWeight: FontWeight.w700,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 2),
          Text(
            hasFilter
                ? 'آپ کے منتخب کردہ فلٹر کے مطابق کوئی نتیجہ نہیں ملا'
                : 'ابھی تک کوئی تعلیمی نتیجہ شائع نہیں ہوا',
            style: AppTypography.bodySmall.copyWith(
              color: AppColors.textSecondary,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: AppSpacing.s2),
          Text(
            hasFilter
                ? 'Try adjusting your search keywords, track, or status filters.'
                : 'Enter exam marks for Dars-e-Nizami darjaat or school classes to publish locked result sheets with portable student academic records.',
            style: AppTypography.caption.copyWith(
              color: AppColors.textTertiary,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: AppSpacing.s6),
          if (hasFilter)
            OutlinedButton(
              onPressed: onClearFilters,
              child: const Text('Clear Filters'),
            )
          else if (canSubmit)
            FilledButton.icon(
              onPressed: onEnterResult,
              style: FilledButton.styleFrom(
                backgroundColor: AppColors.primary,
                foregroundColor: AppColors.textInverse,
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.s5,
                  vertical: AppSpacing.s3,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(AppRadius.md),
                ),
              ),
              icon: const Icon(Icons.add_rounded, size: 18),
              label: const Text('Enter First Result Sheet'),
            ),
        ],
      ),
    );
  }
}
