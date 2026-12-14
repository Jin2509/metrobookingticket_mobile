import 'package:flutter/material.dart';
import 'package:metro_mobile/design_system/design_system.dart';
import 'package:metro_mobile/features/bus/domain/bus_entities.dart';
import 'package:metro_mobile/features/bus/presentation/widgets/bus_route_badge.dart';
import 'package:metro_mobile/l10n/l10n.dart';

/// `[19]  Bến Thành – Chợ Lớn`
/// `      05:00 - 20:00 · 8–20 phút/chuyến · 7.000đ`
class BusRouteHeader extends StatelessWidget {
  const BusRouteHeader({required this.schedule, super.key});

  final BusSchedule schedule;

  @override
  Widget build(BuildContext context) {
    final s = schedule;
    final facts = [
      s.operationTime,
      if (s.headway != null) context.l10n.busEvery(s.headway!),
      if (s.fares.isNotEmpty) busFare(s.fares.first),
    ].whereType<String>().join(' · ');
    return Row(
      children: [
        BusRouteBadge(code: s.code),
        MetroSpacing.gapSm,
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(s.name, style: context.text.titleSmall),
              Text(facts, style: context.text.labelSmall),
            ],
          ),
        ),
      ],
    );
  }
}

/// "Vé lượt: 7,000 VNĐ" → "7.000đ".
String? busFare(String fare) {
  final m = RegExp(r'([\d.,]+)\s*VN[ĐD]').firstMatch(fare);
  return m == null ? null : '${m[1]!.replaceAll(',', '.')}đ';
}
