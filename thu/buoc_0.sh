#!/usr/bin/env bash
# Bước 0 — App hiện tại cài được, mở được, không chết.
set -uo pipefail
cd "$(dirname "$0")/.."; KQ="${1:?}"; . thu/chung.sh; TEN=BUOC_0
adb logcat -c || true
kiem "cài được gói" adb install -r -g app-thu.apk
adb shell am start -W -n $GOI/.LauncherActivity
kiem "Chrome mở trang trong App (tối đa 90 giây)" cho_toi 90 bash -c "adb shell dumpsys activity activities | grep -E 'topResumedActivity|mResumedActivity' | grep -q 'com.android.chrome'"
echo "  màn đang mở: $(man_dang_mo)"
doc_man() { rm -f "$KQ/b0_man.xml"; adb shell uiautomator dump /sdcard/man.xml && adb pull /sdcard/man.xml "$KQ/b0_man.xml"; }
vao_app() { doc_man && da_vao_app "$KQ/b0_man.xml" && adb exec-out screencap > /tmp/b0_man.raw && man_sang /tmp/b0_man.raw; }
kiem "qua màn mở, vào tới Trang chủ" cho_toi 120 vao_app
sleep 3; chup b0_mo_app
kiem "không có thanh địa chỉ" bash -c "! grep -q 'com.android.chrome:id/url_bar' '$KQ/b0_man.xml'"
adb shell input keyevent KEYCODE_HOME; sleep 2
adb shell am start -W -n $GOI/.LauncherActivity
kiem "ra màn chính rồi mở lại vẫn vào App" cho_toi 60 vao_app
chup b0_mo_lai
adb logcat -d > "$KQ/b0_logcat.txt"
kiem "App không chết lần nào" bash -c "! grep -A3 'FATAL EXCEPTION' '$KQ/b0_logcat.txt' | grep -q 'Process: $GOI'"
ket
