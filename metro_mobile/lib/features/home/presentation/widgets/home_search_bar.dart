import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:metro_mobile/design_system/design_system.dart';
import 'package:metro_mobile/features/home/presentation/controllers/quick_book_controller.dart';
import 'package:metro_mobile/features/network/presentation/navigation/open_map.dart';
import 'package:metro_mobile/features/network/presentation/widgets/search/open_where_to.dart';
import 'package:metro_mobile/l10n/l10n.dart';

/// Ô tìm ga: chọn ga rồi mở bản đồ tại ga đó.
class HomeSearchBar extends ConsumerWidget {
  const HomeSearchBar({super.key});

  Future<void> _search(BuildContext context, WidgetRef ref) => openWhereTo(
    context,
    ref,
    onStation: (id) {
      ref.read(quickBookProvider.notifier).setFrom(id);
      openMap(context, ref, stationId: id);
    },
    onPlace: () => openMapAtDestination(context, ref),
  );

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final m = context.metro;
    return Semantics(
      button: true,
      label: context.l10n.searchStation,
      excludeSemantics: true,
      child: Material(
        color: m.card,
        shape: const StadiumBorder(),
        elevation: 3,
        shadowColor: MetroColors.shadow,
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: () => _search(context, ref),
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 52),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: MetroSpacing.md),
              child: Row(
                children: [
                  Icon(
                    LucideIcons.search,
                    size: 20,
                    color: context.colors.primary,
                  ),
                  MetroSpacing.gapXs,
                  Expanded(
                    child: Text(
                      context.l10n.stationSearchHint,
                      overflow: TextOverflow.ellipsis,
                      style: context.text.bodyMedium?.copyWith(
                        color: m.mutedForeground,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
