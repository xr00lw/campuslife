import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/router/app_routes.dart';
import '../../../core/l10n/app_strings.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/utils/app_date_format.dart';
import '../../../data/models/search_result.dart';
import '../../../shared/widgets/empty_state.dart';
import '../application/search_providers.dart';

/// Searches courses, assignments, projects and exams in one place.
class SearchScreen extends ConsumerStatefulWidget {
  const SearchScreen({super.key});

  @override
  ConsumerState<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends ConsumerState<SearchScreen> {
  final _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _setQuery(String value) {
    ref.read(searchQueryProvider.notifier).set(value);
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final strings = AppStrings.of(context);
    final results = ref.watch(searchResultsProvider);
    final query = ref.watch(searchQueryProvider);

    return Scaffold(
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(strings.searchTitle, style: theme.textTheme.titleLarge),
            Text(
              strings.searchSubtitle,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.all(AppSpacing.md),
            child: Column(
              children: [
                TextField(
                  controller: _controller,
                  autofocus: true,
                  onChanged: _setQuery,
                  decoration: InputDecoration(
                    hintText: strings.searchHint,
                    prefixIcon: const Icon(Icons.search),
                    suffixIcon: _controller.text.isEmpty
                        ? null
                        : IconButton(
                            icon: const Icon(Icons.close),
                            onPressed: () {
                              _controller.clear();
                              _setQuery('');
                            },
                          ),
                  ),
                ),
                const SizedBox(height: AppSpacing.sm),
                const _FilterChips(),
              ],
            ),
          ),
          Expanded(
            child: query.trim().isEmpty
                ? EmptyState(icon: Icons.search, message: strings.searchPrompt)
                : results.when(
                    loading: () =>
                        const Center(child: CircularProgressIndicator()),
                    error: (error, _) => Center(child: Text('$error')),
                    data: (items) => items.isEmpty
                        ? EmptyState(
                            icon: Icons.search_off,
                            message: strings.noSearchResults,
                          )
                        : ListView.separated(
                            padding: const EdgeInsets.fromLTRB(
                              AppSpacing.md,
                              0,
                              AppSpacing.md,
                              AppSpacing.md,
                            ),
                            itemCount: items.length,
                            separatorBuilder: (_, __) =>
                                const SizedBox(height: AppSpacing.sm),
                            itemBuilder: (context, index) =>
                                _ResultTile(result: items[index]),
                          ),
                  ),
          ),
        ],
      ),
    );
  }
}

class _FilterChips extends ConsumerWidget {
  const _FilterChips();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final scheme = Theme.of(context).colorScheme;
    final strings = AppStrings.of(context);
    final selected = ref.watch(searchFilterProvider);

    String label(SearchFilter filter) => switch (filter) {
          SearchFilter.all => strings.filterAll,
          SearchFilter.assignments => strings.tabAssignments,
          SearchFilter.courses => strings.navCourses,
          SearchFilter.projects => strings.tabProjects,
        };

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: [
          for (final filter in SearchFilter.values) ...[
            ChoiceChip(
              label: Text(label(filter)),
              selected: filter == selected,
              showCheckmark: false,
              selectedColor: scheme.primary,
              backgroundColor: scheme.surface,
              side: BorderSide(color: scheme.outline),
              labelStyle: Theme.of(context).textTheme.labelMedium?.copyWith(
                    color: filter == selected
                        ? scheme.onPrimary
                        : scheme.onSurfaceVariant,
                  ),
              onSelected: (_) =>
                  ref.read(searchFilterProvider.notifier).select(filter),
            ),
            const SizedBox(width: 8),
          ],
        ],
      ),
    );
  }
}

class _ResultTile extends StatelessWidget {
  const _ResultTile({required this.result});

  final SearchResult result;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final strings = AppStrings.of(context);

    final title = result.type == SearchResultType.exam && result.examType != null
        ? strings.examTitle(result.examType!, result.title)
        : result.title;
    final tag = switch (result.type) {
      SearchResultType.assignment => strings.tagAssignment,
      SearchResultType.course => strings.tagCourse,
      SearchResultType.project => strings.tagProject,
      SearchResultType.exam => strings.tagExam,
      SearchResultType.event => strings.tagEvent,
    };
    final subtitle = [
      if (result.subtitle != null) result.subtitle!,
      if (result.date != null)
        AppDateFormat.dayMonth(result.date!, strings.locale),
    ].join(' • ');

    return Card(
      child: ListTile(
        title: Text(title, style: theme.textTheme.titleMedium),
        subtitle: subtitle.isEmpty ? null : Text(subtitle),
        trailing: Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
          decoration: BoxDecoration(
            color: theme.colorScheme.primaryContainer,
            borderRadius: BorderRadius.circular(8),
          ),
          child: Text(
            tag,
            style: theme.textTheme.labelMedium?.copyWith(
              color: theme.colorScheme.onPrimaryContainer,
            ),
          ),
        ),
        onTap: () {
          final courseId = result.courseId;
          if (courseId != null) {
            context.push(AppRoutes.courseDetailsPath(courseId));
          } else {
            context.push(AppRoutes.events);
          }
        },
      ),
    );
  }
}
