import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:metro_mobile/design_system/models/map_models.dart';
import 'package:metro_mobile/design_system/theme/metro_colors_ext.dart';
import 'package:metro_mobile/design_system/tokens/radius.dart';
import 'package:metro_mobile/design_system/tokens/spacing.dart';

/// Ghim biểu tượng của tiện ích quanh ga. Chỉ ghim đang chọn mới hiện tên.
class PlacePinLayer extends StatelessWidget {
  const PlacePinLayer({
    required this.places,
    this.selectedId,
    this.onTap,
    super.key,
  });

  final List<MapPlaceData> places;
  final String? selectedId;
  final ValueChanged<String>? onTap;

  @override
  Widget build(BuildContext context) {
    // Ghim đang chọn vẽ sau cùng để không bị ghim khác đè.
    final sorted = [
      ...places.where((p) => p.id != selectedId),
      ...places.where((p) => p.id == selectedId),
    ];
    return MarkerLayer(
      markers: [
        for (final p in sorted) ...[
          Marker(
            key: ValueKey(p.id),
            point: p.point,
            width: MetroSpacing.minTouch,
            height: MetroSpacing.minTouch,
            child: Semantics(
              button: true,
              label: p.label,
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: onTap == null ? null : () => onTap!(p.id),
                child: Center(
                  child: _Pin(place: p, selected: p.id == selectedId),
                ),
              ),
            ),
          ),
          if (p.id == selectedId)
            Marker(
              point: p.point,
              width: 180,
              height: 32,
              alignment: const Alignment(0, 2),
              child: _Callout(text: p.label),
            ),
        ],
      ],
    );
  }
}

class _Pin extends StatelessWidget {
  const _Pin({required this.place, required this.selected});

  final MapPlaceData place;
  final bool selected;

  @override
  Widget build(BuildContext context) {
    final size = selected ? 38.0 : 28.0;
    return AnimatedContainer(
      duration: const Duration(milliseconds: 180),
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: selected ? place.color : context.metro.card,
        shape: BoxShape.circle,
        border: Border.all(
          color: selected ? Colors.white : place.color,
          width: 2,
        ),
        boxShadow: const [BoxShadow(blurRadius: 6, color: Color(0x33000000))],
      ),
      child: Icon(
        place.icon,
        size: selected ? 20 : 15,
        color: selected ? Colors.white : place.color,
      ),
    );
  }
}

class _Callout extends StatelessWidget {
  const _Callout({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: Center(
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: context.colors.inverseSurface,
            borderRadius: MetroRadius.brPill,
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            child: Text(
              text,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: context.text.labelSmall?.copyWith(
                color: context.colors.onInverseSurface,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
