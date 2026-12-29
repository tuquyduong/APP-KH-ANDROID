#!/usr/bin/env bash
# Bước 5 — chuông của bạn: nhắc kêu đúng tiếng khách ghi âm, đủ số lần, kể cả khi App đã đóng; xoá tiếng thì về chuông thường; im lặng thì theo máy.
set -uo pipefail
cd "$(dirname "$0")/.."; KQ="${1:?}"; . thu/chung.sh; TEN=BUOC_5
. thu/gia.sh; . thu/nhac.sh
tieng() { dat_lenh "$1"; cho_toi "${2:-90}" co ".su==\"tieng\" and .ca==\"$1\""; }
tra_tieng() { [ "$(jq -s "map(select(.su==\"tieng\" and .ca==\"$1\")) | last | $2" "$KET")" = true ]; }
lam() { tieng "$1" "${3:-90}" && tra_tieng "$1" "$2"; }
ds_tieng() { adb shell "run-as $GOI ls no_backup/tieng 2>/dev/null; echo DOC_DUOC" | tr -d '\r' | sort | tr '\n' ' '; }
con_tieng() { [ "$(ds_tieng)" = "DOC_DUOC $*${1:+ }" ]; }
# Máy phát của Android đã phát bao nhiêu lần tiếng thông báo dài từ N giây. Tiếng thử dài 6 giây, chuông thường của máy ngắn hơn nhiều.
phat() { adb shell dumpsys audio > "$KQ/b5_audio.txt"; python3 thu/phat_tieng.py < "$KQ/b5_audio.txt" | awk -v n="$1" '$1 >= n' | wc -l; }
phat_them() { [ "$(($(phat "$1") - $2))" -eq "$3" ]; }   # phat_them <từ mấy giây> <số lần trước đó> <đúng mấy lần nữa>
nhom_cua() { dang_hien "$1"; python3 -c 'import re,sys; s=open(sys.argv[1]).read(); m=[k for k in re.split(r"NotificationRecord\(", s)[1:] if "Viec thu "+sys.argv[2]+"." in k]; print(re.search(r"channel=(\S+)", m[0]).group(1) if m else "")' "$KQ/${TEN,,}_tb.txt" "$1"; }
mot_thong_bao() { dang_hien "$1"; [ "$(grep -oE "NotificationRecord\(0x[0-9a-f]+: pkg=$GOI " "$KQ/${TEN,,}_tb.txt" | sort -u | wc -l)" = 1 ]; }
nhom_con() { adb shell dumpsys notification --noredact > "$KQ/${TEN,,}_tb.txt"; grep -E "NotificationChannel\{mId='$1.*mDeleted=false" "$KQ/${TEN,,}_tb.txt"; }
het_nhom() { ! nhom_con "$1" && [ -s "$KQ/${TEN,,}_tb.txt" ]; }
keu_lai() { grep -c " keu_lai id=$1 " "$NK"; }
da_keu_lai() { [ "$(keu_lai "$1")" -ge "${2:-1}" ]; }
gat_bo() {
  adb shell cmd statusbar expand-notifications; sleep 2; adb shell uiautomator dump /sdcard/b5.xml; adb pull /sdcard/b5.xml "$KQ/b5_gat.xml"; chup "b5_gat_$1"
  local d; d=$(python3 -c 'import re,sys; m=re.search(r"text=\"Viec thu "+sys.argv[2]+r"\.\"[^>]*bounds=\"\[(\d+),(\d+)\]\[(\d+),(\d+)\]", open(sys.argv[1]).read()); a=[int(x) for x in m.groups()]; print((a[1]+a[3])//2)' "$KQ/b5_gat.xml" "$1") && adb shell input swipe 250 "$d" 1050 "$d" 150
  sleep 2; adb shell cmd statusbar collapse; khong_hien "$1"
}

adb install -r -g app-thu.apk; chrome_gia --autoplay-policy=no-user-gesture-required; adb shell am force-stop $GOI; adb shell cmd audio set-ringer-mode NORMAL; adb logcat -c; nghe
kiem "web nhận được cửa" cua_moi mo_app
kiem "lưu tiếng 6 giây do trình duyệt ghi: máy nhận" lam tieng.a.luu.motx6 '.tra.am_thanh=="tqd_tieng_mot"'
if ! tra_tieng tieng.a.luu.motx6 '.tra.am_thanh=="tqd_tieng_mot"'; then echo "  DỪNG SỚM: máy chưa nhận tiếng thì các ca sau chắc chắn hỏng, chưa chạy: $(jq -sc 'map(select(.su=="tieng"))|last' "$KET")"; kill "$NGHE"; ket; exit 1; fi
kiem "báo đúng số giây" tra_tieng tieng.a.luu.motx6 '.tra.giay>=6 and .tra.giay<=7'
kiem "tiếng dài 25 giây, gửi nhiều phần" lam tieng.b.luu.daix25 '.soPhan>=2 and .tra.am_thanh=="tqd_tieng_dai" and .tra.giay>=25 and .tra.giay<=26'
echo "  25 giây: $(jq -sc 'map(select(.su=="tieng"))|last' "$KET")"
tieng tieng.c.sai 180; echo "  gửi sai: $(jq -sc 'map(select(.su=="tieng"))|last|.tra' "$KET")"
kiem "tiếng sai, phần sai, nhắc sai đều bị từ chối bằng LOI" tra_tieng tieng.c.sai '.tra | del(.khong_phai_tieng) | length==24 and all(.[]; .=="LOI")'
kiem "không phải âm thanh: KHONG_HO_TRO" tra_tieng tieng.c.sai '.tra.khong_phai_tieng=="KHONG_HO_TRO"'
kiem "từ chối xong không để lại tệp dở, tiếng đang có còn nguyên" con_tieng tqd_tieng_dai tqd_tieng_mot
kiem "tiếng CHỈ nằm ở phần không sao lưu" bash -c "[ \"\$(adb shell run-as $GOI find . -name '*tieng_*' | tr -d '\r' | sort | tr '\n' ' ')\" = './no_backup/tieng/tqd_tieng_dai ./no_backup/tieng/tqd_tieng_mot ' ]"

p=$(phat 5); dat_duoc nhac_tieng.dong.61x60x2xmot 1; dong_app
bao_kip 61 60 "nhắc có tiếng riêng, App đã đóng"
kiem "thông báo nằm ở nhóm của tiếng đó" [ "$(nhom_cua 61)" = tqd_tieng_mot ]
kiem "kêu lần hai" cho_toi 80 da_keu_lai 61; sleep 12; adb shell dumpsys media.metrics > "$KQ/b5_metrics.txt"
kiem "máy phát của Android phát đúng tiếng dài 6 giây, đúng hai lần" phat_them 5 "$p" 2; echo "  các lần phát (giây): $(python3 thu/phat_tieng.py < "$KQ/b5_audio.txt" | tr '\n' ' ')"
kiem "hai lần kêu mà chỉ một thông báo" mot_thong_bao 61
sleep 60; kiem "chọn hai lần thì không kêu lần ba" [ "$(keu_lai 61)" = 1 ]

cua_moi mo_app; dat_duoc nhac_tieng.gat.62x30x3xmot 1; ve_nha; cho_toi 90 da_bao 62
kiem "khách gạt bỏ thông báo trước lần kêu hai (đối chứng)" gat_bo 62
sleep 75; kiem "gạt bỏ rồi thì thôi kêu" [ "$(keu_lai 62)" = 0 ]

mo_app; sleep 3; dat_duoc nhac_tieng.sau.69x40x2xmot 1; ve_nha
adb shell dumpsys battery unplug; adb shell input keyevent KEYCODE_SLEEP; adb shell dumpsys deviceidle force-idle deep
cho_toi 110 da_bao 69; kiem "ngủ sâu, chưa có giờ chính xác: vẫn báo" da_bao 69; sleep 70; kiem "ngủ sâu, chưa có giờ chính xác: không kêu lại, để dành suất gọi dậy" [ "$(keu_lai 69)" = 0 ]
adb shell dumpsys deviceidle unforce; adb shell dumpsys battery reset; adb shell input keyevent KEYCODE_WAKEUP; adb shell wm dismiss-keyguard

mo_app; sleep 3; adb shell cmd audio set-ringer-mode SILENT; p=$(phat 0); dat_duoc nhac_tieng.im.64x20x1xmot 1; ve_nha; cho_toi 60 da_bao 64; sleep 8
kiem "máy để im lặng: vẫn hiện nhắc" dang_hien 64; kiem "máy để im lặng: không phát tiếng" phat_them 0 "$p" 0
adb shell cmd audio set-ringer-mode NORMAL

mo_app; sleep 3; kiem "xoá một tiếng: máy báo đã xoá một" lam tieng.d.xoa.mot '.tra.da_xoa==1'
kiem "chỉ tiếng đó mất" con_tieng tqd_tieng_dai; kiem "nhóm của tiếng đó mất" het_nhom tqd_tieng_mot
p=$(phat 5); goi_nhac nhac_tieng.mat.63x20x1xmot
kiem "web được báo tiếng nào máy không còn" tra_loi nhac_tieng.mat.63x20x1xmot '.tra.ket == {"da_dat":1,"thieu_tieng":["tqd_tieng_mot"]}'
ve_nha; bao_kip 63 20 "tiếng đã xoá"; kiem "tiếng đã xoá: về nhóm thường" [ "$(nhom_cua 63)" = nhac_viec ]; sleep 8; kiem "tiếng đã xoá: không phát tiếng cũ" phat_them 5 "$p" 0

mo_app; sleep 3; tieng tieng.e.nhieu.10
kiem "nhiều nhất 10 tiếng, cái thứ 11 bị từ chối" tra_tieng tieng.e.nhieu.10 '(.tra[:9] | all(.am_thanh)) and .tra[9]=="LOI"'
dat_duoc nhac_tieng.nhom.65x3000x1xdai 1
kiem "xoá hết tiếng (đổi khách)" lam tieng.f.xoa '.tra.da_xoa==10'
kiem "xoá hết: không còn tệp" con_tieng; kiem "xoá hết: không còn nhóm nào" het_nhom tqd_tieng_
kiem "xoá hết: nhóm Nhắc việc thường còn nguyên" nhom_con nhac_viec
adb logcat -d > "$KQ/b5_logcat.txt"
kiem "App không chết, không treo lần nào" khong_chet "$KQ/b5_logcat.txt"

db() { cua_moi cai_roi_mo "app-db-$1.apk"; }
db con_tieng; tieng tieng.db_a.luu.babax2; tieng tieng.db_a.xoa
kiem "ĐỘT BIẾN không xoá tệp tiếng: tiếng của khách trước còn trên máy, bài thử bắt được" con_tieng tqd_tieng_baba
db keu_hoai; dat_duoc nhac_tieng.db_keu.66x15x2xbaba 1; ve_nha; cho_toi 60 da_bao 66; gat_bo 66
kiem "ĐỘT BIẾN không xem khách đã gạt bỏ chưa: vẫn kêu, bài thử bắt được" cho_toi 90 da_keu_lai 66

cua_moi cai_roi_mo app-rut-gon.apk; tieng tieng.rg.xoa
kiem "bản rút gọn mã như phát hành: lưu được tiếng" lam tieng.rg.luu.motx6 '.tra.am_thanh=="tqd_tieng_mot"'
p=$(phat 5); dat_duoc nhac_tieng.rg.67x20x1xmot 1; ve_nha; bao_kip 67 20 "bản rút gọn mã, tiếng riêng"; sleep 10; kiem "bản rút gọn mã: phát đúng tiếng" phat_them 5 "$p" 1

# Khởi động lại máy, để cuối cùng.
cua_moi cai_roi_mo app-thu.apk; dat_duoc nhac_tieng.khoi_dong.68x240x1xmot 1
kill "$NGHE"; NGHE=; adb reboot; sleep 15; timeout 240 adb wait-for-device; nghe
da_len() { [ "$(adb shell getprop sys.boot_completed | tr -d '\r')" = 1 ]; }
kiem "máy lên lại" cho_toi 240 da_len; nghe
bao_kip 68 240 "sau khi khởi động lại, tiếng riêng"; sleep 10; kiem "sau khi khởi động lại: vẫn phát đúng tiếng" phat_them 5 0 1
adb logcat -d > "$KQ/b5_logcat_2.txt"; kiem "sau khi khởi động lại App không chết" khong_chet "$KQ/b5_logcat_2.txt"
kill "$NGHE"
kiem "nhật ký máy không có tên việc" bash -c "! grep -q 'Viec thu' '$KQ/b5_logcat.txt' '$KQ/b5_logcat_2.txt'"
ket
