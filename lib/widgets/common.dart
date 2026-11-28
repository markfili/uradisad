import 'package:aktivizam/data/vocabulary.dart';
import 'package:aktivizam/theme.dart';
import 'package:aktivizam/widgets/signage.dart';
import 'package:material_ui/material_ui.dart';
import 'package:package_info_plus/package_info_plus.dart';

/// The wordmark: a square sign and the name in the display face.
class Logo extends StatelessWidget {
  const Logo({super.key});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Semantics(
      header: true,
      label: 'Uradi sad',
      excludeSemantics: true,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          SizedBox.square(dimension: 24, child: ColoredBox(color: scheme.onSurface)),
          const SizedBox(width: Space.sm + 2),
          Text('Uradi sad', style: Theme.of(context).textTheme.titleMedium),
        ],
      ),
    );
  }
}

/// A way chip: the way's line square and its name in a 2px rule-coloured
/// box that turns to the text colour when selected (web: `.chip`). With no
/// [way] it is the "Sve" chip, which has no square. A real button: 48dp
/// high, square corners, selected state in semantics.
class LineChip extends StatelessWidget {
  final Way? way;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const LineChip({
    super.key,
    this.way,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final border = selected ? theme.colorScheme.onSurface : context.signage.rule;
    final style = weighted(
      theme.textTheme.labelMedium!,
      selected ? FontWeight.w800 : FontWeight.w600,
    );
    return Semantics(
      button: true,
      selected: selected,
      label: label,
      excludeSemantics: true,
      onTap: onTap,
      child: Material(
        color: Colors.transparent,
        shape: Border.fromBorderSide(BorderSide(color: border, width: 2)),
        child: InkWell(
          onTap: onTap,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: minTarget, minWidth: minTarget),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              mainAxisAlignment: way == null ? MainAxisAlignment.center : MainAxisAlignment.start,
              children: [
                if (way != null)
                  Padding(
                    padding: const EdgeInsets.all(2),
                    child: LineSquare(way: way!, size: lineSquare),
                  ),
                Flexible(
                  child: Padding(
                    padding: EdgeInsets.symmetric(
                      horizontal: way == null ? Space.lg : Space.sm + 2,
                      vertical: Space.sm,
                    ),
                    child: Text(label, style: style),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// A small tag (domain name). Tappable when [onTap] is given.
class CategoryChip extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback? onTap;

  const CategoryChip({super.key, required this.label, this.selected = false, this.onTap});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    // A small square tag (2px rule, ink when ticked) inside a 48dp hit area.
    final chip = Container(
      padding: const EdgeInsets.symmetric(horizontal: Space.sm + 2, vertical: Space.xs + 2),
      decoration: BoxDecoration(
        color: selected ? scheme.onSurface : null,
        border: Border.all(color: selected ? scheme.onSurface : context.signage.rule, width: 2),
      ),
      child: Text(
        label,
        style: theme.textTheme.labelMedium!.copyWith(color: selected ? scheme.surface : scheme.onSurface),
      ),
    );
    if (onTap == null) return chip;
    return Semantics(
      button: true,
      selected: selected,
      label: 'Tema: $label',
      excludeSemantics: true,
      onTap: onTap,
      child: InkWell(
        onTap: onTap,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: minTarget),
          child: Align(widthFactor: 1, child: chip),
        ),
      ),
    );
  }
}

/// The search field of the home page (phone and desktop).
class SearchField extends StatelessWidget {
  final TextEditingController controller;
  final ValueChanged<String> onChanged;

  const SearchField({super.key, required this.controller, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    final grey = context.signage.greyText;
    return TextField(
      controller: controller,
      onChanged: onChanged,
      textInputAction: TextInputAction.search,
      decoration: InputDecoration(
        hintText: 'Pretraži katalog',
        prefixIcon: Icon(Icons.search, color: grey),
        suffixIcon: ValueListenableBuilder<TextEditingValue>(
          valueListenable: controller,
          builder: (_, value, __) => value.text.isEmpty
              ? const SizedBox.shrink()
              : IconButton(
                  icon: Icon(Icons.close, color: grey),
                  tooltip: 'Očisti pretragu',
                  onPressed: () {
                    controller.clear();
                    onChanged('');
                  },
                ),
        ),
      ),
    );
  }
}

class DisclaimerNote extends StatelessWidget {
  const DisclaimerNote({super.key});

  @override
  Widget build(BuildContext context) {
    final grey = context.signage.greyText;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.only(top: Space.md),
      decoration: BoxDecoration(
        border: Border(top: BorderSide(color: context.signage.rule)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(Icons.info_outline, size: 18, color: grey),
          const SizedBox(width: Space.sm),
          Expanded(
            child: Text(
              'Neovisna aplikacija — ne predstavlja Vladu RH niti bilo koje '
              'državno tijelo. Službene informacije potražite na izvornim '
              'stranicama pojedinog resursa.',
              style: Theme.of(context).textTheme.bodySmall!.copyWith(color: grey),
            ),
          ),
        ],
      ),
    );
  }
}

/// "Verzija 1.1.0 (5)" from the installed build; empty until it is read.
class AppVersion extends StatelessWidget {
  const AppVersion({super.key});

  static final Future<PackageInfo> _info = PackageInfo.fromPlatform();

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<PackageInfo>(
      future: _info,
      builder: (context, snap) {
        final info = snap.data;
        if (info == null || info.version.isEmpty) return const SizedBox.shrink();
        final build = info.buildNumber.isEmpty ? '' : ' (${info.buildNumber})';
        return Text(
          'Verzija ${info.version}$build',
          style: Theme.of(context)
              .textTheme
              .labelSmall!
              .copyWith(color: context.signage.greyText),
        );
      },
    );
  }
}
