#!/usr/bin/env bash
# Dựng gói THỬ (debug, khoá debug tự sinh) + bài thử tĩnh + App lạ + các bản đột biến. Không cần máy ảo.
set -euo pipefail
KQ="${1:?thieu thu muc ket qua}"; mkdir -p "$KQ"
bash ci/luat.sh "${GITHUB_REF_NAME:-$(git branch --show-current)}" | tee "$KQ/luat.txt"
bash thu/tinh.sh | tee "$KQ/tinh.txt"
chmod +x gradlew
dung() { ./gradlew --no-daemon --console=plain -p "$1" assembleDebug; }
dung .
cp app/build/outputs/apk/debug/app-debug.apk app-thu.apk
dung thu/app_la
cp thu/app_la/build/outputs/apk/debug/app_la-debug.apk app-la.apk
# dot_bien <tên> <tệp> <lệnh sed>: dựng một bản App bị phá đúng một chỗ, để chứng minh bài thử bắt được chỗ đó
dot_bien() {
  local goc; goc=$(cat "$2")
  sed -i "$3" "$2"
  [ "$goc" != "$(cat "$2")" ] || { echo "đột biến $1 không đổi được gì"; exit 1; }
  dung .; cp app/build/outputs/apk/debug/app-debug.apk "app-db-$1.apk"
  printf '%s\n' "$goc" > "$2"
}
. thu/dot_bien.sh
git diff --exit-code --stat -- '*.java' '*/AndroidManifest.xml'  # mã App phải về nguyên như cũ (shortcuts.xml thì lần dựng nào cũng tự sinh)
ls -l ./*.apk
