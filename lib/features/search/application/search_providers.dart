import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../data/models/search_result.dart';
import '../../../data/repositories/search_repository.dart';
import '../../../data/repositories/semester_repository.dart';

/// Filter chips on the search screen.
enum SearchFilter {
  all,
  assignments,
  courses,
  projects;

  bool includes(SearchResultType type) {
    return switch (this) {
      SearchFilter.all => true,
      SearchFilter.assignments => type == SearchResultType.assignment,
      SearchFilter.courses => type == SearchResultType.course,
      SearchFilter.projects => type == SearchResultType.project,
    };
  }
}

class SearchQuery extends Notifier<String> {
  @override
  String build() => '';

  void set(String query) => state = query;
}

class SearchFilterSelection extends Notifier<SearchFilter> {
  @override
  SearchFilter build() => SearchFilter.all;

  void select(SearchFilter filter) => state = filter;
}

final searchQueryProvider =
    NotifierProvider<SearchQuery, String>(SearchQuery.new);

final searchFilterProvider =
    NotifierProvider<SearchFilterSelection, SearchFilter>(
  SearchFilterSelection.new,
);

/// Results for the current query and filter.
final searchResultsProvider =
    FutureProvider.autoDispose<List<SearchResult>>((ref) async {
  final query = ref.watch(searchQueryProvider);
  final filter = ref.watch(searchFilterProvider);
  final semester = await ref.watch(activeSemesterProvider.future);
  if (semester == null || query.trim().isEmpty) return const [];

  final results =
      await ref.watch(searchRepositoryProvider).search(semester.id, query);
  return [
    for (final result in results)
      if (filter.includes(result.type)) result,
  ];
});
