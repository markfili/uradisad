import 'package:aktivizam/data/data_result.dart';
import 'package:aktivizam/data/note.dart';
import 'package:aktivizam/providers/sources_provider.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// The catalog currently shown, or null while the first load is running.
final currentCatalogProvider = Provider<Catalog?>((ref) {
  return ref.watch(catalogProvider).value;
});

/// All notes, newest first.
final notesProvider = Provider<List<Note>>((ref) {
  return ref.watch(currentCatalogProvider)?.notes ?? const [];
});

/// The notes featured on the home screen ("Iz bilježaka").
final latestNotesProvider = Provider<List<Note>>((ref) {
  return ref.watch(notesProvider).take(3).toList();
});
