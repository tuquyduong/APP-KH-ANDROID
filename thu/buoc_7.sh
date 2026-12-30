#!/usr/bin/env bash
# Bước 7 — thử tổng trên từng đời Android: nâng từ 1.0.1 không mất gì, nhắc vẫn báo khi đóng App / ngủ sâu / khởi động lại, màn nhỏ to, chữ to, trình duyệt quá cũ. Máy chủ và khách là giả.
set -uo pipefail
cd "$(dirname "$0")/.."; KQ="${1:?}"; . thu/chung.sh; TEN=BUOC_7
export WEB_THAT=$PWD/web-dang-chay; doi_web() { ln -sfn "web-$1" "$WEB_THAT"; }; doi_web cu
. thu/gia.sh; . thu/nhac.sh; . thu/web.sh
rm -f "$KQ/b7_mang_rot.txt"; SDK=$(adb shell getprop ro.build.version.sdk | tr -d '\r')
NANG=app-thu.apk; if git log -1 --format=%s | grep -qF '[giu 1.0.1]'; then NANG=app-cu.apk; echo "  GIỮ BẢN 1.0.1 để lấy bằng chứng đỏ"; fi
noi_lai_web() { adb forward tcp:9222 localabstract:chrome_devtools_remote; }
# Lệnh in dài thì đếm chứ đừng `grep -q` sau ống: ống đứt giữa chừng là báo hỏng oan (soát Bước 7)
co_phan_rieng() { [ "$(adb shell dumpsys package $GOI | grep -c ChuongHen)" -gt 0 ]; }
ban_cu() { [ -n "$(adb shell pm path $GOI)" ] && ! co_phan_rieng; }
# Tệp nghe trực tiếp có lúc sót dòng (Android 8, lượt 37dd5fc: máy báo đúng giờ mà tệp không có): lấy thêm từ nhật ký máy, bỏ dòng trùng
ds_bao() { adb logcat -d -v epoch -s TQD_NHAC:V > "$TAM/nk" 2>/dev/null; cat "$NK" "$TAM/nk" | tr -d '\r' | grep ' bao id=' | sort -u | sort -n | tee "$TAM/bao"; }
so_lan_bao() { cat "$TAM/nk_giu" 2>/dev/null > "$TAM/tam"; ds_bao >/dev/null; cat "$TAM/tam" "$TAM/bao" | sort -u | sort -n > "$TAM/nk_giu"; wc -l < "$TAM/nk_giu"; }
bao_moi() { [ "$(so_lan_bao)" -gt "$1" ]; }                     # bao_moi <số lần trước>
tre_cuoi() { tail -1 "$TAM/nk_giu" | grep -oP 'tre=\K-?\d+'; }
dung_hen() { local t; t=$(tre_cuoi) && [ "$t" -ge 0 ] && [ "$t" -le "$1" ]; }   # dung_hen <trễ nhiều nhất, mili giây>
# Đời máy nào không phải xin giờ chính xác (Android 13 trở xuống) thì phải báo đúng phút; đời sau trễ trong mức Android cho (75% khoảng chờ).
TRE_CHO=10000; [ "$SDK" -ge 34 ] && TRE_CHO=200000
bao_viec() { # bao_viec <lần báo trước> <đợi giây> <lời>
  kiem "$3: máy có báo" cho_toi "$2" bao_moi "$1"; kiem "$3: không sớm, trễ dưới $((TRE_CHO / 1000)) giây" dung_hen $TRE_CHO; echo "  ĐỘ TRỄ $3: $(tre_cuoi) ms"
  kiem "$3: đúng việc của khách" tb_viec 'Viec that 1'
}
# Việc khách vừa đặt có sang tới máy không: đặt việc ở giờ khác, giờ trong sổ của máy phải đổi theo.
moc_so() { doc_so | grep -oP '"moc":\K\d+' | sort | tr '\n' ' '; }
moc_doi() { local m; m=$(moc_so); [ -n "$m" ] && [ "$m" != "$1" ]; }
sang_may() { local c l; for l in 1 2 3; do c=$(moc_so); [ -n "$c" ] && break; sleep 2; done; [ -n "$c" ] || ! so_co Viec || return 1; web "gieo($1)" >/dev/null; cho_toi 25 moc_doi "$c"; }
# noi_duoc <phút>: đặt việc là sang máy; không thì màn Kế hoạch phải mời "Bật lại" và khách chạm MỘT lần là được
noi_duoc() {
  sang_may "$1" && { echo "ngay" > "$TAM/noi"; return 0; }
  echo "mất nối, không thấy dải Bật lại: $(web '[location.pathname, dau(), dai()]')" > "$TAM/noi"; cho_toi 40 la 'dai()' '"matNoi"' || return 1
  echo "mất nối, chạm Bật lại KHÔNG cứu được" > "$TAM/noi"; cham_chu 'Bật lại' && sleep 12 && sang_may $(($1 + 1)) || return 1
  echo "mất nối, chạm Bật lại là được" > "$TAM/noi"
}
# Các cảnh khách mở lại App: phải nối được NGAY, không tính đường khách chạm "Bật lại" (chủ quán chốt AD3)
noi_mot_luot() { sang /kehoach; sleep 5; sang_may "$1"; }
# Wi-Fi của máy ảo có lúc tự rớt vài giây (Android 16, lượt 05b3cb7): trang chưa hỏi xong máy chủ "khách là ai" thì App cố ý chưa đặt nhắc, không phải mất nối. CHỈ khi nhật ký máy ghi Wi-Fi
# ngắt giữa ca này VÀ web không báo mất nối mới làm lại, đúng một lần, và in ra; còn lại vẫn là hỏng.
mang_rot() { adb logcat -d -s wpa_supplicant:I 2>/dev/null | grep -c 'CTRL-EVENT-DISCONNECTED'; }
noi_ngay() {
  local r tt; r=$(mang_rot); noi_mot_luot "$1" && return 0
  tt=$(web '[dau(), dai()]'); echo "  việc $1 phút không sang máy, web đang thấy: $tt" >> "$KQ/b7_mang_rot.txt"
  [ "$(mang_rot)" -gt "$r" ] && [ -n "$tt" ] && [[ "$tt" != *matNoi* ]] || return 1
  echo "  Wi-Fi máy ảo rớt giữa ca, làm lại một lần" >> "$KQ/b7_mang_rot.txt"; cho_toi 60 co_mang; noi_mot_luot $(($1 + 1))
}
so_lop() { adb shell dumpsys activity activities > "$TAM/lop"; grep -cE 'Hist +#.*CustomTab' "$TAM/lop"; }
tren_cung() { adb shell dumpsys activity activities | grep -E 'topResumedActivity|mResumedActivity' > "$TAM/tren"; grep -q "$1" "$TAM/tren"; }
# Khách vuốt bỏ App khỏi danh sách gần đây, trình duyệt còn sống (nó đang giữ trang khác). `mo_moi` luôn tắt cả trình duyệt nên không thấy cảnh này (soát vòng 2: Android 8 mất nối hẳn).
vuot_bo() { p_td=$(pid $TD); p_goi=$(pid $GOI); GIU_TD=1 dong_app; echo "  vuốt bỏ App: phần riêng $p_goi → $(pid $GOI), trình duyệt $p_td → $(pid $TD)"; }
con_td() { [ -n "$p_td" ] && [ "$(pid $TD)" = "$p_td" ]; }
app_da_tat() { [ "$(pid $GOI)" != "$p_goi" ]; }
# Nghe máy phát của Android trong lúc đợi báo: mỗi nửa giây ghi các máy phát tiếng thông báo đang chạy. Tiếng của khách dài 6 giây, chuông thường ngắn hơn nhiều.
nghe_phat() { TEP_PHAT="$KQ/b7_phat_$1.txt"; adb shell 'while :; do dumpsys audio | grep -E "state:started.*usage=(USAGE_NOTIFICATION|5) " | sed "s/^/$(date +%s) /"; sleep 0.5; done' > "$TEP_PHAT" 2>/dev/null & PHAT=$!; }   # nghe_phat <tên lần đo>
phat_dai() { kill "$PHAT" 2>/dev/null; [ "$(awk '{print $1}' "$TEP_PHAT" | sort -u | wc -l)" -ge 5 ]; }   # có tiếng ở ít nhất 5 giây khác nhau
thoat_lui() { local i; for i in 1 2 3 4 5 6; do adb shell input keyevent KEYCODE_BACK; sleep 2; tren_cung "$TD" || return 0; done; return 1; }
# Hai cảnh khách gặp hằng ngày mà bài trước không thấy vì luôn tắt trình duyệt trước khi mở lại. KHÔNG tắt trình duyệt ở đây.
# Lần đầu ra nền sau khi đặt tiếng Việt, Android tắt trình duyệt một lần: gặp vậy thì làm lại cảnh
canh_lui() { local l; for l in 1 2; do p_lui=$(pid $TD); thoat_lui; sleep 3; mo_app; sleep 10; [ "$(pid $TD)" = "$p_lui" ] && break; done; sang /kehoach; sleep 7; }            # bấm Lùi thoát, mở lại, rồi tải trang lần hai
may_ve() { adb shell ps -A | tr -d '\r' | grep "$TD:sandboxed_process" | awk '{print $2}' | sort; }   # các tiến trình vẽ trang
canh_het_bo_nho() { sang /kehoach; ve_nha; may_ve > "$TAM/ve1"; timeout 40 node --experimental-websocket thu/sap_trang.js; sleep 3; may_ve > "$TAM/ve2"; comm -23 "$TAM/ve1" "$TAM/ve2" | wc -l > "$TAM/sap"; echo "  tiến trình vẽ trang bị dọn: $(cat "$TAM/sap")"; mo_app; sleep 5; cho_toi 40 la 'document.readyState' '"complete"' || cham_chu 'Tải lại|Reload' 5; sleep 8; }   # App nằm nền, máy dọn trang; quay lại thì trình duyệt tự tải lại
# Thông báo đơn do web hiện (service worker) phải ra dưới tên App. Trả tên gói đứng tên.
ai_bao_don() { adb shell dumpsys notification --noredact > "$KQ/b7_don.txt"; python3 -c 'import re,sys; s=open(sys.argv[1],errors="replace").read(); print(next((re.search(r"pkg=(\S+)",k).group(1) for k in re.split(r"NotificationRecord\(",s)[1:] if sys.argv[2] in k.split("NotificationRecord(")[0] and re.search(r"pkg=(\S+)",k)),"khong"))' "$KQ/b7_don.txt" "$1"; }
# Trình duyệt chưa coi trang là được phép thì xin như khách bấm. Chỉ xin ở bản 1.0.1: nâng xong phải còn nguyên, không phải xin lại.
xin_tb() { [ "$(web 'thongBao()')" = '"thong bao granted"' ] || { web '(setTimeout(() => Notification.requestPermission(), 100), 1)'; cham_chu 'Cho phép|Allow' 15; sleep 3; }; }
nang_luc() { ( for _ in $(seq 1 12); do adb emu geo fix 105.85 21.03; sleep 2; done ) >/dev/null 2>&1 & { QUYEN=geolocation web 'nangLuc()'; web 'thongBao()'; } | tr '\n' ' '; }   # hỏi quyền thông báo ở lần nối khác: cho sẵn một quyền là trình duyệt coi mọi quyền còn lại là bị từ chối

echo "  SDK $SDK · $TD $(adb shell dumpsys package $TD | grep -m1 versionName | tr -d '\r ')"
adb uninstall $GOI; adb install -r -g app-cu.apk; chrome_gia "--remote-allow-origins=*"; adb logcat -G 8M; adb logcat -c; nghe; noi_lai_web
for q in ACCESS_FINE_LOCATION ACCESS_COARSE_LOCATION; do adb shell pm grant $TD android.permission.$q; done; adb shell settings put secure location_mode 3
kiem "máy đang có bản 1.0.1 (đối chứng)" ban_cu
kiem "bản 1.0.1 + web hôm nay: mở được" mo_moi
kiem "bản 1.0.1: đăng nhập" vao; web 'gieo(90)'; sleep 3; sang /trangchu; sleep 5
VIEC=$(web 'viecLuu()'); WEB_CU=$(web 'banWeb()'); echo "  việc đã lưu: $VIEC"
kiem "có việc đã lưu trước khi nâng (đối chứng)" bash -c "[[ '$VIEC' == *'Viec that 1'*'Viec that 2'* ]]"
xin_tb; LUC_CU=$(nang_luc); web 'baoDon("Don thu cu")'; sleep 4; DON_CU=$(ai_bao_don 'Don thu cu'); echo "  1.0.1: $LUC_CU · đơn do $DON_CU báo"; chup b7_ban_cu

doi_web moi
kiem "web lên bản mới, App vẫn 1.0.1: mở được" mo_moi; sleep 6; kiem "đúng là web mới (đối chứng)" eval '[ -n "$WEB_CU" ] && [ "$(web "banWeb()")" != "$WEB_CU" ]'
kiem "App 1.0.1 + web mới: còn đăng nhập, còn việc" la 'viecLuu()' "$VIEC"
sang /kehoach; sleep 7; kiem "App 1.0.1 + web mới: không hiện gì mới" la '[location.pathname, dau(), dai()]' '["/kehoach",null,""]'; cho_toi 40 da_ve; chup b7_cu_web_moi; ve_nha

kiem "nâng lên bản mới (cài đè, không xoá)" adb install -r $NANG
kiem "bản mới có phần nhắc việc" co_phan_rieng
# Trang mở từ bản 1.0.1 còn nằm nền: chạm biểu tượng thì Android chỉ đưa trang đó ra, phần riêng chưa được gọi. App phải chạy như 1.0.1; đóng App mở lại là có nhắc.
sleep 5; mo_app; sleep 8; kiem "nâng lúc trang còn nằm nền: chạm biểu tượng là vào App" cho_toi 60 la 'document.querySelectorAll(".phone").length' 1; la 'viecLuu()' "$VIEC" || echo "  việc lúc này: $(web 'viecLuu()')"; echo "  nâng lúc trang còn nằm nền: dấu nối $(web 'dau()')"
kiem "đóng App mở lại sau khi nâng" mo_moi; sleep 5
kiem "nâng xong: còn đăng nhập, còn đủ việc" la 'viecLuu()' "$VIEC"
kiem "nâng xong: web nối được với phần riêng" cho_toi 60 la 'dau()' '"1"'
kiem "nâng xong: nhắc tự sang máy, khách không phải làm gì" cho_toi 60 so_co 'Viec that 1'
kiem "nâng xong: chuông của khách tự sang máy" cho_toi 60 co_tieng
if ! la 'dau()' '"1"'; then echo "  DỪNG SỚM: không nối được thì các ca nhắc chắc chắn hỏng, chưa chạy"; adb logcat -d > "$KQ/b7_logcat.txt"; chup b7_khong_noi; kill "$NGHE"; ket; exit 1; fi
# Ngôn ngữ riêng của trình duyệt (bài thử đặt) làm Android 13 đến 15 tắt trình duyệt mỗi lần ra nền: bỏ đi mới giữ được nó sống
adb shell cmd locale set-app-locales $TD --locales "" 2>/dev/null; mo_moi; sleep 5
canh_lui; kiem "bấm Lùi rồi mở lại: trình duyệt không bị tắt (đối chứng)" [ -n "$p_lui" -a "$(pid $TD)" = "$p_lui" ]
kiem "bấm Lùi, mở lại, tải trang lần hai: việc mới sang máy" noi_ngay 70; cho_toi 40 da_ve; chup b7_sau_lui
canh_het_bo_nho; kiem "máy dọn trang đang nằm nền (đối chứng)" [ "$(cat "$TAM/sap")" -ge 1 ]; cho_toi 40 da_ve; chup b7_sau_don
kiem "máy dọn trang rồi quay lại: việc mới sang máy" noi_duoc 73; echo "  nối: $(cat "$TAM/noi")"
# Chạm lời nhắc THẬT, xuất phát từ màn khác: bài cũ đứng sẵn ở Kế hoạch rồi hỏi "có ở Kế hoạch không" nên lúc nào cũng xanh
sang /trangchu; sleep 5; n=$(so_lan_bao); web 'gieo(2)'; kiem "App đang mở ở Trang chủ: tới giờ máy vẫn báo" cho_toi 330 bao_moi "$n"; kiem "vẫn đang ở Trang chủ (đối chứng)" la 'location.pathname' '"/trangchu"'
LOP=$(so_lop); adb shell cmd statusbar expand-notifications; sleep 3; cham_chu 'Viec that 1'
kiem "chạm lời nhắc lúc App đang mở: vào đúng màn, hiện bảng việc" cho_toi 60 la 'location.pathname + document.querySelectorAll(".nv-luu").length' '"/kehoach1"'; kiem "chạm lời nhắc lúc App đang mở: khách nhìn thấy đúng bảng đó" cho_toi 60 thay_nut 'Gõ tên việc cần nhắc'; chup b7_cham_luc_mo
kiem "chạm lời nhắc lúc App đang mở: trang không chồng thêm lớp" [ "$LOP" -ge 1 -a "$(so_lop)" -eq "$LOP" ]; echo "  số lớp trang: $LOP → $(so_lop)"
kiem "chạm lời nhắc lúc App đang mở: việc mới sang máy" noi_ngay 76

sang /trangchu; sleep 3; LUC_MOI=$(nang_luc); web 'baoDon("Don thu moi")'; sleep 4; DON_MOI=$(ai_bao_don 'Don thu moi'); echo "  bản mới: $LUC_MOI · đơn do $DON_MOI báo"
kiem "vị trí lấy được (đối chứng)" bash -c "[[ '$LUC_CU' == *'co 21.03'* ]]"
kiem "vị trí, vân tay, thông báo, cách hiện: y như 1.0.1" [ -n "$LUC_CU" -a "$LUC_MOI" = "$LUC_CU" ]
kiem "thông báo đơn vẫn hiện, đứng tên y như 1.0.1" [ "$DON_CU" != khong -a "$DON_MOI" = "$DON_CU" ]

kiem "mở lại App, có nối" eval "mo_moi && sang_may 95"; n=$(so_lan_bao); kiem "đặt việc 3 phút nữa: sang máy (đối chứng)" sang_may 3; vuot_bo; nghe_phat 1; bao_viec "$n" 400 "đóng App"; adb shell dumpsys audio > "$KQ/b7_audio.txt"; sleep 9
kiem "đóng App: máy phát đúng tiếng dài của khách" phat_dai; echo "  máy phát: $(awk '{print $1}' "$TEP_PHAT" | sort -u | tr '\n' ' ')"
[ "$SDK" -ge 26 ] && kiem "báo bằng nhóm chuông của khách" tb_viec 'channel=tqd_tieng_tthu'
adb shell cmd statusbar expand-notifications; sleep 3; chup b7_thong_bao; cham_chu 'Viec that 1'
kiem "chạm lời nhắc: mở đúng ngày, hiện bảng việc" cho_toi 90 la 'location.pathname + document.querySelectorAll(".nv-luu").length' '"/kehoach1"'; kiem "chạm lời nhắc: khách nhìn thấy đúng bảng đó" cho_toi 60 thay_nut 'Gõ tên việc cần nhắc'; kiem "chạm lời nhắc: màn vẽ xong" cho_toi 40 da_ve; chup b7_cham_mo
kiem "đóng App rồi mở bằng lời nhắc: việc mới sang máy" noi_ngay 80
kiem "mở lại App lần nữa" mo_moi; vuot_bo; mo_app; sleep 10; kiem "vuốt bỏ App: phần riêng đã tắt, trình duyệt còn sống (đối chứng)" eval 'app_da_tat && con_td'
sang /kehoach; kiem "vuốt bỏ App rồi mở lại: việc mới sang máy" noi_ngay 83
canh_lui_tat() { sang /kehoach; thoat_lui; sleep 3; p_goi=$(pid $GOI); adb shell am broadcast -n $GOI/.TatThu; sleep 8; echo "  Lùi rồi máy tắt phần riêng: $p_goi → $(pid $GOI)"; mo_app; sleep 10; sang /kehoach; sleep 5; }
canh_lui_tat; kiem "bấm Lùi thoát: phần riêng đã bị tắt (đối chứng)" app_da_tat; kiem "bấm Lùi thoát, máy tắt phần riêng, mở lại: việc mới sang máy" noi_ngay 86
# Máy tắt phần riêng lúc trang đang mở: Android 9 trở lên thì Chrome gọi nó dậy, phải dùng lại đúng mã phiên của trang
tat_rieng() { p_goi=$(pid $GOI); adb shell am broadcast -n $GOI/.TatThu; sleep 10; echo "  máy tắt phần riêng lúc trang đang mở: $p_goi → $(pid $GOI)"; }
if [ "$SDK" -ge 28 ]; then tat_rieng; kiem "máy tắt phần riêng lúc trang đang mở: đã tắt thật (đối chứng)" app_da_tat; kiem "máy tắt phần riêng lúc trang đang mở: việc mới sang máy" noi_ngay 88; fi
vuot_bo; mo_app; sleep 10; sang /taikhoan; kiem "vuốt bỏ App rồi mở lại: bấm Đăng xuất" cho_toi 30 la 'bamChu("Đăng xuất")' '"ok"'; kiem "vuốt bỏ App rồi mở lại, đăng xuất: máy sạch cả nhắc lẫn chuông" cho_toi 60 may_sach
kiem "đăng nhập lại" vao

kiem "mở lại App" mo_moi; n=$(so_lan_bao); web 'gieo(4)'; sleep 6; ve_nha
adb shell dumpsys battery unplug; adb shell input keyevent KEYCODE_SLEEP; sleep 2; adb shell dumpsys deviceidle force-idle deep
kiem "máy đang ngủ sâu (đối chứng)" bash -c "adb shell dumpsys deviceidle | grep -qE 'mState=IDLE( |$)'"
# Android 11 trở xuống: ngủ sâu thì mỗi App chỉ được gọi dậy một lần trong 9 phút, mà vừa có lời nhắc trước đó
TRE_CU=$TRE_CHO; [ "$SDK" -lt 31 ] && TRE_CHO=560000; bao_viec "$n" 860 "máy ngủ sâu"; TRE_CHO=$TRE_CU
adb shell dumpsys deviceidle unforce; adb shell dumpsys battery reset; adb shell input keyevent KEYCODE_WAKEUP; adb shell wm dismiss-keyguard; sleep 2

# Màn nhỏ, màn to, chữ to: không tràn ngang, dải nhắc không bị cắt. Rồi trả máy về như cũ.
khong_tran() { la 'tran()' '""'; }
# Màn thu nhỏ thì ảnh chụp và toạ độ chữ lệch nhau ở vài đời: chỉ xét chữ; cỡ màn thật xét cả ảnh
co_man() { # co_man <rộngxcao> <độ nét> <cỡ chữ> <tên>
  adb shell wm size "$1"; adb shell wm density "$2"; adb shell settings put system font_scale "$3"; sleep 4; NUT=co_chu; [ "$1" = 1080x2400 ] && NUT=thay_nut
  kiem "$4: mở được" mo_moi; sang /trangchu; sleep 10; kiem "$4: đã qua màn mở (đối chứng)" cho_toi 30 co_chu 'Tài khoản'; kiem "$4: Trang chủ không tràn" khong_tran; kiem "$4: Trang chủ vẽ xong" cho_toi 40 da_ve; chup "b7_$4_trang_chu"
  adb shell appops set $GOI SCHEDULE_EXACT_ALARM deny; sang /kehoach; web 'localStorage.removeItem("kh_an_dai_dung_gio")'; ve_nha; adb shell am force-stop $GOI; mo_app; sleep 3
  # Android 8: buộc dừng App là màn cũng mất, mở lại là có cửa mới ngay nên không có dải nào
  if [ "$SDK" -ge 29 ]; then kiem "$4: dải \"Bật lại\" hiện ở Kế hoạch" cho_toi 60 la 'dai()' '"matNoi"'; kiem "$4: nút \"Bật lại\" nằm trên màn" cho_toi 40 $NUT 'Bật lại'; sleep 5; else sang /kehoach; kiem "$4: buộc dừng App rồi mở lại là nối được ngay" sang_may $((100 + RANDOM % 60)); fi; kiem "$4: Kế hoạch không tràn, dải không bị cắt" khong_tran; kiem "$4: Kế hoạch vẽ xong" cho_toi 40 da_ve; chup "b7_$4_ke_hoach"; echo "  $4: $(web 'tran() + " · rộng " + innerWidth + " · chữ dải cao " + coChu()')"
}
co_man 720x1280 320 1.0 nho; co_man 720x1280 320 1.3 nho_chu_to; co_man 1080x2400 420 2.0 chu_rat_to; co_man 1600x2560 320 1.0 may_tinh_bang
kiem "phép đo tràn bắt được khối rộng quá màn (đối chứng)" eval '[[ "$(web "epTran()")" == *rộng* ]]'
adb shell appops set $GOI SCHEDULE_EXACT_ALARM default; adb shell wm size reset; adb shell wm density reset; adb shell settings put system font_scale 1.0; sleep 4

# Khởi động lại máy, không mở App.
kiem "mở lại App trước khi khởi động lại máy" mo_moi; sleep 5; n=$(so_lan_bao); kiem "việc đã sang máy trước khi khởi động lại (đối chứng)" sang_may 6; dong_app; adb logcat -d > "$KQ/b7_logcat.txt"
# Khởi động lại như khách làm (svc power reboot; đời cũ chỉ cho lệnh đó khi có quyền gốc, máy ảo google_apis có). `adb reboot` là tắt ngang như rút điện: Android 10 quên mất khách vừa dùng App nên giữ nhắc lại tới 10 phút (lượt 41a53bf)
# Android xếp App vào nhóm hay mở nào quanh lúc khởi động lại, và hẹn kiểu gì (Android 10 hay quên)
so_nhom() { adb shell dumpsys usagestats > "$KQ/b7_dung_$1.txt"; adb shell dumpsys alarm > "$KQ/b7_hen_$1.txt"; echo "  nhóm hay mở $1 khi khởi động lại: $(adb shell am get-standby-bucket $GOI 2>&1 | tail -1 | tr -d '\r') · $(grep "package=$GOI " "$KQ/b7_dung_$1.txt" | grep bucket | tail -1 | tr -d '\r' | sed 's/^ *//')"; }
boot_id() { adb shell cat /proc/sys/kernel/random/boot_id | tr -d '\r'; }; B1=$(boot_id)
so_nhom truoc; kill "$NGHE"; NGHE=; if [ "$SDK" -ge 30 ]; then adb shell svc power reboot; else adb root; sleep 3; adb wait-for-device; adb shell svc power reboot; fi; sleep 20; timeout 240 adb wait-for-device; nghe
da_len() { [ "$(adb shell getprop sys.boot_completed | tr -d '\r')" = 1 ]; }
kiem "máy lên lại" cho_toi 240 da_len; kiem "đã khởi động lại thật (đối chứng)" [ -n "$B1" -a "$(boot_id)" != "$B1" ]; kill "$NGHE" 2>/dev/null; adb logcat -G 8M; nghe
so_nhom sau; [ "$SDK" -ge 34 ] && TRE_CHO=320000
nghe_phat 2; bao_viec "$n" 700 "sau khi khởi động lại, không mở App"; adb shell dumpsys audio > "$KQ/b7_audio_2.txt"; sleep 9; kiem "sau khi khởi động lại: máy phát đúng tiếng dài của khách" phat_dai; echo "  máy phát: $(awk '{print $1}' "$TEP_PHAT" | sort -u | tr '\n' ' ')"; echo "  nhóm hay mở của App sau khi khởi động lại: $(adb shell am get-standby-bucket $GOI | tr -d '\r')"

noi_lai_web; adb shell input keyevent KEYCODE_WAKEUP; adb shell wm dismiss-keyguard
kiem "mở App sau khi khởi động lại: còn đăng nhập" eval 'mo_moi && cho_toi 60 la "localStorage.getItem(\"kh_token\")" "\"khach-thu\""'
kiem "nhắc và chuông còn trong máy (đối chứng)" cho_toi 60 co_tieng
sang /taikhoan; kiem "bấm Đăng xuất" cho_toi 30 la 'bamChu("Đăng xuất")' '"ok"'; kiem "đăng xuất: máy sạch cả nhắc lẫn chuông" cho_toi 60 may_sach
adb logcat -d -b main,system,crash > "$KQ/b7_logcat_2.txt"
echo "  bộ vẽ của trình duyệt sập: $(cat "$KQ/b7_logcat.txt" "$KQ/b7_logcat_2.txt" | grep -c "GPU process has crashed") lần"
kiem "App không chết, không treo lần nào" khong_chet "$KQ/b7_logcat.txt"; kiem "sau khi khởi động lại App không chết" khong_chet "$KQ/b7_logcat_2.txt"
kiem "nhật ký máy không có tên việc" bash -c "[ -s '$KQ/b7_logcat.txt' ] && ! grep -E 'TQD_' '$KQ/b7_logcat.txt' '$KQ/b7_logcat_2.txt' | grep -q 'Viec that'"

# Các bản đột biến: mỗi bản phá đúng một chỗ sửa của Bước 7, dựng lại đúng cảnh đã hỏng
CHROME=$(adb shell dumpsys package $TD | grep -m1 -oP 'versionName=\K\d+')
# Chrome từ bản 150 không bị lỗi mã phiên cũ nên không đối chứng được ở đó.
if [ "$CHROME" -lt 150 ]; then
  adb install -r app-db-phien.apk; kiem "ĐỘT BIẾN mã phiên cố định: vẫn chạy khi trình duyệt mới mở (đối chứng)" eval 'mo_moi && vao && sang_may 120'
  canh_lui; [ "$(pid $TD)" = "$p_lui" ]; TD_SONG=$?; mat_noi() { [ "$TD_SONG" = 0 ] && ! noi_ngay 124; }; kiem "ĐỘT BIẾN mã phiên cố định: bấm Lùi, mở lại, sang trang thứ hai là mất nối, bài thử bắt được" mat_noi
fi
if [ "$SDK" -ge 28 ]; then
  adb install -r app-db-quen_phien.apk; kiem "ĐỘT BIẾN quên mã phiên: vẫn chạy khi mới mở (đối chứng)" eval 'mo_moi && vao && sang_may 126'
  tat_rieng; quen() { app_da_tat && ! noi_ngay 128; }; kiem "ĐỘT BIẾN quên mã phiên: máy tắt phần riêng lúc trang đang mở là mất nối, bài thử bắt được" quen
  adb install -r app-db-xem_man.apk; mo_moi; vao; canh_lui_tat; noi_duoc 130; echo "  DÒ mã cũ của coManTrongMay, bấm Lùi thoát rồi máy tắt phần riêng: $(cat "$TAM/noi")"
fi
# DÒ, không tính đạt hỏng: đổi nền tối lúc App đang mở rồi sang hai trang liền (giới hạn đã biết ở hợp đồng mục 1)
adb install -r $NANG; mo_moi; vao; adb shell cmd uimode night yes; sleep 8; noi_duoc 140; echo "  DÒ đổi nền tối, trang thứ nhất: $(cat "$TAM/noi")"; sang /kehoach; sleep 5; noi_duoc 144; echo "  DÒ đổi nền tối, trang thứ hai: $(cat "$TAM/noi")"; adb shell cmd uimode night no; sleep 4

# Chrome có sẵn của đời máy cũ: quá cũ để nói chuyện với phần riêng (cần bản 115). App phải mở như 1.0.1, không vỡ, web không hiện dải nào.
ban_chrome() { adb shell dumpsys package com.android.chrome | grep -m1 -oP 'versionName=\K\d+'; }
if [ "$TD" != com.android.chrome ] && [ "$(ban_chrome)" -lt 115 ]; then
  adb shell pm enable com.android.chrome; adb shell cmd role add-role-holder android.app.role.BROWSER com.android.chrome; adb shell am force-stop $TD; adb shell pm disable-user --user 0 "$TD"
  TD=com.android.chrome; echo "  trình duyệt quá cũ: Chrome $(ban_chrome)"; mo_cu() { cai_roi_mo "$1"; sleep 25; }
  chrome_gia "--remote-allow-origins=*"; adb logcat -c; mo_cu app-cu.apk; chup b7_chrome_cu_ban_1_0_1; adb logcat -d > "$KQ/b7_chrome_cu_101.txt"
  chrome_gia "--remote-allow-origins=*"; adb logcat -c; so_tai=$(dem '.su=="tai"'); mo_cu $NANG; chup b7_chrome_cu_ban_moi
  kiem "trình duyệt quá cũ: trang web được tải thật" hon '.su=="tai"' "$so_tai"
  kiem "trình duyệt quá cũ: App mở ra trang trong trình duyệt" bash -c "adb shell dumpsys activity activities | grep -E 'topResumedActivity|mResumedActivity' | grep -q com.android.chrome"
  adb logcat -d > "$KQ/b7_chrome_cu.txt"; kiem "trình duyệt quá cũ: App không chết" khong_chet "$KQ/b7_chrome_cu.txt"
fi
[ ! -s "$KQ/b7_mang_rot.txt" ] || cat "$KQ/b7_mang_rot.txt"
kill "$NGHE"; adb forward --remove tcp:9222; ket
