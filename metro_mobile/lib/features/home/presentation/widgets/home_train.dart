import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:metro_mobile/design_system/design_system.dart';
import 'package:metro_mobile/features/home/presentation/controllers/home_train_replay.dart';

/// Đoàn tàu chạy ngang phía trên ô "Bạn muốn đi đâu?": mỗi phút một lượt và
/// chạy lại khi bấm tab Trang chủ.
class HomeTrain extends ConsumerWidget {
  const HomeTrain({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) =>
      TrainPassStrip(replay: ref.watch(homeTrainReplayProvider));
}
