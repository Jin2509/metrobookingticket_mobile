import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:metro_mobile/design_system/design_system.dart';
import 'package:metro_mobile/features/bus/bus_providers.dart';
import 'package:metro_mobile/features/bus/domain/bus_entities.dart';
import 'package:metro_mobile/features/bus/presentation/mappers/metro_link.dart';
import 'package:metro_mobile/features/bus/presentation/widgets/bus_next_trip_card.dart';
import 'package:metro_mobile/features/bus/presentation/widgets/bus_pill_switch.dart';
import 'package:metro_mobile/features/bus/presentation/widgets/bus_route_header.dart';
import 'package:metro_mobile/features/bus/presentation/widgets/bus_route_map_panel.dart';
import 'package:metro_mobile/features/bus/presentation/widgets/bus_stops_diagram.dart';
import 'package:metro_mobile/features/bus/presentation/widgets/bus_timetable.dart';
import 'package:metro_mobile/features/bus/presentation/widgets/bus_walk_card.dart';
import 'package:metro_mobile/features/network/presentation/controllers/catalog_providers.dart';
import 'package:metro_mobile/l10n/l10n.dart';

/// Chi tiết tuyến tối giản: bản đồ; tên + một dòng thông số; chọn chiều;
/// chuyến tới; 2 tab Giờ chạy hôm nay / Trạm gần ga metro.
class BusRouteBody extends ConsumerStatefulWidget {
  const BusRouteBody({
    required this.schedule,
    this.stopId,
    this.outbound,
    super.key,
  });

  final BusSchedule schedule;

  /// Trạm đón + chiều xe khi mở từ danh sách "Gần bạn".
  final String? stopId;
  final bool? outbound;

  @override
  ConsumerState<BusRouteBody> createState() => _BusRouteBodyState();
}

class _BusRouteBodyState extends ConsumerState<BusRouteBody> {
  final _map = MapController();
  int _dir = 0;
  int _tab = 0;
  int? _stop;
  late String? _board = widget.stopId;

  @override
  void initState() {
    super.initState();
    final i = widget.schedule.directions.indexWhere(
      (d) => d.outbound == widget.outbound,
    );
    if (i > 0) _dir = i;
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final s = widget.schedule;
    final color = context.colors.primary;
    final clock = ref.watch(busClockProvider).value ?? DateTime.now();
    final now = clock.hour * 60 + clock.minute;
    final dirs = s.directions;
    final d = dirs.isEmpty ? null : dirs[_dir.clamp(0, dirs.length - 1)];
    final geoAsync = ref.watch(busGeoProvider(s.routeId));
    final variant =
        geoAsync.value?.of(outbound: d?.outbound ?? true) ??
        BusPathVariant.empty;
    final board = _board == null
        ? null
        : variant.stops.indexWhere((p) => p.stopId == _board);
    final boardIdx = board == null || board < 0 ? null : board;
    final catalog = ref.watch(catalogProvider).value;
    return Column(
      children: [
        SizedBox(
          height: 220,
          child: BusRouteMapPanel(
            mapKey: '${s.routeId}-$_dir-${variant.stops.length}',
            variant: variant,
            controller: _map,
            focusedStop: _stop,
            board: boardIdx,
          ),
        ),
        Expanded(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(
              MetroSpacing.md,
              MetroSpacing.md,
              MetroSpacing.md,
              MetroSpacing.fabClearance,
            ),
            children: [
              BusRouteHeader(schedule: s),
              if (dirs.length > 1) ...[
                MetroSpacing.gapMd,
                BusPillSwitch(
                  labels: [for (final x in dirs) l.busToward(x.endStop)],
                  selected: _dir,
                  onChanged: (i) => setState(() {
                    _dir = i;
                    _stop = _board = null;
                  }),
                ),
              ],
              if (boardIdx != null) ...[
                MetroSpacing.gapMd,
                BusWalkCard(stop: variant.stops[boardIdx]),
              ],
              if (d != null) ...[
                MetroSpacing.gapMd,
                BusNextTripCard(direction: d, now: now, color: color),
                MetroSpacing.gapMd,
                BusPillSwitch(
                  labels: [l.busTabTodayTimes, l.busTabMetroStops],
                  selected: _tab,
                  onChanged: (i) => setState(() => _tab = i),
                ),
                MetroSpacing.gapMd,
                if (_tab == 0)
                  BusTimetable(direction: d, now: now, color: color)
                else if (geoAsync.isLoading)
                  const MetroSkeleton(height: 120)
                else
                  BusStopsDiagram(
                    stops: variant.stops,
                    links: [
                      for (final p in variant.stops)
                        nearestMetro(catalog, p.lat, p.lng),
                    ],
                    color: color,
                    selected: _stop,
                    onTap: (i) {
                      setState(() => _stop = i);
                      final p = variant.stops[i];
                      _map.move(LatLng(p.lat, p.lng), 16);
                    },
                  ),
              ],
            ],
          ),
        ),
      ],
    );
  }
}
