import 'package:aktivizam/providers/filter_provider.dart';
import 'package:aktivizam/providers/sources_provider.dart';
import 'package:aktivizam/theme.dart';
import 'package:aktivizam/widgets/common.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// "Sve" plus one chip per way. On phones a two-column grid with "Sve"
/// across both columns; with [wrap] a [Wrap] that flows to the width.
class WayChipRow extends ConsumerWidget {
  final bool wrap;

  /// Horizontal page padding.
  final double inset;

  const WayChipRow({super.key, this.wrap = false, this.inset = Space.md});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final ways = ref.watch(vocabularyProvider)?.ways ?? const [];
    final selected = ref.watch(filterProvider).way;
    final notifier = ref.read(filterProvider.notifier);
    final all = LineChip(
      label: 'Sve',
      selected: selected == null,
      onTap: () => notifier.selectWay(null),
    );
    final chips = [
      for (final w in ways)
        LineChip(
          way: w,
          label: w.imperative,
          selected: selected == w.id,
          onTap: () => notifier.selectWay(w.id),
        ),
    ];
    final padding = EdgeInsets.symmetric(horizontal: inset, vertical: Space.sm + 4);
    if (wrap) {
      return Padding(
        padding: padding,
        child: Wrap(spacing: Space.sm, runSpacing: Space.sm, children: [all, ...chips]),
      );
    }
    return Padding(
      padding: padding,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          all,
          for (var i = 0; i < chips.length; i += 2) ...[
            const SizedBox(height: Space.sm),
            IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Expanded(child: chips[i]),
                  const SizedBox(width: Space.sm),
                  Expanded(child: i + 1 < chips.length ? chips[i + 1] : const SizedBox.shrink()),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}
