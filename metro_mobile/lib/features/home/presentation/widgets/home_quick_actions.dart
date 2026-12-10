import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:metro_mobile/app/router/routes.dart';
import 'package:metro_mobile/design_system/design_system.dart';
import 'package:metro_mobile/features/home/presentation/controllers/quick_book_controller.dart';
import 'package:metro_mobile/features/network/presentation/controllers/catalog_providers.dart';
import 'package:metro_mobile/features/network/presentation/navigation/open_map.dart';
import 'package:metro_mobile/l10n/l10n.dart';

/// Bốn việc chính xếp một hàng, cùng một kiểu hình vẽ: Mua vé, Gửi
/// xe, Bản đồ, Sơ đồ tuyến.
class HomeQuickActions extends ConsumerWidget {
  const HomeQuickActions({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final picked = ref.watch(quickBookProvider.select((s) => s.fromId));
    final catalog = ref.watch(catalogProvider).value;
    final from = picked != null && catalog?.station(picked) != null
        ? picked
        : null;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (final (i, action) in [
          _ActionTile(
            glyph: MetroGlyphKind.ticket,
            label: l.buyTicket,
            onTap: () => context.push(Routes.buy(from: from)),
          ),
          _ActionTile(
            glyph: MetroGlyphKind.parking,
            label: l.navParking,
            onTap: () => context.push(Routes.pParkingBook),
          ),
          _ActionTile(
            glyph: MetroGlyphKind.map,
            label: l.map,
            onTap: () => openMap(context, ref, stationId: from),
          ),
          _ActionTile(
            glyph: MetroGlyphKind.diagram,
            label: l.lineDiagram,
            onTap: () => context.push(Routes.pExploreNetwork),
          ),
        ].indexed) ...[if (i > 0) MetroSpacing.gapXs, Expanded(child: action)],
      ],
    );
  }
}

class _ActionTile extends StatelessWidget {
  const _ActionTile({
    required this.glyph,
    required this.label,
    required this.onTap,
  });

  final MetroGlyphKind glyph;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: label,
      excludeSemantics: true,
      child: InkWell(
        onTap: onTap,
        borderRadius: MetroRadius.brLg,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: MetroSpacing.xxs),
          child: Column(
            children: [
              MetroGlyph(glyph, color: context.colors.primary, size: 40),
              MetroSpacing.gapXs,
              Text(
                label,
                textAlign: TextAlign.center,
                maxLines: 2,
                style: context.text.labelMedium,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
