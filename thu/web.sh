# Lái App web THẬT chạy trong App, khách giả (Bước 6, 7). Gọi sau thu/gia.sh, thu/nhac.sh.
web() { timeout 40 node --experimental-websocket thu/lai_web.js "$1" 2>> "$KQ/${TEN,,}_lai.txt"; }
la()  { [ "$(web "$1")" = "$2" ]; }              # la '<biểu thức>' '<kết quả dạng JSON>'
ds_tieng() { adb shell "run-as $GOI ls no_backup/tieng 2>/dev/null; echo DOC_DUOC" | tr -d '\r' | sort | tr '\n' ' '; }
co_tieng() { [ "$(ds_tieng)" = 'DOC_DUOC tqd_tieng_tthu ' ]; }
het_tieng() { [ "$(ds_tieng)" = 'DOC_DUOC ' ]; }
may_sach() { het_so && het_tieng; }
tb_viec() { adb shell dumpsys notification --noredact > "$KQ/${TEN,,}_tb.txt"; grep -q "$1" "$KQ/${TEN,,}_tb.txt"; }
# Trình duyệt ghi kho xuống máy khi App ra nền; tắt ngang sớm hơn thì mất việc vừa lưu (lượt ff54afc, 41a53bf). Khách tắt App cũng luôn đi qua màn chính.
mo_moi() { if [ -n "$(pid $TD)" ]; then ve_nha; sleep 10; fi; adb shell am force-stop $TD; adb shell am force-stop $GOI; mo_app; cho_toi 90 la 'document.querySelectorAll(".phone").length' 1; }
sang() { web "den('$1')"; sleep 4; cho_toi 60 la 'document.readyState' '"complete"'; }   # đi tới một màn, tải trang mới như khách mở liên kết
vao() { web 'dangNhapThu()'; sleep 4; cho_toi 60 la '!!localStorage.getItem("kh_chu")' true; }
