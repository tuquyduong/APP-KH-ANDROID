#!/usr/bin/env bash
# Bước 0 — App hiện tại cài được, mở được, không chết.
set -uo pipefail
cd "$(dirname "$0")/.."; KQ="${1:?}"; . thu/chung.sh; TEN=BUOC_0
adb logcat -c || true
kiem "cài được gói" adb install -r -g app-thu.apk
adb shell am start -W -n $GOI/.LauncherActivity
kiem "Chrome mở trang trong App (tối đa 90 giây)" cho_toi 90 bash -c "adb shell dumpsys activity activities | grep -E 'topResumedActivity|mResumedActivity' | grep -q '$TD'"
echo "  màn đang mở: $(man_dang_mo)"
doc_man() { rm -f "$KQ/b0_man.xml"; adb shell uiautomator dump /sdcard/man.xml && adb pull /sdcard/man.xml "$KQ/b0_man.xml"; }
sang() { adb exec-out screencap > /tmp/b0_man.raw && man_sang /tmp/b0_man.raw; }
# Mở lại App thì Android đưa ảnh cũ của màn ra trước, rồi mới tới màn thật (lượt 312c28f: ảnh cũ đẹp, nửa giây sau màn đen). Nên phải còn nguyên sau 3 giây.
vao_app() { doc_man && da_vao_app "$KQ/b0_man.xml" && sang && sleep 3 && sang; }
kiem "qua màn mở, vào tới Trang chủ" cho_toi 120 vao_app
sleep 3; chup b0_mo_app
kiem "không có thanh địa chỉ" bash -c "! grep -q '$TD:id/url_bar' '$KQ/b0_man.xml'"
adb shell input keyevent KEYCODE_HOME; sleep 2
adb shell am start -W -n $GOI/.LauncherActivity
kiem "ra màn chính rồi mở lại vẫn vào App" cho_toi 60 vao_app
chup b0_mo_lai
adb shell am force-stop $TD; adb shell am force-stop $GOI; adb shell am start -W -n $GOI/.LauncherActivity
kiem "tắt hẳn cả hai rồi mở lại vẫn vào App" cho_toi 60 vao_app
dai_hong() { adb exec-out screencap > /tmp/b0_dai.raw && python3 thu/do_sang.py /tmp/b0_dai.raw dai | grep -qx hong; }
kiem "dải đầu màn vẫn màu hồng của App" cho_toi 20 dai_hong; chup b0_mo_lan_3
adb logcat -d > "$KQ/b0_logcat.txt"
kiem "ảnh màn chờ gửi được sang Chrome" bash -c "grep -q 'TWALauncherActivity\|TQD_CUA' '$KQ/b0_logcat.txt' && ! grep -q 'Failed to transfer splash image' '$KQ/b0_logcat.txt'"
kiem "App không chết, không treo lần nào" khong_chet "$KQ/b0_logcat.txt"
ket
