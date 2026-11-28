import 'package:aktivizam/data/activism_source.dart';
import 'package:aktivizam/data/vocabulary.dart';
import 'package:aktivizam/providers/sources_provider.dart';
import 'package:aktivizam/theme.dart';
import 'package:aktivizam/widgets/notes.dart';
import 'package:aktivizam/widgets/signage.dart';
import 'package:aktivizam/widgets/source_card.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:share_plus/share_plus.dart';
import 'package:url_launcher/url_launcher.dart';

/// Opens [source] as a dialog on desktop widths, or a bottom sheet otherwise.
void openSourceDetail(BuildContext context, ActivismSource source) {
  final isDesktop = MediaQuery.sizeOf(context).width >= 1024;
  if (isDesktop) {
    showDialog(
      context: context,
      builder: (_) => LinkDetailDialog(source: source),
    );
  } else {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (_) => LinkDetailSheet(source: source),
    );
  }
}

class LinkDetailSheet extends StatelessWidget {
  final ActivismSource source;

  const LinkDetailSheet({super.key, required this.source});

  @override
  Widget build(BuildContext context) {
    final bottomPadding = MediaQuery.of(context).padding.bottom;
    final scheme = Theme.of(context).colorScheme;
    return DraggableScrollableSheet(
      initialChildSize: 0.88,
      minChildSize: 0.5,
      maxChildSize: 0.95,
      builder: (context, scrollController) {
        return ColoredBox(
          color: scheme.surface,
          child: SingleChildScrollView(
            controller: scrollController,
            child: LinkDetailBody(source: source, bottomPadding: bottomPadding),
          ),
        );
      },
    );
  }
}

class LinkDetailDialog extends StatelessWidget {
  final ActivismSource source;

  const LinkDetailDialog({super.key, required this.source});

  @override
  Widget build(BuildContext context) {
    return Dialog(
      clipBehavior: Clip.antiAlias,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 520),
        child: SingleChildScrollView(
          child: LinkDetailBody(source: source, bottomPadding: 0),
        ),
      ),
    );
  }
}

/// The detail of a listing, laid out like the website's station sign: the
/// ways it serves, the title, the description, the primary action, the facts
/// and a small screenshot.
class LinkDetailBody extends ConsumerWidget {
  final ActivismSource source;
  final double bottomPadding;

  const LinkDetailBody({
    super.key,
    required this.source,
    required this.bottomPadding,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final vocab = ref.watch(vocabularyProvider) ?? const Vocabulary();
    final theme = Theme.of(context);
    final text = theme.textTheme;
    final domains = [
      for (final id in source.domains)
        if (vocab.domain(id) != null) vocab.domain(id)!.name,
    ];
    final ways = [
      for (final id in source.ways)
        if (vocab.way(id) != null) vocab.way(id)!,
    ];
    final facts = <(String, String)>[
      if (domains.isNotEmpty) ('Tema', domains.join(', ')),
      if (source.kind.isNotEmpty) ('Vrsta', vocab.kindName(source.kind)),
      if (source.region.isNotEmpty) ('Mjesto', vocab.regionName(source.region)),
      if (source.organizer != null) ('Organizator', source.organizer!),
    ];
    return Padding(
      padding: EdgeInsets.fromLTRB(Space.lg, Space.sm, Space.lg, Space.lg + bottomPadding),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Align(
            alignment: Alignment.centerRight,
            child: IconBtn(
              icon: Icons.close,
              tooltip: 'Zatvori',
              onTap: () => Navigator.of(context).pop(),
            ),
          ),
          for (final w in ways)
            Padding(
              padding: const EdgeInsets.only(bottom: Space.sm),
              child: Row(
                children: [
                  LineSquare(way: w),
                  const SizedBox(width: Space.md - 4),
                  Expanded(child: Text(w.imperative, style: text.titleMedium)),
                ],
              ),
            ),
          const SizedBox(height: Space.sm),
          Semantics(header: true, child: Text(source.title, style: text.headlineMedium)),
          const SizedBox(height: Space.md),
          Text(source.description, style: text.bodyLarge),
          const SizedBox(height: Space.lg),
          Row(
            children: [
              Expanded(
                child: FilledButton.icon(
                  onPressed: source.link.isNotEmpty
                      ? () => launchUrl(
                            Uri.parse(source.link),
                            mode: LaunchMode.externalApplication,
                          )
                      : null,
                  icon: const Icon(Icons.arrow_outward),
                  label: const Text('Otvori stranicu'),
                ),
              ),
              const SizedBox(width: Space.sm),
              IconButton.outlined(
                tooltip: 'Dijeli',
                onPressed: source.link.isNotEmpty
                    ? () => SharePlus.instance.share(
                          ShareParams(
                            title: source.title,
                            text: '${source.title}\n${source.link}',
                          ),
                        )
                    : null,
                icon: const Icon(Icons.share_outlined),
                style: IconButton.styleFrom(
                  minimumSize: const Size(52, 52),
                  side: BorderSide(color: theme.colorScheme.onSurface, width: 2),
                ),
              ),
            ],
          ),
          if (facts.isNotEmpty) ...[
            const SizedBox(height: Space.lg),
            Divider(thickness: 2, color: theme.colorScheme.onSurface),
            const SizedBox(height: Space.sm),
            for (final (label, value) in facts)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: Space.xs + 2),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SizedBox(
                      width: 112,
                      child: Text(label, style: weighted(text.bodyMedium!, FontWeight.w700)),
                    ),
                    Expanded(child: Text(value, style: text.bodyMedium)),
                  ],
                ),
              ),
          ],
          SeenAtSection(source: source),
          const SizedBox(height: Space.lg),
          SizedBox(
            width: 320,
            child: AspectRatio(
              aspectRatio: 16 / 10,
              child: SourceImage(source: source),
            ),
          ),
        ],
      ),
    );
  }
}

/// A 48dp icon button with an accessible name.
class IconBtn extends StatelessWidget {
  final IconData icon;
  final String tooltip;
  final VoidCallback onTap;

  const IconBtn({super.key, required this.icon, required this.tooltip, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return IconButton(
      icon: Icon(icon),
      tooltip: tooltip,
      onPressed: onTap,
      style: IconButton.styleFrom(minimumSize: const Size(minTarget, minTarget)),
    );
  }
}
