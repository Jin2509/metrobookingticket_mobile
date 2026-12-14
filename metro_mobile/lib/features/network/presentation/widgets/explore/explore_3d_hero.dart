import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:metro_mobile/app/router/routes.dart';
import 'package:metro_mobile/design_system/design_system.dart';
import 'package:metro_mobile/features/network/domain/entities/network_catalog.dart';
import 'package:metro_mobile/features/network/presentation/controllers/catalog_providers.dart';
import 'package:metro_mobile/features/network/presentation/controllers/route_search_controller.dart';
import 'package:metro_mobile/features/network/presentation/mappers/network_view_mappers.dart';
import 'package:metro_mobile/features/network/presentation/widgets/route/route_form_card.dart';
import 'package:metro_mobile/l10n/l10n.dart';

/// Lộ trình tra ngay trên tab Khám phá (chưa điền sẵn ga).
const RouteQuery exploreRouteQuery = (from: null, to: null);

/// Đầu tab Khám phá: cảnh 3D mạng lưới làm nền (bản xem trước đứng yên, không
/// nghe vị trí tàu để đỡ tốn pin), bộ tìm lộ trình nổi phía trên. Ga đi/đến đang chọn được tô sáng trên mô hình; chạm "Sơ đồ 3D" để
/// mở toàn màn hình và xoay, phóng to.
class Explore3dHero extends ConsumerWidget {
  const Explore3dHero({super.key});

  static const _sceneHeight = 260.0;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return AsyncValueView(
      value: ref.watch(catalogProvider),
      onRetry: () => ref.invalidate(catalogProvider),
      loading: const MetroSkeleton(height: 460, radius: MetroRadius.xxl),
      data: (catalog) => Stack(
        children: [
          // Cảnh 3D chiếm nửa trên, form đè lên mép dưới cảnh.
          Positioned(
            left: 0,
            right: 0,
            top: 0,
            height: _sceneHeight + 80,
            child: _Scene(catalog: catalog),
          ),
          const Padding(
            padding: EdgeInsets.fromLTRB(
              MetroSpacing.sm,
              _sceneHeight,
              MetroSpacing.sm,
              0,
            ),
            child: RouteFormCard(query: exploreRouteQuery),
          ),
        ],
      ),
    );
  }
}

class _Scene extends ConsumerWidget {
  const _Scene({required this.catalog});

  final NetworkCatalog catalog;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final route = ref.watch(routeSearchProvider(exploreRouteQuery));
    return DecoratedBox(
      decoration: const BoxDecoration(
        borderRadius: MetroRadius.brXxl,
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [MetroColors.sidebar, MetroColors.brandDeep],
        ),
      ),
      child: ClipRRect(
        borderRadius: MetroRadius.brXxl,
        child: Stack(
          children: [
            Positioned.fill(
              bottom: 64,
              child: Network3dView(
                lines: catalog.diagramLines,
                interactive: false,
                selectedId: route.toId ?? route.fromId,
              ),
            ),
            Positioned(
              right: MetroSpacing.sm,
              top: MetroSpacing.sm,
              child: Material(
                color: MetroColors.primaryForeground.withValues(alpha: .14),
                shape: const StadiumBorder(),
                clipBehavior: Clip.antiAlias,
                child: InkWell(
                  onTap: () => context.push(Routes.pExploreNetwork),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: MetroSpacing.sm,
                      vertical: MetroSpacing.xs,
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          l.network3dTitle,
                          style: context.text.labelMedium?.copyWith(
                            color: MetroColors.primaryForeground,
                          ),
                        ),
                        MetroSpacing.gapXxs,
                        const Icon(
                          LucideIcons.maximize2,
                          size: 16,
                          color: MetroColors.primaryForeground,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
