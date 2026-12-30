#!/usr/bin/env bash
# Bước 4 — quyền: hỏi đúng lúc khách bấm, từ chối thì App không vỡ và có đường bật lại, giờ chính xác là tuỳ chọn.
set -uo pipefail
cd "$(dirname "$0")/.."; KQ="${1:?}"; . thu/chung.sh; TEN=BUOC_4
. thu/gia.sh; . thu/nhac.sh
goi_ham() { dat_lenh "$1"; cho_toi 60 co ".su==\"goi\" and .ca==\"$1\""; }
tra_goi() { [ "$(jq -s "map(select(.su==\"goi\" and .ca==\"$1\")) | last | $2" "$KET")" = true ]; }
hoi() { goi_ham "$1" && tra_goi "$1" "$2"; }
tren_cung() { adb shell dumpsys activity activities | grep -E 'topResumedActivity|mResumedActivity' | grep -q "$1"; }
cai_moi() { adb uninstall $GOI; adb install app-thu.apk; chrome_gia; cua_moi mo_app; }   # KHÔNG có -g: như khách vừa cài

# Chrome 124 hiện hộp hỏi riêng của trang; trình duyệt mới hiện hộp hỏi của App (đo cả trên trang thật, lượt 9579d43). Ghi cứng theo trình duyệt, không đoán theo màn: trình duyệt mới mà hiện nhầm hộp là đỏ.
HOP_CUA=app; [ "$TD" = com.android.chrome ] && HOP_CUA=trang
adb logcat -c; nghe
kiem "máy mới cài: web nhận được cửa" cai_moi
kiem "chưa hỏi quyền: máy nói chưa được phép" hoi goi.moi.quyenNhacMay '.tra.ket.quyen=="chua_cho"'
if ! tra_goi goi.moi.quyenNhacMay '.tra.ket.quyen=="chua_cho"'; then echo "  DỪNG SỚM: chưa có hàm hỏi quyền thì các ca sau chắc chắn hỏng, chưa chạy"; kill "$NGHE"; ket; exit 1; fi
kiem "Android 14 trở lên: chưa có giờ chính xác" tra_goi goi.moi.quyenNhacMay '.tra.ket.dung_gio==false and .tra.ket.bi_han_che==false'
kiem "mở App KHÔNG tự hỏi quyền" tren_cung "$TD"
goi_nhac nhac.chua_phep.51x240
kiem "chưa được phép: gửi nhắc trả TU_CHOI" tra_loi nhac.chua_phep.51x240 '.tra.loi=="TU_CHOI"'
kiem "chưa được phép: nhắc vẫn được giữ" so_co 'Viec thu 51\.'
kiem "khách bấm nút trên trang" cham_chu 'Xin quyền'
if [ $HOP_CUA = app ]; then
  kiem "hộp hỏi quyền là của App" cho_toi 20 tren_cung 'ermission'; sleep 2; chup b4_hop_hoi
  kiem "khách đồng ý" cham_chu 'Cho phép|Allow'
  kiem "web nhận kết quả đồng ý" cho_toi 20 co '.su=="xin_quyen" and .web=="granted"'
else
  kiem "Chrome cũ: khách đồng ý ở hộp hỏi của trang" cham_chu 'Cho phép'; chup b4_hop_hoi
  kiem "Chrome cũ: web nhận kết quả đồng ý" cho_toi 20 co '.su=="xin_quyen" and .web=="granted"'
  kiem "Chrome cũ: máy vẫn nói chưa được phép, web phải hỏi lại máy mới biết" hoi goi.chrome_cu.quyenNhacMay '.tra.ket.quyen=="chua_cho" and .web=="granted"'
  kiem "Chrome cũ: đi đường Cài đặt" hoi goi.chrome_cu_mo.moCaiDatApp.thong_bao '.tra.ket.da_mo'; cho_toi 20 tren_cung settings
  adb shell pm grant $GOI android.permission.POST_NOTIFICATIONS; mo_app; sleep 3
fi
kiem "máy nói đã được phép" hoi goi.da_phep.quyenNhacMay '.tra.ket.quyen=="cho_phep"'
bao_kip 51 240 "nhắc đặt lúc chưa có quyền"; kiem "nhắc đặt lúc chưa có quyền: hiện thật" dang_hien 51

kiem "mở trang giờ chính xác trong Cài đặt" hoi goi.mo_gio.moCaiDatApp.dung_gio '.tra.ket.da_mo'
kiem "đúng trang Báo thức và lời nhắc" cho_toi 20 tren_cung 'settings'; sleep 3; chup b4_cai_dat_gio; mo_app; sleep 3
dat_duoc nhac.xa.52x3000 1; echo "  chưa có giờ chính xác: $(hen)"
adb shell appops set $GOI SCHEDULE_EXACT_ALARM allow; sleep 5; h=$(hen); echo "  vừa bật giờ chính xác: $h"
dung_gio_hen() { adb shell dumpsys alarm | grep -A8 "Alarm{.* $GOI}" | grep -q 'window=0'; }
kiem "khách vừa bật giờ chính xác: máy hẹn lại đúng giờ, không phải mở App" dung_gio_hen
kiem "máy nói đã có giờ chính xác" hoi goi.co_gio.quyenNhacMay '.tra.ket.dung_gio==true'
dat_duoc nhac.dung_gio.53x150 1; ve_nha
adb shell dumpsys battery unplug; adb shell input keyevent KEYCODE_SLEEP; adb shell dumpsys deviceidle force-idle deep
kiem "có giờ chính xác, máy ngủ sâu: có báo" cho_toi 240 da_bao 53
rat_dung() { local t; t=$(tre 53) && [ "$t" -ge 0 ] && [ "$t" -le 10000 ]; }
kiem "có giờ chính xác, máy ngủ sâu: trễ dưới 10 giây" rat_dung; echo "  ĐỘ TRỄ khi có giờ chính xác: $(tre 53) ms"
adb shell dumpsys deviceidle unforce; adb shell dumpsys battery reset; adb shell input keyevent KEYCODE_WAKEUP; adb shell wm dismiss-keyguard
mo_app; sleep 3; dat_duoc nhac.tat_gio.54x100 1; adb shell appops set $GOI SCHEDULE_EXACT_ALARM deny; sleep 3; ve_nha; echo "  vừa tắt giờ chính xác: $(hen)"
con_mot_hen() { so_hen 1 && ! dung_gio_hen; }
kiem "khách tắt giờ chính xác: mất lần hẹn đúng giờ, còn lưới đỡ" con_mot_hen
bao_kip 54 100 "khách tắt giờ chính xác"

cua_moi cai_roi_mo app-thu.apk
adb shell appops set $GOI RUN_ANY_IN_BACKGROUND ignore
kiem "khách hạn chế App chạy nền: máy nói rõ" hoi goi.han_che.quyenNhacMay '.tra.ket.bi_han_che==true'; adb shell appops set $GOI RUN_ANY_IN_BACKGROUND allow

kiem "cài lại từ đầu: web nhận được cửa" cai_moi
cham_chu 'Xin quyền'; sleep 3
kiem "khách từ chối" cham_chu 'Không cho phép|Don.t allow|Chặn'
kiem "web nhận kết quả từ chối" cho_toi 20 co '.su=="xin_quyen" and .web!="granted"'
kiem "từ chối: máy nói chưa được phép" hoi goi.tu_choi.quyenNhacMay '.tra.ket.quyen=="chua_cho"'
kiem "từ chối: mở trang thông báo của App trong Cài đặt" hoi goi.mo_tb.moCaiDatApp.thong_bao '.tra.ket.da_mo'
kiem "đúng trang Cài đặt" cho_toi 20 tren_cung 'settings'; sleep 3; chup b4_cai_dat_tb
adb shell pm grant $GOI android.permission.POST_NOTIFICATIONS; mo_app; sleep 3
kiem "bật lại trong Cài đặt: máy nói được phép" hoi goi.bat_lai.quyenNhacMay '.tra.ket.quyen=="cho_phep"'
kiem "bật lại rồi thì nhận nhắc" dat_duoc nhac.bat_lai.55x20 1; bao_kip 55 20 "bật lại quyền"
kiem "mục lạ: LOI" hoi goi.la.moCaiDatApp.linh_tinh '.tra.loi=="LOI"'
adb logcat -d > "$KQ/b4_logcat.txt"
kiem "App không chết, không treo lần nào" khong_chet "$KQ/b4_logcat.txt"

# Android tắt phần riêng trong khi trang còn mở (khách tắt giờ chính xác là vậy), rồi web nhờ mở Cài đặt: ghi kết quả THẬT, hợp đồng 3.2 dặn web phải tự xem trang còn hiện không.
cua_moi cai_roi_mo app-thu.apk; ve_nha; adb shell am kill $GOI; sleep 5; mo_app; sleep 5
goi_ham goi.sau_chet.moCaiDatApp.thong_bao; sleep 4; echo "  phần riêng vừa bị tắt, nhờ mở Cài đặt: trả lời $(jq -sc 'map(select(.su=="goi" and .ca=="goi.sau_chet.moCaiDatApp.thong_bao"))|last|.tra' "$KET"), màn đang hiện: $(man_dang_mo | grep -oE '[a-z.]+/[A-Za-z.$]+' | head -1)"
kiem "phần riêng vừa bị tắt: máy trả lời THẬT là không mở được Cài đặt" tra_goi goi.sau_chet.moCaiDatApp.thong_bao '.tra.ket.da_mo==false'
kiem "đúng là Cài đặt không mở (đối chứng)" tren_cung "$TD"
kiem "khách chạm Nối lại rồi thì mở được" cua_moi cham_chu 'Nối lại máy'; kiem "nối lại rồi: mở được Cài đặt" hoi goi.noi_lai.moCaiDatApp.thong_bao '.tra.ket.da_mo==true'; kiem "nối lại rồi: đúng trang Cài đặt" cho_toi 20 tren_cung 'settings'
adb shell input keyevent KEYCODE_HOME

# Lặp cảnh trên: Chromium mới có lúc nhận lời xin cửa mà không mở (28/120 vòng ở lượt f96468d), một vòng thì xanh do may. Hỏng vòng nào giữ nhật ký máy của vòng đó rồi dừng.
# lap_noi_lai <gói> <số vòng>: VONG_HONG = 0 là vòng nào chạm cũng có cửa
lap_noi_lai() {
  local v luc t ten=${1%.apk}; VONG_HONG=0
  for v in $(seq 1 "$2"); do
    luc=$(adb shell date '+%m-%d\ %H:%M:%S.000' | tr -d '\r\\')
    if cua_moi cai_roi_mo "$1" >/dev/null 2>&1; then
      ve_nha; adb shell am kill $GOI; sleep 5; mo_app >/dev/null; sleep 5; goi_ham "goi.lap_$ten$v.moCaiDatApp.thong_bao"; sleep 4
      tren_cung settings && { adb shell input keyevent KEYCODE_BACK; sleep 3; }  # có lúc máy cho mở Cài đặt, che mất nút (lượt b6d23fd)
      t=$(dem '.su=="co_cua"'); cham_chu 'Nối lại máy' && cho_toi 30 hon '.su=="co_cua"' "$t" && continue
    fi
    VONG_HONG=$v; chup "b4_lap_${ten}_$v"; adb shell "logcat -d -v time -T '$luc'" > "$KQ/b4_lap_${ten}_$v.txt"; grep TQD_CUA "$KQ/b4_lap_${ten}_$v.txt" | sed 's/^/    /'; return
  done
}
lap_noi_lai app-thu.apk 10; kiem "chạm Nối lại 10 vòng, vòng nào cũng có cửa (hỏng ở vòng: $VONG_HONG)" [ "$VONG_HONG" -eq 0 ]
# Giả đúng cảnh đó, không trông vào may rủi: gói "nuot" coi lần xin đầu của mỗi trang như bị trình duyệt bỏ quên (nhận lời mà không mở).
xin_thua() { adb logcat -d -s TQD_CUA:V | awk '/cua mo/{m=1} /xin cua/&&m{n++} END{exit !n}'; }   # cửa mở rồi mà còn xin nữa
khong_xin_thua() { [ "$(adb logcat -d -s TQD_CUA:V | grep -c 'cua mo')" -gt 0 ] && ! xin_thua; }
adb logcat -c; cua_moi cai_roi_mo app-thu.apk; sleep 8; kiem "cửa mở rồi thì App không xin nữa" khong_xin_thua
adb logcat -c; cua_moi cai_roi_mo app-db-xin_thua.apk; sleep 8; kiem "ĐỘT BIẾN cửa mở rồi vẫn xin: bài thử bắt được" xin_thua
kiem "trình duyệt bỏ quên lần xin đầu: App tự xin lại, có cửa" cua_moi cai_roi_mo app-db-nuot.apk
t=$(dem '.su=="co_cua"'); dat_lenh tai_lai; kiem "tải lại trang cũng vậy" cho_toi 40 hon '.su=="co_cua"' "$t"
so_cua=$(dem '.su=="co_cua"'); m=$(dem '.su=="mo"'); adb logcat -c; cai_roi_mo app-db-nuot_khong_doi.apk; kiem "ĐỘT BIẾN không đợi cửa mở: trang có mở (đối chứng)" cho_toi 60 hon '.su=="mo"' "$m"
sleep 20; adb logcat -d -s TQD_CUA:V > "$KQ/b4_nuot.txt"; khong_cua() {  # đừng đặt tên biến là t: kiem có biến t riêng, che mất (đỏ oan ở bd6be43)
  [ "$(dem '.su=="co_cua"')" -eq "$so_cua" ] && grep -q 'xin cua: true' "$KQ/b4_nuot.txt" && ! grep -q 'cua mo' "$KQ/b4_nuot.txt"; }
kiem "ĐỘT BIẾN không đợi cửa mở: Chrome nhận lời mà web KHÔNG có cửa, bài thử bắt được" khong_cua
adb shell input keyevent KEYCODE_HOME

# Trang THẬT (có khoá bảo mật thật, không thanh địa chỉ): hộp hỏi phải là của App.
adb shell am force-stop $GOI; adb uninstall $GOI; adb install app-thu.apk; dat_chrome --remote-allow-origins=*; mo_app; sleep 45
adb forward tcp:9222 localabstract:chrome_devtools_remote; node --version; timeout 30 node --experimental-websocket thu/xin_quyen_that.js; sleep 4; chup b4_that_hop_hoi
if [ $HOP_CUA = app ]; then kiem "trang thật: hộp hỏi quyền là của App" tren_cung 'ermission'; else kiem "trang thật, Chrome cũ: hộp hỏi là của trang" cham_chu 'Cho phép'; fi
adb forward --remove tcp:9222; adb shell input keyevent KEYCODE_BACK; chrome_gia

cua_moi cai_roi_mo app-db-bo_luoi.apk; adb shell appops set $GOI SCHEDULE_EXACT_ALARM allow; sleep 3; dat_duoc nhac.db_luoi.56x3000 1
adb shell appops set $GOI SCHEDULE_EXACT_ALARM deny; sleep 3
kiem "ĐỘT BIẾN bỏ lưới đỡ: tắt giờ chính xác là mất hẹn, bài thử bắt được" so_hen 0
adb install -r -g app-thu.apk; kill "$NGHE"
ket
