import 'dart:convert';

import 'package:aktivizam/data/activism_api.dart';
import 'package:aktivizam/data/activism_source.dart';
import 'package:aktivizam/data/data_result.dart';
import 'package:aktivizam/data/note.dart';
import 'package:aktivizam/data/vocabulary.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// The `schemaVersion` of `catalog.json` this app reads.
const kSupportedSchemaVersion = 3;

/// The catalog has a `schemaVersion` other than the one this app reads.
class UnsupportedSchemaException implements Exception {
  final int found;
  final int supported;

  const UnsupportedSchemaException(this.found, {this.supported = kSupportedSchemaVersion});

  @override
  String toString() => 'UnsupportedSchemaException: catalog schemaVersion $found, app reads $supported';
}

class SourceRepository {
  static const _catalogKey = 'catalog.v3';
  static const _legacyKeys = ['catalog.v2', 'catalog.manifest', 'catalog.categories', 'catalog.sources'];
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
      // Corrupt, unreadable or wrong-version cache — the bundle is always valid.
      return bundled;
    }
  }

  /// Downloads fresh data and saves it for the next launch.
  /// Throws if the catalog can't be fetched or parsed, or if its schema is
  /// not the version this app reads ([UnsupportedSchemaException]); the caller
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
      // Drop the older caches (v1 files, v2 catalog) once v3 is saved.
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
    if (version != kSupportedSchemaVersion) throw UnsupportedSchemaException(version);

    final generatedAt = json['generatedAt'];
    return Catalog(
      vocabulary: Vocabulary.fromJson(json),
      sources: (json['listings'] as List)
          .map((e) => ActivismSource.fromJson(e as Map<String, dynamic>))
          .toList(),
      // `series` and `events` are optional.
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
