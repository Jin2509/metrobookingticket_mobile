import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:metro_mobile/design_system/models/map_models.dart';
import 'package:metro_mobile/design_system/theme/metro_colors_ext.dart';
import 'package:metro_mobile/design_system/tokens/radius.dart';

/// Tên ga: ga đang chọn luôn hiện, các ga khác hiện khi phóng đủ gần.
class StationLabelLayer extends StatelessWidget {
  const StationLabelLayer({
    required this.stations,
    this.highlightedId,
    super.key,
  });

  static const minZoom = 13.5;

  final List<MapStationData> stations;
  final String? highlightedId;

  @override
  Widget build(BuildContext context) {
    final all = MapCamera.of(context).zoom >= minZoom;
    return IgnorePointer(
      child: ExcludeSemantics(
        child: MarkerLayer(
          markers: [
            for (final s in stations)
              if (all || s.id == highlightedId)
                Marker(
                  point: s.point,
                  width: 150,
                  height: 24,
                  // Nằm phía trên chấm ga.
                  alignment: Alignment(0, s.id == highlightedId ? -2.6 : -2),
                  child: Center(
                    child: _Label(station: s, strong: s.id == highlightedId),
                  ),
                ),
          ],
        ),
      ),
    );
  }
}

class _Label extends StatelessWidget {
  const _Label({required this.station, required this.strong});

  final MapStationData station;
  final bool strong;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: strong ? station.color : context.metro.card,
        borderRadius: MetroRadius.brPill,
        boxShadow: const [BoxShadow(blurRadius: 4, color: Color(0x22000000))],
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
        child: Text(
          station.name,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: context.text.labelSmall?.copyWith(
            color: strong ? Colors.white : context.colors.onSurface,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
  }
}
