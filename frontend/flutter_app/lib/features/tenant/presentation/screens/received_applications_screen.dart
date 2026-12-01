import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/route_guards.dart';
import '../../../../core/config/env_config.dart';
import '../../../../core/utils/date_formatter.dart';
import '../../../../providers/platform_providers.dart';
import '../../../../shared/widgets/ui/ui.dart';
import '../../../../theme/app_theme_tokens.dart';
import '../module2_feedback.dart';
import '../../data/models/module2_dto.dart';
import '../providers/module2_notifier.dart';
import '../widgets/tenant_layout.dart';

class ReceivedApplicationsScreen extends ConsumerStatefulWidget {
  const ReceivedApplicationsScreen({super.key});

  @override
  ConsumerState<ReceivedApplicationsScreen> createState() =>
      _ReceivedApplicationsScreenState();
}

class _ReceivedApplicationsScreenState
    extends ConsumerState<ReceivedApplicationsScreen> {
  final _searchController = TextEditingController();
  final _filterScrollController = ScrollController();
  final _cardsScrollController = ScrollController();
  Timer? _searchDebounce;

  String? _selectedStatus;
  String? _selectedTrack;
  String? _selectedMatchScore;

  @override
  void dispose() {
    _searchDebounce?.cancel();
    _searchController.dispose();
    _filterScrollController.dispose();
    _cardsScrollController.dispose();
    super.dispose();
  }

  TenantReceivedApplicationsQuery get _currentQuery {
    throw UnimplementedError();
  }

  void _onSearchChanged(String value) {
    setState(() {});
    _searchDebounce?.cancel();
    _searchDebounce = Timer(const Duration(milliseconds: 350), () {
      setState(() {});
    });
  }

  void _setStatus(String? status) {
    setState(() => _selectedStatus = _selectedStatus == status ? null : status);
  }

  void _setTrack(String? track) {
    setState(() => _selectedTrack = _selectedTrack == track ? null : track);
  }

  void _setMatchScore(String? score) {
    setState(
      () => _selectedMatchScore = _selectedMatchScore == score ? null : score,
    );
  }

  bool get _hasFilters =>
      _selectedStatus != null ||
      _selectedTrack != null ||
      _selectedMatchScore != null ||
      _searchController.text.trim().isNotEmpty;

  void _clearFilters() {}

  @override
  Widget build(BuildContext context) {
    final rbac = ref.watch(rbacProvider);
    if (!rbac.canReviewApplications && !rbac.canViewStaffAndJobs) {
      return const AppErrorState(
        title: 'Access Denied',
        subtitle:
            'Only administrators and hiring managers can review applications.',
      );
    }

    final query = _currentQuery;
    final appsAsync = ref.watch(tenantReceivedApplicationsProvider(query));

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        TenantSubpageHeader(
          fallbackRoute: Routes.tenantDashboard,
          titleEn: 'Received Applications',
          titleUr: 'موصولہ درخواستیں',
          englishStyle: AppTypography.h5.copyWith(
            fontWeight: FontWeight.w700,
            fontSize: 16,
          ),
          urduStyle: AppTypography.urduBody.copyWith(
            color: AppColors.primary,
            fontWeight: FontWeight.w600,
            height: 1.35,
          ),
        ),
        Expanded(
          child: ColoredBox(
            color: AppColors.surfaceCanvas,
            child: RefreshIndicator(
              onRefresh: () async {
                ref.invalidate(tenantReceivedApplicationsProvider);
              },
              child: ListView(
                controller: _cardsScrollController,
                padding: const EdgeInsets.all(AppSpacing.s4),
                children: [
                  AppCard(
                    padding: const EdgeInsets.all(AppSpacing.s4),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        AppTextField(
                          label: 'Search Applications',
                          urduLabel:
                              '\u062f\u0631\u062e\u0648\u0627\u0633\u062a\u06cc\u06ba \u062a\u0644\u0627\u0634 \u06a9\u0631\u06cc\u06ba',
                          hint:
                              'Teacher name, posting title, subject, or location...',
                          controller: _searchController,
                          leadingIcon: const Icon(Icons.search_rounded),
                          trailingIcon: _searchController.text.isNotEmpty
                              ? IconButton(
                                  icon: const Icon(
                                    Icons.clear_rounded,
                                    size: 18,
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

                        SingleChildScrollView(
                          scrollDirection: Axis.horizontal,
                          child: Row(
                            children: [
                              _AppFilterChip(
                                label: 'All Statuses',
                                selected: _selectedStatus == null,
                                onTap: () => _setStatus(null),
                              ),
                              const SizedBox(width: AppSpacing.s2),
                              _AppFilterChip(
                                label: 'New (Submitted)',
                                selected: _selectedStatus == 'submitted',
                                onTap: () => _setStatus('submitted'),
                              ),
                              const SizedBox(width: AppSpacing.s2),
                              _AppFilterChip(
                                label: 'Viewed',
                                selected: _selectedStatus == 'viewed',
                                onTap: () => _setStatus('viewed'),
                              ),
                              const SizedBox(width: AppSpacing.s2),
                              _AppFilterChip(
                                label: 'Shortlisted',
                                selected: _selectedStatus == 'shortlisted',
                                onTap: () => _setStatus('shortlisted'),
                              ),
                              const SizedBox(width: AppSpacing.s2),
                              _AppFilterChip(
                                label: 'Offered',
                                selected: _selectedStatus == 'offered',
                                onTap: () => _setStatus('offered'),
                              ),
                              const SizedBox(width: AppSpacing.s2),
                              _AppFilterChip(
                                label: 'Accepted',
                                selected: _selectedStatus == 'accepted',
                                onTap: () => _setStatus('accepted'),
                              ),
                              const SizedBox(width: AppSpacing.s2),
                              _AppFilterChip(
                                label: 'Declined',
                                selected: _selectedStatus == 'declined',
                                onTap: () => _setStatus('declined'),
                              ),
                              const SizedBox(width: AppSpacing.s2),
                              _AppFilterChip(
                                label: 'Rejected',
                                selected: _selectedStatus == 'rejected',
                                onTap: () => _setStatus('rejected'),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: AppSpacing.s2),

                        SingleChildScrollView(
                          scrollDirection: Axis.horizontal,
                          child: Row(
                            children: [
                              _AppFilterChip(
                                label: 'All Matches',
                                selected: _selectedMatchScore == null,
                                onTap: () => _setMatchScore(null),
                              ),
                              const SizedBox(width: AppSpacing.s2),
                              _AppFilterChip(
                                label: 'High Match',
                                selected: _selectedMatchScore == 'high',
                                onTap: () => _setMatchScore('high'),
                                activeColor: AppColors.success,
                              ),
                              const SizedBox(width: AppSpacing.s2),
                              _AppFilterChip(
                                label: 'Medium Match',
                                selected: _selectedMatchScore == 'medium',
                                onTap: () => _setMatchScore('medium'),
                                activeColor: AppColors.warning,
                              ),
                              const SizedBox(width: AppSpacing.s2),
                              _AppFilterChip(
                                label: 'Low Match',
                                selected: _selectedMatchScore == 'low',
                                onTap: () => _setMatchScore('low'),
                              ),
                              const SizedBox(width: AppSpacing.s3),
                              Container(
                                width: 1,
                                height: 20,
                                color: AppColors.borderDefault,
                              ),
                              const SizedBox(width: AppSpacing.s3),
                              _AppFilterChip(
                                label: 'All Tracks',
                                selected: _selectedTrack == null,
                                onTap: () => _setTrack(null),
                              ),
                              const SizedBox(width: AppSpacing.s2),
                              _AppFilterChip(
                                label: 'Madrasa',
                                selected: _selectedTrack == 'madrasa',
                                onTap: () => _setTrack('madrasa'),
                              ),
                              const SizedBox(width: AppSpacing.s2),
                              _AppFilterChip(
                                label: 'School',
                                selected: _selectedTrack == 'school',
                                onTap: () => _setTrack('school'),
                              ),
                            ],
                          ),
                        ),

                        if (_hasFilters) ...[
                          const SizedBox(height: AppSpacing.s3),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                'Filtered results',
                                style: AppTypography.caption.copyWith(
                                  color: AppColors.textSecondary,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              AppTextButton(
                                label: 'Clear Filters',
                                urduLabel:
                                    '\u0641\u0644\u0679\u0631 \u0635\u0627\u0641 \u06a9\u0631\u06cc\u06ba',
                                onPressed: _clearFilters,
                              ),
                            ],
                          ),
                        ],
                      ],
                    ),
                  ),
                  const SizedBox(height: AppSpacing.s4),

                  appsAsync.when(
                    loading: () => Column(
                      children: List.generate(
                        4,
                        (_) => const Padding(
                          padding: EdgeInsets.only(bottom: AppSpacing.s3),
                          child: AppSkeletonCard(),
                        ),
                      ),
                    ),
                    error: (err, _) => AppErrorState(
                      title: 'Could not load applications',
                      subtitle: Module2Feedback.load(
                        err,
                        record: 'applications',
                      ),
                      onRetry: () {
                        ref.invalidate(tenantReceivedApplicationsProvider);
                      },
                    ),
                    data: (page) {
                      final items = page.items;
                      final counts = <String, int>{};
                      for (final app in items) {
                        counts[app.status] = (counts[app.status] ?? 0) + 1;
                      }

                      return Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Wrap(
                            spacing: AppSpacing.s2,
                            runSpacing: AppSpacing.s2,
                            children: [
                              _SummaryCardPill(
                                label: 'Total',
                                count: items.length,
                                color: AppColors.primary,
                              ),
                              _SummaryCardPill(
                                label: 'New',
                                count: counts['submitted'] ?? 0,
                                color: AppColors.accent,
                              ),
                              _SummaryCardPill(
                                label: 'Shortlisted',
                                count: counts['shortlisted'] ?? 0,
                                color: AppColors.warning,
                              ),
                              _SummaryCardPill(
                                label: 'Offered',
                                count: counts['offered'] ?? 0,
                                color: AppColors.info,
                              ),
                              _SummaryCardPill(
                                label: 'Accepted',
                                count: counts['accepted'] ?? 0,
                                color: AppColors.success,
                              ),
                            ],
                          ),
                          const SizedBox(height: AppSpacing.s4),

                          if (items.isEmpty && !_hasFilters)
                            const AppEmptyState(
                              title: 'No Applications Received Yet',
                              subtitle:
                                  'When teachers submit applications to your job postings, they will appear here.',
                              icon: Icons.inbox_outlined,
                            )
                          else if (items.isEmpty && _hasFilters)
                            AppEmptyState(
                              title: 'No Matching Applications',
                              subtitle:
                                  'No applications match your active filters or search terms.',
                              icon: Icons.filter_alt_off_outlined,
                              actionLabel: 'Clear Filters',
                              onAction: _clearFilters,
                            )
                          else
                            ...items.map(
                              (app) => Padding(
                                padding: const EdgeInsets.only(
                                  bottom: AppSpacing.s3,
                                ),
                                child: _ReceivedApplicationCard(
                                  application: app,
                                  onTap: () {
                                    context.push(
                                      Routes.tenantJobApplicationDetail(
                                        app.jobPosting,
                                        app.id,
                                      ),
                                      extra: app,
                                    );
                                  },
                                ),
                              ),
                            ),
                        ],
                      );
                    },
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _ReceivedApplicationCard extends StatelessWidget {
  const _ReceivedApplicationCard({
    required this.application,
    required this.onTap,
  });

  final JobApplicationDto application;
  final VoidCallback onTap;

  BadgeType _statusBadgeType(String status) => switch (status.toLowerCase()) {
    'submitted' => BadgeType.info,
    'viewed' => BadgeType.draft,
    'shortlisted' => BadgeType.warning,
    'offered' => BadgeType.info,
    'accepted' => BadgeType.success,
    'declined' => BadgeType.inactive,
    'rejected' => BadgeType.error,
    'expired' => BadgeType.draft,
    _ => BadgeType.inactive,
  };

  String _statusLabel(String status) {
    return '';
  }

  Color _matchColor(String match) => switch (match.toLowerCase()) {
    'high' => AppColors.success,
    'medium' => AppColors.warning,
    _ => AppColors.textSecondary,
  };

  Widget _buildAvatar(String? photoUrl, String name, {double radius = 24}) {
    final resolvedUrl = (photoUrl != null && photoUrl.trim().isNotEmpty)
        ? (photoUrl.startsWith('/')
              ? '${EnvConfig.apiBaseUrl}${photoUrl.trim()}'
              : photoUrl.trim())
        : null;

    return Container(
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(
          color: AppColors.primary.withValues(alpha: 0.25),
          width: 1.5,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: CircleAvatar(
        radius: radius,
        backgroundColor: AppColors.primarySubtle,
        backgroundImage: resolvedUrl != null ? NetworkImage(resolvedUrl) : null,
        onBackgroundImageError: resolvedUrl != null ? (_, _) {} : null,
        child: resolvedUrl == null
            ? Text(
                name.trim().isNotEmpty ? name.trim()[0].toUpperCase() : 'T',
                style: TextStyle(
                  color: AppColors.primary,
                  fontWeight: FontWeight.w800,
                  fontSize: radius * 0.8,
                ),
              )
            : null,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final teacher = application.teacherProfileSummary;
    final teacherName = (teacher?.fullName.isNotEmpty ?? false)
        ? teacher!.fullName
        : 'Applicant Teacher';
    final qualifications = teacher?.qualifications ?? '';
    final jobTitle = application.jobPostingTitle.isNotEmpty
        ? application.jobPostingTitle
        : 'Teaching Role';
    final isSchool = application.jobPostingTrackType == 'school';
    final trackLabel = isSchool ? 'School' : 'Madrasa';
    final location = teacher?.locationLabel ?? '';
    final maslak = teacher?.maslakName ?? '';
    final yearsExp = teacher?.yearsExperience;
    final subjects = teacher?.subjectNames ?? const [];
    final dateStr = application.submittedAt != null
        ? AppDateFormatter.formatDate(application.submittedAt!)
        : '';

    return AppCard(
      onTap: onTap,
      padding: const EdgeInsets.all(AppSpacing.s4),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildAvatar(teacher?.photoUrl, teacherName, radius: 24),
              const SizedBox(width: AppSpacing.s3),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      teacherName,
                      style: AppTypography.h4.copyWith(
                        fontWeight: FontWeight.w700,
                        color: AppColors.textPrimary,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    if (qualifications.isNotEmpty) ...[
                      const SizedBox(height: 2),
                      Text(
                        qualifications,
                        style: AppTypography.caption.copyWith(
                          color: AppColors.textSecondary,
                          fontWeight: FontWeight.w500,
                          fontSize: 12,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        const Icon(
                          Icons.work_outline_rounded,
                          size: 14,
                          color: AppColors.primary,
                        ),
                        const SizedBox(width: 4),
                        Expanded(
                          child: Text(
                            jobTitle,
                            style: AppTypography.caption.copyWith(
                              fontWeight: FontWeight.w600,
                              color: AppColors.textPrimary,
                              fontSize: 12,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(width: AppSpacing.s2),

              Flexible(
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: _matchColor(
                      application.matchCategory,
                    ).withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(AppRadius.pill),
                    border: Border.all(
                      color: _matchColor(
                        application.matchCategory,
                      ).withValues(alpha: 0.4),
                      width: 1,
                    ),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.auto_awesome_rounded,
                        size: 12,
                        color: _matchColor(application.matchCategory),
                      ),
                      const SizedBox(width: 4),
                      Flexible(
                        child: Text(
                          '${application.matchCategory.toUpperCase()} MATCH',
                          style: AppTypography.caption.copyWith(
                            color: _matchColor(application.matchCategory),
                            fontWeight: FontWeight.w800,
                            fontSize: 10,
                            letterSpacing: 0.4,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),

          const SizedBox(height: AppSpacing.s3),

          Wrap(
            spacing: AppSpacing.s2,
            runSpacing: AppSpacing.s2,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: isSchool
                      ? const Color(0xFF3B82F6).withValues(alpha: 0.1)
                      : const Color(0xFF047857).withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(AppRadius.sm),
                  border: Border.all(
                    color: isSchool
                        ? const Color(0xFF3B82F6).withValues(alpha: 0.3)
                        : const Color(0xFF047857).withValues(alpha: 0.3),
                  ),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      isSchool ? Icons.school_outlined : Icons.mosque_outlined,
                      size: 12,
                      color: isSchool
                          ? const Color(0xFF2563EB)
                          : const Color(0xFF047857),
                    ),
                    const SizedBox(width: 4),
                    Text(
                      trackLabel,
                      style: AppTypography.caption.copyWith(
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        color: isSchool
                            ? const Color(0xFF2563EB)
                            : const Color(0xFF047857),
                      ),
                    ),
                  ],
                ),
              ),

              if (location.isNotEmpty)
                _InfoPill(
                  icon: Icons.location_on_outlined,
                  text: location,
                  iconColor: AppColors.textSecondary,
                ),

              if (maslak.isNotEmpty)
                _InfoPill(
                  icon: Icons.account_balance_outlined,
                  text: maslak,
                  iconColor: AppColors.primary,
                ),

              if (yearsExp != null && yearsExp > 0)
                _InfoPill(
                  icon: Icons.workspace_premium_outlined,
                  text: '$yearsExp ${yearsExp == 1 ? 'yr' : 'yrs'} exp',
                  iconColor: const Color(0xFFD97706),
                ),
            ],
          ),

          if (subjects.isNotEmpty) ...[
            const SizedBox(height: AppSpacing.s2),
            Wrap(
              spacing: 6,
              runSpacing: 4,
              children: subjects
                  .map(
                    (sub) => Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 7,
                        vertical: 2,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.surfaceSunken,
                        borderRadius: BorderRadius.circular(AppRadius.sm),
                        border: Border.all(color: AppColors.borderDefault),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(
                            Icons.menu_book_outlined,
                            size: 11,
                            color: AppColors.textTertiary,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            sub,
                            style: AppTypography.caption.copyWith(
                              fontSize: 11,
                              color: AppColors.textSecondary,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                      ),
                    ),
                  )
                  .toList(),
            ),
          ],

          const SizedBox(height: AppSpacing.s3),
          const Divider(height: 1, color: AppColors.borderDefault),
          const SizedBox(height: AppSpacing.s3),

          Wrap(
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: AppSpacing.s2,
            runSpacing: AppSpacing.s2,
            children: [
              AppStatusBadge(
                label: _statusLabel(application.status),
                type: _statusBadgeType(application.status),
              ),
              Wrap(
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  if (dateStr.isNotEmpty)
                    Text(
                      'Applied $dateStr',
                      style: AppTypography.caption.copyWith(
                        color: AppColors.textSecondary,
                        fontSize: 11,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  const SizedBox(width: 4),
                  const Icon(
                    Icons.chevron_right_rounded,
                    size: 18,
                    color: AppColors.textSecondary,
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _InfoPill extends StatelessWidget {
  const _InfoPill({
    required this.icon,
    required this.text,
    required this.iconColor,
  });

  final IconData icon;
  final String text;
  final Color iconColor;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
      decoration: BoxDecoration(
        color: AppColors.surfaceSunken,
        borderRadius: BorderRadius.circular(AppRadius.sm),
        border: Border.all(color: AppColors.borderDefault),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 12, color: iconColor),
          const SizedBox(width: 4),
          Flexible(
            child: Text(
              text,
              style: AppTypography.caption.copyWith(
                fontSize: 11,
                color: AppColors.textSecondary,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _AppFilterChip extends StatelessWidget {
  const _AppFilterChip({
    required this.label,
    required this.selected,
    required this.onTap,
    this.activeColor,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;
  final Color? activeColor;

  @override
  Widget build(BuildContext context) {
    return AppSelectionChip(
      compact: true,
      label: label,
      selected: selected,
      onSelected: onTap,
    );
  }
}

class _SummaryCardPill extends StatelessWidget {
  const _SummaryCardPill({
    required this.label,
    required this.count,
    required this.color,
  });

  final String label;
  final int count;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: AppColors.surfaceDefault,
        borderRadius: BorderRadius.circular(AppRadius.md),
        border: Border.all(color: AppColors.borderDefault),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Flexible(
            child: Text(
              label,
              style: AppTypography.caption.copyWith(
                color: AppColors.textSecondary,
                fontWeight: FontWeight.w600,
                fontSize: 11,
              ),
            ),
          ),
          const SizedBox(width: 6),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1),
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(AppRadius.pill),
            ),
            child: Text(
              '$count',
              style: AppTypography.caption.copyWith(
                color: color,
                fontWeight: FontWeight.w800,
                fontSize: 11,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
