import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:metro_mobile/app/router/routes.dart';
import 'package:metro_mobile/design_system/design_system.dart';
import 'package:metro_mobile/features/network/domain/entities/station.dart';
import 'package:metro_mobile/features/network/presentation/controllers/catalog_providers.dart';
import 'package:metro_mobile/l10n/l10n.dart';

/// "Hôm nay đi đâu?": Futu bốc ngẫu nhiên một ga đang hoạt động để người dùng
/// có cớ khám phá. Bấm lại để đổi ga, chạm tên ga để mở chi tiết (kèm địa điểm
/// quanh ga).
class SurpriseStationCard extends ConsumerStatefulWidget {
  const SurpriseStationCard({super.key});

  @override
  ConsumerState<SurpriseStationCard> createState() =>
      _SurpriseStationCardState();
}

class _SurpriseStationCardState extends ConsumerState<SurpriseStationCard> {
  final _random = Random();
  Station? _picked;

  void _pick(List<Station> stations) {
    if (stations.isEmpty) return;
    Station next;
    do {
      next = stations[_random.nextInt(stations.length)];
    } while (stations.length > 1 && next.id == _picked?.id);
    setState(() => _picked = next);
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final catalog = ref.watch(catalogProvider).value;
    if (catalog == null) return const SizedBox.shrink();
    final stations = catalog.stations.values.where((s) => s.active).toList();
    if (stations.isEmpty) return const SizedBox.shrink();
    final picked = _picked;
    return MetroCard(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          MetroMascot(
            size: 64,
            mood: picked == null ? MascotMood.normal : MascotMood.happy,
            celebrate: picked != null,
            semanticLabel: l.mascotLabel,
          ),
          MetroSpacing.gapSm,
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(l.surpriseTitle, style: context.text.titleMedium),
                MetroSpacing.gapXxs,
                AnimatedSwitcher(
                  duration: const Duration(milliseconds: 250),
                  child: picked == null
                      ? Text(l.surpriseBody, style: context.text.bodySmall)
                      : _PickedStation(
                          key: ValueKey(picked.id),
                          station: picked,
                        ),
                ),
                MetroSpacing.gapSm,
                MetroButton(
                  label: picked == null ? l.surpriseAction : l.surpriseAgain,
                  icon: LucideIcons.dices,
                  size: MetroButtonSize.sm,
                  // Nút chính của màn là "Tìm lộ trình": ở đây dùng nút phụ.
                  variant: MetroButtonVariant.secondary,
                  onPressed: () => _pick(stations),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _PickedStation extends StatelessWidget {
  const _PickedStation({required this.station, super.key});

  final Station station;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return Semantics(
      button: true,
      label: l.viewStation(station.name),
      excludeSemantics: true,
      child: InkWell(
        borderRadius: MetroRadius.brLg,
        onTap: () => context.push(Routes.stationDetail(station.id)),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: MetroSpacing.xxs),
          child: Row(
            children: [
              Icon(LucideIcons.mapPin, size: 18, color: context.colors.primary),
              MetroSpacing.gapXxs,
              Expanded(
                child: Text(
                  l.surprisePicked(station.name),
                  style: context.text.bodyLarge?.copyWith(
                    color: context.colors.primary,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              Icon(
                LucideIcons.chevronRight,
                size: 18,
                color: context.colors.primary,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
