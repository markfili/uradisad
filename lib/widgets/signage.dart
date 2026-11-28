import 'package:aktivizam/data/vocabulary.dart';
import 'package:aktivizam/theme.dart';
import 'package:material_ui/material_ui.dart';

/// A way's line square: flat line colour with its pictogram (DESIGN.md
/// `line-square`). Decorative on its own; the way's name always sits beside
/// it, so it is excluded from semantics.
class LineSquare extends StatelessWidget {
  const LineSquare({super.key, required this.way, this.size = lineSquare});

  final Way way;
  final double size;

  @override
  Widget build(BuildContext context) {
    return ExcludeSemantics(
      child: SizedBox.square(
        dimension: size,
        child: ColoredBox(
          color: way.lineColor,
          child: Icon(way.pictogram, color: way.onLineColor, size: size * 0.55),
        ),
      ),
    );
  }
}

/// A small line badge for a listing: square plus the way's name (imperative, as on the web), so
/// colour never carries the meaning alone (web: `mini_badges`).
class WayBadge extends StatelessWidget {
  const WayBadge({super.key, required this.way});

  final Way way;

  @override
  Widget build(BuildContext context) {
    final style = Theme.of(context).textTheme.labelMedium;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        LineSquare(way: way, size: 22),
        const SizedBox(width: Space.xs + 2),
        Flexible(child: Text(way.imperative, style: style)),
      ],
    );
  }
}

/// Several badges that wrap on narrow widths.
class WayBadges extends StatelessWidget {
  const WayBadges({super.key, required this.ways});

  final List<Way> ways;

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: Space.md - 4,
      runSpacing: Space.xs + 2,
      children: [for (final w in ways) WayBadge(way: w)],
    );
  }
}
