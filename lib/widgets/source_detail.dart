import 'package:aktivizam/data/activism_source.dart';
import 'package:aktivizam/data/vocabulary.dart';
import 'package:aktivizam/providers/sources_provider.dart';
import 'package:aktivizam/theme.dart';
import 'package:aktivizam/widgets/common.dart';
import 'package:aktivizam/widgets/notes.dart';
import 'package:aktivizam/widgets/source_card.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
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
      backgroundColor: Colors.transparent,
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
    return DraggableScrollableSheet(
      initialChildSize: 0.88,
      minChildSize: 0.5,
      maxChildSize: 0.95,
      builder: (context, scrollController) {
        return Container(
          decoration: const BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
          ),
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 12),
                child: Container(
                  width: 36,
                  height: 4,
                  decoration: BoxDecoration(
                    color: const Color(0xFFD1D5DB),
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              Expanded(
                child: SingleChildScrollView(
                  controller: scrollController,
                  child: LinkDetailBody(
                    source: source,
                    bottomPadding: bottomPadding,
                  ),
                ),
              ),
            ],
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
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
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
    final domains = [
      for (final id in source.domains)
        if (vocab.domain(id) != null) vocab.domain(id)!,
    ];
    final ways = [
      for (final id in source.ways)
        if (vocab.way(id) != null) vocab.way(id)!,
    ];
    final facts = [
      if (source.kind.isNotEmpty) vocab.kindName(source.kind),
      if (source.region.isNotEmpty) vocab.regionName(source.region),
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Stack(
          children: [
            AspectRatio(
              aspectRatio: 16 / 9,
              child: SourceImage(source: source),
            ),
            Positioned(
              top: 12,
              right: 12,
              child: Row(
                children: [
                  IconBtn(
                    icon: Icons.close,
                    onTap: () => Navigator.of(context).pop(),
                  ),
                ],
              ),
            ),
          ],
        ),

        Padding(
          padding: EdgeInsets.fromLTRB(24, 20, 24, 24 + bottomPadding),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (source.organizer != null)
                Text(
                  source.organizer!,
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    color: primaryColor,
                    letterSpacing: 0.8,
                  ),
                ),
              if (source.organizer != null) const SizedBox(height: 4),
              Text(
                source.title,
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 22,
                  fontWeight: FontWeight.w800,
                  color: textPrimary,
                  height: 1.2,
                ),
              ),
              const SizedBox(height: 12),

              if (domains.isNotEmpty)
                Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  children: [for (final d in domains) CategoryChip(label: d.name)],
                ),
              if (facts.isNotEmpty) ...[
                const SizedBox(height: 8),
                Text(
                  facts.join(' · '),
                  style: const TextStyle(fontSize: 13, color: textSecondary),
                ),
              ],
              for (final w in ways) ...[
                const SizedBox(height: 6),
                Text(
                  w.imperative,
                  style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: primaryColor),
                ),
              ],

              const SizedBox(height: 16),
              const Divider(color: cardBorderColor),
              const SizedBox(height: 16),

              Text(
                source.description,
                style: const TextStyle(
                  fontSize: 15,
                  color: textSecondary,
                  height: 1.6,
                ),
              ),

              if (source.link.isNotEmpty) ...[
                const SizedBox(height: 16),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  decoration: BoxDecoration(
                    color: chipBgColor,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(Icons.link, size: 14, color: primaryColor),
                      const SizedBox(width: 6),
                      Flexible(
                        child: Text(
                          source.link,
                          style: const TextStyle(
                            fontSize: 12,
                            color: primaryColor,
                            fontWeight: FontWeight.w500,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                ),
              ],

              SeenAtSection(source: source),

              const SizedBox(height: 24),

              Row(
                children: [
                  Expanded(
                    child: Tooltip(
                      message: source.link,
                      child: FilledButton.icon(
                        onPressed: source.link.isNotEmpty
                            ? () => launchUrl(
                                  Uri.parse(source.link),
                                  mode: LaunchMode.externalApplication,
                                )
                            : null,
                        icon: const Icon(Icons.open_in_new, size: 16),
                        label: const Text('Posjeti stranicu'),
                        style: FilledButton.styleFrom(
                          backgroundColor: primaryColor,
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                          textStyle: GoogleFonts.plusJakartaSans(
                            fontSize: 14,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  OutlinedButton.icon(
                    onPressed: source.link.isNotEmpty
                        ? () => SharePlus.instance.share(
                              ShareParams(
                                title: source.title,
                                text: '${source.title}\n${source.link}',
                              ),
                            )
                        : null,
                    icon: const Icon(Icons.share_outlined, size: 16),
                    label: const Text('Dijeli'),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: textPrimary,
                      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
                      side: const BorderSide(color: cardBorderColor),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      textStyle: GoogleFonts.plusJakartaSans(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class IconBtn extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;

  const IconBtn({super.key, required this.icon, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          width: 36,
          height: 36,
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: 0.9),
            borderRadius: BorderRadius.circular(10),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.08),
                blurRadius: 8,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: Icon(icon, size: 18, color: textPrimary),
        ),
      ),
    );
  }
}
