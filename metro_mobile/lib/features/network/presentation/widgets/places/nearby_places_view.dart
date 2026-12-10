import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:metro_mobile/design_system/design_system.dart';
import 'package:metro_mobile/features/network/domain/entities/station_detail.dart';
import 'package:metro_mobile/features/network/presentation/mappers/place_groups.dart';
import 'package:metro_mobile/features/network/presentation/widgets/places/nearby_place_tile.dart';
import 'package:metro_mobile/features/network/presentation/widgets/places/place_category_bar.dart';
import 'package:metro_mobile/l10n/l10n.dart';

/// Quanh ga (UC6) ở màn chi tiết ga: lọc theo nhóm, gần nhất trước.
class NearbyPlacesView extends StatefulWidget {
  const NearbyPlacesView({required this.detail, super.key});

  final StationDetail detail;

  @override
  State<NearbyPlacesView> createState() => _NearbyPlacesViewState();
}

class _NearbyPlacesViewState extends State<NearbyPlacesView> {
  PlaceGroup? _group;

  @override
  void didUpdateWidget(NearbyPlacesView old) {
    super.didUpdateWidget(old);
    if (old.detail.station.id != widget.detail.station.id) _group = null;
  }

  @override
  Widget build(BuildContext context) {
    final places = NearbyPlace.of(widget.detail);
    if (places.isEmpty) {
      return EmptyState(
        icon: LucideIcons.mapPinned,
        title: context.l10n.noAmenities,
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        PlaceCategoryBar(
          places: places,
          selected: _group,
          onSelect: (g) => setState(() => _group = g),
        ),
        MetroSpacing.gapXs,
        for (final p in places)
          if (_group == null || p.group == _group) NearbyPlaceTile(place: p),
      ],
    );
  }
}
