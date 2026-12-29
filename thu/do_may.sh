#!/usr/bin/env bash
# Dò (không phải bài thử): máy ảo đời này có Chrome bản mấy, bản Chromium nào cài được. Chạy bằng commit có "[may] [do]".
set -uo pipefail
cd "$(dirname "$0")/.."; . thu/chung.sh
cho_toi 240 bash -c '[ "$(adb shell getprop sys.boot_completed | tr -d "\r")" = 1 ]'
SDK=$(adb shell getprop ro.build.version.sdk | tr -d '\r'); echo "SDK $SDK · ABI $(adb shell getprop ro.product.cpu.abilist | tr -d '\r')"
echo "Chrome có sẵn: $(adb shell dumpsys package com.android.chrome | grep -m1 versionName | tr -d '\r ')"
AAPT=$(ls "$ANDROID_HOME"/build-tools/*/aapt2 | tail -1); B=https://commondatastorage.googleapis.com/chromium-browser-snapshots
curl -s "https://www.googleapis.com/storage/v1/b/chromium-browser-snapshots/o?delimiter=/&maxResults=1000" | jq -r '.prefixes[]' | grep -i android | tr '\n' ' '; echo
curl -s "https://www.googleapis.com/storage/v1/b/chromium-browser-snapshots/o?delimiter=/&prefix=AndroidDesktop_x64/&maxResults=5" | jq -c '.prefixes'
for n in 1783396 1536000 1460000 1420000 1380000 1340000; do
  so=$(curl -s "https://www.googleapis.com/storage/v1/b/chromium-browser-snapshots/o?delimiter=/&prefix=AndroidDesktop_x64/&startOffset=AndroidDesktop_x64/$n&maxResults=20" | jq -r '.prefixes[0] // empty' | cut -d/ -f2)
  [ -n "$so" ] || { echo "$n: không có"; continue; }
  T=$(mktemp -d); curl -sf -o "$T/c.zip" "$B/AndroidDesktop_x64/$so/chrome-android-desktop.zip" || { echo "$so: không tải được: $(curl -s "https://www.googleapis.com/storage/v1/b/chromium-browser-snapshots/o?prefix=AndroidDesktop_x64/$so/" | jq -rc '[.items[]?.name]')"; continue; }
  unzip -q -o "$T/c.zip" '*.apk' -d "$T/c"
  find "$T/c" -name '*.apk' | while read -r f; do "$AAPT" dump badging "$f" 2>/dev/null | grep -E '^package:|^(minS|s)dkVersion|^native-code' | cut -c1-150 | tr '\n' ' '; echo "$(stat -c %s "$f")"; done | grep org.chromium.chrome | sed "s/^/$so: /"
  f=$(find "$T/c" -name '*.apk' | while read -r f; do [ "$("$AAPT" dump packagename "$f" 2>/dev/null)" = org.chromium.chrome ] && echo "$(stat -c %s "$f") $f"; done | sort -n | tail -1 | cut -d' ' -f2-)
  kq=$(adb install -r -g "$f" 2>&1 | tail -1); echo "$so: cài: $kq"; rm -rf "$T"
  case $kq in Success*) echo "DÙNG ĐƯỢC $so trên SDK $SDK: $(adb shell dumpsys package org.chromium.chrome | grep -m1 versionName | tr -d '\r ')"; break;; esac
done
exit 0
