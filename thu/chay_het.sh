#!/usr/bin/env bash
# Chạy TẤT CẢ bài thử trên máy ảo từ Bước 0. Đỏ bước nào cũng chạy nốt để thấy đủ, cuối cùng trả lỗi.
set -uo pipefail
cd "$(dirname "$0")/.."; KQ="${1:?thieu thu muc ket qua}"; mkdir -p "$KQ"
{
  echo "Android $(adb shell getprop ro.build.version.release | tr -d '\r') · API $(adb shell getprop ro.build.version.sdk | tr -d '\r')"
  echo "Chrome $(adb shell dumpsys package com.android.chrome | grep -m1 versionName | tr -d '\r ')"
  # Gói thử ký bằng khoá debug nên Chrome không nhận là chủ trang. CHỈ trên máy ảo: bỏ màn chào và coi trang này là của App.
  adb shell "echo '_ --disable-fre --no-default-browser-check --no-first-run --disable-digital-asset-link-verification-for-url=\"https://tuquyduong.com\"' > /data/local/tmp/chrome-command-line"
  adb shell am set-debug-app --persistent com.android.chrome
  adb shell cmd locale set-app-locales com.android.chrome --locales vi-VN || true
  adb shell pm grant com.android.chrome android.permission.POST_NOTIFICATIONS
  adb shell am force-stop com.android.chrome
  LOI=0
  for b in thu/buoc_*.sh; do echo "== $b"; bash "$b" "$KQ" || LOI=1; done
  echo "TỔNG: $([ $LOI -eq 0 ] && echo ĐẠT || echo 'CÓ BÀI HỎNG')"
  echo $LOI > "$KQ/ma_thoat.txt"
} 2>&1 | tee "$KQ/may_ao.txt"
exit "$(cat "$KQ/ma_thoat.txt")"
