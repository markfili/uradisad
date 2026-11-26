import 'dart:ui';

import 'package:aktivizam/data/vocabulary.dart';
import 'package:aktivizam/providers/filter_provider.dart';
import 'package:aktivizam/providers/sources_provider.dart';
import 'package:aktivizam/widgets/want_headline.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

const _vocab = Vocabulary(ways: [
  Way(id: 'inform', chip: 'Informacije', imperative: 'Saznaj', firstPerson: 'Tražim informacije', headline: 'saznati'),
  Way(id: 'watch', chip: 'Transparentnost', imperative: 'Prati', firstPerson: 'Pratim', headline: 'pratiti'),
  Way(id: 'join', chip: 'Zajednica', imperative: 'Uključi se', firstPerson: 'Pridružujem se', headline: 'se uključiti'),
]);

Future<ProviderContainer> _pump(
  WidgetTester tester, {
  Vocabulary? vocab = _vocab,
  bool reduced = false,
}) async {
  final container = ProviderContainer(overrides: [vocabularyProvider.overrideWithValue(vocab)]);
  addTearDown(container.dispose);
  await tester.pumpWidget(UncontrolledProviderScope(
    container: container,
    child: MaterialApp(
      builder: (context, child) => MediaQuery(
        data: MediaQuery.of(context).copyWith(disableAnimations: reduced),
        child: child!,
      ),
      home: const Scaffold(body: WantHeadline()),
    ),
  ));
  return container;
}

Future<void> _step(WidgetTester tester) async {
  await tester.pump(const Duration(seconds: 3));
  await tester.pump(const Duration(milliseconds: 300));
}

Future<void> _end(WidgetTester tester) async {
  await tester.pumpWidget(const SizedBox());
}

void main() {
  testWidgets('rotates through the ways and back to the first', (tester) async {
    await _pump(tester);
    expect(find.text('Želim saznati'), findsOneWidget);
    await _step(tester);
    expect(find.text('Želim pratiti'), findsOneWidget);
    await _step(tester);
    expect(find.text('Želim se uključiti'), findsOneWidget);
    await _step(tester);
    expect(find.text('Želim saznati'), findsOneWidget);
    await _end(tester);
  });

  testWidgets('a press in progress pauses the rotation', (tester) async {
    await _pump(tester);
    final gesture = await tester.startGesture(tester.getCenter(find.text('Želim saznati')));
    await tester.pump(const Duration(seconds: 6));
    expect(find.text('Želim saznati'), findsOneWidget);
    await gesture.cancel();
    await _step(tester);
    expect(find.text('Želim pratiti'), findsOneWidget);
    await _end(tester);
  });

  testWidgets('hovering pauses the rotation, moving away resumes it', (tester) async {
    await _pump(tester);
    final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
    await mouse.addPointer(location: Offset.zero);
    addTearDown(mouse.removePointer);
    await mouse.moveTo(tester.getCenter(find.text('Želim saznati')));
    await tester.pump(const Duration(seconds: 6));
    expect(find.text('Želim saznati'), findsOneWidget);
    await mouse.moveTo(const Offset(700, 500));
    await _step(tester);
    expect(find.text('Želim pratiti'), findsOneWidget);
    await _end(tester);
  });

  testWidgets('keeps one height while the voices rotate', (tester) async {
    // Narrow enough that the longer voices wrap to a second line.
    await tester.binding.setSurfaceSize(const Size(200, 600));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await _pump(tester);
    final heights = <double>{tester.getSize(find.byType(WantHeadline)).height};
    for (var i = 0; i < 3; i++) {
      await _step(tester);
      heights.add(tester.getSize(find.byType(WantHeadline)).height);
    }
    expect(heights, hasLength(1));
    await _end(tester);
  });

  testWidgets('tapping selects the way shown and stops the rotation', (tester) async {
    final container = await _pump(tester);
    await _step(tester);
    await tester.tap(find.text('Želim pratiti'));
    await tester.pump();
    expect(container.read(filterProvider).way, 'watch');
    await tester.pump(const Duration(seconds: 6));
    expect(find.text('Želim pratiti'), findsOneWidget);

    container.read(filterProvider.notifier).selectWay(null);
    await tester.pump();
    expect(find.text('Želim saznati'), findsOneWidget);
    await _step(tester);
    expect(find.text('Želim pratiti'), findsOneWidget);
    await _end(tester);
  });

  testWidgets('reduced motion shows the first-person voice and does not rotate', (tester) async {
    await _pump(tester, reduced: true);
    expect(find.text('Tražim informacije'), findsOneWidget);
    expect(find.text('Zaustavi promjenu teksta'), findsNothing);
    await tester.pump(const Duration(seconds: 6));
    expect(find.text('Tražim informacije'), findsOneWidget);
    await _end(tester);
  });

  testWidgets('a null vocabulary renders nothing', (tester) async {
    await _pump(tester, vocab: null);
    expect(find.byType(Text), findsNothing);
    await _end(tester);
  });
}
