import 'package:aktivizam/providers/filter_provider.dart';
import 'package:aktivizam/providers/sources_provider.dart';
import 'package:aktivizam/theme.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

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
        _group(context, 'TEMA', [
          for (final d in vocab.domains)
            _tile(context, d.name, filter.domains.contains(d.id), () => notifier.toggleDomain(d.id)),
        ]),
        _group(context, 'VRSTA', [
          for (final k in vocab.kinds)
            _tile(context, k.name, filter.kinds.contains(k.id), () => notifier.toggleKind(k.id)),
        ]),
        _group(context, 'MJESTO', [
          for (final r in vocab.regions)
            _tile(context, r.name, filter.regions.contains(r.id), () => notifier.toggleRegion(r.id)),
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

  Widget _group(BuildContext context, String label, List<Widget> tiles) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(top: Space.md, bottom: Space.xs),
          child: Semantics(
            header: true,
            child: Text(
              label,
              style: weighted(
                Theme.of(context).textTheme.labelMedium!.copyWith(
                      color: context.signage.greyText,
                      letterSpacing: 1.0,
                    ),
                FontWeight.w700,
              ),
            ),
          ),
        ),
        ...tiles,
      ],
    );
  }

  Widget _tile(BuildContext context, String title, bool value, VoidCallback onToggle) {
    return CheckboxListTile(
      dense: true,
      contentPadding: EdgeInsets.zero,
      controlAffinity: ListTileControlAffinity.leading,
      title: Text(title, style: Theme.of(context).textTheme.bodyMedium),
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
    useSafeArea: true,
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
              padding: const EdgeInsets.fromLTRB(Space.lg, Space.sm, Space.lg, Space.sm),
              child: const FilterPanel(),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(Space.lg, Space.xs, Space.lg, Space.md),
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
