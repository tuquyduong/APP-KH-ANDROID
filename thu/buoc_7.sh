#!/usr/bin/env bash
# Bước 7 — thử tổng trên từng đời Android: nâng từ 1.0.1 không mất gì, nhắc vẫn báo khi đóng App / ngủ sâu / khởi động lại, màn nhỏ to, chữ to, trình duyệt quá cũ. Máy chủ và khách là giả.
set -uo pipefail
cd "$(dirname "$0")/.."; KQ="${1:?}"; . thu/chung.sh; TEN=BUOC_7
export WEB_THAT=$PWD/web-dang-chay; doi_web() { ln -sfn "web-$1" "$WEB_THAT"; }; doi_web cu
. thu/gia.sh; . thu/nhac.sh; . thu/web.sh
SDK=$(adb shell getprop ro.build.version.sdk | tr -d '\r')
NANG=app-thu.apk; if git log -1 --format=%s | grep -qF '[giu 1.0.1]'; then NANG=app-cu.apk; echo "  GIỮ BẢN 1.0.1 để lấy bằng chứng đỏ"; fi
noi_lai_web() { adb forward tcp:9222 localabstract:chrome_devtools_remote; }
co_phan_rieng() { adb shell dumpsys package $GOI | grep -q ChuongHen; }
ban_cu() { [ -n "$(adb shell pm path $GOI)" ] && ! co_phan_rieng; }
so_lan_bao() { grep -c ' bao id=' "$NK"; }
bao_moi() { [ "$(so_lan_bao)" -gt "$1" ]; }                     # bao_moi <số lần trước>
tre_cuoi() { grep ' bao id=' "$NK" | tail -1 | grep -oP 'tre=\K-?\d+'; }
dung_hen() { local t; t=$(tre_cuoi) && [ "$t" -ge 0 ] && [ "$t" -le "$1" ]; }   # dung_hen <trễ nhiều nhất, mili giây>
# Đời máy nào không phải xin giờ chính xác (Android 13 trở xuống) thì phải báo đúng phút; đời sau trễ trong mức Android cho (75% khoảng chờ).
TRE_CHO=10000; [ "$SDK" -ge 34 ] && TRE_CHO=200000
bao_viec() { # bao_viec <lần báo trước> <đợi giây> <lời>
  kiem "$3: máy có báo" cho_toi "$2" bao_moi "$1"; kiem "$3: không sớm, trễ dưới $((TRE_CHO / 1000)) giây" dung_hen $TRE_CHO; echo "  ĐỘ TRỄ $3: $(tre_cuoi) ms"
  kiem "$3: đúng việc của khách" tb_viec 'Viec that 1'
}
# Thông báo đơn do web hiện (service worker) phải ra dưới tên App. Trả tên gói đứng tên.
ai_bao_don() { adb shell dumpsys notification --noredact > "$KQ/b7_don.txt"; python3 -c 'import re,sys; s=open(sys.argv[1],errors="replace").read(); print(next((re.search(r"pkg=(\S+)",k).group(1) for k in re.split(r"NotificationRecord\(",s)[1:] if sys.argv[2] in k.split("NotificationRecord(")[0] and re.search(r"pkg=(\S+)",k)),"khong"))' "$KQ/b7_don.txt" "$1"; }
nang_luc() { ( for _ in $(seq 1 12); do adb emu geo fix 105.85 21.03; sleep 2; done ) >/dev/null 2>&1 & QUYEN=geolocation web 'nangLuc()'; }

echo "  SDK $SDK · $TD $(adb shell dumpsys package $TD | grep -m1 versionName | tr -d '\r ')"
adb uninstall $GOI; adb install -r -g app-cu.apk; chrome_gia "--remote-allow-origins=*"; adb logcat -G 8M; adb logcat -c; nghe; noi_lai_web
for q in ACCESS_FINE_LOCATION ACCESS_COARSE_LOCATION; do adb shell pm grant $TD android.permission.$q; done; adb shell settings put secure location_mode 3
kiem "máy đang có bản 1.0.1 (đối chứng)" ban_cu
kiem "bản 1.0.1 + web hôm nay: mở được" mo_moi
kiem "bản 1.0.1: đăng nhập" vao; web 'gieo(90)'; sleep 3; sang /trangchu; sleep 5
VIEC=$(web 'viecLuu()'); WEB_CU=$(web 'banWeb()'); echo "  việc đã lưu: $VIEC"
kiem "có việc đã lưu trước khi nâng (đối chứng)" bash -c "[[ '$VIEC' == *'Viec that 1'*'Viec that 2'* ]]"
LUC_CU=$(nang_luc); web 'baoDon("Don thu cu")'; sleep 4; DON_CU=$(ai_bao_don 'Don thu cu'); echo "  1.0.1: $LUC_CU · đơn do $DON_CU báo"; chup b7_ban_cu

doi_web moi
kiem "web lên bản mới, App vẫn 1.0.1: mở được" mo_moi; sleep 6; kiem "đúng là web mới (đối chứng)" eval '[ -n "$WEB_CU" ] && [ "$(web "banWeb()")" != "$WEB_CU" ]'
kiem "App 1.0.1 + web mới: còn đăng nhập, còn việc" la 'viecLuu()' "$VIEC"
sang /kehoach; sleep 7; kiem "App 1.0.1 + web mới: không hiện gì mới" la '[dau(), dai()]' '[null,""]'; chup b7_cu_web_moi

kiem "nâng lên bản mới (cài đè, không xoá)" adb install -r $NANG
kiem "bản mới có phần nhắc việc" co_phan_rieng
mo_app; sleep 8; kiem "nâng lúc trang còn mở: App vẫn vào được" cho_toi 60 la 'document.querySelectorAll(".phone").length' 1
kiem "mở lại App sau khi nâng" mo_moi; sleep 5
kiem "nâng xong: còn đăng nhập, còn đủ việc" la 'viecLuu()' "$VIEC"
kiem "nâng xong: web nối được với phần riêng" cho_toi 60 la 'dau()' '"1"'
kiem "nâng xong: nhắc tự sang máy, khách không phải làm gì" cho_toi 60 so_co 'Viec that 1'
kiem "nâng xong: chuông của khách tự sang máy" cho_toi 60 co_tieng
if ! la 'dau()' '"1"'; then echo "  DỪNG SỚM: không nối được thì các ca nhắc chắc chắn hỏng, chưa chạy"; adb logcat -d > "$KQ/b7_logcat.txt"; chup b7_khong_noi; kill "$NGHE"; ket; exit 1; fi
sang /trangchu; sleep 3; LUC_MOI=$(nang_luc); web 'baoDon("Don thu moi")'; sleep 4; DON_MOI=$(ai_bao_don 'Don thu moi'); echo "  bản mới: $LUC_MOI · đơn do $DON_MOI báo"
kiem "vị trí lấy được (đối chứng)" bash -c "[[ '$LUC_CU' == *'co 21.03'* ]]"
kiem "vị trí, vân tay, thông báo, cách hiện: y như 1.0.1" [ -n "$LUC_CU" -a "$LUC_MOI" = "$LUC_CU" ]
kiem "thông báo đơn vẫn ra dưới tên App, như 1.0.1" [ "$DON_CU" = $GOI -a "$DON_MOI" = $GOI ]

n=$(so_lan_bao); web 'gieo(3)'; sleep 6; dong_app; bao_viec "$n" 400 "đóng App"
[ "$SDK" -ge 26 ] && kiem "báo bằng nhóm chuông của khách" tb_viec 'channel=tqd_tieng_tthu'
adb shell cmd statusbar expand-notifications; sleep 3; chup b7_thong_bao; cham_chu 'Viec that 1'
kiem "chạm lời nhắc: mở đúng ngày, hiện bảng việc" cho_toi 90 la 'location.pathname + document.querySelectorAll(".nv-luu").length' '"/kehoach1"'; sleep 2; chup b7_cham_mo

kiem "mở lại App" mo_moi; n=$(so_lan_bao); web 'gieo(4)'; sleep 6; ve_nha
adb shell dumpsys battery unplug; adb shell input keyevent KEYCODE_SLEEP; sleep 2; adb shell dumpsys deviceidle force-idle deep
kiem "máy đang ngủ sâu (đối chứng)" bash -c "adb shell dumpsys deviceidle | grep -qE 'mState=IDLE( |$)'"
bao_viec "$n" 480 "máy ngủ sâu"
adb shell dumpsys deviceidle unforce; adb shell dumpsys battery reset; adb shell input keyevent KEYCODE_WAKEUP; adb shell wm dismiss-keyguard; sleep 2

# Màn nhỏ, màn to, chữ to: không tràn ngang, dải nhắc không bị cắt. Rồi trả máy về như cũ.
khong_tran() { la 'tran()' '""'; }
co_man() { # co_man <rộngxcao> <độ nét> <cỡ chữ> <tên>
  adb shell wm size "$1"; adb shell wm density "$2"; adb shell settings put system font_scale "$3"; sleep 4
  kiem "$4: mở được" mo_moi; sleep 4; kiem "$4: Trang chủ không tràn" khong_tran; chup "b7_$4_trang_chu"
  adb shell appops set $GOI SCHEDULE_EXACT_ALARM deny; sang /kehoach; web 'localStorage.removeItem("kh_an_dai_dung_gio")'; ve_nha; adb shell am force-stop $GOI; mo_app; sleep 3
  kiem "$4: dải \"Bật lại\" hiện ở Kế hoạch" cho_toi 60 la 'dai()' '"matNoi"'; kiem "$4: Kế hoạch không tràn, dải không bị cắt" khong_tran; chup "b7_$4_ke_hoach"; echo "  $4: $(web 'tran() + " · rộng " + innerWidth')"
}
co_man 720x1280 320 1.0 nho; co_man 720x1280 320 1.3 nho_chu_to; co_man 1080x2400 420 2.0 chu_rat_to; co_man 1600x2560 320 1.0 may_tinh_bang
adb shell wm size reset; adb shell wm density reset; adb shell settings put system font_scale 1.0; sleep 4

# Khởi động lại máy, không mở App.
kiem "mở lại App trước khi khởi động lại máy" mo_moi; cho_toi 60 la 'dau()' '"1"'; n=$(so_lan_bao); web 'gieo(6)'; kiem "việc đã sang máy trước khi khởi động lại (đối chứng)" cho_toi 40 so_co 'Viec that 1'; dong_app; adb logcat -d > "$KQ/b7_logcat.txt"
kill "$NGHE"; NGHE=; adb reboot; sleep 15; timeout 240 adb wait-for-device; nghe
da_len() { [ "$(adb shell getprop sys.boot_completed | tr -d '\r')" = 1 ]; }
kiem "máy lên lại" cho_toi 240 da_len; nghe
[ "$SDK" -ge 34 ] && TRE_CHO=320000
bao_viec "$n" 700 "sau khi khởi động lại, không mở App"

noi_lai_web; adb shell input keyevent KEYCODE_WAKEUP; adb shell wm dismiss-keyguard
kiem "mở App sau khi khởi động lại: còn đăng nhập" eval 'mo_moi && cho_toi 60 la "localStorage.getItem(\"kh_token\")" "\"khach-thu\""'
kiem "nhắc và chuông còn trong máy (đối chứng)" cho_toi 60 co_tieng
sang /taikhoan; kiem "bấm Đăng xuất" cho_toi 30 la 'bamChu("Đăng xuất")' '"ok"'; kiem "đăng xuất: máy sạch cả nhắc lẫn chuông" cho_toi 60 may_sach
adb logcat -d > "$KQ/b7_logcat_2.txt"
kiem "App không chết, không treo lần nào" khong_chet "$KQ/b7_logcat.txt"; kiem "sau khi khởi động lại App không chết" khong_chet "$KQ/b7_logcat_2.txt"
kiem "nhật ký máy không có tên việc" bash -c "[ -s '$KQ/b7_logcat.txt' ] && ! grep -E 'TQD_' '$KQ/b7_logcat.txt' '$KQ/b7_logcat_2.txt' | grep -q 'Viec that'"

# Chrome có sẵn của đời máy cũ: quá cũ để nói chuyện với phần riêng (cần bản 115). App phải mở như 1.0.1, không vỡ, web không hiện dải nào.
ban_chrome() { adb shell dumpsys package com.android.chrome | grep -m1 -oP 'versionName=\K\d+'; }
if [ "$TD" != com.android.chrome ] && [ "$(ban_chrome)" -lt 115 ]; then
  adb shell pm enable com.android.chrome; adb shell cmd role add-role-holder android.app.role.BROWSER com.android.chrome; adb shell am force-stop $TD; adb shell pm disable-user --user 0 "$TD"
  TD=com.android.chrome; echo "  trình duyệt quá cũ: Chrome $(ban_chrome)"; mo_cu() { cai_roi_mo "$1"; sleep 25; }
  chrome_gia "--remote-allow-origins=*"; adb logcat -c; mo_cu app-cu.apk; chup b7_chrome_cu_ban_1_0_1; adb logcat -d > "$KQ/b7_chrome_cu_101.txt"
  chrome_gia "--remote-allow-origins=*"; adb logcat -c; mo_cu $NANG; chup b7_chrome_cu_ban_moi
  kiem "trình duyệt quá cũ: App mở ra trang trong trình duyệt" bash -c "adb shell dumpsys activity activities | grep -E 'topResumedActivity|mResumedActivity' | grep -q com.android.chrome"
  adb logcat -d > "$KQ/b7_chrome_cu.txt"; kiem "trình duyệt quá cũ: App không chết" khong_chet "$KQ/b7_chrome_cu.txt"
fi
kill "$NGHE"; adb forward --remove tcp:9222; ket
