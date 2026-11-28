import 'package:aktivizam/data/activism_source.dart';
import 'package:aktivizam/data/note.dart';
import 'package:aktivizam/providers/notes_provider.dart';
import 'package:aktivizam/theme.dart';
import 'package:aktivizam/widgets/source_card.dart';
import 'package:aktivizam/widgets/source_detail.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:url_launcher/url_launcher.dart';

void openNote(BuildContext context, String noteId) {
  Navigator.of(context).push(MaterialPageRoute<void>(
    builder: (_) => NoteScreen(noteId: noteId),
  ));
}

void openNotesList(BuildContext context) {
  Navigator.of(context).push(MaterialPageRoute<void>(
    builder: (_) => const NotesScreen(),
  ));
}

void _launch(String url) {
  if (url.isEmpty) return;
  launchUrl(Uri.parse(url), mode: LaunchMode.externalApplication);
}

/// "ZG Bit – …, 12. studenoga 2026." — the series (if any) and the date.
class NoteMetaLine extends ConsumerWidget {
  final Note note;

  const NoteMetaLine({super.key, required this.note});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final series = ref.watch(currentCatalogProvider)?.seriesById(note.series);
    final text = [if (series != null) series.title, hrDate(note.date)].join(', ');
    return Text(text, style: Theme.of(context).textTheme.labelMedium?.copyWith(color: context.signage.greyText));
  }
}

class NoteCard extends StatelessWidget {
  final Note note;

  const NoteCard({super.key, required this.note});

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return InkWell(
      onTap: () => openNote(context, note.id),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: Space.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            NoteMetaLine(note: note),
            const SizedBox(height: Space.xs),
            Text(note.title, style: text.titleLarge),
            if (note.summary.isNotEmpty) ...[
              const SizedBox(height: Space.xs),
              Text(note.summary, maxLines: 3, overflow: TextOverflow.ellipsis, style: text.bodyMedium),
            ],
          ],
        ),
      ),
    );
  }
}

/// A stack of rows with a heavy rule on top and a hairline under each.
class _Stops extends StatelessWidget {
  final List<Widget> rows;

  const _Stops(this.rows);

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Divider(thickness: 2, color: Theme.of(context).colorScheme.onSurface),
        for (final row in rows) ...[row, const Divider()],
      ],
    );
  }
}

/// "Iz bilježaka": the latest notes above the catalog. Hidden when there are none.
class NotesTeaser extends ConsumerWidget {
  const NotesTeaser({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final notes = ref.watch(latestNotesProvider);
    if (notes.isEmpty) return const SizedBox.shrink();

    final text = Theme.of(context).textTheme;
    return Padding(
      padding: const EdgeInsets.only(bottom: Space.md),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Semantics(header: true, child: Text('Iz bilježaka', style: text.titleMedium)),
          const SizedBox(height: Space.sm),
          _Stops([for (final n in notes) NoteCard(note: n)]),
          TextButton(
            onPressed: () => openNotesList(context),
            child: const Text('Sve bilješke'),
          ),
        ],
      ),
    );
  }
}

/// "Bilješke": every note, grouped by year, newest first.
class NotesScreen extends ConsumerWidget {
  const NotesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final notes = ref.watch(notesProvider);
    final theme = Theme.of(context);
    final children = <Widget>[];
    int? year;
    var rows = <Widget>[];
    void flush() {
      if (rows.isNotEmpty) children.add(_Stops(rows));
      rows = [];
    }

    for (final note in notes) {
      if (note.date.year != year) {
        flush();
        year = note.date.year;
        children.add(Padding(
          padding: EdgeInsets.only(top: children.isEmpty ? 0 : Space.lg, bottom: Space.sm),
          child: Semantics(header: true, child: Text('$year.', style: theme.textTheme.titleMedium)),
        ));
      }
      rows.add(NoteCard(note: note));
    }
    flush();

    return _Page(
      title: 'Bilješke',
      children: notes.isEmpty
          ? [Text('Još nema bilježaka.', style: theme.textTheme.bodyLarge)]
          : children,
    );
  }
}

/// One note: summary, event link, then each project it mentions with its blurb.
class NoteScreen extends ConsumerWidget {
  final String noteId;

  const NoteScreen({super.key, required this.noteId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final catalog = ref.watch(currentCatalogProvider);
    final note = catalog?.noteById(noteId);
    if (note == null) {
      return _Page(
        title: 'Bilješka',
        children: [Text('Bilješka nije pronađena.', style: Theme.of(context).textTheme.bodyLarge)],
      );
    }

    final text = Theme.of(context).textTheme;
    final items = <Widget>[];
    for (final item in note.items) {
      final listing = item.isListing ? catalog!.listingById(item.id!) : null;
      final Widget? card = listing != null
          ? NoteListingCard(source: listing, blurb: item.blurb)
          : item.title != null
              ? NoteExternalCard(item: item)
              : null;
      if (card != null) items.add(card);
    }

    return _Page(
      title: 'Bilješka',
      children: [
        Semantics(header: true, child: Text(note.title, style: text.headlineMedium)),
        const SizedBox(height: Space.sm),
        NoteMetaLine(note: note),
        if (note.summary.isNotEmpty) ...[
          const SizedBox(height: Space.md),
          Text(note.summary, style: text.bodyLarge),
        ],
        if (note.url.isNotEmpty)
          Align(
            alignment: Alignment.centerLeft,
            child: TextButton(
              onPressed: () => _launch(note.url),
              child: const Text('Stranica događanja ↗'),
            ),
          ),
        const SizedBox(height: Space.md),
        if (items.isNotEmpty) _Stops(items),
      ],
    );
  }
}

/// A catalog listing inside a note, with the note's blurb about it.
class NoteListingCard extends StatelessWidget {
  final ActivismSource source;
  final String blurb;

  const NoteListingCard({super.key, required this.source, required this.blurb});

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return InkWell(
      onTap: () => openSourceDetail(context, source),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: Space.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox(
                  width: 88,
                  child: AspectRatio(aspectRatio: 16 / 10, child: SourceImage(source: source)),
                ),
                const SizedBox(width: Space.md),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(source.title, style: text.titleMedium),
                      if (source.organizer != null) ...[
                        const SizedBox(height: Space.xs),
                        Text(
                          source.organizer!,
                          style: text.labelMedium?.copyWith(color: context.signage.greyText),
                        ),
                      ],
                      const SizedBox(height: Space.xs),
                      Text(
                        source.description,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: text.bodyMedium,
                      ),
                    ],
                  ),
                ),
              ],
            ),
            if (blurb.isNotEmpty) _Blurb(blurb),
          ],
        ),
      ),
    );
  }
}

/// A project mentioned in a note that is not in the catalog.
class NoteExternalCard extends StatelessWidget {
  final NoteItem item;

  const NoteExternalCard({super.key, required this.item});

  @override
  Widget build(BuildContext context) {
    final url = item.url ?? '';
    return InkWell(
      onTap: url.isEmpty ? null : () => _launch(url),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: Space.md),
        child: SizedBox(
          width: double.infinity,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                url.isEmpty ? item.title! : '${item.title} ↗',
                style: Theme.of(context).textTheme.titleMedium,
              ),
              if (item.blurb.isNotEmpty) _Blurb(item.blurb),
            ],
          ),
        ),
      ),
    );
  }
}

/// The note's remark on a project, marked by a bar like the website's `.blurb`.
class _Blurb extends StatelessWidget {
  final String text;

  const _Blurb(this.text);

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(top: Space.sm + 2),
      padding: const EdgeInsets.only(left: Space.md - 4),
      decoration: BoxDecoration(
        border: Border(left: BorderSide(color: theme.colorScheme.onSurface, width: 3)),
      ),
      child: Text(text, style: theme.textTheme.bodyMedium),
    );
  }
}

/// "Viđeno na": the notes that mention [source]. Hidden when there are none.
class SeenAtSection extends ConsumerWidget {
  final ActivismSource source;

  const SeenAtSection({super.key, required this.source});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final notes = ref.watch(currentCatalogProvider)?.notesFor(source) ?? const <Note>[];
    if (notes.isEmpty) return const SizedBox.shrink();
    final text = Theme.of(context).textTheme;
    return Padding(
      padding: const EdgeInsets.only(top: Space.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Semantics(header: true, child: Text('Viđeno na', style: text.titleMedium)),
          const SizedBox(height: Space.xs),
          for (final note in notes)
            InkWell(
              onTap: () => openNote(context, note.id),
              child: ConstrainedBox(
                constraints: const BoxConstraints(minHeight: minTarget),
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: Text(
                    '${note.title}, ${hrDate(note.date)}',
                    style: weighted(text.bodyMedium!, FontWeight.w600).copyWith(
                      color: Theme.of(context).colorScheme.primary,
                      decoration: TextDecoration.underline,
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

/// A plain full-screen page with a back button and a centred, scrollable column.
class _Page extends StatelessWidget {
  final String title;
  final List<Widget> children;

  const _Page({required this.title, required this.children});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(title),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(2),
          child: Divider(thickness: 2, color: Theme.of(context).colorScheme.onSurface),
        ),
      ),
      body: Align(
        alignment: Alignment.topCenter,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 760),
          child: ListView(
            padding: const EdgeInsets.all(Space.md + 4),
            children: children,
          ),
        ),
      ),
    );
  }
}
