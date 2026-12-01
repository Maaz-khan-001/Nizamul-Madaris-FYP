import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../theme/app_theme_tokens.dart';
import '../providers/library_providers.dart';

void showLibraryFilters(BuildContext context) {}

class LibraryFilterBar extends ConsumerStatefulWidget {
  const LibraryFilterBar({super.key});

  @override
  ConsumerState<LibraryFilterBar> createState() => _LibraryFilterBarState();
}

class _LibraryFilterBarState extends ConsumerState<LibraryFilterBar> {
  late final TextEditingController _searchCtrl;

  @override
  void initState() {
    super.initState();
    _searchCtrl = TextEditingController(
      text: ref.read(libraryFilterProvider).search,
    );
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final notifier = ref.read(libraryFilterProvider.notifier);
    return Row(
      children: [
        Expanded(
          child: TextField(
            controller: _searchCtrl,
            decoration: InputDecoration(
              hintText:
                  'Search books, authors, subjects / کتب و مضامین تلاش کریں...',
              prefixIcon: const Icon(Icons.search_rounded, size: 20),
              suffixIcon: _searchCtrl.text.isNotEmpty
                  ? IconButton(
                      icon: const Icon(Icons.clear_rounded, size: 18),
                      onPressed: () {
                        _searchCtrl.clear();
                        notifier.setSearch('');
                        setState(() {});
                      },
                    )
                  : null,
              filled: true,
              fillColor: AppColors.surfaceDefault,
            ),
            onChanged: (value) {
              setState(() {});
              if (value.isEmpty) notifier.setSearch('');
            },
            onSubmitted: notifier.setSearch,
          ),
        ),
        const SizedBox(width: AppSpacing.s2),
        Container(
          decoration: BoxDecoration(
            color: AppColors.surfaceDefault,
            borderRadius: BorderRadius.circular(AppRadius.lg),
            border: Border.all(color: AppColors.borderDefault),
          ),
          child: IconButton(
            onPressed: () => showLibraryFilters(context),
            icon: const Icon(
              Icons.filter_list_rounded,
              color: AppColors.primary,
            ),
            tooltip: 'Library filters',
          ),
        ),
      ],
    );
  }
}

class _LibraryFilterSheet extends ConsumerWidget {
  const _LibraryFilterSheet();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final filters = ref.watch(libraryFilterProvider);
    final notifier = ref.read(libraryFilterProvider.notifier);
    return SafeArea(
      top: false,
      child: Container(
        constraints: BoxConstraints(
          maxHeight: MediaQuery.sizeOf(context).height * .82,
        ),
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.s4,
          AppSpacing.s3,
          AppSpacing.s4,
          AppSpacing.s5,
        ),
        decoration: const BoxDecoration(
          color: AppColors.surfaceDefault,
          borderRadius: BorderRadius.vertical(
            top: Radius.circular(AppRadius.xl),
          ),
        ),
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Center(
                child: Container(
                  height: 4,
                  width: 40,
                  decoration: BoxDecoration(
                    color: AppColors.borderDefault,
                    borderRadius: BorderRadius.circular(4),
                  ),
                ),
              ),
              const SizedBox(height: AppSpacing.s3),
              Row(
                children: [
                  const Icon(
                    Icons.filter_list_rounded,
                    color: AppColors.primary,
                  ),
                  const SizedBox(width: AppSpacing.s2),
                  Text('Library filters', style: AppTypography.h5),
                  const Spacer(),
                  TextButton(
                    onPressed: notifier.reset,
                    child: const Text('Clear all'),
                  ),
                  IconButton(
                    onPressed: () => Navigator.pop(context),
                    icon: const Icon(Icons.close_rounded),
                  ),
                ],
              ),
              _FilterChoices(
                title: 'Sort resources',
                selected: filters.orderBy,
                onSelected: notifier.setOrderBy,
                choices: const [
                  ('downloads', 'Most downloaded'),
                  ('uploads', 'Most uploaded'),
                  ('rating', 'Highest rated'),
                  ('views', 'Most viewed'),
                ],
              ),
              _FilterChoices(
                title: 'Language',
                selected: filters.language,
                onSelected: notifier.setLanguage,
                choices: const [
                  ('all', 'All languages'),
                  ('ar', 'Arabic'),
                  ('ur', 'Urdu'),
                  ('en', 'English'),
                ],
              ),
              _FilterChoices(
                title: 'General',
                selected: filters.topic,
                onSelected: notifier.setTopic,
                choices: const [('all', 'All resources'), ('sahaba', 'Sahaba')],
              ),
              _FilterChoices(
                title: 'Books and studies',
                selected: filters.category == 'pdf_book'
                    ? 'book'
                    : filters.topic == 'dars_e_nizami'
                    ? 'dars_e_nizami'
                    : 'all',
                onSelected: (value) {
                  if (value == 'book') {
                    notifier.setCategory('pdf_book');
                  } else if (value == 'dars_e_nizami') {
                    notifier.setCategory('all');
                    notifier.setTopic(value);
                  } else {
                    notifier.setCategory('all');
                    notifier.setTopic('all');
                  }
                },
                choices: const [
                  ('all', 'All'),
                  ('book', 'Book'),
                  ('dars_e_nizami', 'Dars-e-Nizami subjects'),
                ],
              ),
              _FilterChoices(
                title: 'Islamic studies',
                selected:
                    const {'tafsir', 'hadith', 'madhab'}.contains(filters.topic)
                    ? filters.topic
                    : 'all',
                onSelected: notifier.setTopic,
                choices: const [
                  ('all', 'All'),
                  ('tafsir', 'Tafsir type'),
                  ('hadith', 'Hadith collection'),
                  ('madhab', 'Madhab'),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _FilterChoices extends StatelessWidget {
  const _FilterChoices({
    required this.title,
    required this.selected,
    required this.onSelected,
    required this.choices,
  });
  final String title;
  final String selected;
  final ValueChanged<String> onSelected;
  final List<(String, String)> choices;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(top: AppSpacing.s4),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: AppTypography.bodySmall.copyWith(fontWeight: FontWeight.w700),
        ),
        const SizedBox(height: AppSpacing.s2),
        Wrap(
          spacing: AppSpacing.s2,
          runSpacing: AppSpacing.s2,
          children: [
            for (final choice in choices)
              FilterChip(
                label: Text(choice.$2),
                selected: selected == choice.$1,
                onSelected: (_) => onSelected(choice.$1),
              ),
          ],
        ),
      ],
    ),
  );
}
