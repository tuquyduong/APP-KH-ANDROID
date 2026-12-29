#!/usr/bin/env bash
# Bước 1 — web và máy nói chuyện hai chiều, không mất tin, không lẫn trang lạ. Dùng máy chủ GIẢ, không đụng web thật.
set -uo pipefail
cd "$(dirname "$0")/.."; KQ="${1:?}"; . thu/chung.sh; TEN=BUOC_1
. thu/gia.sh

kiem "máy chủ giả đang chạy" cho_toi 20 curl -skf "https://localhost:$CONG/"
chrome_gia
adb shell am force-stop $GOI; adb logcat -c || true
mo_app
kiem "trang giả mở được trong App" cho_toi 90 co '.su=="mo" and .chu=="tuquyduong.com"'
kiem "web nhận được cửa" cho_toi 40 co '.su=="co_cua"'
if ! co '.su=="co_cua"' >/dev/null; then adb logcat -d > "$KQ/b1_logcat.txt"; chup b1_mo; echo "  DỪNG SỚM: không có cửa thì các ca sau chắc chắn hỏng, chưa chạy"; ket; exit 1; fi
kiem "web thấy đúng tên người gửi là App của mình" bash -c "[ \$(jq -s 'map(select(.su==\"co_cua\"))|length' '$KET') -gt 0 ] && [ \$(jq -s 'map(select(.su==\"cua_la\"))|length' '$KET') -eq 0 ]"; echo "  người gửi: $(jq -r 'select(.goc).goc' "$KET" | sort -u | tr '\n' ' ')"
ca mo_trang "mở App"; chup b1_mo

adb shell input keyevent KEYCODE_HOME; sleep 10; mo_app; dat_lenh ra_vao; ca ra_vao "ra màn chính rồi vào lại"

chieu() { chup "$2"; [ "$(python3 -c 'import struct,sys; r,c=struct.unpack(">II",open(sys.argv[1],"rb").read()[16:24]); print("ngang" if r>c else "doc")' "$KQ/$2.png")" = "$1" ]; }   # chieu <ngang|doc> <tên ảnh>
adb shell settings put system accelerometer_rotation 0; adb shell settings put system user_rotation 1
adb shell am start -W -a android.settings.SETTINGS >/dev/null; kiem "lệnh xoay máy có tác dụng (đối chứng: Cài đặt nằm ngang)" cho_toi 20 chieu ngang b1_xoay_cai_dat
mo_app; sleep 3
dat_lenh xoay; ca xoay "xoay máy"; kiem "xoay máy: App vẫn giữ chiều dọc" chieu doc b1_xoay
adb shell settings put system user_rotation 0

dat_lenh mat_mang; cho_toi 20 co '.su=="cho_mat_mang"'
adb shell svc wifi disable; adb shell svc data disable; sleep 40; chup b1_mat_mang
adb shell svc wifi enable; adb shell svc data enable
ca mat_mang "mất mạng"
kiem "ca mất mạng chạy đúng lúc không có mạng" co '.su=="xong" and .ca=="mat_mang" and .coMang==false'

dat_lenh tai_lai; kiem "trang tải lại" cho_toi 30 hon '.su=="mo"' 1
dat_lenh sau_tai_lai; ca sau_tai_lai "tải lại trang"

truoc=$(dem '.su=="co_cua"')
adb shell input tap 540 2100; kiem "đã sang trang lạ" cho_toi 40 co '.su=="la_mo" and .chu=="trang-la.test"'
kiem "trang lạ chạy hết các cách gửi" cho_toi 40 co '.su=="la_xong"'; chup b1_trang_la
kiem "trang lạ KHÔNG nhận được cửa" bash -c "! jq -se 'any(.[]; .su==\"la_nhan\" and .coCua)' '$KET'"
adb logcat -d > "$KQ/b1_log_la.txt"
kiem "phần dội tin của gói thử có chạy (đối chứng cho ca dưới)" grep -q 'TQD_THU *: ca=mo_trang' "$KQ/b1_log_la.txt"
kiem "tin của trang lạ KHÔNG tới máy" bash -c "grep -q 'TQD_THU *: ca=' '$KQ/b1_log_la.txt' && ! grep -q 'TQD_THU *: ca=LA' '$KQ/b1_log_la.txt'"
adb shell input keyevent KEYCODE_BACK
kiem "về trang mình: web nhận cửa mới" cho_toi 40 hon '.su=="co_cua"' "$truoc"
dat_lenh ve_trang_minh; ca ve_trang_minh "từ trang lạ về"

chup b1_ve_trang_minh
ve_nha
p1=$(pid $TD); adb shell am kill $TD; sleep 5; p2=$(pid $TD)
echo "  Chrome: pid trước=$p1 sau=$p2"; kiem "Chrome bị tắt thật (đối chứng)" [ "$p1" != "$p2" ]
mo_app; sleep 8; dat_lenh chrome_chet; ca chrome_chet "Chrome bị tắt ở nền"; chup b1_chrome_chet

ve_nha
p1=$(pid $GOI); adb shell am kill $GOI; sleep 5; p2=$(pid $GOI)
echo "  phần riêng: pid trước=$p1 sau=$p2"; kiem "phần riêng bị tắt thật (đối chứng)" [ "$p1" != "$p2" ]
mo_app; sleep 8; dat_lenh rieng_chet; ca rieng_chet "phần riêng bị tắt ở nền"; chup b1_rieng_chet
# Lúc này màn gốc của App chưa được dựng lại. Khách chạm liên kết tuquyduong.com ở App khác: có một màn tạm hiện lên rồi đóng, cửa phải còn.
cham_lien_ket() { adb shell am start -W -a android.intent.action.VIEW -d "https://tuquyduong.com/?lien_ket=1" -p $GOI; sleep 10; }
cham_lien_ket; dat_lenh lien_ket; ca lien_ket "phần riêng bị tắt, rồi khách chạm liên kết ở App khác"
dat_lenh tai_lai; sleep 5; dat_lenh rieng_chet_tai_lai; ca rieng_chet_tai_lai "phần riêng sống lại rồi tải lại trang"

# Cả hai cùng bị tắt: Android chỉ dựng lại màn của Chrome, không ai gọi phần riêng dậy. Web phải BIẾT là không có cửa, và một cái chạm của khách phải nối lại được.
tat_ca_hai() { ve_nha; adb shell am kill $TD; adb shell am kill $GOI; sleep 5; echo "  cả hai sau khi tắt: Chrome=[$(pid $TD)] phần riêng=[$(pid $GOI)]"; [ -z "$(pid $TD)$(pid $GOI)" ]; }
cham_noi_lai() { adb shell input tap 540 1210; }
for l in 1 2; do
  kiem "cả hai bị tắt thật, lần $l (đối chứng)" tat_ca_hai
  mo_app; sleep 8; dat_lenh "ca_hai_chet_$l"
  kiem "cả hai bị tắt, lần $l: web biết là chưa có cửa" cho_toi 90 co ".su==\"xong\" and .ca==\"ca_hai_chet_$l\" and .coCua==false"
  truoc=$(dem '.su=="co_cua"'); cham_noi_lai
  kiem "chạm Nối lại máy, lần $l: có cửa mới" cho_toi 40 hon '.su=="co_cua"' "$truoc"
  dat_lenh "noi_lai_$l"; ca "noi_lai_$l" "chạm Nối lại máy, lần $l"; chup "b1_noi_lai_$l"
done
dat_lenh tai_lai; sleep 5; dat_lenh noi_lai_tai_lai; ca noi_lai_tai_lai "nối lại rồi tải lại trang"
cham_noi_lai; sleep 8; dat_lenh cham_thua; ca cham_thua "chạm Nối lại máy khi cửa vẫn đang mở"

# Khách đóng App thì hai bên buông nhau (đỡ tốn pin, bộ nhớ); mở lại vẫn có cửa.
con_noi() {
  local m; m=$(adb shell dumpsys activity services $GOI; adb shell dumpsys activity services $TD)
  [[ "$m" == *"ServiceRecord"*"PostMessageService"* || "$m" == *"CustomTabsConnectionService c:$GOI"* ]]
}
da_buong() { [ -n "$(adb shell getprop sys.boot_completed)" ] && ! con_noi; }
kiem "đang mở App thì hai bên có nối (đối chứng)" con_noi
adb shell input keyevent KEYCODE_BACK; kiem "đóng bằng phím Lùi: hai bên buông nhau" cho_toi 30 da_buong
mo_app; sleep 8; dat_lenh sau_lui; ca sau_lui "đóng bằng phím Lùi rồi mở lại"
ve_nha; so_man=$(adb shell dumpsys activity activities | grep -oE 'Task\{[^}]*A=[0-9]+:'$GOI | grep -oE '#[0-9]+' | head -1 | tr -d '#')
adb shell am stack remove "$so_man"; kiem "vuốt bỏ App: hai bên buông nhau" cho_toi 30 da_buong
mo_app; sleep 8; dat_lenh sau_vuot; ca sau_vuot "vuốt bỏ rồi mở lại"

# App lạ trên cùng máy giả làm Chrome. Đối chứng: bản App bị gỡ phép kiểm (thu/dot_bien.sh) thì tin lọt.
app_la() { adb logcat -c; adb shell am force-stop com.tuquyduong.thula; adb shell am start -W -n com.tuquyduong.thula/.GoiThu >/dev/null; sleep 6; adb logcat -d > "$KQ/$1"; grep -q 'TQD_LA *: da goi xong' "$KQ/$1"; }
tin_lot() { grep -q 'TQD_THU *: ca=APP_LA' "$KQ/$1"; }
khong_lot() { [ -s "$KQ/$1" ] && ! tin_lot "$1"; }
adb logcat -d > "$KQ/b1_logcat.txt"
adb install -r app-la.apk
kiem "App lạ gọi được tới dịch vụ (đối chứng)" app_la b1_la_that.txt
kiem "tin của App lạ bị bỏ qua" khong_lot b1_la_that.txt
kiem "App lạ gọi mà App không chết" khong_chet "$KQ/b1_la_that.txt"
adb install -r -g app-db-nguoi_goi.apk
kiem "ĐỘT BIẾN bỏ phép kiểm người gọi: App lạ gọi được" app_la b1_la_db.txt
kiem "ĐỘT BIẾN bỏ phép kiểm người gọi: tin LỌT, bài thử bắt được" tin_lot b1_la_db.txt
truoc=$(dem '.su=="mo"'); cai_roi_mo app-db-man_goc.apk; cho_toi 60 hon '.su=="mo"' "$truoc"; sleep 5
ve_nha; adb shell am kill $GOI; sleep 5; mo_app; sleep 8; cham_lien_ket; dat_lenh db_man_goc
kiem "ĐỘT BIẾN màn tạm đóng cũng ngắt cửa: mất tin, bài thử bắt được" cho_toi 90 co '.su=="xong" and .ca=="db_man_goc" and (.du|not)'
truoc=$(dem '.su=="mo"'); cai_roi_mo app-db-trang_dich.apk; cho_toi 60 hon '.su=="mo"' "$truoc"; sleep 5
truoc=$(dem '.su=="la_mo"'); adb shell input tap 540 2100; cho_toi 40 hon '.su=="la_mo"' "$truoc"
kiem "ĐỘT BIẾN mở cửa cho trang khác: trang lạ NHẬN cửa, bài thử bắt được" cho_toi 30 co '.su=="la_nhan" and .coCua'

# Bản dựng như bản phát hành (mã đã rút gọn, đổi tên), ký khoá thử: không có phần dội tin nên chỉ xem web có nhận được cửa.
adb logcat -c; truoc=$(dem '.su=="co_cua"'); cai_roi_mo app-rut-gon.apk
kiem "bản rút gọn mã như phát hành: web nhận được cửa" cho_toi 60 hon '.su=="co_cua"' "$truoc"; chup b1_rut_gon; sleep 3; adb logcat -d > "$KQ/b1_rut_gon.txt"
kiem "bản rút gọn mã không chết" khong_chet "$KQ/b1_rut_gon.txt"
adb install -r -g app-thu.apk

kiem "App không chết, không treo lần nào" khong_chet "$KQ/b1_logcat.txt"
ket
