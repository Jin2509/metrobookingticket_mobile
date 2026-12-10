import 'package:flutter/material.dart';
import 'package:metro_mobile/features/network/presentation/widgets/map/map_top_bar.dart';
import 'package:metro_mobile/features/network/presentation/widgets/map/nearby_sheet.dart';
import 'package:metro_mobile/features/network/presentation/widgets/map/network_map.dart';
import 'package:metro_mobile/l10n/l10n.dart';

/// P23, P24, P27. Bản đồ toàn màn hình: tuyến metro, tàu realtime, ga gần
/// bạn và tiện ích quanh ga.
class NetworkMapScreen extends StatelessWidget {
  const NetworkMapScreen({this.stationId, this.nearby = false, super.key});

  final String? stationId;
  final bool nearby;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          Positioned.fill(
            child: Semantics(
              label: context.l10n.networkMapTitle,
              child: const NetworkMap(),
            ),
          ),
          const Positioned(top: 0, left: 0, right: 0, child: MapTopBar()),
          Positioned.fill(
            child: NearbySheet(autoLocate: nearby, stationId: stationId),
          ),
        ],
      ),
    );
  }
}
