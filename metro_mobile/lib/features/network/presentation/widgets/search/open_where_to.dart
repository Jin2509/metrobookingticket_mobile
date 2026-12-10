import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:metro_mobile/features/network/domain/entities/place.dart';
import 'package:metro_mobile/features/network/domain/entities/station.dart';
import 'package:metro_mobile/features/network/presentation/controllers/place_providers.dart';
import 'package:metro_mobile/features/network/presentation/widgets/search/where_to_sheet.dart';

/// Mở ô tìm kiếm. Chọn ga thì gọi [onStation]; chọn địa điểm thì đặt làm
/// điểm đến rồi gọi [onPlace].
Future<void> openWhereTo(
  BuildContext context,
  WidgetRef ref, {
  required void Function(String stationId) onStation,
  VoidCallback? onPlace,
}) async {
  final picked = await showWhereTo(context);
  if (!context.mounted) return;
  switch (picked) {
    case Station(:final id):
      ref.read(destinationProvider.notifier).clear();
      onStation(id);
    case final Place place:
      ref.read(destinationProvider.notifier).set(place);
      onPlace?.call();
  }
}
