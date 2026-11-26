import 'package:aktivizam/providers/filter_provider.dart';
import 'package:aktivizam/providers/sources_provider.dart';
import 'package:aktivizam/theme.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';

/// Tema, Vrsta and Mjesto as three checkbox groups. Changes apply at once.
class FilterPanel extends ConsumerWidget {
  const FilterPanel({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final vocab = ref.watch(vocabularyProvider);
    final filter = ref.watch(filterProvider);
    final notifier = ref.read(filterProvider.notifier);
    if (vocab == null) return const SizedBox.shrink();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _group('TEMA', [
          for (final d in vocab.domains)
            _tile(d.name, filter.domains.contains(d.id), () => notifier.toggleDomain(d.id)),
        ]),
        _group('VRSTA', [
          for (final k in vocab.kinds)
            _tile(k.name, filter.kinds.contains(k.id), () => notifier.toggleKind(k.id)),
        ]),
        _group('MJESTO', [
          for (final r in vocab.regions)
            _tile(r.name, filter.regions.contains(r.id), () => notifier.toggleRegion(r.id)),
        ]),
        Align(
          alignment: Alignment.centerLeft,
          child: TextButton(
            onPressed: filter.panelCount == 0 ? null : notifier.clearPanel,
            child: const Text('Očisti'),
          ),
        ),
      ],
    );
  }

  Widget _group(String label, List<Widget> tiles) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(top: 12, bottom: 4),
          child: Text(
            label,
            style: GoogleFonts.plusJakartaSans(
              fontSize: 11,
              fontWeight: FontWeight.w700,
              color: textSecondary,
              letterSpacing: 1.0,
            ),
          ),
        ),
        ...tiles,
      ],
    );
  }

  Widget _tile(String title, bool value, VoidCallback onToggle) {
    return CheckboxListTile(
      dense: true,
      contentPadding: EdgeInsets.zero,
      controlAffinity: ListTileControlAffinity.leading,
      visualDensity: VisualDensity.compact,
      title: Text(title, style: const TextStyle(fontSize: 14, color: textPrimary)),
      value: value,
      onChanged: (_) => onToggle(),
    );
  }
}

/// Opens [FilterPanel] in a bottom sheet with a "Prikaži (N)" button.
void showFilterSheet(BuildContext context) {
  showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    builder: (_) => const _FilterSheet(),
  );
}

class _FilterSheet extends ConsumerWidget {
  const _FilterSheet();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final count = ref.watch(filteredSourcesProvider).length;
    return SafeArea(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Flexible(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 8),
              child: const FilterPanel(),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 4, 20, 12),
            child: SizedBox(
              width: double.infinity,
              child: Semantics(
                liveRegion: true,
                child: FilledButton(
                  onPressed: () => Navigator.of(context).pop(),
                  child: Text('Prikaži ($count)'),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
