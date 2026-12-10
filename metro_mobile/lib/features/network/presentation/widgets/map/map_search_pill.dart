import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:metro_mobile/design_system/design_system.dart';
import 'package:metro_mobile/l10n/l10n.dart';

/// Ô "Bạn muốn đến ga nào?", chạm để mở bộ chọn ga.
class MapSearchPill extends StatelessWidget {
  const MapSearchPill({required this.onTap, super.key});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      child: Material(
        color: context.metro.card,
        shape: const StadiumBorder(),
        elevation: 3,
        shadowColor: MetroColors.shadow,
        child: InkWell(
          onTap: onTap,
          customBorder: const StadiumBorder(),
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: MetroSpacing.minTouch),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: MetroSpacing.md),
              child: Row(
                children: [
                  Icon(
                    LucideIcons.search,
                    size: 20,
                    color: context.colors.primary,
                  ),
                  MetroSpacing.gapXs,
                  Expanded(
                    child: Text(
                      context.l10n.mapSearchHint,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: context.text.bodyMedium,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
