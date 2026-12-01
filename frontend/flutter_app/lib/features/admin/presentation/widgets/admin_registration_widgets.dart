import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/route_guards.dart';
import '../../../../core/enums/app_enums.dart';
import '../../../../shared/widgets/ui/ui.dart';
import '../../../../theme/app_theme_tokens.dart';
import '../../data/models/registration_case_dto.dart';

class AdminPageHeader extends StatelessWidget {
  const AdminPageHeader({
    super.key,
    required this.title,
    required this.breadcrumb,
    this.urduTitle,
    this.trailing,
  });

  final String title;
  final String breadcrumb;
  final String? urduTitle;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.s6,
        AppSpacing.s6,
        AppSpacing.s6,
        AppSpacing.s4,
      ),
      child: Wrap(
        crossAxisAlignment: WrapCrossAlignment.center,
        alignment: WrapAlignment.spaceBetween,
        spacing: AppSpacing.s4,
        runSpacing: AppSpacing.s4,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                breadcrumb,
                style: AppTypography.caption.copyWith(
                  color: AppColors.textSecondary,
                ),
              ),
              const SizedBox(height: AppSpacing.s1),
              Wrap(
                crossAxisAlignment: WrapCrossAlignment.center,
                spacing: AppSpacing.s3,
                runSpacing: AppSpacing.s1,
                children: [
                  Text(title, style: AppTypography.h1),
                  if (urduTitle != null)
                    Padding(
                      padding: const EdgeInsets.only(right: AppSpacing.s1),
                      child: Text(
                        urduTitle!,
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
            ],
          ),
          ?trailing,
        ],
      ),
    );
  }
}

class AdminSectionLabel extends StatelessWidget {
  const AdminSectionLabel(this.label, {super.key});

  final String label;

  @override
  Widget build(BuildContext context) {
    return Text(
      label.toUpperCase(),
      style: AppTypography.caption.copyWith(
        color: AppColors.textSecondary,
        fontWeight: FontWeight.w700,
      ),
    );
  }
}

class AdminCollapsibleFilterPanel extends StatefulWidget {
  const AdminCollapsibleFilterPanel({
    super.key,
    required this.child,
    this.title = 'Search & Filters',
    this.urduTitle = 'تلاش اور فلٹرز',
    this.summary,
    this.activeCount = 0,
    this.initiallyExpanded = true,
    this.onReset,
  });

  final Widget child;
  final String title;
  final String? urduTitle;
  final String? summary;
  final int activeCount;
  final bool initiallyExpanded;
  final VoidCallback? onReset;

  @override
  State<AdminCollapsibleFilterPanel> createState() =>
      _AdminCollapsibleFilterPanelState();
}

class _AdminCollapsibleFilterPanelState
    extends State<AdminCollapsibleFilterPanel> {
  late bool _expanded = widget.initiallyExpanded;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.surfaceDefault,
        borderRadius: BorderRadius.circular(AppRadius.xl),
        border: Border.all(color: AppColors.borderDefault),
        boxShadow: AppElevation.restingCard,
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          InkWell(
            onTap: () => setState(() => _expanded = !_expanded),
            borderRadius: BorderRadius.circular(AppRadius.xl),
            child: Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.s4,
                vertical: AppSpacing.s3,
              ),
              child: Row(
                children: [
                  Container(
                    width: 32,
                    height: 32,
                    decoration: BoxDecoration(
                      color: AppColors.primarySubtle,
                      borderRadius: BorderRadius.circular(AppRadius.md),
                    ),
                    child: const Icon(
                      Icons.tune_rounded,
                      color: AppColors.primary,
                      size: 18,
                    ),
                  ),
                  const SizedBox(width: AppSpacing.s3),
                  Expanded(
                    child: Row(
                      children: [
                        Text(
                          widget.title,
                          style: AppTypography.bodySmall.copyWith(
                            fontWeight: FontWeight.w700,
                            color: AppColors.textPrimary,
                          ),
                        ),
                        if (widget.urduTitle != null) ...[
                          const SizedBox(width: AppSpacing.s2),
                          Text(
                            widget.urduTitle!,
                            style: AppTypography.adminUrdu(
                              AppTypography.caption,
                            ).copyWith(color: AppColors.textSecondary),
                            textDirection: TextDirection.rtl,
                          ),
                        ],
                        if (widget.activeCount > 0) ...[
                          const SizedBox(width: AppSpacing.s2),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 6,
                              vertical: 2,
                            ),
                            decoration: BoxDecoration(
                              color: AppColors.primary,
                              borderRadius: BorderRadius.circular(
                                AppRadius.pill,
                              ),
                            ),
                            child: Text(
                              '${widget.activeCount}',
                              style: AppTypography.caption.copyWith(
                                color: AppColors.textInverse,
                                fontSize: 11,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                        ],
                        if (!_expanded && widget.summary != null) ...[
                          const SizedBox(width: AppSpacing.s3),
                          Expanded(
                            child: Text(
                              widget.summary!,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: AppTypography.caption.copyWith(
                                color: AppColors.textTertiary,
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                  if (widget.onReset != null && widget.activeCount > 0) ...[
                    TextButton.icon(
                      style: TextButton.styleFrom(
                        visualDensity: VisualDensity.compact,
                        foregroundColor: AppColors.textTertiary,
                      ),
                      onPressed: widget.onReset,
                      icon: const Icon(Icons.clear_all_rounded, size: 16),
                      label: const Text(
                        'Reset',
                        style: TextStyle(fontSize: 12),
                      ),
                    ),
                    const SizedBox(width: AppSpacing.s2),
                  ],
                  Container(
                    width: 32,
                    height: 32,
                    decoration: BoxDecoration(
                      color: AppColors.surfaceSunken,
                      borderRadius: BorderRadius.circular(AppRadius.md),
                    ),
                    child: Icon(
                      _expanded
                          ? Icons.keyboard_arrow_up_rounded
                          : Icons.keyboard_arrow_down_rounded,
                      color: AppColors.textSecondary,
                      size: 20,
                    ),
                  ),
                ],
              ),
            ),
          ),
          AnimatedCrossFade(
            firstChild: Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.s4,
                0,
                AppSpacing.s4,
                AppSpacing.s4,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const Divider(height: 1, color: AppColors.borderDefault),
                  const SizedBox(height: AppSpacing.s4),
                  widget.child,
                ],
              ),
            ),
            secondChild: const SizedBox.shrink(),
            crossFadeState: _expanded
                ? CrossFadeState.showFirst
                : CrossFadeState.showSecond,
            duration: const Duration(milliseconds: 200),
          ),
        ],
      ),
    );
  }
}

class RegistrationStatusBadge extends StatelessWidget {
  const RegistrationStatusBadge({super.key, required this.status});

  final ReviewCaseStatus status;

  @override
  Widget build(BuildContext context) {
    return AppStatusBadge(label: _label, type: _type);
  }

  String get _label {
    return '';
  }

  BadgeType get _type => switch (status) {
    ReviewCaseStatus.draft => BadgeType.draft,
    ReviewCaseStatus.submitted => BadgeType.info,
    ReviewCaseStatus.open => BadgeType.info,
    ReviewCaseStatus.assigned => BadgeType.info,
    ReviewCaseStatus.underReview => BadgeType.warning,
    ReviewCaseStatus.changesRequested => BadgeType.warning,
    ReviewCaseStatus.approved => BadgeType.success,
    ReviewCaseStatus.rejected => BadgeType.error,
    ReviewCaseStatus.needsInfo => BadgeType.warning,
    ReviewCaseStatus.suspended => BadgeType.error,
    ReviewCaseStatus.superseded => BadgeType.inactive,
    ReviewCaseStatus.closed => BadgeType.inactive,
  };
}

class SlaBadge extends StatelessWidget {
  const SlaBadge({super.key, required this.item});

  final RegistrationCaseDto item;

  @override
  Widget build(BuildContext context) {
    if (item.slaDueAt == null) {
      return const AppStatusBadge(label: 'No SLA', type: BadgeType.inactive);
    }
    if (item.isSlaOverdue) {
      return const AppStatusBadge(label: 'Overdue', type: BadgeType.error);
    }
    if (item.isSlaApproaching) {
      return const AppStatusBadge(label: 'SLA Soon', type: BadgeType.warning);
    }
    return const AppStatusBadge(label: 'On Track', type: BadgeType.success);
  }
}

class RegistrationCaseCard extends StatelessWidget {
  const RegistrationCaseCard({
    super.key,
    required this.item,
    this.onTap,
    this.selected = false,
    this.onSelectionChanged,
    this.showSelection = false,
  });

  final RegistrationCaseDto item;
  final VoidCallback? onTap;
  final bool selected;
  final ValueChanged<bool?>? onSelectionChanged;
  final bool showSelection;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: selected ? AppColors.primarySubtle : AppColors.surfaceDefault,
        borderRadius: BorderRadius.circular(AppRadius.xl),
        border: Border.all(
          color: selected ? AppColors.primary : AppColors.borderDefault,
        ),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(AppRadius.xl),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.s4),
          child: Row(
            children: [
              if (showSelection) ...[
                Checkbox(
                  value: selected,
                  onChanged: item.canBulkReject ? onSelectionChanged : null,
                ),
                const SizedBox(width: AppSpacing.s2),
              ],
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: AppColors.primarySubtle,
                  borderRadius: BorderRadius.circular(AppRadius.md),
                ),
                child: Icon(
                  item.isTeacher
                      ? Icons.school_outlined
                      : Icons.account_balance_outlined,
                  color: AppColors.primary,
                  size: 20,
                ),
              ),
              const SizedBox(width: AppSpacing.s3),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      item.displayName.isEmpty
                          ? 'Untitled registration'
                          : item.displayName,
                      style: AppTypography.h5,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: AppSpacing.s1),
                    Text(
                      [
                        item.displayType,
                        item.applicantEmail,
                      ].where((part) => part.isNotEmpty).join(' - '),
                      style: AppTypography.bodySmall.copyWith(
                        color: AppColors.textSecondary,
                      ),
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: AppSpacing.s2),
                    Wrap(
                      spacing: AppSpacing.s2,
                      runSpacing: AppSpacing.s2,
                      children: [
                        RegistrationStatusBadge(status: item.status),
                        SlaBadge(item: item),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(width: AppSpacing.s3),
              const Icon(
                Icons.chevron_right_rounded,
                color: AppColors.textTertiary,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class RegistrationQuickReviewButton extends StatelessWidget {
  const RegistrationQuickReviewButton({super.key, required this.caseId});

  final String caseId;

  @override
  Widget build(BuildContext context) {
    return IconButton(
      tooltip: 'Review',
      icon: const Icon(Icons.chevron_right_rounded),
      color: AppColors.primary,
      onPressed: () => context.go(Routes.adminRegistrationDetail(caseId)),
    );
  }
}

class DetailGrid extends StatelessWidget {
  const DetailGrid({super.key, required this.items});

  final List<DetailItem> items;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final columns = constraints.maxWidth >= 900
            ? 3
            : constraints.maxWidth >= 620
            ? 2
            : 1;
        return GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: items.length,
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: columns,
            crossAxisSpacing: AppSpacing.s4,
            mainAxisSpacing: AppSpacing.s4,
            mainAxisExtent: 72,
          ),
          itemBuilder: (context, index) {
            final item = items[index];
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item.label,
                  style: AppTypography.caption.copyWith(
                    color: AppColors.textSecondary,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: AppSpacing.s1),
                Text(
                  item.value.isEmpty ? '--' : item.value,
                  style: AppTypography.body.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            );
          },
        );
      },
    );
  }
}

class DetailItem {
  const DetailItem(this.label, this.value);

  final String label;
  final String value;
}

class DocumentRows extends ConsumerWidget {
  const DocumentRows({super.key, required this.documents});

  final List<RegistrationDocumentDto> documents;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (documents.isEmpty) {
      return const AppEmptyState(
        title: 'No documents attached',
        subtitle: 'Uploaded documents will appear here when present.',
        icon: Icons.description_outlined,
      );
    }
    return Column(
      children: documents.map((doc) {
        return Container(
          margin: const EdgeInsets.only(bottom: AppSpacing.s3),
          padding: const EdgeInsets.all(AppSpacing.s4),
          decoration: BoxDecoration(
            color: AppColors.surfaceDefault,
            borderRadius: BorderRadius.circular(AppRadius.lg),
            border: Border.all(color: AppColors.borderDefault),
          ),
          child: Row(
            children: [
              const Icon(
                Icons.insert_drive_file_outlined,
                color: AppColors.primary,
              ),
              const SizedBox(width: AppSpacing.s3),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(doc.displayName, style: AppTypography.body),
                    if (doc.label != null && doc.label!.isNotEmpty)
                      Text(
                        doc.label!,
                        style: AppTypography.caption.copyWith(
                          color: AppColors.textSecondary,
                        ),
                      ),
                  ],
                ),
              ),
              _DocumentViewButton(document: doc),
            ],
          ),
        );
      }).toList(),
    );
  }
}

class _DocumentViewButton extends ConsumerStatefulWidget {
  const _DocumentViewButton({required this.document});

  final RegistrationDocumentDto document;

  @override
  ConsumerState<_DocumentViewButton> createState() =>
      _DocumentViewButtonState();
}

class _DocumentViewButtonState extends ConsumerState<_DocumentViewButton> {
  bool _loading = false;

  Future<void> _openDocument() async {}

  @override
  Widget build(BuildContext context) {
    return AppTextButton(
      label: _loading ? 'Opening...' : 'View',
      icon: const Icon(Icons.visibility_outlined, size: 18),
      onPressed: _loading ? null : _openDocument,
    );
  }
}
