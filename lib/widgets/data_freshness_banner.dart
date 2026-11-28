import 'package:aktivizam/providers/sources_provider.dart';
import 'package:aktivizam/theme.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class DataFreshnessBanner extends ConsumerWidget {
  const DataFreshnessBanner({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isStale = ref.watch(isUsingFallbackProvider);
    if (!isStale) return const SizedBox.shrink();

    final generatedAt = ref.watch(dataGeneratedAtProvider);
    final label = generatedAt != null
        ? 'Prikazuju se pohranjeni podaci (${_formatDate(generatedAt)})'
        : 'Prikazuju se pohranjeni podaci';
    final scheme = Theme.of(context).colorScheme;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: Space.md, vertical: Space.sm + 2),
      decoration: BoxDecoration(
        color: scheme.surfaceContainerHigh,
        border: Border(bottom: BorderSide(color: context.signage.rule)),
      ),
      child: Row(
        children: [
          Icon(Icons.cloud_off_outlined, size: 18, color: scheme.onSurface),
          const SizedBox(width: Space.sm),
          Expanded(
            child: Text(
              label,
              style: Theme.of(context)
                  .textTheme
                  .labelSmall!
                  .copyWith(color: scheme.onSurface),
            ),
          ),
        ],
      ),
    );
  }

  String _formatDate(DateTime dt) {
    return '${dt.day}. ${dt.month}. ${dt.year}.';
  }
}
