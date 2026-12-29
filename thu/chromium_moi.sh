#!/usr/bin/env bash
# Cài Chromium mới (bản dựng công khai của Google cho Android máy bàn, vì chỉ bản này có cho máy ảo x86_64) vào máy ảo, làm trình duyệt mặc định và tắt Chrome cũ. CHỈ trên máy ảo.
set -uo pipefail
cd "$(dirname "$0")/.."; KQ="${1:?}"; . thu/chung.sh; T=$(mktemp -d); trap 'rm -rf "$T"' EXIT
B=https://commondatastorage.googleapis.com/chromium-browser-snapshots/AndroidDesktop_x64
so=1783396   # Chromium 162; ghim để hai lượt cùng mã cho cùng kết quả
[ "$(adb shell getprop ro.build.version.sdk | tr -d '\r')" -ge 30 ] || so=1460026   # Android 8, 9: Chromium 138 là đời cuối còn cài được (dò ở lượt d23401c). Android 10 cài được bản 162 nhưng trên máy ảo bộ vẽ của nó sập 25 lần một lượt, màn đen, trang đứng (eeab3e5)
curl -sf -o "$T/c.zip" "$B/$so/chrome-android-desktop.zip" || exit 1
echo "Chromium bản dựng $so"; unzip -l "$T/c.zip" | grep -E '\.(apk|apks|aab)$' > "$KQ/chromium_tep.txt"; unzip -q -o "$T/c.zip" '*.apk' -d "$T/c"
AAPT=$(ls "$ANDROID_HOME"/build-tools/*/aapt2 | tail -1)
find "$T/c" -name '*.apk' | while read -r f; do echo "$("$AAPT" dump packagename "$f" 2>/dev/null) $(stat -c %s "$f") $f"; done | tee -a "$KQ/chromium_tep.txt" > "$T/ds"
f=$(awk -v t="$TD" '$1==t{print $2,$3}' "$T/ds" | sort -n | tail -1 | cut -d' ' -f2-)
[ -n "$f" ] && adb install -r -g "$f" || exit 1
adb shell cmd role add-role-holder android.app.role.BROWSER "$TD"; adb shell pm disable-user --user 0 com.android.chrome
adb shell pm path "$TD" | grep -q package:
