# Báo cáo lỗi: app `metro_mobile` + backend

Ngày kiểm tra: 11/12/2026. Code: nhánh `main` (commit `e8860e7`) cộng các thay đổi chưa commit (đổi màu navy, font, tách bước thanh toán, CPoint ≥ 500đ).

## 0. Tóm tắt

| Hạng mục | Kết quả |
|---|---|
| QR vé / gửi xe / thanh toán | **Dùng được.** Cả 3 loại giải mã đúng 100%, VietQR đúng chuẩn NAPAS (xem mục 1) |
| `flutter analyze` | 0 lỗi, 0 cảnh báo, **22 info** (mục 5) |
| `flutter test` (không tính golden) | **27 test lỗi**. Cả 27 đều đã lỗi ở HEAD, không do thay đổi mới (mục 2) |
| `flutter test --tags golden` | **27 ảnh lệch** vì đổi giao diện, cần cập nhật, không phải bug (mục 3) |
| Backend `./mvnw test` | 299 test, **1 failure + 1 error** (mục 4) |
| Chạy thật trên máy | Có ANR lúc khởi động, thiếu `adb reverse` (mục 6) |

Cách chạy lại:

```bash
cd metro_mobile
flutter analyze
flutter test --exclude-tags golden          # test thường
flutter test --tags golden                  # so ảnh; cập nhật: make golden
cd ../../Project1_Metro_Ticket_BE && ./mvnw test   # cần Docker (Testcontainers)
```

---

## 1. Kiểm tra QR

Cách kiểm: dựng QR bằng đúng widget của app (`QrPassView`, `PaymentQrCode`) trên nền navy, chụp ảnh, rồi giải mã bằng thư viện zxing-cpp.

| QR | Nội dung | Giải mã | Ghi chú |
|---|---|---|---|
| Vé | `MTR1\|T\|<qrToken 43 ký tự>\|<epoch>` | Khớp | Nền trắng, có lề yên tĩnh, mức sửa lỗi M |
| Gửi xe | `MTR1\|P\|<qrToken>\|<epoch>` | Khớp | |
| Thanh toán VietQR | `000201 010212 38…QRIBFTTA 5303704 54…11400 5802VN 62…08<mã đơn> 6304<CRC>` | Khớp | GUID `A000000727`, BIN MB `970422`, CRC16-CCITT tính lại đúng |

Đối chiếu với backend:
- App nhân viên đọc `MTR1|…`, tách `qrToken` rồi gửi `POST /api/v1/gates/check-in|check-out {qrToken, stationId}`. BE tìm vé theo `qrToken`, nên hai bên khớp nhau.
- Nội dung chuyển khoản là `orderCode` (tiền tố SePay + 8 ký tự chữ hoa/số). App viết hoa, bỏ dấu, cắt 25 ký tự nhưng vẫn giữ nguyên mã. `PaymentOrderService.extractCode` dò đúng mẫu này trong webhook SePay.

**Rủi ro cần xử lý:**

| # | Mức | Vấn đề | Chỗ | Gợi ý |
|---|---|---|---|---|
| Q1 | Trung bình | BE có API vẽ QR PNG chứa **token thô** (không có `MTR1\|`). Nếu web hay nơi khác hiện ảnh này, app nhân viên báo "Quét lại" | BE `TicketService.java:195`, `ParkingBookingService.java:205`. App `lib/core/qr/metro_qr_codec.dart` (`decode`) | Cho `decode` nhận thêm token thô 43 ký tự base64url, hoặc để BE vẽ đúng định dạng `MTR1\|T\|…` |
| Q2 | Thấp | Ngân hàng SePay trả về không có trong bảng `VietQr._bins` thì `qrContent` rỗng, app phải dùng ảnh QR của SePay (cần mạng) | `lib/core/payment/vietqr.dart` (`_bins`), `booking_dtos.dart:92` | Cho BE trả luôn BIN 6 số trong trường `bank`, hoặc bổ sung bảng |
| Q3 | Thấp | Vé chưa thanh toán có `qrToken` rỗng, nên chuỗi QR là `MTR1\|T\|\|…` (không hợp lệ) | `build_pass_qr.dart`, `wallet_dtos.dart:43` | Ẩn QR khi token rỗng |
| Q4 | Thấp | Nếu tiền tố mã đơn SePay (`SEPAY_CODE_PREFIX`) dài trên 17 ký tự thì nội dung bị cắt 25 ký tự làm mất đuôi mã | `vietqr.dart` (`_ascii`) | Giữ tiền tố ngắn (≤ 6 ký tự) |

---

## 2. Test app lỗi (27): nhóm theo nguyên nhân

> Cả 27 test này cũng lỗi khi chạy trên HEAD gốc (đã so sánh bằng worktree riêng). Ở HEAD có 36 test lỗi; các thay đổi mới sửa được 9 test.

### 2.1 Test cũ, không còn khớp luồng hiện tại (cần quyết định giữ hành vi nào)

| Test | Hiện tượng | Nguyên nhân / gợi ý |
|---|---|---|
| `test/features/chatbot/chat_fab_test.dart:13`: 4 tab, Trợ lý là nút nổi… | Mong đợi tab `[Trang chủ, Khám phá, Vé, Tài khoản]`, thực tế có 5 tab `[Trang chủ, Vé, Bản đồ, Khám phá, Tài khoản]` | Test viết cho thiết kế 4 tab. Sửa danh sách mong đợi trong test |
| `chat_fab_test.dart:30`: nút nổi mở sheet chat… | Không tìm thấy widget để tap (finder theo predicate) | Nút Trợ lý đã đổi từ `FloatingActionButton` sang `MascotFab`. Tìm bằng `find.byTooltip('Trợ lý HopOn')` |
| `test/features/chatbot/chat_screen_test.dart:23`: P70 hỏi giá vé… | Mong đợi `/p/book?type=SINGLE&from=BT&to=TD`, thực tế `/p/buy?…` | Nút "Đặt vé" trong chatbot dùng `Routes.bookWith`, mở bước 1 (chọn vé). Muốn vào thẳng bước 2 (xác nhận) thì dùng `Routes.checkout(...)` ở `chat_attachment_view.dart:81`. Nếu không thì sửa test |
| `test/flows/app_flows.dart:49`: 7.3 tra lộ trình → đặt vé | Mong đợi `/p/book?type=SINGLE&from=BS&to=DHQG`, thực tế `/p/buy?…` | Tương tự: `route_result_card.dart:61` dùng `Routes.bookWith` |
| `test/features/booking/booking_flow_test.dart:98`: A3 hủy giao dịch → về Trang chủ | Mong đợi `/p/home`, thực tế quay về `/p/book?type=DAY` | `start_purchase.dart` dùng `context.push` vào màn QR, nên hủy thì quay lại màn xác nhận. Spec cũ muốn về Trang chủ: đổi sang `context.go(Routes.pHome)` sau khi hủy, hoặc sửa test |
| `test/features/parking/parking_screen_test.dart:24`: A1 biển số sai | Không thấy `BookingStepper` ở màn gửi xe | Màn gửi xe không còn thanh bước. Thêm lại `BookingStepper` hoặc sửa test |
| `parking_screen_test.dart:14/17` (helper `_next`): A3, A4, quay lại bước trước, đủ 3 bước | `Bad state: No element`; không thấy nút `MetroButton` "Tiếp tục" | Luồng 3 bước của màn gửi xe đã đổi (nhãn/nút). Đối chiếu `parking_booking_screen.dart` với test |
| `test/features/network/network_screens_test.dart:96`: P22 tàu sắp đến, Quanh ga… | Không thấy tab "Quanh ga" | Tab chi tiết ga đã đổi tên hoặc gộp (`station_info_tabs.dart`). Sửa nhãn trong test hoặc code |
| `test/features/notifications/notification_screens_test.dart:58`: thẻ vận hành → P62 | `Bad state: No element` khi tap "Bảo trì thang cuốn ga Ba Son" | Test kéo danh sách lên 200px sau khi cuộn tới thẻ, nên thẻ trôi khỏi màn và bị dispose. Bỏ bước `drag` hoặc dùng `ensureVisible` |

### 2.2 Màn nhân viên (staff): dữ liệu ca/ga không nạp trong test

| Test | Hiện tượng |
|---|---|
| `test/features/staff/staff_screens_test.dart:60`: S10/S11 hợp lệ… | Không thấy "Ga Thủ Đức" |
| `staff_screens_test.dart:86`: quét trùng trong 3s | Lịch sử quét rỗng (mong đợi 1) |
| `staff_screens_test.dart:95`: hết hạn, sai loại QR | Không thấy sheet kết quả |
| `staff_screens_test.dart:18` (`_scan`): Ra ga sai ga…, kịch bản 12.1 | `Bad state: No element` ở `test/helpers/fake_scanner.dart:47` (`ScannerHub.last`): **màn soát vé không tạo máy quét** |
| `staff_screens_test.dart:150`: S20/S21 gửi xe | Không thấy "Bãi PK2 · Thủ Đức" |
| `test/features/staff/incident_test.dart:60`: báo sự cố… | Không tìm thấy nút để tap |
| `test/flows/app_flows.dart:63`: 7.4 nhân viên check-in/out | Không thấy "VÉ HỢP LỆ" |
| `test/app/quality_sweep_test.dart:111`: trợ năng `/s/scan` | **Tương phản chữ không đạt WCAG** ở vùng `Rect(16, 612, 180, 660)` (nút bên trái phía dưới màn soát vé) |

Nhiều khả năng cùng một nguyên nhân: **màn soát vé không vào trạng thái đang quét** (chưa có ca/ga từ `shift_fake_source`, hoặc đang ở màn "chưa có quyền camera"), nên header không có tên ga và không tạo `QrScanner`. Hãy debug `features/staff/ticket_control/presentation/screens/*` với `test/fakes/shift_fake_source.dart` trước. Lỗi tương phản ở `/s/scan` cần xem màu chữ của nút đó trong theme staff.

### 2.3 Timer chưa hủy (Riverpod tự thử lại)

| Test | Hiện tượng |
|---|---|
| `test/app/app_flow_test.dart`: đăng xuất Passenger rồi đăng nhập Staff; còn refresh token: Splash…; Passenger không vào được route Staff | `A Timer is still pending even after the widget tree was disposed` |
| `test/features/auth/auth_screens_test.dart`: quên mật khẩu… | như trên |

Stack cho thấy timer 1,6s tạo bởi `ProviderElement.triggerRetry`: **một provider bị lỗi và Riverpod tự retry**. Gợi ý:
1. Tìm provider nào lỗi trong các luồng đăng nhập/đăng xuất (thường là provider gọi API khi chưa có token).
2. Hoặc tắt retry trong `ProviderContainer`/`ProviderScope` của test (`retry: (_, _) => null`).

### 2.4 Logic

| Test | Hiện tượng | Nguyên nhân / gợi ý |
|---|---|---|
| `test/features/network/network_usecases_test.dart:59`: danh mục được cache trong phiên | `getCatalog(refresh: true)` vẫn trả **cùng object** đã cache | Bug thật: `refresh: true` không bỏ qua cache. Xem `features/network/data/repositories/*` (hàm `getCatalog`) |
| `network_screens_test.dart`: P20 → P21 danh sách tuyến | `RenderFlex overflowed by 33 pixels` (hàng rộng 324dp, cao 25dp) và `Looking up a deactivated widget's ancestor is unsafe` | Lỗi xảy ra trong lúc chuyển từ Khám phá sang Chi tiết tuyến (element đã DEFUNCT). Chụp riêng từng màn ở 360/412dp thì không tràn. Nghi ngờ một widget gọi `context`/`Theme.of` trong `dispose()` và một `Row` cố định trong thẻ tuyến. Chạy `flutter test … --plain-name "P20 → P21"` để xem stack |

---

## 3. Golden lệch (27): do đổi giao diện, không phải bug

Ảnh lệch: `a1_login, a2_register, a3_otp, p50_passenger_account, s40_staff_account, p22_station_detail, p23_map_nearby, p26_route_result, p32_payment_qr, p33_failed, p33_refund, p33_success, p34_fares, p35_parking_book, p40_my_tickets, p41_ticket_expired, p41_ticket_qr, p52_transactions, p54_notification_settings, p60_notifications, p61_news, p70_chat, s10_camera_denied, s10_ticket_scan, s11_result_invalid, s11_result_valid, s20_parking_control`.

Đã cập nhật: `p10_home, p20_explore, p21_line_detail, p30_booking_confirm`. Khi đã duyệt giao diện thì chạy `make golden` rồi xem lại từng ảnh trước khi commit.

---

## 4. Backend (299 test: 1 failure, 1 error)

| Test | Hiện tượng | Gợi ý |
|---|---|---|
| `StudentAndGreenJourneyIntegrationTest.greenJourneyRecordedOnExit` (dòng 358) | `Expected size: 1 but was: 0`: **bảng xếp hạng Hành trình xanh rỗng** dù đã có 1 chuyến hợp lệ | Xem `GreenJourneyService.leaderboard`: truy vấn theo tháng/múi giờ, hoặc lọc người dùng không đủ điều kiện |
| `DemoProductDataMigrationTest.demoSeedAppliesOnTopOfMigrationsWithConsistentData` (dòng 31) | `PSQL ERROR: null value in column "qr_token" of relation "parking_monthly_pass" violates not-null constraint` | File seed demo chèn vé tháng gửi xe **thiếu `qr_token`**. Bổ sung cột này trong seed, hoặc sinh token khi seed |

Test mới cho quy tắc CPoint ≥ 500đ (`pointsMustDiscountAtLeast500Dong`) **đã qua**.

---

## 5. `flutter analyze`: 22 info (không có lỗi/cảnh báo)

| Luật | Vị trí |
|---|---|
| lines_longer_than_80_chars | `lib/core/network/api_exception.dart:40`, `lib/features/auth/data/sources/auth_remote_source.dart:76`, `lib/features/green/presentation/controllers/green_tier_watcher.dart:9`, `lib/features/parking/presentation/widgets/parking_step_details.dart:12`, `lib/features/parking/presentation/widgets/parking_step_lot.dart:11`, `lib/features/staff/shift/domain/entities/staff_shift.dart:27`, `test_contract/backend_contract_test.dart:116` |
| cascade_invocations | `lib/app/app.dart:54`, `lib/features/green/presentation/widgets/green_earth_painter.dart:53`, `test/fakes/demo_ledger.dart:199` |
| discarded_futures | `lib/features/home/presentation/widgets/mascot_greeting.dart:80`, `:87` |
| use_setters_to_change_properties | `lib/features/booking/presentation/widgets/purchase/cpoint_redeem_tile.dart:18`, `lib/features/network/presentation/controllers/place_providers.dart:45` |
| unnecessary_import | `lib/design_system/organisms/mascot/mascot_painter.dart:3` |
| use_null_aware_elements | `lib/design_system/organisms/network_3d/network_3d_train_layer.dart:63` |
| omit_local_variable_types | `lib/design_system/organisms/payment_qr/payment_qr_code.dart:29` |
| no_default_cases | `lib/features/booking/presentation/screens/payment_result_screen.dart:46` |
| always_put_required_named_parameters_first | `lib/features/booking/presentation/widgets/payment_result/result_panel.dart:11` |
| unnecessary_const_in_enum_constructor | `lib/features/green/domain/green_impact.dart:117` |
| avoid_redundant_argument_values | `test/fakes/shift_fake_source.dart:20` |
| curly_braces_in_flow_control_structures | `tool/generate_app_icon_test.dart:15` |

Phần lớn sửa tự động được bằng `dart fix --apply`.

---

## 6. Lỗi khi chạy thật trên máy (Samsung SM A176B, Android 16)

| # | Hiện tượng | Nguyên nhân | Gợi ý |
|---|---|---|---|
| R1 | `Lost connection to device` ngay sau khi mở app | **ANR** "Input dispatching timed out (Application does not have a focused window)". Luồng chính bị chặn khoảng 10 giây (`Skipped 624 frames`) trong lúc máy thiếu RAM | Bản debug khởi động rất nặng. Kiểm tra việc làm nặng trong `main()`/khởi tạo provider đầu tiên, dời sang sau frame đầu. Thử `--profile` để đo |
| R2 | App không gọi được API trên máy thật | Chạy `flutter run` trực tiếp mà **chưa `adb reverse tcp:8080 tcp:8080`** | Luôn dùng `make run-device` |
| R3 | Intro đoàn tàu không chạy khi mở app | Intro chỉ chạy khi **đăng nhập mới**, khôi phục phiên thì bỏ qua (`lib/app/app.dart`) | Đúng thiết kế. Đoàn tàu ở Trang chủ chạy mỗi phút và khi bấm tab Trang chủ |

---

## 7. Ưu tiên đề xuất

1. **2.2 Staff** (8 test, cùng một nguyên nhân) và **Q1** QR token thô: ảnh hưởng trực tiếp việc soát vé.
2. **4** Backend: seed `qr_token` (chặn dữ liệu demo) và bảng xếp hạng.
3. **2.4** cache `refresh: true` (bug thật).
4. **2.1** quyết định hành vi điều hướng (chatbot/lộ trình vào bước 1 hay 2, hủy QR về đâu) rồi sửa code hoặc test cho khớp.
5. **2.3** timer retry, **3** cập nhật golden, **5** `dart fix --apply`.
