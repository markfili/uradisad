import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

/// Loads the two bundled variable fonts once before any test runs.
/// Otherwise a font finishes loading in the middle of a widget test, and
/// Flutter 3.50+ fails the test over the relayout frame it schedules.
Future<void> testExecutable(FutureOr<void> Function() testMain) async {
  TestWidgetsFlutterBinding.ensureInitialized();
  for (final (family, file) in [
    ('BigShoulders', 'BigShoulders-Variable.ttf'),
    ('AtkinsonHyperlegibleNext', 'AtkinsonHyperlegibleNext-Variable.ttf'),
  ]) {
    await (FontLoader(family)..addFont(rootBundle.load('assets/fonts/$file'))).load();
  }
  await testMain();
}
