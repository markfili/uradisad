import 'package:aktivizam/data/activism_source.dart';
import 'package:aktivizam/data/vocabulary.dart';
import 'package:aktivizam/providers/filter_provider.dart';
import 'package:aktivizam/providers/sources_provider.dart';
import 'package:aktivizam/theme.dart';
import 'package:aktivizam/widgets/source_card.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  testWidgets('tapping a topic on a card toggles that topic filter, not the card', (tester) async {
    var opened = 0;
    final container = ProviderContainer(overrides: [
      vocabularyProvider.overrideWithValue(const Vocabulary(
        domains: [Domain(id: 'novac', name: 'Novac i tvrtke')],
      )),
    ]);
    addTearDown(container.dispose);

    await tester.pumpWidget(UncontrolledProviderScope(
      container: container,
      child: MaterialApp(
        theme: buildTheme(Brightness.light),
        home: Scaffold(
          body: SourceListCard(
            source: const ActivismSource(id: 'x', title: 'Primjer', domains: ['novac']),
            onTap: () => opened++,
          ),
        ),
      ),
    ));

    final topic = find.bySemanticsLabel('Tema: Novac i tvrtke');
    expect(topic, findsOneWidget);
    expect(tester.getSize(topic).height, greaterThanOrEqualTo(48));

    await tester.tap(topic);
    await tester.pump();
    expect(container.read(filterProvider).domains, {'novac'});
    expect(opened, 0);

    await tester.tap(topic);
    await tester.pump();
    expect(container.read(filterProvider).domains, isEmpty);
  });
}
