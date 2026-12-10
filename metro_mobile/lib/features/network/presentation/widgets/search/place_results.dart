import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:metro_mobile/design_system/design_system.dart';
import 'package:metro_mobile/features/network/presentation/controllers/place_providers.dart';
import 'package:metro_mobile/l10n/l10n.dart';

/// Phần "Địa điểm" trong ô tìm kiếm.
class PlaceResults extends ConsumerWidget {
  const PlaceResults({required this.query, super.key});

  final String query;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final results = ref.watch(placeSearchProvider(query));
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(l.placesSection, style: context.text.titleSmall),
        ...results.when(
          loading: () => const [LinearProgressIndicator()],
          error: (_, _) => [
            Text(l.placeSearchFailed, style: context.text.bodySmall),
          ],
          data: (list) => list.isEmpty
              ? [Text(l.placeNotFound, style: context.text.bodySmall)]
              : [
                  for (final p in list)
                    ListTile(
                      contentPadding: EdgeInsets.zero,
                      leading: const Icon(LucideIcons.mapPin),
                      title: Text(p.name),
                      subtitle: Text(
                        p.address,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      onTap: () => Navigator.of(context).pop(p),
                    ),
                ],
        ),
        MetroSpacing.gapMd,
      ],
    );
  }
}
