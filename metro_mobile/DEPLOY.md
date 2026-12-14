# Phát hành app mobile HopOn

> Tài liệu đầy đủ (chuẩn bị VPS, DNS, GitHub environment `production`, backend, reverse proxy Caddy, VNPay) nằm ở `docs/DEPLOY.md` trong repo backend. Các "mục 1.x / 3" nhắc tới bên dưới là của tài liệu đó.

**File trong repo:** `.github/workflows/mobile-release.yml` (ở gốc repo), `metro_mobile/tool/create_upload_keystore.sh`, `metro_mobile/android/app/build.gradle.kts` (ký bằng `android/key.properties`), `make release-apk` / `make release-aab`.

## 5. App mobile (repo `metrobookingticket_mobile`, thư mục `metro_mobile/`)

App đọc địa chỉ API **lúc build** từ `--dart-define-from-file`, gồm `BASE_URL` và `WS_URL`. Bản release Android và iOS **bắt buộc HTTPS** (cả hai hệ điều hành chặn `http://`), nên API phải đã chạy sau Caddy (mục 3).

| Mục | Giá trị hiện tại |
|---|---|
| Android applicationId | `vn.metro.metro_mobile` |
| iOS bundle id | `vn.metro.metroMobile` |
| Phiên bản | `version:` trong `pubspec.yaml`; CI dùng tag `mobile-vX.Y.Z` và tự tăng versionCode |
| Cấu hình môi trường | `config/prod.json`, `config/staging.json`. Domain đang là mẫu `api.metro.vn`, cần sửa lại cho đúng domain thật |

### 5.1. Android: tạo khoá ký (làm một lần)
```bash
cd metro_mobile
bash tool/create_upload_keystore.sh        # tạo ~/metro-keys/upload-keystore.jks, hỏi mật khẩu
```

**Sao lưu file `.jks` và mật khẩu** (ví dụ trong password manager). Mất khoá thì không cập nhật app được nữa nếu chưa bật Play App Signing.

Không bao giờ commit `.jks` hay `key.properties`; cả hai đã nằm trong `.gitignore`.

**Build ở máy:** tạo `android/key.properties` theo mẫu script in ra, rồi chạy:
```bash
make release-aab FLAVOR=prod     # → build/app/outputs/bundle/release/app-release.aab
make release-apk FLAVOR=prod     # → build/app/outputs/flutter-apk/app-release.apk
```
Nếu không có `key.properties`, bản release được ký bằng khoá debug. Bản đó chỉ để chạy thử và Google Play sẽ từ chối.

### 5.2. Android: build trên GitHub Actions
Repo mobile → *Settings → Environments → New environment → `mobile-release`*:

| Loại | Tên | Giá trị |
|---|---|---|
| Secret | `ANDROID_KEYSTORE_BASE64` | base64 của `.jks` (script đã chép sẵn vào clipboard; hoặc `base64 -i upload-keystore.jks \| pbcopy`) |
| Secret | `ANDROID_KEYSTORE_PASSWORD` | mật khẩu keystore |
| Secret | `ANDROID_KEY_ALIAS` | `upload` |
| Secret | `ANDROID_KEY_PASSWORD` | mật khẩu key (script dùng chung mật khẩu keystore) |
| Variable | `MOBILE_BASE_URL` | `https://api.example.com` |
| Variable | `MOBILE_WS_URL` | `wss://api.example.com/ws` |

**Phát hành một phiên bản:**
```bash
git tag mobile-v1.0.0 && git push origin mobile-v1.0.0
```

Workflow *Mobile Release* sẽ:
1. Tạo `config/release.json` từ các variable.
2. Chạy `build_runner`, `flutter analyze` và `flutter test`.
3. Ký và build **AAB + APK**, với obfuscate và file symbols riêng.
4. Tạo **GitHub Release** đính kèm file `hopon-1.0.0.apk` / `.aab`.

Chạy tay (*Actions → Mobile Release → Run workflow*) chỉ build, file tải ở mục *Artifacts*.

> Tag chỉ chứa số `X.Y.Z`. `versionCode` = 100 + số lần chạy workflow, luôn tăng nên Google Play nhận được.

### 5.3. Android: đưa lên Google Play
1. Tạo tài khoản [Google Play Console](https://play.google.com/console) (phí một lần 25 USD), rồi **Create app**.
2. Bật **Play App Signing**: Google giữ khoá ký app, khoá của bạn chỉ là upload key.
3. *Testing → Internal testing → Create release* → tải file `.aab` lên → thêm email tester → *Rollout*.
4. Điền các mục bắt buộc trước khi lên Production:
   - Store listing: tên, mô tả, ảnh chụp, icon 512×512.
   - Privacy policy URL, Data safety, Content rating, Target audience.
   - Quyền camera (quét QR) và vị trí (bản đồ): giải thích lý do trong Data safety.
5. Thử ổn trên Internal hoặc Closed testing thì *Promote release → Production*.

**Phát hành APK không qua Play:** gửi link GitHub Release. Người dùng cần bật "Cài ứng dụng không rõ nguồn gốc".

### 5.4. iOS: build trên Mac (không có trong CI)
Cần máy Mac có Xcode và tài khoản [Apple Developer Program](https://developer.apple.com/programs/) (99 USD/năm).

1. Ở Apple Developer → *Identifiers*, tạo App ID `vn.metro.metroMobile`. Ở [App Store Connect](https://appstoreconnect.apple.com), tạo app mới với bundle id này.
2. Mở `ios/Runner.xcworkspace` → target *Runner* → *Signing & Capabilities* → chọn Team, bật *Automatically manage signing*.
3. Build:
   ```bash
   cd metro_mobile
   dart run build_runner build --delete-conflicting-outputs
   flutter build ipa --release --dart-define-from-file=config/prod.json \
     --build-name=1.0.0 --build-number=1 --obfuscate --split-debug-info=build/symbols
   ```
4. Tải `build/ios/ipa/*.ipa` lên bằng app **Transporter**, hoặc *Xcode → Product → Archive → Distribute App*.
5. Trên App Store Connect, mở **TestFlight** và thêm tester. Muốn phát hành thì điền thông tin app và quyền riêng tư, rồi *Submit for Review*.

Mỗi lần nộp, build number phải tăng.

### 5.5. Kiểm tra sau khi cài
- Đăng nhập được, và xem được bản đồ, giờ tàu (WebSocket `WS_URL`).
- Mua vé bằng VNPay: trang VNPay mở trong trình duyệt, thanh toán xong quay lại app thì vé hiện.
- Quét QR (camera) và định vị hoạt động, tức các quyền đã được khai báo.
