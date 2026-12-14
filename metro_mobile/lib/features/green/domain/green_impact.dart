import 'package:metro_mobile/core/utils/geo.dart';
import 'package:metro_mobile/features/network/domain/entities/network_catalog.dart';
import 'package:metro_mobile/features/network/domain/entities/route_plan.dart';

/// Hằng số chỉ dùng để minh hoạ. Hệ số tính CO2 và điểm của xe máy, Metro lấy
/// từ backend ([GreenRules]).
abstract final class GreenFactors {
  /// Ô tô xăng 0,162 kg CO2/km (DEFRA), chia cho 1,6 người trên xe.
  static const carKgPerKm = .162 / 1.6;

  /// Một cây xanh hấp thụ khoảng 21 kg CO2 mỗi năm.
  static const treeKgPerDay = 21 / 365;

  /// Sức chở một đoàn tàu Tuyến 1 và số người trung bình trên một xe máy.
  static const trainCapacity = 930;
  static const peoplePerMotorbike = 1.1;
}

/// Quy tắc tích và dùng CPoint do backend quản lý, quản trị đổi trên web.
/// Giá trị mặc định chỉ dùng khi chưa tải được.
class GreenRules {
  const GreenRules({
    this.baselineGramsPerKm = 90,
    this.metroGramsPerKm = 30,
    this.pointsPerKm = 10,
    this.minTripMinutes = 2,
    this.maxTripMinutes = 240,
    this.maxTripsPerDay = 6,
    this.pointsPerCheckIn = 0,
    this.maxDiscountVnd = 0,
    this.minDiscountVnd = 1000,
    this.redeemStep = 1000,
  });

  final int baselineGramsPerKm;
  final int metroGramsPerKm;
  final int pointsPerKm;
  final int minTripMinutes;
  final int maxTripMinutes;
  final int maxTripsPerDay;
  final int pointsPerCheckIn;

  /// Mức giảm tối đa mỗi đơn; 1 CPoint = 1 đồng.
  final int maxDiscountVnd;

  /// Đã dùng CPoint thì đơn phải giảm ít nhất chừng này đồng.
  final int minDiscountVnd;

  /// Dùng CPoint theo bội số này: 1000 điểm = 1.000 đ.
  final int redeemStep;

  /// CO2 bớt được so với xe máy, kg.
  double savedKg(double km) =>
      km * (baselineGramsPerKm - metroGramsPerKm) / 1000;

  /// Số CPoint dùng được cho đơn [price] khi đang có [balance]: làm tròn
  /// xuống theo [redeemStep]; 0 khi không đủ mức giảm tối thiểu
  /// [minDiscountVnd]. Khớp `LoyaltyService.usable` của backend.
  int redeemable(int balance, int price) {
    final n = [balance, price, maxDiscountVnd].reduce((a, b) => a < b ? a : b);
    final step = redeemStep < 1 ? 1 : redeemStep;
    final stepped = n <= 0 ? 0 : n ~/ step * step;
    return stepped >= minDiscountVnd && stepped > 0 ? stepped : 0;
  }
}

/// Một đoàn tàu đầy khách tương đương bao nhiêu xe máy trên đường.
int get motorbikesPerTrain =>
    (GreenFactors.trainCapacity / GreenFactors.peoplePerMotorbike).round();

/// Số ngày một cây xanh cần để hấp thụ lượng CO2 này.
double treeDays(double kg) => kg / GreenFactors.treeKgPerDay;

/// Chiều dài lộ trình theo đường thẳng nối các ga liên tiếp, km.
double routeKm(RoutePlan plan, NetworkCatalog catalog) {
  var meters = 0.0;
  for (final leg in plan.legs) {
    for (var i = 0; i + 1 < leg.stationIds.length; i++) {
      final a = catalog.station(leg.stationIds[i]);
      final b = catalog.station(leg.stationIds[i + 1]);
      if (a != null && b != null) {
        meters += distanceMeters(a.lat, a.lng, b.lat, b.lng);
      }
    }
  }
  return meters / 1000;
}

/// Tổng kết Hành trình xanh do backend tính khi quẹt ra ở cổng.
class GreenSummary {
  const GreenSummary({
    required this.trips,
    required this.km,
    this.savedKg = 0,
    this.monthTrips = 0,
    this.monthKm = 0,
    this.monthSavedKg = 0,
    this.cpoint = 0,
  });

  final int trips;
  final double km;
  final double savedKg;

  /// Riêng tháng hiện tại, dùng cho thẻ chia sẻ.
  final int monthTrips;
  final double monthKm;
  final double monthSavedKg;

  /// Số dư CPoint trong ví, dùng được khi mua vé.
  final int cpoint;

  GreenTier get tier => GreenTier.of(savedKg);
}

/// Năm cấp theo tổng CO2 đã bớt, khớp `GreenLevel` của backend.
enum GreenTier {
  seed(0, 5),
  sprout(5, 25),
  sapling(25, 100),
  tree(100, 500),
  forest(500, null);

  const GreenTier(this.fromKg, this.toKg);

  final double fromKg;
  final double? toKg;

  static GreenTier of(double kg) =>
      values.lastWhere((t) => kg >= t.fromKg, orElse: () => seed);

  /// Cấp kế tiếp, `null` khi đã ở cấp cao nhất.
  GreenTier? get next => index + 1 < values.length ? values[index + 1] : null;

  /// Tiến độ trong cấp hiện tại, từ 0 đến 1.
  double progress(double kg) {
    final to = toKg;
    return to == null ? 1 : ((kg - fromKg) / (to - fromKg)).clamp(0, 1);
  }
}

/// Độ xanh của mô hình Trái Đất, từ 0 tới 1: mỗi cấp chiếm một phần bằng nhau.
/// Giao diện chỉ đọc số này, nên muốn đổi cách tiến hóa (kể cả dùng mô hình ML)
/// chỉ cần thay hàm này.
double greenHealth(double kg) {
  final tier = GreenTier.of(kg);
  return (tier.index + tier.progress(kg)) / GreenTier.values.length;
}
