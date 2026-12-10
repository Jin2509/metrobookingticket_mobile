import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:metro_mobile/features/network/presentation/mappers/place_groups.dart';

/// Lựa chọn trên bản đồ. Chưa chọn ga thì sheet hiện "Ga gần bạn".
@immutable
class MapPanelState {
  const MapPanelState({this.stationId, this.group, this.placeKey});

  /// Ga đang xem, được đánh dấu trên bản đồ cùng tiện ích quanh ga.
  final String? stationId;

  /// Nhóm tiện ích đang lọc; `null` = tất cả.
  final PlaceGroup? group;

  /// Tiện ích đang được chọn (`NearbyPlace.key`).
  final String? placeKey;
}

final mapPanelProvider = NotifierProvider<MapPanelController, MapPanelState>(
  MapPanelController.new,
);

class MapPanelController extends Notifier<MapPanelState> {
  @override
  MapPanelState build() => const MapPanelState();

  void selectStation(String id) => state = MapPanelState(stationId: id);

  void clear() => state = const MapPanelState();

  void filter(PlaceGroup? group) =>
      state = MapPanelState(stationId: state.stationId, group: group);

  void selectPlace(String key) => state = MapPanelState(
    stationId: state.stationId,
    group: state.group,
    placeKey: key,
  );
}
