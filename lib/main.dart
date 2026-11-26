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
import 'package:google_fonts/google_fonts.dart';

void main() {
  // Fonts are bundled in assets/fonts/ — never download them from Google at runtime.
  GoogleFonts.config.allowRuntimeFetching = false;
  LicenseRegistry.addLicense(() async* {
    final license = await rootBundle.loadString('assets/fonts/OFL.txt');
    yield LicenseEntryWithLineBreaks(['google_fonts'], license);
  });
  runApp(const ProviderScope(child: MyApp()));
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: primaryColor,
          brightness: Brightness.light,
        ),
        textTheme: GoogleFonts.plusJakartaSansTextTheme(),
        useMaterial3: true,
      ),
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
    final isDesktop = width >= 1024;

    return Scaffold(
      backgroundColor: bgColor,
      body: isDesktop ? _buildDesktop(filtered) : _buildMobile(context, filtered),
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
              DesktopHeader(
                count: filtered.length,
                searchController: _searchCtrl,
                onSearchChanged: notifier.setSearchQuery,
              ),
              const WayChipRow(wrap: true),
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

  // ── Mobile ───────────────────────────────────────────────────────────────

  Widget _buildMobile(BuildContext context, List<ActivismSource> filtered) {
    final notifier = ref.read(filterProvider.notifier);
    return Column(
      children: [
        MobileHeader(onSuggest: () => _openSuggest(context)),
        const DataFreshnessBanner(),
        const WantHeadline(),
        MobileSearchBar(
          controller: _searchCtrl,
          onChanged: notifier.setSearchQuery,
        ),
        const WayChipRow(),
        const MobileFilterButton(),
        const Divider(height: 1, color: cardBorderColor),
        Expanded(
          child: SourceGrid(
            sources: filtered,
            crossAxisCount: 1,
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
