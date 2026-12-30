import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/route_guards.dart';
import '../../../../features/auth/presentation/providers/auth_notifier.dart';
import '../../../../features/notifications_events/presentation/widgets/notification_bell_button.dart';
import '../../../../shared/widgets/ui/ui.dart';
import '../../../../theme/app_theme_tokens.dart';
import '../../../../shared/widgets/ui/nizam_mark.dart';
import '../../../../providers/platform_providers.dart';
import '../../../../providers/panel_context_provider.dart';
import 'admin_access.dart';

final adminSidebarCollapsedProvider =
    NotifierProvider<AdminSidebarCollapsedNotifier, bool>(
      AdminSidebarCollapsedNotifier.new,
    );

const bool _showAuditLogs = false;
const bool _showReferenceData = false;
const bool _showCredentialVerification = false;

class AdminSidebarCollapsedNotifier extends Notifier<bool> {
  @override
  bool build() => false;

  void toggle() => state = !state;
  void setCollapsed(bool value) => state = value;
}

class AdminShell extends ConsumerWidget {
  const AdminShell({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final rbac = ref.watch(rbacProvider);
    if (rbac.platformRoles.isEmpty) {
      return Scaffold(
        body: Stack(
          children: [
            const Center(child: Text('Platform role required')),
            Offstage(child: child),
          ],
        ),
      );
    }

    final access = AdminAccess(rbac);
    final location = GoRouterState.of(context).matchedLocation;
    final authUser = ref.watch(authStateProvider).asData?.value;
    final user = authUser is Authenticated ? authUser.user : null;
    final isSidebarCollapsed = ref.watch(adminSidebarCollapsedProvider);

    return Scaffold(
      backgroundColor: AppColors.surfaceCanvas,
      body: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _AdminSidebar(
            location: location,
            access: access,
            isCollapsed: isSidebarCollapsed,
            onToggleCollapse: () =>
                ref.read(adminSidebarCollapsedProvider.notifier).toggle(),
            onLogout: () {
              final logout = ref.read(authStateProvider.notifier).logout();
              context.go(Routes.login);
              logout.catchError((e) {
                debugPrint('Admin shell logout error: $e');
              });
            },
            onSwitchWorkspace:
                user != null &&
                    (user.isInstitutionRep ||
                        (user.tenantId != null && user.hasTenantStaffAccess) ||
                        user.isTeacher)
                ? () {
                    ref
                        .read(workspaceChoiceRequiredProvider.notifier)
                        .choose(
                          user.isTeacher
                              ? AppPanelMode.teacher
                              : AppPanelMode.tenant,
                        );
                    context.go(homeRouteForUser(user));
                  }
                : null,
            primaryWorkspaceLabel: user?.isTeacher == true
                ? 'Teacher'
                : 'Account',
          ),
          Expanded(
            child: Column(
              children: [
                _AdminTopBar(
                  userName: _displayName(user?.email),
                  roleLabel: access.roleLabel.toUpperCase(),
                  onNotifications: () => context.go(Routes.adminNotifications),
                  onProfile: () => context.go(Routes.adminProfile),
                  onSearch: (query) {
                    final normalized = query.trim();
                    if (normalized.isEmpty) return;
                    final lower = normalized.toLowerCase();
                    String destination;
                    if (lower == 'madrasa' ||
                        lower == 'madaris' ||
                        lower == 'institution' ||
                        lower == 'institutions') {
                      destination =
                          '${Routes.adminUsers}?account_type=madrasa_only';
                    } else if (lower == 'teacher' || lower == 'teachers') {
                      destination = '${Routes.adminUsers}?account_type=teacher';
                    } else if (lower == 'student' || lower == 'students') {
                      destination =
                          '${Routes.adminUsers}?account_type=student_public';
                    } else if (lower.startsWith('sub') || lower == 'billing') {
                      destination = Routes.adminSubscriptions;
                    } else if (lower.startsWith('reg') || lower == 'queue') {
                      destination = Routes.adminRegistrations;
                    } else if (lower.startsWith('cred') || lower == 'degree') {
                      destination = Routes.adminCredentials;
                    } else if (lower.startsWith('audit') || lower == 'logs') {
                      destination = Routes.adminAuditLogs;
                    } else if (lower == 'complaint' ||
                        lower == 'complaints' ||
                        lower.startsWith('feedback') ||
                        lower.startsWith('support')) {
                      destination = Routes.adminSupportCases;
                    } else if (lower.startsWith('rep') ||
                        lower == 'moderation') {
                      destination = Routes.adminContentReports;
                    } else {
                      destination =
                          '${Routes.adminUsers}?q=${Uri.encodeQueryComponent(normalized)}';
                    }

                    if (_canAccessLocation(access, destination)) {
                      context.go(destination);
                    } else {
                      AppToast.show(
                        context,
                        'This area is not available for your admin role.',
                        type: ToastType.neutral,
                      );
                    }
                  },
                ),
                Container(height: 1, color: AppColors.borderDefault),
                Expanded(
                  child: _canAccessLocation(access, location)
                      ? child
                      : const _AdminAccessDenied(),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  String _displayName(String? email) {
    return '';
  }
}

class _AdminSidebar extends StatelessWidget {
  const _AdminSidebar({
    required this.location,
    required this.access,
    required this.isCollapsed,
    required this.onToggleCollapse,
    required this.onLogout,
    this.onSwitchWorkspace,
    required this.primaryWorkspaceLabel,
  });

  final String location;
  final AdminAccess access;
  final bool isCollapsed;
  final VoidCallback onToggleCollapse;
  final VoidCallback onLogout;
  final VoidCallback? onSwitchWorkspace;
  final String primaryWorkspaceLabel;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: isCollapsed
          ? AppDimensions.sidebarCollapsedWeb
          : AppDimensions.sidebarWidthWeb,
      decoration: const BoxDecoration(
        color: AppColors.surfaceDefault,
        border: Border(right: BorderSide(color: AppColors.borderDefault)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: EdgeInsets.symmetric(
              horizontal: isCollapsed ? AppSpacing.s2 : AppSpacing.s4,
              vertical: AppSpacing.s4,
            ),
            child: Row(
              mainAxisAlignment: isCollapsed
                  ? MainAxisAlignment.center
                  : MainAxisAlignment.spaceBetween,
              children: [
                if (!isCollapsed) ...[
                  Expanded(
                    child: Row(
                      children: [
                        const NizamMark(size: 36),
                        const SizedBox(width: AppSpacing.s3),
                        Flexible(
                          child: Text(
                            'Nizam ul Madaris',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: AppTypography.h6.copyWith(
                              color: AppColors.primary,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  Semantics(
                    button: true,
                    label: 'Collapse sidebar',
                    child: ExcludeSemantics(
                      child: IconButton(
                        constraints: const BoxConstraints.tightFor(
                          width: 40,
                          height: 40,
                        ),
                        padding: EdgeInsets.zero,
                        icon: const Icon(
                          Icons.menu_open_rounded,
                          color: AppColors.textSecondary,
                          size: 22,
                        ),
                        tooltip: 'Collapse sidebar',
                        onPressed: onToggleCollapse,
                      ),
                    ),
                  ),
                ] else ...[
                  Semantics(
                    button: true,
                    label: 'Expand sidebar',
                    child: ExcludeSemantics(
                      child: IconButton(
                        constraints: const BoxConstraints.tightFor(
                          width: 40,
                          height: 40,
                        ),
                        padding: EdgeInsets.zero,
                        icon: const Icon(
                          Icons.menu_rounded,
                          color: AppColors.primary,
                          size: 24,
                        ),
                        tooltip: 'Expand sidebar',
                        onPressed: onToggleCollapse,
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),

          const Divider(
            height: 1,
            thickness: 1,
            color: AppColors.borderDefault,
          ),
          const SizedBox(height: AppSpacing.s2),
          Expanded(
            child: ListView(
              padding: EdgeInsets.symmetric(
                horizontal: isCollapsed ? AppSpacing.s2 : AppSpacing.s3,
              ),
              children: [
                if (!isCollapsed) const _SidebarGroupLabel('MAIN NAVIGATION'),
                _SidebarItem(
                  icon: Icons.dashboard_outlined,
                  label: 'Dashboard',
                  urdu: 'ڈیش بورڈ',
                  isCollapsed: isCollapsed,
                  selected: location == Routes.adminDashboard,
                  onTap: () => context.go(Routes.adminDashboard),
                ),
                _SidebarItem(
                  icon: Icons.account_circle_outlined,
                  label: 'My Profile',
                  urdu: 'میرا پروفائل',
                  isCollapsed: isCollapsed,
                  selected: location == Routes.adminProfile,
                  onTap: () => context.go(Routes.adminProfile),
                ),
                if (access.canViewUserAccounts) ...[
                  _SidebarItem(
                    icon: Icons.people_alt_outlined,
                    label: 'User Accounts',
                    urdu: 'صارف اکاؤنٹس',
                    isCollapsed: isCollapsed,
                    selected: location == Routes.adminUsers,
                    onTap: () => context.go(Routes.adminUsers),
                  ),
                  _SidebarItem(
                    icon: Icons.account_balance_outlined,
                    label: 'Institutions',
                    urdu: 'ادارے',
                    isCollapsed: isCollapsed,
                    selected:
                        location.startsWith(Routes.adminUsers) &&
                        location.contains('account_type=madrasa_only'),
                    onTap: () => context.go(
                      '${Routes.adminUsers}?account_type=madrasa_only',
                    ),
                  ),
                  _SidebarItem(
                    icon: Icons.school_outlined,
                    label: 'Teachers',
                    urdu: 'اساتذہ',
                    isCollapsed: isCollapsed,
                    selected:
                        location.startsWith(Routes.adminUsers) &&
                        location.contains('account_type=teacher'),
                    onTap: () =>
                        context.go('${Routes.adminUsers}?account_type=teacher'),
                  ),
                  _SidebarItem(
                    icon: Icons.groups_outlined,
                    label: 'Students',
                    urdu: 'طلبہ',
                    isCollapsed: isCollapsed,
                    selected:
                        location.startsWith(Routes.adminUsers) &&
                        location.contains('account_type=student_public'),
                    onTap: () => context.go(
                      '${Routes.adminUsers}?account_type=student_public',
                    ),
                  ),
                ],
                if (access.canViewSubscriptions)
                  _SidebarItem(
                    icon: Icons.receipt_long_outlined,
                    label: 'Subscriptions',
                    urdu: 'سبسکرپشن',
                    isCollapsed: isCollapsed,
                    selected: location.startsWith(Routes.adminSubscriptions),
                    onTap: () => context.go(Routes.adminSubscriptions),
                  ),
                if (access.canViewAuditLog && _showAuditLogs)
                  _SidebarItem(
                    icon: Icons.history_rounded,
                    label: 'Audit Logs',
                    urdu: 'آڈٹ لاگز',
                    isCollapsed: isCollapsed,
                    selected: location.startsWith(Routes.adminAuditLogs),
                    onTap: () => context.go(Routes.adminAuditLogs),
                  ),
                _SidebarItem(
                  icon: Icons.notifications_none_rounded,
                  label: 'Alert Center',
                  urdu: 'الرٹ سینٹر',
                  isCollapsed: isCollapsed,
                  selected: location.startsWith(Routes.adminNotifications),
                  onTap: () => context.go(Routes.adminNotifications),
                ),
                if (access.isSuperAdmin)
                  _SidebarItem(
                    icon: Icons.campaign_outlined,
                    label: 'Announcements',
                    urdu: 'اعلانات',
                    isCollapsed: isCollapsed,
                    selected: location.startsWith(Routes.adminAnnouncements),
                    onTap: () => context.go(Routes.adminAnnouncements),
                  ),
                if (access.canManageReferenceData) ...[
                  const SizedBox(height: AppSpacing.s3),
                  if (!isCollapsed) const _SidebarGroupLabel('PLATFORM'),
                  if (access.canManageReferenceData && _showReferenceData)
                    _SidebarItem(
                      icon: Icons.tune_rounded,
                      label: 'Reference Data',
                      urdu: 'ریفرنس ڈیٹا',
                      isCollapsed: isCollapsed,
                      selected: location.startsWith(Routes.adminReferenceData),
                      onTap: () => context.go(Routes.adminReferenceData),
                    ),
                ],
                if (access.canViewRegistrations ||
                    access.canViewCredentialQueue ||
                    access.canViewContentModeration ||
                    access.canViewComplaintsQueue) ...[
                  const SizedBox(height: AppSpacing.s3),
                  if (!isCollapsed) const _SidebarGroupLabel('MODERATION'),
                  if (access.canViewRegistrations)
                    _SidebarItem(
                      icon: Icons.fact_check_outlined,
                      label: 'Registration Queue',
                      urdu: 'رجسٹریشن قطار',
                      isCollapsed: isCollapsed,
                      selected: location.startsWith(Routes.adminRegistrations),
                      onTap: () => context.go(Routes.adminRegistrations),
                    ),
                  if (access.canViewCredentialQueue &&
                      _showCredentialVerification)
                    _SidebarItem(
                      icon: Icons.verified_user_outlined,
                      label: 'Credential Verification',
                      urdu: 'اسناد کی تصدیق',
                      isCollapsed: isCollapsed,
                      selected: location.startsWith(Routes.adminCredentials),
                      onTap: () => context.go(Routes.adminCredentials),
                    ),
                  if (access.canViewContentModeration)
                    _SidebarItem(
                      icon: Icons.flag_outlined,
                      label: 'Content Reports',
                      urdu: 'مواد رپورٹس',
                      isCollapsed: isCollapsed,
                      selected: location.startsWith(Routes.adminContentReports),
                      onTap: () => context.go(Routes.adminContentReports),
                    ),
                  if (access.canViewComplaintsQueue)
                    _SidebarItem(
                      icon: Icons.support_agent_outlined,
                      label: 'Complaints & Feedback',
                      urdu: 'شکایات اور رائے',
                      isCollapsed: isCollapsed,
                      selected: location.startsWith(Routes.adminSupportCases),
                      onTap: () => context.go(Routes.adminSupportCases),
                    ),
                ],
              ],
            ),
          ),
          const Divider(height: 1, color: AppColors.borderDefault),
          if (onSwitchWorkspace != null)
            _SidebarItem(
              icon: Icons.switch_account_outlined,
              label: 'Switch to $primaryWorkspaceLabel',
              urdu: 'اکاؤنٹ تبدیل کریں',
              isCollapsed: isCollapsed,
              onTap: onSwitchWorkspace,
            ),
          _SidebarItem(
            icon: Icons.logout_rounded,
            label: 'Logout',
            urdu: 'لاگ آؤٹ',
            isCollapsed: isCollapsed,
            destructive: true,
            onTap: onLogout,
          ),
          const SizedBox(height: AppSpacing.s3),
        ],
      ),
    );
  }
}

class _SidebarGroupLabel extends StatelessWidget {
  const _SidebarGroupLabel(this.label);

  final String label;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.s3,
        AppSpacing.s2,
        AppSpacing.s3,
        AppSpacing.s2,
      ),
      child: Text(
        label,
        style: AppTypography.caption.copyWith(
          color: AppColors.textTertiary,
          fontWeight: FontWeight.w700,
          letterSpacing: 0.6,
        ),
      ),
    );
  }
}

class _SidebarItem extends StatelessWidget {
  const _SidebarItem({
    required this.icon,
    required this.label,
    required this.urdu,
    this.selected = false,
    this.destructive = false,
    this.isCollapsed = false,
    this.onTap,
  });

  final IconData icon;
  final String label;
  final String urdu;
  final bool selected;
  final bool destructive;
  final bool isCollapsed;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final fg = destructive
        ? AppColors.error
        : selected
        ? AppColors.primary
        : AppColors.textPrimary;

    final itemWidget = Material(
      color: selected ? AppColors.surfaceSunken : Colors.transparent,
      borderRadius: BorderRadius.circular(AppRadius.lg),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppRadius.lg),
        child: Padding(
          padding: EdgeInsets.symmetric(
            horizontal: isCollapsed ? AppSpacing.s2 : AppSpacing.s3,
            vertical: AppSpacing.s3,
          ),
          child: Row(
            mainAxisAlignment: isCollapsed
                ? MainAxisAlignment.center
                : MainAxisAlignment.start,
            children: [
              Icon(icon, size: 20, color: fg),
              if (!isCollapsed) ...[
                const SizedBox(width: AppSpacing.s3),
                Expanded(
                  child: BilingualLabel(
                    english: label,
                    urdu: urdu,
                    maxEnglishLines: 2,
                    maxUrduLines: 2,
                    gap: AppSpacing.s2,
                    englishStyle: AppTypography.bodySmall.copyWith(
                      color: fg,
                      fontWeight: selected ? FontWeight.w700 : FontWeight.w600,
                    ),
                    urduStyle: AppTypography.adminUrdu(AppTypography.caption)
                        .copyWith(
                          color: fg,
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                          height: 1.2,
                        ),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );

    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.s1),
      child: isCollapsed
          ? Tooltip(
              message: '$label\n$urdu',
              waitDuration: const Duration(milliseconds: 250),
              child: itemWidget,
            )
          : itemWidget,
    );
  }
}

class _AdminTopBar extends StatefulWidget {
  const _AdminTopBar({
    required this.userName,
    required this.roleLabel,
    required this.onNotifications,
    required this.onProfile,
    required this.onSearch,
  });

  final String userName;
  final String roleLabel;
  final VoidCallback onNotifications;
  final VoidCallback onProfile;
  final ValueChanged<String> onSearch;

  @override
  State<_AdminTopBar> createState() => _AdminTopBarState();
}

class _AdminTopBarState extends State<_AdminTopBar> {
  final _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _triggerSearch() {
    final query = _searchController.text.trim();
    if (query.isNotEmpty) {
      widget.onSearch(query);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      height: AppDimensions.topBarHeightWeb,
      color: AppColors.surfaceDefault,
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.s4),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final showSearch = constraints.maxWidth >= 360;
          final showProfileDetails = constraints.maxWidth >= 620;
          return Row(
            children: [
              if (showSearch)
                Expanded(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 540),
                    child: TextField(
                      controller: _searchController,
                      onSubmitted: (_) => _triggerSearch(),
                      textInputAction: TextInputAction.search,
                      decoration: InputDecoration(
                        hintText:
                            'Search by user, institution, teacher, student, ID, or query...',
                        hintStyle: AppTypography.bodySmall.copyWith(
                          color: AppColors.textTertiary,
                        ),
                        filled: true,
                        fillColor: AppColors.surfaceSunken,
                        prefixIcon: IconButton(
                          icon: const Icon(
                            Icons.search_rounded,
                            color: AppColors.primary,
                            size: 20,
                          ),
                          tooltip: 'Search',
                          onPressed: _triggerSearch,
                        ),
                        suffixIcon: _searchController.text.isNotEmpty
                            ? IconButton(
                                icon: const Icon(
                                  Icons.close_rounded,
                                  color: AppColors.textTertiary,
                                  size: 18,
                                ),
                                onPressed: () {
                                  _searchController.clear();
                                  setState(() {});
                                },
                              )
                            : null,
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: AppSpacing.s3,
                          vertical: AppSpacing.s3,
                        ),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(AppRadius.lg),
                          borderSide: const BorderSide(
                            color: AppColors.borderDefault,
                          ),
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(AppRadius.lg),
                          borderSide: const BorderSide(
                            color: AppColors.borderDefault,
                          ),
                        ),
                      ),
                      onChanged: (_) => setState(() {}),
                    ),
                  ),
                ),
              if (showSearch) const SizedBox(width: AppSpacing.s4),
              NotificationBellButton(
                route: Routes.adminNotifications,
                onPressed: widget.onNotifications,
              ),
              const SizedBox(width: AppSpacing.s2),
              InkWell(
                onTap: widget.onProfile,
                borderRadius: BorderRadius.circular(AppRadius.lg),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.s2,
                    vertical: AppSpacing.s1,
                  ),
                  child: Row(
                    children: [
                      if (showProfileDetails) ...[
                        Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            Text(widget.userName, style: AppTypography.h6),
                            Text(
                              widget.roleLabel,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: AppTypography.caption.copyWith(
                                color: AppColors.textTertiary,
                                letterSpacing: 0.4,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(width: AppSpacing.s3),
                      ],
                      Stack(
                        children: [
                          CircleAvatar(
                            radius: 18,
                            backgroundColor: AppColors.primarySubtle,
                            child: Text(
                              widget.userName.isNotEmpty
                                  ? widget.userName[0].toUpperCase()
                                  : 'A',
                              style: AppTypography.bodySmall.copyWith(
                                color: AppColors.primary,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                          Positioned(
                            right: 0,
                            bottom: 0,
                            child: Container(
                              width: 10,
                              height: 10,
                              decoration: BoxDecoration(
                                color: AppColors.success,
                                shape: BoxShape.circle,
                                border: Border.all(
                                  color: AppColors.surfaceDefault,
                                  width: 2,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

bool _canAccessLocation(AdminAccess access, String location) {
  return false;
}

class _AdminAccessDenied extends StatelessWidget {
  const _AdminAccessDenied();

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: AppColors.surfaceCanvas,
    body: const AppErrorState(
      title: 'Access not granted',
      subtitle:
          'Your platform administrator has not assigned access to this area.',
    ),
  );
}
