import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:metro_mobile/design_system/design_system.dart';
import 'package:metro_mobile/features/network/domain/entities/station_detail.dart';
import 'package:metro_mobile/features/network/presentation/controllers/map_panel_controller.dart';
import 'package:metro_mobile/features/network/presentation/mappers/place_groups.dart';
import 'package:metro_mobile/features/network/presentation/widgets/places/nearby_place_tile.dart';
import 'package:metro_mobile/features/network/presentation/widgets/places/place_category_bar.dart';
import 'package:metro_mobile/l10n/l10n.dart';

/// Nút nhóm + danh sách; chọn ở đây thì ghim trên bản đồ đổi theo.
class StationSheetPlaces extends ConsumerWidget {
  const StationSheetPlaces({
    required this.detail,
    required this.selection,
    super.key,
  });

  final StationDetail detail;
  final MapPanelState selection;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final places = NearbyPlace.of(detail);
    if (places.isEmpty) {
      return EmptyState(
        icon: LucideIcons.mapPinned,
        title: context.l10n.noAmenities,
      );
    }
    final ctrl = ref.read(mapPanelProvider.notifier);
    final group = selection.group;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        PlaceCategoryBar(
          places: places,
          selected: group,
          onSelect: ctrl.filter,
        ),
        MetroSpacing.gapXs,
        for (final p in places)
          if (group == null || p.group == group)
            NearbyPlaceTile(
              place: p,
              selected: p.key == selection.placeKey,
              onTap: () => ctrl.selectPlace(p.key),
            ),
      ],
    );
  }
}
