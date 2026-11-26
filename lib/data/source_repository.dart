import 'dart:convert';

import 'package:aktivizam/data/activism_api.dart';
import 'package:aktivizam/data/activism_source.dart';
import 'package:aktivizam/data/activitsm_categories.dart';
import 'package:aktivizam/data/data_result.dart';
import 'package:aktivizam/data/note.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// The highest `schemaVersion` of `catalog.json` this app can read.
const kSupportedSchemaVersion = 2;

/// The catalog was written for a newer app than this one.
class UnsupportedSchemaException implements Exception {
  final int found;
  final int supported;

  const UnsupportedSchemaException(this.found, {this.supported = kSupportedSchemaVersion});

  @override
  String toString() => 'UnsupportedSchemaException: catalog schemaVersion $found, app supports $supported';
}

class SourceRepository {
  static const _catalogKey = 'catalog.v2';
  static const _legacyKeys = ['catalog.manifest', 'catalog.categories', 'catalog.sources'];
  static const _bundledAsset = 'assets/catalog.json';
  static const _remoteTimeout = Duration(seconds: 10);

  final ActivismApi _api;
  final SharedPreferencesAsync _prefs;

  SourceRepository(this._api, [SharedPreferencesAsync? prefs])
      : _prefs = prefs ?? SharedPreferencesAsync();

  /// Fastest data available on the device: the last saved download, or the
  /// bundled catalog when nothing was saved yet or the bundle is newer
  /// (e.g. right after an app update).
  Future<Catalog> loadLocal() async {
    final bundled = _parse(await rootBundle.loadString(_bundledAsset), DataSource.asset);
    try {
      final cached = await _prefs.getString(_catalogKey);
      if (cached == null) return bundled;
      final parsed = _parse(cached, DataSource.cache);
      final cachedAt = parsed.generatedAt;
      final bundledAt = bundled.generatedAt;
      if (cachedAt != null && bundledAt != null && bundledAt.isAfter(cachedAt)) {
        return bundled;
      }
      return parsed;
    } catch (_) {
      // Corrupt, unreadable or too-new cache — the bundle is always valid.
      return bundled;
    }
  }

  /// Downloads fresh data and saves it for the next launch.
  /// Throws if the catalog can't be fetched or parsed, or if its schema is
  /// newer than this app supports ([UnsupportedSchemaException]); the caller
  /// then keeps its current data.
  Future<Catalog> fetchRemote() async {
    final raw = await _api.getCatalog().timeout(_remoteTimeout);
    // Parse before saving so a broken download never replaces a good cache.
    final catalog = _parse(raw, DataSource.remote);
    await _save(raw);
    return catalog;
  }

  Future<void> _save(String raw) async {
    try {
      await _prefs.setString(_catalogKey, raw);
      // Drop the version-1 cache (three separate files) once v2 is saved.
      await Future.wait(_legacyKeys.map(_prefs.remove));
    } catch (_) {
      // Saving is best-effort; the fresh data is still shown.
    }
  }

  Catalog _parse(String raw, DataSource source) {
    final json = jsonDecode(raw) as Map<String, dynamic>;
    final version = json['schemaVersion'];
    if (version is! int) {
      throw FormatException('catalog.json: schemaVersion missing or not an integer: $version');
    }
    if (version > kSupportedSchemaVersion) throw UnsupportedSchemaException(version);

    final generatedAt = json['generatedAt'];
    final categories = (json['categories'] as List)
        .map((e) => ActivismCategory.fromJson(e as Map<String, dynamic>))
        .toList();
    // Listings resolve their category IDs through ActivismCategories, so it
    // must hold this catalog's categories before the listings are parsed.
    ActivismCategories.setCategories(categories);
    return Catalog(
      categories: categories,
      sources: (json['listings'] as List)
          .map((e) => ActivismSource.fromJson(e as Map<String, dynamic>))
          .toList(),
      // `series` and `events` are optional so an older v2 file still loads.
      series: ((json['series'] as List?) ?? const [])
          .map((e) => Series.fromJson(e as Map<String, dynamic>))
          .toList(),
      notes: ((json['events'] as List?) ?? const [])
          .map((e) => Note.fromJson(e as Map<String, dynamic>))
          .toList()
        ..sort((a, b) => b.date.compareTo(a.date)),
      generatedAt: generatedAt is String ? DateTime.tryParse(generatedAt) : null,
      source: source,
    );
  }
}
