import 'dart:convert';

import 'package:aktivizam/data/activism_api.dart';
import 'package:aktivizam/data/data_result.dart';
import 'package:aktivizam/data/source_repository.dart';
import 'package:aktivizam/providers/sources_provider.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:shared_preferences_platform_interface/in_memory_shared_preferences_async.dart';
import 'package:shared_preferences_platform_interface/shared_preferences_async_platform_interface.dart';

class FakeApi implements ActivismApi {
  String? catalog;

  FakeApi({this.catalog});

  @override
  Future<String> getCatalog() =>
      catalog == null ? Future.error(Exception('offline')) : Future.value(catalog);
}

/// One `catalog.json` string; [withTimestamp] false omits `generatedAt`.
String catalogJson({
  String title = 'Remote',
  DateTime? at,
  bool withTimestamp = true,
  int schemaVersion = kSupportedSchemaVersion,
}) =>
    jsonEncode({
      'schemaVersion': schemaVersion,
      if (withTimestamp) 'generatedAt': (at ?? DateTime.utc(2100)).toIso8601String(),
      'domains': [
        {'id': 'remote_dom', 'name': 'Udaljeno', 'description': '', 'dcat': ['GOVE']},
      ],
      'ways': [
        {
          'id': 'inform',
          'chip': 'Informacije',
          'imperative': 'Saznaj',
          'firstPerson': 'Tražim informacije',
          'headline': 'saznati',
        },
      ],
      'kinds': [
        {'id': 'data', 'name': 'Podaci'},
      ],
      'regions': [
        {'id': 'zagreb', 'name': 'Zagreb'},
      ],
      'listings': [
        {
          'id': 'example',
          'url': 'https://example.org/',
          'title': title,
          'description': 'd',
          'domains': ['remote_dom'],
          'ways': ['inform'],
          'kind': 'data',
          'region': 'zagreb',
          'organizer': 'Neka Grupa',
          'seenAt': ['zgbit-12'],
        },
      ],
      'series': [],
      'events': [],
    });

FakeApi onlineApi({String title = 'Remote', DateTime? at}) =>
    FakeApi(catalog: catalogJson(title: title, at: at));

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferencesAsyncPlatform.instance = InMemorySharedPreferencesAsync.empty();
  });

  group('SourceRepository', () {
    test('loadLocal falls back to the bundled catalog when nothing is cached', () async {
      final local = await SourceRepository(FakeApi()).loadLocal();

      expect(local.source, DataSource.asset);
      expect(local.sources, isNotEmpty);
      expect(local.vocabulary.domains, isNotEmpty);
      expect(local.generatedAt, isNotNull);
    });

    test('fetchRemote saves data that loadLocal returns on the next launch', () async {
      final remote = await SourceRepository(onlineApi()).fetchRemote();
      expect(remote.source, DataSource.remote);

      final local = await SourceRepository(FakeApi()).loadLocal();
      expect(local.source, DataSource.cache);
      final listing = local.sources.single;
      expect(listing.title, 'Remote');
      expect(listing.id, 'example');
      expect(listing.organizer, 'Neka Grupa');
      expect(local.vocabulary.domains.single.id, 'remote_dom');
    });

    test('a broken download throws and keeps the previous cache', () async {
      await SourceRepository(onlineApi(title: 'Good')).fetchRemote();

      await expectLater(
        SourceRepository(FakeApi(catalog: '{not json')).fetchRemote(),
        throwsA(anything),
      );

      final local = await SourceRepository(FakeApi()).loadLocal();
      expect(local.sources.single.title, 'Good');
    });

    test('the vocabulary and listing IDs parse together', () async {
      final remote = await SourceRepository(onlineApi()).fetchRemote();
      final listing = remote.sources.single;
      expect(listing.domains, ['remote_dom']);
      expect(listing.ways, ['inform']);
      expect(listing.kind, 'data');
      expect(listing.region, 'zagreb');
      final vocab = remote.vocabulary;
      expect(vocab.domain('remote_dom')!.name, 'Udaljeno');
      expect(vocab.domain('remote_dom')!.dcat, ['GOVE']);
      expect(vocab.way('inform')!.firstPerson, 'Tražim informacije');
      expect(vocab.kindName('data'), 'Podaci');
      expect(vocab.regionName('zagreb'), 'Zagreb');
      expect(vocab.kindName('unknown'), 'unknown');
      expect(vocab.regionName('unknown'), 'unknown');
    });

    test('fetchRemote throws when offline', () async {
      await expectLater(SourceRepository(FakeApi()).fetchRemote(), throwsA(anything));
    });

    test('a catalog without schemaVersion is a parse error', () async {
      final json = jsonDecode(catalogJson()) as Map<String, dynamic>..remove('schemaVersion');
      await expectLater(
        SourceRepository(FakeApi(catalog: jsonEncode(json))).fetchRemote(),
        throwsA(isA<FormatException>()),
      );
    });

    test('a missing generatedAt still loads', () async {
      final api = FakeApi(catalog: catalogJson(withTimestamp: false));
      final remote = await SourceRepository(api).fetchRemote();

      expect(remote.source, DataSource.remote);
      expect(remote.generatedAt, isNull);
    });

    test('bundled catalog wins over an older cache (e.g. after an app update)', () async {
      await SourceRepository(onlineApi(at: DateTime.utc(2000))).fetchRemote();

      final local = await SourceRepository(FakeApi()).loadLocal();
      expect(local.source, DataSource.asset);
    });

    test('a corrupt cache falls back to the bundled catalog', () async {
      await SharedPreferencesAsync().setString('catalog.v3', '{bad');

      final local = await SourceRepository(FakeApi()).loadLocal();
      expect(local.source, DataSource.asset);
    });

    test('a higher schemaVersion from the remote keeps the cached data', () async {
      await SourceRepository(onlineApi(title: 'Good')).fetchRemote();

      final future = FakeApi(catalog: catalogJson(title: 'Future', schemaVersion: kSupportedSchemaVersion + 1));
      await expectLater(
        SourceRepository(future).fetchRemote(),
        throwsA(isA<UnsupportedSchemaException>()),
      );

      final local = await SourceRepository(FakeApi()).loadLocal();
      expect(local.source, DataSource.cache);
      expect(local.sources.single.title, 'Good');
    });

    test('a higher schemaVersion in the cache falls back to the bundled catalog', () async {
      await SharedPreferencesAsync().setString(
        'catalog.v3',
        catalogJson(title: 'Future', schemaVersion: kSupportedSchemaVersion + 1),
      );

      final local = await SourceRepository(FakeApi()).loadLocal();
      expect(local.source, DataSource.asset);
    });

    test('a lower schemaVersion in the cache falls back to the bundled catalog', () async {
      await SharedPreferencesAsync().setString(
        'catalog.v3',
        catalogJson(title: 'Old', schemaVersion: kSupportedSchemaVersion - 1),
      );

      final local = await SourceRepository(FakeApi()).loadLocal();
      expect(local.source, DataSource.asset);
    });

    test('a lower schemaVersion from the remote keeps the cached data', () async {
      await SourceRepository(onlineApi(title: 'Good')).fetchRemote();

      final old = FakeApi(catalog: catalogJson(title: 'Old', schemaVersion: kSupportedSchemaVersion - 1));
      await expectLater(
        SourceRepository(old).fetchRemote(),
        throwsA(isA<UnsupportedSchemaException>()),
      );

      final local = await SourceRepository(FakeApi()).loadLocal();
      expect(local.source, DataSource.cache);
      expect(local.sources.single.title, 'Good');
    });

    test('old cache keys are removed after the first save', () async {
      final prefs = SharedPreferencesAsync();
      const legacy = ['catalog.v2', 'catalog.manifest', 'catalog.categories', 'catalog.sources'];
      for (final key in legacy) {
        await prefs.setString(key, 'old');
      }

      await SourceRepository(onlineApi()).fetchRemote();

      for (final key in legacy) {
        expect(await prefs.getString(key), isNull, reason: key);
      }
      expect(await prefs.getString('catalog.v3'), isNotNull);
    });
  });

  group('catalogProvider', () {
    Future<List<Catalog>> collect(FakeApi api) async {
      final container = ProviderContainer(overrides: [
        activismApiProvider.overrideWithValue(api),
      ]);
      addTearDown(container.dispose);

      final emitted = <Catalog>[];
      container.listen<AsyncValue<Catalog>>(catalogProvider, (_, next) {
        if (next.hasValue) emitted.add(next.requireValue);
      });
      // Wait for the stream to finish both steps.
      for (var i = 0; i < 100 && (emitted.isEmpty || emitted.last.isRefreshing); i++) {
        await Future<void>.delayed(const Duration(milliseconds: 10));
      }
      return emitted;
    }

    test('shows local data immediately, then remote data', () async {
      final emitted = await collect(onlineApi());

      expect(emitted.first.source, DataSource.asset);
      expect(emitted.first.isRefreshing, isTrue);
      expect(emitted.first.isStale, isFalse);
      expect(emitted.last.source, DataSource.remote);
      expect(emitted.last.isStale, isFalse);
    });

    test('marks local data as stale once the refresh fails', () async {
      final emitted = await collect(FakeApi());

      expect(emitted.last.source, DataSource.asset);
      expect(emitted.last.isRefreshing, isFalse);
      expect(emitted.last.isStale, isTrue);
    });
  });
}
