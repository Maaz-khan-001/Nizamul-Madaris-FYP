import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../app/route_guards.dart';
import '../../../../shared/widgets/ui/ui.dart';
import '../../../../theme/app_theme_tokens.dart';
import '../../../tenant/presentation/widgets/tenant_subpage_header.dart';
import '../../data/platform_content_repository.dart';

class HelpFaqScreen extends ConsumerStatefulWidget {
  const HelpFaqScreen({super.key});

  @override
  ConsumerState<HelpFaqScreen> createState() => _HelpFaqScreenState();
}

class _HelpFaqScreenState extends ConsumerState<HelpFaqScreen> {
  final _searchController = TextEditingController();
  String? _selectedCategory;
  String _searchQuery = '';
  final Set<String> _expandedItemIds = {'faq-1'};

  @override
  void initState() {
    super.initState();
    _searchController.addListener(() {
      setState(() => _searchQuery = _searchController.text.trim());
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _toggleCategory(String categoryId) {}

  void _toggleAccordion(String faqId) {}

  @override
  Widget build(BuildContext context) {
    final query = (category: _selectedCategory, search: _searchQuery);
    final faqsAsync = ref.watch(platformFaqsProvider(query));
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
    final supportRoute = path.startsWith('/student/')
        ? Routes.studentSupportCases
        : path.startsWith('/teacher/')
        ? Routes.teacherSupportCases
        : Routes.tenantSupportCases;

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
                    'Help & FAQ',
                    style: AppTypography.h6.copyWith(
                      fontWeight: FontWeight.w700,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  Text(
                    'مدد اور عمومی سوالات',
                    style: AppTypography.urduBody.copyWith(
                      color: AppColors.primary,
                    ),
                  ),
                ],
              ),
              actions: [
                IconButton(
                  icon: const Icon(Icons.support_agent_rounded),
                  tooltip: 'Contact Support',
                  onPressed: () => context.push(supportRoute),
                ),
              ],
            ),
      body: Column(
        children: [
          if (isShellRoute)
            TenantSubpageHeader(
              fallbackRoute: fallbackRoute,
              titleEn: 'Help & FAQ',
              titleUr: 'مدد اور عمومی سوالات',
              trailing: IconButton(
                icon: const Icon(Icons.support_agent_rounded),
                tooltip: 'Contact Support',
                onPressed: () => context.push(supportRoute),
              ),
            ),
          Expanded(
            child: faqsAsync.when(
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (err, _) => Center(
                child: Padding(
                  padding: const EdgeInsets.all(AppSpacing.s4),
                  child: Text('Error loading FAQs: $err'),
                ),
              ),
              data: (faqData) {
                return Align(
                  alignment: Alignment.topCenter,
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 680),
                    child: ListView(
                      padding: EdgeInsets.all(pagePadding),
                      children: [
                        Container(
                          padding: const EdgeInsets.all(AppSpacing.s5),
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
                                'How can we help?',
                                style: AppTypography.h5.copyWith(
                                  fontWeight: FontWeight.w700,
                                  color: AppColors.textPrimary,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                'ہم آپ کی کس طرح مدد کر سکتے ہیں؟',
                                style: AppTypography.urduBody.copyWith(
                                  color: AppColors.primary,
                                ),
                                textDirection: TextDirection.rtl,
                              ),
                              const SizedBox(height: AppSpacing.s4),
                              AppTextField(
                                label: 'Search Topics',
                                urduLabel: 'موضوعات میں تلاش کریں',
                                controller: _searchController,
                                hint: 'Search help topics…',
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
                                        onPressed: () =>
                                            _searchController.clear(),
                                      )
                                    : null,
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: AppSpacing.s6),

                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              'Browse topics',
                              style: AppTypography.h6.copyWith(
                                fontWeight: FontWeight.w700,
                                color: AppColors.textPrimary,
                              ),
                            ),
                            Text(
                              'موضوعات',
                              style: AppTypography.urduBody.copyWith(
                                color: AppColors.primary,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: AppSpacing.s3),
                        GridView.builder(
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          gridDelegate:
                              const SliverGridDelegateWithFixedCrossAxisCount(
                                crossAxisCount: 2,
                                crossAxisSpacing: AppSpacing.s3,
                                mainAxisSpacing: AppSpacing.s3,
                                mainAxisExtent: 94,
                              ),
                          itemCount: faqData.categories.length,
                          itemBuilder: (context, index) {
                            final cat = faqData.categories[index];
                            final isSelected = _selectedCategory == cat.id;

                            return InkWell(
                              onTap: () => _toggleCategory(cat.id),
                              borderRadius: BorderRadius.circular(AppRadius.lg),
                              child: Container(
                                padding: const EdgeInsets.all(AppSpacing.s3),
                                decoration: BoxDecoration(
                                  color: isSelected
                                      ? AppColors.primarySubtle
                                      : AppColors.surfaceDefault,
                                  borderRadius: BorderRadius.circular(
                                    AppRadius.lg,
                                  ),
                                  border: Border.all(
                                    color: isSelected
                                        ? AppColors.primary
                                        : AppColors.borderDefault,
                                    width: isSelected ? 1.5 : 1.0,
                                  ),
                                ),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Row(
                                      children: [
                                        Container(
                                          width: 26,
                                          height: 26,
                                          decoration: BoxDecoration(
                                            color: isSelected
                                                ? AppColors.primary
                                                : AppColors.primarySubtle,
                                            borderRadius: BorderRadius.circular(
                                              AppRadius.sm,
                                            ),
                                          ),
                                          alignment: Alignment.center,
                                          child: Text(
                                            cat.icon,
                                            style: TextStyle(
                                              color: isSelected
                                                  ? Colors.white
                                                  : AppColors.primary,
                                              fontSize: 13,
                                            ),
                                          ),
                                        ),
                                        const SizedBox(width: AppSpacing.s2),
                                        Expanded(
                                          child: Text(
                                            cat.name,
                                            style: AppTypography.bodySmall
                                                .copyWith(
                                                  fontWeight: FontWeight.w700,
                                                  color: isSelected
                                                      ? AppColors.primary
                                                      : AppColors.textPrimary,
                                                ),
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                          ),
                                        ),
                                      ],
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      cat.description,
                                      style: AppTypography.caption.copyWith(
                                        color: AppColors.textSecondary,
                                        fontSize: 10,
                                      ),
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ],
                                ),
                              ),
                            );
                          },
                        ),
                        const SizedBox(height: AppSpacing.s6),

                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Row(
                              children: [
                                Text(
                                  'Frequently asked',
                                  style: AppTypography.h6.copyWith(
                                    fontWeight: FontWeight.w700,
                                    color: AppColors.textPrimary,
                                  ),
                                ),
                                if (_selectedCategory != null) ...[
                                  const SizedBox(width: AppSpacing.s2),
                                  InkWell(
                                    onTap: () => setState(
                                      () => _selectedCategory = null,
                                    ),
                                    child: Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 8,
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
                                      child: Row(
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          Text(
                                            'Clear filter',
                                            style: AppTypography.caption
                                                .copyWith(
                                                  color:
                                                      AppColors.textSecondary,
                                                ),
                                          ),
                                          const SizedBox(width: 4),
                                          const Icon(
                                            Icons.close_rounded,
                                            size: 12,
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                ],
                              ],
                            ),
                            Text(
                              'عمومی سوالات',
                              style: AppTypography.urduBody.copyWith(
                                color: AppColors.primary,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: AppSpacing.s3),

                        if (faqData.items.isEmpty)
                          Container(
                            padding: const EdgeInsets.all(AppSpacing.s6),
                            alignment: Alignment.center,
                            decoration: BoxDecoration(
                              color: AppColors.surfaceDefault,
                              borderRadius: BorderRadius.circular(AppRadius.lg),
                              border: Border.all(
                                color: AppColors.borderDefault,
                              ),
                            ),
                            child: Column(
                              children: [
                                const Icon(
                                  Icons.help_outline_rounded,
                                  size: 36,
                                  color: AppColors.textTertiary,
                                ),
                                const SizedBox(height: AppSpacing.s2),
                                Text(
                                  'No matching FAQs found.',
                                  style: AppTypography.bodySmall.copyWith(
                                    color: AppColors.textSecondary,
                                  ),
                                ),
                              ],
                            ),
                          )
                        else
                          AppCard(
                            floating: true,
                            padding: EdgeInsets.zero,
                            child: ListView.separated(
                              shrinkWrap: true,
                              physics: const NeverScrollableScrollPhysics(),
                              itemCount: faqData.items.length,
                              separatorBuilder: (_, _) => const Divider(
                                height: 1,
                                color: AppColors.borderDefault,
                              ),
                              itemBuilder: (context, idx) {
                                final item = faqData.items[idx];
                                final isOpen = _expandedItemIds.contains(
                                  item.id,
                                );

                                return InkWell(
                                  onTap: () => _toggleAccordion(item.id),
                                  child: Padding(
                                    padding: const EdgeInsets.all(
                                      AppSpacing.s4,
                                    ),
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Row(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            Expanded(
                                              child: Column(
                                                crossAxisAlignment:
                                                    CrossAxisAlignment.start,
                                                children: [
                                                  Text(
                                                    item.question,
                                                    style: AppTypography
                                                        .bodySmall
                                                        .copyWith(
                                                          fontWeight:
                                                              FontWeight.w600,
                                                          color: AppColors
                                                              .textPrimary,
                                                        ),
                                                  ),
                                                  Text(
                                                    item.questionUr,
                                                    style: AppTypography
                                                        .urduBody
                                                        .copyWith(
                                                          fontSize: 12,
                                                          color:
                                                              AppColors.primary,
                                                        ),
                                                    textDirection:
                                                        TextDirection.rtl,
                                                  ),
                                                ],
                                              ),
                                            ),
                                            const SizedBox(
                                              width: AppSpacing.s2,
                                            ),
                                            Icon(
                                              isOpen
                                                  ? Icons
                                                        .keyboard_arrow_up_rounded
                                                  : Icons
                                                        .keyboard_arrow_down_rounded,
                                              color: AppColors.textSecondary,
                                            ),
                                          ],
                                        ),
                                        if (isOpen) ...[
                                          const SizedBox(height: AppSpacing.s3),
                                          Container(
                                            padding: const EdgeInsets.all(
                                              AppSpacing.s3,
                                            ),
                                            decoration: BoxDecoration(
                                              color: AppColors.surfaceCanvas,
                                              borderRadius:
                                                  BorderRadius.circular(
                                                    AppRadius.md,
                                                  ),
                                            ),
                                            child: Column(
                                              crossAxisAlignment:
                                                  CrossAxisAlignment.start,
                                              children: [
                                                Text(
                                                  item.answer,
                                                  style: AppTypography.caption
                                                      .copyWith(
                                                        color: AppColors
                                                            .textSecondary,
                                                        height: 1.45,
                                                      ),
                                                ),
                                                const SizedBox(
                                                  height: AppSpacing.s2,
                                                ),
                                                Text(
                                                  item.answerUr,
                                                  style: AppTypography.urduBody
                                                      .copyWith(
                                                        fontSize: 14,
                                                        color: AppColors
                                                            .textPrimary,
                                                        height: 1.45,
                                                      ),
                                                  textDirection:
                                                      TextDirection.rtl,
                                                ),
                                              ],
                                            ),
                                          ),
                                        ],
                                      ],
                                    ),
                                  ),
                                );
                              },
                            ),
                          ),
                        const SizedBox(height: AppSpacing.s6),

                        AppCard(
                          floating: true,
                          padding: const EdgeInsets.all(AppSpacing.s5),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Text(
                                    'Still need help?',
                                    style: AppTypography.h6.copyWith(
                                      fontWeight: FontWeight.w700,
                                      color: AppColors.textPrimary,
                                    ),
                                  ),
                                  Text(
                                    'مزید مدد چاہیے؟',
                                    style: AppTypography.urduBody.copyWith(
                                      color: AppColors.primary,
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: AppSpacing.s2),
                              Text(
                                'Contact Nizam ul Madaris Support',
                                style: AppTypography.bodySmall.copyWith(
                                  fontWeight: FontWeight.w600,
                                  color: AppColors.textPrimary,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                'Submit a complaint, feature request, or general feedback and track its status with a unique reference number.',
                                style: AppTypography.caption.copyWith(
                                  color: AppColors.textSecondary,
                                ),
                              ),
                              const SizedBox(height: AppSpacing.s4),
                              AppPrimaryButton(
                                label: 'Open support center',
                                urduLabel: 'سپورٹ سینٹر کھولیں',
                                onPressed: () =>
                                    context.push(Routes.tenantSupportCases),
                              ),
                            ],
                          ),
                        ),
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
