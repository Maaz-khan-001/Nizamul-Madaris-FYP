import '../../../../core/config/env_config.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/route_guards.dart';
import '../../../../shared/widgets/layout/responsive_layout.dart';
import '../../../../shared/widgets/ui/ui.dart';
import '../../../../theme/app_theme_tokens.dart';
import '../../data/models/teacher_dto.dart';
import '../teacher_feedback.dart';
import '../providers/teacher_providers.dart';
import '../widgets/frozen_account_banner.dart';
import '../widgets/smart_match_badge.dart';

class TeacherDashboardScreen extends ConsumerWidget {
  Widget _buildMadrasaAvatar({
    required String? logoUrl,
    required String name,
    double radius = 22,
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

  Widget _buildTeacherAvatar(TeacherProfileDto profile, {double radius = 28}) {
    final photoUrl = profile.photoUrl?.trim();
    if (photoUrl != null && photoUrl.isNotEmpty) {
      final resolvedUrl =
          photoUrl.startsWith('http://') || photoUrl.startsWith('https://')
          ? photoUrl
          : '${EnvConfig.apiBaseUrl}${photoUrl.startsWith('/') ? photoUrl : '/$photoUrl'}';
      return Container(
        width: radius * 2,
        height: radius * 2,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          border: Border.all(color: AppColors.primarySubtleBorder, width: 2),
          boxShadow: [
            BoxShadow(
              color: AppColors.primary.withValues(alpha: 0.12),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: ClipOval(
          child: Image.network(
            resolvedUrl,
            width: radius * 2,
            height: radius * 2,
            fit: BoxFit.cover,
            errorBuilder: (context, error, stackTrace) =>
                _buildFallbackTeacherAvatar(profile, radius),
          ),
        ),
      );
    }
    return _buildFallbackTeacherAvatar(profile, radius);
  }

  Widget _buildFallbackTeacherAvatar(TeacherProfileDto profile, double radius) {
    return Container(
      width: radius * 2,
      height: radius * 2,
      decoration: BoxDecoration(
        color: AppColors.primarySubtle,
        shape: BoxShape.circle,
        border: Border.all(color: AppColors.primarySubtleBorder, width: 2),
      ),
      child: Center(
        child: Text(
          profile.fullName.isNotEmpty ? profile.fullName[0].toUpperCase() : 'T',
          style: AppTypography.h3.copyWith(
            color: AppColors.primary,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
    );
  }

  const TeacherDashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final profileAsync = ref.watch(teacherProfileProvider);
    final jobsAsync = ref.watch(teacherJobBrowseProvider);
    final appsAsync = ref.watch(teacherApplicationsProvider);

    final apps = appsAsync.asData?.value ?? [];
    final activeAppsCount = apps
        .where((a) => a.status != 'withdrawn' && a.status != 'rejected')
        .length;
    final shortlistedCount = apps
        .where((a) => a.status == 'shortlisted' || a.status == 'offered')
        .length;
    final matchingJobsCount = jobsAsync.asData?.value.length ?? 0;

    final viewportWidth = MediaQuery.sizeOf(context).width;
    return SingleChildScrollView(
      padding: EdgeInsets.symmetric(
        horizontal: ResponsivePageWidth.horizontalPadding(viewportWidth),
        vertical: AppSpacing.s6,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          profileAsync.when(
            data: (profile) {
              if (profile == null) return const SizedBox.shrink();
              return Column(
                children: [
                  if (profile.status == 'frozen' ||
                      profile.status == 'suspended')
                    FrozenAccountBanner(
                      onReactivate: () {
                        context.go(Routes.teacherProfileEdit);
                      },
                    ),
                  Container(
                    margin: const EdgeInsets.only(bottom: AppSpacing.s6),
                    padding: const EdgeInsets.all(AppSpacing.s6),
                    decoration: BoxDecoration(
                      color: AppColors.surfaceCanvas,
                      borderRadius: BorderRadius.circular(AppRadius.lg),
                      border: Border.all(color: AppColors.borderDefault),
                      boxShadow: const [
                        BoxShadow(
                          color: Color(0x0A000000),
                          blurRadius: 10,
                          offset: Offset(0, 4),
                        ),
                      ],
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            _buildTeacherAvatar(profile, radius: 28),
                            const SizedBox(width: AppSpacing.s4),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Wrap(
                                    crossAxisAlignment:
                                        WrapCrossAlignment.center,
                                    spacing: AppSpacing.s2,
                                    runSpacing: 2,
                                    children: [
                                      Text(
                                        profile.fullName,
                                        style: AppTypography.h3,
                                      ),
                                      if (profile.fullNameUr.trim().isNotEmpty)
                                        Text(
                                          profile.fullNameUr.trim(),
                                          style: AppTypography.urduHeading
                                              .copyWith(
                                                fontSize: 18,
                                                color: AppColors.primary,
                                                fontWeight: FontWeight.w600,
                                              ),
                                        ),
                                    ],
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    '${profile.highestSanadTitle.isNotEmpty ? profile.highestSanadTitle : "Madrasa Educator"} • ${profile.maslakTitle}',
                                    style: AppTypography.caption.copyWith(
                                      color: AppColors.textSecondary,
                                    ),
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(width: AppSpacing.s3),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: AppSpacing.s3,
                                vertical: AppSpacing.s1,
                              ),
                              decoration: BoxDecoration(
                                color: profile.status == 'approved'
                                    ? AppColors.successSubtle
                                    : AppColors.warningSubtle,
                                borderRadius: BorderRadius.circular(
                                  AppRadius.pill,
                                ),
                                border: Border.all(
                                  color: profile.status == 'approved'
                                      ? AppColors.success.withValues(alpha: 0.3)
                                      : AppColors.warning.withValues(
                                          alpha: 0.3,
                                        ),
                                ),
                              ),
                              child: Text(
                                profile.status == 'approved'
                                    ? 'Approved'
                                    : profile.status.toUpperCase(),
                                style: AppTypography.caption.copyWith(
                                  color: profile.status == 'approved'
                                      ? AppColors.success
                                      : AppColors.warning,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: AppSpacing.s4),
                        Wrap(
                          spacing: AppSpacing.s4,
                          runSpacing: AppSpacing.s2,
                          children: [
                            Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const Icon(
                                  Icons.location_on_outlined,
                                  size: 16,
                                  color: AppColors.textSecondary,
                                ),
                                const SizedBox(width: 4),
                                Text(
                                  profile.cityLocation.isNotEmpty
                                      ? profile.cityLocation
                                      : 'Pakistan',
                                  style: AppTypography.caption.copyWith(
                                    color: AppColors.textSecondary,
                                  ),
                                ),
                              ],
                            ),
                            Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const Icon(
                                  Icons.school_outlined,
                                  size: 16,
                                  color: AppColors.textSecondary,
                                ),
                                const SizedBox(width: 4),
                                Text(
                                  '${profile.yearsExperience} yrs experience',
                                  style: AppTypography.caption.copyWith(
                                    color: AppColors.textSecondary,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              );
            },
            loading: () => const LinearProgressIndicator(),
            error: (err, _) => const SizedBox.shrink(),
          ),

          Container(
            padding: const EdgeInsets.symmetric(
              vertical: AppSpacing.s4,
              horizontal: AppSpacing.s2,
            ),
            decoration: BoxDecoration(
              color: AppColors.surfaceCanvas,
              borderRadius: BorderRadius.circular(AppRadius.md),
              border: Border.all(color: AppColors.borderDefault),
            ),
            child: IntrinsicHeight(
              child: Row(
                children: [
                  _TeacherInsightCard(
                    label: 'Active Apps',
                    value: '$activeAppsCount',
                  ),
                  const VerticalDivider(width: 1),
                  _TeacherInsightCard(
                    label: 'Shortlisted',
                    value: '$shortlistedCount',
                    color: AppColors.primary,
                  ),
                  const VerticalDivider(width: 1),
                  _TeacherInsightCard(
                    label: 'Match Jobs',
                    value: '$matchingJobsCount',
                    color: AppColors.success,
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.s6),

          Text('Quick Actions', style: AppTypography.h4),
          const SizedBox(height: AppSpacing.s3),
          Row(
            children: [
              Expanded(
                child: AppCard(
                  padding: const EdgeInsets.symmetric(
                    vertical: AppSpacing.s4,
                    horizontal: AppSpacing.s2,
                  ),
                  onTap: () => context.go(Routes.teacherJobs),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(
                        Icons.search_rounded,
                        size: 28,
                        color: AppColors.primary,
                      ),
                      const SizedBox(height: AppSpacing.s2),
                      Text(
                        'Browse\nJobs',
                        textAlign: TextAlign.center,
                        style: AppTypography.bodySmall.copyWith(
                          fontWeight: FontWeight.bold,
                          height: 1.2,
                        ),
                      ),
                      const SizedBox(height: AppSpacing.s1),
                      Text(
                        'ملازمتیں تلاش کریں',
                        textAlign: TextAlign.center,
                        style: AppTypography.bodySmall.copyWith(
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(width: AppSpacing.s2),
              Expanded(
                child: AppCard(
                  padding: const EdgeInsets.symmetric(
                    vertical: AppSpacing.s4,
                    horizontal: AppSpacing.s2,
                  ),
                  onTap: () => context.go(Routes.teacherApplications),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(
                        Icons.assignment_turned_in_outlined,
                        size: 28,
                        color: AppColors.success,
                      ),
                      const SizedBox(height: AppSpacing.s2),
                      Text(
                        'My\nApplications',
                        textAlign: TextAlign.center,
                        style: AppTypography.bodySmall.copyWith(
                          fontWeight: FontWeight.bold,
                          height: 1.2,
                        ),
                      ),
                      const SizedBox(height: AppSpacing.s1),
                      Text(
                        'میری درخواستیں',
                        textAlign: TextAlign.center,
                        style: AppTypography.bodySmall.copyWith(
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(width: AppSpacing.s2),
              Expanded(
                child: AppCard(
                  padding: const EdgeInsets.symmetric(
                    vertical: AppSpacing.s4,
                    horizontal: AppSpacing.s2,
                  ),
                  onTap: () => context.go(Routes.teacherCredentials),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(
                        Icons.school_outlined,
                        size: 28,
                        color: AppColors.warning,
                      ),
                      const SizedBox(height: AppSpacing.s2),
                      Text(
                        'Credentials',
                        textAlign: TextAlign.center,
                        style: AppTypography.bodySmall.copyWith(
                          fontWeight: FontWeight.bold,
                          height: 1.2,
                        ),
                      ),
                      const SizedBox(height: AppSpacing.s1),
                      Text(
                        'اسناد و سرٹیفکیٹ',
                        textAlign: TextAlign.center,
                        style: AppTypography.bodySmall.copyWith(
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.s6),

          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('Recommended Postings', style: AppTypography.h4),
              TextButton(
                onPressed: () => context.go(Routes.teacherJobs),
                child: const Text('View All'),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.s2),

          jobsAsync.when(
            data: (jobs) {
              if (jobs.isEmpty) {
                return const AppCard(
                  child: Padding(
                    padding: EdgeInsets.all(AppSpacing.s6),
                    child: Center(
                      child: Text('No open job postings available right now.'),
                    ),
                  ),
                );
              }

              final topJobs = jobs.take(4).toList();

              return ListView.separated(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: topJobs.length,
                separatorBuilder: (context, index) =>
                    const SizedBox(height: AppSpacing.s4),
                itemBuilder: (ctx, idx) {
                  final job = topJobs[idx];
                  return AppCard(
                    onTap: () => context.go(Routes.teacherJobDetail(job.id)),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            SmartMatchBadge(category: job.matchCategory),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 2,
                              ),
                              decoration: BoxDecoration(
                                color: AppColors.primarySubtle,
                                borderRadius: BorderRadius.circular(
                                  AppRadius.sm,
                                ),
                              ),
                              child: Text(
                                '${job.vacancies} Position(s)',
                                style: AppTypography.caption.copyWith(
                                  color: AppColors.primary,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: AppSpacing.s3),
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            _buildMadrasaAvatar(
                              logoUrl: job.tenantLogoUrl,
                              name: job.institutionName,
                              radius: 22,
                            ),
                            const SizedBox(width: AppSpacing.s3),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    children: [
                                      Expanded(
                                        child: Text(
                                          job.institutionName,
                                          style: AppTypography.caption.copyWith(
                                            color: AppColors.textSecondary,
                                            fontWeight: FontWeight.w600,
                                          ),
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                      ),
                                      if (job.isVerified) ...[
                                        const SizedBox(width: 4),
                                        const Icon(
                                          Icons.verified,
                                          color: AppColors.primary,
                                          size: 15,
                                        ),
                                      ],
                                    ],
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    job.displayTitle,
                                    style: AppTypography.h3.copyWith(
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    '${job.location} • ${job.foundingYear != null ? "Est. ${job.foundingYear}" : "Est. 2017"}',
                                    style: AppTypography.caption.copyWith(
                                      color: AppColors.textTertiary,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: AppSpacing.s3),

                        Wrap(
                          spacing: AppSpacing.s2,
                          runSpacing: AppSpacing.s2,
                          children: [
                            if (job.primarySubject != null)
                              Chip(
                                label: Text(
                                  job.primarySubject!,
                                  style: AppTypography.caption,
                                ),
                                backgroundColor: AppColors.surfaceSunken,
                              ),
                            if (job.employmentType != null)
                              Chip(
                                label: Text(
                                  job.employmentType!.toUpperCase(),
                                  style: AppTypography.caption,
                                ),
                                backgroundColor: AppColors.surfaceSunken,
                              ),
                          ],
                        ),
                        if (job.matchExplanation != null &&
                            job.matchExplanation!.summary.isNotEmpty) ...[
                          const SizedBox(height: AppSpacing.s3),
                          Text(
                            job.matchExplanation!.summary,
                            style: AppTypography.caption.copyWith(
                              color: AppColors.success,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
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
            error: (err, _) => Center(
              child: Text(
                TeacherFeedback.load(err, record: 'recommended jobs'),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _TeacherInsightCard extends StatelessWidget {
  const _TeacherInsightCard({
    required this.label,
    required this.value,
    this.color = AppColors.textPrimary,
  });

  final String label;
  final String value;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.s2),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              label,
              maxLines: 2,
              textAlign: TextAlign.center,
              style: AppTypography.caption.copyWith(
                color: AppColors.textSecondary,
              ),
            ),
            const SizedBox(height: 4),
            Text(value, style: AppTypography.h2.copyWith(color: color)),
          ],
        ),
      ),
    );
  }
}
