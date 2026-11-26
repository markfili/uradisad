import 'package:aktivizam/providers/filter_provider.dart';
import 'package:aktivizam/providers/sources_provider.dart';
import 'package:aktivizam/widgets/common.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// "Sve" plus one chip per way. A horizontal scroller on phones, a [Wrap] on
/// desktop.
class WayChipRow extends ConsumerWidget {
  final bool wrap;

  const WayChipRow({super.key, this.wrap = false});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final ways = ref.watch(vocabularyProvider)?.ways ?? const [];
    final selected = ref.watch(filterProvider).way;
    final notifier = ref.read(filterProvider.notifier);
    final chips = [
      PillChip(label: 'Sve', selected: selected == null, onTap: () => notifier.selectWay(null)),
      for (final w in ways)
        PillChip(label: w.chip, selected: selected == w.id, onTap: () => notifier.selectWay(w.id)),
    ];
    if (wrap) {
      return Padding(
        padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 8),
        child: Wrap(spacing: 8, runSpacing: 8, children: chips),
      );
    }
    return Container(
      color: Colors.white,
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        child: Row(
          children: [
            for (var i = 0; i < chips.length; i++)
              Padding(padding: EdgeInsets.only(left: i == 0 ? 0 : 8), child: chips[i]),
          ],
        ),
      ),
    );
  }
}
