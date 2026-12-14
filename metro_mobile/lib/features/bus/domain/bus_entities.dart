import 'package:flutter/foundation.dart';

/// Một chuyến: giờ xuất bến và giờ tới bến cuối, tính bằng phút trong ngày.
@immutable
class BusTrip {
  const BusTrip({required this.start, this.end});

  final int start;
  final int? end;
}

/// Một chiều chạy của tuyến (lượt đi / lượt về).
@immutable
class BusDirection {
  const BusDirection({
    required this.outbound,
    required this.startStop,
    required this.endStop,
    required this.trips,
    this.operationTime,
    this.headway,
    this.runningMinutes,
    this.applyDates,
    this.path,
  });

  final bool outbound;
  final String startStop;
  final String endStop;
  final String? operationTime;
  final String? headway;
  final int? runningMinutes;

  /// Ngày áp dụng của lịch, VD "T2, T3, T4, T5, T6".
  final String? applyDates;

  /// Lộ trình dạng chữ "Đường A - Đường B - …".
  final String? path;

  /// Đã sắp theo giờ xuất bến.
  final List<BusTrip> trips;

  /// Chuyến đầu tiên xuất bến từ [minuteOfDay] trở đi (null nếu hết chuyến).
  int? nextIndex(int minuteOfDay) {
    for (var i = 0; i < trips.length; i++) {
      if (trips[i].start >= minuteOfDay) return i;
    }
    return null;
  }

  /// Đang trong khung giờ có xe chạy: từ chuyến đầu tới lúc chuyến cuối
  /// tới bến.
  bool runningAt(int minuteOfDay) {
    if (trips.isEmpty) return false;
    final last = trips.last;
    return minuteOfDay >= trips.first.start &&
        minuteOfDay <= (last.end ?? last.start);
  }
}

/// Thông tin vận hành + lịch hôm nay của một tuyến (`/bus/routes/{id}/schedule`).
@immutable
class BusSchedule {
  const BusSchedule({
    required this.routeId,
    required this.code,
    required this.name,
    required this.fares,
    required this.directions,
    this.color,
    this.type,
    this.distanceKm,
    this.operator,
    this.operationTime,
    this.headway,
    this.tripMinutes,
    this.tripsPerDay,
  });

  final String routeId;
  final String code;
  final String name;

  /// Màu tuyến dạng ARGB (null nếu nguồn không có).
  final int? color;
  final String? type;
  final double? distanceKm;
  final String? operator;
  final String? operationTime;
  final String? headway;
  final int? tripMinutes;
  final int? tripsPerDay;
  final List<String> fares;
  final List<BusDirection> directions;
}

/// Một trạm dừng buýt có toạ độ.
@immutable
class BusStopPoint {
  const BusStopPoint({
    required this.name,
    required this.lat,
    required this.lng,
    this.stopId,
  });

  final String? stopId;
  final String name;
  final double lat;
  final double lng;
}

/// Trạm và đường đi của một chiều (`/bus/routes/{id}`).
@immutable
class BusPathVariant {
  const BusPathVariant({required this.stops, required this.path});

  final List<BusStopPoint> stops;

  /// Các điểm (lat, lng) của đường xe chạy.
  final List<(double, double)> path;

  static const empty = BusPathVariant(stops: [], path: []);
}

/// Hình học tuyến theo chiều: lượt đi / lượt về.
@immutable
class BusRouteGeo {
  const BusRouteGeo({required this.outbound, required this.inbound});

  final BusPathVariant outbound;
  final BusPathVariant inbound;

  BusPathVariant of({required bool outbound}) =>
      outbound ? this.outbound : inbound;
}

/// Một tuyến (một chiều) sắp đến trạm gần ga
/// (`/stations/{id}/bus/departures`).
@immutable
class BusDeparture {
  const BusDeparture({
    required this.routeId,
    required this.code,
    required this.toward,
    required this.times,
    this.outbound = true,
    this.headway,
    this.stopId,
    this.stopName,
    this.stopLat,
    this.stopLng,
  });

  final String routeId;
  final String code;

  /// Chiều xe chạy qua trạm đón.
  final bool outbound;

  /// Trạm đón: mã (khớp [BusStopPoint.stopId]) và toạ độ thật.
  final String? stopId;
  final double? stopLat;
  final double? stopLng;

  /// Bến cuối của chiều này.
  final String toward;
  final String? headway;
  final String? stopName;

  /// Giờ tới trạm dự kiến (phút trong ngày), tăng dần.
  final List<int> times;
}

/// "05:30" → 330.
int? parseClock(String? hhmm) {
  final m = RegExp(r'^(\d{1,2}):(\d{2})').firstMatch(hhmm?.trim() ?? '');
  if (m == null) return null;
  return int.parse(m[1]!) * 60 + int.parse(m[2]!);
}

/// 330 → "05:30" (giờ vượt 24 vẫn quay vòng).
String formatClock(int minuteOfDay) {
  final m = minuteOfDay % (24 * 60);
  return '${(m ~/ 60).toString().padLeft(2, '0')}:'
      '${(m % 60).toString().padLeft(2, '0')}';
}
