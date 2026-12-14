import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:metro_mobile/design_system/design_system.dart';
import 'package:metro_mobile/features/forecast/presentation/widgets/route_forecast_tip.dart';
import 'package:metro_mobile/features/network/presentation/controllers/catalog_providers.dart';
import 'package:metro_mobile/features/network/presentation/controllers/route_search_controller.dart';
import 'package:metro_mobile/features/network/presentation/widgets/route/route_form_card.dart';
import 'package:metro_mobile/features/network/presentation/widgets/route/route_result_card.dart';
import 'package:metro_mobile/l10n/l10n.dart';

/// Form chọn ga và kết quả lộ trình (UC5-03).
class RouteSearchBody extends StatelessWidget {
  const RouteSearchBody({this.from, this.to, super.key});

  final String? from;
  final String? to;

  @override
  Widget build(BuildContext context) {
    final query = (from: from, to: to);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        RouteFormCard(query: query),
        MetroSpacing.gapMd,
        RouteSearchResults(query: query),
      ],
    );
  }
}

/// Kết quả tìm lộ trình của [query]: đang tìm, không có đường, lỗi hoặc lộ
/// trình kèm dự báo đông. Chưa tìm thì không hiện gì.
class RouteSearchResults extends ConsumerWidget {
  const RouteSearchResults({required this.query, super.key});

  final RouteQuery query;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(routeSearchProvider(query));
    final catalog = ref.watch(catalogProvider).value;
    final plan = state.plan;
    if (state.searching) {
      return const MetroSkeleton(height: 220, radius: MetroRadius.lg);
    }
    if (state.notFound) {
      return EmptyState(
        icon: LucideIcons.route,
        title: context.l10n.routeNotFound,
        message: context.l10n.routeNotFoundBody,
      );
    }
    if (state.error != null) {
      return ErrorState(
        message: state.error!,
        onRetry: ref.read(routeSearchProvider(query).notifier).search,
      );
    }
    if (plan == null || catalog == null) return const SizedBox.shrink();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        RouteResultCard(plan: plan, catalog: catalog),
        RouteForecastTip(
          stationId: plan.fromId,
          stationName: catalog.station(plan.fromId)?.name ?? '',
        ),
      ],
    );
  }
}
