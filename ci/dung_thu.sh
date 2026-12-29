#!/usr/bin/env bash
# Dựng gói THỬ (debug, khoá debug tự sinh) + bài thử tĩnh. Không cần máy ảo.
set -euo pipefail
KQ="${1:?thieu thu muc ket qua}"; mkdir -p "$KQ"
bash thu/tinh.sh | tee "$KQ/tinh.txt"
chmod +x gradlew
./gradlew --no-daemon --console=plain assembleDebug
cp app/build/outputs/apk/debug/app-debug.apk app-thu.apk
ls -l app-thu.apk
