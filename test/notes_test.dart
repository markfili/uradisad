import 'dart:convert';

import 'package:aktivizam/data/activism_api.dart';
import 'package:aktivizam/data/activism_source.dart';
import 'package:aktivizam/data/data_result.dart';
import 'package:aktivizam/data/note.dart';
import 'package:aktivizam/data/source_repository.dart';
import 'package:aktivizam/data/vocabulary.dart';
import 'package:aktivizam/providers/notes_provider.dart';
import 'package:aktivizam/theme.dart';
import 'package:aktivizam/widgets/notes.dart';
import 'package:aktivizam/widgets/source_detail.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences_platform_interface/in_memory_shared_preferences_async.dart';
import 'package:shared_preferences_platform_interface/shared_preferences_async_platform_interface.dart';

class _Api implements ActivismApi {
  final String body;
  _Api(this.body);

  @override
  Future<String> getCatalog() async => body;
}

Map<String, dynamic> _event(String id, String date, {List<Map<String, dynamic>> listings = const []}) => {
      'id': id,
      'series': 'zgbit',
      'title': 'Event $id',
      'date': date,
      'url': 'https://example.org/$id',
      'summary': 'Summary of $id',
      'listings': listings,
    };

String catalogWithNotes({bool includeNotes = true}) => jsonEncode({
      'schemaVersion': kSupportedSchemaVersion,
      'generatedAt': DateTime.utc(2100).toIso8601String(),
      'domains': [
        {'id': 'okolis', 'name': 'Okoliš i klima', 'description': '', 'dcat': ['ENVI']},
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
        {'id': 'tool', 'name': 'Alat'},
      ],
      'regions': [
        {'id': 'zagreb', 'name': 'Zagreb'},
      ],
      'listings': [
        {
          'id': 'zagreen',
          'url': 'https://zagreen.example/',
          'title': 'ZaGreen',
          'description': 'Toplinski otoci',
          'domains': ['okolis'],
          'ways': ['inform'],
          'kind': 'tool',
          'region': 'zagreb',
          'seenAt': ['zgbit-12', 'missing-note'],
        },
        {'id': 'other', 'url': 'https://other.example/', 'title': 'Other', 'description': 'd'},
      ],
      if (includeNotes) ...{
        'series': [
          {'id': 'zgbit', 'title': 'ZG Bit', 'url': 'https://zgbit.example/', 'description': 'Meetup'},
        ],
        'events': [
          _event('zgbit-11', '2026-10-08'),
          _event('zgbit-12', '2026-11-12', listings: [
            {'id': 'zagreen', 'blurb': 'Najzeleniji otok je bolnica Blato.'},
            {'title': 'BizRadar', 'url': 'https://bizradar.example/', 'blurb': 'Poduzetnički radar.'},
          ]),
          _event('zgbit-10', '2026-09-10'),
          _event('zgbit-9', '2025-12-01'),
        ],
      },
    });

Future<Catalog> load(String body) => SourceRepository(_Api(body)).fetchRemote();

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferencesAsyncPlatform.instance = InMemorySharedPreferencesAsync.empty();
  });

  group('parsing', () {
    test('reads series, events and both kinds of note items', () async {
      final catalog = await load(catalogWithNotes());

      expect(catalog.series.single.title, 'ZG Bit');
      final note = catalog.noteById('zgbit-12')!;
      expect(note.date, DateTime(2026, 11, 12));
      expect(note.series, 'zgbit');
      expect(note.items, hasLength(2));
      expect(note.items[0].isListing, isTrue);
      expect(note.items[0].id, 'zagreen');
      expect(note.items[0].blurb, startsWith('Najzeleniji'));
      expect(note.items[1].isListing, isFalse);
      expect(note.items[1].title, 'BizRadar');
      expect(note.items[1].url, 'https://bizradar.example/');
    });

    test('notes are sorted newest first', () async {
      final catalog = await load(catalogWithNotes());
      expect(catalog.notes.map((n) => n.id), ['zgbit-12', 'zgbit-11', 'zgbit-10', 'zgbit-9']);
    });

    test('a catalog without series or events still loads', () async {
      final catalog = await load(catalogWithNotes(includeNotes: false));
      expect(catalog.series, isEmpty);
      expect(catalog.notes, isEmpty);
      expect(catalog.sources, hasLength(2));
    });

    test('listings read seenAt, defaulting to empty', () async {
      final catalog = await load(catalogWithNotes());
      expect(catalog.listingById('zagreen')!.seenAt, ['zgbit-12', 'missing-note']);
      expect(catalog.listingById('other')!.seenAt, isEmpty);
    });

    test('the bundled catalog parses its notes', () async {
      final local = await SourceRepository(_Api('')).loadLocal();
      for (final listing in local.sources) {
        for (final id in listing.seenAt) {
          expect(local.noteById(id), isNotNull, reason: '${listing.id} seenAt $id');
        }
      }
    });
  });

  group('lookups', () {
    test('notesFor resolves seenAt and skips unknown note IDs', () async {
      final catalog = await load(catalogWithNotes());
      final notes = catalog.notesFor(catalog.listingById('zagreen')!);
      expect(notes.map((n) => n.id), ['zgbit-12']);
      expect(catalog.notesFor(catalog.listingById('other')!), isEmpty);
    });

    test('seriesById and listingById return null for unknown IDs', () async {
      final catalog = await load(catalogWithNotes());
      expect(catalog.seriesById('zgbit')!.title, 'ZG Bit');
      expect(catalog.seriesById(null), isNull);
      expect(catalog.seriesById('nope'), isNull);
      expect(catalog.listingById('nope'), isNull);
    });

    test('latestNotesProvider returns the newest three', () async {
      final catalog = await load(catalogWithNotes());
      final container = ProviderContainer(overrides: [
        currentCatalogProvider.overrideWithValue(catalog),
      ]);
      addTearDown(container.dispose);

      expect(container.read(latestNotesProvider).map((n) => n.id), ['zgbit-12', 'zgbit-11', 'zgbit-10']);
    });

    test('hrDate matches the website format', () {
      expect(hrDate(DateTime(2026, 11, 12)), '12. studenoga 2026.');
      expect(hrDate(DateTime(2026, 1, 5)), '5. siječnja 2026.');
    });
  });

  group('NoteScreen', () {
    Future<void> pump(WidgetTester tester, Catalog catalog) async {
      tester.view.physicalSize = const Size(400, 900);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(ProviderScope(
        overrides: [currentCatalogProvider.overrideWithValue(catalog)],
        child: MaterialApp(theme: buildTheme(Brightness.light), home: const NoteScreen(noteId: 'zgbit-12')),
      ));
    }

    testWidgets('shows the note, its listing with blurb and the outside project', (tester) async {
      final catalog = await tester.runAsync(() => load(catalogWithNotes()));
      await pump(tester, catalog!);

      expect(find.text('Event zgbit-12'), findsOneWidget);
      expect(find.text('ZG Bit, 12. studenoga 2026.'), findsOneWidget);
      expect(find.text('Summary of zgbit-12'), findsOneWidget);
      expect(find.text('Stranica događanja ↗'), findsOneWidget);

      expect(find.byType(NoteListingCard), findsOneWidget);
      expect(find.text('ZaGreen'), findsOneWidget);
      expect(find.text('Najzeleniji otok je bolnica Blato.'), findsOneWidget);

      expect(find.byType(NoteExternalCard), findsOneWidget);
      expect(find.text('BizRadar ↗'), findsOneWidget);
      expect(find.text('Poduzetnički radar.'), findsOneWidget);
    });

    testWidgets('tapping a listing opens its detail with "Viđeno na"', (tester) async {
      final catalog = await tester.runAsync(() => load(catalogWithNotes()));
      await pump(tester, catalog!);

      await tester.tap(find.byType(NoteListingCard));
      await tester.pumpAndSettle();

      expect(find.byType(LinkDetailSheet), findsOneWidget);
      expect(find.text('Viđeno na'), findsOneWidget);
      expect(find.text('Event zgbit-12, 12. studenoga 2026.'), findsOneWidget);
    });

    testWidgets('an unknown note ID shows a message instead of crashing', (tester) async {
      await pump(tester, const Catalog(vocabulary: Vocabulary(), sources: <ActivismSource>[], generatedAt: null, source: DataSource.asset));
      expect(find.text('Bilješka nije pronađena.'), findsOneWidget);
    });
  });
}
