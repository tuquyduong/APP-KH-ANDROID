#!/usr/bin/env bash
# Bước 8 — bản đóng gói (rút gọn mã như sẽ nộp, ký khoá thử) cài đè lên 1.0.1 rồi dùng như khách. Bản này không cho đọc sổ trong máy, nên chỉ xét điều khách thấy.
set -uo pipefail
cd "$(dirname "$0")/.."; KQ="${1:?}"; . thu/chung.sh; TEN=BUOC_8
export WEB_THAT=$PWD/web-dang-chay; ln -sfn web-moi "$WEB_THAT"
. thu/gia.sh; . thu/nhac.sh; . thu/web.sh
BAN=$(grep -oP 'versionName "\K[^"]+' app/build.gradle)
so_ban() { adb shell dumpsys package $GOI | grep -m1 -oP 'versionName=\K\S+' | tr -d '\r'; }
NANG=app-rut-gon.apk; if git log -1 --format=%s | grep -qF '[giu 1.0.1]'; then NANG=app-cu.apk; echo "  GIỮ BẢN 1.0.1 để lấy bằng chứng đỏ"; fi
# Lần trước còn để lại một việc ngày mai, nên phải đòi lần hẹn ở GẦN mới chắc việc vừa đặt đã sang máy (soát Bước 8)
hen_gan() { local so giay; read -r so giay < <(hen); [ "$so" -ge 1 ] && [ "$giay" -ge 0 ] && [ "$giay" -le 900 ]; }
la_phat_hanh() { ! adb shell run-as $GOI true 2>/dev/null; }
dung_trinh_duyet; adb uninstall $GOI; adb install -r -g app-cu.apk; chrome_gia "--remote-allow-origins=*"; adb logcat -G 8M; adb logcat -c; nghe; adb forward tcp:9222 localabstract:chrome_devtools_remote
kiem "máy đang có bản 1.0.1 (đối chứng)" [ "$(so_ban)" = 1.0.1 ]
kiem "bản 1.0.1: mở được" mo_moi; kiem "bản 1.0.1: đăng nhập" vao; web 'gieo(90)'; sleep 3; VIEC=$(web 'viecLuu()')
ve_nha; sleep 20
kiem "nâng lên bản đóng gói (cài đè)" adb install -r $NANG
kiem "đúng bản $BAN, khác 1.0.1" [ "$(so_ban)" = "$BAN" -a "$BAN" != 1.0.1 ]; kiem "là bản như phát hành, không phải bản gỡ lỗi (đối chứng)" la_phat_hanh
kiem "bản đóng gói: mở được" mo_moi; sleep 5
kiem "còn đăng nhập, còn đủ việc" la 'viecLuu()' "$VIEC"
kiem "web nối được với phần riêng" cho_toi 60 la 'dau()' '"1"'
if ! la 'dau()' '"1"'; then echo "  DỪNG SỚM: không nối được thì các ca nhắc chắc chắn hỏng, chưa chạy"; adb logcat -d > "$KQ/b8_logcat.txt"; chup b8_khong_noi; kill "$NGHE"; ket; exit 1; fi
sleep 15  # việc và chuông của khách sang máy
# Android 14 trở lên: dải mời cho phép giờ chính xác, đúng câu chủ quán chốt 30.12 (AD1), nút mở thẳng công tắc của App này nên câu không phải chỉ đường
mo_cong_tac() { [[ "$(man_dang_mo)" == *settings* ]] && co_chu 'Tứ Quý Đường'; }
if [ "$(adb shell getprop ro.build.version.sdk | tr -d '\r')" -ge 34 ]; then
  sang /kehoach; kiem "dải giờ chính xác: đúng câu đã chốt" cho_toi 60 co_chu 'Cho phép nhận báo thức để App nhắc đúng giờ bạn hẹn'; kiem "dải giờ chính xác: nút Cho phép có thật trên màn" cho_toi 60 thay_nut 'Cho phép'; chup b8_dai_dung_gio
  cham_chu 'Cho phép'; kiem "chạm Cho phép: mở thẳng công tắc của App này" cho_toi 30 mo_cong_tac; chup b8_cong_tac; adb shell input keyevent KEYCODE_BACK; sleep 5
fi
n=$(so_lan_bao); web 'gieo(3)'; sleep 8; dong_app
kiem "đóng App: tới giờ máy báo" cho_toi 400 bao_moi "$n"; echo "  $(tail -1 "$TAM/nk_giu")"
kiem "đúng việc của khách" tb_viec 'Viec that 1'; kiem "bằng nhóm chuông của khách" tb_viec 'channel=tqd_tieng_tthu'
adb shell cmd statusbar expand-notifications; sleep 3; chup b8_thong_bao; cham_chu 'Viec that 1'
kiem "chạm lời nhắc: mở đúng ngày, hiện bảng việc" cho_toi 90 la 'location.pathname + document.querySelectorAll(".nv-luu").length' '"/kehoach1"'; kiem "chạm lời nhắc: khách nhìn thấy đúng bảng đó" cho_toi 60 thay_nut 'Gõ tên việc cần nhắc'; chup b8_cham_mo
kiem "mở lại App" mo_moi; n=$(so_lan_bao); kiem "trước khi đặt việc nữa: chưa có lần hẹn nào ở gần (đối chứng)" eval '! hen_gan'; web 'gieo(4)'; kiem "đặt việc nữa: máy hẹn đúng việc đó (đối chứng)" cho_toi 40 hen_gan; sang /taikhoan; kiem "bấm Đăng xuất" cho_toi 30 la 'bamChu("Đăng xuất")' '"ok"'; kiem "đăng xuất: máy hết hẹn" cho_toi 40 so_hen 0; dong_app; sleep 420
kiem "đăng xuất rồi: tới giờ KHÔNG báo việc cũ" [ "$(so_lan_bao)" = "$n" ]
adb logcat -d > "$KQ/b8_logcat.txt"; kiem "App không chết, không treo" khong_chet "$KQ/b8_logcat.txt"
kiem "nhật ký máy không có tên việc" bash -c "[ -s '$KQ/b8_logcat.txt' ] && ! grep 'TQD_' '$KQ/b8_logcat.txt' | grep -q 'Viec that'"
kill "$NGHE"; adb forward --remove tcp:9222; ket
