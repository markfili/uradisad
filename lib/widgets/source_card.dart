import 'package:aktivizam/config.dart';
import 'package:aktivizam/data/activism_source.dart';
import 'package:aktivizam/data/vocabulary.dart';
import 'package:aktivizam/providers/filter_provider.dart';
import 'package:aktivizam/providers/sources_provider.dart';
import 'package:aktivizam/theme.dart';
import 'package:aktivizam/widgets/common.dart';
import 'package:aktivizam/widgets/signage.dart';
import 'package:aktivizam/widgets/suggest_form.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_staggered_grid_view/flutter_staggered_grid_view.dart';

class SourceGrid extends StatelessWidget {
  final List<ActivismSource> sources;
  final int crossAxisCount;
  final void Function(ActivismSource) onTap;
  final Widget? header;

  /// Called by the "Očisti filtre" button of the empty state.
  final VoidCallback? onClearFilters;

  const SourceGrid({
    super.key,
    required this.sources,
    required this.crossAxisCount,
    required this.onTap,
    this.header,
    this.onClearFilters,
  });

  @override
  Widget build(BuildContext context) {
    final empty = sources.isEmpty ? _EmptyState(onClear: onClearFilters) : null;
    if (crossAxisCount == 1) {
      final offset = header == null ? 0 : 1;
      final tail = empty == null ? 0 : 1;
      return ListView.builder(
        padding: const EdgeInsets.symmetric(horizontal: Space.md, vertical: Space.sm),
        itemCount: sources.length + offset + tail,
        itemBuilder: (context, index) {
          if (index < offset) {
            return Padding(
              padding: const EdgeInsets.only(bottom: Space.sm),
              child: header,
            );
          }
          if (index - offset >= sources.length) return empty;
          final source = sources[index - offset];
          return Column(
            children: [
              if (index - offset == 0) Divider(thickness: 2, color: Theme.of(context).colorScheme.onSurface),
              SourceListCard(source: source, onTap: () => onTap(source)),
              const Divider(),
            ],
          );
        },
      );
    }

    final grid = SliverMasonryGrid.count(
      crossAxisCount: crossAxisCount,
      crossAxisSpacing: Space.lg,
      mainAxisSpacing: Space.lg,
      childCount: sources.length,
      itemBuilder: (context, index) => SourceGridCard(
        source: sources[index],
        onTap: () => onTap(sources[index]),
      ),
    );
    return CustomScrollView(
      slivers: [
        if (header != null)
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(24, 24, 24, 0),
            sliver: SliverToBoxAdapter(child: header),
          ),
        SliverPadding(
          padding: EdgeInsets.fromLTRB(24, header == null ? 24 : 4, 24, 24),
          sliver: grid,
        ),
        if (empty != null) SliverToBoxAdapter(child: empty),
      ],
    );
  }
}

class _EmptyState extends StatelessWidget {
  final VoidCallback? onClear;

  const _EmptyState({this.onClear});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: Space.xl),
      child: Column(
        children: [
          Text(
            'Nema rezultata',
            style: Theme.of(context).textTheme.bodyLarge?.copyWith(color: context.signage.greyText),
          ),
          if (onClear != null) ...[
            const SizedBox(height: Space.md),
            OutlinedButton(onPressed: onClear, child: const Text('Očisti filtre')),
          ],
        ],
      ),
    );
  }
}

/// The text of a stop: way badges, kind and region, title, description
/// (web: `.stop-body`).
class _StopBody extends ConsumerWidget {
  final ActivismSource source;
  final int descriptionLines;

  const _StopBody({required this.source, this.descriptionLines = 3});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final vocab = ref.watch(vocabularyProvider) ?? const Vocabulary();
    final theme = Theme.of(context);
    final ways = [
      for (final id in source.ways)
        if (vocab.way(id) != null) vocab.way(id)!,
    ];
    final kind = source.kind.isNotEmpty ? vocab.kindName(source.kind) : '';
    final region = source.region.isNotEmpty ? vocab.regionName(source.region) : '';
    final metaStyle = theme.textTheme.labelMedium;
    // Topics are tappable: one tap filters the catalog by that topic.
    final activeDomains = ref.watch(filterProvider.select((f) => f.domains));
    final domains = [
      for (final id in source.domains)
        if (vocab.domain(id) != null) vocab.domain(id)!,
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (ways.isNotEmpty) ...[
          WayBadges(ways: ways),
          const SizedBox(height: Space.xs + 2),
        ],
        // Kind over region, told apart by weight, not by a separator.
        if (kind.isNotEmpty || region.isNotEmpty)
          Text.rich(
            TextSpan(children: [
              if (kind.isNotEmpty) TextSpan(text: kind, style: metaStyle),
              if (kind.isNotEmpty && region.isNotEmpty) const TextSpan(text: '   '),
              if (region.isNotEmpty)
                TextSpan(
                  text: region,
                  style: weighted(metaStyle!, FontWeight.w400).copyWith(color: context.signage.greyText),
                ),
            ]),
          ),
        const SizedBox(height: Space.xs),
        Text(source.title, style: theme.textTheme.titleLarge),
        const SizedBox(height: Space.xs),
        Text(
          source.description,
          style: theme.textTheme.bodyMedium,
          maxLines: descriptionLines,
          overflow: TextOverflow.ellipsis,
        ),
        if (domains.isNotEmpty)
          Wrap(
            spacing: Space.sm,
            children: [
              for (final d in domains)
                CategoryChip(
                  label: d.name,
                  selected: activeDomains.contains(d.id),
                  onTap: () => ref.read(filterProvider.notifier).toggleDomain(d.id),
                ),
            ],
          ),
      ],
    );
  }
}

/// A stop row of the list: thumbnail beside the text, no box. Rows are
/// separated by dividers drawn by the list.
class SourceListCard extends StatelessWidget {
  final ActivismSource source;
  final VoidCallback onTap;

  const SourceListCard({super.key, required this.source, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: Space.md),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(
              width: 88,
              child: AspectRatio(aspectRatio: 16 / 10, child: SourceImage(source: source)),
            ),
            const SizedBox(width: Space.md),
            Expanded(child: _StopBody(source: source)),
          ],
        ),
      ),
    );
  }
}

class SourceGridCard extends ConsumerWidget {
  final ActivismSource source;
  final VoidCallback onTap;

  const SourceGridCard({super.key, required this.source, required this.onTap});

  void _openSuggestChange(BuildContext context, WidgetRef ref) {
    final subject = 'Zahtjev za izmjenu: ${source.title}';
    final isDesktop = MediaQuery.sizeOf(context).width >= 1024;
    if (isDesktop) {
      showDialog(
        context: context,
        builder: (_) => SuggestDialog(initialUrl: source.link, initialSubject: subject),
      );
    } else {
      showModalBottomSheet(
        context: context,
        isScrollControlled: true,
        builder: (_) => SuggestSheet(initialUrl: source.link, initialSubject: subject),
      );
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final scheme = Theme.of(context).colorScheme;
    return DecoratedBox(
      decoration: BoxDecoration(border: Border(top: BorderSide(color: scheme.onSurface, width: 2))),
      child: Stack(
        children: [
          InkWell(
            onTap: onTap,
            child: Padding(
              padding: const EdgeInsets.only(top: Space.md, bottom: Space.md),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  AspectRatio(aspectRatio: 16 / 10, child: SourceImage(source: source)),
                  const SizedBox(height: Space.md),
                  _StopBody(source: source, descriptionLines: 4),
                ],
              ),
            ),
          ),
          Positioned(
            top: Space.lg,
            right: Space.sm,
            child: PopupMenuButton<String>(
              tooltip: 'Više radnji za ${source.title}',
              icon: Icon(Icons.more_vert, color: scheme.onSurface),
              style: IconButton.styleFrom(
                backgroundColor: scheme.surface.withValues(alpha: 0.9),
                minimumSize: const Size(minTarget, minTarget),
              ),
              onSelected: (value) {
                if (value == 'suggest') _openSuggestChange(context, ref);
              },
              itemBuilder: (_) => const [
                PopupMenuItem(
                  value: 'suggest',
                  child: Row(
                    children: [
                      Icon(Icons.edit_outlined),
                      SizedBox(width: Space.sm),
                      Text('Predloži izmjenu'),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

const _greyscale = ColorFilter.matrix(<double>[
  0.2126, 0.7152, 0.0722, 0, 0,
  0.2126, 0.7152, 0.0722, 0, 0,
  0.2126, 0.7152, 0.0722, 0, 0,
  0, 0, 0, 1, 0,
]);

/// A listing's screenshot, greyscale as on the web. Decorative: the title
/// always sits beside it, so it is excluded from semantics. Decoded at its
/// displayed width, not at full size.
class SourceImage extends StatelessWidget {
  final ActivismSource source;
  final bool grayscale;

  const SourceImage({super.key, required this.source, this.grayscale = true});

  @override
  Widget build(BuildContext context) {
    final dpr = MediaQuery.devicePixelRatioOf(context);
    return ExcludeSemantics(
      child: LayoutBuilder(builder: (context, constraints) {
        final cacheWidth = constraints.hasBoundedWidth && constraints.maxWidth > 0
            ? (constraints.maxWidth * dpr).round()
            : null;
        Widget child = _image(cacheWidth);
        if (grayscale) child = ColorFiltered(colorFilter: _greyscale, child: child);
        return ClipRect(child: child);
      }),
    );
  }

  Widget _image(int? cacheWidth) {
    if (source.image.isEmpty) return SourcePlaceholder(title: source.title);
    // Bundled screenshots load offline; a listing added after this build
    // only exists on GitHub, so fall back to the network copy.
    return Image.asset(
      'assets/screenshots/${source.image}',
      fit: BoxFit.cover,
      alignment: Alignment.topCenter,
      cacheWidth: cacheWidth,
      excludeFromSemantics: true,
      errorBuilder: (_, e, s) => Image.network(
        '$kGithubRawBase/assets/screenshots/${source.image}',
        fit: BoxFit.cover,
        alignment: Alignment.topCenter,
        cacheWidth: cacheWidth,
        excludeFromSemantics: true,
        errorBuilder: (_, err, stack) {
          debugPrint(err.toString());
          return SourcePlaceholder(title: source.title);
        },
      ),
    );
  }
}

class SourcePlaceholder extends StatelessWidget {
  final String title;

  const SourcePlaceholder({super.key, required this.title});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return ColoredBox(
      color: theme.colorScheme.surfaceContainer,
      child: Center(
        child: Text(
          title.isNotEmpty ? title[0].toUpperCase() : '?',
          style: theme.textTheme.headlineSmall,
        ),
      ),
    );
  }
}
