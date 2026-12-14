import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:metro_mobile/core/di/core_providers.dart';
import 'package:metro_mobile/core/permissions/location_consent.dart';
import 'package:metro_mobile/design_system/design_system.dart';
import 'package:metro_mobile/features/bus/bus_providers.dart';
import 'package:metro_mobile/features/bus/presentation/widgets/bus_departures_list.dart';
import 'package:metro_mobile/l10n/l10n.dart';

/// Mặc định: lấy vị trí rồi hiện các tuyến sắp đến các trạm gần nhất.
/// Không có vị trí thì gợi ý cấp quyền hoặc tìm theo ga.
class BusNearMeView extends ConsumerWidget {
  const BusNearMeView({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final loc = ref.watch(busLocationProvider);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        BusListHeader(icon: LucideIcons.navigation, title: l.busNearYou),
        Expanded(
          child: switch (loc) {
            AsyncData(value: LocationGranted(:final lat, :final lng)) =>
              BusDeparturesList(
                value: ref.watch(
                  busNearMeProvider((
                    lat: busGridRound(lat),
                    lng: busGridRound(lng),
                  )),
                ),
                onRefresh: () async => ref.invalidate(busLocationProvider),
                emptyText: l.busNoneNearYou,
              ),
            AsyncData(:final value) => EmptyState(
              icon: LucideIcons.mapPinOff,
              title: l.busNeedLocation,
              message: l.busNeedLocationHint,
              actionLabel: value is LocationDenied && value.permanently
                  ? l.busOpenSettings
                  : l.busAllowLocation,
              onAction: value is LocationDenied && value.permanently
                  ? () => ref.read(locationServiceProvider).openSettings()
                  : () => ref.invalidate(busLocationProvider),
            ),
            AsyncError() => EmptyState(
              icon: LucideIcons.mapPinOff,
              title: l.busNeedLocation,
              message: l.busNeedLocationHint,
              actionLabel: l.busAllowLocation,
              onAction: () => ref.invalidate(busLocationProvider),
            ),
            _ => const Padding(
              padding: EdgeInsets.all(16),
              child: MetroSkeleton(height: 160),
            ),
          },
        ),
      ],
    );
  }
}
