import 'package:flutter/material.dart';
import 'package:metro_mobile/design_system/design_system.dart';
import 'package:metro_mobile/features/bus/domain/bus_entities.dart';
import 'package:metro_mobile/features/bus/presentation/mappers/metro_link.dart';
import 'package:metro_mobile/l10n/l10n.dart';

/// Mặc định chỉ hiện trạm trong phạm vi đi bộ tới ga metro (kèm tên ga);
/// "Xem tất cả" mở toàn bộ trạm theo thứ tự xe chạy. Chạm trạm để xem
/// trên bản đồ.
class BusStopsDiagram extends StatefulWidget {
  const BusStopsDiagram({
    required this.stops,
    required this.links,
    required this.color,
    required this.selected,
    required this.onTap,
    super.key,
  });

  final List<BusStopPoint> stops;
  final List<MetroLink?> links; // ga gần từng trạm, cùng chỉ số
  final Color color;
  final int? selected;
  final ValueChanged<int> onTap;

  @override
  State<BusStopsDiagram> createState() => _BusStopsDiagramState();
}

class _BusStopsDiagramState extends State<BusStopsDiagram> {
  bool _all = false;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final w = widget;
    final shown = [
      for (var i = 0; i < w.stops.length; i++)
        if (_all || w.links[i] != null) i,
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (shown.isEmpty)
          Text(l.busNoMetroStop, style: context.text.bodySmall),
        for (final (k, i) in shown.indexed)
          InkWell(
            onTap: () => w.onTap(i),
            borderRadius: MetroRadius.brMd,
            child: IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  SizedBox(
                    width: 16,
                    child: Column(
                      children: [
                        Expanded(child: _seg(k == 0)),
                        Container(
                          width: 10,
                          height: 10,
                          decoration: BoxDecoration(
                            color: i == w.selected
                                ? w.color
                                : context.metro.card,
                            shape: BoxShape.circle,
                            border: Border.all(color: w.color, width: 2),
                          ),
                        ),
                        Expanded(child: _seg(k == shown.length - 1)),
                      ],
                    ),
                  ),
                  MetroSpacing.gapSm,
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(vertical: 8),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(w.stops[i].name, style: context.text.titleSmall),
                          if (w.links[i] case final m?)
                            Text(
                              l.busMetroWalk(m.station.name, m.meters.round()),
                              style: context.text.labelSmall?.copyWith(
                                color: w.color,
                              ),
                            ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        if (w.stops.isNotEmpty)
          TextButton(
            onPressed: () => setState(() => _all = !_all),
            child: Text(
              _all ? l.busShowLess : l.busShowAllStops(w.stops.length),
            ),
          ),
      ],
    );
  }

  Widget _seg(bool hidden) => Container(
    width: 2,
    color: hidden ? Colors.transparent : widget.color.withValues(alpha: .6),
  );
}
