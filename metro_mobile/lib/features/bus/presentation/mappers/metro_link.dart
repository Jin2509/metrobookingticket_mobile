import 'package:flutter/painting.dart';
import 'package:metro_mobile/core/utils/geo.dart';
import 'package:metro_mobile/core/utils/hex_color.dart';
import 'package:metro_mobile/features/network/domain/entities/network_catalog.dart';
import 'package:metro_mobile/features/network/domain/entities/station.dart';

/// Ga metro gần một trạm buýt (đi bộ được), kèm màu tuyến để vẽ huy hiệu.
typedef MetroLink = ({Station station, Color color, double meters});

/// Ga gần nhất trong [maxMeters] quanh (lat, lng), null nếu không có.
MetroLink? nearestMetro(
  NetworkCatalog? catalog,
  double lat,
  double lng, {
  double maxMeters = 400,
}) {
  if (catalog == null) return null;
  MetroLink? best;
  for (final s in catalog.stations.values) {
    final d = distanceMeters(lat, lng, s.lat, s.lng);
    if (d <= maxMeters && (best == null || d < best.meters)) {
      final lines = catalog.linesOf(s);
      final color = lines.isEmpty
          ? const Color(0xFF00BEC7)
          : colorFromHex(lines.first.colorHex);
      best = (station: s, color: color, meters: d);
    }
  }
  return best;
}
