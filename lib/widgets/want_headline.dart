import 'dart:async';

import 'package:aktivizam/data/vocabulary.dart';
import 'package:aktivizam/providers/filter_provider.dart';
import 'package:aktivizam/providers/sources_provider.dart';
import 'package:aktivizam/theme.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';

/// "Želim" plus a rotating way: every 3 s the underlined part changes to the next
/// way's headline voice. Tapping it selects the way shown. Rotation pauses
/// while a way is selected and on hover, focus or press; with reduced motion
/// it does not rotate at all. Its height is that of the longest voice, so the
/// rotation never moves the content below it.
class WantHeadline extends ConsumerStatefulWidget {
  const WantHeadline({super.key});

  @override
  ConsumerState<WantHeadline> createState() => _WantHeadlineState();
}

class _WantHeadlineState extends ConsumerState<WantHeadline> {
  Timer? _timer;
  int _index = 0;
  bool _hover = false;
  bool _focus = false;
  bool _pressed = false;
  int _pressedIndex = 0;

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(const Duration(seconds: 3), (_) => _tick());
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  void _tick() {
    if (!mounted) return;
    final ways = ref.read(vocabularyProvider)?.ways ?? const [];
    if (ways.isEmpty || MediaQuery.disableAnimationsOf(context)) return;
    if (ref.read(filterProvider).way != null || _hover || _focus || _pressed) return;
    setState(() => _index = (_index + 1) % ways.length);
  }

  @override
  Widget build(BuildContext context) {
    final ways = ref.watch(vocabularyProvider)?.ways ?? const <Way>[];
    if (ways.isEmpty) return const SizedBox.shrink();
    final selectedId = ref.watch(filterProvider.select((f) => f.way));
    final reduced = MediaQuery.disableAnimationsOf(context);

    // Back to the first way when "Sve" is chosen.
    ref.listen<String?>(filterProvider.select((f) => f.way), (prev, next) {
      if (next == null && prev != null) setState(() => _index = 0);
    });

    final selectedIndex = selectedId == null ? -1 : ways.indexWhere((w) => w.id == selectedId);
    final shownIndex = selectedIndex >= 0 ? selectedIndex : _index % ways.length;
    final way = ways[shownIndex];
    final text = reduced ? way.firstPerson : way.headline;
    final sentence = reduced ? text : 'Želim $text';
    final style = GoogleFonts.plusJakartaSans(fontSize: 22, fontWeight: FontWeight.w800, color: textPrimary);

    final headline = Semantics(
      button: true,
      liveRegion: false,
      label: sentence,
      excludeSemantics: true,
      onTap: () => ref.read(filterProvider.notifier).selectWay(way.id),
      child: MouseRegion(
        cursor: SystemMouseCursors.click,
        onEnter: (_) => _hover = true,
        onExit: (_) => _hover = false,
        child: Focus(
          onFocusChange: (f) => _focus = f,
          child: Listener(
            onPointerDown: (_) {
              _pressed = true;
              _pressedIndex = shownIndex;
            },
            onPointerUp: (_) => _pressed = false,
            onPointerCancel: (_) => _pressed = false,
            child: GestureDetector(
              onTap: () => ref.read(filterProvider.notifier).selectWay(ways[_pressedIndex].id),
              // Reserve the height of the longest voice at this width, so the
              // layout below does not jump when a voice wraps to more lines.
              child: LayoutBuilder(
                builder: (context, constraints) {
                  final scaler = MediaQuery.textScalerOf(context);
                  var height = 0.0;
                  for (final w in ways) {
                    final painter = TextPainter(
                      text: _span(reduced ? w.firstPerson : w.headline, reduced, style),
                      textDirection: TextDirection.ltr,
                      textScaler: scaler,
                    )..layout(maxWidth: constraints.maxWidth);
                    if (painter.height > height) height = painter.height;
                    painter.dispose();
                  }
                  return SizedBox(
                    height: height,
                    child: Align(
                      alignment: Alignment.topLeft,
                      child: AnimatedSwitcher(
                        duration: const Duration(milliseconds: 300),
                        layoutBuilder: (current, previous) => Stack(
                          alignment: Alignment.topLeft,
                          children: [...previous, if (current != null) current],
                        ),
                        child: Text.rich(key: ValueKey(text), _span(text, reduced, style)),
                      ),
                    ),
                  );
                },
              ),
            ),
          ),
        ),
      ),
    );

    return Container(
      color: Colors.white,
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 4),
      child: headline,
    );
  }

  static TextSpan _span(String text, bool reduced, TextStyle style) => TextSpan(
        style: style,
        children: [
          if (!reduced) const TextSpan(text: 'Želim '),
          TextSpan(
            text: text,
            style: const TextStyle(decoration: TextDecoration.underline, color: primaryColor),
          ),
        ],
      );
}
