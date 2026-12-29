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
kiem "web thấy đúng tên người gửi là App của mình" co ".su==\"co_cua\" and .goc==\"android-app://tuquyduong.com/$GOI\""
ca mo_trang "mở App"; chup b1_mo

adb shell input keyevent KEYCODE_HOME; sleep 10; mo_app; dat_lenh ra_vao; ca ra_vao "ra màn chính rồi vào lại"

adb shell settings put system accelerometer_rotation 0; adb shell settings put system user_rotation 1; sleep 3
dat_lenh xoay; ca xoay "xoay máy"; chup b1_xoay; adb shell settings put system user_rotation 0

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
p1=$(pid com.android.chrome); adb shell am kill com.android.chrome; sleep 5; p2=$(pid com.android.chrome)
echo "  Chrome: pid trước=$p1 sau=$p2"; kiem "Chrome bị tắt thật (đối chứng)" [ "$p1" != "$p2" ]
mo_app; sleep 8; dat_lenh chrome_chet; ca chrome_chet "Chrome bị tắt ở nền"; chup b1_chrome_chet

ve_nha
p1=$(pid $GOI); adb shell am kill $GOI; sleep 5; p2=$(pid $GOI)
echo "  phần riêng: pid trước=$p1 sau=$p2"; kiem "phần riêng bị tắt thật (đối chứng)" [ "$p1" != "$p2" ]
mo_app; sleep 8; dat_lenh rieng_chet; ca rieng_chet "phần riêng bị tắt ở nền"; chup b1_rieng_chet
dat_lenh tai_lai; sleep 5; dat_lenh rieng_chet_tai_lai; ca rieng_chet_tai_lai "phần riêng sống lại rồi tải lại trang"

ve_nha; adb shell am kill com.android.chrome; adb shell am kill $GOI; sleep 5
echo "  cả hai sau khi tắt: Chrome=$(pid com.android.chrome) phần riêng=$(pid $GOI)"
mo_app; sleep 8; dat_lenh ca_hai_chet; ca ca_hai_chet "cả hai bị tắt ở nền"; chup b1_ca_hai_chet

adb logcat -d > "$KQ/b1_logcat.txt"
kiem "App không chết lần nào" bash -c "! grep -A3 'FATAL EXCEPTION' '$KQ/b1_logcat.txt' | grep -q 'Process: $GOI'"
ket
