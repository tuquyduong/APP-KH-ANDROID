#!/usr/bin/env bash
# Bước 7 — thử tổng trên từng đời Android: nâng từ 1.0.1 không mất gì, nhắc vẫn báo khi đóng App / ngủ sâu / khởi động lại, màn nhỏ to, chữ to, trình duyệt quá cũ. Máy chủ và khách là giả.
set -uo pipefail
cd "$(dirname "$0")/.."; KQ="${1:?}"; . thu/chung.sh; TEN=BUOC_7
export WEB_THAT=$PWD/web-dang-chay; doi_web() { ln -sfn "web-$1" "$WEB_THAT"; }; doi_web cu
. thu/gia.sh; . thu/nhac.sh; . thu/web.sh
SDK=$(adb shell getprop ro.build.version.sdk | tr -d '\r')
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
noi_ngay() { sang /kehoach; sleep 5; sang_may "$1"; }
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

# NHÁNH DÒ: lặp cảnh "vuốt bỏ App rồi mở lại" (đỏ 1 lần ở Android 16, lượt 05b3cb7), in nhật ký từng vòng. Không sửa mã App.
doi_web moi; echo "  SDK $SDK · $TD $(adb shell dumpsys package $TD | grep -m1 versionName | tr -d '\r ')"
adb uninstall $GOI; adb install -r -g app-thu.apk; chrome_gia "--remote-allow-origins=*"; adb logcat -G 8M; adb logcat -c; nghe; noi_lai_web
kiem "mở được" mo_moi; kiem "đăng nhập" vao; adb shell cmd locale set-app-locales $TD --locales "" 2>/dev/null; mo_moi; sleep 5; sang /kehoach; sleep 5
kiem "nối được lúc đầu (đối chứng)" sang_may 60
for v in $(seq 1 18); do
  mo_moi; LUC=$(adb shell date '+%m-%d\ %H:%M:%S.000' | tr -d '\r'); vuot_bo; mo_app | grep -E 'LaunchState|Status'; sleep 10; sang /kehoach
  : > "$KQ/buoc_7_lai.txt"; TRUOC=$(moc_so)
  if noi_ngay $((60 + v * 7)); then dat "vòng $v: việc mới sang máy"; else
    hong "vòng $v: việc mới KHÔNG sang máy"; echo "    sổ trước: $TRUOC · sổ sau: $(moc_so)"; echo "    lỗi lái web:"; sed 's/^/      /' "$KQ/buoc_7_lai.txt"
    echo "    web: $(web '[location.pathname, document.visibilityState, dau(), dai(), viecLuu()]')"; tren_cung "$TD"; sed 's/^/    trên cùng: /' "$TAM/tren"; chup "b7_do_$v"
    adb shell "logcat -d -v time -T '$(echo $LUC | tr -d '\\')'" > "$KQ/b7_do_$v.txt"
    echo "    nhật ký:"; grep -E 'TQD_|cr_PostMessage|cr_CustomTab|ChildProcessDisconnected|am_kill|has died|Force stopp|Killing' "$KQ/b7_do_$v.txt" | cut -c1-200 | tail -60 | sed 's/^/      /'
    sleep 20; if sang_may $((62 + v * 7)); then echo "    đợi thêm 20 giây rồi đặt lại: ĐƯỢC"; else noi_duoc $((64 + v * 7)); echo "    đặt lại vẫn không: $(cat "$TAM/noi")"; fi
  fi
done
adb logcat -d > "$KQ/b7_logcat.txt"; kill "$NGHE"; ket
