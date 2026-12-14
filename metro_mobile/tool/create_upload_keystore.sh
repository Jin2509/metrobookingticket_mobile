#!/usr/bin/env bash
# Tạo khoá upload để ký bản phát hành Android (làm MỘT lần, giữ file cẩn thận: mất khoá thì không cập nhật được app
# trên Google Play nếu chưa bật Play App Signing).
#   bash tool/create_upload_keystore.sh            # tạo ~/metro-keys/upload-keystore.jks
#   OUT_DIR=/duong/dan bash tool/create_upload_keystore.sh
# In ra nội dung cần điền vào android/key.properties (build ở máy) và secrets GitHub (build trên CI).
set -Eeuo pipefail
OUT_DIR="${OUT_DIR:-$HOME/metro-keys}"
ALIAS="${ALIAS:-upload}"
KS="$OUT_DIR/upload-keystore.jks"

command -v keytool >/dev/null || { echo "Cần JDK (keytool)" >&2; exit 1; }
[ ! -e "$KS" ] || { echo "Đã có $KS — không ghi đè. Xoá/đổi tên nếu thật sự muốn tạo lại." >&2; exit 1; }
mkdir -p "$OUT_DIR" && chmod 700 "$OUT_DIR"

read -r -s -p "Mật khẩu keystore (>= 6 ký tự): " PASS; echo
read -r -s -p "Nhập lại: " PASS2; echo
[ "$PASS" = "$PASS2" ] && [ ${#PASS} -ge 6 ] || { echo "Mật khẩu không khớp hoặc quá ngắn" >&2; exit 1; }

keytool -genkeypair -v -keystore "$KS" -storetype JKS -keyalg RSA -keysize 2048 -validity 10000 \
  -alias "$ALIAS" -storepass "$PASS" -keypass "$PASS" \
  -dname "CN=HopOn Metro, OU=Mobile, O=Metro, L=Ho Chi Minh, C=VN" >/dev/null
chmod 600 "$KS"

cat <<MSG

Đã tạo: $KS  (alias: $ALIAS). SAO LƯU file này + mật khẩu ở nơi an toàn (password manager).

1) Build ở máy: tạo android/key.properties (đã nằm trong .gitignore):
   storeFile=$KS
   storePassword=<mật khẩu vừa nhập>
   keyAlias=$ALIAS
   keyPassword=<mật khẩu vừa nhập>

2) Build trên GitHub Actions: Settings > Environments > mobile-release > Secrets
   ANDROID_KEYSTORE_BASE64   = (lệnh dưới đã chép vào clipboard)
   ANDROID_KEYSTORE_PASSWORD = <mật khẩu>
   ANDROID_KEY_ALIAS         = $ALIAS
   ANDROID_KEY_PASSWORD      = <mật khẩu>
MSG
if command -v pbcopy >/dev/null; then
  base64 < "$KS" | tr -d '\n' | pbcopy && echo "   → base64 của keystore đã chép vào clipboard."
else
  echo "   → Lấy base64: base64 -w0 \"$KS\""
fi
