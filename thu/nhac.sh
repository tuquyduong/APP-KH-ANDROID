# Hàm chung cho các bài thử nhắc việc (từ Bước 3). Gọi sau thu/gia.sh.
NK="$KQ/${TEN,,}_nhac.txt"; : > "$NK"; NGHE=
nghe() { [ -n "$NGHE" ] && kill "$NGHE" 2>/dev/null; adb logcat -v epoch -s TQD_NHAC:V >> "$NK" 2>/dev/null & NGHE=$!; }
# Tệp nghe trực tiếp có lúc sót dòng (Android 8, lượt 37dd5fc: máy báo đúng giờ mà tệp không có): lấy thêm từ nhật ký máy, bỏ dòng trùng
ds_bao() { adb logcat -d -v epoch -s TQD_NHAC:V > "$TAM/nk" 2>/dev/null; cat "$NK" "$TAM/nk" | tr -d '\r' | grep ' bao id=' | sort -u | sort -n | tee "$TAM/bao"; }
so_lan_bao() { cat "$TAM/nk_giu" 2>/dev/null > "$TAM/tam"; ds_bao >/dev/null; cat "$TAM/tam" "$TAM/bao" | sort -u | sort -n > "$TAM/nk_giu"; wc -l < "$TAM/nk_giu"; }
bao_moi() { [ "$(so_lan_bao)" -gt "$1" ]; }                     # bao_moi <số lần trước>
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
dang_hien() { adb shell dumpsys notification --noredact > "$KQ/${TEN,,}_tb.txt"; grep -q "Viec thu $1\." "$KQ/${TEN,,}_tb.txt"; }
khong_hien() { ! dang_hien "$1" && [ -s "$KQ/${TEN,,}_tb.txt" ]; }
hen() { adb shell dumpsys alarm > "$KQ/${TEN,,}_hen.txt"; python3 thu/hen_toi_da.py < "$KQ/${TEN,,}_hen.txt"; }
so_hen() { [ "$(hen | cut -d' ' -f1)" = "$1" ]; }
so_co() { adb shell run-as $GOI cat no_backup/nhac_viec.json 2>/dev/null | grep -q "$1"; }
doc_so() { adb shell "run-as $GOI cat no_backup/nhac_viec.json && echo DOC_DUOC"; }
het_so() { local m; m=$(adb shell "run-as $GOI ls no_backup && echo DOC_DUOC"); [[ "$m" == *DOC_DUOC* && "$m" != *nhac_viec* ]]; }
so_khong_co() { local m; m=$(doc_so); [[ "$m" == *DOC_DUOC* && "$m" != *"$1"* ]]; }
ghi_so() { printf '%s' "$1" > "$TAM/so"; adb push "$TAM/so" /data/local/tmp/b3_so; adb shell "cat /data/local/tmp/b3_so | run-as $GOI sh -c 'mkdir -p no_backup; cat > no_backup/nhac_viec.json'"; }
# bao_kip <id> <giây hẹn trước> <lời>
bao_kip() { kiem "$3: có báo" cho_toi $(($2 * 7 / 4 + 40)) da_bao "$1"; kiem "$3: không sớm, trễ trong mức cho phép" dung_gio "$1" "$2"; echo "  ĐỘ TRỄ $3 (hẹn trước $2 giây): $(tre "$1") ms"; }
# Android 10 trở xuống xếp màn theo "stack", tên trong sổ cũng khác
bo_man_cu() { local t; for t in $(adb shell am stack list | tr -d '\r' | awk -v g="$GOI" '/^Stack id=/{split($2,a,"="); s=a[2]} index($0,g){print s}' | sort -u); do adb shell am stack remove "$t"; done; }
dong_app() { ve_nha; [ "$(adb shell getprop ro.build.version.sdk | tr -d '\r')" -ge 30 ] || bo_man_cu; for t in $(adb shell dumpsys activity activities | grep -oE 'Task\{[^}]*A=[0-9]+:'$GOI | grep -oE '#[0-9]+' | tr -d '#' | sort -u); do adb shell am stack remove "$t"; done; adb shell am kill $GOI; [ -n "${GIU_TD:-}" ] || adb shell am kill $TD; sleep 3; }   # GIU_TD=1: khách vuốt bỏ App mà trình duyệt còn sống
cua_moi() { local t; t=$(dem '.su=="co_cua"'); "$@"; cho_toi 90 hon '.su=="co_cua"' "$t"; }
