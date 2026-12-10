import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:metro_mobile/design_system/design_system.dart';
import 'package:metro_mobile/features/network/presentation/controllers/map_panel_controller.dart';
import 'package:metro_mobile/features/network/presentation/controllers/nearby_controller.dart';
import 'package:metro_mobile/features/network/presentation/controllers/place_providers.dart';
import 'package:metro_mobile/features/network/presentation/widgets/map/destination_content.dart';
import 'package:metro_mobile/features/network/presentation/widgets/map/map_side_buttons.dart';
import 'package:metro_mobile/features/network/presentation/widgets/map/nearby_sheet_content.dart';
import 'package:metro_mobile/features/network/presentation/widgets/map/sheet_handle.dart';
import 'package:metro_mobile/features/network/presentation/widgets/map/station_sheet_content.dart';
import 'package:metro_mobile/l10n/l10n.dart';

/// Sheet kéo trên bản đồ: Ga gần bạn (P24), hoặc ga đang chọn và quanh ga
/// (P27). Các nút bản đồ đi theo mép trên của sheet.
class NearbySheet extends ConsumerStatefulWidget {
  const NearbySheet({this.autoLocate = false, this.stationId, super.key});

  /// Mở từ lối tắt "Ga gần bạn" thì xin vị trí ngay.
  final bool autoLocate;
  final String? stationId;

  /// Phần màn hình sheet che khi đang xem một ga.
  static const stationSize = .48;
  static const homeSize = .3;

  @override
  ConsumerState<NearbySheet> createState() => _NearbySheetState();
}

class _NearbySheetState extends ConsumerState<NearbySheet> {
  final _sheet = DraggableScrollableController();
  final _extent = ValueNotifier(NearbySheet.homeSize);

  @override
  void initState() {
    super.initState();
    unawaited(
      Future.microtask(() {
        if (!mounted) return;
        // Mở từ nơi khác với điểm đến hoặc ga đã chọn: nâng sheet.
        if (ref.read(destinationProvider) != null ||
            ref.read(mapPanelProvider).stationId != null) {
          _resize(NearbySheet.stationSize);
        }
        if (widget.stationId case final id?) {
          ref.read(mapPanelProvider.notifier).selectStation(id);
        }
        if (widget.autoLocate) {
          unawaited(ref.read(nearbyControllerProvider.notifier).locate());
        }
      }),
    );
  }

  @override
  void dispose() {
    _sheet.dispose();
    _extent.dispose();
    super.dispose();
  }

  void _resize(double size) {
    if (!_sheet.isAttached) return;
    _sheet.animateTo(
      size,
      duration: const Duration(milliseconds: 250),
      curve: Curves.easeOut,
    );
  }

  @override
  Widget build(BuildContext context) {
    final m = context.metro;
    final stationId = ref.watch(mapPanelProvider.select((s) => s.stationId));
    final destination = ref.watch(destinationProvider);
    ref
      ..listen(destinationProvider, (_, place) {
        if (place != null) _resize(NearbySheet.stationSize);
      })
      ..listen(mapPanelProvider.select((s) => s.stationId), (_, id) {
        final empty = id == null && ref.read(destinationProvider) == null;
        _resize(empty ? NearbySheet.homeSize : NearbySheet.stationSize);
      })
      // Chọn tiện ích thì hạ sheet cho thấy ghim.
      ..listen(mapPanelProvider.select((s) => s.placeKey), (_, key) {
        if (key != null) _resize(NearbySheet.homeSize);
      });
    return LayoutBuilder(
      builder: (context, box) => Stack(
        children: [
          ValueListenableBuilder(
            valueListenable: _extent,
            builder: (context, extent, child) => extent > .55
                ? const SizedBox.shrink()
                : Positioned(
                    right: MetroSpacing.screen,
                    bottom: box.maxHeight * extent + MetroSpacing.sm,
                    child: child!,
                  ),
            child: const MapSideButtons(),
          ),
          NotificationListener<DraggableScrollableNotification>(
            onNotification: (n) {
              _extent.value = n.extent;
              return false;
            },
            child: DraggableScrollableSheet(
              controller: _sheet,
              initialChildSize: NearbySheet.homeSize,
              minChildSize: .14,
              maxChildSize: .85,
              builder: (context, scroll) => Material(
                color: m.card,
                elevation: 8,
                shadowColor: MetroColors.shadow,
                borderRadius: const BorderRadius.vertical(
                  top: Radius.circular(MetroRadius.xxl),
                ),
                clipBehavior: Clip.antiAlias,
                child: ListView(
                  controller: scroll,
                  padding: const EdgeInsets.only(bottom: MetroSpacing.lg),
                  children: [
                    const SheetHandle(),
                    if (stationId != null)
                      StationSheetContent(stationId: stationId)
                    else if (destination != null)
                      DestinationContent(place: destination)
                    else ...[
                      Padding(
                        padding: MetroSpacing.screenPadding,
                        child: SheetTitle(context.l10n.nearbyStations),
                      ),
                      MetroSpacing.gapSm,
                      const NearbySheetContent(),
                    ],
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
