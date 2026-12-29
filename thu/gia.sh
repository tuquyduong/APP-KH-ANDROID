# Trang giả + máy chủ giả, dùng chung từ Bước 1. Gọi sau khi đã source chung.sh và đặt KQ. Không đụng web thật.
CONG=8443; KET="$KQ/${TEN,,}_ket.jsonl"; TAM=$(mktemp -d); : > "$KET"
openssl req -x509 -newkey rsa:2048 -nodes -days 2 -subj /CN=thu -keyout "$TAM/k" -out "$TAM/c" 2>/dev/null
node thu/gia/may_chu.js $CONG "$KET" "$TAM/k" "$TAM/c" > "$KQ/${TEN,,}_may_chu.txt" 2>&1 & MAY=$!
trap 'kill $MAY 2>/dev/null; adb shell svc wifi enable; adb shell svc data enable; adb shell settings put system user_rotation 0; rm -rf "$TAM"' EXIT

co()   { jq -se "any(.[]; $1)" "$KET"; }                       # co '<điều kiện jq>': đã có dòng kết quả như vậy
dem()  { jq -s "map(select($1)) | length" "$KET"; }
hon()  { [ "$(dem "$1")" -gt "$2" ]; }                         # hon '<điều kiện>' <số>: đã có nhiều hơn số đó
dat_lenh() { curl -sk "https://localhost:$CONG/dat?ca=$1" >/dev/null; }   # nhờ trang giả làm một việc
mo_app() { adb shell am start -W -n $GOI/.LauncherActivity; }
# cai_roi_mo <tệp gói>: cài đè rồi mở mới hoàn toàn (buộc dừng cả Chrome, không thì màn Chrome cũ còn nằm đó và phần riêng không chạy)
cai_roi_mo() { adb install -r -g "$1"; adb shell am force-stop $TD; adb shell am force-stop $GOI; mo_app; }
cham_noi_lai() { adb shell input tap 540 1210; }   # nút "Nối lại máy" trên trang giả
ve_nha() { adb shell input keyevent KEYCODE_HOME; sleep 5; }
pid()  { adb shell pidof "$1" | tr -d '\r'; }
# ca <tên trong trang giả> <lời>: trang giả báo đủ 100 tin cả hai chiều
ca()   { kiem "$2: đủ 100 tin mỗi chiều, đúng thứ tự" cho_toi 90 co ".su==\"xong\" and .ca==\"$1\" and .du"; }
# Chrome mới tinh, mọi địa chỉ thử trỏ về máy chủ giả
chrome_gia() { dat_chrome --ignore-certificate-errors "--host-resolver-rules=\"MAP tuquyduong.com 10.0.2.2:$CONG, MAP trang-la.test 10.0.2.2:$CONG\"" "$@"; }
