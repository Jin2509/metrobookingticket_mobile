import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Tăng mỗi khi người dùng bấm tab Trang chủ: đoàn tàu trên ô tìm kiếm chạy
/// lại một lượt.
final homeTrainReplayProvider = NotifierProvider<HomeTrainReplay, int>(
  HomeTrainReplay.new,
);

class HomeTrainReplay extends Notifier<int> {
  @override
  int build() => 0;

  void replay() => state++;
}
