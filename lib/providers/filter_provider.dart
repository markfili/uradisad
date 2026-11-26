import 'package:aktivizam/data/activism_source.dart';
import 'package:aktivizam/providers/sources_provider.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class FilterState {
  /// One way ID, or null for "Sve".
  final String? way;
  final Set<String> domains;
  final Set<String> kinds;
  final Set<String> regions;
  final String searchQuery;

  const FilterState({
    this.way,
    this.domains = const {},
    this.kinds = const {},
    this.regions = const {},
    this.searchQuery = '',
  });

  /// Number of ticked values in the panel (domains, kinds and regions).
  int get panelCount => domains.length + kinds.length + regions.length;
}

class FilterNotifier extends Notifier<FilterState> {
  @override
  FilterState build() => const FilterState();

  /// Null means "Sve". The panel and the query are kept.
  void selectWay(String? id) {
    state = FilterState(
      way: id,
      domains: state.domains,
      kinds: state.kinds,
      regions: state.regions,
      searchQuery: state.searchQuery,
    );
  }

  void toggleDomain(String id) => _setPanel(domains: _toggled(state.domains, id));

  void toggleKind(String id) => _setPanel(kinds: _toggled(state.kinds, id));

  void toggleRegion(String id) => _setPanel(regions: _toggled(state.regions, id));

  /// Clears the three panel groups only.
  void clearPanel() {
    state = FilterState(way: state.way, searchQuery: state.searchQuery);
  }

  /// Clears the way, the three panel groups and the query.
  void clearAll() {
    state = const FilterState();
  }

  void setSearchQuery(String q) {
    state = FilterState(
      way: state.way,
      domains: state.domains,
      kinds: state.kinds,
      regions: state.regions,
      searchQuery: q,
    );
  }

  void _setPanel({Set<String>? domains, Set<String>? kinds, Set<String>? regions}) {
    state = FilterState(
      way: state.way,
      domains: domains ?? state.domains,
      kinds: kinds ?? state.kinds,
      regions: regions ?? state.regions,
      searchQuery: state.searchQuery,
    );
  }

  static Set<String> _toggled(Set<String> set, String id) =>
      set.contains(id) ? ({...set}..remove(id)) : {...set, id};
}

final filterProvider = NotifierProvider<FilterNotifier, FilterState>(FilterNotifier.new);

/// The website's rules: the way must be in the listing's `ways`; each group
/// with ticked values must match (OR within a group, AND across groups); the
/// query is matched case-insensitively against title and description.
List<ActivismSource> applyFilter(List<ActivismSource> all, FilterState f) {
  final q = f.searchQuery.toLowerCase();
  return all.where((s) {
    if (f.way != null && !s.ways.contains(f.way)) return false;
    if (f.domains.isNotEmpty && !s.domains.any(f.domains.contains)) return false;
    if (f.kinds.isNotEmpty && !f.kinds.contains(s.kind)) return false;
    if (f.regions.isNotEmpty && !f.regions.contains(s.region)) return false;
    if (q.isNotEmpty && !s.title.toLowerCase().contains(q) && !s.description.toLowerCase().contains(q)) {
      return false;
    }
    return true;
  }).toList();
}

final filteredSourcesProvider = Provider<List<ActivismSource>>((ref) {
  return applyFilter(ref.watch(sourcesProvider).value ?? [], ref.watch(filterProvider));
});
