import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/route_guards.dart';
import '../../../../core/utils/date_formatter.dart';
import '../../../../providers/platform_providers.dart';
import '../../../../shared/widgets/ui/ui.dart';
import '../../../../theme/app_theme_tokens.dart';
import '../../data/models/admin_user_dto.dart';
import '../admin_feedback.dart';
import '../providers/admin_user_providers.dart';
import '../widgets/admin_access.dart';
import '../widgets/admin_registration_widgets.dart';

class UserAccountListScreen extends ConsumerStatefulWidget {
  const UserAccountListScreen({
    super.key,
    this.initialAccountType,
    this.initialQuery,
  });

  final String? initialAccountType;
  final String? initialQuery;

  @override
  ConsumerState<UserAccountListScreen> createState() =>
      _UserAccountListScreenState();
}

class _UserAccountListScreenState extends ConsumerState<UserAccountListScreen> {
  final _searchCtrl = TextEditingController();
  bool _isRefreshing = false;

  @override
  void initState() {
    super.initState();
    if (widget.initialAccountType != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        ref
            .read(adminUserFilterProvider.notifier)
            .setAccountType(widget.initialAccountType);
      });
    }
    if (widget.initialQuery != null) {
      _searchCtrl.text = widget.initialQuery!.trim();
      WidgetsBinding.instance.addPostFrameCallback((_) {
        ref
            .read(adminUserFilterProvider.notifier)
            .setQuery(widget.initialQuery);
      });
    }
  }

  @override
  void didUpdateWidget(covariant UserAccountListScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.initialQuery != oldWidget.initialQuery) {
      _searchCtrl.text = widget.initialQuery ?? '';
      WidgetsBinding.instance.addPostFrameCallback((_) {
        ref
            .read(adminUserFilterProvider.notifier)
            .setQuery(widget.initialQuery);
      });
    }
    if (widget.initialAccountType != oldWidget.initialAccountType) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        ref
            .read(adminUserFilterProvider.notifier)
            .setAccountType(widget.initialAccountType);
      });
    }
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  Future<void> _refreshUsers() async {}

  @override
  Widget build(BuildContext context) {
    final access = AdminAccess(ref.watch(rbacProvider));
    final filter = ref.watch(adminUserFilterProvider);
    final usersAsync = ref.watch(adminUserListProvider);

    if (!access.canViewUserAccounts) {
      return const Scaffold(
        body: AppEmptyState(
          title: 'User Management Unavailable',
          subtitle:
              'Your platform role does not have access to manage user accounts.',
          icon: Icons.lock_outline,
        ),
      );
    }

    final activeFiltersCount =
        (filter.accountType != null ? 1 : 0) +
        (filter.status != null ? 1 : 0) +
        ((filter.query?.isNotEmpty ?? false) ? 1 : 0);

    final summaryParts = <String>[];
    if (filter.query?.isNotEmpty ?? false) {
      summaryParts.add('"${filter.query}"');
    }
    if (filter.accountType != null) {
      summaryParts.add(filter.accountType!);
    }
    if (filter.status != null) {
      summaryParts.add(filter.status!);
    }
    final filterSummary = summaryParts.isNotEmpty
        ? 'Active: ${summaryParts.join(' · ')}'
        : 'All users (no filters)';

    return Scaffold(
      backgroundColor: AppColors.surfaceCanvas,
      body: usersAsync.when(
        skipLoadingOnReload: true,
        loading: () =>
            const Center(child: CircularProgressIndicator(strokeWidth: 2)),
        error: (error, _) => AppErrorState(
          title: AdminFeedback.load(
            error,
            resourceEn: 'users',
            resourceUr: 'صارفین',
          ).title,
          subtitle: AdminFeedback.load(
            error,
            resourceEn: 'users',
            resourceUr: 'صارفین',
          ).subtitle,
          onRetry: _refreshUsers,
        ),
        data: (users) {
          final isFiltered = activeFiltersCount > 0;

          final header = Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              AdminPageHeader(
                title: 'User Account Management',
                urduTitle: 'صارف اکاؤنٹ مینجمنٹ',
                breadcrumb: 'Dashboard > Users > User Accounts',
                trailing: AppOutlineButton(
                  label: _isRefreshing ? 'Refreshing...' : 'Refresh',
                  isSmall: true,
                  icon: _isRefreshing
                      ? const SizedBox(
                          width: 14,
                          height: 14,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: AppColors.primary,
                          ),
                        )
                      : const Icon(Icons.refresh_rounded, size: 18),
                  onPressed: _isRefreshing ? null : _refreshUsers,
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: AppSpacing.s6),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    AdminCollapsibleFilterPanel(
                      title: 'Search & Filter Users',
                      urduTitle: 'صارفین کی تلاش اور فلٹرز',
                      summary: filterSummary,
                      activeCount: activeFiltersCount,
                      onReset: () {
                        _searchCtrl.clear();
                        ref.read(adminUserFilterProvider.notifier).reset();
                      },
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.end,
                            children: [
                              Expanded(
                                child: AppTextField(
                                  label: 'Search Users',
                                  urduLabel: 'صارفین تلاش کریں',
                                  hint:
                                      'Search by full name, institution name, email, phone, or ID...',
                                  controller: _searchCtrl,
                                  textInputAction: TextInputAction.search,
                                  leadingIcon: const Icon(
                                    Icons.search_rounded,
                                    size: 20,
                                  ),
                                  onFieldSubmitted: (val) {
                                    ref
                                        .read(adminUserFilterProvider.notifier)
                                        .setQuery(val.trim());
                                  },
                                ),
                              ),
                              const SizedBox(width: AppSpacing.s3),
                              AppPrimaryButton(
                                label: 'Search',
                                urduLabel: 'تلاش کریں',
                                icon: const Icon(
                                  Icons.search_rounded,
                                  size: 18,
                                ),
                                onPressed: () {
                                  ref
                                      .read(adminUserFilterProvider.notifier)
                                      .setQuery(_searchCtrl.text.trim());
                                },
                              ),
                            ],
                          ),
                          const SizedBox(height: AppSpacing.s4),

                          Row(
                            crossAxisAlignment: CrossAxisAlignment.center,
                            children: [
                              Text(
                                'Account Type:',
                                style: AppTypography.bodySmall.copyWith(
                                  fontWeight: FontWeight.w600,
                                  color: AppColors.textSecondary,
                                ),
                              ),
                              const SizedBox(width: AppSpacing.s3),
                              Expanded(
                                child: SingleChildScrollView(
                                  scrollDirection: Axis.horizontal,
                                  child: Row(
                                    children: [
                                      _FilterChoiceChip(
                                        label: 'All Types',
                                        isSelected: filter.accountType == null,
                                        onSelected: () => ref
                                            .read(
                                              adminUserFilterProvider.notifier,
                                            )
                                            .setAccountType(null),
                                      ),
                                      const SizedBox(width: AppSpacing.s2),
                                      _FilterChoiceChip(
                                        label: 'Madrasas',
                                        isSelected:
                                            filter.accountType ==
                                            'madrasa_only',
                                        onSelected: () => ref
                                            .read(
                                              adminUserFilterProvider.notifier,
                                            )
                                            .setAccountType('madrasa_only'),
                                      ),
                                      const SizedBox(width: AppSpacing.s2),
                                      _FilterChoiceChip(
                                        label: 'Hybrid Institutions',
                                        isSelected:
                                            filter.accountType == 'hybrid',
                                        onSelected: () => ref
                                            .read(
                                              adminUserFilterProvider.notifier,
                                            )
                                            .setAccountType('hybrid'),
                                      ),
                                      const SizedBox(width: AppSpacing.s2),
                                      _FilterChoiceChip(
                                        label: 'Teachers',
                                        isSelected:
                                            filter.accountType == 'teacher',
                                        onSelected: () => ref
                                            .read(
                                              adminUserFilterProvider.notifier,
                                            )
                                            .setAccountType('teacher'),
                                      ),
                                      const SizedBox(width: AppSpacing.s2),
                                      _FilterChoiceChip(
                                        label: 'Students',
                                        isSelected:
                                            filter.accountType ==
                                            'student_public',
                                        onSelected: () => ref
                                            .read(
                                              adminUserFilterProvider.notifier,
                                            )
                                            .setAccountType('student_public'),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: AppSpacing.s3),

                          Row(
                            crossAxisAlignment: CrossAxisAlignment.center,
                            children: [
                              Text(
                                'Status Filter:  ',
                                style: AppTypography.bodySmall.copyWith(
                                  fontWeight: FontWeight.w600,
                                  color: AppColors.textSecondary,
                                ),
                              ),
                              const SizedBox(width: AppSpacing.s3),
                              Expanded(
                                child: SingleChildScrollView(
                                  scrollDirection: Axis.horizontal,
                                  child: Row(
                                    children: [
                                      _FilterChoiceChip(
                                        label: 'All Statuses',
                                        isSelected: filter.status == null,
                                        onSelected: () => ref
                                            .read(
                                              adminUserFilterProvider.notifier,
                                            )
                                            .setStatus(null),
                                      ),
                                      const SizedBox(width: AppSpacing.s2),
                                      _FilterChoiceChip(
                                        label: 'Active',
                                        isSelected: filter.status == 'active',
                                        onSelected: () => ref
                                            .read(
                                              adminUserFilterProvider.notifier,
                                            )
                                            .setStatus('active'),
                                      ),
                                      const SizedBox(width: AppSpacing.s2),
                                      _FilterChoiceChip(
                                        label: 'Suspended',
                                        isSelected:
                                            filter.status == 'suspended',
                                        onSelected: () => ref
                                            .read(
                                              adminUserFilterProvider.notifier,
                                            )
                                            .setStatus('suspended'),
                                      ),
                                      const SizedBox(width: AppSpacing.s2),
                                      _FilterChoiceChip(
                                        label: 'Pending Approval',
                                        isSelected:
                                            filter.status == 'pending_approval',
                                        onSelected: () => ref
                                            .read(
                                              adminUserFilterProvider.notifier,
                                            )
                                            .setStatus('pending_approval'),
                                      ),
                                      const SizedBox(width: AppSpacing.s2),
                                      _FilterChoiceChip(
                                        label: 'Frozen',
                                        isSelected: filter.status == 'frozen',
                                        onSelected: () => ref
                                            .read(
                                              adminUserFilterProvider.notifier,
                                            )
                                            .setStatus('frozen'),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                              if (isFiltered) ...[
                                const SizedBox(width: AppSpacing.s2),
                                AppTextButton(
                                  label: 'Clear All',
                                  onPressed: () {
                                    _searchCtrl.clear();
                                    ref
                                        .read(adminUserFilterProvider.notifier)
                                        .reset();
                                  },
                                ),
                              ],
                            ],
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: AppSpacing.s4),
                  ],
                ),
              ),
            ],
          );
          final notifier = ref.read(adminUserListProvider.notifier);
          return HideOnScrollHeader(
            header: header,
            onNearEnd: notifier.loadMore,
            child: ListView(
              padding: const EdgeInsets.only(bottom: AppSpacing.s8),
              children: [
                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.s6,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            '${users.length} user accounts found',
                            style: AppTypography.bodySmall.copyWith(
                              color: AppColors.textSecondary,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: AppSpacing.s3),

                      if (users.isEmpty)
                        const AppCard(
                          child: Padding(
                            padding: EdgeInsets.symmetric(
                              vertical: AppSpacing.s8,
                            ),
                            child: AppEmptyState(
                              title: 'No Users Found',
                              subtitle:
                                  'No user accounts match the selected filters or search query.',
                              icon: Icons.person_search_outlined,
                            ),
                          ),
                        )
                      else
                        AppCard(
                          padding: EdgeInsets.zero,
                          child: LayoutBuilder(
                            builder: (context, constraints) {
                              final tableWidth = constraints.maxWidth > 800
                                  ? constraints.maxWidth
                                  : 800.0;
                              return SingleChildScrollView(
                                scrollDirection: Axis.horizontal,
                                child: SizedBox(
                                  width: tableWidth,
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.stretch,
                                    children: [
                                      Container(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: AppSpacing.s4,
                                          vertical: AppSpacing.s3,
                                        ),
                                        decoration: const BoxDecoration(
                                          color: AppColors.surfaceSunken,
                                          borderRadius: BorderRadius.only(
                                            topLeft: Radius.circular(
                                              AppRadius.xl,
                                            ),
                                            topRight: Radius.circular(
                                              AppRadius.xl,
                                            ),
                                          ),
                                          border: Border(
                                            bottom: BorderSide(
                                              color: AppColors.borderDefault,
                                            ),
                                          ),
                                        ),
                                        child: Row(
                                          children: [
                                            const SizedBox(
                                              width: 140,
                                              child: _HeaderCell('USER TYPE'),
                                            ),
                                            const Expanded(
                                              flex: 3,
                                              child: _HeaderCell(
                                                'NAME / INSTITUTION',
                                              ),
                                            ),
                                            const Expanded(
                                              flex: 3,
                                              child: _HeaderCell(
                                                'CONTACT / EMAIL',
                                              ),
                                            ),
                                            const SizedBox(
                                              width: 130,
                                              child: _HeaderCell('STATUS'),
                                            ),
                                            const SizedBox(
                                              width: 130,
                                              child: _HeaderCell('JOINED DATE'),
                                            ),
                                            const SizedBox(
                                              width: 80,
                                              child: _HeaderCell('ACTIONS'),
                                            ),
                                          ],
                                        ),
                                      ),

                                      ListView.separated(
                                        shrinkWrap: true,
                                        physics:
                                            const NeverScrollableScrollPhysics(),
                                        itemCount: users.length,
                                        separatorBuilder: (_, _) =>
                                            const Divider(
                                              height: 1,
                                              color: AppColors.borderDefault,
                                            ),
                                        itemBuilder: (context, index) {
                                          final user = users[index];
                                          return _UserTableRow(
                                            user: user,
                                            canManage: access.canManageUsers,
                                            onOpenDetail: () {
                                              context.go(
                                                Routes.adminUserDetail(user.id),
                                              );
                                            },
                                            onStatusChange: (newStatus) {
                                              _promptStatusChange(
                                                context,
                                                user,
                                                newStatus,
                                              );
                                            },
                                          );
                                        },
                                      ),
                                    ],
                                  ),
                                ),
                              );
                            },
                          ),
                        ),
                      _LoadMoreFooter(
                        paging: notifier.paging,
                        onRetry: notifier.loadMore,
                        showEnd: users.isNotEmpty,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Future<void> _promptStatusChange(
    BuildContext context,
    AdminUserDto user,
    String newStatus,
  ) async {}
}

class _UserTableRow extends StatelessWidget {
  const _UserTableRow({
    required this.user,
    required this.canManage,
    required this.onOpenDetail,
    required this.onStatusChange,
  });

  final AdminUserDto user;
  final bool canManage;
  final VoidCallback onOpenDetail;
  final ValueChanged<String> onStatusChange;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onOpenDetail,
      hoverColor: AppColors.surfaceSunken,
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.s4,
          vertical: AppSpacing.s3,
        ),
        child: Row(
          children: [
            SizedBox(
              width: 140,
              child: Align(
                alignment: Alignment.centerLeft,
                child: _UserTypeBadge(user: user),
              ),
            ),

            Expanded(
              flex: 3,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    user.displayName,
                    style: AppTypography.body.copyWith(
                      fontWeight: FontWeight.w600,
                      color: AppColors.textPrimary,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  if (user.publicId.isNotEmpty)
                    Text(
                      user.publicId,
                      style: AppTypography.caption.copyWith(
                        color: AppColors.textSecondary,
                        fontFamily: 'monospace',
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    )
                  else if (user.institutionName != null &&
                      user.fullName != null)
                    Text(
                      user.institutionName!,
                      style: AppTypography.caption.copyWith(
                        color: AppColors.textSecondary,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                ],
              ),
            ),

            Expanded(
              flex: 3,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    user.email.isNotEmpty ? user.email : 'No email',
                    style: AppTypography.bodySmall,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  if (user.phone.isNotEmpty)
                    Text(
                      user.phone,
                      style: AppTypography.caption.copyWith(
                        color: AppColors.textSecondary,
                      ),
                    ),
                ],
              ),
            ),

            SizedBox(
              width: 130,
              child: Align(
                alignment: Alignment.centerLeft,
                child: _UserStatusPill(status: user.status),
              ),
            ),

            SizedBox(
              width: 130,
              child: Text(
                AppDateFormatter.formatDate(user.createdAt),
                style: AppTypography.bodySmall.copyWith(
                  color: AppColors.textSecondary,
                ),
              ),
            ),

            SizedBox(
              width: 80,
              child: PopupMenuButton<String>(
                icon: const Icon(Icons.more_vert_rounded, size: 20),
                tooltip: 'Account Actions',
                onSelected: (action) {
                  if (action == 'detail') {
                    onOpenDetail();
                  } else {
                    onStatusChange(action);
                  }
                },
                itemBuilder: (context) => [
                  const PopupMenuItem(
                    value: 'detail',
                    child: Row(
                      children: [
                        Icon(Icons.visibility_outlined, size: 18),
                        SizedBox(width: AppSpacing.s2),
                        Text('Open Detail'),
                      ],
                    ),
                  ),
                  if (canManage) ...[
                    if (user.status != 'active')
                      const PopupMenuItem(
                        value: 'active',
                        child: Row(
                          children: [
                            Icon(
                              Icons.check_circle_outline,
                              size: 18,
                              color: AppColors.success,
                            ),
                            SizedBox(width: AppSpacing.s2),
                            Text('Activate Account'),
                          ],
                        ),
                      ),
                    if (user.status != 'suspended')
                      const PopupMenuItem(
                        value: 'suspended',
                        child: Row(
                          children: [
                            Icon(
                              Icons.block_outlined,
                              size: 18,
                              color: AppColors.error,
                            ),
                            SizedBox(width: AppSpacing.s2),
                            Text('Suspend Account'),
                          ],
                        ),
                      ),
                    if (user.status != 'deleted')
                      const PopupMenuItem(
                        value: 'deleted',
                        child: Row(
                          children: [
                            Icon(
                              Icons.delete_outline,
                              size: 18,
                              color: AppColors.error,
                            ),
                            SizedBox(width: AppSpacing.s2),
                            Text('Delete Account'),
                          ],
                        ),
                      ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _FilterChoiceChip extends StatelessWidget {
  const _FilterChoiceChip({
    required this.label,
    required this.isSelected,
    required this.onSelected,
  });

  final String label;
  final bool isSelected;
  final VoidCallback onSelected;

  @override
  Widget build(BuildContext context) {
    return FilterChip(
      label: Text(label),
      selected: isSelected,
      onSelected: (_) => onSelected(),
      labelStyle: AppTypography.caption.copyWith(
        color: isSelected ? AppColors.textInverse : AppColors.textSecondary,
        fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
      ),
      backgroundColor: AppColors.surfaceDefault,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppRadius.md),
        side: BorderSide(
          color: isSelected ? AppColors.primary : AppColors.borderDefault,
        ),
      ),
    );
  }
}

class _HeaderCell extends StatelessWidget {
  const _HeaderCell(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: AppTypography.caption.copyWith(
        fontWeight: FontWeight.w700,
        color: AppColors.textSecondary,
        letterSpacing: 0.5,
      ),
    );
  }
}

class _UserTypeBadge extends StatelessWidget {
  const _UserTypeBadge({required this.user});

  final AdminUserDto user;

  @override
  Widget build(BuildContext context) {
    Color bg;
    Color fg;
    String label;
    IconData icon;

    switch (user.accountType.toLowerCase()) {
      case 'institution_rep':
        final isHybrid = user.isHybridInstitution;
        bg = isHybrid ? AppColors.accentSubtle : AppColors.primarySubtle;
        fg = isHybrid ? AppColors.accent : AppColors.primary;
        label = isHybrid ? 'Hybrid' : 'Madrasa';
        icon = isHybrid
            ? Icons.school_outlined
            : Icons.account_balance_outlined;
        break;
      case 'teacher':
        bg = AppColors.infoSubtle;
        fg = AppColors.info;
        label = 'Teacher';
        icon = Icons.person_outline_rounded;
        break;
      case 'student_public':
      default:
        bg = AppColors.surfaceSunken;
        fg = AppColors.textSecondary;
        label = 'Student';
        icon = Icons.groups_outlined;
        break;
    }

    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.s2,
        vertical: 3,
      ),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(AppRadius.pill),
        border: Border.all(color: fg.withValues(alpha: 0.3)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 13, color: fg),
          const SizedBox(width: 4),
          Text(
            label,
            style: AppTypography.caption.copyWith(
              color: fg,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}

class _UserStatusPill extends StatelessWidget {
  const _UserStatusPill({required this.status});

  final String status;

  @override
  Widget build(BuildContext context) {
    Color bg;
    Color fg;
    String label;

    switch (status.toLowerCase()) {
      case 'active':
        bg = AppColors.successSubtle;
        fg = AppColors.success;
        label = 'Active';
        break;
      case 'suspended':
        bg = AppColors.errorSubtle;
        fg = AppColors.error;
        label = 'Suspended';
        break;
      case 'frozen':
        bg = AppColors.errorSubtle;
        fg = AppColors.error;
        label = 'Frozen';
        break;
      case 'pending_approval':
        bg = AppColors.warningSubtle;
        fg = AppColors.warning;
        label = 'Pending';
        break;
      case 'rejected':
        bg = AppColors.errorSubtle;
        fg = AppColors.error;
        label = 'Rejected';
        break;
      default:
        bg = AppColors.surfaceSunken;
        fg = AppColors.textSecondary;
        label = status;
        break;
    }

    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.s2,
        vertical: 3,
      ),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(AppRadius.sm),
      ),
      child: Text(
        label,
        style: AppTypography.caption.copyWith(
          color: fg,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}

class _LoadMoreFooter extends StatelessWidget {
  const _LoadMoreFooter({
    required this.paging,
    required this.onRetry,
    required this.showEnd,
  });

  final ValueNotifier<AdminUserPaging> paging;
  final VoidCallback onRetry;
  final bool showEnd;

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<AdminUserPaging>(
      valueListenable: paging,
      builder: (context, status, _) {
        Widget child;
        if (status.loadingMore) {
          child = const SizedBox(
            width: 22,
            height: 22,
            child: CircularProgressIndicator(strokeWidth: 2),
          );
        } else if (status.failed) {
          child = AppTextButton(
            label: 'Could not load more. Retry',
            onPressed: onRetry,
          );
        } else if (!status.hasMore && showEnd) {
          child = Text(
            'End of list',
            style: AppTypography.caption.copyWith(
              color: AppColors.textSecondary,
            ),
          );
        } else {
          child = const SizedBox.shrink();
        }
        return Padding(
          padding: const EdgeInsets.symmetric(vertical: AppSpacing.s4),
          child: Center(child: child),
        );
      },
    );
  }
}
