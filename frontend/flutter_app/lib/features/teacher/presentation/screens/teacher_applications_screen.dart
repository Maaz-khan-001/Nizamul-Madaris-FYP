import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/route_guards.dart';
import '../../../../core/config/env_config.dart';
import '../../../../core/utils/date_formatter.dart';
import '../../../../shared/widgets/ui/ui.dart';
import '../../../../theme/app_theme_tokens.dart';
import '../providers/teacher_providers.dart';
import '../widgets/teacher_subpage_header.dart';

class TeacherApplicationsScreen extends ConsumerStatefulWidget {
  const TeacherApplicationsScreen({super.key});

  @override
  ConsumerState<TeacherApplicationsScreen> createState() =>
      _TeacherApplicationsScreenState();
}

class _TeacherApplicationsScreenState
    extends ConsumerState<TeacherApplicationsScreen> {
  final _searchCtrl = TextEditingController();
  String _selectedFilter = 'All';

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  Widget _buildMadrasaAvatar({
    required String? logoUrl,
    required String name,
    double radius = 22,
  }) {
    if (logoUrl != null && logoUrl.trim().isNotEmpty) {
      final resolvedUrl = logoUrl.startsWith('/')
          ? '${EnvConfig.apiBaseUrl}${logoUrl.trim()}'
          : logoUrl.trim();
      return CircleAvatar(
        radius: radius,
        backgroundColor: AppColors.primarySubtle,
        backgroundImage: NetworkImage(resolvedUrl),
        onBackgroundImageError: (_, error) {},
      );
    }
    return CircleAvatar(
      radius: radius,
      backgroundColor: AppColors.primarySubtle,
      child: Text(
        name.isNotEmpty ? name[0].toUpperCase() : 'M',
        style: TextStyle(
          color: AppColors.primary,
          fontWeight: FontWeight.bold,
          fontSize: radius * 0.8,
        ),
      ),
    );
  }

  Future<void> _showWithdrawDialog(
    BuildContext context,
    String applicationId,
  ) async {}

  Future<void> _showAcceptOfferDialog(
    BuildContext context,
    String applicationId,
    String jobTitle,
  ) async {}

  Future<void> _showDeclineOfferDialog(
    BuildContext context,
    String applicationId,
  ) async {}

  @override
  Widget build(BuildContext context) {
    final appsAsync = ref.watch(teacherApplicationsProvider);

    return Scaffold(
      backgroundColor: AppColors.surfaceSunken,
      body: TeacherSubpageScaffold(
        header: const TeacherSubpageHeader(
          fallbackRoute: Routes.teacherDashboard,
          titleEn: 'My Applications',
          titleUr: 'میری درخواستیں',
          subtitleEn: 'Jobs & applications',
        ),
        body: appsAsync.when(
          data: (apps) {
            final searchQ = _searchCtrl.text.trim().toLowerCase();
            var filtered = apps.where((a) {
              final title = (a.jobPosting?.title ?? '').toLowerCase();
              final inst = (a.jobPosting?.institutionName ?? a.tenantId)
                  .toLowerCase();
              final matchesQ =
                  searchQ.isEmpty ||
                  title.contains(searchQ) ||
                  inst.contains(searchQ);
              if (_selectedFilter == 'All') return matchesQ;
              return matchesQ &&
                  a.status.toLowerCase() == _selectedFilter.toLowerCase();
            }).toList();

            final categories = [
              'All',
              'Submitted',
              'Viewed',
              'Shortlisted',
              'Offered',
              'Accepted',
              'Rejected',
            ];

            return CustomScrollView(
              slivers: [
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(
                      AppSpacing.s6,
                      AppSpacing.s6,
                      AppSpacing.s6,
                      AppSpacing.s3,
                    ),
                    child: TextField(
                      controller: _searchCtrl,
                      decoration: InputDecoration(
                        hintText: 'Search by job title or madrasa...',
                        prefixIcon: const Icon(
                          Icons.search,
                          color: AppColors.textTertiary,
                        ),
                        suffixIcon: _searchCtrl.text.isNotEmpty
                            ? IconButton(
                                icon: const Icon(Icons.clear, size: 20),
                                onPressed: () {
                                  setState(() {
                                    _searchCtrl.clear();
                                  });
                                },
                              )
                            : null,
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: AppSpacing.s4,
                          vertical: AppSpacing.s3,
                        ),
                        filled: true,
                        fillColor: Colors.white,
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
                      onChanged: (_) => setState(() {}),
                    ),
                  ),
                ),
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.s6,
                    ),
                    child: SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: Row(
                        children: categories.map((cat) {
                          int count = apps.length;
                          if (cat != 'All') {
                            count = apps
                                .where(
                                  (a) =>
                                      a.status.toLowerCase() ==
                                      cat.toLowerCase(),
                                )
                                .length;
                          }

                          final isSelected = _selectedFilter == cat;
                          return Padding(
                            padding: const EdgeInsets.only(
                              right: AppSpacing.s2,
                            ),
                            child: ChoiceChip(
                              label: Text('$cat ($count)'),
                              selected: isSelected,
                              onSelected: (val) {
                                if (val) {
                                  setState(() {
                                    _selectedFilter = cat;
                                  });
                                }
                              },
                              backgroundColor: Colors.white,
                              labelStyle: TextStyle(
                                color: isSelected
                                    ? AppColors.textInverse
                                    : AppColors.textPrimary,
                                fontWeight: isSelected
                                    ? FontWeight.bold
                                    : FontWeight.normal,
                              ),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(
                                  AppRadius.md,
                                ),
                                side: BorderSide(
                                  color: isSelected
                                      ? AppColors.primary
                                      : AppColors.borderDefault,
                                ),
                              ),
                            ),
                          );
                        }).toList(),
                      ),
                    ),
                  ),
                ),
                const SliverToBoxAdapter(
                  child: SizedBox(height: AppSpacing.s4),
                ),
                if (filtered.isEmpty)
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppSpacing.s6,
                      ),
                      child: AppCard(
                        child: Padding(
                          padding: const EdgeInsets.all(AppSpacing.s8),
                          child: Center(
                            child: Column(
                              children: [
                                const Icon(
                                  Icons.assignment_outlined,
                                  size: 48,
                                  color: AppColors.textTertiary,
                                ),
                                const SizedBox(height: AppSpacing.s3),
                                Text(
                                  'No applications found',
                                  style: AppTypography.h3,
                                ),
                                const SizedBox(height: AppSpacing.s1),
                                Text(
                                  _selectedFilter == 'All'
                                      ? 'You have not submitted any job applications yet.'
                                      : 'No applications match filter "$_selectedFilter".',
                                  style: AppTypography.caption.copyWith(
                                    color: AppColors.textSecondary,
                                  ),
                                  textAlign: TextAlign.center,
                                ),
                                const SizedBox(height: AppSpacing.s4),
                                ElevatedButton(
                                  onPressed: () =>
                                      context.go(Routes.teacherJobs),
                                  child: const Text('Browse Job Postings'),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                  )
                else
                  SliverPadding(
                    padding: const EdgeInsets.fromLTRB(
                      AppSpacing.s6,
                      0,
                      AppSpacing.s6,
                      AppSpacing.s6,
                    ),
                    sliver: SliverList(
                      delegate: SliverChildBuilderDelegate((ctx, idx) {
                        final app = filtered[idx];
                        final st = app.status.toLowerCase();
                        final job = app.jobPosting;

                        final jobTitle = job?.title ?? 'Teaching Position';
                        final instName =
                            job?.institutionName ?? 'Madrasah Al-Ilm';
                        final location = job?.location ?? 'Lahore, Punjab';
                        final logoUrl = job?.tenantLogoUrl;

                        Color badgeBg = AppColors.infoSubtle;
                        Color badgeText = AppColors.info;
                        String badgeLabel = 'Submitted';

                        if (st == 'viewed') {
                          badgeBg = AppColors.infoSubtle;
                          badgeText = AppColors.info;
                          badgeLabel = 'Viewed';
                        } else if (st == 'shortlisted') {
                          badgeBg = AppColors.successSubtle;
                          badgeText = AppColors.success;
                          badgeLabel = 'Shortlisted';
                        } else if (st == 'offered') {
                          badgeBg = AppColors.warningSubtle;
                          badgeText = AppColors.warning;
                          badgeLabel = 'Offered';
                        } else if (st == 'accepted') {
                          badgeBg = AppColors.successSubtle;
                          badgeText = AppColors.success;
                          badgeLabel = 'Accepted ✓';
                        } else if (st == 'rejected') {
                          badgeBg = AppColors.errorSubtle;
                          badgeText = AppColors.error;
                          badgeLabel = 'Rejected';
                        } else if (st == 'withdrawn') {
                          badgeBg = AppColors.surfaceSunken;
                          badgeText = AppColors.textTertiary;
                          badgeLabel = 'Withdrawn';
                        }

                        return AppCard(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  _buildMadrasaAvatar(
                                    logoUrl: logoUrl,
                                    name: instName,
                                    radius: 24,
                                  ),
                                  const SizedBox(width: AppSpacing.s3),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          jobTitle,
                                          style: AppTypography.h3.copyWith(
                                            fontWeight: FontWeight.w700,
                                          ),
                                        ),
                                        const SizedBox(height: 2),
                                        Text(
                                          instName,
                                          style: AppTypography.caption.copyWith(
                                            color: AppColors.primary,
                                            fontWeight: FontWeight.w600,
                                          ),
                                        ),
                                        const SizedBox(height: 4),
                                        Row(
                                          children: [
                                            const Icon(
                                              Icons.location_on_outlined,
                                              size: 13,
                                              color: AppColors.textTertiary,
                                            ),
                                            const SizedBox(width: 3),
                                            Expanded(
                                              child: Text(
                                                '$location · Applied ${app.submittedAt != null ? AppDateFormatter.formatDate(app.submittedAt!) : "recently"}',
                                                style: AppTypography.caption
                                                    .copyWith(
                                                      color: AppColors
                                                          .textSecondary,
                                                    ),
                                                overflow: TextOverflow.ellipsis,
                                              ),
                                            ),
                                          ],
                                        ),
                                        const SizedBox(height: AppSpacing.s2),
                                        Align(
                                          alignment: Alignment.centerLeft,
                                          child: Container(
                                            padding: const EdgeInsets.symmetric(
                                              horizontal: 10,
                                              vertical: 4,
                                            ),
                                            decoration: BoxDecoration(
                                              color: badgeBg,
                                              borderRadius:
                                                  BorderRadius.circular(
                                                    AppRadius.sm,
                                                  ),
                                            ),
                                            child: Text(
                                              badgeLabel,
                                              style: AppTypography.caption
                                                  .copyWith(
                                                    color: badgeText,
                                                    fontWeight: FontWeight.bold,
                                                  ),
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: AppSpacing.s4),

                              if (st == 'submitted') ...[
                                Container(
                                  padding: const EdgeInsets.all(AppSpacing.s3),
                                  decoration: BoxDecoration(
                                    color: AppColors.surfaceSunken,
                                    borderRadius: BorderRadius.circular(
                                      AppRadius.md,
                                    ),
                                  ),
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        'Application submitted',
                                        style: AppTypography.caption.copyWith(
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                      const SizedBox(height: 2),
                                      Text(
                                        'The institution has not viewed your application yet.',
                                        style: AppTypography.caption.copyWith(
                                          color: AppColors.textSecondary,
                                        ),
                                      ),
                                      const SizedBox(height: 4),
                                      Text(
                                        'آپ درخواست منظور ہونے سے پہلے اسے واپس لے سکتے ہیں۔',
                                        textAlign: TextAlign.right,
                                        style: AppTypography.caption.copyWith(
                                          color: AppColors.primary,
                                          fontSize: 12,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                const SizedBox(height: AppSpacing.s4),
                              ] else if (st == 'viewed') ...[
                                Container(
                                  padding: const EdgeInsets.all(AppSpacing.s3),
                                  decoration: BoxDecoration(
                                    color: AppColors.infoSubtle,
                                    borderRadius: BorderRadius.circular(
                                      AppRadius.md,
                                    ),
                                  ),
                                  child: Text(
                                    'Viewed by institution · Withdrawal available',
                                    style: AppTypography.caption.copyWith(
                                      color: AppColors.info,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ),
                                const SizedBox(height: AppSpacing.s4),
                              ] else if (st == 'shortlisted') ...[
                                Container(
                                  padding: const EdgeInsets.all(AppSpacing.s3),
                                  decoration: BoxDecoration(
                                    color: AppColors.successSubtle,
                                    borderRadius: BorderRadius.circular(
                                      AppRadius.md,
                                    ),
                                  ),
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        'Shortlisted for next review',
                                        style: AppTypography.caption.copyWith(
                                          color: AppColors.success,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                      const SizedBox(height: 2),
                                      Text(
                                        'Your profile matched the published subject and location criteria.',
                                        style: AppTypography.caption.copyWith(
                                          color: AppColors.textSecondary,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                const SizedBox(height: AppSpacing.s4),
                              ] else if (st == 'offered') ...[
                                Container(
                                  padding: const EdgeInsets.all(AppSpacing.s4),
                                  decoration: BoxDecoration(
                                    color: AppColors.warningSubtle,
                                    borderRadius: BorderRadius.circular(
                                      AppRadius.md,
                                    ),
                                    border: Border.all(
                                      color: AppColors.warning.withValues(
                                        alpha: 0.4,
                                      ),
                                    ),
                                  ),
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Row(
                                        children: [
                                          const Icon(
                                            Icons.workspace_premium,
                                            color: AppColors.warning,
                                            size: 20,
                                          ),
                                          const SizedBox(width: AppSpacing.s2),
                                          Text(
                                            'Offer received',
                                            style: AppTypography.h4.copyWith(
                                              fontWeight: FontWeight.bold,
                                              color: AppColors.warning,
                                            ),
                                          ),
                                        ],
                                      ),
                                      const SizedBox(height: AppSpacing.s1),
                                      Text(
                                        'The institution has offered you this position. Review the posting before accepting or declining.',
                                        style: AppTypography.caption.copyWith(
                                          color: AppColors.textSecondary,
                                        ),
                                      ),
                                      const SizedBox(height: AppSpacing.s4),
                                      Row(
                                        children: [
                                          Expanded(
                                            child: OutlinedButton(
                                              onPressed: () =>
                                                  _showDeclineOfferDialog(
                                                    context,
                                                    app.id,
                                                  ),
                                              child: const Text(
                                                'Decline offer',
                                              ),
                                            ),
                                          ),
                                          const SizedBox(width: AppSpacing.s3),
                                          Expanded(
                                            child: ElevatedButton(
                                              onPressed: () =>
                                                  _showAcceptOfferDialog(
                                                    context,
                                                    app.id,
                                                    jobTitle,
                                                  ),
                                              style: ElevatedButton.styleFrom(
                                                backgroundColor:
                                                    AppColors.primary,
                                                foregroundColor: Colors.white,
                                              ),
                                              child: const Text('Accept offer'),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ],
                                  ),
                                ),
                                const SizedBox(height: AppSpacing.s4),
                              ] else if (st == 'accepted') ...[
                                Container(
                                  padding: const EdgeInsets.all(AppSpacing.s3),
                                  decoration: BoxDecoration(
                                    color: AppColors.successSubtle,
                                    borderRadius: BorderRadius.circular(
                                      AppRadius.md,
                                    ),
                                  ),
                                  child: Text(
                                    'Staff appointment created. Your accepted offer created an official staff appointment.',
                                    style: AppTypography.caption.copyWith(
                                      color: AppColors.success,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ),
                                const SizedBox(height: AppSpacing.s4),
                              ],

                              Wrap(
                                alignment: WrapAlignment.spaceBetween,
                                spacing: AppSpacing.s2,
                                runSpacing: AppSpacing.s2,
                                children: [
                                  OutlinedButton(
                                    onPressed: () => context.push(
                                      Routes.teacherJobDetail(app.jobPostingId),
                                    ),
                                    style: OutlinedButton.styleFrom(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: AppSpacing.s4,
                                        vertical: AppSpacing.s2,
                                      ),
                                    ),
                                    child: const Text('View details'),
                                  ),
                                  if (st == 'submitted' ||
                                      st == 'viewed' ||
                                      st == 'shortlisted')
                                    TextButton(
                                      onPressed: () =>
                                          _showWithdrawDialog(context, app.id),
                                      child: const Text(
                                        'Withdraw',
                                        style: TextStyle(
                                          color: AppColors.error,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                    ),
                                ],
                              ),
                            ],
                          ),
                        );
                      }, childCount: filtered.length),
                    ),
                  ),
              ],
            );
          },
          loading: () => const Center(
            child: Padding(
              padding: EdgeInsets.all(AppSpacing.s8),
              child: CircularProgressIndicator(),
            ),
          ),
          error: (err, _) => Center(
            child: Padding(
              padding: const EdgeInsets.all(AppSpacing.s8),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(
                    Icons.error_outline,
                    size: 48,
                    color: AppColors.error,
                  ),
                  const SizedBox(height: AppSpacing.s4),
                  Text(
                    'Could not load applications.',
                    style: AppTypography.h4,
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: AppSpacing.s2),
                  Text(
                    'درخواستیں لوڈ نہیں ہو سکیں۔',
                    style: AppTypography.urduLabel.copyWith(
                      color: AppColors.textSecondary,
                    ),
                    textDirection: TextDirection.rtl,
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: AppSpacing.s4),
                  ElevatedButton.icon(
                    onPressed: () =>
                        ref.invalidate(teacherApplicationsProvider),
                    icon: const Icon(Icons.refresh, size: 16),
                    label: const Text('Retry'),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
