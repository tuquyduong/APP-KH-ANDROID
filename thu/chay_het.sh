#!/usr/bin/env bash
# Chạy TẤT CẢ bài thử trên máy ảo từ Bước 0. Đỏ bước nào cũng chạy nốt để thấy đủ, cuối cùng trả lỗi.
set -uo pipefail
cd "$(dirname "$0")/.."; KQ="${1:?thieu thu muc ket qua}"; mkdir -p "$KQ"; . thu/chung.sh
{
  echo "Android $(adb shell getprop ro.build.version.release | tr -d '\r') · API $(adb shell getprop ro.build.version.sdk | tr -d '\r')"
  echo "Chrome $(adb shell dumpsys package com.android.chrome | grep -m1 versionName | tr -d '\r ')"
  adb shell pm disable-user --user 0 com.android.vending  # Google Play tự cập nhật giữa chừng sẽ giết Chrome (đã gặp ở lượt 15e9843)
  dat_chrome
  LOI=0
  for b in thu/buoc_*.sh; do echo "== $b"; bash "$b" "$KQ" || LOI=1; done
  echo "TỔNG: $([ $LOI -eq 0 ] && echo ĐẠT || echo 'CÓ BÀI HỎNG')"
  echo $LOI > "$KQ/ma_thoat.txt"
} 2>&1 | tee "$KQ/may_ao.txt"
exit "$(cat "$KQ/ma_thoat.txt")"
