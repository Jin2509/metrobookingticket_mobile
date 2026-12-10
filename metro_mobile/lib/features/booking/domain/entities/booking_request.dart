import 'package:flutter/foundation.dart';

/// Yêu cầu đặt vé, khớp query `/p/book?type&from&to`.
@immutable
class BookingRequest {
  const BookingRequest({
    required this.typeCode,
    this.fromId,
    this.toId,
    this.usePoints = 0,
  });

  final String typeCode;
  final String? fromId;
  final String? toId;

  /// Số CPoint trừ vào đơn (1 điểm = 1 đồng).
  final int usePoints;

  @override
  bool operator ==(Object other) =>
      other is BookingRequest &&
      other.typeCode == typeCode &&
      other.fromId == fromId &&
      other.toId == toId &&
      other.usePoints == usePoints;

  @override
  int get hashCode => Object.hash(typeCode, fromId, toId, usePoints);
}
