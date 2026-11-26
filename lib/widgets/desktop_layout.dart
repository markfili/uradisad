import 'package:aktivizam/theme.dart';
import 'package:aktivizam/widgets/common.dart';
import 'package:aktivizam/widgets/data_freshness_banner.dart';
import 'package:aktivizam/widgets/filter_panel.dart';
import 'package:material_ui/material_ui.dart';
import 'package:google_fonts/google_fonts.dart';

class DesktopSidebar extends StatelessWidget {
  final VoidCallback onSuggest;

  const DesktopSidebar({
    super.key,
    required this.onSuggest,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 260,
      height: double.infinity,
      decoration: const BoxDecoration(
        color: Colors.white,
        border: Border(right: BorderSide(color: cardBorderColor)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(20, 24, 20, 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: 12),
                  const Logo(),
                  const SizedBox(height: 28),

                  const FilterPanel(),
                ],
              ),
            ),
          ),
          const Padding(
            padding: EdgeInsets.fromLTRB(20, 8, 20, 0),
            child: DisclaimerNote(),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 12),
            child: SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(
                onPressed: onSuggest,
                icon: const Icon(Icons.add, size: 16),
                label: const Text('Predloži novi resurs'),
                style: OutlinedButton.styleFrom(
                  foregroundColor: primaryColor,
                  side: const BorderSide(color: primaryColor),
                  padding: const EdgeInsets.symmetric(vertical: 10),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                  textStyle: GoogleFonts.plusJakartaSans(fontSize: 13, fontWeight: FontWeight.w600),
                ),
              ),
            ),
          ),
          const DataFreshnessBanner(),
          const Padding(
            padding: EdgeInsets.fromLTRB(20, 4, 20, 12),
            child: AppVersion(),
          ),
        ],
      ),
    );
  }
}

class DesktopHeader extends StatelessWidget {
  final int count;
  final TextEditingController searchController;
  final ValueChanged<String> onSearchChanged;

  const DesktopHeader({
    super.key,
    required this.count,
    required this.searchController,
    required this.onSearchChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      color: Colors.white,
      padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 14),
      child: Row(
        children: [
          Expanded(
            child: TextField(
              controller: searchController,
              onChanged: onSearchChanged,
              decoration: InputDecoration(
                hintText: 'Pretraži resurse…',
                hintStyle: const TextStyle(color: textSecondary, fontSize: 14),
                prefixIcon: const Icon(Icons.search, color: textSecondary, size: 20),
                suffixIcon: ValueListenableBuilder<TextEditingValue>(
                  valueListenable: searchController,
                  builder: (_, value, __) => value.text.isEmpty
                      ? const SizedBox.shrink()
                      : IconButton(
                          icon: const Icon(Icons.close, size: 18, color: textSecondary),
                          onPressed: () {
                            searchController.clear();
                            onSearchChanged('');
                          },
                        ),
                ),
                filled: true,
                fillColor: chipBgColor,
                contentPadding: const EdgeInsets.symmetric(vertical: 10),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                  borderSide: BorderSide.none,
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                  borderSide: const BorderSide(color: primaryColor),
                ),
              ),
            ),
          ),
          const SizedBox(width: 16),
          Semantics(
            liveRegion: true,
            child: Text(
              '$count resursa',
              style: const TextStyle(fontSize: 14, color: textSecondary),
            ),
          ),
        ],
      ),
    );
  }
}
