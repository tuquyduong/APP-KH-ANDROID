#!/usr/bin/env bash
# Canh luật: bản chép luật còn nguyên + bước đang làm có đủ hồ sơ. Tham số: tên nhánh.
set -uo pipefail
cd "$(dirname "$0")/.."; . thu/chung.sh; TEN=LUAT; KQ=/tmp
H="viec/$(basename "${1:?thieu ten nhanh}")"
kiem "LUAT_XAY_APP.md, KHUON_LOI.md đúng bản gốc" bash -c "grep -v '^#' ci/luat_goc.txt | sha256sum -c --status"
kiem "CLAUDE.md nạp cả hai" bash -c "grep -q '^@LUAT_XAY_APP.md' CLAUDE.md && grep -q '^@KHUON_LOI.md' CLAUDE.md"
for m in 'Mục tiêu' 'Phạm vi' 'Cấm' 'Nghiệm thu'; do kiem "phiếu có mục $m" grep -q "^## $m" "$H/phieu.md"; done
kiem "trạng thái có mục Ảnh hưởng" grep -q '^## Ảnh hưởng' "$H/trang_thai.md"
kiem "trạng thái có mục Chưa kiểm" grep -q '^## Chưa kiểm' "$H/trang_thai.md"
kiem "bằng chứng đỏ có dòng SỐ CA" grep -q '^SỐ CA ' "$H/bang_chung_do.txt"
ket
