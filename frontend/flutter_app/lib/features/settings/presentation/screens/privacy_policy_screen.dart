import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../app/route_guards.dart';
import '../../../../shared/widgets/ui/ui.dart';
import '../../../../theme/app_theme_tokens.dart';
import '../../../tenant/presentation/widgets/tenant_subpage_header.dart';
import '../../data/platform_content_dto.dart';
import '../../data/platform_content_repository.dart';

class PrivacyPolicyScreen extends ConsumerStatefulWidget {
  const PrivacyPolicyScreen({super.key});

  @override
  ConsumerState<PrivacyPolicyScreen> createState() =>
      _PrivacyPolicyScreenState();
}

class _PrivacyPolicyScreenState extends ConsumerState<PrivacyPolicyScreen> {
  final _searchController = TextEditingController();
  final _scrollController = ScrollController();
  final Map<String, GlobalKey> _sectionKeys = {};
  String _searchQuery = '';

  @override
  void initState() {
    super.initState();
    _searchController.addListener(() {
      setState(
        () => _searchQuery = _searchController.text.trim().toLowerCase(),
      );
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  void _showTableOfContents(
    BuildContext context,
    List<PolicySectionItem> sections,
  ) {
    Future<dynamic>.value();
  }

  @override
  Widget build(BuildContext context) {
    final policyAsync = ref.watch(platformPrivacyPolicyProvider);
    final width = MediaQuery.sizeOf(context).width;
    final pagePadding = width >= 600 ? AppSpacing.s6 : AppSpacing.s4;
    final path =
        GoRouter.maybeOf(context)?.routeInformationProvider.value.uri.path ??
        '';
    final isShellRoute =
        path.startsWith('/tenant/') ||
        path.startsWith('/teacher/') ||
        path.startsWith('/student/');
    final fallbackRoute = path.startsWith('/student/')
        ? Routes.studentDashboard
        : path.startsWith('/teacher/')
        ? Routes.teacherDashboard
        : Routes.tenantDashboard;

    return Scaffold(
      backgroundColor: AppColors.surfaceSunken,
      appBar: isShellRoute
          ? null
          : AppBar(
              backgroundColor: AppColors.surfaceDefault,
              elevation: 0,
              leading: IconButton(
                icon: const Icon(Icons.arrow_back_rounded),
                onPressed: () {
                  if (context.canPop()) {
                    context.pop();
                  } else {
                    context.go(fallbackRoute);
                  }
                },
              ),
              title: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    'Privacy Policy',
                    style: AppTypography.h6.copyWith(
                      fontWeight: FontWeight.w700,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  Text(
                    'رازداری کی پالیسی',
                    style: AppTypography.urduBody.copyWith(
                      color: AppColors.primary,
                    ),
                  ),
                ],
              ),
              actions: [
                policyAsync.when(
                  data: (doc) => IconButton(
                    icon: const Icon(Icons.menu_book_rounded),
                    tooltip: 'Table of Contents',
                    onPressed: () =>
                        _showTableOfContents(context, doc.sections),
                  ),
                  loading: () => const SizedBox.shrink(),
                  error: (_, _) => const SizedBox.shrink(),
                ),
              ],
            ),
      body: Column(
        children: [
          if (isShellRoute)
            TenantSubpageHeader(
              fallbackRoute: fallbackRoute,
              titleEn: 'Privacy Policy',
              titleUr: 'رازداری کی پالیسی',
              trailing: policyAsync.when(
                data: (doc) => IconButton(
                  icon: const Icon(Icons.menu_book_rounded),
                  tooltip: 'Table of Contents',
                  onPressed: () => _showTableOfContents(context, doc.sections),
                ),
                loading: () => const SizedBox.shrink(),
                error: (_, _) => const SizedBox.shrink(),
              ),
            ),
          Expanded(
            child: policyAsync.when(
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (err, _) => Center(
                child: Padding(
                  padding: const EdgeInsets.all(AppSpacing.s4),
                  child: Text('Error loading policy: $err'),
                ),
              ),
              data: (doc) {
                final filteredSections = doc.sections.where((sec) {
                  if (_searchQuery.isEmpty) return true;
                  return sec.title.toLowerCase().contains(_searchQuery) ||
                      sec.titleUr.toLowerCase().contains(_searchQuery) ||
                      sec.content.toLowerCase().contains(_searchQuery) ||
                      sec.bullets.any(
                        (b) => b.toLowerCase().contains(_searchQuery),
                      );
                }).toList();

                return Align(
                  alignment: Alignment.topCenter,
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 680),
                    child: ListView(
                      controller: _scrollController,
                      padding: EdgeInsets.all(pagePadding),
                      children: [
                        AppTextField(
                          label: 'Search Policy',
                          urduLabel: 'پالیسی میں تلاش کریں',
                          controller: _searchController,
                          hint: 'Search this policy…',
                          leadingIcon: const Icon(
                            Icons.search_rounded,
                            size: 20,
                            color: AppColors.textTertiary,
                          ),
                          trailingIcon: _searchQuery.isNotEmpty
                              ? IconButton(
                                  icon: const Icon(
                                    Icons.clear_rounded,
                                    size: 18,
                                  ),
                                  onPressed: () => _searchController.clear(),
                                )
                              : null,
                        ),
                        const SizedBox(height: AppSpacing.s4),

                        Container(
                          padding: const EdgeInsets.all(AppSpacing.s4),
                          decoration: BoxDecoration(
                            color: AppColors.surfaceDefault,
                            borderRadius: BorderRadius.circular(AppRadius.md),
                            border: Border.all(color: AppColors.borderDefault),
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      'Effective: ${doc.effectiveDate}',
                                      style: AppTypography.caption.copyWith(
                                        color: AppColors.textPrimary,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                    if (doc.lastUpdated != null)
                                      Text(
                                        'Last updated: ${doc.lastUpdated}',
                                        style: AppTypography.caption.copyWith(
                                          color: AppColors.textSecondary,
                                        ),
                                      ),
                                  ],
                                ),
                              ),
                              const SizedBox(width: AppSpacing.s2),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.end,
                                  children: [
                                    Text(
                                      'Readable summary',
                                      style: AppTypography.caption.copyWith(
                                        color: AppColors.primary,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                    Text(
                                      'English + Urdu headings',
                                      style: AppTypography.caption.copyWith(
                                        color: AppColors.textSecondary,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: AppSpacing.s4),

                        Container(
                          padding: const EdgeInsets.all(AppSpacing.s4),
                          decoration: BoxDecoration(
                            color: AppColors.primarySubtle,
                            borderRadius: BorderRadius.circular(AppRadius.lg),
                            border: Border.all(
                              color: AppColors.primary.withValues(alpha: 0.25),
                            ),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                doc.noticeUr,
                                style: AppTypography.urduBody.copyWith(
                                  color: AppColors.primary,
                                ),
                                textDirection: TextDirection.rtl,
                                textAlign: TextAlign.right,
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: AppSpacing.s5),

                        ...filteredSections.map((sec) {
                          _sectionKeys.putIfAbsent(sec.id, () => GlobalKey());
                          return Padding(
                            key: _sectionKeys[sec.id],
                            padding: const EdgeInsets.only(
                              bottom: AppSpacing.s4,
                            ),
                            child: AppCard(
                              floating: true,
                              padding: const EdgeInsets.all(AppSpacing.s5),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                children: [
                                  Row(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Expanded(
                                        child: Text(
                                          sec.title,
                                          style: AppTypography.h6.copyWith(
                                            fontWeight: FontWeight.w700,
                                            color: AppColors.textPrimary,
                                          ),
                                        ),
                                      ),
                                      const SizedBox(width: AppSpacing.s2),
                                      Text(
                                        sec.titleUr,
                                        style: AppTypography.urduBody.copyWith(
                                          color: AppColors.primary,
                                        ),
                                        textDirection: TextDirection.rtl,
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: AppSpacing.s3),
                                  Text(
                                    sec.content,
                                    textDirection: TextDirection.rtl,
                                    textAlign: TextAlign.right,
                                    style: AppTypography.urduBody.copyWith(
                                      color: AppColors.textSecondary,
                                      height: 1.5,
                                    ),
                                  ),
                                  if (sec.bullets.isNotEmpty) ...[
                                    const SizedBox(height: AppSpacing.s3),
                                    ...sec.bullets.map(
                                      (b) => Padding(
                                        padding: const EdgeInsets.only(
                                          bottom: 6,
                                        ),
                                        child: Row(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            const Text(
                                              '•  ',
                                              style: TextStyle(
                                                color: AppColors.primary,
                                                fontWeight: FontWeight.bold,
                                              ),
                                            ),
                                            Expanded(
                                              child: Text(
                                                b,
                                                textDirection:
                                                    TextDirection.rtl,
                                                textAlign: TextAlign.right,
                                                style: AppTypography.urduBody
                                                    .copyWith(
                                                      color: AppColors
                                                          .textSecondary,
                                                      height: 1.4,
                                                    ),
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ),
                                  ],
                                  if (sec.id == 'privacy-8') ...[
                                    const SizedBox(height: AppSpacing.s4),
                                    AppSecondaryButton(
                                      label: 'Submit a privacy request',
                                      urduLabel:
                                          'رازداری کی درخواست جمع کرائیں',
                                      onPressed: () =>
                                          context.push(Routes.tenantSupportNew),
                                    ),
                                  ],
                                ],
                              ),
                            ),
                          );
                        }),
                        const SizedBox(height: AppSpacing.s4),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
