import 'package:flutter/material.dart';
import 'package:intl/intl.dart' hide TextDirection;

import '../../../../core/enums/app_enums.dart';
import '../../../../core/utils/date_formatter.dart';
import '../../../../shared/widgets/ui/ui.dart';
import '../../../../theme/app_theme_tokens.dart';
import '../../data/models/admin_subscription_dto.dart';
import '../../data/models/registration_case_dto.dart';
import 'admin_registration_widgets.dart';

class AdminBilingualSectionHeader extends StatelessWidget {
  const AdminBilingualSectionHeader({
    super.key,
    required this.english,
    required this.urdu,
    this.trailing,
  });

  final String english;
  final String urdu;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Container(
          width: 4,
          height: 22,
          decoration: BoxDecoration(
            color: AppColors.primary,
            borderRadius: BorderRadius.circular(AppRadius.pill),
          ),
        ),
        const SizedBox(width: AppSpacing.s3),
        Expanded(
          child: Row(
            children: [
              Expanded(
                child: Text(
                  english.toUpperCase(),
                  style: AppTypography.caption.copyWith(
                    color: AppColors.textSecondary,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 0.5,
                  ),
                ),
              ),
              Text(
                urdu,
                style: AppTypography.adminUrdu(
                  AppTypography.caption,
                ).copyWith(color: AppColors.textSecondary),
                textDirection: TextDirection.rtl,
              ),
            ],
          ),
        ),
        ?trailing,
      ],
    );
  }
}

class AdminDashboardPageHeader extends StatelessWidget {
  const AdminDashboardPageHeader({
    super.key,
    required this.lastUpdated,
    this.onRefresh,
  });

  final DateTime lastUpdated;
  final VoidCallback? onRefresh;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.s6,
        AppSpacing.s5,
        AppSpacing.s6,
        AppSpacing.s4,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Wrap(
            crossAxisAlignment: WrapCrossAlignment.start,
            alignment: WrapAlignment.spaceBetween,
            spacing: AppSpacing.s4,
            runSpacing: AppSpacing.s4,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    'Main > Dashboard',
                    style: AppTypography.caption.copyWith(
                      color: AppColors.primary,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.s2),
                  Wrap(
                    crossAxisAlignment: WrapCrossAlignment.end,
                    spacing: AppSpacing.s3,
                    children: [
                      Text('Admin Dashboard', style: AppTypography.h1),
                      Padding(
                        padding: const EdgeInsets.only(
                          right: AppSpacing.s1,
                          bottom: 4,
                        ),
                        child: Text(
                          'ایڈمن ڈیش بورڈ',
                          style: AppTypography.adminUrdu(AppTypography.h5)
                              .copyWith(
                                color: AppColors.textSecondary,
                                fontSize: (AppTypography.h5.fontSize ?? 16) + 4,
                              ),
                          textDirection: TextDirection.rtl,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.s2),
                  Text(
                    'Welcome back, Admin. Here is what is happening across the platform today.',
                    style: AppTypography.bodySmall.copyWith(
                      color: AppColors.textSecondary,
                    ),
                  ),
                ],
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    'LAST UPDATED',
                    style: AppTypography.caption.copyWith(
                      color: AppColors.textTertiary,
                      letterSpacing: 0.4,
                    ),
                  ),
                  Text(
                    AppDateFormatter.formatDateTime(lastUpdated),
                    style: AppTypography.bodySmall.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  if (onRefresh != null) ...[
                    const SizedBox(height: AppSpacing.s2),
                    AppTextButton(
                      label: 'Refresh',
                      icon: const Icon(Icons.refresh_rounded, size: 16),
                      onPressed: onRefresh,
                    ),
                  ],
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class AdminPlatformStatCard extends StatelessWidget {
  const AdminPlatformStatCard({
    super.key,
    required this.label,
    required this.urduLabel,
    required this.value,
    required this.subtitle,
    required this.icon,
    required this.iconColor,
    this.onViewDetails,
  });

  final String label;
  final String urduLabel;
  final String value;
  final String subtitle;
  final IconData icon;
  final Color iconColor;
  final VoidCallback? onViewDetails;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      padding: EdgeInsets.zero,
      floating: true,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.all(AppSpacing.s4),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            label.toUpperCase(),
                            style: AppTypography.caption.copyWith(
                              color: AppColors.textSecondary,
                              fontSize: 14,
                              fontWeight: FontWeight.w700,
                              letterSpacing: 0.3,
                            ),
                          ),
                          Text(
                            urduLabel,
                            style:
                                AppTypography.adminUrdu(
                                  AppTypography.caption,
                                ).copyWith(
                                  color: AppColors.textTertiary,
                                  fontSize: 16,
                                ),
                            textDirection: TextDirection.rtl,
                          ),
                        ],
                      ),
                    ),
                    Container(
                      width: 40,
                      height: 40,
                      decoration: BoxDecoration(
                        color: iconColor.withValues(alpha: 0.12),
                        borderRadius: BorderRadius.circular(AppRadius.md),
                      ),
                      child: Icon(icon, size: 20, color: iconColor),
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.s4),
                Text(
                  value,
                  style: AppTypography.h3.copyWith(fontSize: 22),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: AppSpacing.s1),
                Text(
                  subtitle,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: AppTypography.caption.copyWith(
                    color: AppColors.textTertiary,
                    fontSize: 14,
                    height: 1.35,
                  ),
                ),
              ],
            ),
          ),
          if (onViewDetails != null) ...[
            Container(height: 1, color: AppColors.borderDefault),
            InkWell(
              onTap: onViewDetails,
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.s4,
                  vertical: AppSpacing.s3,
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      'VIEW DETAILS',
                      style: AppTypography.caption.copyWith(
                        color: AppColors.primary,
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 0.4,
                      ),
                    ),
                    const SizedBox(width: AppSpacing.s1),
                    const Icon(
                      Icons.chevron_right_rounded,
                      size: 16,
                      color: AppColors.primary,
                    ),
                  ],
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class AdminWorkflowQueueCard extends StatelessWidget {
  const AdminWorkflowQueueCard({
    super.key,
    required this.title,
    required this.urduTitle,
    required this.body,
    required this.caption,
    required this.icon,
    required this.accentColor,
    required this.roleBadges,
    this.onReview,
    this.readOnly = false,
  });

  final String title;
  final String urduTitle;
  final String body;
  final String caption;
  final IconData icon;
  final Color accentColor;
  final List<String> roleBadges;
  final VoidCallback? onReview;
  final bool readOnly;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      padding: EdgeInsets.zero,
      floating: true,
      child: InkWell(
        onTap: onReview,
        child: Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(AppRadius.xl),
            border: Border.all(color: accentColor.withValues(alpha: 0.35)),
          ),
          child: IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Container(width: 4, color: accentColor),
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.all(AppSpacing.s5),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          width: 44,
                          height: 44,
                          decoration: BoxDecoration(
                            color: accentColor.withValues(alpha: 0.12),
                            borderRadius: BorderRadius.circular(AppRadius.md),
                            border: Border.all(
                              color: accentColor.withValues(alpha: 0.25),
                            ),
                          ),
                          child: Icon(icon, color: accentColor, size: 22),
                        ),
                        const SizedBox(width: AppSpacing.s4),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Wrap(
                                spacing: AppSpacing.s2,
                                runSpacing: AppSpacing.s1,
                                crossAxisAlignment: WrapCrossAlignment.center,
                                children: [
                                  RichText(
                                    text: TextSpan(
                                      style: AppTypography.h5,
                                      children: [
                                        TextSpan(text: '$title / '),
                                        TextSpan(
                                          text: urduTitle,
                                          style: AppTypography.adminUrdu(
                                            AppTypography.h5,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  ...roleBadges.map(
                                    (role) => Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: AppSpacing.s2,
                                        vertical: 2,
                                      ),
                                      decoration: BoxDecoration(
                                        color: AppColors.surfaceSunken,
                                        borderRadius: BorderRadius.circular(
                                          AppRadius.pill,
                                        ),
                                        border: Border.all(
                                          color: AppColors.borderDefault,
                                        ),
                                      ),
                                      child: Text(
                                        role,
                                        style: AppTypography.caption.copyWith(
                                          color: AppColors.textSecondary,
                                          fontSize: 14,
                                        ),
                                      ),
                                    ),
                                  ),
                                  if (readOnly)
                                    const AppStatusBadge(
                                      label: 'Read only',
                                      type: BadgeType.info,
                                    ),
                                ],
                              ),
                              const SizedBox(height: AppSpacing.s2),
                              Text(body, style: AppTypography.bodyLarge),
                              const SizedBox(height: AppSpacing.s1),
                              Row(
                                children: [
                                  const Icon(
                                    Icons.schedule_rounded,
                                    size: 14,
                                    color: AppColors.textTertiary,
                                  ),
                                  const SizedBox(width: AppSpacing.s1),
                                  Expanded(
                                    child: Text(
                                      caption,
                                      style: AppTypography.caption.copyWith(
                                        color: AppColors.textSecondary,
                                        fontSize: 14,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: AppSpacing.s3),
                              Align(
                                alignment: Alignment.centerRight,
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    RichText(
                                      text: TextSpan(
                                        style: AppTypography.bodySmall.copyWith(
                                          color: AppColors.primary,
                                          fontSize: 15,
                                          fontWeight: FontWeight.w700,
                                        ),
                                        children: [
                                          const TextSpan(text: 'Review / '),
                                          TextSpan(
                                            text: 'جائزہ لیں',
                                            style:
                                                AppTypography.adminUrdu(
                                                  AppTypography.bodySmall,
                                                ).copyWith(
                                                  color: AppColors.primary,
                                                  fontSize: 17,
                                                  fontWeight: FontWeight.w400,
                                                ),
                                          ),
                                        ],
                                      ),
                                    ),
                                    const Icon(
                                      Icons.chevron_right_rounded,
                                      color: AppColors.primary,
                                      size: 18,
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class AdminActivityFeedCard extends StatelessWidget {
  const AdminActivityFeedCard({
    super.key,
    this.cases = const [],
    this.auditLogs,
    this.onViewFullLog,
    this.showAuditLink = false,
  });

  final List<RegistrationCaseDto> cases;
  final List<AdminAuditLogDto>? auditLogs;
  final VoidCallback? onViewFullLog;
  final bool showAuditLink;

  @override
  Widget build(BuildContext context) {
    final hasAudit = auditLogs != null && auditLogs!.isNotEmpty;
    final hasCases = cases.isNotEmpty;
    final isEmpty = !hasAudit && !hasCases;

    return AppCard(
      padding: EdgeInsets.zero,
      floating: true,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.all(AppSpacing.s5),
            child: Row(
              children: [
                Container(
                  width: 36,
                  height: 36,
                  decoration: BoxDecoration(
                    color: AppColors.primarySubtle,
                    borderRadius: BorderRadius.circular(AppRadius.md),
                  ),
                  child: const Icon(
                    Icons.receipt_long_outlined,
                    color: AppColors.primary,
                    size: 20,
                  ),
                ),
                const SizedBox(width: AppSpacing.s3),
                const Expanded(
                  child: Text(
                    'Recent Platform Activity',
                    style: AppTypography.h5,
                  ),
                ),
                if (showAuditLink && onViewFullLog != null)
                  AppTextButton(
                    label: 'View Full Log',
                    onPressed: onViewFullLog,
                  ),
              ],
            ),
          ),
          if (isEmpty)
            const Padding(
              padding: EdgeInsets.all(AppSpacing.s5),
              child: AppEmptyState(
                title: 'No recent activity',
                subtitle: 'No recent activity in your scope.',
                icon: Icons.history_rounded,
              ),
            )
          else if (hasAudit)
            ...auditLogs!.take(8).toList().asMap().entries.map((entry) {
              final item = entry.value;
              final isLast =
                  entry.key ==
                  (auditLogs!.length > 8 ? 7 : auditLogs!.length - 1);
              return Column(
                children: [
                  Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.s5,
                      vertical: AppSpacing.s3,
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          padding: const EdgeInsets.all(AppSpacing.s2),
                          decoration: BoxDecoration(
                            color: _auditColor(item).withValues(alpha: 0.12),
                            borderRadius: BorderRadius.circular(AppRadius.md),
                          ),
                          child: Icon(
                            _auditIcon(item),
                            size: 18,
                            color: _auditColor(item),
                          ),
                        ),
                        const SizedBox(width: AppSpacing.s3),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                item.changeSummary.isNotEmpty
                                    ? item.changeSummary
                                    : item.eventType
                                          .replaceAll('.', ' ')
                                          .toUpperCase(),
                                style: AppTypography.body.copyWith(
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              const SizedBox(height: AppSpacing.s1),
                              Text(
                                'By: ${item.actorName} (${item.actorRole}) • ${_formatRecordId(item.recordId)}',
                                style: AppTypography.caption.copyWith(
                                  color: AppColors.textTertiary,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: AppSpacing.s2),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            AppStatusBadge(
                              label: _auditCategoryLabel(item.eventCategory),
                              type: _auditBadgeType(item.eventCategory),
                            ),
                            const SizedBox(height: AppSpacing.s1),
                            Text(
                              item.timestamp != null
                                  ? AppDateFormatter.timeAgo(item.timestamp!)
                                  : 'Just now',
                              style: AppTypography.caption.copyWith(
                                color: AppColors.textTertiary,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  if (!isLast)
                    Container(
                      height: 1,
                      margin: const EdgeInsets.symmetric(
                        horizontal: AppSpacing.s5,
                      ),
                      color: AppColors.borderStrong,
                    ),
                ],
              );
            })
          else
            ...cases.asMap().entries.map((entry) {
              final item = entry.value;
              final isLast = entry.key == cases.length - 1;
              return Column(
                children: [
                  Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.s5,
                      vertical: AppSpacing.s3,
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Icon(
                          _activityIcon(item),
                          size: 20,
                          color: _activityColor(item),
                        ),
                        const SizedBox(width: AppSpacing.s3),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                _activityTitle(item),
                                style: AppTypography.body.copyWith(
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              const SizedBox(height: AppSpacing.s1),
                              Text(
                                'ID: ${item.id.length >= 8 ? item.id.substring(0, 8).toUpperCase() : item.id} • ${item.displayType}',
                                style: AppTypography.caption.copyWith(
                                  color: AppColors.textTertiary,
                                ),
                              ),
                            ],
                          ),
                        ),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            RegistrationStatusBadge(status: item.status),
                            const SizedBox(height: AppSpacing.s1),
                            Text(
                              AppDateFormatter.timeAgo(item.updatedAt),
                              style: AppTypography.caption.copyWith(
                                color: AppColors.textTertiary,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  if (!isLast)
                    Container(
                      height: 1,
                      margin: const EdgeInsets.symmetric(
                        horizontal: AppSpacing.s5,
                      ),
                      color: AppColors.borderStrong,
                    ),
                ],
              );
            }),
          if (showAuditLink && onViewFullLog != null && !isEmpty) ...[
            Container(height: 1, color: AppColors.borderDefault),
            Padding(
              padding: const EdgeInsets.all(AppSpacing.s4),
              child: Center(
                child: TextButton.icon(
                  onPressed: onViewFullLog,
                  icon: const Icon(Icons.open_in_new_rounded, size: 16),
                  label: RichText(
                    text: TextSpan(
                      style: AppTypography.buttonText.copyWith(
                        color: AppColors.primary,
                      ),
                      children: [
                        const TextSpan(text: 'View Full Audit Log / '),
                        TextSpan(
                          text: 'View full audit log',
                          style: AppTypography.adminUrdu(
                            AppTypography.buttonText,
                          ).copyWith(color: AppColors.primary),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  String _formatRecordId(String id) {
    if (id.isEmpty) return 'System Event';
    if (id.length > 8) return 'ID: ${id.substring(0, 8).toUpperCase()}';
    return 'ID: $id';
  }

  IconData _auditIcon(AdminAuditLogDto log) {
    final type = log.eventType.toLowerCase();
    if (type.contains('login') || type.contains('auth')) {
      return Icons.login_rounded;
    }
    if (type.contains('user') || type.contains('account')) {
      return Icons.manage_accounts_outlined;
    }
    if (type.contains('complaint') || type.contains('support')) {
      return Icons.support_agent_rounded;
    }
    if (type.contains('billing') ||
        type.contains('subscription') ||
        type.contains('fee')) {
      return Icons.receipt_long_outlined;
    }
    if (type.contains('moderation') ||
        type.contains('report') ||
        type.contains('content')) {
      return Icons.shield_outlined;
    }
    if (type.contains('registration') || type.contains('credential')) {
      return Icons.verified_user_outlined;
    }
    return Icons.bolt_rounded;
  }

  Color _auditColor(AdminAuditLogDto log) {
    return switch (log.eventCategory) {
      'billing' => AppColors.primary,
      'moderation' => AppColors.warning,
      'security' => AppColors.error,
      'review_decisions' => AppColors.accent,
      'account_actions' => AppColors.info,
      _ => AppColors.primary,
    };
  }

  String _auditCategoryLabel(String category) {
    return '';
  }

  BadgeType _auditBadgeType(String category) {
    return switch (category) {
      'account_actions' => BadgeType.info,
      'review_decisions' => BadgeType.success,
      'billing' => BadgeType.info,
      'moderation' => BadgeType.warning,
      'security' => BadgeType.error,
      _ => BadgeType.info,
    };
  }

  IconData _activityIcon(RegistrationCaseDto item) {
    return switch (item.status) {
      ReviewCaseStatus.approved => Icons.person_add_alt_1_outlined,
      ReviewCaseStatus.rejected => Icons.person_off_outlined,
      _ => Icons.pending_actions_outlined,
    };
  }

  Color _activityColor(RegistrationCaseDto item) {
    return switch (item.status) {
      ReviewCaseStatus.approved => AppColors.success,
      ReviewCaseStatus.rejected => AppColors.error,
      _ => AppColors.warning,
    };
  }

  String _activityTitle(RegistrationCaseDto item) {
    return '';
  }
}

class AdminCriticalActionsPanel extends StatelessWidget {
  const AdminCriticalActionsPanel({
    super.key,
    required this.pendingInstitutions,
    required this.pendingTeachers,
    this.onReviewRegistrations,
    this.onReviewCredentials,
  });

  final int pendingInstitutions;
  final int pendingTeachers;
  final VoidCallback? onReviewRegistrations;
  final VoidCallback? onReviewCredentials;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Wrap(
          spacing: AppSpacing.s2,
          runSpacing: AppSpacing.s1,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            const Icon(Icons.warning_amber_rounded, color: AppColors.error),
            Text(
              'Critical Actions',
              style: AppTypography.h5.copyWith(color: AppColors.error),
            ),
            Text(
              'انتہائی اہم اقدامات',
              style: AppTypography.adminUrdu(
                AppTypography.urduLabel,
              ).copyWith(color: AppColors.error),
              textDirection: TextDirection.rtl,
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.s4),
        _CriticalActionCard(
          title: 'PENDING APPROVALS',
          count: pendingInstitutions,
          description:
              '$pendingInstitutions institution registration(s) awaiting review before they can operate on the platform.',
          color: AppColors.error,
          buttonLabel: 'Review Pending',
          onPressed: onReviewRegistrations,
        ),
        const SizedBox(height: AppSpacing.s3),
        _CriticalActionCard(
          title: 'TEACHER VERIFICATION',
          count: pendingTeachers,
          description:
              '$pendingTeachers teacher registration(s) awaiting review for approved status.',
          color: AppColors.warning,
          buttonLabel: 'Process Verification',
          onPressed: onReviewCredentials,
        ),
      ],
    );
  }
}

class _CriticalActionCard extends StatelessWidget {
  const _CriticalActionCard({
    required this.title,
    required this.count,
    required this.description,
    required this.color,
    required this.buttonLabel,
    this.onPressed,
  });

  final String title;
  final int count;
  final String description;
  final Color color;
  final String buttonLabel;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.s4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.06),
        borderRadius: BorderRadius.circular(AppRadius.xl),
        border: Border.all(color: color.withValues(alpha: 0.25)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  title,
                  style: AppTypography.caption.copyWith(
                    color: color,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 0.4,
                  ),
                ),
              ),
              CircleAvatar(
                radius: 14,
                backgroundColor: color,
                child: Text(
                  count.toString().padLeft(2, '0'),
                  style: AppTypography.caption.copyWith(
                    color: AppColors.textInverse,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.s2),
          Text(
            description,
            style: AppTypography.caption.copyWith(
              color: AppColors.textSecondary,
              height: 1.4,
            ),
          ),
          const SizedBox(height: AppSpacing.s3),
          AppOutlineButton(
            label: buttonLabel,
            isSmall: true,
            onPressed: onPressed,
          ),
        ],
      ),
    );
  }
}

class AdminMiniMetricStrip extends StatelessWidget {
  const AdminMiniMetricStrip({
    super.key,
    required this.title,
    required this.metrics,
  });

  final String title;
  final List<AdminMiniMetric> metrics;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      floating: true,
      padding: const EdgeInsets.all(AppSpacing.s5),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title.toUpperCase(),
            style: AppTypography.caption.copyWith(
              color: AppColors.textSecondary,
              fontWeight: FontWeight.w700,
              letterSpacing: 0.4,
            ),
          ),
          const SizedBox(height: AppSpacing.s4),
          Row(
            children: [
              for (var i = 0; i < metrics.length; i++) ...[
                if (i > 0)
                  Container(
                    width: 1,
                    height: 48,
                    margin: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.s4,
                    ),
                    color: AppColors.borderStrong,
                  ),
                Expanded(child: metrics[i]),
              ],
            ],
          ),
        ],
      ),
    );
  }
}

class AdminMiniMetric extends StatelessWidget {
  const AdminMiniMetric({
    super.key,
    required this.value,
    required this.label,
    required this.color,
  });

  final String value;
  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(value, style: AppTypography.h3.copyWith(color: color)),
        const SizedBox(height: AppSpacing.s1),
        Text(
          label.toUpperCase(),
          textAlign: TextAlign.center,
          style: AppTypography.caption.copyWith(
            color: AppColors.textTertiary,
            letterSpacing: 0.3,
          ),
        ),
      ],
    );
  }
}

class AdminAnalyticsChartCard extends StatelessWidget {
  const AdminAnalyticsChartCard({
    super.key,
    required this.title,
    required this.subtitle,
    required this.child,
  });

  final String title;
  final String subtitle;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      floating: true,
      padding: const EdgeInsets.all(AppSpacing.s5),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: AppTypography.h6),
          const SizedBox(height: AppSpacing.s1),
          Text(
            subtitle,
            style: AppTypography.caption.copyWith(
              color: AppColors.textSecondary,
            ),
          ),
          const SizedBox(height: AppSpacing.s4),
          SizedBox(height: 180, child: child),
        ],
      ),
    );
  }
}

class AdminVerifierGuidelinesCard extends StatelessWidget {
  const AdminVerifierGuidelinesCard({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.s4),
      decoration: BoxDecoration(
        color: AppColors.primarySubtle,
        borderRadius: BorderRadius.circular(AppRadius.xl),
        border: Border.all(color: AppColors.primarySubtleBorder),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(
                Icons.info_outline,
                color: AppColors.primary,
                size: 18,
              ),
              const SizedBox(width: AppSpacing.s2),
              Text(
                'VERIFIER GUIDELINES',
                style: AppTypography.caption.copyWith(
                  color: AppColors.primary,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 0.4,
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.s2),
          Text(
            'Please review each application individually.',
            style: AppTypography.caption.copyWith(
              color: AppColors.textSecondary,
              height: 1.45,
            ),
          ),
        ],
      ),
    );
  }
}

String formatAdminCount(int? value) {
  if (value == null) return '—';
  return NumberFormat.decimalPattern().format(value);
}
