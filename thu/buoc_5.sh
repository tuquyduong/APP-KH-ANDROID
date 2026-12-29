#!/usr/bin/env bash
# Bước 5 — chuông của bạn: nhắc kêu đúng tiếng khách ghi âm, đủ số lần, kể cả khi App đã đóng; xoá tiếng thì về chuông thường; im lặng thì theo máy.
set -uo pipefail
cd "$(dirname "$0")/.."; KQ="${1:?}"; . thu/chung.sh; TEN=BUOC_5
. thu/gia.sh; . thu/nhac.sh
tieng() { dat_lenh "$1"; cho_toi "${2:-90}" co ".su==\"tieng\" and .ca==\"$1\""; }
tra_tieng() { [ "$(jq -s "map(select(.su==\"tieng\" and .ca==\"$1\")) | last | $2" "$KET")" = true ]; }
lam() { tieng "$1" "${3:-90}" && tra_tieng "$1" "$2"; }
ds_tieng() { adb shell "run-as $GOI ls no_backup/tieng && echo DOC_DUOC" | tr -d '\r' | sort | tr '\n' ' '; }
con_tieng() { [ "$(ds_tieng)" = "DOC_DUOC $*${1:+ }" ]; }
khong_do() { local m; m=$(adb shell "run-as $GOI ls no_backup && echo DOC_DUOC"); [[ "$m" == *DOC_DUOC* && "$m" != *tieng_dang_nhan* ]]; }
# Máy phát của Android phát mấy lần tiếng thông báo dài từ N giây, kể từ lúc gọi moc_phat. Tiếng thử dài 6 giây, chuông thường của máy ngắn hơn nhiều.
# So theo số hiệu từng lần phát, không trừ hai số đếm: Android chỉ nhớ khoảng 100 dòng, dòng cũ rơi ra thì phép trừ sai.
moc_phat() { adb shell dumpsys audio | python3 thu/phat_tieng.py > "$TAM/da_phat"; }
phat_moi() { adb shell dumpsys audio > "$KQ/b5_audio.txt"; [ -s "$KQ/b5_audio.txt" ] && [ "$(python3 thu/phat_tieng.py "$TAM/da_phat" < "$KQ/b5_audio.txt" | awk -v n="$1" '$2 >= n' | wc -l)" -eq "$2" ]; }   # phat_moi <từ mấy giây> <đúng mấy lần>
da_bo() { grep -q " bo id=$1 " "$NK"; }
nhom_cua() { dang_hien "$1"; python3 -c 'import re,sys; s=open(sys.argv[1]).read(); m=[k for k in re.split(r"NotificationRecord\(", s)[1:] if "Viec thu "+sys.argv[2]+"." in k]; print(re.search(r"channel=(\S+)", m[0]).group(1) if m else "")' "$KQ/${TEN,,}_tb.txt" "$1"; }
mot_thong_bao() { dang_hien "$1"; [ "$(grep -oE "NotificationRecord\(0x[0-9a-f]+: pkg=$GOI " "$KQ/${TEN,,}_tb.txt" | sort -u | wc -l)" = 1 ]; }
nhom_con() { adb shell dumpsys notification --noredact > "$KQ/${TEN,,}_tb.txt"; grep -E "NotificationChannel\{mId='$1.*mDeleted=false" "$KQ/${TEN,,}_tb.txt"; }
het_nhom() { ! nhom_con "$1" && [ -s "$KQ/${TEN,,}_tb.txt" ]; }
keu_lai() { grep -c " keu_lai id=$1 " "$NK"; }
da_keu_lai() { [ "$(keu_lai "$1")" -ge "${2:-1}" ]; }
gat_bo() { adb shell cmd statusbar expand-notifications; sleep 2; chup "b5_gat_$1"; cham_chu 'Clear all|Xo[áa] tất cả|X[óo]a tất cả'; sleep 2; adb shell cmd statusbar collapse; khong_hien "$1"; }

adb install -r -g app-thu.apk; chrome_gia --autoplay-policy=no-user-gesture-required; adb shell am force-stop $GOI; adb shell cmd audio set-ringer-mode NORMAL; adb logcat -G 8M; adb logcat -c; nghe
kiem "web nhận được cửa" cua_moi mo_app
kiem "lưu tiếng 6 giây do trình duyệt ghi: máy nhận" lam tieng.a.luu.motx6 '.tra.am_thanh=="tqd_tieng_mot"'
if ! tra_tieng tieng.a.luu.motx6 '.tra.am_thanh=="tqd_tieng_mot"'; then echo "  DỪNG SỚM: máy chưa nhận tiếng thì các ca sau chắc chắn hỏng, chưa chạy: $(jq -sc 'map(select(.su=="tieng"))|last' "$KET")"; kill "$NGHE"; ket; exit 1; fi
kiem "báo đúng số giây" tra_tieng tieng.a.luu.motx6 '.tra.giay>=6 and .tra.giay<=7'
kiem "tiếng dài 25 giây, gửi nhiều phần" lam tieng.b.luu.daix25 '.soPhan>=2 and .tra.am_thanh=="tqd_tieng_dai" and .tra.giay>=25 and .tra.giay<=26'
echo "  25 giây: $(jq -sc 'map(select(.su=="tieng"))|last' "$KET")"
tieng tieng.c.sai 180; echo "  gửi sai: $(jq -sc 'map(select(.su=="tieng"))|last|.tra' "$KET")"
kiem "tiếng sai, phần sai, nhắc sai đều bị từ chối bằng LOI" tra_tieng tieng.c.sai '.tra | del(.khong_phai_tieng) | length==25 and all(.[]; .=="LOI")'
kiem "không phải âm thanh: KHONG_HO_TRO" tra_tieng tieng.c.sai '.tra.khong_phai_tieng=="KHONG_HO_TRO"'
kiem "từ chối xong không để lại tệp dở, tiếng đang có còn nguyên" con_tieng tqd_tieng_dai tqd_tieng_mot
kiem "tiếng CHỈ nằm ở phần không sao lưu" bash -c "[ \"\$(adb shell run-as $GOI find . -name '*tieng_*' | tr -d '\r' | sort | tr '\n' ' ')\" = './no_backup/tieng/tqd_tieng_dai ./no_backup/tieng/tqd_tieng_mot ' ]"

moc_phat; dat_duoc nhac_tieng.dong.61x60x2xmot 1; dong_app
bao_kip 61 60 "nhắc có tiếng riêng, App đã đóng"
kiem "thông báo nằm ở nhóm của tiếng đó" [ "$(nhom_cua 61)" = tqd_tieng_mot ]
kiem "kêu lần hai" cho_toi 80 da_keu_lai 61; sleep 12; adb shell dumpsys media.metrics > "$KQ/b5_metrics.txt"
kiem "máy phát của Android phát đúng tiếng dài 6 giây, đúng hai lần" phat_moi 5 2; echo "  các lần phát (số hiệu, giây): $(python3 thu/phat_tieng.py < "$KQ/b5_audio.txt" | tr '\n' ' ')"
kiem "hai lần kêu mà chỉ một thông báo" mot_thong_bao 61
sleep 60; kiem "chọn hai lần thì không kêu lần ba" [ "$(keu_lai 61)" = 1 ]

cua_moi mo_app; dat_duoc nhac_tieng.gat.62x30x3xmot 1; ve_nha; cho_toi 90 da_bao 62
kiem "khách gạt bỏ thông báo trước lần kêu hai (đối chứng)" gat_bo 62
kiem "gạt bỏ rồi: tới lần kêu hai máy thấy và thôi" cho_toi 80 da_bo 62; sleep 40; kiem "gạt bỏ rồi thì thôi kêu" [ "$(keu_lai 62)" = 0 ]

mo_app; sleep 3; dat_duoc nhac_tieng.ba.70x15x3x 1; ve_nha; kiem "chuông thường, chọn ba lần: kêu đủ ba" cho_toi 170 da_keu_lai 70 2
sleep 60; kiem "chọn ba lần thì không kêu lần bốn" [ "$(keu_lai 70)" = 2 ]

# Máy hết chỗ: sổ không ghi được thì vẫn báo, nhưng không được cứ 30 giây reo lại một lần.
mo_app; sleep 3; dat_duoc nhac_tieng.het_cho.71x25x2xmot 1; ve_nha; khoa_so() { adb shell run-as $GOI chmod "$1" no_backup; }
khoa_so 500; kiem "máy hết chỗ ghi sổ: vẫn báo" cho_toi 90 da_bao 71; sleep 70; kiem "máy hết chỗ ghi sổ: không kêu lại hoài" [ "$(so_bao 71)" = 1 -a "$(keu_lai 71)" = 0 ]
khoa_so 700; mo_app; sleep 3; dat_duoc nhac.don 0

# App ít mở: Android cho ít suất gọi dậy. Nới hạn mức của máy ảo để nhắc vẫn tới, chỉ xem App có tự biết để dành không.
nhom_app() { adb shell device_config put alarm_manager "standby_quota_$1" 90; adb shell am set-standby-bucket $GOI "$2"; adb shell am get-standby-bucket $GOI | grep -q "$3"; }
it_mo() { nhom_app frequent frequent 30; }
bao_luc_it_mo() { dat_duoc "$1" 1; ve_nha; it_mo; }
kiem "đặt được App vào nhóm ít mở (đối chứng)" bao_luc_it_mo nhac_tieng.it_mo.72x30x2xmot; kiem "App ít mở: vẫn báo" cho_toi 90 da_bao 72; sleep 70
kiem "App ít mở: không kêu lại, để dành suất gọi dậy" [ "$(keu_lai 72)" = 0 ]; adb shell am set-standby-bucket $GOI active
hay_vua() { nhom_app working working_set 20; }
mo_app; sleep 3; dat_duoc nhac_tieng.vua.80x20x2x.81x1800x1x 2; ve_nha; kiem "đặt được App vào nhóm hay dùng vừa (đối chứng)" hay_vua; cho_toi 90 da_bao 80; sleep 70
kiem "hay dùng vừa, sắp có nhắc khác: chỉ kêu một lần" [ "$(so_bao 80)" = 1 -a "$(keu_lai 80)" = 0 ]
adb shell am set-standby-bucket $GOI active; mo_app; sleep 3; dat_duoc nhac_tieng.vua_2.82x20x2x 1; ve_nha; hay_vua; cho_toi 90 da_bao 82
kiem "hay dùng vừa, không có nhắc nào gần: kêu đủ hai lần" cho_toi 90 da_keu_lai 82; adb shell am set-standby-bucket $GOI active; adb shell device_config delete alarm_manager standby_quota_working
mo_app; sleep 3; dat_duoc nhac_tieng.tiet_kiem.83x25x2x 1; ve_nha; adb shell dumpsys battery unplug; adb shell settings put global low_power 1
tiet_kiem() { adb shell dumpsys power > "$KQ/b5_pin.txt"; grep -qiE 'battery ?saver is currently: ON|mBatterySaverEnabled=true|mIsPowerSaveMode=true|mLowPowerModeEnabled=true|mFullEnabled=true' "$KQ/b5_pin.txt"; }
kiem "máy đang Tiết kiệm pin (đối chứng)" tiet_kiem; cho_toi 120 da_bao 83; sleep 70; kiem "Tiết kiệm pin, chưa có giờ chính xác: báo và chỉ kêu một lần" [ "$(so_bao 83)" = 1 -a "$(keu_lai 83)" = 0 ]
adb shell settings put global low_power 0; adb shell dumpsys battery reset
# Tiết kiệm pin bật nền tối, trình duyệt dựng lại màn mà trang vẫn sống: cửa cũ im luôn (đo ở lượt 06d6500, cả hai trình duyệt). Đúng hợp đồng mục 1 là web biết chưa đặt được, khách chạm Nối lại là xong.
mo_app; sleep 3; dat_duoc nhac.nen_toi.85x900 1; cho_toi 60 co '.ca=="nhac.nen_toi.85x900"'   # trang giả chào 20 lần, mỗi lần 5 giây, mới chịu báo là mất: lâu hơn 90 giây của dat_duoc
kiem "máy vừa đổi nền tối: đặt được, hoặc web biết là CHƯA đặt được" eval 'tra_loi nhac.nen_toi.85x900 ".tra.ket.da_dat==1" || tra_loi nhac.nen_toi.85x900 ".tra.loi==\"HET_GIO\""'
kiem "máy vừa đổi nền tối: khách chạm Nối lại thì có cửa mới" cua_moi cham_chu 'Nối lại máy'; sleep 3; kiem "nối lại rồi: đặt được nhắc" dat_duoc nhac.nen_toi_2.86x900 1

mo_app; sleep 3; kiem "trước khi ngủ sâu: đặt được (đối chứng)" dat_duoc nhac_tieng.sau.69x40x2xmot 1; ve_nha
adb shell dumpsys battery unplug; adb shell input keyevent KEYCODE_SLEEP; adb shell dumpsys deviceidle force-idle deep
cho_toi 110 da_bao 69; kiem "ngủ sâu, chưa có giờ chính xác: vẫn báo" da_bao 69; sleep 70; kiem "ngủ sâu, chưa có giờ chính xác: không kêu lại, để dành suất gọi dậy" [ "$(keu_lai 69)" = 0 ]
adb shell dumpsys deviceidle unforce; adb shell dumpsys battery reset; adb shell input keyevent KEYCODE_WAKEUP; adb shell wm dismiss-keyguard

adb shell appops set $GOI SCHEDULE_EXACT_ALARM allow; mo_app; sleep 3; kiem "trước khi ngủ sâu, có giờ chính xác: đặt được (đối chứng)" dat_duoc nhac_tieng.sau_dung.73x40x2xmot 1; ve_nha
adb shell dumpsys battery unplug; adb shell input keyevent KEYCODE_SLEEP; adb shell dumpsys deviceidle force-idle deep
kiem "ngủ sâu, có giờ chính xác: kêu đủ hai lần" cho_toi 130 da_keu_lai 73; adb shell dumpsys deviceidle get deep
adb shell dumpsys deviceidle unforce; adb shell dumpsys battery reset; adb shell input keyevent KEYCODE_WAKEUP; adb shell wm dismiss-keyguard; adb shell appops set $GOI SCHEDULE_EXACT_ALARM deny; sleep 3

cua_moi cai_roi_mo app-thu.apk; adb shell cmd audio set-ringer-mode SILENT; moc_phat; dat_duoc nhac_tieng.im.64x20x1xmot 1; ve_nha; cho_toi 60 da_bao 64; sleep 8
kiem "máy để im lặng: vẫn hiện nhắc" dang_hien 64; kiem "máy để im lặng: không phát tiếng" phat_moi 0 0
adb shell cmd audio set-ringer-mode NORMAL

mo_app; sleep 3; kiem "xoá một tiếng: máy báo đã xoá một" lam tieng.d.xoa.mot '.tra.da_xoa==1'
kiem "chỉ tiếng đó mất" con_tieng tqd_tieng_dai; kiem "nhóm của tiếng đó mất" het_nhom tqd_tieng_mot
moc_phat; goi_nhac nhac_tieng.mat.63x20x1xmot
kiem "web được báo tiếng nào máy không còn" tra_loi nhac_tieng.mat.63x20x1xmot '.tra.ket == {"da_dat":1,"thieu_tieng":["tqd_tieng_mot"]}'
ve_nha; bao_kip 63 20 "tiếng đã xoá"; kiem "tiếng đã xoá: về nhóm thường" [ "$(nhom_cua 63)" = nhac_viec ]; sleep 8; kiem "tiếng đã xoá: không phát tiếng cũ" phat_moi 5 0

mo_app; sleep 3; tieng tieng.e.nhieu.10
kiem "nhiều nhất 10 tiếng, cái thứ 11 bị từ chối" tra_tieng tieng.e.nhieu.10 '(.tra[:9] | all(.am_thanh)) and .tra[9]=="LOI"'
dat_duoc nhac_tieng.nhom.65x15x1xdai 1; cho_toi 60 da_bao 65; dat_duoc nhac_tieng.nhom_2.75x3000x1xdai 1
kiem "đang có nhóm của tiếng riêng (đối chứng)" nhom_con tqd_tieng_dai
kiem "xoá hết tiếng (đổi khách)" lam tieng.f.xoa '.tra.da_xoa==10'
kiem "xoá hết: không còn tệp" con_tieng; kiem "xoá hết: không còn nhóm nào" het_nhom tqd_tieng_
dang_do() { tieng tieng.g.do_dang; tra_tieng tieng.g.do_dang '.tra[0].nhan==1 and .tra[1].da_xoa==0 and .tra[2]=="LOI"'; }
kiem "đổi khách lúc đang gửi dở: phần gửi sau bị từ chối" dang_do; kiem "không còn tệp gửi dở" khong_do
# Khách dời giờ một việc mà thông báo cũ còn nằm đó: lần báo mới vẫn phải kêu.
dat_duoc nhac.doi_gio.76x10 1; cho_toi 60 da_bao 76; dang_hien 76; sleep 5; moc_phat; dat_duoc nhac.doi_gio_2.76x20 1
bao_hai() { [ "$(so_bao 76)" = 2 ]; }
kiem "dời giờ khi thông báo cũ còn nằm đó: báo lần nữa" cho_toi 60 bao_hai; sleep 5; kiem "dời giờ khi thông báo cũ còn nằm đó: có kêu" phat_moi 0 1
kiem "xoá hết: nhóm Nhắc việc thường còn nguyên" nhom_con nhac_viec
adb logcat -d > "$KQ/b5_logcat.txt"
kiem "App không chết, không treo lần nào" khong_chet "$KQ/b5_logcat.txt"

db() { cua_moi cai_roi_mo "app-db-$1.apk"; }
db con_tieng; tieng tieng.db_a.luu.babax2; tieng tieng.db_a.xoa
kiem "ĐỘT BIẾN không xoá tệp tiếng: tiếng của khách trước còn trên máy, bài thử bắt được" con_tieng tqd_tieng_baba
db xoa_nhom; tieng tieng.db_b.luu.babax2; dat_duoc nhac_tieng.db_nhom.77x10x1xbaba 1; cho_toi 60 da_bao 77; tieng tieng.db_b.xoa
kiem "ĐỘT BIẾN không xoá nhóm: nhóm của khách trước còn trong Cài đặt, bài thử bắt được" nhom_con tqd_tieng_
db cam; dat_duoc nhac.db_cam.84x10 1; cho_toi 60 da_bao 84; sleep 5; moc_phat; dat_duoc nhac.db_cam_2.84x20 1; cam_hai() { [ "$(so_bao 84)" = 2 ]; }; cho_toi 60 cam_hai; sleep 5
kiem "ĐỘT BIẾN không gỡ thông báo cũ khi dời giờ: báo mà câm, bài thử bắt được" eval 'cam_hai && phat_moi 0 0'
db con_do; tieng tieng.db_c.do_dang
kiem "ĐỘT BIẾN không bỏ tiếng gửi dở: khách trước gửi tiếp được, bài thử bắt được" tra_tieng tieng.db_c.do_dang '.tra[2].nhan==2'
db so_hong; dat_duoc nhac_tieng.db_so.78x20x2x 1; ve_nha; khoa_so 500; cho_toi 90 da_bao 78
hai_lan() { [ "$(so_bao 78)" -ge 2 ]; }
kiem "ĐỘT BIẾN không xem sổ có ghi được không: cứ báo hoài, bài thử bắt được" cho_toi 90 hai_lan; khoa_so 700
db luon_keu; bao_luc_it_mo nhac_tieng.db_it_mo.79x20x2x; cho_toi 90 da_bao 79
kiem "ĐỘT BIẾN không xét App ít mở: vẫn kêu lại, bài thử bắt được" cho_toi 90 da_keu_lai 79; adb shell am set-standby-bucket $GOI active; adb shell device_config delete alarm_manager standby_quota_frequent
db keu_hoai; dat_duoc nhac_tieng.db_keu.66x15x2xbaba 1; ve_nha; cho_toi 60 da_bao 66; kiem "ĐỘT BIẾN: khách gạt bỏ được (đối chứng)" gat_bo 66
kiem "ĐỘT BIẾN không xem khách đã gạt bỏ chưa: vẫn kêu, bài thử bắt được" cho_toi 90 da_keu_lai 66

cua_moi cai_roi_mo app-rut-gon.apk; tieng tieng.rg.xoa
kiem "bản rút gọn mã như phát hành: lưu được tiếng" lam tieng.rg.luu.motx6 '.tra.am_thanh=="tqd_tieng_mot"'
moc_phat; dat_duoc nhac_tieng.rg.67x20x1xmot 1; ve_nha; bao_kip 67 20 "bản rút gọn mã, tiếng riêng"; sleep 10; kiem "bản rút gọn mã: phát đúng tiếng" phat_moi 5 1

# Khởi động lại máy, để cuối cùng.
cua_moi cai_roi_mo app-thu.apk; dat_duoc nhac_tieng.khoi_dong.68x240x1xmot 1
kill "$NGHE"; NGHE=; adb reboot; sleep 15; timeout 240 adb wait-for-device; nghe
da_len() { [ "$(adb shell getprop sys.boot_completed | tr -d '\r')" = 1 ]; }
kiem "máy lên lại" cho_toi 240 da_len; nghe
moc_phat; bao_kip 68 240 "sau khi khởi động lại, tiếng riêng"; sleep 10; kiem "sau khi khởi động lại: vẫn phát đúng tiếng" phat_moi 5 1
adb logcat -d > "$KQ/b5_logcat_2.txt"; kiem "sau khi khởi động lại App không chết" khong_chet "$KQ/b5_logcat_2.txt"
kill "$NGHE"
kiem "nhật ký máy không có tên việc, App không ghi tên tiếng" bash -c "! grep -qE 'Viec thu|TQD_.*tqd_tieng' '$KQ/b5_logcat.txt' '$KQ/b5_logcat_2.txt'"
ket
