import 'package:metro_mobile/app/router/routes.dart';

/// Đổi liên kết backend gửi kèm thông báo (VD `/tickets/12`) sang đường dẫn
/// của app. `null` = không có màn tương ứng, chạm chỉ đánh dấu đã đọc.
String? notificationRoute(String? link) {
  if (link == null) return null;
  // Đã là đường dẫn trong app.
  if (link.startsWith('/p/') || link.startsWith('/s/')) return link;
  return switch (Uri.parse(link).pathSegments) {
    ['tickets', final id] => Routes.ticketDetail(id),
    ['parking', 'bookings', final id] => Routes.parkingPass(id),
    ['parking', 'passes', _] => Routes.pTickets,
    ['announcements', final id] => Routes.newsDetail(id),
    ['student'] => Routes.pStudentVerify,
    ['green-journey'] => Routes.pGreen,
    _ => null,
  };
}
