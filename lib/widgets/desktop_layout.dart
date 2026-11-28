import 'package:aktivizam/theme.dart';
import 'package:aktivizam/widgets/common.dart';
import 'package:aktivizam/widgets/data_freshness_banner.dart';
import 'package:aktivizam/widgets/filter_panel.dart';
import 'package:material_ui/material_ui.dart';

class DesktopSidebar extends StatelessWidget {
  final VoidCallback onSuggest;

  const DesktopSidebar({
    super.key,
    required this.onSuggest,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 260,
      height: double.infinity,
      decoration: BoxDecoration(
        border: Border(right: BorderSide(color: context.signage.rule)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(Space.lg, Space.lg, Space.lg, Space.md),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: Space.sm),
                  const Logo(),
                  const SizedBox(height: Space.lg),
                  const FilterPanel(),
                ],
              ),
            ),
          ),
          const Padding(
            padding: EdgeInsets.fromLTRB(Space.lg, Space.sm, Space.lg, 0),
            child: DisclaimerNote(),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(Space.lg, Space.sm, Space.lg, Space.md),
            child: SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(
                onPressed: onSuggest,
                icon: const Icon(Icons.add, size: 20),
                label: const Text('Predloži novi resurs'),
              ),
            ),
          ),
          const DataFreshnessBanner(),
          const Padding(
            padding: EdgeInsets.fromLTRB(Space.lg, Space.xs, Space.lg, Space.md),
            child: AppVersion(),
          ),
        ],
      ),
    );
  }
}

class DesktopHeader extends StatelessWidget {
  final int count;
  final TextEditingController searchController;
  final ValueChanged<String> onSearchChanged;

  const DesktopHeader({
    super.key,
    required this.count,
    required this.searchController,
    required this.onSearchChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: Space.xl, vertical: Space.md),
      child: Row(
        children: [
          Expanded(child: SearchField(controller: searchController, onChanged: onSearchChanged)),
          const SizedBox(width: Space.md),
          Semantics(
            liveRegion: true,
            child: Text(
              '$count resursa',
              style: Theme.of(context)
                  .textTheme
                  .bodyMedium!
                  .copyWith(color: context.signage.greyText),
            ),
          ),
        ],
      ),
    );
  }
}
