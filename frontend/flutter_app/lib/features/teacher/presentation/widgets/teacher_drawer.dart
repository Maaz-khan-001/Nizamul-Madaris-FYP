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
import '../../data/models/teacher_dto.dart';
import '../providers/teacher_providers.dart';
import 'teacher_avatar.dart';

void _closeDrawerIfOpen(BuildContext context) {
  final scaffold = Scaffold.maybeOf(context);
  if (scaffold?.isDrawerOpen ?? false) {
    scaffold?.closeDrawer();
  }
}

class TeacherDrawer extends ConsumerStatefulWidget {
  const TeacherDrawer({super.key});

  @override
  ConsumerState<TeacherDrawer> createState() => _TeacherDrawerState();
}

class _TeacherDrawerState extends ConsumerState<TeacherDrawer> {
  static const _sectionKeys = <String>[
    'MAIN NAVIGATION',
    'TENANT WORKSPACE',
    'JOBS & APPLICATIONS',
    'DISCOVERY & SEARCH',
    'LIBRARY',
    'ACCOUNT ACCESS',
    'SUPPORT',
    'SETTINGS',
  ];

  late final ScrollController _scrollController;

  @override
  void initState() {
    super.initState();
    _scrollController = ScrollController(
      initialScrollOffset: ref
          .read(teacherDrawerNavigationProvider)
          .scrollOffset,
    )..addListener(_rememberScrollOffset);
  }

  void _rememberScrollOffset() {
    if (!_scrollController.hasClients) return;
    ref
        .read(teacherDrawerNavigationProvider.notifier)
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
    final profileAsync = ref.watch(teacherProfileProvider);
    final navigationState = ref.watch(teacherDrawerNavigationProvider);
    return AppRoleDrawer(
      header: profileAsync.when(
        loading: () => const _DrawerHeaderSkeleton(),
        error: (_, _) => const _DrawerHeaderFallback(),
        data: (profile) => _DrawerTeacherHeader(profile: profile),
      ),
      sectionKeys: _sectionKeys,
      navigationState: navigationState,
      scrollController: _scrollController,
      onToggleAll: (expanded) => ref
          .read(teacherDrawerNavigationProvider.notifier)
          .setAllSectionsExpanded(_sectionKeys, expanded),
      onToggleSection: (key, expanded) => ref
          .read(teacherDrawerNavigationProvider.notifier)
          .setSectionExpanded(key, expanded),
      onLogout: () => _logout(context, ref),
      workspaceSwitch: _adminWorkspaceSwitch(context, ref),
      sections: _sections(context, ref),
    );
  }

  Widget? _adminWorkspaceSwitch(BuildContext context, WidgetRef ref) {
    if (!kIsWeb) return null;
    final user = ref.watch(authStateProvider).asData?.value;
    if (user is! Authenticated || user.user.platformRoles.isEmpty) return null;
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
      _TeacherDrawerSection(
        titleEn: 'TENANT WORKSPACE',
        titleUr: 'ادارے کا کام',
        items: [
          if (rbac.canMarkAttendance)
            _DrawerItem(
              icon: Icons.gps_fixed_outlined,
              labelEn: 'Mark Attendance',
              labelUr: 'حاضری لگائیں',
              path: Routes.teacherAttendanceWork,
            ),
          if (rbac.canEnterResults)
            _DrawerItem(
              icon: Icons.edit_note_rounded,
              labelEn: 'Enter Results',
              labelUr: 'نتائج کا اندراج',
              path: Routes.teacherResultsWork,
            ),
          if (rbac.canCollectFees)
            _DrawerItem(
              icon: Icons.payments_outlined,
              labelEn: 'Fee Collection',
              labelUr: 'فیس وصولی',
              path: Routes.teacherFeeCollectionWork,
            ),
        ],
      ),
      _TeacherDrawerSection(
        titleEn: 'MAIN NAVIGATION',
        titleUr: 'مرکزی رہنمائی',

        items: [
          _DrawerItem(
            icon: Icons.home_outlined,
            labelEn: 'Home',
            labelUr: 'ہوم',
            path: Routes.teacherDashboard,
          ),
          _DrawerItem(
            icon: Icons.notifications_none_rounded,
            labelEn: 'Notifications',
            labelUr: 'اطلاعات',
            path: Routes.teacherNotifications,
          ),
          _DrawerItem(
            icon: Icons.person_outline_rounded,
            labelEn: 'My Profile',
            labelUr: 'میرا پروفائل',
            path: Routes.teacherProfile,
          ),
          _DrawerItem(
            icon: Icons.verified_outlined,
            labelEn: 'Credentials & Verification',
            labelUr: 'اسناد و تصدیق',
            path: Routes.teacherCredentials,
          ),
        ],
      ),
      _TeacherDrawerSection(
        titleEn: 'JOBS & APPLICATIONS',
        titleUr: 'ملازمت اور درخواستیں',

        items: [
          _DrawerItem(
            icon: Icons.work_outline_rounded,
            labelEn: 'Browse Jobs',
            labelUr: 'ملازمتیں تلاش کریں',
            path: Routes.teacherJobs,
          ),
          _DrawerItem(
            icon: Icons.assignment_outlined,
            labelEn: 'My Applications',
            labelUr: 'میری درخواستیں',
            path: Routes.teacherApplications,
          ),
        ],
      ),
      _TeacherDrawerSection(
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
      _TeacherDrawerSection(
        titleEn: 'LIBRARY',
        titleUr: 'لائبریری',
        items: [
          _DrawerItem(
            icon: Icons.library_books_outlined,
            labelEn: 'Browse Library',
            labelUr: 'لائبریری براؤز کریں',
            path: Routes.teacherLibrary,
          ),
          _DrawerItem(
            icon: Icons.bookmarks_outlined,
            labelEn: 'Saved Library',
            labelUr: 'محفوظ شدہ کتب',
            path: Routes.teacherLibrarySaved,
          ),
          _DrawerItem(
            icon: Icons.cloud_upload_outlined,
            labelEn: 'My Uploads',
            labelUr: 'میری اپ لوڈز',
            path: Routes.teacherLibraryMyUploads,
          ),
        ],
      ),
      _TeacherDrawerSection(
        titleEn: 'ACCOUNT ACCESS',
        titleUr: 'اکاؤنٹ رسائی',
        items: [],
      ),
      _TeacherDrawerSection(
        titleEn: 'SUPPORT',
        titleUr: 'مدد',
        items: [
          _DrawerItem(
            icon: Icons.chat_bubble_outline_rounded,
            labelEn: 'Feedback & Complaints',
            labelUr: 'رائے اور شکایات',
            path: Routes.teacherSupportCases,
          ),
          _DrawerItem(
            icon: Icons.help_outline_rounded,
            labelEn: 'Help & FAQ',
            labelUr: 'مدد اور عمومی سوالات',
            path: Routes.teacherHelpFaq,
          ),
        ],
      ),
      _TeacherDrawerSection(
        titleEn: 'SETTINGS',
        titleUr: 'ترتیبات',
        items: [
          _DrawerItem(
            icon: Icons.manage_accounts_outlined,
            labelEn: 'Account Settings',
            labelUr: 'اکاؤنٹ کی ترتیبات',
            path: Routes.teacherSettings,
          ),
          _DrawerItem(
            icon: Icons.tune_outlined,
            labelEn: 'Notification Preferences',
            labelUr: 'اطلاعات کی ترتیبات',
            path: Routes.teacherNotificationPreferences,
          ),
          _DrawerItem(
            icon: Icons.lock_outline_rounded,
            labelEn: 'Change Password',
            labelUr: 'پاس ورڈ تبدیل کریں',
            path: Routes.teacherChangePassword,
          ),
          _DrawerItem(
            icon: Icons.shield_outlined,
            labelEn: 'Privacy Policy',
            labelUr: 'پرائیویسی پالیسی',
            path: Routes.teacherPrivacyPolicy,
          ),
          _DrawerItem(
            icon: Icons.article_outlined,
            labelEn: 'Terms & Conditions',
            labelUr: 'شرائط و ضوابط',
            path: Routes.teacherTerms,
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
  }) : destructive = false;

  final IconData icon;
  final String labelEn;
  final String labelUr;
  final String? path;
  final bool destructive;
}

class _TeacherDrawerSection extends ConsumerWidget {
  const _TeacherDrawerSection({
    required this.titleEn,
    required this.titleUr,
    required this.items,
  });

  final String titleEn;
  final String titleUr;
  final List<_DrawerItem> items;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final activeLocation = GoRouterState.of(context).matchedLocation;
    final expanded = ref.watch(
      teacherDrawerNavigationProvider.select(
        (state) => state.isExpanded(titleEn),
      ),
    );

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
                    .read(teacherDrawerNavigationProvider.notifier)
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
                        width: 4,
                      ),
                    ),
                  ),
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.s4,
                    vertical: AppSpacing.s3,
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: BilingualLabel(
                          english: titleEn,
                          urdu: titleUr,
                          maxEnglishLines: 1,
                          maxUrduLines: 1,
                          gap: AppSpacing.s2,
                          englishStyle: AppTypography.buttonText.copyWith(
                            color: AppColors.textPrimary,
                            fontSize: 13,
                            fontWeight: FontWeight.w700,
                            letterSpacing: 0.5,
                          ),
                          urduStyle: AppTypography.urduHeading.copyWith(
                            color: AppColors.primary,
                            fontSize: 15,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                      AnimatedRotation(
                        turns: expanded ? 0.5 : 0.0,
                        duration: const Duration(milliseconds: 200),
                        child: const Icon(
                          Icons.keyboard_arrow_down_rounded,
                          color: AppColors.textSecondary,
                          size: 22,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              AnimatedCrossFade(
                firstChild: const SizedBox(width: double.infinity, height: 0),
                secondChild: Column(
                  children: items.map((item) {
                    final isSelected =
                        item.path != null &&
                        activeLocation.startsWith(item.path!);
                    return _DrawerTile(item: item, selected: isSelected);
                  }).toList(),
                ),
                crossFadeState: expanded
                    ? CrossFadeState.showSecond
                    : CrossFadeState.showFirst,
                duration: const Duration(milliseconds: 200),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _DrawerTile extends StatelessWidget {
  const _DrawerTile({required this.item, required this.selected});

  final _DrawerItem item;
  final bool selected;

  static const TextStyle _urduLabelStyle = TextStyle(
    fontFamily: 'JameelNoori',
    fontSize: 15,
    height: 1.2,
  );

  @override
  Widget build(BuildContext context) {
    final labelColor = item.destructive
        ? AppColors.error
        : selected
        ? AppColors.primary
        : AppColors.textPrimary;
    final iconColor = item.destructive ? AppColors.error : AppColors.primary;

    return Material(
      color: selected ? AppColors.primarySubtle : Colors.transparent,
      child: InkWell(
        onTap: () {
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
                  urduStyle: _urduLabelStyle.copyWith(
                    color: labelColor,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _DrawerTeacherHeader extends StatelessWidget {
  const _DrawerTeacherHeader({required this.profile});

  final TeacherProfileDto? profile;

  @override
  Widget build(BuildContext context) {
    final displayName = profile?.fullName.isNotEmpty ?? false
        ? profile!.fullName
        : 'Teacher Account';
    final displayNameUrdu = profile?.fullNameUr.trim() ?? '';

    return Container(
      color: AppColors.surfaceDefault,
      padding: const EdgeInsets.all(AppSpacing.s4),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              TeacherAvatar(profile: profile, size: 52),
              const SizedBox(width: AppSpacing.s3),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    BilingualLabel(
                      english: displayName,
                      urdu: displayNameUrdu,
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
                    const SizedBox(height: AppSpacing.s1),
                    Text(
                      profile?.maslakName ?? 'Teacher / استاد',
                      style: AppTypography.caption.copyWith(
                        color: AppColors.textSecondary,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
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
          Container(
            width: 52,
            height: 52,
            decoration: const BoxDecoration(
              shape: BoxShape.circle,
              color: AppColors.primarySubtle,
            ),
            child: const Icon(Icons.person_rounded, color: AppColors.primary),
          ),
          const SizedBox(width: AppSpacing.s3),
          Expanded(
            child: Text(
              'Teacher Profile / استاد',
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
