import 'package:dio/dio.dart';
import 'package:metro_mobile/features/staff/scan_history/data/sources/staff_scan_log.dart';
import 'package:metro_mobile/features/staff/scan_history/domain/entities/scan_log_entry.dart';
import 'package:metro_mobile/features/staff/scan_history/domain/repositories/scan_history_repository.dart';

ScanLogEntry scanLogEntryFromJson(Map<String, Object?> j) => ScanLogEntry(
  at: DateTime.parse(j['at']! as String),
  parking: j['parking'] == true,
  entry: j['entry'] == true,
  code: j['code']! as String,
  valid: j['valid'] == true,
  label: j['label'] as String? ?? '',
);

/// `GET /api/v1/me/gate-validations`: lượt soát vé hôm nay của nhân viên
/// (backend lưu, kể cả bị từ chối). Lỗi mạng thì trả `null`.
Future<List<ScanLogEntry>?> fetchTodayTicketScans(Dio dio) async {
  try {
    final res = await dio.get<List<dynamic>>('/api/v1/me/gate-validations');
    return [
      for (final j in (res.data ?? const []).cast<Map<String, Object?>>())
        ScanLogEntry(
          at: DateTime.parse(j['validatedAt']! as String).toLocal(),
          parking: false,
          entry: j['direction'] == 'ENTRY',
          code: j['ticketCode'] as String? ?? '—',
          valid: j['result'] == 'ACCEPTED',
          label:
              (j['result'] == 'ACCEPTED' ? j['productName'] : j['reason'])
                  as String? ??
              '',
        ),
    ];
  } on DioException {
    return null;
  }
}

/// Lịch sử ca: lượt soát vé lấy từ backend; lượt gửi xe (backend chưa ghi
/// người quét) lấy từ các lượt đã quét trên máy. Mất mạng thì dùng toàn bộ
/// lượt trên máy.
class ScanHistoryRemoteSource implements ScanHistoryRepository {
  const ScanHistoryRemoteSource(this._dio, this._log);
  final Dio _dio;
  final StaffScanLog _log;

  @override
  Future<List<ScanLogEntry>> getToday() async {
    final local = _log.today();
    final tickets = await fetchTodayTicketScans(_dio);
    if (tickets == null) return local;
    return [...tickets, ...local.where((e) => e.parking)]
      ..sort((a, b) => b.at.compareTo(a.at));
  }
}
