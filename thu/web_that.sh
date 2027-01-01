#!/usr/bin/env bash
# Dựng App web THẬT (kho App khách, công khai) ở đúng các commit ghi trong thu/web_that.txt → web-moi/ (main đang chạy thật), web-cu/ (main trước khi có phần Android, để đối chứng). Không địa chỉ POS: mọi lời gọi rơi vào máy chủ giả.
set -euo pipefail
cd "$(dirname "$0")/.."; GOC=$PWD
while read -r ten m; do
  T=$(mktemp -d); git -C "$T" init -q; git -C "$T" fetch -q --depth 1 https://github.com/tuquyduong/APP-KH "$m"; git -C "$T" checkout -q FETCH_HEAD
  (cd "$T" && npm ci --no-audit --no-fund --silent </dev/null && VITE_POS_API= npm run build </dev/null)
  rm -rf "$GOC/web-$ten"; mv "$T/dist" "$GOC/web-$ten"; rm -rf "$T"; echo "App web $ten: $m"
done < thu/web_that.txt
