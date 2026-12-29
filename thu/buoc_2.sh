#!/usr/bin/env bash
# Bước 2 — phần riêng hiểu đúng hợp đồng cầu nối, tin rác không làm hỏng gì.
set -uo pipefail
cd "$(dirname "$0")/.."; KQ="${1:?}"; . thu/chung.sh; TEN=BUOC_2
. thu/gia.sh
# hop <ca> '<điều kiện jq trên bản báo của ca>'
hop() { [ "$(jq -s "map(select(.su==\"hop_dong\" and .ca==\"$1\")) | last | $2" "$KET")" = true ]; }
hoi() { dat_lenh "$1"; cho_toi 60 co ".su==\"hop_dong\" and .ca==\"$1\""; }
tra() { echo "([.tra[]|select(.so==$1)])"; }          # mọi trả lời cho lời gọi số này
BAN=$(grep -oP 'versionName "\K[^"]+' app/build.gradle)

cho_toi 20 curl -skf "https://localhost:$CONG/" >/dev/null
adb install -r -g app-thu.apk; chrome_gia; adb shell am force-stop $GOI; adb logcat -c
mo_app; kiem "web nhận được cửa" cho_toi 90 co '.su=="co_cua"'
kiem "trang giả chạy hết bài hợp đồng" hoi hop_dong; chup b2_hop_dong
C="$(tra 101)[0]"
kiem "thongTinKhung: số cầu nối 1, máy android, bản $BAN" hop hop_dong "$C.ket | .cau_noi==1 and .he==\"android\" and .phien_ban_app==\"$BAN\""
kiem "thongTinKhung: kể tên đúng các hàm đang có" hop hop_dong "$C.ket.ham == [\"dongBoNhacMay\",\"luuTiengNhac\",\"moCaiDatApp\",\"quyenNhacMay\",\"thongTinKhung\",\"xoaTiengNhac\"]"
kiem "không gửi du_lieu cũng được" hop hop_dong "$(tra 104)[0].ket.cau_noi==1"
kiem "hàm lạ: KHONG_CO_PLUGIN" hop hop_dong "$(tra 102)[0] | .loi==\"KHONG_CO_PLUGIN\" and (has(\"ket\")|not)"
kiem "du_lieu sai: LOI" hop hop_dong "$(tra 103)[0].loi==\"LOI\""
kiem "mỗi lời gọi đúng dạng được trả đúng MỘT lần" hop hop_dong "[101,102,103,104,301,302] as \$d | [.tra[].so] as \$t | all(\$d[]; . as \$x | [\$t[]|select(.==\$x)]|length==1)"
kiem "tin rác không được trả lời" hop hop_dong '[.tra[].so] - [101,102,103,104,208,301,302] == []'
kiem "tin dài đúng 100.000 chữ vẫn nhận" hop hop_dong "$(tra 301)[0].ket.cau_noi==1"
kiem "sau đống tin rác vẫn trả lời bình thường" hop hop_dong "$(tra 302)[0].ket.cau_noi==1"
adb logcat -d > "$KQ/b2_logcat.txt"
kiem "App không chết, không treo lần nào" khong_chet "$KQ/b2_logcat.txt"
kiem "nhật ký máy không có nội dung tin" bash -c "[ -s '$KQ/b2_logcat.txt' ] && ! grep -E 'TQD_|AndroidRuntime' '$KQ/b2_logcat.txt' | grep -E 'thongTinKhung|hamKhongCo|xxxx'"

if ! hop hop_dong "$C.ket.cau_noi==1"; then echo "  DỪNG SỚM: máy không trả lời thì các bản đột biến không nói lên điều gì, chưa chạy"; ket; exit 1; fi
# db <gói> <ca> : cài bản App khác rồi chạy lại bài hợp đồng
db() { local t; t=$(dem '.su=="co_cua"'); cai_roi_mo "$1"; cho_toi 60 hon '.su=="co_cua"' "$t"; hoi "$2"; }
kiem "bản rút gọn mã như phát hành cũng trả lời" db app-rut-gon.apk hop_dong_rg
kiem "bản rút gọn mã: đúng số cầu nối" hop hop_dong_rg "$C.ket.cau_noi==1"
db app-db-do_dai.apk hop_dong_dai
kiem "ĐỘT BIẾN bỏ chặn độ dài: tin quá dài được trả, bài thử bắt được" hop hop_dong_dai "$(tra 207)|length>0"
db app-db-dau_tqd.apk hop_dong_tqd
kiem "ĐỘT BIẾN bỏ kiểm số hiệu: tin sai số hiệu được trả, bài thử bắt được" hop hop_dong_tqd "$(tra 202)|length>0"
adb install -r -g app-thu.apk
ket
