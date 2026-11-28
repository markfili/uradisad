/// A data domain ("Tema"), e.g. `novac`.
class Domain {
  final String id;
  final String name;
  final String description;

  /// DCAT-AP theme codes. Not shown anywhere yet; kept for future consumers.
  final List<String> dcat;

  const Domain({
    required this.id,
    required this.name,
    this.description = '',
    this.dcat = const [],
  });

  factory Domain.fromJson(Map<String, dynamic> json) => Domain(
        id: json['id'] as String,
        name: json['name'] as String,
        description: (json['description'] as String?) ?? '',
        dcat: ((json['dcat'] as List?) ?? const []).cast<String>(),
      );
}

/// A way to act ("Želim …"), with its three stored voices.
class Way {
  final String id;
  final String chip;
  final String imperative;
  final String firstPerson;
  final String headline;

  /// Line colour and the pictogram colour on it, as `#RRGGBB`; empty when
  /// the catalog predates them.
  final String color;
  final String onColor;

  /// Pictogram ID (`eye`, `magnifier-coin`, `document-arrow`, `people`,
  /// `book`, `wrench`).
  final String icon;

  const Way({
    required this.id,
    required this.chip,
    required this.imperative,
    required this.firstPerson,
    required this.headline,
    this.color = '',
    this.onColor = '',
    this.icon = '',
  });

  factory Way.fromJson(Map<String, dynamic> json) => Way(
        id: json['id'] as String,
        chip: json['chip'] as String,
        imperative: json['imperative'] as String,
        firstPerson: json['firstPerson'] as String,
        headline: json['headline'] as String,
        color: (json['color'] as String?) ?? '',
        onColor: (json['onColor'] as String?) ?? '',
        icon: (json['icon'] as String?) ?? '',
      );
}

/// A kind or a region: just an ID and a name.
class VocabTerm {
  final String id;
  final String name;

  const VocabTerm({required this.id, required this.name});

  factory VocabTerm.fromJson(Map<String, dynamic> json) =>
      VocabTerm(id: json['id'] as String, name: json['name'] as String);
}

/// The four vocabularies of `catalog.json`. Listings store IDs only; labels
/// are looked up here.
class Vocabulary {
  final List<Domain> domains;
  final List<Way> ways;
  final List<VocabTerm> kinds;
  final List<VocabTerm> regions;

  const Vocabulary({
    this.domains = const [],
    this.ways = const [],
    this.kinds = const [],
    this.regions = const [],
  });

  factory Vocabulary.fromJson(Map<String, dynamic> catalogJson) {
    List<T> list<T>(String key, T Function(Map<String, dynamic>) parse) =>
        ((catalogJson[key] as List?) ?? const [])
            .map((e) => parse(e as Map<String, dynamic>))
            .toList();
    return Vocabulary(
      domains: list('domains', Domain.fromJson),
      ways: list('ways', Way.fromJson),
      kinds: list('kinds', VocabTerm.fromJson),
      regions: list('regions', VocabTerm.fromJson),
    );
  }

  Domain? domain(String id) => _find(domains, id, (d) => d.id);

  Way? way(String id) => _find(ways, id, (w) => w.id);

  /// The kind's name, or [id] itself when unknown.
  String kindName(String id) => _find(kinds, id, (k) => k.id)?.name ?? id;

  /// The region's name, or [id] itself when unknown.
  String regionName(String id) => _find(regions, id, (r) => r.id)?.name ?? id;

  static T? _find<T>(List<T> items, String id, String Function(T) idOf) {
    for (final item in items) {
      if (idOf(item) == id) return item;
    }
    return null;
  }
}
