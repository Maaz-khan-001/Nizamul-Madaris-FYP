import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/route_guards.dart';
import '../../../../features/auth/presentation/providers/auth_notifier.dart';
import '../../../../providers/platform_providers.dart';
import '../../../../providers/panel_context_provider.dart';
import '../../../../shared/providers/drawer_navigation_state_provider.dart';
import '../../../../shared/widgets/navigation/app_role_drawer.dart';
import '../../../../shared/widgets/ui/ui.dart';
import '../../../../theme/app_theme_tokens.dart';
import '../../../../shared/widgets/ui/nizam_mark.dart';

import '../../data/models/madrasa_profile_dto.dart';
import '../providers/tenant_notifier.dart';
import '../widgets/tenant_institution_avatar.dart';
import 'tenant_dashboard_widgets.dart';

void _closeDrawerIfOpen(BuildContext context) {
  final scaffold = Scaffold.maybeOf(context);
  if (scaffold?.isDrawerOpen ?? false) {
    Navigator.of(context).pop();
  }
}

class TenantDrawer extends ConsumerStatefulWidget {
  const TenantDrawer({super.key});

  @override
  ConsumerState<TenantDrawer> createState() => _TenantDrawerState();
}

class _TenantDrawerState extends ConsumerState<TenantDrawer> {
  static const _sectionKeys = <String>[
    'MAIN NAVIGATION',
    'DISCOVERY & SEARCH',
    'STAFF & JOBS',
    'ACADEMICS',
    'ATTENDANCE',
    'FINANCE & DONATIONS',
    'EXAMINATIONS',
    'FEE MANAGEMENT',
    'PARENT COMMUNICATION',
    'LIBRARY',
    'SUPPORT',
    'SETTINGS',
    'SUBSCRIPTION',
  ];

  late final ScrollController _scrollController;

  @override
  void initState() {
    super.initState();
    _scrollController = ScrollController(
      initialScrollOffset: ref
          .read(tenantDrawerNavigationProvider)
          .scrollOffset,
    )..addListener(_rememberScrollOffset);
  }

  void _rememberScrollOffset() {
    if (!_scrollController.hasClients) return;
    ref
        .read(tenantDrawerNavigationProvider.notifier)
        .rememberScrollOffset(_scrollController.offset);
  }

  @override
  void dispose() {
    _scrollController
      ..removeListener(_rememberScrollOffset)
      ..dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final profileAsync = ref.watch(tenantProfileProvider);
    final navigationState = ref.watch(tenantDrawerNavigationProvider);
    return AppRoleDrawer(
      header: profileAsync.when(
        loading: () => const _DrawerHeaderSkeleton(),
        error: (_, _) => const _DrawerHeaderFallback(),
        data: (profile) => profile == null
            ? const _DrawerHeaderFallback()
            : _DrawerInstitutionHeader(profile: profile),
      ),
      sectionKeys: _sectionKeys,
      navigationState: navigationState,
      scrollController: _scrollController,
      onToggleAll: (expanded) => ref
          .read(tenantDrawerNavigationProvider.notifier)
          .setAllSectionsExpanded(_sectionKeys, expanded),
      onToggleSection: (key, expanded) => ref
          .read(tenantDrawerNavigationProvider.notifier)
          .setSectionExpanded(key, expanded),
      onLogout: () => _logout(context, ref),
      workspaceSwitch: _workspaceSwitch(context),
      sections: _sections(context, ref),
    );
  }

  Widget? _workspaceSwitch(BuildContext context) {
    if (!kIsWeb) return null;
    final auth = ref.watch(authStateProvider).asData?.value;
    if (auth is! Authenticated || auth.user.platformRoles.isEmpty) return null;
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.s4,
        AppSpacing.s3,
        AppSpacing.s4,
        0,
      ),
      child: OutlinedButton.icon(
        onPressed: () {
          _closeDrawerIfOpen(context);
          ref
              .read(workspaceChoiceRequiredProvider.notifier)
              .choose(AppPanelMode.admin);
          context.go(Routes.adminDashboard);
        },
        icon: const Icon(Icons.switch_account_outlined),
        label: const Text('Switch to Admin'),
      ),
    );
  }

  List<Widget> _sections(BuildContext context, WidgetRef ref) {
    final rbac = ref.watch(rbacProvider);
    return [
      _TenantDrawerSection(
        titleEn: 'MAIN NAVIGATION',
        titleUr: 'مرکزی نیویگیشن',
        items: [
          _DrawerItem(
            icon: Icons.home_outlined,
            labelEn: 'Home',
            labelUr: 'گھر',
            path: Routes.tenantDashboard,
          ),
          _DrawerItem(
            icon: Icons.notifications_none_rounded,
            labelEn: 'Notifications',
            labelUr: 'اطلاعات',
            path: Routes.tenantNotifications,
          ),
          if (rbac.canViewTenantProfile)
            _DrawerItem(
              icon: Icons.account_balance_outlined,
              labelEn: 'Profile',
              labelUr: 'پروفائل',
              path: Routes.tenantProfile,
            ),
          _DrawerItem(
            icon: Icons.event_outlined,
            labelEn: 'Events',
            labelUr: 'تقاریب',
            path: Routes.tenantEvents,
          ),
          _DrawerItem(
            icon: Icons.tune_rounded,
            labelEn: 'Notification Preferences',
            labelUr: 'اطلاعات کی ترجیحات',
            path: Routes.tenantNotificationPreferences,
          ),
        ],
      ),
      _TenantDrawerSection(
        titleEn: 'DISCOVERY & SEARCH',
        titleUr: 'تلاش اور دریافت',
        items: [
          _DrawerItem(
            icon: Icons.travel_explore_outlined,
            labelEn: 'Explore Madaris',
            labelUr: 'مدارس تلاش کریں',
            path: Routes.publicExplore,
          ),
          _DrawerItem(
            icon: Icons.bookmark_outline_rounded,
            labelEn: 'Saved Madaris',
            labelUr: 'محفوظ شدہ مدارس',
            path: Routes.publicFavourites,
          ),
        ],
      ),
      _TenantDrawerSection(
        titleEn: 'STAFF & JOBS',
        titleUr: 'عملہ اور ملازمتیں',
        items: [
          if (rbac.canViewStaffAndJobs) ...[
            _DrawerItem(
              icon: Icons.groups_outlined,
              labelEn: 'Teaching Staff',
              labelUr: 'تعلیمی عملہ',
              path: Routes.tenantStaff,
            ),
            _DrawerItem(
              icon: Icons.work_outline_rounded,
              labelEn: 'Job Postings',
              labelUr: 'ملازمتوں کے اشتہارات',
              path: Routes.tenantJobs,
            ),
            _DrawerItem(
              icon: Icons.description_outlined,
              labelEn: 'Applications Received',
              labelUr: 'موصولہ درخواستیں',
              path: Routes.tenantReceivedApplications,
            ),
          ],
        ],
      ),
      _TenantDrawerSection(
        titleEn: 'ACADEMICS',
        titleUr: 'تعلیمی',
        items: [
          _DrawerItem(
            icon: Icons.school_outlined,
            labelEn: 'Results Overview',
            labelUr: 'امتحانی نتائج',
            path: Routes.tenantAcademicsResults,
          ),
          _DrawerItem(
            icon: Icons.edit_note_rounded,
            labelEn: 'Enter Student Marks',
            labelUr: 'نتائج کا اندراج',
            path: Routes.tenantAcademicsResultEntry,
          ),
          _DrawerItem(
            icon: Icons.grade_outlined,
            labelEn: 'Grade Bands',
            labelUr: 'گریڈ بینڈز',
            path: Routes.tenantAcademicsGradeBands,
          ),
          _DrawerItem(
            icon: Icons.menu_book_outlined,
            labelEn: 'Syllabus & Documents',
            labelUr: 'نصاب اور دستاویزات',
            path: Routes.tenantAcademicsSyllabusFiles,
          ),
          _DrawerItem(
            icon: Icons.assignment_outlined,
            labelEn: 'Student Records',
            labelUr: 'طلباء کے ریکارڈ',
            path: Routes.tenantStudents,
          ),
          _DrawerItem(
            icon: Icons.person_add_outlined,
            labelEn: 'Register Student',
            labelUr: 'طالب علم کا اندراج',
            path: Routes.tenantStudentCreate,
          ),
        ],
      ),
      _TenantDrawerSection(
        titleEn: 'ATTENDANCE',
        titleUr: 'حاضری',
        items: [
          _DrawerItem(
            icon: Icons.gps_fixed_outlined,
            labelEn: 'Mark Attendance',
            labelUr: 'حاضری لگائیں',
            path: Routes.tenantAttendanceMarking,
          ),
          _DrawerItem(
            icon: Icons.bar_chart_outlined,
            labelEn: 'Attendance Analytics',
            labelUr: 'حاضری تجزیات',
            path: Routes.tenantAttendanceAnalytics,
          ),
          _DrawerItem(
            icon: Icons.warning_amber_outlined,
            labelEn: 'Low Attendance Alerts',
            labelUr: 'کم حاضری اطلاعات',
            path: Routes.tenantAttendanceLowAttendance,
          ),
          _DrawerItem(
            icon: Icons.edit_calendar_outlined,
            labelEn: 'Attendance Corrections',
            labelUr: 'حاضری تصحیح',
            path: Routes.tenantAttendanceCorrections,
          ),
        ],
      ),
      _TenantDrawerSection(
        titleEn: 'FINANCE & DONATIONS',
        titleUr: 'مالیات اور عطیات',
        items: [
          _DrawerItem(
            icon: Icons.account_balance_wallet_outlined,
            labelEn: 'Finance Overview',
            labelUr: 'مالی جائزہ',
            path: Routes.tenantFinanceDashboard,
          ),
          _DrawerItem(
            icon: Icons.arrow_upward_rounded,
            labelEn: 'Income Records',
            labelUr: 'آمدنی کا ریکارڈ',
            path: Routes.tenantFinanceIncome,
          ),
          _DrawerItem(
            icon: Icons.arrow_downward_rounded,
            labelEn: 'Expense Records',
            labelUr: 'اخراجات کا ریکارڈ',
            path: Routes.tenantFinanceExpense,
          ),
          _DrawerItem(
            icon: Icons.favorite_border_outlined,
            labelEn: 'Donation History',
            labelUr: 'عطیات کی تاریخ',
            path: Routes.tenantFinanceDonors,
          ),
          _DrawerItem(
            icon: Icons.pie_chart_outline_rounded,
            labelEn: 'Budget Management',
            labelUr: 'بجٹ مینجمنٹ',
            path: Routes.tenantFinanceBudgets,
          ),
        ],
      ),
      _TenantDrawerSection(
        titleEn: 'EXAMINATIONS',
        titleUr: 'امتحانات',
        items: [
          _DrawerItem(
            icon: Icons.description_outlined,
            labelEn: 'Exam List',
            labelUr: 'امتحانات کی فہرست',
            path: Routes.tenantExaminations,
          ),
          if (rbac.isOwnerAdmin || rbac.isAcademicManager)
            _DrawerItem(
              icon: Icons.add_circle_outline_rounded,
              labelEn: 'Create New Exam',
              labelUr: 'نیا امتحان بنائیں',
              path: Routes.tenantExamCreate,
            ),
        ],
      ),
      _TenantDrawerSection(
        titleEn: 'FEE MANAGEMENT',
        titleUr: 'فیس مینجمنٹ',
        items: [
          _DrawerItem(
            icon: Icons.credit_card_outlined,
            labelEn: 'Fee Structures',
            labelUr: 'فیس کا ڈھانچہ',
            path: Routes.tenantFeeStructure,
          ),
          _DrawerItem(
            icon: Icons.assignment_turned_in_outlined,
            labelEn: 'Fee Assignment',
            labelUr: 'فیس کی تفویض',
            path: Routes.tenantFeeAssignment,
          ),
          _DrawerItem(
            icon: Icons.payments_outlined,
            labelEn: 'Fee Collection',
            labelUr: 'فیس وصولی',
            path: Routes.tenantFeeCollection,
          ),
          _DrawerItem(
            icon: Icons.local_offer_outlined,
            labelEn: 'Discounts & Waivers',
            labelUr: 'رعایتیں اور معافی',
            path: Routes.tenantFeeDiscounts,
          ),
          _DrawerItem(
            icon: Icons.analytics_outlined,
            labelEn: 'Fee Analytics & Defaulters',
            labelUr: 'فیس تجزیہ اور رپورٹ',
            path: Routes.tenantFeeAnalytics,
          ),
        ],
      ),
      _TenantDrawerSection(
        titleEn: 'PARENT COMMUNICATION',
        titleUr: 'والدین سے رابطہ',
        items: [
          _DrawerItem(
            icon: Icons.contact_phone_outlined,
            labelEn: 'Guardian Contacts',
            labelUr: 'سرپرستوں کے رابطے',
            path: Routes.tenantGuardianContacts,
          ),
          if (rbac.isOwnerAdmin) ...[
            _DrawerItem(
              icon: Icons.mark_email_read_outlined,
              labelEn: 'Communication Settings',
              labelUr: 'مواصلاتی ترتیبات',
              path: Routes.tenantCommSettings,
            ),
            _DrawerItem(
              icon: Icons.history_edu_outlined,
              labelEn: 'Communication Log',
              labelUr: 'مواصلاتی تاریخچہ',
              path: Routes.tenantCommLog,
            ),
          ],
        ],
      ),
      _TenantDrawerSection(
        titleEn: 'LIBRARY',
        titleUr: 'لائبریری',
        items: [
          _DrawerItem(
            icon: Icons.library_books_outlined,
            labelEn: 'Browse Library',
            labelUr: 'لائبریری براؤز کریں',
            path: Routes.tenantLibrary,
          ),
          _DrawerItem(
            icon: Icons.bookmarks_outlined,
            labelEn: 'Saved Library',
            labelUr: 'محفوظ شدہ کتب',
            path: Routes.tenantLibrarySaved,
          ),
          _DrawerItem(
            icon: Icons.cloud_upload_outlined,
            labelEn: 'My Uploads',
            labelUr: 'میری اپ لوڈز',
            path: Routes.tenantLibraryMyUploads,
          ),
        ],
      ),
      _TenantDrawerSection(
        titleEn: 'SUPPORT',
        titleUr: 'مدد',
        items: [
          _DrawerItem(
            icon: Icons.chat_bubble_outline_rounded,
            labelEn: 'Feedback & Complaints',
            labelUr: 'رائے اور شکایات',
            path: Routes.tenantSupportCases,
          ),
          _DrawerItem(
            icon: Icons.help_outline_rounded,
            labelEn: 'Help & FAQ',
            labelUr: 'مدد اور عمومی سوالات',
            path: Routes.tenantHelpFaq,
          ),
        ],
      ),
      _TenantDrawerSection(
        titleEn: 'SETTINGS',
        titleUr: 'ترتیبات',
        items: [
          _DrawerItem(
            icon: Icons.tune_outlined,
            labelEn: 'Notification Preferences',
            labelUr: 'اطلاعات کی ترتیبات',
            path: Routes.tenantNotificationPreferences,
          ),
          if (rbac.isOwnerAdmin)
            _DrawerItem(
              icon: Icons.admin_panel_settings_outlined,
              labelEn: 'Team Access',
              labelUr: 'عملے کی رسائی',
              path: Routes.tenantTeamAccess,
            ),
          _DrawerItem(
            icon: Icons.lock_outline_rounded,
            labelEn: 'Change Password',
            labelUr: 'پاس ورڈ تبدیل کریں',
            path: Routes.tenantChangePassword,
          ),
          _DrawerItem(
            icon: Icons.shield_outlined,
            labelEn: 'Privacy Policy',
            labelUr: 'رازداری کی پالیسی',
            path: Routes.tenantPrivacyPolicy,
          ),
          _DrawerItem(
            icon: Icons.article_outlined,
            labelEn: 'Terms & Conditions',
            labelUr: 'شرائط و ضوابط',
            path: Routes.tenantTerms,
          ),
        ],
      ),
      _TenantDrawerSection(
        titleEn: 'SUBSCRIPTION',
        titleUr: 'سبسکرپشن',
        items: [
          _DrawerItem(
            icon: Icons.credit_card_outlined,
            labelEn: 'Subscription & Billing',
            labelUr: 'سبسکرپشن اور بلنگ',
            path: Routes.tenantSubscription,
          ),
        ],
      ),
    ];
  }

  Future<void> _logout(BuildContext context, WidgetRef ref) async {}
}

class _DrawerItem {
  const _DrawerItem({
    required this.icon,
    required this.labelEn,
    required this.labelUr,
    this.path,
    this.destructive = false,
    this.hidden = false,
  });

  final IconData icon;
  final String labelEn;
  final String labelUr;
  final String? path;
  final bool destructive;

  final bool hidden;
}

class _TenantDrawerSection extends ConsumerWidget {
  const _TenantDrawerSection({
    required this.titleEn,
    required this.titleUr,
    required this.items,
  });

  final String titleEn;
  final String titleUr;
  final List<_DrawerItem> items;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final expanded = ref.watch(
      tenantDrawerNavigationProvider.select(
        (state) => state.isExpanded(titleEn),
      ),
    );
    final visibleItems = items.where((item) => !item.hidden).toList();

    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.s4,
        0,
        AppSpacing.s4,
        AppSpacing.s3,
      ),
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: AppColors.surfaceDefault,
          borderRadius: BorderRadius.circular(AppRadius.lg),
          border: Border.all(
            color: expanded
                ? AppColors.primarySubtleBorder
                : AppColors.borderStrong,
          ),
          boxShadow: const [
            BoxShadow(
              color: Color(0x14161B1A),
              blurRadius: 8,
              offset: Offset(0, 2),
            ),
          ],
        ),
        child: Material(
          color: Colors.transparent,
          borderRadius: BorderRadius.circular(AppRadius.lg),
          clipBehavior: Clip.antiAlias,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              InkWell(
                onTap: () => ref
                    .read(tenantDrawerNavigationProvider.notifier)
                    .setSectionExpanded(titleEn, !expanded),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  curve: Curves.easeInOut,
                  decoration: BoxDecoration(
                    color: AppColors.background,
                    border: Border(
                      left: BorderSide(
                        color: expanded
                            ? AppColors.primary
                            : Colors.transparent,
                        width: 3,
                      ),
                      bottom: BorderSide(
                        color: expanded
                            ? AppColors.borderDefault
                            : Colors.transparent,
                      ),
                    ),
                  ),
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.s4,
                    vertical: AppSpacing.s3,
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      Expanded(
                        child: BilingualLabel(
                          english: titleEn,
                          urdu: titleUr,
                          maxEnglishLines: 1,
                          maxUrduLines: 1,
                          gap: AppSpacing.s2,
                          englishStyle: AppTypography.caption.copyWith(
                            color: expanded
                                ? AppColors.primary
                                : AppColors.textPrimary.withValues(alpha: 0.85),
                            fontWeight: FontWeight.w700,
                            letterSpacing: 0.5,
                          ),
                          urduStyle: AppTypography.urduBody.copyWith(
                            color: expanded
                                ? AppColors.primary
                                : AppColors.textPrimary,
                            fontSize: 15,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                      const SizedBox(width: AppSpacing.s1),
                      AnimatedRotation(
                        turns: expanded ? 0.25 : 0,
                        duration: const Duration(milliseconds: 200),
                        child: Icon(
                          Icons.chevron_right_rounded,
                          size: 20,
                          color: expanded
                              ? AppColors.primary
                              : AppColors.textPrimary.withValues(alpha: 0.55),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              AnimatedCrossFade(
                firstChild: const SizedBox.shrink(),
                secondChild: ColoredBox(
                  color: AppColors.primarySubtle.withValues(alpha: 0.35),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      for (var i = 0; i < visibleItems.length; i++) ...[
                        _TenantDrawerMenuTile(item: visibleItems[i]),
                        if (i < visibleItems.length - 1)
                          const Divider(
                            height: 1,
                            indent: AppSpacing.s4,
                            endIndent: AppSpacing.s4,
                            color: AppColors.borderDefault,
                          ),
                      ],
                    ],
                  ),
                ),
                crossFadeState: expanded
                    ? CrossFadeState.showSecond
                    : CrossFadeState.showFirst,
                duration: const Duration(milliseconds: 200),
                sizeCurve: Curves.easeInOut,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _TenantDrawerMenuTile extends ConsumerWidget {
  const _TenantDrawerMenuTile({required this.item});

  final _DrawerItem item;

  static TextStyle get _urduLabelStyle => AppTypography.urduBody.copyWith(
    fontSize: 16,
    fontWeight: FontWeight.w700,
    height: 1.4,
  );

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final location = GoRouterState.of(context).matchedLocation;
    final selected = item.path != null && location.startsWith(item.path!);
    final enabled = item.path != null;
    final labelColor = item.destructive
        ? AppColors.error
        : selected
        ? AppColors.primary
        : (enabled ? AppColors.textPrimary : AppColors.textSecondary);
    final iconColor = item.destructive
        ? AppColors.error
        : (enabled ? AppColors.primary : AppColors.textTertiary);

    return Material(
      color: selected ? AppColors.primarySubtle : Colors.transparent,
      child: InkWell(
        onTap: () {
          if (!enabled) {
            _closeDrawerIfOpen(context);
            AppToast.show(
              context,
              'یہ فیچر جلد دستیاب ہوگا',
              type: ToastType.neutral,
            );
            return;
          }
          _closeDrawerIfOpen(context);
          if (item.path != null) {
            context.go(item.path!);
          }
        },
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.s4,
            vertical: AppSpacing.s4,
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Icon(item.icon, size: 22, color: iconColor),
              const SizedBox(width: AppSpacing.s3),
              Expanded(
                child: BilingualLabel(
                  english: item.labelEn,
                  urdu: item.labelUr,
                  maxEnglishLines: 2,
                  maxUrduLines: 2,
                  gap: AppSpacing.s2,
                  englishStyle: AppTypography.body.copyWith(
                    color: labelColor,
                    fontWeight: FontWeight.w600,
                  ),
                  urduStyle: _urduLabelStyle.copyWith(color: labelColor),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _DrawerInstitutionHeader extends StatelessWidget {
  const _DrawerInstitutionHeader({required this.profile});

  final MadrasaProfileDto profile;

  @override
  Widget build(BuildContext context) {
    final urduName = TenantInstitutionTitle.resolveUrduInstitutionName(profile);

    return Container(
      color: AppColors.surfaceDefault,
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.s4,
        AppSpacing.s4,
        AppSpacing.s4,
        AppSpacing.s4,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              TenantInstitutionAvatar(profile: profile, size: 52),
              const SizedBox(width: AppSpacing.s3),
              Expanded(
                child: BilingualLabel(
                  english: profile.publicName,
                  urdu: urduName,
                  maxEnglishLines: 2,
                  maxUrduLines: 2,
                  gap: AppSpacing.s2,
                  englishStyle: AppTypography.h5,
                  urduStyle: AppTypography.urduHeading.copyWith(
                    color: AppColors.primary,
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _DrawerHeaderSkeleton extends StatelessWidget {
  const _DrawerHeaderSkeleton();

  @override
  Widget build(BuildContext context) {
    return Container(
      color: AppColors.surfaceDefault,
      padding: const EdgeInsets.all(AppSpacing.s4),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              const AppSkeleton(width: 52, height: 52),
              const SizedBox(width: AppSpacing.s3),
              const Expanded(
                child: AppSkeleton(width: double.infinity, height: 20),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.s5),
          const AppSkeleton(width: double.infinity, height: 40),
        ],
      ),
    );
  }
}

class _DrawerHeaderFallback extends StatelessWidget {
  const _DrawerHeaderFallback();

  @override
  Widget build(BuildContext context) {
    return Container(
      color: AppColors.surfaceDefault,
      padding: const EdgeInsets.all(AppSpacing.s4),
      child: Row(
        children: [
          const NizamMark(size: 52),
          const SizedBox(width: AppSpacing.s3),
          Expanded(
            child: Text(
              'Your Institution',
              style: AppTypography.h5,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }
}
