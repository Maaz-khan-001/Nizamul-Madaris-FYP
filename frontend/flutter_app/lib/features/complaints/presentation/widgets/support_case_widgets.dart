import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/route_guards.dart';
import '../../../../core/utils/date_formatter.dart';
import '../../../tenant/presentation/widgets/tenant_subpage_header.dart';
import '../../../../shared/widgets/ui/ui.dart';
import '../../../../theme/app_theme_tokens.dart';
import '../../data/models/support_case_dto.dart';

class SupportScrollBody extends StatelessWidget {
  const SupportScrollBody({
    super.key,
    required this.child,
    this.header,
    this.onRefresh,
    this.padding,
    this.maxWidth = 960,
  });

  final Widget child;

  final Widget? header;
  final Future<void> Function()? onRefresh;
  final EdgeInsetsGeometry? padding;
  final double maxWidth;

  @override
  Widget build(BuildContext context) {
    final scrollView = SingleChildScrollView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding:
          padding ??
          const EdgeInsets.fromLTRB(
            AppSpacing.s4,
            AppSpacing.s4,
            AppSpacing.s4,
            AppSpacing.s10,
          ),
      child: Center(
        child: ConstrainedBox(
          constraints: BoxConstraints(maxWidth: maxWidth),
          child: child,
        ),
      ),
    );
    final refreshable = onRefresh == null
        ? scrollView
        : RefreshIndicator(onRefresh: onRefresh!, child: scrollView);

    if (header == null) return SafeArea(bottom: false, child: refreshable);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        header!,
        Expanded(child: refreshable),
      ],
    );
  }
}

class SupportPageHeader extends StatelessWidget {
  const SupportPageHeader({
    super.key,
    required this.title,
    required this.urduTitle,
    this.subtitle,
    this.onBack,
    this.trailing,
  });

  final String title;
  final String urduTitle;
  final String? subtitle;
  final VoidCallback? onBack;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final path =
        GoRouter.maybeOf(context)?.routeInformationProvider.value.uri.path ??
        '';
    final fallbackRoute = path.startsWith('/admin/')
        ? Routes.adminSupportCases
        : path.startsWith('/teacher/')
        ? path == Routes.teacherSupportCases
              ? Routes.teacherDashboard
              : Routes.teacherSupportCases
        : path.startsWith('/student/')
        ? path == Routes.studentSupportCases
              ? Routes.studentDashboard
              : Routes.studentSupportCases
        : path == Routes.tenantSupportCases
        ? Routes.tenantDashboard
        : Routes.tenantSupportCases;
    return TenantSubpageHeader(
      fallbackRoute: fallbackRoute,
      titleEn: title,
      titleUr: urduTitle,
      subtitleEn: subtitle,
      onBack: onBack,
      trailing: trailing,
    );
  }
}

class SupportSectionCard extends StatelessWidget {
  const SupportSectionCard({
    super.key,
    required this.title,
    required this.urduTitle,
    required this.child,
    this.icon,
    this.trailing,
  });

  final String title;
  final String urduTitle;
  final Widget child;
  final IconData? icon;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              if (icon != null) ...[
                Container(
                  width: 38,
                  height: 38,
                  decoration: BoxDecoration(
                    color: AppColors.primarySubtle,
                    borderRadius: BorderRadius.circular(AppRadius.md),
                  ),
                  child: Icon(icon, size: 20, color: AppColors.primary),
                ),
                const SizedBox(width: AppSpacing.s3),
              ],
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title, style: AppTypography.h5),
                    Text(
                      urduTitle,
                      style: AppTypography.urduLabel.copyWith(
                        color: AppColors.textSecondary,
                      ),
                      textDirection: TextDirection.rtl,
                    ),
                  ],
                ),
              ),
              ?trailing,
            ],
          ),
          const SizedBox(height: AppSpacing.s4),
          const Divider(height: 1, color: AppColors.borderDefault),
          const SizedBox(height: AppSpacing.s4),
          child,
        ],
      ),
    );
  }
}

class SupportTypeBadge extends StatelessWidget {
  const SupportTypeBadge({super.key, required this.caseType});

  final String caseType;

  @override
  Widget build(BuildContext context) {
    final type = SupportCaseType.fromValue(caseType);
    final (background, foreground) = switch (type) {
      SupportCaseType.complaint => (AppColors.errorSubtle, AppColors.error),
      SupportCaseType.featureRequest => (AppColors.infoSubtle, AppColors.info),
      SupportCaseType.generalFeedback => (
        AppColors.primarySubtle,
        AppColors.primary,
      ),
      null => (AppColors.surfaceSunken, AppColors.textSecondary),
    };
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.s3,
        vertical: AppSpacing.s1,
      ),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(AppRadius.pill),
      ),
      child: Text(
        type?.label ?? caseType.replaceAll('_', ' '),
        style: AppTypography.caption.copyWith(
          color: foreground,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}

class SupportStatusBadge extends StatelessWidget {
  const SupportStatusBadge({
    super.key,
    required this.status,
    this.submitterProjection = false,
  });

  final String status;
  final bool submitterProjection;

  @override
  Widget build(BuildContext context) {
    final projected = submitterProjection
        ? projectSupportStatus(status)
        : status;
    final label = humanizeSupportValue(projected);
    final type = switch (projected) {
      'open' || 'pending' => BadgeType.warning,
      'assigned' ||
      'waiting_on_user' ||
      'waiting_on_internal_review' ||
      'reopened' ||
      'in_progress' => BadgeType.info,
      'resolved' => BadgeType.success,
      'rejected' => BadgeType.error,
      'archived' => BadgeType.inactive,
      _ => BadgeType.draft,
    };
    return AppStatusBadge(label: label, type: type);
  }
}

class SupportCaseListCard extends StatelessWidget {
  const SupportCaseListCard({
    super.key,
    required this.supportCase,
    required this.onTap,
  });

  final SupportCaseDto supportCase;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final accent = supportStatusColor(supportCase.status);
    return AppCard(
      padding: EdgeInsets.zero,
      onTap: onTap,
      child: IntrinsicHeight(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Container(
              width: 4,
              decoration: BoxDecoration(
                color: accent,
                borderRadius: const BorderRadius.horizontal(
                  left: Radius.circular(AppRadius.xl),
                ),
              ),
            ),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.all(AppSpacing.s4),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      width: 42,
                      height: 42,
                      decoration: BoxDecoration(
                        color: AppColors.primarySubtle,
                        borderRadius: BorderRadius.circular(AppRadius.md),
                      ),
                      child: Icon(
                        supportTypeIcon(supportCase.caseType),
                        color: AppColors.primary,
                        size: 21,
                      ),
                    ),
                    const SizedBox(width: AppSpacing.s3),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          if (MediaQuery.textScalerOf(context).scale(1) > 1.3)
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  supportCase.subject,
                                  style: AppTypography.h6.copyWith(
                                    color: AppColors.textPrimary,
                                  ),
                                  maxLines: 3,
                                  overflow: TextOverflow.ellipsis,
                                ),
                                const SizedBox(height: AppSpacing.s2),
                                SupportStatusBadge(
                                  status: supportCase.status,
                                  submitterProjection: true,
                                ),
                              ],
                            )
                          else
                            Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Expanded(
                                  child: Text(
                                    supportCase.subject,
                                    style: AppTypography.h6.copyWith(
                                      color: AppColors.textPrimary,
                                    ),
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                                const SizedBox(width: AppSpacing.s2),
                                SupportStatusBadge(
                                  status: supportCase.status,
                                  submitterProjection: true,
                                ),
                              ],
                            ),
                          const SizedBox(height: AppSpacing.s1),
                          Text(
                            'REF: ${supportCase.referenceNumber}',
                            style: AppTypography.caption.copyWith(
                              color: AppColors.textTertiary,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          const SizedBox(height: AppSpacing.s2),
                          Wrap(
                            spacing: AppSpacing.s2,
                            runSpacing: AppSpacing.s1,
                            crossAxisAlignment: WrapCrossAlignment.center,
                            children: [
                              SupportTypeBadge(caseType: supportCase.caseType),
                              Text(
                                'Submitted ${supportCase.submittedLabel}',
                                style: AppTypography.bodySmall.copyWith(
                                  color: AppColors.textSecondary,
                                ),
                              ),
                              Text(
                                '${supportCase.messages.length} ${supportCase.messages.length == 1 ? 'message' : 'messages'}',
                                style: AppTypography.caption.copyWith(
                                  color: AppColors.textTertiary,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: AppSpacing.s1),
                    const Icon(
                      Icons.chevron_right_rounded,
                      color: AppColors.textTertiary,
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class SupportInfoRow extends StatelessWidget {
  const SupportInfoRow({
    super.key,
    required this.label,
    required this.value,
    this.trailing,
  });

  final String label;
  final String value;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.s2),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 130,
            child: Text(
              label,
              style: AppTypography.bodySmall.copyWith(
                color: AppColors.textSecondary,
              ),
            ),
          ),
          const SizedBox(width: AppSpacing.s3),
          Expanded(
            child: Text(
              value,
              style: AppTypography.body.copyWith(fontWeight: FontWeight.w600),
            ),
          ),
          ?trailing,
        ],
      ),
    );
  }
}

class SupportAttachmentRow extends StatelessWidget {
  const SupportAttachmentRow({
    super.key,
    required this.attachment,
    this.onPreview,
    this.onDownload,
  });

  final SupportCaseAttachmentDto attachment;
  final VoidCallback? onPreview;
  final VoidCallback? onDownload;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: AppSpacing.s2),
      padding: const EdgeInsets.all(AppSpacing.s3),
      decoration: BoxDecoration(
        color: AppColors.surfaceSunken,
        borderRadius: BorderRadius.circular(AppRadius.md),
        border: Border.all(color: AppColors.borderDefault),
      ),
      child: Row(
        children: [
          const Icon(Icons.description_outlined, color: AppColors.primary),
          const SizedBox(width: AppSpacing.s3),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  attachment.filename,
                  style: AppTypography.bodySmall.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                Text(
                  attachment.sizeLabel,
                  style: AppTypography.caption.copyWith(
                    color: AppColors.textTertiary,
                  ),
                ),
              ],
            ),
          ),
          if (onPreview != null)
            IconButton(
              tooltip: 'Preview attachment',
              onPressed: onPreview,
              icon: const Icon(Icons.visibility_outlined, size: 20),
            ),
          if (onDownload != null)
            IconButton(
              tooltip: 'Download attachment',
              onPressed: onDownload,
              icon: const Icon(Icons.download_rounded, size: 20),
            ),
        ],
      ),
    );
  }
}

String projectSupportStatus(String status) => switch (status) {
  'open' => 'pending',
  'resolved' || 'rejected' || 'archived' => 'resolved',
  _ => 'in_progress',
};

String humanizeSupportValue(String value) {
  return '';
}

Color supportStatusColor(String status) =>
    switch (projectSupportStatus(status)) {
      'pending' => AppColors.warning,
      'resolved' => AppColors.success,
      _ => AppColors.info,
    };

IconData supportTypeIcon(String type) => switch (type) {
  'complaint' => Icons.report_problem_outlined,
  'feature_request' => Icons.lightbulb_outline_rounded,
  'general_feedback' => Icons.chat_bubble_outline_rounded,
  _ => Icons.support_agent_rounded,
};

String supportDateTime(DateTime? value) =>
    AppDateFormatter.formatDateTime(value);
