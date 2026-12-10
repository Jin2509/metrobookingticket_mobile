import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:metro_mobile/app/router/routes.dart';
import 'package:metro_mobile/design_system/design_system.dart';
import 'package:metro_mobile/features/forecast/presentation/widgets/station_crowd_alert.dart';
import 'package:metro_mobile/features/network/presentation/controllers/catalog_providers.dart';
import 'package:metro_mobile/features/network/presentation/controllers/map_panel_controller.dart';
import 'package:metro_mobile/features/network/presentation/widgets/map/station_directions_button.dart';
import 'package:metro_mobile/features/network/presentation/widgets/map/station_next_train.dart';
import 'package:metro_mobile/features/network/presentation/widgets/map/station_sheet_header.dart';
import 'package:metro_mobile/features/network/presentation/widgets/map/station_sheet_places.dart';
import 'package:metro_mobile/l10n/l10n.dart';

/// Ga đang chọn: tên, đi/đến, tiện ích và trạm buýt quanh ga (P27).
class StationSheetContent extends ConsumerWidget {
  const StationSheetContent({required this.stationId, super.key});

  final String stationId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    return Padding(
      padding: MetroSpacing.screenPadding,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          StationSheetHeader(stationId: stationId),
          MetroSpacing.gapSm,
          StationDirectionsButton(stationId: stationId),
          MetroSpacing.gapSm,
          Row(
            children: [
              Expanded(
                child: MetroButton(
                  label: l.routeFromHere,
                  size: MetroButtonSize.sm,
                  variant: MetroButtonVariant.secondary,
                  onPressed: () =>
                      context.go(Routes.routeSearch(from: stationId)),
                ),
              ),
              MetroSpacing.gapXs,
              Expanded(
                child: MetroButton(
                  label: l.routeToHere,
                  size: MetroButtonSize.sm,
                  variant: MetroButtonVariant.secondary,
                  onPressed: () =>
                      context.go(Routes.routeSearch(to: stationId)),
                ),
              ),
              MetroSpacing.gapXs,
              IconButton.outlined(
                tooltip: l.details,
                icon: const Icon(LucideIcons.info),
                onPressed: () => context.push(Routes.stationDetail(stationId)),
              ),
            ],
          ),
          MetroSpacing.gapSm,
          StationCrowdAlert(stationId: stationId),
          MetroSpacing.gapXs,
          StationNextTrain(stationId: stationId),
          MetroSpacing.gapSm,
          AsyncValueView(
            value: ref.watch(stationDetailProvider(stationId)),
            onRetry: () => ref.invalidate(stationDetailProvider(stationId)),
            data: (d) => StationSheetPlaces(
              detail: d,
              selection: ref.watch(mapPanelProvider),
            ),
          ),
        ],
      ),
    );
  }
}
