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
man_dang_mo() { adb shell dumpsys activity activities | grep -m1 -E 'topResumedActivity|mResumedActivity' | tr -d '\r'; }
ket() { echo "$TEN: $DAT đạt · $HONG hỏng"; [ "$HONG" -eq 0 ] && [ "$DAT" -gt 0 ]; }
