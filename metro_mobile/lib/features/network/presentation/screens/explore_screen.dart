import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:metro_mobile/app/router/routes.dart';
import 'package:metro_mobile/design_system/design_system.dart';
import 'package:metro_mobile/features/bus/presentation/widgets/bus_explore_card.dart';
import 'package:metro_mobile/features/network/presentation/controllers/catalog_providers.dart';
import 'package:metro_mobile/features/network/presentation/navigation/open_map.dart';
import 'package:metro_mobile/features/network/presentation/widgets/explore/explore_3d_hero.dart';
import 'package:metro_mobile/features/network/presentation/widgets/explore/lines_section.dart';
import 'package:metro_mobile/features/network/presentation/widgets/explore/surprise_station_card.dart';
import 'package:metro_mobile/features/network/presentation/widgets/route/route_search_body.dart';
import 'package:metro_mobile/features/network/presentation/widgets/search/open_where_to.dart';
import 'package:metro_mobile/l10n/l10n.dart';

/// P20. Tab Khám phá: cảnh 3D mạng lưới có bộ tìm lộ trình nổi phía trên,
/// rồi gợi ý ga ngẫu nhiên và các tuyến.
class ExploreScreen extends ConsumerWidget {
  const ExploreScreen({super.key});

  Future<void> _searchStation(BuildContext context, WidgetRef ref) =>
      openWhereTo(
        context,
        ref,
        onStation: (id) => context.push(Routes.stationDetail(id)),
        onPlace: () => openMapAtDestination(context, ref),
      );

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: RefreshIndicator(
          onRefresh: () => refreshCatalog(ref),
          child: ListView(
            padding: const EdgeInsets.fromLTRB(
              MetroSpacing.md,
              MetroSpacing.md,
              MetroSpacing.md,
              MetroSpacing.fabClearance,
            ),
            children: [
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(l.navExplore, style: context.text.displaySmall),
                        Text(l.exploreSubtitle, style: context.text.bodySmall),
                      ],
                    ),
                  ),
                  MetroIconButton(
                    icon: LucideIcons.search,
                    tooltip: l.searchStation,
                    color: context.colors.primary,
                    onPressed: () => _searchStation(context, ref),
                  ),
                ],
              ),
              MetroSpacing.gapMd,
              const Explore3dHero(),
              MetroSpacing.gapMd,
              const RouteSearchResults(query: exploreRouteQuery),
              MetroSpacing.gapMd,
              const SurpriseStationCard(),
              MetroSpacing.gapMd,
              const BusExploreCard(),
              MetroSpacing.gapLg,
              Text(l.metroLines, style: context.text.titleLarge),
              MetroSpacing.gapSm,
              const LinesSection(),
            ],
          ),
        ),
      ),
    );
  }
}
