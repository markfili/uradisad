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
/// while a way is selected, on hover, focus or press, and via the pause
/// button; with reduced motion it does not rotate at all.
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
  bool _paused = false;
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
    if (ref.read(filterProvider).way != null || _hover || _focus || _pressed || _paused) return;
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
              child: AnimatedSwitcher(
                duration: const Duration(milliseconds: 300),
                child: Text.rich(
                  key: ValueKey(text),
                  TextSpan(
                    style: style,
                    children: [
                      if (!reduced) const TextSpan(text: 'Želim '),
                      TextSpan(
                        text: text,
                        style: const TextStyle(
                          decoration: TextDecoration.underline,
                          color: primaryColor,
                        ),
                      ),
                    ],
                  ),
                ),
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
      child: Row(
        children: [
          Expanded(child: Align(alignment: Alignment.centerLeft, child: headline)),
          if (!reduced && selectedId == null)
            IconButton(
              onPressed: () => setState(() => _paused = !_paused),
              tooltip: _paused ? 'Nastavi promjenu teksta' : 'Zaustavi promjenu teksta',
              icon: Icon(_paused ? Icons.play_arrow_rounded : Icons.pause_rounded),
              color: textSecondary,
              iconSize: 20,
              visualDensity: VisualDensity.compact,
            ),
        ],
      ),
    );
  }
}
