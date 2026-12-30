#!/usr/bin/env bash
# NHÁNH DÒ: lặp cảnh "phần riêng bị máy tắt, mở lại App, khách chạm Nối lại" trên bản đã sửa H8 và trên ba bản đột biến. Máy nào chạy gì: xem case ở cuối.
set -uo pipefail
cd "$(dirname "$0")/.."; KQ="${1:?}"; . thu/chung.sh; TEN=BUOC_7
. thu/gia.sh; . thu/nhac.sh
goi_ham() { dat_lenh "$1"; cho_toi 60 co ".su==\"goi\" and .ca==\"$1\""; }
cua_nhanh() { local t; t=$(dem '.su=="co_cua"'); "$@" || echo "    lệnh hỏng: $*"; cho_toi 30 hon '.su=="co_cua"' "$t"; }
nhat_ky() { adb shell "logcat -d -v time -T '$1'" | tr -d '\r' > "$KQ/tam_log.txt"; grep -E 'TQD_|cr_PostMessage|cr_CustomTab|No manager|Displayed|START u0|Start proc|ANR' "$KQ/tam_log.txt" | grep -vE 'gms|gsf|bugle' | cut -c1-200; }
gio_may() { adb shell date '+%m-%d\ %H:%M:%S.000' | tr -d '\r\\'; }
hien_log() { nhat_ky "$1" | tail -"${2:-40}" | sed 's/^/      /'; cp "$KQ/tam_log.txt" "$KQ/do_$3.txt"; }
# lap <tên gói thử> <số vòng>
lap() {
  local goi=$1 so=$2 v L M n dat_v=0 hong_v=0 nho=0 sau_ok=0 sau_hong=0 la_ok=0 la_hong=0 loi_mo=0
  echo "== LẶP $goi, $so vòng"
  for v in $(seq 1 "$so"); do
    L=$(gio_may)
    cua_nhanh cai_roi_mo "$goi.apk" >/dev/null 2>&1 || { loi_mo=$((loi_mo+1)); echo "  vòng $v: MỞ MỚI mà không có cửa"; hien_log "$L" 40 "${goi}_${v}_mo"; continue; }
    ve_nha; adb shell am kill $GOI; sleep 5; mo_app >/dev/null 2>&1; sleep 5
    goi_ham "goi.$goi$v.moCaiDatApp.thong_bao"; sleep 4
    M=$(gio_may)
    if cua_nhanh cham_chu 'Nối lại máy'; then
      dat_v=$((dat_v+1)); sleep 3; nhat_ky "$M" > /dev/null; n=$(grep -c 'TQD_CUA.*xin cua: true' "$KQ/tam_log.txt")
      [ "$n" -gt 1 ] && { nho=$((nho+1)); echo "  vòng $v: có cửa, đã xin $n lần"; grep TQD_CUA "$KQ/tam_log.txt" | sed 's/^/      /'; }
    else hong_v=$((hong_v+1)); echo "  vòng $v: chạm Nối lại mà KHÔNG có cửa"; chup "do_${goi}_$v"; hien_log "$M" 40 "${goi}_$v"; continue; fi
    for l in 1 2; do
      M=$(gio_may); if cua_nhanh dat_lenh tai_lai; then sau_ok=$((sau_ok+1)); else sau_hong=$((sau_hong+1)); echo "  vòng $v: tải lại lần $l MẤT CỬA"; hien_log "$M" 15 "${goi}_${v}_tai$l"; fi
    done
    [ $((v % 4)) -eq 0 ] || continue
    M=$(gio_may); local t c; t=$(dem '.su=="la_xong"'); sleep 2; adb shell input tap 540 2100
    cho_toi 60 hon '.su=="la_xong"' "$t" || echo "  vòng $v: không sang được trang lạ"
    c=$(dem '.su=="co_cua"'); adb shell input keyevent KEYCODE_BACK
    if cho_toi 40 hon '.su=="co_cua"' "$c" && cua_nhanh dat_lenh tai_lai; then la_ok=$((la_ok+1)); else la_hong=$((la_hong+1)); echo "  vòng $v: từ trang lạ về MẤT CỬA"; hien_log "$M" 25 "${goi}_${v}_la"; fi
  done
  echo "  KẾT $goi: mở mới hỏng $loi_mo · chạm Nối lại được $dat_v, hỏng $hong_v · nhờ tự xin lại $nho · tải lại được $sau_ok, mất $sau_hong · từ trang lạ về được $la_ok, mất $la_hong"
  HV=$((hong_v + loi_mo)); DV=$dat_v; SH=$sau_hong; LH=$la_hong; NHO=$nho
}
khong() { [ "$1" -eq 0 ]; }; co_so() { [ "$1" -gt 0 ]; }
echo "  SDK $(adb shell getprop ro.build.version.sdk | tr -d '\r') · $TD $(adb shell dumpsys package $TD | grep -m1 versionName | tr -d '\r ') · máy ${LAN:-?}"
adb uninstall $GOI; adb install app-thu.apk; chrome_gia; adb logcat -G 16M; adb logcat -c
kiem "mở lần đầu: có cửa (đối chứng)" cua_moi mo_app
ban_sua() { lap app-thu "$1"; kiem "bản sửa: $1 vòng, không vòng nào mất cửa" khong $HV; kiem "bản sửa: có vòng chạy thật" co_so $DV; kiem "bản sửa: tải lại không mất cửa lần nào" khong $SH; kiem "bản sửa: từ trang lạ về không mất cửa" khong $LH; }
case "${LAN:-a}" in
  e) lap app-db-khong_doi_mo 20; kiem "ĐỘT BIẾN không đợi cửa mở (bản cũ): có vòng hỏng" co_so $HV; lap app-db-xin_thua 12; lap app-db-xin_som 12 ;;
  f) lap app-db-xin_thua 14; lap app-db-xin_som 14 ;;
  *) ban_sua 40 ;;
esac
kiem "trang lạ chưa lần nào nhận được cửa" bash -c "! jq -se 'any(.[]; .su==\"la_nhan\" and .coCua)' '$KET'"
adb logcat -d > "$KQ/b7_logcat.txt"; kiem "App không chết, không treo" khong_chet "$KQ/b7_logcat.txt"
rm -f "$KQ/tam_log.txt"; ket
