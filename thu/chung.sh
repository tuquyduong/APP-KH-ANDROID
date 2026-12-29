# Hàm dùng chung cho mọi bài thử. Mỗi bài: source chung.sh, gọi dat / hong, cuối bài gọi ket.
GOI=com.tuquyduong.app
DAT=0; HONG=0
dat()  { DAT=$((DAT+1));  echo "  ✓ $1"; }
hong() { HONG=$((HONG+1)); echo "  ✗ $1"; }
# kiem "<tên ca>" <lệnh…> : lệnh trả 0 là đạt
kiem() { local t="$1"; shift; if "$@" >/dev/null 2>&1; then dat "$t"; else hong "$t"; fi; }
# cho_toi <giây> <lệnh…> : đợi tới khi lệnh trả 0
cho_toi() { local h=$((SECONDS+$1)); shift; while [ $SECONDS -lt $h ]; do if "$@" >/dev/null 2>&1; then return 0; fi; sleep 2; done; return 1; }
chup() { adb exec-out screencap -p > "$KQ/$1.png" || true; }
# da_vao_app <tệp chữ trên màn>: đã qua màn mở (không còn nút "Bỏ qua") VÀ có thanh điều hướng của App web.
da_vao_app() { [ -s "$1" ] && ! grep -q 'text="Bỏ qua' "$1" && grep -q 'text="Trang chủ"' "$1" && grep -q 'text="Tài khoản"' "$1"; }
man_dang_mo() { adb shell dumpsys activity activities | grep -m1 -E 'topResumedActivity|mResumedActivity' | tr -d '\r'; }
ket() { echo "$TEN: $DAT đạt · $HONG hỏng"; [ "$HONG" -eq 0 ] && [ "$DAT" -gt 0 ]; }
