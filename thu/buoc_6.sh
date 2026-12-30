#!/usr/bin/env bash
# Bước 6 — App web THẬT (nhánh KH-AND-2) với phần riêng thật: đặt nhắc, chuông, chạm mở đúng việc, đăng xuất, mất nối. Máy chủ và khách là giả.
set -uo pipefail
cd "$(dirname "$0")/.."; KQ="${1:?}"; . thu/chung.sh; TEN=BUOC_6
export WEB_THAT=$PWD/web-dang-chay; doi_web() { ln -sfn "web-$1" "$WEB_THAT"; }; doi_web cu
. thu/gia.sh; . thu/nhac.sh
. thu/web.sh

adb uninstall $GOI; adb install -r -g app-thu.apk; chrome_gia "--remote-allow-origins=*"; adb logcat -G 8M; adb logcat -c; nghe; adb forward tcp:9222 localabstract:chrome_devtools_remote
kiem "App mới + web đang chạy hôm nay: vẫn mở được" mo_moi
kiem "App mới + web hôm nay: đăng nhập được" vao; web 'gieo(60)'; sleep 12
kiem "App mới + web hôm nay: máy không có nhắc nào, không vỡ (đối chứng, đỏ trên web cũ)" may_sach

doi_web moi; adb shell pm clear $GOI; adb shell pm grant $GOI android.permission.POST_NOTIFICATIONS; chrome_gia "--remote-allow-origins=*"
kiem "web KH-AND-2 mở được trong App" mo_moi
kiem "web nối được với máy" cho_toi 60 la 'dau()' '"1"'
kiem "đăng nhập" vao; web 'gieo(3)'
kiem "việc khách đặt sang tới máy" cho_toi 40 so_co 'Viec that 1'; kiem "việc ngày mai cũng sang" so_co 'Viec that 2'
kiem "uống thuốc KHÔNG sang máy" so_khong_co uongthuoc
kiem "chuông của khách sang tới máy" cho_toi 40 co_tieng
dong_app; kiem "đóng App: tới giờ vẫn báo đúng việc" cho_toi 330 tb_viec 'Viec that 1'; echo "  $(grep ' bao id=' "$NK" | tail -1)"
kiem "báo bằng nhóm chuông của khách" tb_viec 'channel=tqd_tieng_tthu'
adb shell cmd statusbar expand-notifications; sleep 3; chup b6_thong_bao; cham_chu 'Viec that 1'
kiem "chạm lời nhắc: mở đúng ngày, hiện bảng việc" cho_toi 90 la 'location.pathname + document.querySelectorAll(".nv-luu").length' '"/kehoach1"'; kiem "chạm lời nhắc: khách nhìn thấy đúng bảng đó" cho_toi 60 thay_nut 'Gõ tên việc cần nhắc'; chup b6_cham_mo

sang /kehoach; kiem "chưa có giờ chính xác: Kế hoạch mời cho phép" cho_toi 40 la 'dai()' '"dungGio"'; kiem "nút Cho phép vẽ thật trên màn" cho_toi 60 thay_nut 'Cho phép'; chup b6_dung_gio
kiem "mở lại App từ biểu tượng" mo_moi; sang /kehoach; ve_nha; adb shell am force-stop $GOI; mo_app; sleep 3   # khách vào Cài đặt buộc dừng App: trang phải ẩn rồi mới hiện lại
kiem "phần riêng bị tắt: Kế hoạch hiện Bật lại" cho_toi 60 la 'dai()' '"matNoi"'; kiem "nút Bật lại vẽ thật trên màn" cho_toi 60 thay_nut 'Bật lại'; chup b6_mat_noi
kiem "khách chạm Bật lại" cham_chu 'Bật lại'; kiem "chạm xong là nối lại, nhắc còn trong máy" cho_toi 60 la 'dai() + dau()' '"dungGio1"'; kiem "sổ nhắc còn việc của khách" so_co 'Viec that 2'; kiem "nối lại xong: màn vẽ lại, còn mời Cho phép" cho_toi 60 thay_nut 'Cho phép'; chup b6_noi_lai

sang /taikhoan; kiem "bấm Đăng xuất" la 'bamChu("Đăng xuất")' '"ok"'
kiem "đăng xuất: máy sạch cả nhắc lẫn chuông" cho_toi 40 may_sach; kiem "đăng xuất: không còn lệnh xoá dở" cho_toi 20 la 'dau()' '"1"'

kiem "đăng nhập lại" vao; web 'gieo(60)'; kiem "nhắc và chuông sang máy lần nữa (đối chứng)" cho_toi 60 co_tieng
kiem "mở lại App lần nữa" mo_moi; kiem "mở lại xong máy có đủ chuông" cho_toi 60 co_tieng; sang /taikhoan; ve_nha; adb shell am force-stop $GOI; mo_app; sleep 15; kiem "bấm Đăng xuất khi phần riêng đã bị tắt" cho_toi 30 la 'bamChu("Đăng xuất")' '"ok"'; echo "  dấu trên máy: $(web 'dau()')"
kiem "đăng xuất lúc phần riêng đã bị tắt: App nhớ là chưa xoá" cho_toi 40 la 'dau()' '"xoa_het"'; kiem "lúc đó máy còn giữ chuông (đối chứng)" co_tieng
ve_nha; sleep 15   # trình duyệt ghi kho xuống máy sau vài giây; tắt ngang sớm hơn thì mất luôn lần đăng xuất (lượt ff54afc)
kiem "mở lại App" mo_moi; kiem "vẫn chưa đăng nhập (đối chứng)" la 'localStorage.getItem("kh_token")' null; kiem "mở lại App là máy tự sạch" cho_toi 60 may_sach; kiem "xoá xong thì thôi nhớ" cho_toi 20 la 'dau()' '"1"'

# Như trên nhưng khách (hoặc người mượn máy) không đóng App: Tài khoản phải mời xoá nốt, chạm một cái là máy sạch (App KH soát 30.12)
kiem "đăng nhập lần ba" vao; web 'gieo(60)'; kiem "nhắc và chuông sang máy lần ba (đối chứng)" cho_toi 60 co_tieng
kiem "mở lại App lần ba" mo_moi; kiem "mở lại xong máy còn chuông" cho_toi 60 co_tieng; sang /taikhoan; ve_nha; adb shell am force-stop $GOI; mo_app; sleep 15; kiem "bấm Đăng xuất, phần riêng đang bị tắt" cho_toi 30 la 'bamChu("Đăng xuất")' '"ok"'
kiem "Tài khoản hiện dải Xoá nốt" cho_toi 60 la 'location.pathname + dai()' '"/taikhoanxoaNot"'; kiem "nút Xoá nốt vẽ thật trên màn" cho_toi 60 thay_nut 'Xoá nốt'; chup b6_xoa_not; kiem "chưa chạm thì máy còn giữ chuông (đối chứng)" co_tieng
kiem "khách chạm Xoá nốt" cham_chu 'Xoá nốt'; kiem "chạm xong là máy sạch cả nhắc lẫn chuông" cho_toi 90 may_sach; kiem "về lại Tài khoản, hết dải, hết nhớ" cho_toi 40 la 'location.pathname + dai() + dau()' '"/taikhoan1"'; chup b6_xoa_xong

adb logcat -d > "$KQ/b6_logcat.txt"; kiem "App không sập, không treo" khong_chet "$KQ/b6_logcat.txt"
kill "$NGHE"; adb forward --remove tcp:9222; ket
