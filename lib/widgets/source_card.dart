import 'package:aktivizam/config.dart';
import 'package:aktivizam/data/activism_source.dart';
import 'package:aktivizam/providers/filter_provider.dart';
import 'package:aktivizam/theme.dart';
import 'package:aktivizam/widgets/common.dart';
import 'package:aktivizam/widgets/suggest_form.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_staggered_grid_view/flutter_staggered_grid_view.dart';

class SourceGrid extends StatelessWidget {
  final List<ActivismSource> sources;
  final int crossAxisCount;
  final void Function(ActivismSource) onTap;
  final Widget? header;

  const SourceGrid({
    super.key,
    required this.sources,
    required this.crossAxisCount,
    required this.onTap,
    this.header,
  });

  @override
  Widget build(BuildContext context) {
    if (crossAxisCount == 1) {
      final offset = header == null ? 0 : 1;
      return ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: sources.length + offset,
        itemBuilder: (context, index) {
          if (index < offset) {
            return Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: header,
            );
          }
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
    final activeCategories = ref.watch(filterProvider).categories;
    final notifier = ref.read(filterProvider.notifier);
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
                    if (source.categories.isNotEmpty)
                      Wrap(
                        spacing: 4,
                        runSpacing: 4,
                        children: source.categories
                            .take(2)
                            .map((e) => CategoryChip(
                                  label: e.nameHr,
                                  selected: activeCategories.contains(e),
                                  onTap: () => notifier.toggleCategory(e, !activeCategories.contains(e)),
                                ))
                            .toList(),
                      ),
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
    final activeCategories = ref.watch(filterProvider).categories;
    final notifier = ref.read(filterProvider.notifier);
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
                  if (source.categories.isNotEmpty) ...[
                    const SizedBox(height: 10),
                    Wrap(
                      spacing: 6,
                      runSpacing: 6,
                      children: source.categories
                          .take(3)
                          .map((e) => CategoryChip(
                                label: e.nameHr,
                                selected: activeCategories.contains(e),
                                onTap: () => notifier.toggleCategory(e, !activeCategories.contains(e)),
                              ))
                          .toList(),
                    ),
                  ],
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
      return Image.network(
        '$kGithubRawBase/assets/screenshots/${source.image}',
        fit: BoxFit.cover,
        errorBuilder: (_, err, stacktrace) {
          debugPrint(err.toString());
          return SourcePlaceholder(title: source.title);
        },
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
