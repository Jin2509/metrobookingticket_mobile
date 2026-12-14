/// Hằng số path (mục 6.1).
abstract final class Routes {
  static const splash = '/splash';
  static const unsupported = '/unsupported';

  // Auth (dùng chung 2 vai trò)
  static const login = '/auth/login';
  static const register = '/auth/register';
  static const otp = '/auth/otp';
  static const twoFactor = '/auth/two-factor';
  static const forgot = '/auth/forgot';
  static const reset = '/auth/reset';
  static const resetOtp = '/auth/reset/otp';

  // Passenger shell
  static const pHome = '/p/home';
  static const pExplore = '/p/explore';
  static const pTickets = '/p/tickets';
  static const pMap = '/p/map';
  static const bookingHistory = '$pTickets/history';
  static const pGreen = '/p/green';
  static const pStudentVerify = '/p/student/verify';
  static const pAssistant = '/p/assistant';
  static const pAccount = '/p/account';

  // Staff shell
  static const sScan = '/s/scan';
  static const sParking = '/s/parking';
  static const sHistory = '/s/history';
  static const sAccount = '/s/account';
  static const sParkingScan = '$sParking/scan';
  static const sIncidents = '/s/incidents';
  static const sIncidentNew = '$sIncidents/new';

  static String sIncidentDetail(String id) => '$sIncidents/$id';

  // Khám phá (nested trong tab, giữ bottom nav)
  static const pExploreRoute = '$pExplore/route';
  static const pExploreNetwork = '$pExplore/network';

  /// Tra cứu xe buýt: danh sách tuyến và lịch chạy từng tuyến.
  static const pExploreBus = '$pExplore/bus';

  /// [stop] + [outbound]: trạm đón từ danh sách "Gần bạn", để màn tuyến
  /// mở đúng chiều, đánh dấu trạm và chỉ đường đi bộ tới đó.
  static String busRoute(String route, {String? stop, bool? outbound}) {
    final path = '$pExploreBus/${Uri.encodeComponent(route)}';
    final q = {
      'stop': ?stop,
      if (outbound != null) 'dir': outbound ? 'out' : 'in',
    };
    return q.isEmpty ? path : '$path?${Uri(queryParameters: q).query}';
  }

  static String lineDetail(String id) => '$pExplore/lines/$id';

  static String stationDetail(String id) => '$pExplore/stations/$id';

  static String routeSearch({String? from, String? to}) =>
      _query(pExploreRoute, {'from': from, 'to': to});

  /// Bản đồ, có thể căn giữa vào một ga hoặc mở sẵn "Ga gần bạn".
  static String map({String? stationId, bool nearby = false}) =>
      _query(pMap, {'station': stationId, 'nearby': nearby ? '1' : null});

  // Đặt vé (toàn màn hình, ngoài tab)
  static const book = '/p/book';
  static const fares = '/p/fares';

  /// Màn mua vé (P29): chọn loại vé + hành trình rồi thanh toán.
  static const pBuy = '/p/buy';

  static String buy({String? type, String? from, String? to}) =>
      _query(pBuy, {'type': type, 'from': from, 'to': to});

  static String bookWith(String type, {String? from, String? to}) =>
      buy(type: type, from: from, to: to);

  /// Bước thanh toán (P30): xem giá, chọn dùng CPoint rồi mới tạo mã QR.
  static String checkout(String type, {String? from, String? to}) =>
      _query(book, {'type': type, 'from': from, 'to': to});

  static String payment(String orderId) => '$book/payment/$orderId';

  static String paymentResult(
    String orderId,
    String status, {
    String? ticketId,
    String? parkingId,
    String? refundCode,
  }) => _query('$book/result', {
    'order': orderId,
    'status': status,
    'ticket': ticketId,
    'parking': parkingId,
    'refund': refundCode,
  });

  static String ticketDetail(String id) => '$pTickets/$id';

  static String parkingPass(String id) => '$pTickets/parking/$id';

  static const pProfile = '$pAccount/profile';
  static const sProfile = '$sAccount/profile';
  static const pTransactions = '$pAccount/transactions';
  static const pNews = '$pAccount/news';
  static const pNotificationSettings = '$pAccount/notification-settings';
  static const pNotifications = '/p/notifications';

  static String newsDetail(String id) => '/p/news/$id';
  static const pParkingBook = '/p/parking/book';

  static String _query(String path, Map<String, String?> params) {
    final q = {
      for (final e in params.entries)
        if (e.value != null) e.key: e.value!,
    };
    return q.isEmpty ? path : Uri(path: path, queryParameters: q).toString();
  }

  static String otpFor(String email, {Duration? expiresIn}) =>
      _query(otp, {'email': email, 'expires': expiresIn?.inSeconds.toString()});

  /// Giữ [from] để sau bước 2 về đúng màn đang mở dở.
  static String twoFactorFor({String? from}) =>
      _query(twoFactor, {'from': from});

  static String resetFor(String email) => _query(reset, {'email': email});

  /// Xác nhận đổi email, nằm dưới màn Hồ sơ của shell tương ứng.
  static String verifyNewEmail(String profilePath, String email) =>
      _query('$profilePath/verify-email', {'email': email});
}
