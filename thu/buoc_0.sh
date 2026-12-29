#!/usr/bin/env bash
# Bước 0 — App hiện tại cài được, mở được, không chết.
set -uo pipefail
cd "$(dirname "$0")/.."; KQ="${1:?}"; . thu/chung.sh; TEN=BUOC_0
adb logcat -c || true
kiem "cài được gói" adb install -r -g app-thu.apk
adb shell am start -W -n $GOI/.LauncherActivity
kiem "Chrome mở trang trong App (tối đa 90 giây)" cho_toi 90 bash -c "adb shell dumpsys activity activities | grep -E 'topResumedActivity|mResumedActivity' | grep -q 'com.android.chrome'"
echo "  màn đang mở: $(man_dang_mo)"
co_chu() { adb shell uiautomator dump /sdcard/man.xml && adb pull /sdcard/man.xml "$KQ/b0_man.xml" && grep -qiE 'Trang chủ|Menu|Ưu đãi' "$KQ/b0_man.xml"; }
kiem "thấy chữ của App web (Trang chủ / Menu / Ưu đãi)" cho_toi 90 co_chu
chup b0_mo_app
kiem "không có thanh địa chỉ" bash -c "! grep -q 'com.android.chrome:id/url_bar' '$KQ/b0_man.xml'"
adb shell input keyevent KEYCODE_HOME; sleep 2
adb shell am start -W -n $GOI/.LauncherActivity
kiem "ra màn chính rồi mở lại vẫn vào App" cho_toi 40 co_chu
adb logcat -d > "$KQ/b0_logcat.txt"
kiem "App không chết lần nào" bash -c "! grep -A3 'FATAL EXCEPTION' '$KQ/b0_logcat.txt' | grep -q 'Process: $GOI'"
ket
