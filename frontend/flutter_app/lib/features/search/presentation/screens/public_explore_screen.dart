import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/route_guards.dart';
import '../../../../features/auth/presentation/providers/auth_notifier.dart';
import '../../../../features/teacher/presentation/widgets/teacher_drawer.dart';
import '../../../../features/tenant/presentation/widgets/tenant_drawer.dart';
import '../../../../features/tenant/presentation/widgets/tenant_chrome.dart';
import '../../../../features/tenant/presentation/widgets/tenant_subpage_header.dart';
import '../../../../theme/app_theme_tokens.dart';
import '../providers/discovery_providers.dart';
import '../discovery_feedback.dart';
import '../widgets/public_madrasa_card.dart';

class PublicExploreScreen extends ConsumerStatefulWidget {
  const PublicExploreScreen({super.key, this.inStudentShell = false});

  final bool inStudentShell;

  @override
  ConsumerState<PublicExploreScreen> createState() =>
      _PublicExploreScreenState();
}

class _PublicExploreScreenState extends ConsumerState<PublicExploreScreen> {
  final _searchController = TextEditingController();
  final _scrollController = ScrollController();
  Timer? _debounceTimer;

  @override
  void initState() {
    super.initState();
    _searchController.text = ref.read(discoveryFilterProvider).q;
    _scrollController.addListener(_onScroll);
  }

  @override
  void dispose() {
    _searchController.dispose();
    _scrollController.dispose();
    _debounceTimer?.cancel();
    super.dispose();
  }

  void _onScroll() {
    if (_scrollController.position.pixels >=
        _scrollController.position.maxScrollExtent - 200) {
      ref.read(discoveryListProvider.notifier).loadMore();
    }
  }

  void _onSearchChanged(String value) {
    setState(() {});
    _debounceTimer?.cancel();
    _debounceTimer = Timer(const Duration(milliseconds: 350), () {
      ref.read(discoveryFilterProvider.notifier).setQuery(value);
    });
  }

  void _openFilterSheet() {}

  void _navigateToFavourites() {}

  @override
  Widget build(BuildContext context) {
    final filter = ref.watch(discoveryFilterProvider);
    final listAsync = ref.watch(discoveryListProvider);
    final notifier = ref.read(discoveryListProvider.notifier);

    final auth = ref.watch(authStateProvider).asData?.value;
    final isTenantStaff =
        auth is Authenticated && auth.user.hasTenantStaffAccess;
    final Widget drawerWidget;
    if (auth is Authenticated && auth.user.isTeacher) {
      drawerWidget = const TeacherDrawer();
    } else {
      drawerWidget = const TenantDrawer();
    }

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
                      'Explore Madaris',
                      style: AppTypography.h5.copyWith(
                        fontWeight: FontWeight.bold,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    const SizedBox(width: AppSpacing.s2),
                    Text(
                      'مدارس تلاش کریں',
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
            ),
      body: Column(
        children: [
          if (widget.inStudentShell)
            const TenantSubpageHeader(
              fallbackRoute: Routes.studentDashboard,
              titleEn: 'Explore Madaris',
              titleUr: 'مدارس تلاش کریں',
            )
          else if (isTenantStaff) ...[
            const TenantChrome(),
            TenantSubpageHeader(
              fallbackRoute: Routes.tenantDashboard,
              titleEn: 'Explore Madaris',
              titleUr: 'مدارس تلاش کریں',
            ),
          ],
          Expanded(
            child: RefreshIndicator(
              color: AppColors.primary,
              onRefresh: () =>
                  ref.read(discoveryListProvider.notifier).refresh(),
              child: CustomScrollView(
                controller: _scrollController,
                physics: const AlwaysScrollableScrollPhysics(),
                slivers: [
                  SliverToBoxAdapter(
                    child: Container(
                      decoration: const BoxDecoration(
                        color: Colors.white,
                        border: Border(
                          bottom: BorderSide(color: AppColors.borderDefault),
                        ),
                      ),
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
                            onChanged: _onSearchChanged,
                            decoration: InputDecoration(
                              hintText:
                                  'Search madaris by name, city, district, maslak...',
                              hintStyle: AppTypography.bodySmall.copyWith(
                                color: AppColors.textSecondary,
                              ),
                              prefixIcon: const Icon(
                                Icons.search_rounded,
                                color: AppColors.primary,
                                size: 22,
                              ),
                              suffixIcon: _searchController.text.isNotEmpty
                                  ? IconButton(
                                      icon: const Icon(
                                        Icons.close_rounded,
                                        size: 18,
                                        color: AppColors.textSecondary,
                                      ),
                                      onPressed: () {
                                        _searchController.clear();
                                        ref
                                            .read(
                                              discoveryFilterProvider.notifier,
                                            )
                                            .setQuery('');
                                        setState(() {});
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
                                borderRadius: BorderRadius.circular(
                                  AppRadius.md,
                                ),
                                borderSide: const BorderSide(
                                  color: AppColors.borderDefault,
                                ),
                              ),
                              enabledBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(
                                  AppRadius.md,
                                ),
                                borderSide: const BorderSide(
                                  color: AppColors.borderDefault,
                                ),
                              ),
                              focusedBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(
                                  AppRadius.md,
                                ),
                                borderSide: const BorderSide(
                                  color: AppColors.primary,
                                  width: 1.5,
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(height: AppSpacing.s2),

                          Row(
                            children: [
                              Material(
                                color: filter.activeFilterCount > 0
                                    ? AppColors.primary
                                    : AppColors.surfaceCanvas,
                                borderRadius: BorderRadius.circular(
                                  AppRadius.md,
                                ),
                                child: InkWell(
                                  onTap: _openFilterSheet,
                                  borderRadius: BorderRadius.circular(
                                    AppRadius.md,
                                  ),
                                  child: Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: AppSpacing.s3,
                                      vertical: AppSpacing.s2,
                                    ),
                                    decoration: BoxDecoration(
                                      borderRadius: BorderRadius.circular(
                                        AppRadius.md,
                                      ),
                                      border: Border.all(
                                        color: filter.activeFilterCount > 0
                                            ? AppColors.primary
                                            : AppColors.borderDefault,
                                      ),
                                    ),
                                    child: Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        Icon(
                                          Icons.tune_rounded,
                                          color: filter.activeFilterCount > 0
                                              ? Colors.white
                                              : AppColors.textPrimary,
                                          size: 18,
                                        ),
                                        const SizedBox(width: AppSpacing.s2),
                                        Text(
                                          filter.activeFilterCount > 0
                                              ? 'Filters (${filter.activeFilterCount})'
                                              : 'Filters',
                                          style: AppTypography.bodySmall
                                              .copyWith(
                                                color:
                                                    filter.activeFilterCount > 0
                                                    ? Colors.white
                                                    : AppColors.textPrimary,
                                                fontWeight: FontWeight.w600,
                                              ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ),
                              const Spacer(),
                              if (filter.hasFilters ||
                                  _searchController.text.isNotEmpty)
                                TextButton.icon(
                                  onPressed: () {
                                    _searchController.clear();
                                    ref
                                        .read(discoveryFilterProvider.notifier)
                                        .reset();
                                    setState(() {});
                                  },
                                  icon: const Icon(
                                    Icons.clear_all_rounded,
                                    size: 18,
                                    color: AppColors.error,
                                  ),
                                  label: Text(
                                    'Clear Filters',
                                    style: AppTypography.bodySmall.copyWith(
                                      color: AppColors.error,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ),
                              IconButton(
                                icon: const Icon(
                                  Icons.bookmark_border_rounded,
                                  color: AppColors.primary,
                                ),
                                tooltip: 'Saved Madrasas / پسندیدہ مدارس',
                                onPressed: _navigateToFavourites,
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),

                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(
                        AppSpacing.s4,
                        AppSpacing.s4,
                        AppSpacing.s4,
                        AppSpacing.s2,
                      ),
                      child: Wrap(
                        alignment: WrapAlignment.spaceBetween,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        spacing: AppSpacing.s2,
                        runSpacing: AppSpacing.s1,
                        children: [
                          Text(
                            'Verified Results',
                            style: AppTypography.bodySmall.copyWith(
                              fontWeight: FontWeight.bold,
                              color: AppColors.textPrimary,
                              fontSize: 14,
                            ),
                          ),
                          if (listAsync.hasValue)
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: AppSpacing.s2,
                                vertical: 2,
                              ),
                              decoration: BoxDecoration(
                                color: AppColors.surfaceCanvas,
                                borderRadius: BorderRadius.circular(
                                  AppRadius.pill,
                                ),
                                border: Border.all(
                                  color: AppColors.borderDefault,
                                ),
                              ),
                              child: Text(
                                '${notifier.totalCount} found',
                                style: AppTypography.caption.copyWith(
                                  color: AppColors.textSecondary,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                        ],
                      ),
                    ),
                  ),

                  listAsync.when(
                    data: (items) {
                      if (items.isEmpty) {
                        return SliverToBoxAdapter(
                          child: Container(
                            padding: const EdgeInsets.all(AppSpacing.s8),
                            alignment: Alignment.center,
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Container(
                                  width: 64,
                                  height: 64,
                                  decoration: const BoxDecoration(
                                    color: AppColors.surfaceCanvas,
                                    shape: BoxShape.circle,
                                  ),
                                  child: const Icon(
                                    Icons.account_balance_outlined,
                                    size: 32,
                                    color: AppColors.textSecondary,
                                  ),
                                ),
                                const SizedBox(height: AppSpacing.s4),
                                Text(
                                  'No Madrasas Found',
                                  style: AppTypography.h3.copyWith(
                                    fontWeight: FontWeight.bold,
                                    color: AppColors.textPrimary,
                                  ),
                                ),
                                const SizedBox(height: AppSpacing.s1),
                                Text(
                                  'آپ کے منتخب کردہ فلٹرز کے مطابق کوئی مدرسہ نہیں ملا۔',
                                  style: AppTypography.caption.copyWith(
                                    color: AppColors.textSecondary,
                                    fontFamily: AppTypography.fontUrdu,
                                  ),
                                  textDirection: TextDirection.rtl,
                                ),
                                const SizedBox(height: AppSpacing.s3),
                                Text(
                                  'Try adjusting your search query, location or program filters.',
                                  style: AppTypography.bodySmall.copyWith(
                                    color: AppColors.textSecondary,
                                  ),
                                  textAlign: TextAlign.center,
                                ),
                                const SizedBox(height: AppSpacing.s5),
                                ElevatedButton.icon(
                                  onPressed: () {
                                    _searchController.clear();
                                    ref
                                        .read(discoveryFilterProvider.notifier)
                                        .reset();
                                  },
                                  icon: const Icon(
                                    Icons.refresh_rounded,
                                    size: 18,
                                  ),
                                  label: const Text('Clear Filters'),
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: AppColors.primary,
                                    foregroundColor: Colors.white,
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: AppSpacing.s4,
                                      vertical: AppSpacing.s3,
                                    ),
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(
                                        AppRadius.md,
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        );
                      }

                      return SliverPadding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: AppSpacing.s4,
                        ),
                        sliver: SliverList(
                          delegate: SliverChildBuilderDelegate(
                            (context, index) {
                              if (index < items.length) {
                                final madrasa = items[index];
                                return PublicMadrasaCard(
                                  madrasa: madrasa,
                                  onTap: () => context.push(
                                    widget.inStudentShell
                                        ? Routes.studentInstitutionProfile(
                                            madrasa.tenantId,
                                          )
                                        : Routes.publicInstitutionProfile(
                                            madrasa.tenantId,
                                          ),
                                  ),
                                );
                              }

                              if (notifier.isLoadingMore) {
                                return const Padding(
                                  padding: EdgeInsets.symmetric(
                                    vertical: AppSpacing.s4,
                                  ),
                                  child: Center(
                                    child: CircularProgressIndicator.adaptive(),
                                  ),
                                );
                              }
                              return const SizedBox(height: AppSpacing.s6);
                            },
                            childCount:
                                items.length + (notifier.hasMore ? 1 : 0),
                          ),
                        ),
                      );
                    },
                    loading: () => SliverPadding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppSpacing.s4,
                      ),
                      sliver: SliverList(
                        delegate: SliverChildBuilderDelegate(
                          (context, index) => const _SkeletonMadrasaCard(),
                          childCount: 4,
                        ),
                      ),
                    ),
                    error: (err, stack) => SliverToBoxAdapter(
                      child: Container(
                        margin: const EdgeInsets.all(AppSpacing.s6),
                        padding: const EdgeInsets.all(AppSpacing.s6),
                        decoration: BoxDecoration(
                          color: AppColors.surfaceDefault,
                          borderRadius: BorderRadius.circular(AppRadius.lg),
                          border: Border.all(color: AppColors.borderDefault),
                        ),
                        child: Column(
                          children: [
                            const Icon(
                              Icons.error_outline_rounded,
                              size: 40,
                              color: AppColors.error,
                            ),
                            const SizedBox(height: AppSpacing.s3),
                            Text(
                              'Failed to Load Results',
                              style: AppTypography.h3.copyWith(
                                fontWeight: FontWeight.bold,
                                color: AppColors.textPrimary,
                              ),
                            ),
                            const SizedBox(height: AppSpacing.s1),
                            Text(
                              'معلومات حاصل کرنے میں دشواری پیش آئی۔ برائے مہربانی دوبارہ کوشش کریں۔',
                              style: AppTypography.caption.copyWith(
                                color: AppColors.textSecondary,
                                fontFamily: AppTypography.fontUrdu,
                              ),
                              textDirection: TextDirection.rtl,
                            ),
                            const SizedBox(height: AppSpacing.s2),
                            Text(
                              DiscoveryFeedback.load(err),
                              style: AppTypography.caption.copyWith(
                                color: AppColors.textSecondary,
                              ),
                              textAlign: TextAlign.center,
                            ),
                            const SizedBox(height: AppSpacing.s4),
                            ElevatedButton(
                              onPressed: () => ref
                                  .read(discoveryListProvider.notifier)
                                  .refresh(),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: AppColors.primary,
                                foregroundColor: Colors.white,
                              ),
                              child: const Text('Retry'),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),

                  const SliverToBoxAdapter(child: SizedBox(height: 100)),
                ],
              ),
            ),
          ),
        ],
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
        currentIndex: 0,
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

class _SkeletonMadrasaCard extends StatelessWidget {
  const _SkeletonMadrasaCard();

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: AppSpacing.s3),
      padding: const EdgeInsets.all(AppSpacing.s4),
      decoration: BoxDecoration(
        color: AppColors.surfaceDefault,
        borderRadius: BorderRadius.circular(AppRadius.lg),
        border: Border.all(color: AppColors.borderDefault),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: AppColors.surfaceCanvas,
                  borderRadius: BorderRadius.circular(AppRadius.md),
                ),
              ),
              const SizedBox(width: AppSpacing.s3),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      width: 160,
                      height: 16,
                      decoration: BoxDecoration(
                        color: AppColors.surfaceCanvas,
                        borderRadius: BorderRadius.circular(4),
                      ),
                    ),
                    const SizedBox(height: 6),
                    Container(
                      width: 100,
                      height: 12,
                      decoration: BoxDecoration(
                        color: AppColors.surfaceCanvas,
                        borderRadius: BorderRadius.circular(4),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.s3),
          Container(
            width: 200,
            height: 12,
            decoration: BoxDecoration(
              color: AppColors.surfaceCanvas,
              borderRadius: BorderRadius.circular(4),
            ),
          ),
          const SizedBox(height: AppSpacing.s3),
          Row(
            children: [
              Container(
                width: 70,
                height: 20,
                decoration: BoxDecoration(
                  color: AppColors.surfaceCanvas,
                  borderRadius: BorderRadius.circular(AppRadius.sm),
                ),
              ),
              const SizedBox(width: AppSpacing.s2),
              Container(
                width: 60,
                height: 20,
                decoration: BoxDecoration(
                  color: AppColors.surfaceCanvas,
                  borderRadius: BorderRadius.circular(AppRadius.sm),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
