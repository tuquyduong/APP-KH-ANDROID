# Hàm dùng chung cho mọi bài thử. Mỗi bài: source chung.sh, gọi dat / hong, cuối bài gọi ket.
GOI=com.tuquyduong.app
TD=${TRINH_DUYET:-com.android.chrome}   # trình duyệt đang thử; bản mới thì thu/chromium_moi.sh cài
DAT=0; HONG=0
dat()  { DAT=$((DAT+1));  echo "  ✓ $1"; }
hong() { HONG=$((HONG+1)); echo "  ✗ $1"; }
# kiem "<tên ca>" <lệnh…> : lệnh trả 0 là đạt
kiem() { local t="$1"; shift; if "$@" >/dev/null 2>&1; then dat "$t"; else hong "$t"; fi; }
# cho_toi <giây> <lệnh…> : đợi tới khi lệnh trả 0
cho_toi() { local h=$((SECONDS+$1)); shift; while [ $SECONDS -lt $h ]; do if "$@" >/dev/null 2>&1; then return 0; fi; sleep 2; done; return 1; }
chup() { adb exec-out screencap -p > "$KQ/$1.png" || true; }
# da_vao_app <tệp chữ trên màn>: đã qua màn mở (không còn nút "Bỏ qua") VÀ có thanh điều hướng của App web.
da_vao_app() { [ -s "$1" ] && ! grep -q 'text="Bỏ qua' "$1" && grep -q 'text="Trang chủ"' "$1" && grep -q 'text="Tài khoản"' "$1" && ! grep -qE 'text="Tài khoản"[^>]*bounds="\[0,0\]\[0,0\]"' "$1"; }
# Trang mất hết kiểu trình bày (tệp kiểu không tải được) thì chữ vẫn đủ mà thanh điều hướng không có chỗ trên màn: chưa phải vào App (ảnh b0_mo_lan_3 lượt d21b444).
# man_sang <ảnh thô>: màn đã vẽ xong. Máy ảo chậm có lúc chữ đã là Trang chủ mà màn vẫn tối (lượt 34f0c5c). Trang chủ ~230, màn mở ~20.
# Sáng mà trống trơn cũng chưa phải vẽ xong (ảnh b0_mo_lan_3 lượt 58e9071): Trang chủ có mấy chục màu, màn trống một hai màu.
# Ảnh màn chờ cũng sáng và nhiều màu ở giữa, nên chỉ đếm màu phần trên hình tròn (lượt 44efa23: nhận nhầm màn chờ, chụp ra màn trống).
man_sang() { [ "$(python3 thu/do_sang.py "$1")" -ge 150 ] && [ "$(python3 thu/do_sang.py "$1" mau)" -ge 15 ]; }
# cham_chu <nguyên chữ, nhiều cách thì ngăn bằng |> [giây]: đợi chữ hiện trên màn rồi chạm vào giữa nó
cham_chu() {
  local d h=$((SECONDS+${2:-20}))
  while [ $SECONDS -lt $h ]; do
    adb shell uiautomator dump /sdcard/cham.xml >/dev/null 2>&1; adb shell cat /sdcard/cham.xml > /tmp/cham.xml
    d=$(python3 -c 'import re,sys; m=re.search("(?:text|content-desc)=\"(?:"+sys.argv[1]+")\"[^>]*bounds=\"\\[(\\d+),(\\d+)\\]\\[(\\d+),(\\d+)\\]", open("/tmp/cham.xml").read()); a=[int(x) for x in m.groups()]; print((a[0]+a[2])//2,(a[1]+a[3])//2)' "$1" 2>/dev/null) && { adb shell input tap $d; return 0; }
    sleep 1
  done; return 1
}
# dung_trinh_duyet: trình duyệt đang thử là mặc định, Chrome có sẵn thì tắt. Bài Bước 7 kết thúc bằng cảnh trình duyệt quá cũ nên bài sau phải gọi lại.
dung_trinh_duyet() {
  [ "$TD" = com.android.chrome ] && return 0
  adb shell pm enable "$TD"; adb shell cmd role add-role-holder android.app.role.BROWSER "$TD"; adb shell pm disable-user --user 0 com.android.chrome
}
man_dang_mo() { adb shell dumpsys activity activities | grep -m1 -E 'topResumedActivity|mResumedActivity' | tr -d '\r'; }
# co_mang: máy ảo ra được Internet (có lượt máy ảo dựng lên mà không có mạng: 8539fc9)
co_mang() { [ "$(adb shell dumpsys connectivity | grep -c "&VALIDATED")" -gt 0 ]; }
# dat_chrome <cờ thêm…>: đưa Chrome về trạng thái mới tinh, CHỈ trên máy ảo. Gói thử ký bằng khoá debug nên Chrome không nhận là chủ trang:
# bỏ màn chào và coi trang này là của App.
dat_chrome() {
  adb shell pm clear $TD
  echo "_ --disable-fre --no-default-browser-check --no-first-run --disable-digital-asset-link-verification-for-url=\"https://tuquyduong.com\" $*" > /tmp/chrome-command-line
  adb push /tmp/chrome-command-line /data/local/tmp/chrome-command-line
  adb shell am set-debug-app --persistent $TD
  adb shell cmd locale set-app-locales $TD --locales vi-VN || true
  adb shell pm grant $TD android.permission.POST_NOTIFICATIONS
  adb shell am force-stop $TD
  sleep 10   # mở App ngay lúc này thì máy ảo có khi kẹt tiến trình Chrome ("start not valid", lượt 57949ea): App đứng ở màn chờ vì Android không gọi được Chrome
}
# khong_chet <tệp nhật ký máy>: App không sập và không treo lần nào
khong_chet() {
  [ -s "$1" ] || return 1
  local sap; sap=$(grep -A3 'FATAL EXCEPTION' "$1" | grep -c "Process: $GOI")   # đếm, không dùng grep -q sau ống: ống đứt giữa chừng thì xanh oan
  [ "$sap" -eq 0 ] && ! grep -q "ANR in $GOI" "$1"
}
ket() { echo "$TEN: $DAT đạt · $HONG hỏng"; [ "$HONG" -eq 0 ] && [ "$DAT" -gt 0 ]; }
