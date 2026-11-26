import 'package:aktivizam/data/activism_source.dart';
import 'package:aktivizam/data/note.dart';
import 'package:aktivizam/providers/notes_provider.dart';
import 'package:aktivizam/theme.dart';
import 'package:aktivizam/widgets/source_card.dart';
import 'package:aktivizam/widgets/source_detail.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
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

TextStyle _heading(double size) => GoogleFonts.plusJakartaSans(
      fontSize: size,
      fontWeight: FontWeight.w800,
      color: textPrimary,
      height: 1.2,
    );

BoxDecoration _cardDecoration() => BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(12),
      border: Border.all(color: cardBorderColor),
    );

/// "ZG Bit – … · 12. studenoga 2026." — the series (if any) and the date.
class NoteMetaLine extends ConsumerWidget {
  final Note note;

  const NoteMetaLine({super.key, required this.note});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final series = ref.watch(currentCatalogProvider)?.seriesById(note.series);
    final text = [if (series != null) series.title, hrDate(note.date)].join(' · ');
    return Text(text, style: const TextStyle(fontSize: 12, color: textSecondary));
  }
}

class NoteCard extends StatelessWidget {
  final Note note;

  const NoteCard({super.key, required this.note});

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: () => openNote(context, note.id),
        borderRadius: BorderRadius.circular(12),
        child: Ink(
          padding: const EdgeInsets.all(14),
          decoration: _cardDecoration(),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(note.title, style: _heading(16)),
              const SizedBox(height: 4),
              NoteMetaLine(note: note),
              if (note.summary.isNotEmpty) ...[
                const SizedBox(height: 8),
                Text(
                  note.summary,
                  maxLines: 3,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontSize: 13, color: textSecondary, height: 1.4),
                ),
              ],
            ],
          ),
        ),
      ),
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

    return LayoutBuilder(builder: (context, constraints) {
      final wide = constraints.maxWidth >= 700;
      final cards = notes.map((n) => NoteCard(note: n)).toList();
      return Padding(
        padding: const EdgeInsets.only(bottom: 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Iz bilježaka', style: _heading(18)),
            const SizedBox(height: 10),
            if (wide)
              IntrinsicHeight(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    for (var i = 0; i < cards.length; i++) ...[
                      if (i > 0) const SizedBox(width: 12),
                      Expanded(child: cards[i]),
                    ],
                    for (var i = cards.length; i < 3; i++) ...[
                      const SizedBox(width: 12),
                      const Expanded(child: SizedBox()),
                    ],
                  ],
                ),
              )
            else
              for (final card in cards)
                Padding(padding: const EdgeInsets.only(bottom: 10), child: card),
            TextButton(
              onPressed: () => openNotesList(context),
              style: TextButton.styleFrom(foregroundColor: primaryColor, padding: EdgeInsets.zero),
              child: const Text('Sve bilješke →'),
            ),
          ],
        ),
      );
    });
  }
}

/// "Bilješke": every note, grouped by year, newest first.
class NotesScreen extends ConsumerWidget {
  const NotesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final notes = ref.watch(notesProvider);
    final children = <Widget>[];
    int? year;
    for (final note in notes) {
      if (note.date.year != year) {
        year = note.date.year;
        children.add(Padding(
          padding: EdgeInsets.only(top: children.isEmpty ? 0 : 16, bottom: 10),
          child: Text('$year.', style: _heading(18)),
        ));
      }
      children.add(Padding(padding: const EdgeInsets.only(bottom: 10), child: NoteCard(note: note)));
    }

    return _Page(
      title: 'Bilješke',
      children: notes.isEmpty
          ? const [Text('Još nema bilježaka.', style: TextStyle(color: textSecondary))]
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
      return const _Page(
        title: 'Bilješka',
        children: [Text('Bilješka nije pronađena.', style: TextStyle(color: textSecondary))],
      );
    }

    final items = <Widget>[];
    for (final item in note.items) {
      final listing = item.isListing ? catalog!.listingById(item.id!) : null;
      final Widget? card = listing != null
          ? NoteListingCard(source: listing, blurb: item.blurb)
          : item.title != null
              ? NoteExternalCard(item: item)
              : null;
      if (card != null) items.add(Padding(padding: const EdgeInsets.only(bottom: 12), child: card));
    }

    return _Page(
      title: 'Bilješka',
      children: [
        Text(note.title, style: _heading(24)),
        const SizedBox(height: 6),
        NoteMetaLine(note: note),
        if (note.summary.isNotEmpty) ...[
          const SizedBox(height: 12),
          Text(note.summary, style: const TextStyle(fontSize: 15, color: textSecondary, height: 1.6)),
        ],
        if (note.url.isNotEmpty)
          Align(
            alignment: Alignment.centerLeft,
            child: TextButton(
              onPressed: () => _launch(note.url),
              style: TextButton.styleFrom(foregroundColor: primaryColor, padding: EdgeInsets.zero),
              child: const Text('Stranica događanja ↗'),
            ),
          ),
        const SizedBox(height: 12),
        ...items,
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
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: () => openSourceDetail(context, source),
        borderRadius: BorderRadius.circular(12),
        child: Ink(
          padding: const EdgeInsets.all(12),
          decoration: _cardDecoration(),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: SizedBox(width: 64, height: 64, child: SourceImage(source: source)),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(source.title, style: _heading(15)),
                        if (source.organizer != null) ...[
                          const SizedBox(height: 2),
                          Text(source.organizer!, style: const TextStyle(fontSize: 12, color: textSecondary)),
                        ],
                        const SizedBox(height: 4),
                        Text(
                          source.description,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(fontSize: 13, color: textSecondary, height: 1.4),
                        ),
                      ],
                    ),
                  ),
                  const Icon(Icons.chevron_right, color: textSecondary, size: 20),
                ],
              ),
              if (blurb.isNotEmpty) _Blurb(blurb),
            ],
          ),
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
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: url.isEmpty ? null : () => _launch(url),
        borderRadius: BorderRadius.circular(12),
        child: Ink(
          width: double.infinity,
          padding: const EdgeInsets.all(12),
          decoration: _cardDecoration(),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(url.isEmpty ? item.title! : '${item.title} ↗', style: _heading(15)),
              if (item.blurb.isNotEmpty) _Blurb(item.blurb),
            ],
          ),
        ),
      ),
    );
  }
}

class _Blurb extends StatelessWidget {
  final String text;

  const _Blurb(this.text);

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(top: 10),
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(color: chipBgColor, borderRadius: BorderRadius.circular(8)),
      child: Text(text, style: const TextStyle(fontSize: 13, color: textPrimary, height: 1.5)),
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
    return Padding(
      padding: const EdgeInsets.only(top: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Viđeno na', style: _heading(14)),
          const SizedBox(height: 8),
          Wrap(
            spacing: 6,
            runSpacing: 6,
            children: [
              for (final note in notes)
                ActionChip(
                  label: Text('${note.title} · ${hrDate(note.date)}'),
                  labelStyle: const TextStyle(fontSize: 12, color: primaryColor, fontWeight: FontWeight.w600),
                  backgroundColor: chipBgColor,
                  side: BorderSide.none,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                  onPressed: () => openNote(context, note.id),
                ),
            ],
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
      backgroundColor: bgColor,
      appBar: AppBar(
        title: Text(title, style: _heading(18)),
        backgroundColor: Colors.white,
        surfaceTintColor: Colors.white,
        foregroundColor: textPrimary,
        elevation: 0,
        shape: const Border(bottom: BorderSide(color: cardBorderColor)),
      ),
      body: Align(
        alignment: Alignment.topCenter,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 760),
          child: ListView(
            padding: const EdgeInsets.all(20),
            children: children,
          ),
        ),
      ),
    );
  }
}
