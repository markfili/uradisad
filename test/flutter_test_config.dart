import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';

/// Loads the bundled Plus Jakarta Sans weights once before any test runs.
/// Otherwise a font finishes loading in the middle of a widget test, and
/// Flutter 3.50+ fails the test over the relayout frame it schedules.
Future<void> testExecutable(FutureOr<void> Function() testMain) async {
  TestWidgetsFlutterBinding.ensureInitialized();
  // The weights bundled in assets/fonts (Regular to ExtraBold).
  for (final weight in [FontWeight.w400, FontWeight.w500, FontWeight.w600, FontWeight.w700, FontWeight.w800]) {
    GoogleFonts.plusJakartaSans(fontWeight: weight);
  }
  await GoogleFonts.pendingFonts();
  await testMain();
}
