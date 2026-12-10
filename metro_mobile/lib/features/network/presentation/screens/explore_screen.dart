import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:metro_mobile/design_system/design_system.dart';
import 'package:metro_mobile/features/network/presentation/controllers/catalog_providers.dart';
import 'package:metro_mobile/features/network/presentation/widgets/explore/explore_search_bar.dart';
import 'package:metro_mobile/features/network/presentation/widgets/explore/lines_section.dart';
import 'package:metro_mobile/features/network/presentation/widgets/explore/network_diagram_section.dart';
import 'package:metro_mobile/features/network/presentation/widgets/network3d/network_3d_preview_card.dart';
import 'package:metro_mobile/features/network/presentation/widgets/route/route_search_body.dart';
import 'package:metro_mobile/l10n/l10n.dart';

/// P20. Tab Khám phá: bản đồ 3D, rồi tới sơ đồ tuyến hoặc tra lộ trình.
class ExploreScreen extends ConsumerStatefulWidget {
  const ExploreScreen({super.key});

  @override
  ConsumerState<ExploreScreen> createState() => _ExploreScreenState();
}

class _ExploreScreenState extends ConsumerState<ExploreScreen> {
  var _route = false;

  @override
  Widget build(BuildContext context) {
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
              Text(l.navExplore, style: context.text.displaySmall),
              MetroSpacing.gapMd,
              const ExploreSearchBar(),
              MetroSpacing.gapMd,
              const Network3dPreviewCard(),
              MetroSpacing.gapMd,
              SegmentedButton<bool>(
                showSelectedIcon: false,
                segments: [
                  ButtonSegment(
                    value: false,
                    icon: const Icon(LucideIcons.waypoints),
                    label: Text(l.lineDiagramTab),
                  ),
                  ButtonSegment(
                    value: true,
                    icon: const Icon(LucideIcons.route),
                    label: Text(l.routeShort),
                  ),
                ],
                selected: {_route},
                onSelectionChanged: (v) => setState(() => _route = v.first),
              ),
              MetroSpacing.gapMd,
              if (_route)
                const RouteSearchBody()
              else ...[
                const NetworkDiagramSection(),
                MetroSpacing.gapLg,
                Text(l.metroLines, style: context.text.titleLarge),
                MetroSpacing.gapSm,
                const LinesSection(),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
