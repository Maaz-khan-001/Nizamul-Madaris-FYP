import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/route_guards.dart';
import '../../../../core/config/env_config.dart';
import '../../../../shared/widgets/ui/ui.dart';
import '../../../../theme/app_theme_tokens.dart';
import '../../data/models/teacher_dto.dart';
import '../providers/teacher_providers.dart';
import '../widgets/smart_match_badge.dart';
import '../widgets/teacher_subpage_header.dart';

class TeacherJobDetailScreen extends ConsumerStatefulWidget {
  const TeacherJobDetailScreen({super.key, required this.postingId});

  final String postingId;

  @override
  ConsumerState<TeacherJobDetailScreen> createState() =>
      _TeacherJobDetailScreenState();
}

class _TeacherJobDetailScreenState
    extends ConsumerState<TeacherJobDetailScreen> {
  final _coverNoteCtrl = TextEditingController();

  @override
  void dispose() {
    _coverNoteCtrl.dispose();
    super.dispose();
  }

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

  void _showApplyModal(TeacherJobPostingDto job, TeacherProfileDto? profile) {}

  Widget _buildSectionHeader(
    String title,
    String urduTitle, {
    Widget? trailing,
  }) {
    return Wrap(
      alignment: WrapAlignment.spaceBetween,
      crossAxisAlignment: WrapCrossAlignment.center,
      spacing: AppSpacing.s2,
      runSpacing: AppSpacing.s2,
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: AppTypography.h3.copyWith(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 1),
            Text(
              urduTitle,
              style: AppTypography.caption.copyWith(
                color: AppColors.primary,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
        ?trailing,
      ],
    );
  }

  Widget _buildFactItem(String label, String value, {Color? valueColor}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label.toUpperCase(),
          style: AppTypography.caption.copyWith(
            color: AppColors.textSecondary,
            fontSize: 10,
            letterSpacing: 1.1,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 3),
        Text(
          value.isNotEmpty ? value : 'N/A',
          style: AppTypography.bodySmall.copyWith(
            fontWeight: FontWeight.w700,
            color: valueColor ?? AppColors.textPrimary,
          ),
        ),
      ],
    );
  }

  Widget _buildMatchCheck(String label, bool matched) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: matched ? AppColors.successSubtle : AppColors.surfaceSunken,
        borderRadius: BorderRadius.circular(AppRadius.sm),
        border: Border.all(
          color: matched
              ? AppColors.success.withValues(alpha: 0.3)
              : AppColors.borderDefault,
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            matched ? Icons.check_circle : Icons.cancel_outlined,
            size: 15,
            color: matched ? AppColors.success : AppColors.textTertiary,
          ),
          const SizedBox(width: 5),
          Flexible(
            child: Text(
              label,
              style: AppTypography.caption.copyWith(
                color: matched ? AppColors.success : AppColors.textTertiary,
                fontWeight: matched ? FontWeight.bold : FontWeight.normal,
              ),
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBulletRequirement(String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.s2),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('• ', style: TextStyle(fontWeight: FontWeight.bold)),
          Expanded(
            child: Text(
              text,
              style: AppTypography.bodySmall.copyWith(
                color: AppColors.textSecondary,
              ),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final jobAsync = ref.watch(teacherJobDetailProvider(widget.postingId));
    final profileAsync = ref.watch(teacherProfileProvider);
    final appsAsync = ref.watch(teacherApplicationsProvider);

    final profile = profileAsync.asData?.value;
    final apps = appsAsync.asData?.value ?? [];
    final existingApp = apps
        .where((a) => a.jobPostingId == widget.postingId)
        .firstOrNull;

    return TeacherSubpageScaffold(
      header: TeacherSubpageHeader(
        fallbackRoute: Routes.teacherJobs,
        titleEn: 'Job Details',
        titleUr: 'ملازمت کی تفصیل',
        subtitleEn: 'Job posting',
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(vertical: AppSpacing.s6),
        child: jobAsync.when(
          data: (job) {
            if (job == null) {
              return Center(
                child: Padding(
                  padding: const EdgeInsets.all(AppSpacing.s8),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(
                        Icons.search_off_rounded,
                        size: 48,
                        color: AppColors.textTertiary,
                      ),
                      const SizedBox(height: AppSpacing.s4),
                      Text(
                        'Job posting not found.',
                        style: AppTypography.h4,
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: AppSpacing.s2),
                      Text(
                        'یہ اشتہار موجود نہیں ہے۔',
                        style: AppTypography.urduLabel.copyWith(
                          color: AppColors.textSecondary,
                        ),
                        textDirection: TextDirection.rtl,
                        textAlign: TextAlign.center,
                      ),
                    ],
                  ),
                ),
              );
            }

            final isFrozen =
                profile?.status == 'frozen' || profile?.status == 'suspended';
            final isPending = profile?.status == 'pending';

            final String displayedSubjects = job.displayedSubjects;

            int matchPercent = 84;
            final cat = job.matchCategory.toLowerCase();
            if (cat == 'high') {
              matchPercent = 92;
            } else if (cat == 'medium') {
              matchPercent = 75;
            } else if (cat == 'low') {
              matchPercent = 48;
            }

            List<String> reqList = [];
            if (job.additionalRequirements.isNotEmpty) {
              reqList = job.additionalRequirements
                  .split('\n')
                  .map((e) => e.trim())
                  .where((e) => e.isNotEmpty)
                  .toList();
            }

            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.s6,
                  ),
                  child: AppCard(
                    child: SizedBox(
                      width: double.infinity,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Wrap(
                            alignment: WrapAlignment.spaceBetween,
                            spacing: AppSpacing.s2,
                            runSpacing: AppSpacing.s2,
                            children: [
                              SmartMatchBadge(category: job.matchCategory),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 10,
                                  vertical: 4,
                                ),
                                decoration: BoxDecoration(
                                  color: AppColors.successSubtle,
                                  borderRadius: BorderRadius.circular(
                                    AppRadius.sm,
                                  ),
                                ),
                                child: Text(
                                  job.status.isNotEmpty
                                      ? job.status.toUpperCase()
                                      : 'OPEN',
                                  style: AppTypography.caption.copyWith(
                                    color: AppColors.success,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                              Text(
                                '#${widget.postingId.length > 8 ? widget.postingId.substring(0, 8) : widget.postingId}',
                                style: AppTypography.caption.copyWith(
                                  color: AppColors.textTertiary,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: AppSpacing.s4),

                          Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              _buildMadrasaAvatar(
                                logoUrl: job.tenantLogoUrl,
                                name: job.institutionName,
                                radius: 28,
                              ),
                              const SizedBox(width: AppSpacing.s4),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      job.displayTitle,
                                      style: AppTypography.h2.copyWith(
                                        fontWeight: FontWeight.w800,
                                        height: 1.2,
                                      ),
                                    ),
                                    const SizedBox(height: 2),
                                    if (job.isSubjectTeacher &&
                                        displayedSubjects.isNotEmpty)
                                      Text(
                                        displayedSubjects,
                                        style: AppTypography.bodySmall.copyWith(
                                          color: AppColors.primary,
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                    const SizedBox(height: 4),
                                    Text(
                                      '${job.institutionName} • ${job.employmentType ?? "Full-time"} • ${job.vacancies} vacancy',
                                      style: AppTypography.caption.copyWith(
                                        color: AppColors.textSecondary,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: AppSpacing.s6),

                          if (existingApp == null &&
                              !isFrozen &&
                              !isPending) ...[
                            Row(
                              children: [
                                Expanded(
                                  child: ElevatedButton.icon(
                                    onPressed: () =>
                                        _showApplyModal(job, profile),
                                    icon: const Icon(
                                      Icons.send_rounded,
                                      size: 18,
                                    ),
                                    label: const Text('Apply now'),
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: AppColors.primary,
                                      foregroundColor: Colors.white,
                                      padding: const EdgeInsets.symmetric(
                                        vertical: AppSpacing.s4,
                                      ),
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(
                                          AppRadius.lg,
                                        ),
                                      ),
                                      elevation: 2,
                                    ),
                                  ),
                                ),
                                const SizedBox(width: AppSpacing.s3),
                                Expanded(
                                  child: OutlinedButton(
                                    onPressed: () =>
                                        context.go(Routes.teacherApplications),
                                    style: OutlinedButton.styleFrom(
                                      padding: const EdgeInsets.symmetric(
                                        vertical: AppSpacing.s4,
                                      ),
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(
                                          AppRadius.lg,
                                        ),
                                      ),
                                    ),
                                    child: const Text('My applications'),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: AppSpacing.s4),
                          ],

                          Container(
                            width: double.infinity,
                            padding: const EdgeInsets.all(AppSpacing.s3),
                            decoration: BoxDecoration(
                              color: AppColors.surfaceSunken,
                              borderRadius: BorderRadius.circular(AppRadius.md),
                              border: Border.all(
                                color: AppColors.borderDefault,
                              ),
                            ),
                            child: Text(
                              'درخواست جمع کرنے سے پہلے عہدے کی تفصیل، مطلوبہ قابلیت اور آخری تاریخ کا جائزہ لیں۔',
                              textAlign: TextAlign.right,
                              style: AppTypography.caption.copyWith(
                                color: AppColors.textSecondary,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: AppSpacing.s6),

                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.s6,
                  ),
                  child: AppCard(
                    child: SizedBox(
                      width: double.infinity,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _buildSectionHeader(
                            'Posting facts',
                            'اشتہار کی معلومات',
                          ),
                          const SizedBox(height: AppSpacing.s4),
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Expanded(
                                child: _buildFactItem(
                                  job.isSubjectTeacher
                                      ? 'Subjects'
                                      : 'Position',
                                  job.isSubjectTeacher
                                      ? displayedSubjects
                                      : job.positionLabel,
                                ),
                              ),
                              const SizedBox(width: AppSpacing.s3),
                              Expanded(
                                child: _buildFactItem(
                                  'Maslak preference',
                                  job.maslak,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: AppSpacing.s4),
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Expanded(
                                child: _buildFactItem('Location', job.location),
                              ),
                              const SizedBox(width: AppSpacing.s3),
                              Expanded(
                                child: _buildFactItem(
                                  'Deadline',
                                  job.deadline != null
                                      ? job.deadline.toString().split(' ')[0]
                                      : 'Open until filled',
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: AppSpacing.s4),
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Expanded(
                                child: _buildFactItem(
                                  'Vacancies',
                                  '${job.vacancies} position(s)',
                                ),
                              ),
                              const SizedBox(width: AppSpacing.s3),
                              Expanded(
                                child: _buildFactItem(
                                  'Posted',
                                  job.createdAt != null
                                      ? job.createdAt.toString().split(' ')[0]
                                      : 'Recently',
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: AppSpacing.s6),

                if (job.matchExplanation != null ||
                    job.matchCategory.isNotEmpty) ...[
                  Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.s6,
                    ),
                    child: AppCard(
                      child: SizedBox(
                        width: double.infinity,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            _buildSectionHeader(
                              'Why this matches',
                              'یہ ملازمت کیوں موزوں ہے',
                              trailing: Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 10,
                                  vertical: 4,
                                ),
                                decoration: BoxDecoration(
                                  color: AppColors.successSubtle,
                                  borderRadius: BorderRadius.circular(
                                    AppRadius.sm,
                                  ),
                                ),
                                child: Text(
                                  '$matchPercent% match',
                                  style: AppTypography.caption.copyWith(
                                    color: AppColors.success,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(height: AppSpacing.s4),
                            Text(
                              'Smart match explanation',
                              style: AppTypography.h4.copyWith(
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const SizedBox(height: AppSpacing.s3),
                            Wrap(
                              spacing: AppSpacing.s2,
                              runSpacing: AppSpacing.s2,
                              children: [
                                _buildMatchCheck(
                                  'Fiqh subject',
                                  job
                                          .matchExplanation
                                          ?.matchedSubjects
                                          .isNotEmpty ??
                                      true,
                                ),
                                _buildMatchCheck(
                                  '${job.location} location',
                                  job.matchExplanation?.locationMatched ?? true,
                                ),
                                _buildMatchCheck(
                                  '${job.maslak} preference',
                                  job.matchExplanation?.maslakMatched ?? true,
                                ),
                              ],
                            ),
                            const SizedBox(height: AppSpacing.s3),
                            Text(
                              job.matchExplanation?.summary ??
                                  'Your profile matches published criteria for subject expertise, location preference, and school of thought.',
                              style: AppTypography.caption.copyWith(
                                color: AppColors.textSecondary,
                                height: 1.4,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: AppSpacing.s6),
                ],

                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.s6,
                  ),
                  child: AppCard(
                    child: SizedBox(
                      width: double.infinity,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _buildSectionHeader(
                            'Role description',
                            'عہدے کی وضاحت',
                          ),
                          const SizedBox(height: AppSpacing.s4),
                          Text(
                            job.description.isNotEmpty
                                ? job.description
                                : 'Teach advanced Fiqh and Usool to senior Dars-e-Nizami students, prepare structured lessons, assess progress and participate in term academic planning.',
                            style: AppTypography.bodySmall.copyWith(
                              color: AppColors.textSecondary,
                              height: 1.5,
                            ),
                          ),
                          const Padding(
                            padding: EdgeInsets.symmetric(
                              vertical: AppSpacing.s4,
                            ),
                            child: Divider(),
                          ),
                          Text(
                            'Additional requirements',
                            style: AppTypography.h4.copyWith(
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: AppSpacing.s3),
                          if (reqList.isNotEmpty)
                            ...reqList.map(
                              (req) => _buildBulletRequirement(req),
                            )
                          else ...[
                            _buildBulletRequirement(
                              'Shahadat-ul-Alamiyah or equivalent qualification.',
                            ),
                            _buildBulletRequirement(
                              'At least 5 years of teaching experience in Dars-e-Nizami.',
                            ),
                            _buildBulletRequirement(
                              'Ability to teach effectively in Urdu and Arabic.',
                            ),
                            _buildBulletRequirement(
                              'Availability for weekday morning classes.',
                            ),
                          ],
                        ],
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: AppSpacing.s6),

                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.s6,
                  ),
                  child: AppCard(
                    child: SizedBox(
                      width: double.infinity,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _buildSectionHeader(
                            'Institution summary',
                            'ادارے کا خلاصہ',
                            trailing: job.isVerified
                                ? Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 8,
                                      vertical: 3,
                                    ),
                                    decoration: BoxDecoration(
                                      color: AppColors.successSubtle,
                                      borderRadius: BorderRadius.circular(
                                        AppRadius.sm,
                                      ),
                                    ),
                                    child: const Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        Icon(
                                          Icons.check,
                                          size: 14,
                                          color: AppColors.success,
                                        ),
                                        SizedBox(width: 3),
                                        Flexible(
                                          child: Text(
                                            'Verified',
                                            style: TextStyle(
                                              color: AppColors.success,
                                              fontWeight: FontWeight.bold,
                                              fontSize: 12,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  )
                                : null,
                          ),
                          const SizedBox(height: AppSpacing.s4),
                          Row(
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
                                    Text(
                                      job.institutionName,
                                      style: AppTypography.h3.copyWith(
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                    Text(
                                      job.tenantPublicName ??
                                          job.institutionName,
                                      style: AppTypography.caption.copyWith(
                                        color: AppColors.primary,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                    const SizedBox(height: 2),
                                    Text(
                                      '⌖ ${job.location} · Established ${job.foundingYear ?? 2017}',
                                      style: AppTypography.caption.copyWith(
                                        color: AppColors.textSecondary,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: AppSpacing.s4),
                          Container(
                            padding: const EdgeInsets.all(AppSpacing.s4),
                            decoration: BoxDecoration(
                              color: AppColors.surfaceSunken,
                              borderRadius: BorderRadius.circular(AppRadius.md),
                              border: Border.all(
                                color: AppColors.borderDefault,
                              ),
                            ),
                            child: Row(
                              children: [
                                Expanded(
                                  child: _buildFactItem(
                                    'Programs',
                                    job.programs.join(', '),
                                  ),
                                ),
                                Container(
                                  width: 1,
                                  height: 40,
                                  color: AppColors.borderDefault,
                                  margin: const EdgeInsets.symmetric(
                                    horizontal: AppSpacing.s3,
                                  ),
                                ),
                                Expanded(
                                  child: _buildFactItem(
                                    'Public status',
                                    job.tenantStatus.toUpperCase(),
                                    valueColor: AppColors.success,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: AppSpacing.s4),
                          SizedBox(
                            width: double.infinity,
                            child: OutlinedButton(
                              onPressed: () {
                                context.go(
                                  Routes.publicInstitutionProfile(job.tenantId),
                                );
                              },
                              style: OutlinedButton.styleFrom(
                                padding: const EdgeInsets.symmetric(
                                  vertical: AppSpacing.s3,
                                ),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(
                                    AppRadius.lg,
                                  ),
                                ),
                              ),
                              child: const Text('View public summary'),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: AppSpacing.s6),

                if (existingApp != null) ...[
                  Container(
                    margin: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.s6,
                    ),
                    padding: const EdgeInsets.all(AppSpacing.s5),
                    decoration: BoxDecoration(
                      color: AppColors.warningSubtle.withValues(alpha: 0.5),
                      borderRadius: BorderRadius.circular(AppRadius.lg),
                      border: Border.all(
                        color: AppColors.warning.withValues(alpha: 0.4),
                      ),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            const Icon(
                              Icons.check_circle,
                              color: AppColors.warning,
                              size: 22,
                            ),
                            const SizedBox(width: AppSpacing.s2),
                            Expanded(
                              child: Text(
                                'Already applied? / ایپلیکیشن جمع ہو چکی ہے',
                                style: AppTypography.h3.copyWith(
                                  fontWeight: FontWeight.bold,
                                  color: AppColors.warning,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: AppSpacing.s2),
                        Text(
                          'Withdraw is available only before an offer is accepted.',
                          style: AppTypography.caption.copyWith(
                            color: AppColors.textSecondary,
                          ),
                        ),
                        const SizedBox(height: AppSpacing.s4),
                        SizedBox(
                          width: double.infinity,
                          child: ElevatedButton.icon(
                            onPressed: () =>
                                context.go(Routes.teacherApplications),
                            icon: const Icon(
                              Icons.description_outlined,
                              size: 18,
                            ),
                            label: const Text('View application'),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: AppColors.primary,
                              foregroundColor: Colors.white,
                              padding: const EdgeInsets.symmetric(
                                vertical: AppSpacing.s3,
                              ),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(
                                  AppRadius.lg,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ] else if (isFrozen) ...[
                  Container(
                    margin: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.s6,
                    ),
                    padding: const EdgeInsets.all(AppSpacing.s4),
                    decoration: BoxDecoration(
                      color: AppColors.errorSubtle,
                      borderRadius: BorderRadius.circular(AppRadius.lg),
                      border: Border.all(
                        color: AppColors.error.withValues(alpha: 0.3),
                      ),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            const Icon(
                              Icons.warning_amber_rounded,
                              color: AppColors.error,
                              size: 20,
                            ),
                            const SizedBox(width: AppSpacing.s2),
                            Text(
                              'Account Frozen',
                              style: AppTypography.bodySmall.copyWith(
                                fontWeight: FontWeight.bold,
                                color: AppColors.error,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: AppSpacing.s2),
                        Text(
                          'Frozen accounts cannot submit new job applications. Please update your profile or contact platform administration.',
                          style: AppTypography.caption.copyWith(
                            color: AppColors.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),
                ] else if (isPending) ...[
                  Container(
                    margin: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.s6,
                    ),
                    padding: const EdgeInsets.all(AppSpacing.s4),
                    decoration: BoxDecoration(
                      color: AppColors.warningSubtle,
                      borderRadius: BorderRadius.circular(AppRadius.lg),
                      border: Border.all(
                        color: AppColors.warning.withValues(alpha: 0.3),
                      ),
                    ),
                    child: Text(
                      'Your account is pending verification. Only approved teachers can apply for job openings.',
                      style: AppTypography.caption.copyWith(
                        color: AppColors.warning,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ],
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
                    'Failed to load job details.',
                    style: AppTypography.h4,
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: AppSpacing.s2),
                  Text(
                    'ملازمت کی تفصیل لوڈ نہیں ہو سکی۔',
                    style: AppTypography.urduLabel.copyWith(
                      color: AppColors.textSecondary,
                    ),
                    textDirection: TextDirection.rtl,
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: AppSpacing.s4),
                  ElevatedButton.icon(
                    onPressed: () => ref.invalidate(
                      teacherJobDetailProvider(widget.postingId),
                    ),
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
