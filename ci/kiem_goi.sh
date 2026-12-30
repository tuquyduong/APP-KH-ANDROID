#!/usr/bin/env bash
# Dựng gói nộp Google (AAB) CHƯA ký và kiểm. Tham số: thư mục kết quả. Gói đặt ở đó để chủ quán lấy về ký; máy này không có khoá thật.
set -uo pipefail
cd "$(dirname "$0")/.."; KQ="${1:?}"; . thu/chung.sh; TEN=GOI
BAN=$(grep -oP 'versionName "\K[^"]+' app/build.gradle); SO=$(grep -oP '^\s*versionCode \K\d+' app/build.gradle); GOI_NOP="$KQ/tuquyduong-$BAN-chua-ky.aab"
./gradlew --no-daemon --console=plain -q bundleRelease || exit 1
cp app/build/outputs/bundle/release/app-release.aab "$GOI_NOP"
A=$(ls "$ANDROID_HOME"/build-tools/*/aapt2 | tail -1); "$A" dump badging app-rut-gon.apk > "$KQ/goi.txt" 2>/dev/null; unzip -l "$GOI_NOP" > "$KQ/goi_tep.txt"
kiem "gói nộp mở được, có mã App" grep -q 'base/dex/classes.dex' "$KQ/goi_tep.txt"
khong_ky() { [ -s "$KQ/goi_tep.txt" ] && [ "$(grep -cE 'META-INF/.*\.(RSA|DSA|EC|SF)$' "$KQ/goi_tep.txt")" -eq 0 ]; }
kiem "gói nộp CHƯA ký" khong_ky
kiem "đúng mã gói, bản $BAN ($SO)" grep -q "^package: name='com.tuquyduong.app' versionCode='$SO' versionName='$BAN'" "$KQ/goi.txt"
kiem "số bản lớn hơn bản 1.0.1 (2)" [ "$SO" -gt 2 ]
kiem "twa-manifest.json cùng số bản" [ "$(jq -r '[.appVersionName,.appVersionCode,.appVersion]|join(" ")' twa-manifest.json)" = "$BAN $SO $BAN" ]
# Quyền: đúng ba quyền đã duyệt, cộng một quyền nội bộ thư viện AndroidX tự thêm (chỉ App mình dùng)
QUYEN=$(grep -oP "^uses-permission: name='\K[^']+" "$KQ/goi.txt" | sort | tr '\n' ' '); echo "  quyền: $QUYEN"
kiem "chỉ các quyền đã duyệt" [ "$QUYEN" = "android.permission.POST_NOTIFICATIONS android.permission.RECEIVE_BOOT_COMPLETED android.permission.SCHEDULE_EXACT_ALARM com.tuquyduong.app.DYNAMIC_RECEIVER_NOT_EXPORTED_PERMISSION " ]
kiem "không phải bản gỡ lỗi" bash -c "[ -s '$KQ/goi.txt' ] && ! grep -q application-debuggable '$KQ/goi.txt'"
kiem "không còn địa chỉ máy thử" bash -c "! grep -rn localhost twa-manifest.json app/build.gradle app/src"
kiem "biểu tượng thông báo và ảnh màn chờ trong suốt ở góc" python3 ci/goc_trong.py
"$A" dump xmltree app-rut-gon.apk --file AndroidManifest.xml > "$KQ/goi_khai.txt" 2>/dev/null; co_lop() { [ "$(grep -c "com.tuquyduong.app.$1" "$KQ/goi_khai.txt")" -gt 0 ]; }
kiem "bản khai đọc được, có nơi gọi dậy nhắc việc (đối chứng)" co_lop ChuongHen
trong_goi_nop() { [ "$(unzip -p "$GOI_NOP" base/manifest/AndroidManifest.xml | grep -ac "$1")" -gt 0 ]; }
kiem "bản khai trong gói nộp đọc được (đối chứng)" trong_goi_nop ChuongHen
for l in DoiTinThu TatThu; do kiem "không lẫn phần chỉ để thử: $l" eval "! co_lop $l && ! trong_goi_nop $l"; done
ls -l "$GOI_NOP"; sha256sum "$GOI_NOP"; ket
