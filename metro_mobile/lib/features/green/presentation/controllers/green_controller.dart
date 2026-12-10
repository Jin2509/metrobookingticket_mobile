import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:metro_mobile/core/di/core_providers.dart';
import 'package:metro_mobile/features/green/data/green_remote_source.dart';
import 'package:metro_mobile/features/green/domain/green_impact.dart';

final greenSourceProvider = Provider(
  (ref) => GreenRemoteSource(ref.watch(dioProvider)),
);

final greenSummaryProvider = FutureProvider.autoDispose<GreenSummary>(
  (ref) => ref.watch(greenSourceProvider).summary(),
);

final greenRulesProvider = FutureProvider.autoDispose<GreenRules>(
  (ref) => ref.watch(greenSourceProvider).rules(),
);

/// Số dư CPoint để đổi thành tiền giảm khi mua vé.
final cpointBalanceProvider = FutureProvider.autoDispose<int>(
  (ref) => ref.watch(greenSourceProvider).balance(),
);
