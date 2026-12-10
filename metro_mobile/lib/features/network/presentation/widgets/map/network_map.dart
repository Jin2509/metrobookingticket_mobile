import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:metro_mobile/design_system/design_system.dart';
import 'package:metro_mobile/features/forecast/forecast_providers.dart';
import 'package:metro_mobile/features/forecast/presentation/widgets/forecast_format.dart';
import 'package:metro_mobile/features/network/domain/entities/place.dart';
import 'package:metro_mobile/features/network/network_providers.dart';
import 'package:metro_mobile/features/network/presentation/controllers/catalog_providers.dart';
import 'package:metro_mobile/features/network/presentation/controllers/map_filter_controller.dart';
import 'package:metro_mobile/features/network/presentation/controllers/map_panel_controller.dart';
import 'package:metro_mobile/features/network/presentation/controllers/nearby_controller.dart';
import 'package:metro_mobile/features/network/presentation/controllers/place_providers.dart';
import 'package:metro_mobile/features/network/presentation/mappers/network_view_mappers.dart';
import 'package:metro_mobile/features/network/presentation/mappers/place_groups.dart';
import 'package:metro_mobile/features/network/presentation/widgets/map/live_trains_overlay.dart';

/// Ghép dữ liệu vào `MetroMapView`. Tàu realtime nằm ở `LiveTrainsOverlay`
/// để bản đồ không dựng lại mỗi giây.
class NetworkMap extends ConsumerStatefulWidget {
  const NetworkMap({super.key});

  @override
  ConsumerState<NetworkMap> createState() => _NetworkMapState();
}

class _NetworkMapState extends ConsumerState<NetworkMap> {
  final _map = MapController();

  /// Ga / tiện ích camera đã bay tới, để không kéo lại khi người dùng tự xoay.
  (String?, String?) _focused = (null, null);
  Place? _shownDestination;

  /// [lift] đẩy điểm lên trên để không bị sheet che.
  void _move(LatLng p, double zoom, {bool lift = false}) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final height = lift ? context.size?.height ?? 0 : 0;
      _map.move(p, zoom, offset: Offset(0, -height * .18));
    });
  }

  @override
  Widget build(BuildContext context) {
    final catalog = ref.watch(catalogProvider).value;
    final filter = ref.watch(mapFilterProvider);
    final nearby = ref.watch(nearbyControllerProvider);
    ref.listen(nearbyControllerProvider.select((s) => s.origin), (_, o) {
      if (o != null) _move(LatLng(o.$1, o.$2), 14);
    });
    if (catalog == null) return const SizedBox.expand();

    // Chỉ lấy độ đông khi người dùng bật lớp này.
    final crowd = filter.showCrowd
        ? ref.watch(networkCrowdProvider).value
        : null;

    final selection = ref.watch(mapPanelProvider);
    final selected = catalog.station(selection.stationId ?? '');
    final places = selected == null
        ? const <NearbyPlace>[]
        : [
            for (final p in switch (ref
                .watch(stationDetailProvider(selected.id))
                .value) {
              final d? => NearbyPlace.of(d),
              null => const <NearbyPlace>[],
            })
              if (selection.group == null || p.group == selection.group) p,
          ];

    final focus = (selected?.id, selection.placeKey);
    if (focus != _focused) {
      _focused = focus;
      final place = places.where((p) => p.key == focus.$2).firstOrNull;
      if (place?.position case final at?) {
        _move(LatLng(at.$1, at.$2), 17, lift: true);
      } else if (selected != null && focus.$2 == null) {
        _move(LatLng(selected.lat, selected.lng), 15.5, lift: true);
      }
    }
    final origin = nearby.origin;
    final destination = ref.watch(destinationProvider);
    if (destination != _shownDestination) {
      _shownDestination = destination;
      if (destination != null && selected == null) {
        _move(LatLng(destination.lat, destination.lng), 14.5, lift: true);
      }
    }
    return MetroMapView(
      controller: _map,
      showTiles: ref.watch(mapTilesEnabledProvider),
      lines: catalog.mapLines(onlyLineId: filter.lineId),
      stations: catalog.mapStations(
        onlyLineId: filter.lineId,
        colorOf: crowd == null
            ? null
            : (id) {
                final level = crowd[id];
                return level == null ? null : forecastColor(context, level);
              },
      ),
      // Đang xem một ga thì chỉ hiện trạm buýt của ga đó (ghim bên dưới).
      busStops: filter.showBus && selected == null
          ? mapBusStops(ref.watch(busStopsProvider).value ?? const [])
          : const [],
      places: [
        if (destination != null)
          MapPlaceData(
            id: 'destination',
            label: destination.name,
            point: LatLng(destination.lat, destination.lng),
            icon: LucideIcons.flag,
            color: context.metro.destructive,
          ),
        for (final p in places)
          if (p.position case final at?)
            MapPlaceData(
              id: p.key,
              label: p.name,
              point: LatLng(at.$1, at.$2),
              icon: p.icon,
              color: placeGroupColor(context, p.group),
            ),
      ],
      selectedPlaceId: selection.placeKey,
      onPlaceTap: ref.read(mapPanelProvider.notifier).selectPlace,
      walkCenter: selected == null ? null : LatLng(selected.lat, selected.lng),
      overlays: const [LiveTrainsOverlay()],
      highlightedStationId: selected?.id,
      userLocation: origin == null ? null : LatLng(origin.$1, origin.$2),
      onStationTap: ref.read(mapPanelProvider.notifier).selectStation,
      onMapTap: nearby.status == NearbyStatus.picking
          ? (p) => ref
                .read(nearbyControllerProvider.notifier)
                .pickOnMap(p.latitude, p.longitude)
          : (_) => ref.read(mapPanelProvider.notifier).clear(),
    );
  }
}
