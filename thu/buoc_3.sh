#!/usr/bin/env bash
# Bước 3 — nhắc việc nằm trong máy: báo đúng giờ khi đã đóng App, mất mạng, ngủ sâu, khởi động lại; không báo hai lần; đổi khách thì sạch.
set -uo pipefail
cd "$(dirname "$0")/.."; KQ="${1:?}"; . thu/chung.sh; TEN=BUOC_3
. thu/gia.sh
NK="$KQ/b3_nhac.txt"; : > "$NK"; NGHE=
nghe() { [ -n "$NGHE" ] && kill "$NGHE" 2>/dev/null; adb logcat -v epoch -s TQD_NHAC:V >> "$NK" 2>/dev/null & NGHE=$!; }
# goi_nhac <lệnh>: nhờ trang giả gửi danh sách, đợi máy trả lời
goi_nhac() { dat_lenh "$1"; cho_toi 90 co ".su==\"nhac\" and .ca==\"$1\""; }
tra_loi() { [ "$(jq -s "map(select(.su==\"nhac\" and .ca==\"$1\")) | last | $2" "$KET")" = true ]; }
dat_duoc() { goi_nhac "$1" && tra_loi "$1" ".tra.ket.da_dat==$2"; }
so_bao() { grep -c " bao id=$1 " "$NK"; }
da_bao() { [ "$(so_bao "$1")" -ge 1 ]; }
mot_lan() { [ "$(so_bao "$1")" -eq 1 ]; }
chua_bao() { [ "$(so_bao "$1")" -eq 0 ]; }
tre() { python3 thu/do_tre.py "$NK" "$KET" "$1"; }
# dung_gio <id> <giây hẹn trước>: không sớm, và trễ không quá mức Android được phép khi hẹn thẳng (75% khoảng chờ) + 5 giây máy ảo chậm
dung_gio() { local t; t=$(tre "$1") && [ "$t" -ge 0 ] && [ "$t" -le $(($2 * 750 + 5000)) ]; }
dang_hien() { adb shell dumpsys notification --noredact > "$KQ/b3_tb.txt"; grep -q "Viec thu $1\." "$KQ/b3_tb.txt"; }
khong_hien() { ! dang_hien "$1" && [ -s "$KQ/b3_tb.txt" ]; }
hen() { adb shell dumpsys alarm > "$KQ/b3_hen.txt"; python3 thu/hen_toi_da.py < "$KQ/b3_hen.txt"; }
so_hen() { [ "$(hen | cut -d' ' -f1)" = "$1" ]; }
so_co() { adb shell run-as $GOI cat no_backup/nhac_viec.json 2>/dev/null | grep -q "$1"; }
doc_so() { adb shell "run-as $GOI cat no_backup/nhac_viec.json && echo DOC_DUOC"; }
het_so() { local m; m=$(adb shell "run-as $GOI ls no_backup && echo DOC_DUOC"); [[ "$m" == *DOC_DUOC* && "$m" != *nhac_viec* ]]; }
so_khong_co() { local m; m=$(doc_so); [[ "$m" == *DOC_DUOC* && "$m" != *"$1"* ]]; }
ghi_so() { printf '%s' "$1" > "$TAM/so"; adb push "$TAM/so" /data/local/tmp/b3_so; adb shell "cat /data/local/tmp/b3_so | run-as $GOI sh -c 'mkdir -p no_backup; cat > no_backup/nhac_viec.json'"; }
# bao_kip <id> <giây hẹn trước> <lời>
bao_kip() { kiem "$3: có báo" cho_toi $(($2 * 7 / 4 + 40)) da_bao "$1"; kiem "$3: không sớm, trễ trong mức cho phép" dung_gio "$1" "$2"; echo "  ĐỘ TRỄ $3 (hẹn trước $2 giây): $(tre "$1") ms"; }
dong_app() { ve_nha; for t in $(adb shell dumpsys activity activities | grep -oE 'Task\{[^}]*A=[0-9]+:'$GOI | grep -oE '#[0-9]+' | tr -d '#' | sort -u); do adb shell am stack remove "$t"; done; adb shell am kill $GOI; adb shell am kill $TD; sleep 3; }
cua_moi() { local t; t=$(dem '.su=="co_cua"'); "$@"; cho_toi 90 hon '.su=="co_cua"' "$t"; }
cham_thong_bao() {
  adb shell cmd statusbar expand-notifications; sleep 3; chup "$2"
  adb shell uiautomator dump /sdcard/b3.xml && adb pull /sdcard/b3.xml "$KQ/$2.xml"
  local d; d=$(python3 -c 'import re,sys; m=re.search(r"text=\"Viec thu "+sys.argv[2]+r"\.\"[^>]*bounds=\"\[(\d+),(\d+)\]\[(\d+),(\d+)\]", open(sys.argv[1]).read()); a=[int(x) for x in m.groups()]; print((a[0]+a[2])//2,(a[1]+a[3])//2)' "$KQ/$2.xml" "$1") && adb shell input tap $d
}

cho_toi 20 curl -skf "https://localhost:$CONG/" >/dev/null
adb install -r -g app-thu.apk; chrome_gia; adb shell am force-stop $GOI; adb logcat -G 8M; adb logcat -c; nghe
kiem "web nhận được cửa" cua_moi mo_app
kiem "gửi một nhắc: máy nhận" dat_duoc nhac.dau.1x3000 1
if ! tra_loi nhac.dau.1x3000 ".tra.ket.da_dat==1"; then echo "  DỪNG SỚM: máy không nhận nhắc thì các ca sau chắc chắn hỏng, chưa chạy"; kill "$NGHE"; ket; exit 1; fi
goi_nhac nhac_sai.ds
kiem "17 danh sách sai đều bị từ chối bằng LOI" tra_loi nhac_sai.ds '.tra | length==17 and all(.[]; .=="LOI")'
kiem "danh sách sai không đụng nhắc đang có" so_co 'Viec thu 1\.'
kiem "tên việc CHỈ nằm ở phần không sao lưu" bash -c "[ \"\$(adb shell run-as $GOI grep -rl 'Viec thu' . | tr -d '\r')\" = ./no_backup/nhac_viec.json ]"
kiem "đúng 60 nhắc thì nhận" dat_duoc nhac_nhieu.sau_muoi.60 60
kiem "60 nhắc mà máy chỉ giữ một lần hẹn" so_hen 1
kiem "danh sách mới thay hẳn danh sách cũ" so_khong_co 'Viec thu 1.'
dat_duoc nhac.hai_muoi_phut.2x1200 1; h=$(hen); echo "  hẹn trước 20 phút, Android được gọi chậm nhất sau: ${h#* } giây"
kiem "nhắc sau 20 phút: Android không được phép gọi trễ hơn giờ nhắc" [ "${h%% *}" = 1 -a "${h#* }" -le 1205 ]
dat_duoc nhac.hai_ngay.3x172800 1; h=$(hen); echo "  hẹn trước hai ngày, dậy xem lại chậm nhất sau: ${h#* } giây"
kiem "nhắc sau hai ngày: có một lần dậy xem lại, trước giờ nhắc ít nhất một ngày" [ "${h%% *}" = 1 -a "${h#* }" -le 86405 ]
# App lâu không mở: Android cho rất ít suất gọi dậy, dậy sớm là mất suất đúng giờ. Phải hẹn THẲNG giờ nhắc.
bac() { adb shell am set-standby-bucket $GOI "$1"; sleep 1; adb shell am get-standby-bucket $GOI | tr -d '\r'; }
it_suat() { kiem "đặt được App vào nhóm hiếm mở (đối chứng)" [ "$(bac rare)" = 40 ]; dat_duoc "$1" 1; h=$(hen); echo "  nhóm hiếm mở: $(adb shell am get-standby-bucket $GOI | tr -d '\r'), chậm nhất sau ${h#* } giây"; }
it_suat nhac.hiem_mo.4x1200; kiem "App hiếm mở: hẹn thẳng giờ nhắc, không dậy sớm" [ "${h#* }" -gt 1205 ]; adb shell am set-standby-bucket $GOI restricted; dat_duoc nhac.han_che.5x129600 1; h=$(hen); echo "  nhóm $(bac restricted), nhắc sau 36 giờ: chậm nhất sau ${h#* } giây"
kiem "App bị Android hạn chế, nhắc sau 36 giờ: hẹn thẳng giờ nhắc, không dậy xem lại" [ "${h#* }" -gt 129000 ]
bac active
kiem "đang có hẹn trước khi buộc dừng App (đối chứng)" so_hen 1
adb shell am force-stop $GOI; kiem "khách buộc dừng App: Android bỏ hẹn (đối chứng)" cho_toi 20 so_hen 0
# Trang của Chrome còn mở thì bấm biểu tượng chỉ đưa trang cũ ra trước, không ai gọi phần riêng dậy (đo ở lượt 117b33f): web phải BIẾT, và một cái chạm phải nối lại được.
mo_app; dat_lenh buoc_dung
kiem "trang cũ còn mở: web biết phần riêng không trả lời" cho_toi 90 co '.su=="xong" and .ca=="buoc_dung" and .coCua and (.du|not) and .soLanChao==21'
kiem "chưa nối lại thì chưa có hẹn (đối chứng)" so_hen 0
kiem "chạm Nối lại máy: có cửa mới" cua_moi cham_noi_lai
kiem "nối lại là có hẹn, web chưa phải gửi lại" cho_toi 20 so_hen 1
adb shell am force-stop $TD; adb shell am force-stop $GOI; kiem "buộc dừng cả hai: Android bỏ hẹn (đối chứng)" cho_toi 20 so_hen 0
cua_moi mo_app; kiem "mở lại App là có hẹn" cho_toi 20 so_hen 1

dat_duoc nhac.dong_app.11x75 1; dong_app; echo "  sau khi đóng: phần riêng=[$(pid $GOI)] Chrome=[$(pid $TD)]"
bao_kip 11 75 "đóng App"; kiem "thông báo đang hiện, đúng chữ" dang_hien 11
truoc=$(dem '.su=="mo"'); cham_thong_bao 11 b3_thong_bao
kiem "chạm thông báo: App mở đúng đường dẫn của việc" cho_toi 60 co '.su=="mo" and .duong=="/kehoach?ngay=2026-12-29&nhac=11"'; sleep 3; chup b3_cham_mo
kiem "chạm xong thông báo biến mất" khong_hien 11

kiem "đặt hai nhắc trước khi mất mạng" dat_duoc nhac.mat_mang.12x60.13x150 2
adb shell svc wifi disable; adb shell svc data disable; ve_nha
bao_kip 12 60 "mất mạng"
mui_cu=$(adb shell getprop persist.sys.timezone | tr -d '\r'); adb shell cmd alarm set-timezone America/New_York; mui=$(adb shell getprop persist.sys.timezone | tr -d '\r')
kiem "đổi được múi giờ của máy (đối chứng)" [ "$mui" = America/New_York ]
bao_kip 13 150 "đổi múi giờ"
adb shell svc wifi enable; adb shell svc data enable; cho_toi 60 co_mang
adb shell am force-stop $TD; adb shell am force-stop $GOI; cua_moi mo_app
kiem "đặt nhắc khi máy đang ở múi giờ khác" dat_duoc nhac.mui_khac.14x45 1; bao_kip 14 45 "máy đặt múi giờ khác"
adb shell cmd alarm set-timezone "$mui_cu"

dat_duoc nhac.cap_nhat.15x60 1; ve_nha; adb install -r -g app-thu.apk; bao_kip 15 60 "cập nhật App rồi không mở"

cua_moi cai_roi_mo app-thu.apk
dat_duoc nhac.doi_ds.16x40.17x45 2; dat_duoc nhac.doi_ds_2.17x55 1; bao_kip 17 55 "danh sách mới"
kiem "nhắc đã bỏ khỏi danh sách thì không kêu" chua_bao 16
kiem "web gửi lại đúng nhắc vừa báo: vẫn nhận" dat_duoc nhac_lai.doi_ds 1; sleep 12
kiem "web gửi lại nhắc vừa báo: KHÔNG báo lần hai" mot_lan 17
kiem "đổi khách: đang có thông báo của người trước (đối chứng)" dang_hien 17
dat_duoc nhac.cua_nguoi_truoc.18x40 1; kiem "đổi khách: gửi danh sách rỗng" dat_duoc nhac.dang_xuat 0
kiem "đổi khách: thông báo của người trước biến mất" khong_hien 17
kiem "đổi khách: không còn lần hẹn nào" so_hen 0
kiem "đổi khách: sổ bị xoá" het_so
sleep 90; kiem "đổi khách: nhắc của người trước không kêu" chua_bao 18

# Nhắc đã tới giờ mà Android chưa kịp gọi: danh sách mới không được xoá nó im lặng, nhưng đổi khách thì phải xoá. Dựng cảnh bằng cách ghi thẳng sổ.
qua_gio() { ghi_so "{\"cho\":[{\"id\":$1,\"tieu_de\":\"Viec thu $1.\",\"noi_dung\":\"x\",\"duong_dan\":\"/kehoach\",\"moc\":$(($(date +%s) - 60))000}],\"da_bao\":[]}"; so_co "Viec thu $1\."; }
kiem "ghi được sổ có nhắc quá giờ (đối chứng)" qua_gio 23
dat_duoc nhac.con_viec.24x3000 1; kiem "nhắc tới giờ chưa kịp báo: danh sách mới tới thì báo nốt" cho_toi 10 da_bao 23
qua_gio 25; dat_duoc nhac.dang_xuat_2 0; sleep 3; kiem "nhắc tới giờ chưa kịp báo mà đổi khách: không báo" chua_bao 25
# Đồng hồ máy bị chỉnh tới (máy tưởng đã báo) rồi chỉnh lại: web gửi lại thì phải nhận.
chinh_gio() { local m; m=$(doc_so | grep -oP '"moc":\K\d+' | head -1); [ -n "$m" ] && ghi_so "{\"cho\":[],\"da_bao\":[\"26@$m\"]}" && so_khong_co "Viec thu 26."; }
dat_duoc nhac.chinh_gio.26x3000 1; kiem "sổ ghi nhầm là đã báo (đối chứng)" chinh_gio
dat_duoc nhac_lai.chinh_gio 1; kiem "đồng hồ chỉnh tới rồi chỉnh lại: nhắc gửi lại vẫn được nhận" so_co 'Viec thu 26\.'

dat_duoc nhac.ngu_sau.19x240.20x420 2; ve_nha
adb shell dumpsys battery unplug; adb shell input keyevent KEYCODE_SLEEP; adb shell dumpsys deviceidle force-idle deep
kiem "máy đang ngủ sâu thật (đối chứng)" bash -c "adb shell dumpsys deviceidle get deep | grep -q '^IDLE'"
bao_kip 19 240 "máy ngủ sâu"; bao_kip 20 420 "máy ngủ sâu, nhắc thứ hai"; kiem "lúc báo máy vẫn đang ngủ sâu" bash -c "adb shell dumpsys deviceidle get deep | grep -q '^IDLE'"
adb shell dumpsys deviceidle unforce; adb shell dumpsys battery reset; adb shell input keyevent KEYCODE_WAKEUP; adb shell wm dismiss-keyguard

adb logcat -d > "$KQ/b3_logcat.txt"
kiem "App không chết, không treo lần nào" khong_chet "$KQ/b3_logcat.txt"
kiem "nhật ký máy không có tên việc" bash -c "! grep -q 'Viec thu' '$KQ/b3_logcat.txt'"

# Đột biến: mỗi bản hỏng đúng một chỗ, bài thử phải thấy.
db() { cua_moi cai_roi_mo "app-db-$1.apk"; }
db giu_cu; dat_duoc nhac.db_cu.31x30 1; goi_nhac nhac.db_cu_xoa
kiem "ĐỘT BIẾN không thay danh sách cũ: nhắc của người trước KÊU, bài thử bắt được" cho_toi 90 da_bao 31
db con_hien; goi_nhac nhac.db_hien_dau; dat_duoc nhac.db_hien.32x10 1; cho_toi 40 da_bao 32; goi_nhac nhac.db_hien_xoa; sleep 3
kiem "ĐỘT BIẾN không xoá thông báo cũ: còn hiện, bài thử bắt được" dang_hien 32
db bao_doi; dat_duoc nhac.db_doi.33x10 1; cho_toi 40 da_bao 33; goi_nhac nhac_lai.db_doi; sleep 5
kiem "ĐỘT BIẾN không nhớ nhắc đã báo: báo HAI lần, bài thử bắt được" [ "$(so_bao 33)" -ge 2 ]
db hen_tho; dat_duoc nhac.db_tho.34x1200 1; h=$(hen); echo "  hẹn thẳng giờ nhắc: chậm nhất ${h#* } giây"
kiem "ĐỘT BIẾN hẹn thẳng giờ nhắc: Android được gọi trễ, bài thử bắt được" [ "${h#* }" -gt 1205 ]

db con_so; dat_duoc nhac.db_so.35x3000 1; goi_nhac nhac.db_so_xoa
kiem "ĐỘT BIẾN không xoá sổ: tên việc của người trước còn trên máy, bài thử bắt được" so_co 'Viec thu 35\.'
db con_hen; dat_duoc nhac.db_hen.36x3000 1; goi_nhac nhac.db_hen_xoa
kiem "ĐỘT BIẾN không bỏ hẹn: vẫn còn lần hẹn, bài thử bắt được" so_hen 1
db mat_nhac; goi_nhac nhac.db_mat_dau; qua_gio 37; dat_duoc nhac.db_mat.38x3000 1; sleep 5
kiem "ĐỘT BIẾN không báo nốt nhắc tới giờ: mất nhắc, bài thử bắt được" chua_bao 37
db chinh_gio; goi_nhac nhac.db_chinh_dau; dat_duoc nhac.db_chinh.26x3000 1; chinh_gio; dat_duoc nhac_lai.db_chinh 1
kiem "ĐỘT BIẾN lọc cả nhắc chưa tới giờ: nhắc gửi lại bị bỏ, bài thử bắt được" so_khong_co 'Viec thu 26.'
db moi_bac; it_suat nhac.db_bac.39x1200
kiem "ĐỘT BIẾN không xét nhóm hiếm mở: vẫn dậy sớm, bài thử bắt được" [ "${h#* }" -le 1205 ]; bac active

cua_moi cai_roi_mo app-rut-gon.apk; goi_nhac nhac.rg_dau
kiem "bản rút gọn mã như phát hành: nhận nhắc" dat_duoc nhac.rut_gon.41x20 1; bao_kip 41 20 "bản rút gọn mã"

# Khởi động lại máy, để cuối cùng. Một nhắc tới giờ lúc máy đang tắt, một nhắc sau khi máy đã lên.
cua_moi cai_roi_mo app-thu.apk
kiem "đặt hai nhắc trước khi khởi động lại" dat_duoc nhac.khoi_dong.21x12.22x300 2
kill "$NGHE"; NGHE=; adb reboot; sleep 15; timeout 240 adb wait-for-device; nghe
da_len() { [ "$(adb shell getprop sys.boot_completed | tr -d '\r')" = 1 ]; }
kiem "máy lên lại" cho_toi 240 da_len; nghe
kiem "nhắc tới giờ lúc máy đang tắt: lên máy là báo" cho_toi 240 da_bao 21; echo "  ĐỘ TRỄ lúc máy tắt: $(tre 21) ms"
bao_kip 22 300 "sau khi khởi động lại, không mở App"; adb shell cmd statusbar expand-notifications; sleep 3; chup b3_khoi_dong; adb shell cmd statusbar collapse
adb logcat -d > "$KQ/b3_logcat_2.txt"; kiem "sau khi khởi động lại App không chết" khong_chet "$KQ/b3_logcat_2.txt"
kill "$NGHE"; sort -u "$NK" > "$TAM/nk"; for i in 11 12 13 14 15 19 20 23 41 21 22; do echo "  id $i: $(grep -c " bao id=$i " "$TAM/nk") lần"; done
kiem "không nhắc nào báo hai lần" bash -c "! grep -oE ' bao id=(11|12|13|14|15|17|19|20|23|41|21|22) ' '$TAM/nk' | sort | uniq -d | grep -q ."
ket
