import 'package:flutter/material.dart';
import '../../../theme/app_theme_tokens.dart';
import '../ui/feedback.dart';

class AppSearchScreen<T> extends StatelessWidget {
  const AppSearchScreen({
    super.key,
    required this.searchField,
    this.filterChips = const [],
    required this.resultCount,
    required this.results,
    this.isLoading = false,
    this.emptyTitle = 'No results found',
    this.emptySubtitle = 'Try adjusting your search or filters.',
    this.itemBuilder,
  });

  final Widget searchField;
  final List<Widget> filterChips;
  final int resultCount;
  final List<T> results;
  final bool isLoading;
  final String emptyTitle;
  final String emptySubtitle;
  final Widget Function(BuildContext, T)? itemBuilder;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.s4,
            AppSpacing.s4,
            AppSpacing.s4,
            AppSpacing.s2,
          ),
          child: searchField,
        ),

        if (filterChips.isNotEmpty)
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.s4),
            child: Row(
              children:
                  filterChips
                      .expand((c) => [c, const SizedBox(width: AppSpacing.s2)])
                      .toList()
                    ..removeLast(),
            ),
          ),

        Padding(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.s4,
            AppSpacing.s3,
            AppSpacing.s4,
            AppSpacing.s2,
          ),
          child: Text(
            '$resultCount result${resultCount == 1 ? '' : 's'}',
            style: AppTypography.bodySmall.copyWith(
              color: AppColors.textSecondary,
            ),
          ),
        ),

        Expanded(
          child: isLoading
              ? ListView.separated(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.s4,
                  ),
                  itemCount: 5,
                  separatorBuilder: (context, index) =>
                      const SizedBox(height: AppSpacing.s3),
                  itemBuilder: (context, index) => const AppSkeletonCard(),
                )
              : results.isEmpty
              ? AppEmptyState(
                  title: emptyTitle,
                  subtitle: emptySubtitle,
                  icon: Icons.search_off_rounded,
                )
              : ListView.separated(
                  padding: const EdgeInsets.fromLTRB(
                    AppSpacing.s4,
                    0,
                    AppSpacing.s4,
                    AppSpacing.s4,
                  ),
                  itemCount: results.length,
                  separatorBuilder: (context, index) =>
                      const SizedBox(height: AppSpacing.s3),
                  itemBuilder: (ctx, i) =>
                      itemBuilder?.call(ctx, results[i]) ??
                      const SizedBox.shrink(),
                ),
        ),
      ],
    );
  }
}
