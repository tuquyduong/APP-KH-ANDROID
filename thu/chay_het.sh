#!/usr/bin/env bash
# Chạy TẤT CẢ bài thử trên máy ảo từ Bước 0. Đỏ bước nào cũng chạy nốt để thấy đủ, cuối cùng trả lỗi.
set -uo pipefail
cd "$(dirname "$0")/.."; KQ="${1:?thieu thu muc ket qua}"; mkdir -p "$KQ"; . thu/chung.sh
if git log -1 --format=%s | grep -qF '[do]'; then bash thu/do_may.sh 2>&1 | tee "$KQ/do_may.txt"; exit 1; fi  # dò máy, luôn đỏ, không tính đạt
may_san_sang() { adb wait-for-device && [ "$(adb shell getprop sys.boot_completed | tr -d '\r')" = 1 ] && adb shell settings put global window_animation_scale 0 && adb shell pm path com.android.chrome; }
{
  cho_toi 240 may_san_sang
  # Máy ảo Android 8, 10 ở lần bật ĐẦU TIÊN không phát tiếng thông báo của App nào (lượt 891f43c, 37dd5fc, 9a8aba7); khởi động lại một lần là phát. Điện thoại của khách thì đã bật lại nhiều lần
  if [ "$(adb shell getprop ro.build.version.sdk | tr -d '\r')" -lt 30 ]; then adb reboot; sleep 20; cho_toi 240 may_san_sang; fi
  adb shell settings put global hide_error_dialogs 1  # hộp "Pixel Launcher isn't responding" của máy ảo che mất App (lượt 38af854); App mình treo thì khong_chet bắt
  sleep 20; adb shell am force-stop com.google.android.apps.nexuslauncher  # hộp đã hiện từ lúc khởi động thì tắt luôn (lượt 58e9071)
  [ "$TD" = com.android.chrome ] || bash thu/chromium_moi.sh "$KQ" || { echo "KHÔNG CÀI ĐƯỢC TRÌNH DUYỆT MỚI"; echo 1 > "$KQ/ma_thoat.txt"; exit 1; }; may_san_sang >/dev/null || echo "máy ảo chưa sẵn sàng"
  for k in transition_animation_scale animator_duration_scale; do adb shell settings put global $k 0; done
  echo "Android $(adb shell getprop ro.build.version.release | tr -d '\r') · API $(adb shell getprop ro.build.version.sdk | tr -d '\r')"
  echo "Chrome $(adb shell dumpsys package $TD | grep -m1 versionName | tr -d '\r ')"
  adb shell pm disable-user --user 0 com.android.vending  # Google Play tự cập nhật giữa chừng sẽ giết Chrome (đã gặp ở lượt 15e9843)
  dat_chrome
  for l in 1 2 3; do cho_toi 60 co_mang && break; echo "máy ảo chưa có mạng, bật lại lần $l"; adb shell cmd connectivity airplane-mode enable; sleep 5; adb shell cmd connectivity airplane-mode disable; done
  co_mang >/dev/null 2>&1 || { echo "MÁY ẢO KHÔNG CÓ MẠNG: chưa thử được gì, không phải lỗi App"; echo 1 > "$KQ/ma_thoat.txt"; exit 1; }
  LOI=0
  CHI=$(git log -1 --format=%s | grep -oP '\[chi \K\d+'); [ -z "$CHI" ] || { LOI=1; echo "CHỈ CHẠY BƯỚC $CHI để lấy bằng chứng đỏ, KHÔNG tính là đạt"; }
  for b in thu/buoc_${CHI:-${BUOC:-*}}.sh; do echo "== $b"; bash "$b" "$KQ" || LOI=1; done
  echo "TỔNG: $([ $LOI -eq 0 ] && echo ĐẠT || echo 'CÓ BÀI HỎNG')"
  echo $LOI > "$KQ/ma_thoat.txt"
} 2>&1 | tee "$KQ/may_ao.txt"
exit "$(cat "$KQ/ma_thoat.txt")"
