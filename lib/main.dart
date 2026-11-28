import 'package:aktivizam/data/activism_source.dart';
import 'package:aktivizam/providers/filter_provider.dart';
import 'package:aktivizam/theme.dart';
import 'package:aktivizam/widgets/app_update_gate.dart';
import 'package:aktivizam/widgets/common.dart';
import 'package:aktivizam/widgets/data_freshness_banner.dart';
import 'package:aktivizam/widgets/desktop_layout.dart';
import 'package:aktivizam/widgets/mobile_layout.dart';
import 'package:aktivizam/widgets/notes.dart';
import 'package:aktivizam/widgets/source_card.dart';
import 'package:aktivizam/widgets/source_detail.dart';
import 'package:aktivizam/widgets/suggest_form.dart';
import 'package:aktivizam/widgets/want_headline.dart';
import 'package:aktivizam/widgets/way_chip_row.dart';
import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

void main() {
  // Fonts are bundled in assets/fonts/ — never download them from Google at runtime.
  LicenseRegistry.addLicense(() async* {
    for (final name in ['BigShoulders', 'AtkinsonHyperlegibleNext']) {
      final license = await rootBundle.loadString('assets/fonts/$name-OFL.txt');
      yield LicenseEntryWithLineBreaks([name], license);
    }
  });
  runApp(const ProviderScope(child: MyApp()));
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: buildTheme(Brightness.light),
      darkTheme: buildTheme(Brightness.dark),
      home: const AppUpdateGate(child: MyHomePage()),
    );
  }
}

class MyHomePage extends ConsumerStatefulWidget {
  const MyHomePage({super.key});

  @override
  ConsumerState<MyHomePage> createState() => _MyHomePageState();
}

class _MyHomePageState extends ConsumerState<MyHomePage> {
  final _searchCtrl = TextEditingController();

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  void _clearAll() {
    _searchCtrl.clear();
    ref.read(filterProvider.notifier).clearAll();
  }

  void _openDetail(BuildContext context, ActivismSource source) => openSourceDetail(context, source);

  void _openSuggest(BuildContext context) {
    final isDesktop = MediaQuery.sizeOf(context).width >= 1024;
    if (isDesktop) {
      showDialog(
        context: context,
        builder: (_) => const SuggestDialog(),
      );
    } else {
      showModalBottomSheet(
        context: context,
        isScrollControlled: true,
        backgroundColor: Colors.transparent,
        builder: (_) => const SuggestSheet(),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final filtered = ref.watch(filteredSourcesProvider);
    final width = MediaQuery.sizeOf(context).width;

    return Scaffold(
      body: SafeArea(
        child: width >= 1024
            ? _buildDesktop(filtered)
            : _buildPhone(context, filtered, medium: width >= 600),
      ),
    );
  }

  // ── Desktop ──────────────────────────────────────────────────────────────

  Widget _buildDesktop(List<ActivismSource> filtered) {
    final notifier = ref.read(filterProvider.notifier);
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        DesktopSidebar(onSuggest: () => _openSuggest(context)),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const WantHeadline(),
              const WayChipRow(wrap: true, inset: Space.xl),
              DesktopHeader(
                count: filtered.length,
                searchController: _searchCtrl,
                onSearchChanged: notifier.setSearchQuery,
              ),
              const Divider(),
              Expanded(
                child: SourceGrid(
                  sources: filtered,
                  crossAxisCount: 3,
                  onClearFilters: _clearAll,
                  onTap: (s) => _openDetail(context, s),
                  header: const NotesTeaser(),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  // ── Phone (under 600) and medium (600–1023: two columns of cards) ────────

  Widget _buildPhone(BuildContext context, List<ActivismSource> filtered, {required bool medium}) {
    final notifier = ref.read(filterProvider.notifier);
    final inset = medium ? Space.lg : Space.md;
    return Column(
      children: [
        MobileHeader(onSuggest: () => _openSuggest(context)),
        const Divider(),
        const DataFreshnessBanner(),
        const WantHeadline(),
        // Only the chips and search scroll away together with the list on
        // short windows; the grid below keeps the list in its own scroller.
        Flexible(
          flex: 0,
          child: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                WayChipRow(wrap: medium, inset: inset),
                MobileSearchBar(
                  controller: _searchCtrl,
                  onChanged: notifier.setSearchQuery,
                  inset: inset,
                ),
                const SizedBox(height: Space.sm + 2),
                MobileFilterButton(inset: inset),
              ],
            ),
          ),
        ),
        const Divider(),
        Expanded(
          child: SourceGrid(
            sources: filtered,
            crossAxisCount: medium ? 2 : 1,
            onClearFilters: _clearAll,
            onTap: (s) => _openDetail(context, s),
            header: const Column(
              children: [NotesTeaser(), DisclaimerNote()],
            ),
          ),
        ),
      ],
    );
  }
}
