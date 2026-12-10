import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:geolocator/geolocator.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:metro_mobile/design_system/design_system.dart';
import 'package:metro_mobile/features/network/presentation/controllers/catalog_providers.dart';
import 'package:metro_mobile/features/network/presentation/controllers/nearby_controller.dart';
import 'package:metro_mobile/features/network/presentation/widgets/map/open_directions.dart';
import 'package:metro_mobile/l10n/l10n.dart';

/// Mở Google Maps chỉ đường đi bộ đến ga (Maps tự lấy vị trí hiện tại). Đã
/// biết vị trí trong app thì hiện thêm khoảng cách.
class StationDirectionsButton extends ConsumerWidget {
  const StationDirectionsButton({required this.stationId, super.key});

  final String stationId;

  /// ~75 m/phút.
  static const _metersPerMinute = 75;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final station = ref.watch(catalogProvider).value?.station(stationId);
    if (station == null) return const SizedBox.shrink();
    final origin = ref.watch(nearbyControllerProvider.select((s) => s.origin));
    final meters = origin == null
        ? null
        : Geolocator.distanceBetween(
            origin.$1,
            origin.$2,
            station.lat,
            station.lng,
          );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        MetroButton(
          label: context.l10n.directionsToStation,
          icon: LucideIcons.navigation,
          expand: true,
          onPressed: () => openDirections(context, station.lat, station.lng),
        ),
        if (meters != null)
          Padding(
            padding: const EdgeInsets.only(top: MetroSpacing.xxs),
            child: Text(
              context.l10n.directionsDistance(
                meters < 1000
                    ? '${meters.round()} m'
                    : '${(meters / 1000).toStringAsFixed(1)} km',
                (meters / _metersPerMinute).ceil(),
              ),
              textAlign: TextAlign.center,
              style: context.text.labelSmall,
            ),
          ),
      ],
    );
  }
}
