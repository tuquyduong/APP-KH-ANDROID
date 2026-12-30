#!/usr/bin/env bash
# NHÁNH DÒ: lặp cảnh cuối bài Bước 4 "phần riêng bị máy tắt, mở lại App, khách chạm Nối lại" (đỏ 1 lần ở c231594, Chromium 162). Không sửa mã App.
set -uo pipefail
cd "$(dirname "$0")/.."; KQ="${1:?}"; . thu/chung.sh; TEN=BUOC_7
. thu/gia.sh; . thu/nhac.sh
VONG=${VONG:-40}
goi_ham() { dat_lenh "$1"; cho_toi 60 co ".su==\"goi\" and .ca==\"$1\""; }
cua_nhanh() { local t; t=$(dem '.su=="co_cua"'); "$@" || echo "    lệnh hỏng: $*"; cho_toi 30 hon '.su=="co_cua"' "$t"; }
cua_log() { adb shell "logcat -d -v time -T '$LUC'" | tr -d '\r' > "$KQ/tam_log.txt"; grep -E 'TQD_|cr_PostMessage|cr_CustomTab|cr_Trusted|ChildProcessDisconnected|am_kill|has died|Force stopp|Killing|Start proc|START u0|freez|GPU process|Displayed|ANR' "$KQ/tam_log.txt" | grep -vE 'gms|gsf|bugle' | cut -c1-230; }
man() { adb shell dumpsys activity activities | grep -E '^ *\* (Task|Hist)|topResumed|ActivityRecord\{' | grep -E "tuquyduong|$TD" | sort -u | cut -c1-200; }
echo "  SDK $(adb shell getprop ro.build.version.sdk | tr -d '\r') · $TD $(adb shell dumpsys package $TD | grep -m1 versionName | tr -d '\r ')"
adb uninstall $GOI; adb install app-thu.apk; chrome_gia; adb logcat -G 16M; adb logcat -c
kiem "mở lần đầu: có cửa (đối chứng)" cua_moi mo_app
for v in $(seq 1 "$VONG"); do
  LUC=$(adb shell date '+%m-%d\ %H:%M:%S.000' | tr -d '\r\\')
  cua_nhanh cai_roi_mo app-thu.apk >/dev/null 2>&1 || { hong "vòng $v: mở mới mà không có cửa"; cua_log | tail -40 | sed 's/^/      /'; cp "$KQ/tam_log.txt" "$KQ/do_$v.txt"; continue; }
  ve_nha; P1=$(pid $GOI); T1=$(pid $TD); adb shell am kill $GOI; sleep 5; P2=$(pid $GOI); mo_app >/dev/null 2>&1; sleep 5
  goi_ham "goi.v$v.moCaiDatApp.thong_bao"; sleep 4; P3=$(pid $GOI)
  if cua_nhanh cham_chu 'Nối lại máy'; then dat "vòng $v: có cửa · phần riêng $P1 → ${P2:-tắt} → $P3 · trình duyệt $T1 → $(pid $TD)"; [ "$v" -le 2 ] && cua_log | grep TQD_ | sed 's/^/      /'; continue; fi
  hong "vòng $v: chạm Nối lại mà KHÔNG có cửa · phần riêng $P1 → ${P2:-tắt} → $P3 → $(pid $GOI) · trình duyệt $T1 → $(pid $TD)"; chup "do_$v"
  man | sed 's/^/      /'; cua_log | tail -80 | sed 's/^/      /'; cp "$KQ/tam_log.txt" "$KQ/do_$v.txt"; tail -4 "$KET" | cut -c1-200 | sed 's/^/      /'
  if cua_nhanh cham_chu 'Nối lại máy'; then echo "    chạm lần hai: ĐƯỢC"; elif cua_nhanh cham_chu 'Nối lại máy'; then echo "    chạm lần ba: ĐƯỢC"; else echo "    chạm ba lần vẫn không"; fi
  adb shell "logcat -d -v time -T '$LUC'" > "$KQ/do_${v}_sau.txt"; grep TQD_ "$KQ/do_${v}_sau.txt" | sed 's/^/      /'
done
rm -f "$KQ/tam_log.txt"; ket
