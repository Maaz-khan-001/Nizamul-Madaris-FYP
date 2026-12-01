import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/route_guards.dart';
import '../../../../features/auth/presentation/providers/auth_notifier.dart';
import '../../../../services/auth/auth_models.dart';
import '../../../../providers/panel_context_provider.dart';
import '../../../portfolio/presentation/providers/portfolio_providers.dart';
import '../../../../shared/providers/drawer_navigation_state_provider.dart';
import '../../../../shared/widgets/navigation/app_role_drawer.dart';
import '../../../../shared/widgets/ui/bilingual_label.dart';
import '../../../../theme/app_theme_tokens.dart';
import 'student_avatar.dart';

void _closeDrawerIfOpen(BuildContext context) {
  final scaffold = Scaffold.maybeOf(context);
  if (scaffold?.isDrawerOpen ?? false) {
    scaffold?.closeDrawer();
  }
}

class StudentDrawer extends ConsumerStatefulWidget {
  const StudentDrawer({super.key});

  @override
  ConsumerState<StudentDrawer> createState() => _StudentDrawerState();
}

class _StudentDrawerState extends ConsumerState<StudentDrawer> {
  static const _sectionKeys = <String>[
    'MAIN NAVIGATION',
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
          .read(studentDrawerNavigationProvider)
          .scrollOffset,
    )..addListener(_rememberScrollOffset);
  }

  void _rememberScrollOffset() {
    if (!_scrollController.hasClients) return;
    ref
        .read(studentDrawerNavigationProvider.notifier)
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
    final authAsync = ref.watch(authStateProvider);
    final user = authAsync.asData?.value is Authenticated
        ? (authAsync.asData!.value as Authenticated).user
        : null;
    final navigationState = ref.watch(studentDrawerNavigationProvider);
    return AppRoleDrawer(
      header: _StudentDrawerHeader(user: user),
      sectionKeys: _sectionKeys,
      navigationState: navigationState,
      scrollController: _scrollController,
      onToggleAll: (expanded) => ref
          .read(studentDrawerNavigationProvider.notifier)
          .setAllSectionsExpanded(_sectionKeys, expanded),
      onToggleSection: (key, expanded) => ref
          .read(studentDrawerNavigationProvider.notifier)
          .setSectionExpanded(key, expanded),
      onLogout: () => _logout(context),
      workspaceSwitch: kIsWeb && user?.platformRoles.isNotEmpty == true
          ? Padding(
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
            )
          : null,
      sections: _sections(context),
    );
  }

  List<Widget> _sections(BuildContext context) {
    return [
      _StudentDrawerSection(
        titleEn: 'MAIN NAVIGATION',
        titleUr: 'مرکزی رہنمائی',
        items: [
          _DrawerItem(
            icon: Icons.home_outlined,
            labelEn: 'Home',
            labelUr: 'ہوم',
            path: Routes.studentDashboard,
          ),
          _DrawerItem(
            icon: Icons.notifications_none_rounded,
            labelEn: 'Notifications',
            labelUr: 'اطلاعات',
            path: Routes.studentNotifications,
          ),
          _DrawerItem(
            icon: Icons.event_outlined,
            labelEn: 'Events & Announcements',
            labelUr: 'تقریبات اور اعلانات',
            path: Routes.studentEvents,
          ),
          _DrawerItem(
            icon: Icons.person_pin_rounded,
            labelEn: 'My Portfolio',
            labelUr: 'میرا پورٹفولیو',
            path: Routes.studentPortfolio,
          ),
        ],
      ),
      _StudentDrawerSection(
        titleEn: 'DISCOVERY & SEARCH',
        titleUr: 'تلاش اور دریافت',
        items: [
          _DrawerItem(
            icon: Icons.travel_explore_outlined,
            labelEn: 'Explore Madaris',
            labelUr: 'مدارس تلاش کریں',
            path: Routes.studentExplore,
          ),
          _DrawerItem(
            icon: Icons.bookmark_outline_rounded,
            labelEn: 'Saved Madaris',
            labelUr: 'محفوظ شدہ مدارس',
            path: Routes.studentSavedMadaris,
          ),
        ],
      ),
      _StudentDrawerSection(
        titleEn: 'LIBRARY',
        titleUr: 'لائبریری',
        items: [
          _DrawerItem(
            icon: Icons.library_books_outlined,
            labelEn: 'Browse Library',
            labelUr: 'لائبریری براؤز کریں',
            path: Routes.studentLibrary,
          ),
          _DrawerItem(
            icon: Icons.bookmarks_outlined,
            labelEn: 'Saved Library',
            labelUr: 'محفوظ شدہ کتب',
            path: Routes.studentLibrarySaved,
          ),
          _DrawerItem(
            icon: Icons.cloud_upload_outlined,
            labelEn: 'My Uploads',
            labelUr: 'میری اپ لوڈز',
            path: Routes.studentLibraryMyUploads,
          ),
        ],
      ),
      _StudentDrawerSection(
        titleEn: 'ACCOUNT ACCESS',
        titleUr: 'اکاؤنٹ رسائی',
        items: [],
      ),
      _StudentDrawerSection(
        titleEn: 'SUPPORT',
        titleUr: 'مدد',
        items: [
          _DrawerItem(
            icon: Icons.chat_bubble_outline_rounded,
            labelEn: 'Feedback & Complaints',
            labelUr: 'رائے اور شکایات',
            path: Routes.studentSupportCases,
          ),
          _DrawerItem(
            icon: Icons.help_outline_rounded,
            labelEn: 'Help & FAQ',
            labelUr: 'مدد اور عمومی سوالات',
            path: Routes.studentHelpFaq,
          ),
        ],
      ),
      _StudentDrawerSection(
        titleEn: 'SETTINGS',
        titleUr: 'ترتیبات',
        items: [
          _DrawerItem(
            icon: Icons.manage_accounts_outlined,
            labelEn: 'Account Settings',
            labelUr: 'اکاؤنٹ کی ترتیبات',
            path: Routes.studentSettings,
          ),
          _DrawerItem(
            icon: Icons.lock_outline_rounded,
            labelEn: 'Change Password',
            labelUr: 'پاس ورڈ تبدیل کریں',
            path: Routes.studentChangePassword,
          ),
          _DrawerItem(
            icon: Icons.shield_outlined,
            labelEn: 'Privacy Policy',
            labelUr: 'پرائیویسی پالیسی',
            path: Routes.studentPrivacyPolicy,
          ),
        ],
      ),
    ];
  }

  Future<void> _logout(BuildContext context) async {}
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

class _StudentDrawerSection extends ConsumerWidget {
  const _StudentDrawerSection({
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
      studentDrawerNavigationProvider.select(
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
                    .read(studentDrawerNavigationProvider.notifier)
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
                secondChild: Padding(
                  padding: const EdgeInsets.symmetric(vertical: AppSpacing.s2),
                  child: Column(
                    children: items.map((item) {
                      final isSelected =
                          item.path != null &&
                          activeLocation.startsWith(item.path!);
                      return _DrawerTile(item: item, selected: isSelected);
                    }).toList(),
                  ),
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

    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.s2,
        AppSpacing.s1,
        AppSpacing.s2,
        AppSpacing.s1,
      ),
      child: Material(
        color: selected ? AppColors.primarySubtle : Colors.transparent,
        borderRadius: BorderRadius.circular(AppRadius.md),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          borderRadius: BorderRadius.circular(AppRadius.md),
          onTap: () {
            _closeDrawerIfOpen(context);
            if (item.path != null) {
              context.go(item.path!);
            }
          },
          child: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.s3,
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
      ),
    );
  }
}

class _StudentDrawerHeader extends ConsumerWidget {
  const _StudentDrawerHeader({required this.user});

  final AuthUser? user;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final personalInfo = ref
        .watch(myPortfolioHomeProvider)
        .asData
        ?.value
        .personalInfo;
    final linkedName = personalInfo?.fullName.trim() ?? '';
    final accountName = user?.fullName.trim() ?? '';
    final displayName = linkedName.isNotEmpty
        ? linkedName
        : accountName.isNotEmpty
        ? accountName
        : 'Student Account';
    final linkedUrduName = personalInfo?.fullNameUrdu?.trim() ?? '';
    final accountUrduName = user?.fullNameUrdu.trim() ?? '';
    final displayUrduName = linkedUrduName.isNotEmpty
        ? linkedUrduName
        : accountUrduName;

    return Container(
      color: AppColors.surfaceDefault,
      padding: const EdgeInsets.all(AppSpacing.s4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          StudentAvatar(
            fullName: displayName,
            photoUrl: personalInfo?.photoUrl,
            size: 52,
            iconSize: 28,
          ),
          const SizedBox(width: AppSpacing.s3),
          Expanded(
            child: BilingualLabel(
              english: displayName,
              urdu: displayUrduName,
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
    );
  }
}
