#!/usr/bin/env bash
# Bước 6 — App web THẬT (main) với phần riêng thật: đặt nhắc, chuông, chạm mở đúng việc, đăng xuất, mất nối. Máy chủ và khách là giả.
set -uo pipefail
cd "$(dirname "$0")/.."; KQ="${1:?}"; . thu/chung.sh; TEN=BUOC_6
export WEB_THAT=$PWD/web-dang-chay; doi_web() { ln -sfn "web-$1" "$WEB_THAT"; }; doi_web cu
export POS_TAT=$(mktemp -u)   # tệp này có mặt thì POS giả im, như khách mất mạng
. thu/gia.sh; . thu/nhac.sh
. thu/web.sh

adb uninstall $GOI; adb install -r -g app-thu.apk; chrome_gia "--remote-allow-origins=*"; adb logcat -G 8M; adb logcat -c; nghe; adb forward tcp:9222 localabstract:chrome_devtools_remote
kiem "App mới + web cũ: vẫn mở được" mo_moi
kiem "App mới + web cũ: đăng nhập được" vao; web 'gieo(60)'; sleep 12
kiem "App mới + web cũ: máy không có nhắc nào, không vỡ (đối chứng)" may_sach
# Phần thể trạng ẩn trong App từ web KH-AND-6 (chủ quán 02.01.2027). Web cũ còn hiện: phép dò chữ phải thấy, không thì các ca "không còn" bên dưới là xanh oan
co_the() { la 'location.pathname + " " + (theTrang() !== "")' "\"$1 true\""; }; khong_the() { la '[location.pathname, document.body.innerText.length > 200, theTrang()]' "[\"$1\",true,\"\"]"; }
for m in trangchu taikhoan kehoach; do sang /$m; kiem "web cũ: /$m còn phần thể trạng (đối chứng)" cho_toi 40 co_the /$m; done

doi_web moi; adb shell pm clear $GOI; adb shell pm grant $GOI android.permission.POST_NOTIFICATIONS; chrome_gia "--remote-allow-origins=*"
kiem "web mới mở được trong App" mo_moi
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

# Phần thể trạng đã ẩn: khách chưa làm, rồi khách đã có kết quả từ trước. Gõ thẳng cũng không vào được, kết quả vẫn nằm trên máy
for m in trangchu taikhoan kehoach; do sang /$m; cho_toi 60 da_ve; kiem "/$m không còn phần thể trạng" cho_toi 40 khong_the /$m; chup b6_an_$m; done
web 'gieoTheTrang()'
for m in trangchu taikhoan; do sang /$m; kiem "khách đã có kết quả: /$m cũng không nhắc" cho_toi 40 khong_the /$m; done
for m in tracnghiem tracnghiem/lam tracnghiem/ketqua; do sang /$m; kiem "mở thẳng /$m: về Trang chủ" cho_toi 40 khong_the /trangchu; done
kiem "kết quả khách đã lưu còn nguyên" la 'conTheTrang()' true

sang /taikhoan; kiem "bấm Đăng xuất" la 'bamChu("Đăng xuất")' '"ok"'
kiem "đăng xuất: máy sạch cả nhắc lẫn chuông" cho_toi 40 may_sach; kiem "đăng xuất: không còn lệnh xoá dở" cho_toi 20 la 'dau()' '"1"'; echo "  trang App đang mở trong trình duyệt: $(curl -s http://127.0.0.1:9222/json | jq -c '[.[] | select(.type=="page") | .url]')"   # "Bật lại" có khi để lại trang cũ nằm nền: trang đó không được ghi lại dấu (lượt 995eabd)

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

# Bốn chỗ App web đổi ở KH-AND-4 (main 8e9b4e4f, 01.01.2027). `dung_app`: khách vào Cài đặt buộc dừng App rồi quay lại, trang còn nguyên
dung_app() { ve_nha; adb shell am force-stop $GOI; mo_app; sleep 15; }
con_trang() { la 'window.danhDau' 1; }   # đúng trang cũ, chưa tải lại
kiem "đăng nhập lần bốn" vao; web 'gieo(60)'; kiem "nhắc và chuông sang máy lần bốn (đối chứng)" cho_toi 60 co_tieng
touch "$POS_TAT"; kiem "mất mạng: App vẫn mở được" mo_moi; web 'window.danhDau = 1'; M=$(moc_so); web 'gieo(75)'; sleep 15; kiem "mất mạng, chưa hỏi được khách là ai: chưa đặt gì vào máy (đối chứng)" [ -n "$M" -a "$(moc_so)" = "$M" ]
rm -f "$POS_TAT"; ve_nha; mo_app; kiem "có mạng lại, khách quay lại App: việc mới sang máy" cho_toi 60 moc_doi "$M"; kiem "trang chưa tải lại lần nào (đối chứng)" con_trang
# Lần này khách ngồi yên trong App, mạng của máy rớt thật rồi có lại
touch "$POS_TAT"; kiem "mất mạng lần hai: App vẫn mở được" mo_moi; web 'window.danhDau = 1'; adb shell cmd connectivity airplane-mode enable; cho_toi 30 la navigator.onLine false; M=$(moc_so); web 'gieo(80)'; sleep 10; kiem "máy đang không có mạng, chưa đặt gì (đối chứng)" eval '[ -n "$M" ] && [ "$(moc_so)" = "$M" ] && la navigator.onLine false'
rm -f "$POS_TAT"; adb shell cmd connectivity airplane-mode disable; kiem "có mạng lại khi App đang mở: việc mới sang máy" cho_toi 120 moc_doi "$M"; kiem "trang vẫn chưa tải lại (đối chứng)" con_trang; cho_toi 60 co_mang

sang /trangchu; web 'moHop()'; kiem "hộp xin quyền vẽ thật nút Mở Cài đặt" cho_toi 60 thay_nut 'Mở Cài đặt'; chup b6_hop_quyen; web 'canhHop()'; cho_toi 30 la 'document.querySelector(".bn-cuoi .bn-xong").disabled' false; kiem "khách chạm Mở Cài đặt" cham_chu 'Mở Cài đặt'; kiem "máy mở đúng màn Cài đặt" cho_toi 20 tren_cung settings; sleep 5
mo_app; kiem "lúc máy chuyển sang Cài đặt hộp vẫn còn, không đóng sớm" cho_toi 20 la 'window.hopLucChe' '"Mở Cài đặt"'; kiem "quay lại App: hộp đã tự đóng" cho_toi 30 la 'location.pathname + hop()' '"/trangchu"'
dung_app; web 'moHop()'; kiem "phần riêng bị tắt: hộp mời Bật lại" cho_toi 40 la 'hop()' '"Bật lại"'; kiem "nút Bật lại trong hộp vẽ thật trên màn" cho_toi 60 thay_nut 'Bật lại'; chup b6_hop_mat_noi
kiem "khách chạm Bật lại trong hộp" cham_chu 'Bật lại'; sleep 12; kiem "chạm xong là nối lại, việc mới sang máy" sang_may 85

# Người trước đăng xuất lúc phần riêng bị tắt, người sau đăng nhập luôn: nhắc và chuông của người trước không được nằm lại mà không ai biết
moi_xoa() { la '[!!localStorage.getItem("kh_token"), location.pathname, dai()]' '[true,"/taikhoan","xoaNot"]'; }
sang /taikhoan; kiem "máy đang giữ chuông của người trước (đối chứng)" cho_toi 40 co_tieng; dung_app; kiem "người trước bấm Đăng xuất, phần riêng đang bị tắt" cho_toi 30 la 'bamChu("Đăng xuất")' '"ok"'; kiem "App nhớ là chưa xoá" cho_toi 40 la 'dau()' '"xoa_het"'
kiem "người sau (số khác) đăng nhập" vao khach-sau; sang /taikhoan; kiem "người sau: máy đã sạch, hoặc Tài khoản mời xoá nốt" cho_toi 60 eval 'moi_xoa || may_sach'
if cho_toi 10 moi_xoa; then echo "  người sau thấy dải Xoá nốt"; kiem "người sau: nút Xoá nốt vẽ thật trên màn" cho_toi 60 thay_nut 'Xoá nốt'; chup b6_nguoi_sau; kiem "người sau chạm Xoá nốt" cham_chu 'Xoá nốt'; else echo "  người sau: không có dải, $(web '[dau(), dai()]')"; fi; kiem "người sau: máy sạch nhắc và chuông của người trước" cho_toi 90 may_sach

web 'gieo(60)'; kiem "nhắc và chuông sang máy lần năm (đối chứng)" cho_toi 60 co_tieng
sang /taikhoan/xoa; kiem "màn Xoá tài khoản mở được" cho_toi 40 la 'document.querySelectorAll(".xtk-nut").length' 1; dung_app; kiem "khách xoá tài khoản, phần riêng đang bị tắt" la 'xoaTk()' '"ok"'
kiem "hiện màn Đã xoá tài khoản" cho_toi 30 la 'document.querySelectorAll(".xtk-xong").length' 1; kiem "xoá tài khoản xong: máy còn giữ chuông (đối chứng)" co_tieng; chup b6_da_xoa_tk; LAN=0; dong_da_xoa() { LAN=$((LAN+1)); cham_chu 'Về Trang chủ' 5; sleep 2; la 'document.querySelectorAll(".xtk-xong").length' 0; }; kiem "khách chạm Về Trang chủ, màn đó đóng" cho_toi 60 dong_da_xoa; echo "  số lần chạm: $LAN"   # lượt 995eabd: chạm hụt lúc máy còn đang vẽ
kiem "đóng màn đó thì về Tài khoản, có dải Xoá nốt" cho_toi 60 la '[localStorage.getItem("kh_token"), location.pathname, dai()]' '[null,"/taikhoan","xoaNot"]'; kiem "nút Xoá nốt vẽ thật trên màn (sau khi xoá tài khoản)" cho_toi 60 thay_nut 'Xoá nốt'; chup b6_xoa_tk_not
kiem "chạm Xoá nốt sau khi xoá tài khoản" cham_chu 'Xoá nốt'; kiem "máy sạch cả nhắc lẫn chuông (sau khi xoá tài khoản)" cho_toi 90 may_sach

adb logcat -d > "$KQ/b6_logcat.txt"; kiem "App không sập, không treo" khong_chet "$KQ/b6_logcat.txt"
kill "$NGHE"; adb forward --remove tcp:9222; ket
