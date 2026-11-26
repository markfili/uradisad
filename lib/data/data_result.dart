import 'package:aktivizam/data/activism_source.dart';
import 'package:aktivizam/data/activitsm_categories.dart';
import 'package:aktivizam/data/note.dart';

enum DataSource { remote, cache, asset }

/// Everything the app needs to render, loaded together from one origin.
class Catalog {
  final List<ActivismCategory> categories;
  final List<ActivismSource> sources;
  final List<Series> series;

  /// Newest first.
  final List<Note> notes;
  final DateTime? generatedAt;
  final DataSource source;

  /// True while a background refresh from GitHub is still in flight.
  final bool isRefreshing;

  const Catalog({
    required this.categories,
    required this.sources,
    this.series = const [],
    this.notes = const [],
    required this.generatedAt,
    required this.source,
    this.isRefreshing = false,
  });

  /// Stale only once the refresh has given up and we're still on local data.
  bool get isStale => source != DataSource.remote && !isRefreshing;

  ActivismSource? listingById(String id) => _byId(sources, id, (s) => s.id);

  Series? seriesById(String? id) => id == null ? null : _byId(series, id, (s) => s.id);

  Note? noteById(String id) => _byId(notes, id, (n) => n.id);

  /// The notes that mention [listing] (its `seenAt`), newest first.
  /// IDs that are not in this catalog are skipped.
  List<Note> notesFor(ActivismSource listing) {
    final ids = listing.seenAt.toSet();
    return notes.where((n) => ids.contains(n.id)).toList();
  }

  Catalog copyWith({bool? isRefreshing}) => Catalog(
        categories: categories,
        sources: sources,
        series: series,
        notes: notes,
        generatedAt: generatedAt,
        source: source,
        isRefreshing: isRefreshing ?? this.isRefreshing,
      );

  static T? _byId<T>(List<T> items, String id, String Function(T) idOf) {
    for (final item in items) {
      if (idOf(item) == id) return item;
    }
    return null;
  }
}
