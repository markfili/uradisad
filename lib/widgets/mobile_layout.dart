import 'package:aktivizam/providers/filter_provider.dart';
import 'package:aktivizam/theme.dart';
import 'package:aktivizam/widgets/common.dart';
import 'package:aktivizam/widgets/filter_panel.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Logo and the suggest button. The caller provides the safe area.
class MobileHeader extends StatelessWidget {
  final VoidCallback onSuggest;

  const MobileHeader({super.key, required this.onSuggest});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(left: Space.md, right: Space.xs, top: Space.xs, bottom: Space.xs),
      child: Row(
        children: [
          const Expanded(child: Align(alignment: Alignment.centerLeft, child: Logo())),
          IconButton(
            icon: const Icon(Icons.add_circle_outline),
            tooltip: 'Predloži novi resurs',
            onPressed: onSuggest,
          ),
        ],
      ),
    );
  }
}

class MobileSearchBar extends StatelessWidget {
  final TextEditingController controller;
  final ValueChanged<String> onChanged;
  final double inset;

  const MobileSearchBar({
    super.key,
    required this.controller,
    required this.onChanged,
    this.inset = Space.md,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.fromLTRB(inset, Space.md, inset, 0),
      child: SearchField(controller: controller, onChanged: onChanged),
    );
  }
}

/// Opens the filter bottom sheet; shows how many panel values are ticked.
class MobileFilterButton extends ConsumerWidget {
  final double inset;

  const MobileFilterButton({super.key, this.inset = Space.md});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final count = ref.watch(filterProvider.select((f) => f.panelCount));
    return Padding(
      padding: EdgeInsets.fromLTRB(inset, 0, inset, Space.sm + 2),
      child: Align(
        alignment: Alignment.centerLeft,
        child: OutlinedButton.icon(
          onPressed: () => showFilterSheet(context),
          icon: const Icon(Icons.tune, size: 20),
          label: Text(count > 0 ? 'Filteri ($count)' : 'Filteri'),
        ),
      ),
    );
  }
}
