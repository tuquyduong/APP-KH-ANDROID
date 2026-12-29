#!/usr/bin/env bash
# Bài DÒ (không phải bài thử): Android 10 khởi động lại xong vì sao nhắc trễ 5 phút; chạm lời nhắc lúc App đang mở có mất nối không.
. <(sed '/^echo "  SDK/,$d' "$(dirname "$0")/buoc_7.sh")
TEN=BUOC_9
boot_id() { adb shell cat /proc/sys/kernel/random/boot_id | tr -d '\r'; }
da_len() { [ "$(adb shell getprop sys.boot_completed | tr -d '\r')" = 1 ]; }
# so_may <nhãn>: nhóm hay mở, lịch sử dùng, và lần hẹn của App trong sổ báo thức
so_may() {
  echo "  [$1] $(adb shell date +%T | tr -d '\r') nhóm=$(adb shell am get-standby-bucket $GOI 2>&1 | tail -1 | tr -d '\r') · sạc: $(adb shell dumpsys battery | grep -E 'powered: true' | tr -d '\r' | tr '\n' ' ')"
  adb shell dumpsys usagestats > "$KQ/b9_$1_dung.txt"; grep -E "package=$GOI .*(bucket|used)" "$KQ/b9_$1_dung.txt" | tail -2
  adb shell dumpsys alarm > "$KQ/b9_$1_hen.txt"; grep -A4 -E "RTC_WAKEUP.*$GOI" "$KQ/b9_$1_hen.txt" | head -14
  grep -iE 'parole|mAppStandbyParole|charging' "$KQ/b9_$1_hen.txt" "$KQ/b9_$1_dung.txt" | sed 's/.*txt://' | head -6
}
khoi_dong_lai() { case $1 in
  dung_cach) adb root; sleep 3; adb wait-for-device; adb shell svc power reboot;;
  nut_nguon) adb shell input keyevent --longpress KEYCODE_POWER; sleep 3; chup b9_nut_nguon; cham_chu 'Khởi động lại|Restart' 15;;
  tat_ngang) adb shell dumpsys usagestats flush; adb reboot;; esac; }

adb uninstall $GOI; adb install -r -g app-thu.apk; doi_web moi; chrome_gia "--remote-allow-origins=*"; adb logcat -G 8M; adb logcat -c; nghe; noi_lai_web
kiem "mở được" mo_moi; vao; web 'gieo(90)'; sleep 3; mo_moi; sleep 5
for l in 1 2 3; do
  sang /kehoach; sleep 5; echo "  lần $l trước khi chạm: $(web '[location.href, dau(), dai()]')"
  adb shell am start -W -a android.intent.action.VIEW -d "https://tuquyduong.com/kehoach?thu=$l" -n $GOI/.LauncherActivity; sleep 12
  kiem "lần $l chạm lời nhắc lúc App đang mở: vào đúng màn" cho_toi 60 la "location.pathname" '"/kehoach"'
  kiem "lần $l: việc mới sang máy" noi_duoc $((70 + l * 3)); echo "  nối: $(cat "$TAM/noi") · $(web '[location.href, dau(), dai(), document.visibilityState]') · số trang: $(curl -s http://127.0.0.1:9222/json | jq -c '[.[]|select(.type=="page")|.url]')"; chup "b9_cham_$l"
done
adb logcat -d > "$KQ/b9_logcat_cham.txt"
for cach in dung_cach nut_nguon tat_ngang; do
  echo "== khởi động lại kiểu $cach"
  kiem "$cach: mở lại App" mo_moi; cho_toi 60 la 'dau()' '"1"'; n=$(so_lan_bao); kiem "$cach: đặt việc" sang_may 6; dong_app; so_may "${cach}_truoc"
  B1=$(boot_id); kill "$NGHE"; NGHE=; khoi_dong_lai $cach; sleep 20; timeout 240 adb wait-for-device
  kiem "$cach: máy lên lại" cho_toi 240 da_len; kiem "$cach: khởi động lại thật" [ "$(boot_id)" != "$B1" ]; adb logcat -G 8M; nghe; sleep 15
  so_may "${cach}_sau"; bao_viec "$n" 800 "$cach"; so_may "${cach}_bao_xong"; adb logcat -d > "$KQ/b9_logcat_$cach.txt"
  adb shell input keyevent KEYCODE_WAKEUP; adb shell wm dismiss-keyguard; noi_lai_web
done
kill "$NGHE"; adb forward --remove tcp:9222; ket
