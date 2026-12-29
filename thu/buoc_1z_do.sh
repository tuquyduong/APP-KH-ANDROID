#!/usr/bin/env bash
# ĐO THỬ (gỡ sau khi chọn đường): cả hai bị tắt thì gọi phần riêng dậy bằng đường nào.
set -uo pipefail
cd "$(dirname "$0")/.."; KQ="${1:?}"; . thu/chung.sh; TEN=DO
. thu/gia.sh
xem_ngan() { adb shell dumpsys activity activities | grep -E '^ *\* (Task|Hist)' | grep -iE 'tuquyduong|chrome' | cut -c1-200; }
xem_noi() { adb shell dumpsys activity services $1 | grep -E 'ServiceRecord|ConnectionRecord' | cut -c1-200; }
tat_ca_hai() { ve_nha; adb shell am kill com.android.chrome; adb shell am kill $GOI; sleep 4; echo "  sau khi tắt: Chrome=[$(pid com.android.chrome)] riêng=[$(pid $GOI)]"; }
cho_toi 20 curl -skf "https://localhost:$CONG/"
for d in B:1410 A:1210 C:1010; do
  n=${d%%:*}; y=${d##*:}; echo "== đường $n"
  chrome_gia; adb shell am force-stop $GOI; adb logcat -c; : > "$KET"
  mo_app >/dev/null; cho_toi 60 co '.su=="xong" and .ca=="mo_trang" and .du' && echo "  mở đầu có cửa"
  tat_ca_hai; mo_app >/dev/null; cho_toi 40 co '.su=="xong" and .ca=="mo_trang" and .du==false' && echo "  dựng lại trang, không cửa"
  chup do_${n}_truoc; : > "$KET"
  adb shell input tap 540 $y; sleep 15; echo "  nút: $(jq -r 'select(.su=="cham").nut' "$KET") · riêng=[$(pid $GOI)]"
  dat_lenh "sau_$n"; kiem "đường $n: có cửa lại" cho_toi 60 co ".su==\"xong\" and .ca==\"sau_$n\" and .du"
  chup do_${n}_sau; xem_ngan; dat_lenh tai_lai; sleep 5; dat_lenh "lai_$n"; kiem "đường $n: tải lại vẫn có cửa" cho_toi 60 co ".su==\"xong\" and .ca==\"lai_$n\" and .du"
  tat_ca_hai; mo_app >/dev/null; sleep 5; adb shell input tap 540 $y; sleep 10
  dat_lenh "lan2_$n"; kiem "đường $n: lần hai vẫn có cửa" cho_toi 60 co ".su==\"xong\" and .ca==\"lan2_$n\" and .du"; xem_ngan
  adb logcat -d > "$KQ/do_${n}_logcat.txt"
done
echo "== khách đóng App"
chrome_gia; adb shell am force-stop $GOI; adb logcat -c; : > "$KET"; mo_app >/dev/null
cho_toi 60 co '.su=="xong" and .ca=="mo_trang" and .du'
echo " đang mở:"; xem_noi $GOI; xem_noi com.android.chrome | grep -i -A3 CustomTabsConnection
adb shell input keyevent KEYCODE_BACK; sleep 15; chup do_lui; echo " sau phím Lùi:"; xem_ngan; xem_noi $GOI; xem_noi com.android.chrome | grep -i -A3 CustomTabsConnection
mo_app >/dev/null; sleep 6; dat_lenh sau_lui; kiem "đóng bằng phím Lùi rồi mở lại" cho_toi 60 co '.su=="xong" and .ca=="sau_lui" and .du'
ve_nha; T=$(adb shell dumpsys activity activities | grep -oE 'Task\{[^}]*A=[0-9]+:com.tuquyduong.app' | grep -oE '#[0-9]+' | head -1 | tr -d '#'); echo " task=$T"
adb shell am stack remove "$T"; sleep 15; echo " sau vuốt bỏ:"; xem_ngan; xem_noi $GOI; xem_noi com.android.chrome | grep -i -A3 CustomTabsConnection; echo " riêng=[$(pid $GOI)]"
mo_app >/dev/null; sleep 6; dat_lenh sau_vuot; kiem "vuốt bỏ rồi mở lại" cho_toi 60 co '.su=="xong" and .ca=="sau_vuot" and .du'
adb logcat -d > "$KQ/do_dong_logcat.txt"
echo "== App lạ gọi dịch vụ"
la() { adb logcat -c; adb shell am force-stop com.tuquyduong.thula; adb shell am start -W -n com.tuquyduong.thula/.GoiThu >/dev/null; sleep 6; adb logcat -d | grep -E 'TQD_(LA|THU|CUA)' | cut -c1-160; }
adb install -r app-la.apk; echo " App thật:"; la
adb install -r -g app-db-nguoi_goi.apk; echo " App bỏ phép kiểm:"; la; adb install -r -g app-thu.apk
echo "== trang thật, cả hai bị tắt"
dat_chrome; adb shell am force-stop $GOI; mo_app >/dev/null; sleep 45; chup do_that_truoc
tat_ca_hai; mo_app >/dev/null; sleep 30; chup do_that_sau; adb shell uiautomator dump /sdcard/m.xml >/dev/null; adb shell cat /sdcard/m.xml | grep -o 'com.android.chrome:id/[a-z_]*' | sort -u | tr '\n' ' '; echo " riêng=[$(pid $GOI)]"
ket
