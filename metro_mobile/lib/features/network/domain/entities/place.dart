import 'package:flutter/foundation.dart';

/// Một địa điểm bất kỳ tìm được theo tên hoặc địa chỉ.
@immutable
class Place {
  const Place({
    required this.name,
    required this.address,
    required this.lat,
    required this.lng,
  });

  final String name;
  final String address;
  final double lat;
  final double lng;
}
