import 'package:aktivizam/config.dart';
import 'package:aktivizam/data/activism_source.dart';
import 'package:aktivizam/data/vocabulary.dart';
import 'package:aktivizam/providers/filter_provider.dart';
import 'package:aktivizam/providers/sources_provider.dart';
import 'package:aktivizam/theme.dart';
import 'package:aktivizam/widgets/common.dart';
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
        padding: const EdgeInsets.all(16),
        itemCount: sources.length + offset + tail,
        itemBuilder: (context, index) {
          if (index < offset) {
            return Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: header,
            );
          }
          if (index - offset >= sources.length) return empty;
          final source = sources[index - offset];
          return Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: SourceListCard(
              source: source,
              onTap: () => onTap(source),
            ),
          );
        },
      );
    }

    final grid = SliverMasonryGrid.count(
      crossAxisCount: crossAxisCount,
      crossAxisSpacing: 20,
      mainAxisSpacing: 20,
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
      padding: const EdgeInsets.symmetric(vertical: 32),
      child: Column(
        children: [
          const Text('Nema rezultata', style: TextStyle(fontSize: 16, color: textSecondary)),
          if (onClear != null) ...[
            const SizedBox(height: 12),
            OutlinedButton(onPressed: onClear, child: const Text('Očisti filtre')),
          ],
        ],
      ),
    );
  }
}

/// Up to [max] domain chips (highlighted when ticked in the filter) and the
/// kind name as small text.
class _CardTags extends ConsumerWidget {
  final ActivismSource source;
  final int max;
  final double spacing;

  const _CardTags({required this.source, required this.max, required this.spacing});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final vocab = ref.watch(vocabularyProvider) ?? const Vocabulary();
    final active = ref.watch(filterProvider.select((f) => f.domains));
    final notifier = ref.read(filterProvider.notifier);
    final domains = [
      for (final id in source.domains.take(max))
        if (vocab.domain(id) != null) vocab.domain(id)!,
    ];
    final kind = source.kind.isEmpty ? '' : vocab.kindName(source.kind);
    if (domains.isEmpty && kind.isEmpty) return const SizedBox.shrink();
    return Wrap(
      spacing: spacing,
      runSpacing: spacing,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        for (final d in domains)
          CategoryChip(
            label: d.name,
            selected: active.contains(d.id),
            onTap: () => notifier.toggleDomain(d.id),
          ),
        if (kind.isNotEmpty)
          Text(kind, style: const TextStyle(fontSize: 11, color: textSecondary)),
      ],
    );
  }
}

class SourceListCard extends ConsumerWidget {
  final ActivismSource source;
  final VoidCallback onTap;

  const SourceListCard({super.key, required this.source, required this.onTap});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Card(
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: const BorderSide(color: cardBorderColor),
      ),
      color: Colors.white,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: SizedBox(
                  width: 80,
                  height: 80,
                  child: SourceImage(source: source),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      source.title,
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                        color: textPrimary,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      source.description,
                      style: const TextStyle(
                        fontSize: 13,
                        color: textSecondary,
                        height: 1.4,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 8),
                    _CardTags(source: source, max: 2, spacing: 4),
                  ],
                ),
              ),
              const Icon(Icons.chevron_right, color: textSecondary, size: 20),
            ],
          ),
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
        backgroundColor: Colors.transparent,
        builder: (_) => SuggestSheet(initialUrl: source.link, initialSubject: subject),
      );
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Card(
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: const BorderSide(color: cardBorderColor),
      ),
      color: Colors.white,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Stack(
              children: [
                ClipRRect(
                  borderRadius: const BorderRadius.vertical(top: Radius.circular(12)),
                  child: AspectRatio(
                    aspectRatio: 16 / 9,
                    child: SourceImage(source: source),
                  ),
                ),
                Positioned(
                  top: 4,
                  right: 4,
                  child: PopupMenuButton<String>(
                    icon: const Icon(Icons.more_vert, size: 18, color: Colors.white),
                    style: ButtonStyle(
                      backgroundColor: WidgetStateProperty.all(Colors.black.withValues(alpha: 0.35)),
                      shape: WidgetStateProperty.all(const CircleBorder()),
                      minimumSize: WidgetStateProperty.all(const Size(32, 32)),
                      padding: WidgetStateProperty.all(EdgeInsets.zero),
                    ),
                    onSelected: (value) {
                      if (value == 'suggest') _openSuggestChange(context, ref);
                    },
                    itemBuilder: (_) => [
                      const PopupMenuItem(
                        value: 'suggest',
                        child: Row(
                          children: [
                            Icon(Icons.edit_outlined, size: 16),
                            SizedBox(width: 8),
                            Text('Predloži izmjenu'),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    source.title,
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                      color: textPrimary,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    source.description,
                    style: const TextStyle(
                      fontSize: 13,
                      color: textSecondary,
                      height: 1.4,
                    ),
                  ),
                  const SizedBox(height: 10),
                  _CardTags(source: source, max: 3, spacing: 6),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class SourceImage extends StatelessWidget {
  final ActivismSource source;

  const SourceImage({super.key, required this.source});

  @override
  Widget build(BuildContext context) {
    if (source.image.isNotEmpty) {
      // Bundled screenshots load offline; a listing added after this build
      // only exists on GitHub, so fall back to the network copy.
      return Image.asset(
        'assets/screenshots/${source.image}',
        fit: BoxFit.cover,
        errorBuilder: (_, e, s) => Image.network(
          '$kGithubRawBase/assets/screenshots/${source.image}',
          fit: BoxFit.cover,
          errorBuilder: (_, err, stack) {
            debugPrint(err.toString());
            return SourcePlaceholder(title: source.title);
          },
        ),
      );
    }
    return SourcePlaceholder(title: source.title);
  }
}

class SourcePlaceholder extends StatelessWidget {
  final String title;

  const SourcePlaceholder({super.key, required this.title});

  @override
  Widget build(BuildContext context) {
    return Container(
      color: chipBgColor,
      child: Center(
        child: Text(
          title.isNotEmpty ? title[0].toUpperCase() : '?',
          style: const TextStyle(
            fontSize: 28,
            fontWeight: FontWeight.bold,
            color: primaryColor,
          ),
        ),
      ),
    );
  }
}
