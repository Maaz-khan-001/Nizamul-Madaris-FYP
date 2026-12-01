import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/route_guards.dart';
import '../../../../core/utils/date_formatter.dart';
import '../../../../features/auth/presentation/providers/auth_notifier.dart';
import '../../../../features/teacher/presentation/widgets/teacher_drawer.dart';
import '../../../../features/tenant/presentation/widgets/tenant_drawer.dart';
import '../../../../features/tenant/presentation/widgets/tenant_chrome.dart';
import '../../../../features/tenant/presentation/widgets/tenant_subpage_header.dart';
import '../../../../theme/app_theme_tokens.dart';
import '../../data/models/discovery_dto.dart';
import '../providers/discovery_providers.dart';
import '../discovery_feedback.dart';

enum _FavouriteFilter { all, activeOnly, inactiveOnly }

class FavouritesScreen extends ConsumerStatefulWidget {
  const FavouritesScreen({super.key, this.inStudentShell = false});

  final bool inStudentShell;

  @override
  ConsumerState<FavouritesScreen> createState() => _FavouritesScreenState();
}

class _FavouritesScreenState extends ConsumerState<FavouritesScreen> {
  final _searchController = TextEditingController();
  _FavouriteFilter _activeFilter = _FavouriteFilter.all;
  String _searchQuery = '';

  String get _exploreRoute =>
      widget.inStudentShell ? Routes.studentExplore : Routes.publicExplore;

  @override
  void initState() {
    super.initState();
    _searchController.addListener(() {
      setState(() {
        _searchQuery = _searchController.text.trim().toLowerCase();
      });
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _handleRemoveFavourite(UserFavouriteDto item) async {}

  @override
  Widget build(BuildContext context) {
    final auth = ref.watch(authStateProvider).asData?.value;
    final isAuthenticated = auth is Authenticated;
    final isTenantStaff =
        auth is Authenticated && auth.user.hasTenantStaffAccess;

    final Widget drawerWidget;
    if (auth is Authenticated && auth.user.isTeacher) {
      drawerWidget = const TeacherDrawer();
    } else {
      drawerWidget = const TenantDrawer();
    }

    final favouritesAsync = isAuthenticated
        ? ref.watch(favouritesListProvider)
        : const AsyncData(<UserFavouriteDto>[]);

    return Scaffold(
      backgroundColor: AppColors.background,
      drawer: widget.inStudentShell ? null : drawerWidget,
      bottomNavigationBar: widget.inStudentShell
          ? null
          : _buildBottomNavBar(context, ref),
      appBar: isTenantStaff || widget.inStudentShell
          ? null
          : AppBar(
              backgroundColor: Colors.white,
              elevation: 0,
              leading: Builder(
                builder: (ctx) => IconButton(
                  icon: Icon(
                    Navigator.canPop(context)
                        ? Icons.arrow_back
                        : Icons.menu_rounded,
                    color: AppColors.textPrimary,
                  ),
                  onPressed: () {
                    if (Navigator.canPop(context)) {
                      Navigator.pop(context);
                    } else {
                      Scaffold.of(ctx).openDrawer();
                    }
                  },
                ),
              ),
              title: FittedBox(
                fit: BoxFit.scaleDown,
                alignment: Alignment.centerLeft,
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      'Saved Madaris',
                      style: AppTypography.h5.copyWith(
                        fontWeight: FontWeight.bold,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    const SizedBox(width: AppSpacing.s2),
                    Text(
                      'محفوظ شدہ مدارس',
                      style: AppTypography.caption.copyWith(
                        color: AppColors.primary,
                        fontFamily: AppTypography.fontUrdu,
                        fontWeight: FontWeight.bold,
                        fontSize: 18,
                      ),
                      textDirection: TextDirection.rtl,
                    ),
                  ],
                ),
              ),
              actions: [],
            ),
      body: Column(
        children: [
          if (widget.inStudentShell)
            TenantSubpageHeader(
              fallbackRoute: Routes.studentExplore,
              titleEn: 'Saved Madaris',
              titleUr: 'محفوظ شدہ مدارس',
            )
          else if (isTenantStaff) ...[
            const TenantChrome(),
            TenantSubpageHeader(
              fallbackRoute: Routes.tenantDashboard,
              titleEn: 'Saved Madaris',
              titleUr: 'محفوظ شدہ مدارس',
            ),
          ],
          Expanded(
            child: !isAuthenticated
                ? _buildUnauthenticatedView()
                : favouritesAsync.when(
                    loading: () =>
                        const Center(child: CircularProgressIndicator()),
                    error: (err, _) => _buildErrorView(err),
                    data: (items) => _buildContentView(items),
                  ),
          ),
        ],
      ),
    );
  }

  Widget _buildUnauthenticatedView() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(AppSpacing.s6),
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 80,
              height: 80,
              decoration: const BoxDecoration(
                color: AppColors.primarySubtle,
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.bookmark_outline_rounded,
                size: 40,
                color: AppColors.primary,
              ),
            ),
            const SizedBox(height: AppSpacing.s5),
            Text(
              'Sign In to Access Saved Madaris',
              style: AppTypography.h3.copyWith(
                fontWeight: FontWeight.bold,
                color: AppColors.textPrimary,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: AppSpacing.s2),
            Text(
              'محفوظ شدہ مدارس دیکھنے کے لیے لاگ ان کریں',
              style: AppTypography.bodySmall.copyWith(
                color: AppColors.textSecondary,
                fontFamily: AppTypography.fontUrdu,
                fontSize: 18,
              ),
              textDirection: TextDirection.rtl,
            ),
            const SizedBox(height: AppSpacing.s3),
            Text(
              'Your bookmarked institutions are stored securely with your account so you can easily access them anywhere.',
              style: AppTypography.body.copyWith(
                color: AppColors.textSecondary,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: AppSpacing.s6),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: () => context.push(Routes.login),
                icon: const Icon(Icons.login_rounded),
                label: const Text('Sign In'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: AppSpacing.s4),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(AppRadius.md),
                  ),
                ),
              ),
            ),
            const SizedBox(height: AppSpacing.s3),
            OutlinedButton(
              onPressed: () => context.push(_exploreRoute),
              style: OutlinedButton.styleFrom(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.s6,
                  vertical: AppSpacing.s3,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(AppRadius.md),
                ),
              ),
              child: const Text('Explore Public Directory'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildErrorView(Object error) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.s6),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(
              Icons.error_outline_rounded,
              size: 52,
              color: AppColors.error,
            ),
            const SizedBox(height: AppSpacing.s4),
            Text(
              'Failed to load favourites',
              style: AppTypography.h4.copyWith(
                fontWeight: FontWeight.bold,
                color: AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: AppSpacing.s1),
            Text(
              'محفوظ شدہ مدارس لوڈ کرنے میں دشواری پیش آئی۔',
              style: AppTypography.caption.copyWith(
                color: AppColors.textSecondary,
                fontFamily: AppTypography.fontUrdu,
                fontSize: 18,
              ),
              textDirection: TextDirection.rtl,
            ),
            const SizedBox(height: AppSpacing.s2),
            Text(
              DiscoveryFeedback.load(error, record: 'favourites'),
              style: AppTypography.bodySmall.copyWith(
                color: AppColors.textSecondary,
              ),
              textAlign: TextAlign.center,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
            const SizedBox(height: AppSpacing.s5),
            ElevatedButton.icon(
              onPressed: () =>
                  ref.read(favouritesListProvider.notifier).refresh(),
              icon: const Icon(Icons.refresh_rounded),
              label: const Text('Try Again'),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(AppRadius.md),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildContentView(List<UserFavouriteDto> items) {
    if (items.isEmpty) {
      return _buildEmptyListPlaceholder();
    }

    final filteredItems = items.where((item) {
      final matchesStatus = switch (_activeFilter) {
        _FavouriteFilter.all => true,
        _FavouriteFilter.activeOnly => item.isActive,
        _FavouriteFilter.inactiveOnly => !item.isActive,
      };

      if (!matchesStatus) return false;

      if (_searchQuery.isEmpty) return true;

      final inst = item.institution;
      final name = inst?.publicName.toLowerCase() ?? '';
      final city = inst?.location?.city?.toLowerCase() ?? '';
      final district = inst?.location?.district.toLowerCase() ?? '';
      final maslak = inst?.maslak?.name.toLowerCase() ?? '';

      return name.contains(_searchQuery) ||
          city.contains(_searchQuery) ||
          district.contains(_searchQuery) ||
          maslak.contains(_searchQuery);
    }).toList();

    final activeCount = items.where((i) => i.isActive).length;
    final inactiveCount = items.where((i) => !i.isActive).length;

    return RefreshIndicator(
      onRefresh: () => ref.read(favouritesListProvider.notifier).refresh(),
      color: AppColors.primary,
      child: Column(
        children: [
          Container(
            color: Colors.white,
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.s4,
              AppSpacing.s3,
              AppSpacing.s4,
              AppSpacing.s3,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                TextField(
                  controller: _searchController,
                  decoration: InputDecoration(
                    hintText: 'Search saved madaris by name, city, maslak...',
                    hintStyle: AppTypography.bodySmall.copyWith(
                      color: AppColors.textSecondary,
                    ),
                    prefixIcon: const Icon(
                      Icons.search_rounded,
                      color: AppColors.primary,
                      size: 22,
                    ),
                    suffixIcon: _searchQuery.isNotEmpty
                        ? IconButton(
                            icon: const Icon(
                              Icons.close_rounded,
                              size: 18,
                              color: AppColors.textSecondary,
                            ),
                            onPressed: () {
                              _searchController.clear();
                              setState(() {
                                _searchQuery = '';
                              });
                            },
                          )
                        : null,
                    filled: true,
                    fillColor: AppColors.surfaceCanvas,
                    contentPadding: const EdgeInsets.symmetric(
                      vertical: AppSpacing.s3,
                      horizontal: AppSpacing.s3,
                    ),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(AppRadius.md),
                      borderSide: const BorderSide(
                        color: AppColors.borderDefault,
                      ),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(AppRadius.md),
                      borderSide: const BorderSide(
                        color: AppColors.borderDefault,
                      ),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(AppRadius.md),
                      borderSide: const BorderSide(
                        color: AppColors.primary,
                        width: 1.5,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: AppSpacing.s3),

                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: [
                      _buildFilterChip(
                        label: 'All (${items.length})',
                        filter: _FavouriteFilter.all,
                      ),
                      const SizedBox(width: AppSpacing.s2),
                      _buildFilterChip(
                        label: 'Active ($activeCount)',
                        filter: _FavouriteFilter.activeOnly,
                        color: AppColors.success,
                      ),
                      if (inactiveCount > 0) ...[
                        const SizedBox(width: AppSpacing.s2),
                        _buildFilterChip(
                          label: 'Inactive ($inactiveCount)',
                          filter: _FavouriteFilter.inactiveOnly,
                          color: AppColors.warning,
                        ),
                      ],
                    ],
                  ),
                ),
              ],
            ),
          ),

          const Divider(height: 1, color: AppColors.borderDefault),

          Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.s4,
              vertical: AppSpacing.s2,
            ),
            child: Row(
              children: [
                const Icon(
                  Icons.lock_outline_rounded,
                  size: 13,
                  color: AppColors.textSecondary,
                ),
                const SizedBox(width: 4),
                Expanded(
                  child: Text(
                    'Private list • Showing ${filteredItems.length} of ${items.length}',
                    style: AppTypography.caption.copyWith(
                      color: AppColors.textSecondary,
                      fontSize: 11,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
          ),

          Expanded(
            child: filteredItems.isEmpty
                ? _buildEmptySearchResultPlaceholder()
                : ListView.builder(
                    padding: const EdgeInsets.only(
                      left: AppSpacing.s4,
                      right: AppSpacing.s4,
                      top: AppSpacing.s2,
                      bottom: 100,
                    ),
                    itemCount: filteredItems.length,
                    itemBuilder: (ctx, index) {
                      final item = filteredItems[index];
                      return _FavouriteMadrasaCard(
                        item: item,
                        onTap: () {
                          context.push(
                            widget.inStudentShell
                                ? Routes.studentInstitutionProfile(
                                    item.tenantId,
                                  )
                                : Routes.publicInstitutionProfile(
                                    item.tenantId,
                                  ),
                          );
                        },
                        onRemove: () => _handleRemoveFavourite(item),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }

  Widget _buildFilterChip({
    required String label,
    required _FavouriteFilter filter,
    Color? color,
  }) {
    final isSelected = _activeFilter == filter;

    return ChoiceChip(
      label: Text(label),
      selected: isSelected,
      onSelected: (selected) {
        if (selected) {
          setState(() {
            _activeFilter = filter;
          });
        }
      },
      backgroundColor: AppColors.surfaceCanvas,
      labelStyle: AppTypography.caption.copyWith(
        color: isSelected ? AppColors.textInverse : AppColors.textSecondary,
        fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
      ),
      side: BorderSide(
        color: isSelected ? AppColors.primary : AppColors.borderDefault,
      ),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppRadius.md),
      ),
    );
  }

  Widget _buildEmptyListPlaceholder() {
    return RefreshIndicator(
      onRefresh: () => ref.read(favouritesListProvider.notifier).refresh(),
      child: Center(
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.all(AppSpacing.s6),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                width: 72,
                height: 72,
                decoration: const BoxDecoration(
                  color: AppColors.primarySubtle,
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.bookmark_border_rounded,
                  size: 36,
                  color: AppColors.primary,
                ),
              ),
              const SizedBox(height: AppSpacing.s4),
              Text(
                'No Saved Madaris Yet',
                style: AppTypography.h4.copyWith(
                  fontWeight: FontWeight.bold,
                  color: AppColors.textPrimary,
                ),
              ),
              const SizedBox(height: AppSpacing.s1),
              Text(
                'ابھی تک کوئی محفوظ شدہ مدرسہ نہیں ہے',
                style: AppTypography.caption.copyWith(
                  color: AppColors.textSecondary,
                  fontFamily: AppTypography.fontUrdu,
                  fontSize: 18,
                ),
                textDirection: TextDirection.rtl,
              ),
              const SizedBox(height: AppSpacing.s3),
              Text(
                'Browse institutions in the public directory and tap the bookmark button to save them to your personal favourites.',
                style: AppTypography.body.copyWith(
                  color: AppColors.textSecondary,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: AppSpacing.s6),
              ElevatedButton.icon(
                onPressed: () => context.push(_exploreRoute),
                icon: const Icon(Icons.travel_explore_outlined),
                label: const Text('Explore Directory'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.s6,
                    vertical: AppSpacing.s3,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(AppRadius.md),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildEmptySearchResultPlaceholder() {
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(AppSpacing.s6),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(
              Icons.search_off_rounded,
              size: 48,
              color: AppColors.textTertiary,
            ),
            const SizedBox(height: AppSpacing.s3),
            Text(
              'No Matching Saved Institutions',
              style: AppTypography.h5.copyWith(
                fontWeight: FontWeight.bold,
                color: AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: AppSpacing.s1),
            Text(
              'کوئی مماثل ادارہ نہیں ملا',
              style: AppTypography.caption.copyWith(
                color: AppColors.textSecondary,
                fontFamily: AppTypography.fontUrdu,
                fontSize: 18,
              ),
              textDirection: TextDirection.rtl,
            ),
            const SizedBox(height: AppSpacing.s2),
            Text(
              'Try changing your search terms or active status filter.',
              style: AppTypography.bodySmall.copyWith(
                color: AppColors.textSecondary,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: AppSpacing.s4),
            OutlinedButton(
              onPressed: () {
                _searchController.clear();
                setState(() {
                  _searchQuery = '';
                  _activeFilter = _FavouriteFilter.all;
                });
              },
              child: const Text('Clear Filters'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBottomNavBar(BuildContext context, WidgetRef ref) {
    final auth = ref.watch(authStateProvider).asData?.value;
    final user = auth is Authenticated ? auth.user : null;

    if (user != null && user.isTeacher) {
      const tabs = [
        (
          icon: Icons.dashboard_outlined,
          activeIcon: Icons.dashboard,
          label: 'Home',
          path: Routes.teacherDashboard,
        ),
        (
          icon: Icons.search_outlined,
          activeIcon: Icons.search,
          label: 'Explore',
          path: Routes.publicExplore,
        ),
        (
          icon: Icons.work_outline,
          activeIcon: Icons.work,
          label: 'Jobs',
          path: Routes.teacherJobs,
        ),
        (
          icon: Icons.assignment_outlined,
          activeIcon: Icons.assignment,
          label: 'Applications',
          path: Routes.teacherApplications,
        ),
        (
          icon: Icons.person_outline,
          activeIcon: Icons.person,
          label: 'Profile',
          path: Routes.teacherProfile,
        ),
      ];

      return Container(
        decoration: const BoxDecoration(
          color: AppColors.background,
          boxShadow: [
            BoxShadow(
              color: Color(0x14161B1A),
              blurRadius: 16,
              offset: Offset(0, -4),
            ),
          ],
        ),
        child: BottomNavigationBar(
          currentIndex: 1,
          elevation: 0,
          backgroundColor: AppColors.background,
          type: BottomNavigationBarType.fixed,
          onTap: (i) => context.go(tabs[i].path),
          items: tabs
              .map(
                (t) => BottomNavigationBarItem(
                  icon: Icon(t.icon),
                  activeIcon: Icon(t.activeIcon),
                  label: t.label,
                ),
              )
              .toList(),
        ),
      );
    }

    if (user != null && (user.isInstitutionRep || user.hasTenantStaffAccess)) {
      const tabs = [
        (
          icon: Icons.dashboard_outlined,
          activeIcon: Icons.dashboard,
          label: 'Dashboard',
          path: Routes.tenantDashboard,
        ),
        (
          icon: Icons.school_outlined,
          activeIcon: Icons.school,
          label: 'Students',
          path: Routes.tenantStudents,
        ),
        (
          icon: Icons.badge_outlined,
          activeIcon: Icons.badge,
          label: 'Staff',
          path: Routes.tenantStaff,
        ),
        (
          icon: Icons.work_outline,
          activeIcon: Icons.work,
          label: 'Jobs',
          path: Routes.tenantJobs,
        ),
        (
          icon: Icons.person_outline,
          activeIcon: Icons.person,
          label: 'Profile',
          path: Routes.tenantProfile,
        ),
      ];

      return Container(
        decoration: const BoxDecoration(
          color: AppColors.background,
          boxShadow: [
            BoxShadow(
              color: Color(0x14161B1A),
              blurRadius: 16,
              offset: Offset(0, -4),
            ),
          ],
        ),
        child: BottomNavigationBar(
          currentIndex: 0,
          elevation: 0,
          backgroundColor: AppColors.background,
          type: BottomNavigationBarType.fixed,
          onTap: (i) => context.go(tabs[i].path),
          items: tabs
              .map(
                (t) => BottomNavigationBarItem(
                  icon: Icon(t.icon),
                  activeIcon: Icon(t.activeIcon),
                  label: t.label,
                ),
              )
              .toList(),
        ),
      );
    }

    const publicTabs = [
      (
        icon: Icons.search_outlined,
        activeIcon: Icons.search,
        label: 'Explore',
        path: Routes.publicExplore,
      ),
      (
        icon: Icons.bookmark_border_rounded,
        activeIcon: Icons.bookmark_rounded,
        label: 'Saved',
        path: Routes.publicFavourites,
      ),
      (
        icon: Icons.person_outline_rounded,
        activeIcon: Icons.person_rounded,
        label: 'Account',
        path: Routes.studentDashboard,
      ),
    ];

    return Container(
      decoration: const BoxDecoration(
        color: AppColors.background,
        boxShadow: [
          BoxShadow(
            color: Color(0x14161B1A),
            blurRadius: 16,
            offset: Offset(0, -4),
          ),
        ],
      ),
      child: BottomNavigationBar(
        currentIndex: 1,
        elevation: 0,
        backgroundColor: AppColors.background,
        type: BottomNavigationBarType.fixed,
        onTap: (i) {
          if (i == 2 && auth is! Authenticated) {
            context.go(Routes.login);
          } else {
            context.go(publicTabs[i].path);
          }
        },
        items: publicTabs
            .map(
              (t) => BottomNavigationBarItem(
                icon: Icon(t.icon),
                activeIcon: Icon(t.activeIcon),
                label: t.label,
              ),
            )
            .toList(),
      ),
    );
  }
}

class _FavouriteMadrasaCard extends StatelessWidget {
  const _FavouriteMadrasaCard({
    required this.item,
    required this.onTap,
    required this.onRemove,
  });

  final UserFavouriteDto item;
  final VoidCallback onTap;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    final inst = item.institution;
    final displayName = inst?.publicName.isNotEmpty == true
        ? inst!.publicName
        : 'Madrasa Institution';

    final locationText =
        inst?.location?.displayLocation ??
        inst?.fullAddress ??
        'Location on request';

    final savedDateStr = item.createdAt != null
        ? AppDateFormatter.timeAgo(item.createdAt!)
        : null;

    return Container(
      margin: const EdgeInsets.only(bottom: AppSpacing.s3),
      decoration: BoxDecoration(
        color: AppColors.surfaceDefault,
        borderRadius: BorderRadius.circular(AppRadius.lg),
        border: Border.all(
          color: item.isActive
              ? AppColors.borderDefault
              : AppColors.borderStrong,
        ),
        boxShadow: AppElevation.restingCard,
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(AppRadius.lg),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(AppRadius.lg),
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.s4),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      width: 48,
                      height: 48,
                      decoration: BoxDecoration(
                        color: item.isActive
                            ? AppColors.primarySubtle
                            : AppColors.surfaceCanvas,
                        borderRadius: BorderRadius.circular(AppRadius.md),
                        border: Border.all(
                          color: item.isActive
                              ? AppColors.primarySubtleBorder
                              : AppColors.borderDefault,
                        ),
                      ),
                      clipBehavior: Clip.antiAlias,
                      child: inst?.logoUrl != null && inst!.logoUrl!.isNotEmpty
                          ? Image.network(
                              inst.logoUrl!,
                              fit: BoxFit.cover,
                              errorBuilder: (_, _, _) => Icon(
                                Icons.account_balance_rounded,
                                color: item.isActive
                                    ? AppColors.primary
                                    : AppColors.textSecondary,
                                size: 24,
                              ),
                            )
                          : Icon(
                              Icons.account_balance_rounded,
                              color: item.isActive
                                  ? AppColors.primary
                                  : AppColors.textSecondary,
                              size: 24,
                            ),
                    ),
                    const SizedBox(width: AppSpacing.s3),

                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Expanded(
                                child: Text(
                                  displayName,
                                  style: AppTypography.h4.copyWith(
                                    fontWeight: FontWeight.w700,
                                    color: item.isActive
                                        ? AppColors.textPrimary
                                        : AppColors.textSecondary,
                                  ),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                              const SizedBox(width: AppSpacing.s1),
                              Flexible(
                                fit: FlexFit.loose,
                                child: _buildStatusBadge(item.isActive),
                              ),
                            ],
                          ),
                          if (inst?.descriptionUr != null &&
                              inst!.descriptionUr!.isNotEmpty) ...[
                            const SizedBox(height: 2),
                            Text(
                              inst.descriptionUr!,
                              style: AppTypography.caption.copyWith(
                                color: AppColors.textSecondary,
                                fontFamily: AppTypography.fontUrdu,
                                fontSize: 18,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              textDirection: TextDirection.rtl,
                            ),
                          ],
                        ],
                      ),
                    ),

                    IconButton(
                      icon: const Icon(
                        Icons.favorite_rounded,
                        color: AppColors.error,
                        size: 22,
                      ),
                      tooltip: 'Remove from favourites / پسندیدہ سے ہٹائیں',
                      splashRadius: 20,
                      onPressed: onRemove,
                    ),
                  ],
                ),

                const SizedBox(height: AppSpacing.s3),

                Wrap(
                  spacing: AppSpacing.s2,
                  runSpacing: AppSpacing.s1,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    Wrap(
                      crossAxisAlignment: WrapCrossAlignment.center,
                      spacing: 3,
                      children: [
                        const Icon(
                          Icons.location_on_outlined,
                          size: 14,
                          color: AppColors.textSecondary,
                        ),
                        Text(
                          locationText,
                          style: AppTypography.caption.copyWith(
                            color: AppColors.textSecondary,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),

                    if (inst != null) ...[
                      const Text(
                        '•',
                        style: TextStyle(color: AppColors.textTertiary),
                      ),
                      Text(
                        inst.institutionTypeLabel,
                        style: AppTypography.caption.copyWith(
                          color: AppColors.textSecondary,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],

                    if (inst?.maslak != null) ...[
                      const Text(
                        '•',
                        style: TextStyle(color: AppColors.textTertiary),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 6,
                          vertical: 1,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.surfaceCanvas,
                          borderRadius: BorderRadius.circular(AppRadius.sm),
                          border: Border.all(color: AppColors.borderDefault),
                        ),
                        child: Text(
                          inst!.maslak!.name,
                          style: AppTypography.caption.copyWith(
                            fontSize: 10,
                            color: AppColors.textSecondary,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],

                    if (inst?.identityVerified == true) ...[
                      const Text(
                        '•',
                        style: TextStyle(color: AppColors.textTertiary),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 6,
                          vertical: 1,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.successSubtle,
                          borderRadius: BorderRadius.circular(AppRadius.pill),
                        ),
                        child: Wrap(
                          crossAxisAlignment: WrapCrossAlignment.center,
                          spacing: 2,
                          children: [
                            const Icon(
                              Icons.check_circle_rounded,
                              size: 10,
                              color: AppColors.success,
                            ),
                            Text(
                              'Verified',
                              style: AppTypography.caption.copyWith(
                                color: AppColors.success,
                                fontWeight: FontWeight.bold,
                                fontSize: 9,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ],
                ),

                if (savedDateStr != null) ...[
                  const SizedBox(height: AppSpacing.s2),
                  Wrap(
                    crossAxisAlignment: WrapCrossAlignment.center,
                    spacing: 4,
                    children: [
                      const Icon(
                        Icons.access_time_rounded,
                        size: 12,
                        color: AppColors.textTertiary,
                      ),
                      Text(
                        'Saved $savedDateStr',
                        style: AppTypography.caption.copyWith(
                          color: AppColors.textTertiary,
                          fontSize: 10,
                        ),
                      ),
                    ],
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildStatusBadge(bool isActive) {
    if (isActive) {
      return Container(
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
        decoration: BoxDecoration(
          color: AppColors.successSubtle,
          borderRadius: BorderRadius.circular(AppRadius.pill),
        ),
        child: Text(
          'Active / فعال',
          style: AppTypography.caption.copyWith(
            color: AppColors.success,
            fontWeight: FontWeight.bold,
            fontSize: 9,
          ),
        ),
      );
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      decoration: BoxDecoration(
        color: AppColors.warningSubtle,
        borderRadius: BorderRadius.circular(AppRadius.pill),
        border: Border.all(color: AppColors.warning.withValues(alpha: 0.3)),
      ),
      child: Text(
        'Inactive / غیر فعال',
        style: AppTypography.caption.copyWith(
          color: AppColors.warning,
          fontWeight: FontWeight.bold,
          fontSize: 9,
        ),
      ),
    );
  }
}
