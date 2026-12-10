import 'package:metro_mobile/core/error/failure.dart';
import 'package:metro_mobile/features/wallet/data/dtos/wallet_dtos.dart';
import 'package:metro_mobile/features/wallet/domain/entities/paged.dart';
import 'package:metro_mobile/features/wallet/domain/entities/parking_pass.dart';
import 'package:metro_mobile/features/wallet/domain/entities/ticket.dart';
import 'package:metro_mobile/features/wallet/domain/entities/ticket_filter.dart';
import 'package:metro_mobile/features/wallet/domain/entities/wallet_transaction.dart';
import 'package:metro_mobile/features/wallet/domain/repositories/wallet_repository.dart';

import 'demo_ledger.dart';

/// Đọc vé/giao dịch/gửi xe từ `DemoLedger` (chung với Fake đặt vé).
class WalletFakeSource implements WalletRepository {
  WalletFakeSource(
    this._ledger, {
    this.latency = const Duration(milliseconds: 300),
  });

  final DemoLedger _ledger;
  final Duration latency;

  Future<void> _wait() => Future<void>.delayed(latency);

  Paged<T> _slice<T>(List<T> all, int page, int size) {
    final start = page * size;
    final items = all.skip(start).take(size).toList();
    return Paged(items: items, page: page, hasMore: start + size < all.length);
  }

  @override
  Future<Paged<Ticket>> getMyTickets(TicketFilter f, int page, int size) async {
    await _wait();
    final all = [
      for (final r in _ledger.tickets)
        if (f.matches(r['status']! as String))
          WalletDtos.ticket(_ticketJson(r)),
    ];
    return _slice(all, page, size);
  }

  @override
  Future<Ticket> getTicket(String id) async {
    await _wait();
    final r = _ledger.tickets.where((t) => t['id'] == id).firstOrNull;
    if (r == null) throw const NotFoundFailure('Không tìm thấy vé');
    return WalletDtos.ticket(_ticketJson(r));
  }

  @override
  Future<Paged<WalletTransaction>> getTransactions(int page, int size) async {
    await _wait();
    return _slice(
      _ledger.transactions.map(WalletDtos.transaction).toList(),
      page,
      size,
    );
  }

  @override
  Future<List<ParkingPass>> getActiveParking() async {
    await _wait();
    return [
      for (final r in _ledger.parking)
        if (r['status'] == 'CHUA_GUI' || r['status'] == 'DANG_GUI')
          WalletDtos.parking(_bookingJson(r)),
    ];
  }

  @override
  Future<List<ParkingPass>> getParkingHistory() async {
    await _wait();
    return [
      for (final r in _ledger.parking)
        if (r['status'] != 'CHUA_GUI' && r['status'] != 'DANG_GUI')
          WalletDtos.parking(_bookingJson(r)),
    ];
  }

  @override
  Future<ParkingPass> getParkingPass(String id) async {
    await _wait();
    final r = _ledger.parking.where((p) => p['id'] == id).firstOrNull;
    if (r == null) throw const NotFoundFailure('Không tìm thấy lượt gửi xe');
    return WalletDtos.parking(_bookingJson(r));
  }

  /// Ledger giữ lượt gửi xe theo shape của app; đổi sang `BookingResponse`
  /// của BE để test chạy qua đúng DTO thật.
  static Map<String, Object?> _bookingJson(Map<String, Object?> r) => {
    'id': r['id'],
    'lotName': r['lotName'],
    'plateNumber': r['plate'],
    'vehicleType': r['vehicle'],
    'endAt': r['validUntil'],
    'checkinAt': r['since'],
    'qrToken': r['qrToken'],
    'status': switch (r['status']) {
      'PENDING' => 'PENDING_PAYMENT',
      'CHUA_GUI' => 'PAID',
      'DANG_GUI' => 'CHECKED_IN',
      'LAY_XE' => 'COMPLETED',
      _ => 'EXPIRED',
    },
  };

  /// Vé trong ledger theo shape của app → `TicketResponse` của BE.
  static Map<String, Object?> _ticketJson(Map<String, Object?> r) => {
    'id': r['id'],
    'ticketCode': r['code'],
    'productCode': r['typeCode'],
    'productName': r['typeName'],
    'priceVnd': r['price'],
    'status': switch (r['status']) {
      'PAID' => 'ACTIVE',
      'PENDING' => 'PENDING_PAYMENT',
      final s => s,
    },
    'purchasedAt': r['purchasedAt'],
    'validFrom': r['validFrom'],
    'validUntil': r['validUntil'],
    'qrToken': r['qrToken'],
    if (r['fromName'] != null)
      'originStation': {'id': r['fromId'], 'name': r['fromName']},
    if (r['toName'] != null)
      'destinationStation': {'id': r['toId'], 'name': r['toName']},
  };
}
