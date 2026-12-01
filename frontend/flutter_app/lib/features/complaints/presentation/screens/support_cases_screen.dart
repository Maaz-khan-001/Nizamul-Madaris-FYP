import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../shared/widgets/ui/ui.dart';
import '../../../../theme/app_theme_tokens.dart';
import '../../data/models/support_case_dto.dart';
import '../support_case_feedback.dart';
import '../providers/support_case_providers.dart';
import '../widgets/support_case_widgets.dart';

class SupportCasesScreen extends ConsumerStatefulWidget {
  const SupportCasesScreen({
    super.key,
    required this.newSubmissionRoute,
    required this.caseRoute,
  });

  final String newSubmissionRoute;
  final String Function(String caseId) caseRoute;

  @override
  ConsumerState<SupportCasesScreen> createState() => _SupportCasesScreenState();
}

class _SupportCasesScreenState extends ConsumerState<SupportCasesScreen> {
  final _searchController = TextEditingController();
  final Map<int, List<SupportCaseDto>> _loadedPages = {};
  String _status = 'all';
  int _page = 1;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _refresh() async {
    setState(() {
      _loadedPages.clear();
      _page = 1;
    });
    ref.invalidate(ownSupportCasesProvider(_page));
  }

  @override
  Widget build(BuildContext context) {
    final casesAsync = ref.watch(ownSupportCasesProvider(_page));
    return SupportScrollBody(
      onRefresh: _refresh,
      header: LayoutBuilder(
        builder: (context, constraints) => SupportPageHeader(
          title: 'My Cases',
          urduTitle: 'میرے کیسز',
          trailing: constraints.maxWidth >= 560
              ? _newSubmissionButton(context)
              : null,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          LayoutBuilder(
            builder: (context, constraints) {
              if (constraints.maxWidth < 560) {
                return _newSubmissionButton(context);
              }
              return const SizedBox.shrink();
            },
          ),
          const SizedBox(height: AppSpacing.s4),
          AppCard(
            padding: const EdgeInsets.all(AppSpacing.s4),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                TextField(
                  key: const Key('support-case-search'),
                  controller: _searchController,
                  onChanged: (_) => setState(() {}),
                  decoration: const InputDecoration(
                    hintText: 'Search reference number or subject…',
                    prefixIcon: Icon(Icons.search_rounded),
                  ),
                ),
                const SizedBox(height: AppSpacing.s3),
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: [
                      for (final option in const [
                        ('all', 'All'),
                        ('pending', 'Pending'),
                        ('in_progress', 'In Progress'),
                        ('resolved', 'Resolved'),
                      ]) ...[
                        ChoiceChip(
                          label: Text(option.$2),
                          selected: _status == option.$1,
                          onSelected: (_) =>
                              setState(() => _status = option.$1),
                        ),
                        const SizedBox(width: AppSpacing.s2),
                      ],
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.s5),
          casesAsync.when(
            loading: () => const _CaseListLoading(),
            error: (error, _) => AppErrorState(
              title: SupportCaseFeedback.load(
                error,
                resourceEn: 'your cases',
                resourceUr: 'آپ کے کیسز',
              ).title,
              subtitle: SupportCaseFeedback.load(
                error,
                resourceEn: 'your cases',
                resourceUr: 'آپ کے کیسز',
              ).subtitle,
              onRetry: _refresh,
            ),
            data: (page) {
              _loadedPages[_page] = page.items;
              final allCases = <SupportCaseDto>[
                for (var index = 1; index < _page; index++)
                  ...(_loadedPages[index] ?? const <SupportCaseDto>[]),
                ...page.items,
              ];
              final query = _searchController.text.trim().toLowerCase();
              final visible = allCases.where((item) {
                final statusMatches =
                    _status == 'all' || item.submitterStatus == _status;
                final searchMatches =
                    query.isEmpty ||
                    item.subject.toLowerCase().contains(query) ||
                    item.referenceNumber.toLowerCase().contains(query);
                return statusMatches && searchMatches;
              }).toList();
              if (visible.isEmpty) {
                return AppEmptyState(
                  title: allCases.isEmpty
                      ? 'No Cases Yet'
                      : 'No Matching Cases',
                  subtitle: allCases.isEmpty
                      ? 'Submit feedback, a complaint, or a feature request to start a case.'
                      : 'Try another search term or status filter.',
                  icon: Icons.outlined_flag_rounded,
                  actionLabel: allCases.isEmpty ? 'New Submission' : null,
                  onAction: allCases.isEmpty
                      ? () => context.push(widget.newSubmissionRoute)
                      : null,
                );
              }
              final totalPages = page.meta?.totalPages ?? 1;
              return Column(
                children: [
                  for (final supportCase in visible) ...[
                    SupportCaseListCard(
                      supportCase: supportCase,
                      onTap: () =>
                          context.push(widget.caseRoute(supportCase.id)),
                    ),
                    const SizedBox(height: AppSpacing.s3),
                  ],
                  if (_page < totalPages)
                    AppOutlineButton(
                      label: 'Load More',
                      urduLabel: 'مزید لوڈ کریں',
                      onPressed: () => setState(() => _page++),
                    ),
                ],
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _newSubmissionButton(BuildContext context) => AppPrimaryButton(
    key: const Key('support-new-submission'),
    label: 'New Submission',
    urduLabel: 'نئی درخواست',
    isSmall: true,
    icon: const Icon(Icons.add_rounded, size: 18),
    onPressed: () => context.push(widget.newSubmissionRoute),
  );
}

class _CaseListLoading extends StatelessWidget {
  const _CaseListLoading();

  @override
  Widget build(BuildContext context) {
    return const Column(
      children: [
        AppSkeleton(width: double.infinity, height: 132),
        SizedBox(height: AppSpacing.s3),
        AppSkeleton(width: double.infinity, height: 132),
        SizedBox(height: AppSpacing.s3),
        AppSkeleton(width: double.infinity, height: 132),
      ],
    );
  }
}
