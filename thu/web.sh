# Lái App web THẬT chạy trong App, khách giả (Bước 6, 7). Gọi sau thu/gia.sh, thu/nhac.sh.
web() { timeout 40 node --experimental-websocket thu/lai_web.js "$1" 2>> "$KQ/${TEN,,}_lai.txt"; }
la()  { [ "$(web "$1")" = "$2" ]; }              # la '<biểu thức>' '<kết quả dạng JSON>'
ds_tieng() { adb shell "run-as $GOI ls no_backup/tieng 2>/dev/null; echo DOC_DUOC" | tr -d '\r' | sort | tr '\n' ' '; }
co_tieng() { [ "$(ds_tieng)" = 'DOC_DUOC tqd_tieng_tthu ' ]; }
het_tieng() { [ "$(ds_tieng)" = 'DOC_DUOC ' ]; }
may_sach() { het_so && het_tieng; }
tb_viec() { adb shell dumpsys notification --noredact > "$KQ/${TEN,,}_tb.txt"; grep -q "$1" "$KQ/${TEN,,}_tb.txt"; }
# Trình duyệt ghi kho xuống máy khi App ra nền; tắt ngang sớm hơn thì mất việc vừa lưu (lượt ff54afc, 41a53bf). Khách tắt App cũng luôn đi qua màn chính.
mo_moi() { if [ -n "$(pid $TD)" ]; then ve_nha; sleep 20; fi; adb shell am force-stop $TD; adb shell am force-stop $GOI; mo_app; cho_toi 90 la 'document.querySelectorAll(".phone").length' 1; }
sang() { web "den('$1')"; sleep 4; cho_toi 60 la 'document.readyState' '"complete"'; }   # đi tới một màn, tải trang mới như khách mở liên kết
vao() { web "dangNhapThu('${1:-khach-thu}')"; sleep 4; cho_toi 60 la '!!localStorage.getItem("kh_chu")' true; }
da_ve() { adb exec-out screencap > "$TAM/ve.raw" && [ "$(python3 thu/do_sang.py "$TAM/ve.raw")" -ge 150 ] && [ "$(python3 thu/do_sang.py "$TAM/ve.raw" mau)" -ge 8 ]; }   # máy ảo vẽ chậm: chữ đã có mà màn còn trắng hoặc đen (đo 60 ảnh lượt eeab3e5: màn trống 1 màu, Kế hoạch ít nhất 15)
co_chu() { adb shell uiautomator dump /sdcard/co.xml && adb shell cat /sdcard/co.xml > "$TAM/co.xml" && grep -q "$1" "$TAM/co.xml"; }
# thay_nut '<chữ trên nút>': nút có thật trên ẢNH màn hình, không chỉ có trong trang
thay_nut() { adb shell uiautomator dump /sdcard/nut.xml && adb shell cat /sdcard/nut.xml > "$TAM/nut.xml" && adb exec-out screencap > "$TAM/nut.raw" && python3 thu/thay_nut.py "$TAM/nut.xml" "$TAM/nut.raw" "$1"; }
# Việc khách vừa đặt có sang tới máy không: đặt việc ở giờ khác, giờ trong sổ của máy phải đổi theo.
moc_so() { doc_so | grep -oP '"moc":\K\d+' | sort | tr '\n' ' '; }
moc_doi() { local m; m=$(moc_so); [ -n "$m" ] && [ "$m" != "$1" ]; }
sang_may() { local c l; for l in 1 2 3; do c=$(moc_so); [ -n "$c" ] && break; sleep 2; done; [ -n "$c" ] || ! so_co Viec || return 1; web "gieo($1)" >/dev/null; cho_toi 25 moc_doi "$c"; }
tren_cung() { adb shell dumpsys activity activities | grep -E 'topResumedActivity|mResumedActivity' > "$TAM/tren"; grep -q "$1" "$TAM/tren"; }
