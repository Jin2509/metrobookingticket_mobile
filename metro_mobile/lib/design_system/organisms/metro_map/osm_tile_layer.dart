import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';

/// Tile OpenStreetMap, làm nhạt màu để tuyến metro và ghim nổi bật hơn.
class OsmTileLayer extends StatelessWidget {
  const OsmTileLayer({super.key});

  /// Giữ 25% độ bão hoà, nâng sáng nhẹ.
  static const _light = ColorFilter.matrix([
    0.41, 0.54, 0.05, 0, 8, //
    0.16, 0.79, 0.05, 0, 8, //
    0.16, 0.54, 0.30, 0, 8, //
    0, 0, 0, 1, 0, //
  ]);

  @override
  Widget build(BuildContext context) {
    return ColorFiltered(
      colorFilter: _light,
      child: TileLayer(
        urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
        userAgentPackageName: 'vn.metro.metro_mobile',
        maxZoom: 19,
      ),
    );
  }
}
