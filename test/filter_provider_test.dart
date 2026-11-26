import 'package:aktivizam/data/activism_source.dart';
import 'package:aktivizam/providers/filter_provider.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

ActivismSource _s(
  String id, {
  List<String> domains = const [],
  List<String> ways = const [],
  String kind = '',
  String region = '',
  String description = '',
}) =>
    ActivismSource(
      id: id,
      title: 'Title $id',
      description: description,
      domains: domains,
      ways: ways,
      kind: kind,
      region: region,
    );

final _all = [
  _s('a', domains: ['novac'], ways: ['watch'], kind: 'data', region: 'croatia', description: 'Proračun'),
  _s('b', domains: ['novac', 'vlast'], ways: ['watch', 'inform'], kind: 'tool', region: 'zagreb'),
  _s('c', domains: ['okolis'], ways: ['join'], kind: 'organisation', region: 'zagreb'),
  _s('d'),
];

List<String> _ids(FilterState f) => applyFilter(_all, f).map((s) => s.id).toList();

void main() {
  group('applyFilter', () {
    test('no filter returns everything', () {
      expect(_ids(const FilterState()), ['a', 'b', 'c', 'd']);
    });

    test('way only', () {
      expect(_ids(const FilterState(way: 'watch')), ['a', 'b']);
    });

    test('two domains combine with OR', () {
      expect(_ids(const FilterState(domains: {'vlast', 'okolis'})), ['b', 'c']);
    });

    test('a domain plus a region combine with AND', () {
      expect(_ids(const FilterState(domains: {'novac'}, regions: {'zagreb'})), ['b']);
    });

    test('a way plus a kind plus a query', () {
      const f = FilterState(way: 'watch', kinds: {'data', 'tool'}, searchQuery: 'PRORAČ');
      expect(_ids(f), ['a']);
    });

    test('the query also matches the title', () {
      expect(_ids(const FilterState(searchQuery: 'title c')), ['c']);
    });

    test('a ticked domain that no listing carries returns an empty list', () {
      expect(_ids(const FilterState(domains: {'promet'})), isEmpty);
    });
  });

  group('FilterNotifier', () {
    late ProviderContainer container;
    FilterNotifier notifier() => container.read(filterProvider.notifier);
    FilterState state() => container.read(filterProvider);

    setUp(() {
      container = ProviderContainer();
      addTearDown(container.dispose);
      notifier()
        ..toggleDomain('novac')
        ..toggleKind('data')
        ..toggleRegion('zagreb')
        ..setSearchQuery('x')
        ..selectWay('watch');
    });

    test('toggles add and remove values', () {
      notifier().toggleDomain('novac');
      expect(state().domains, isEmpty);
      notifier().toggleDomain('vlast');
      expect(state().domains, {'vlast'});
    });

    test('selectWay(null) clears the way and keeps the panel and query', () {
      notifier().selectWay(null);
      expect(state().way, isNull);
      expect(state().panelCount, 3);
      expect(state().searchQuery, 'x');
    });

    test('selecting a way keeps the panel filters', () {
      notifier().selectWay('join');
      expect(state().way, 'join');
      expect(state().domains, {'novac'});
      expect(state().kinds, {'data'});
      expect(state().regions, {'zagreb'});
    });

    test('clearPanel keeps the way and query', () {
      notifier().clearPanel();
      expect(state().panelCount, 0);
      expect(state().way, 'watch');
      expect(state().searchQuery, 'x');
    });

    test('clearAll clears everything', () {
      notifier().clearAll();
      expect(state().way, isNull);
      expect(state().panelCount, 0);
      expect(state().searchQuery, '');
    });

    test('panelCount sums the three groups', () {
      expect(state().panelCount, 3);
      notifier().toggleDomain('vlast');
      expect(state().panelCount, 4);
    });
  });
}
