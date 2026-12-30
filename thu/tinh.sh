#!/usr/bin/env bash
# Bài thử tĩnh: những điều KHÔNG được đổi khi dựng lại App (chạy mọi bước).
set -uo pipefail
cd "$(dirname "$0")/.."; . thu/chung.sh; TEN=TINH; KQ=/tmp
G=app/build.gradle; M=app/src/main/AndroidManifest.xml
kiem "mã gói vẫn là com.tuquyduong.app" grep -q 'applicationId "com.tuquyduong.app"' $G
kiem "trang mở vẫn là tuquyduong.com" grep -q "hostName: 'tuquyduong.com'" $G
kiem "nhắm Android 36" grep -q 'targetSdkVersion 36' $G
kiem "còn quyền thông báo" grep -q 'android.permission.POST_NOTIFICATIONS' $M
kiem "còn DelegationService (thông báo đơn từ web)" grep -q '".DelegationService"' $M
kiem "không xin USE_EXACT_ALARM (chỉ dành cho App lịch, báo thức)" bash -c "! grep -q 'permission.USE_EXACT_ALARM' $M"
kiem "nơi máy gọi dậy để nhắc việc không mở cho App khác" grep -q '<receiver android:name=".ChuongHen" android:exported="false">' $M
kiem "sổ nhắc nằm ở phần không sao lưu lên Google" bash -c "grep -q 'getNoBackupFilesDir' app/src/main/java/com/tuquyduong/app/SoNhac.java"
kiem "không có địa chỉ máy thử trong mã phát hành" bash -c "! grep -rn 'localhost\|10\.0\.2\.2' twa-manifest.json $G app/src/main"
kiem "không có tệp khoá ký trong kho" bash -c "! git ls-files | grep -Ei '\.(jks|keystore|p12|pem)$'"
kiem "gói phát hành vẫn chỉ dựng từ main" bash -c "grep -A2 '^  push:' .github/workflows/dung_goi.yml | grep -q 'branches: \[main\]'"
hong_da_vao() { ! da_vao_app "$1"; }
kiem "phép 'đã vào App' KHÔNG nhận màn mở (lỗi xanh oan lượt đầu)" hong_da_vao thu/mau/man_mo_dau.xml
sed 's/text="Bỏ qua ›"/text=""/' thu/mau/man_mo_dau.xml > /tmp/man_da_vao.xml
kiem "phép 'đã vào App' KHÔNG nhận trang mất kiểu trình bày (xanh oan lượt d21b444)" hong_da_vao thu/mau/man_mat_kieu.xml
kiem "phép 'đã vào App' nhận Trang chủ" da_vao_app /tmp/man_da_vao.xml
man_toi() { ! man_sang "$1"; }
kiem "phép 'màn đã sáng' KHÔNG nhận màn tối (xanh oan lượt 34f0c5c)" man_toi thu/mau/man_toi.raw.gz
kiem "phép 'màn đã sáng' nhận Trang chủ" man_sang thu/mau/man_trang_chu.raw.gz
kiem "phép 'dải hồng' nhận Trang chủ" bash -c "python3 thu/do_sang.py thu/mau/man_trang_chu.raw.gz dai | grep -qx hong"
kiem "đọc được sổ hẹn của Android 8 (hai lần hẹn, chậm nhất 543 giây)" bash -c "[ \"\$(python3 thu/hen_toi_da.py < thu/mau/hen_android_8.txt)\" = '2 543' ]"
kiem "đọc được sổ hẹn của Android 14 (một lần hẹn, chậm nhất 527 giây)" bash -c "[ \"\$(python3 thu/hen_toi_da.py < thu/mau/hen_android_14.txt)\" = '1 527' ]"
G2=$(mktemp -d); python3 -c "import struct,sys; sys.stdout.buffer.write(struct.pack('<IIII',10,200,1,0)+bytes((250,250,250,255))*2000)" > "$G2/trang.raw"
dai_khac() { ! python3 thu/do_sang.py "$1" dai | grep -qx hong; }
kiem "phép 'màn đã sáng' KHÔNG nhận màn trống (xanh oan lượt 58e9071)" man_toi "$G2/trang.raw"
kiem "phép 'dải hồng' KHÔNG nhận dải màu khác" dai_khac "$G2/trang.raw"
kiem "phép 'màn đã sáng' KHÔNG nhận ảnh màn chờ (xanh oan lượt 44efa23)" man_toi thu/mau/man_cho.raw.gz
echo 'binh thuong' > "$G2/tot"; printf 'E FATAL EXCEPTION: main\nE Process: com.tuquyduong.app, PID: 1\n' > "$G2/sap"; echo 'E ActivityManager: ANR in com.tuquyduong.app' > "$G2/treo"; echo 'E ANR in com.google.android.apps.nexuslauncher' > "$G2/khac"; : > "$G2/rong"
co_chet() { ! khong_chet "$1"; }
kiem "phép 'không chết' nhận nhật ký bình thường, và khi App KHÁC treo" bash -c ". thu/chung.sh; khong_chet '$G2/tot' && khong_chet '$G2/khac'"
kiem "phép 'không chết' bắt App sập" co_chet "$G2/sap"
kiem "phép 'không chết' bắt App treo" co_chet "$G2/treo"
kiem "phép 'không chết' không nhận nhật ký rỗng" co_chet "$G2/rong"
mot_lan_phat() { [ "$(python3 thu/phat_tieng.py < "$1" | tr '\n' ' ')" = "111 6.5 " ] && [ -z "$(python3 thu/phat_tieng.py <(echo 111 0) < "$1")" ]; }
kiem "phép 'máy phát tiếng thông báo' đọc đúng sổ thật của Android (xanh oan lượt 771c7ff)" mot_lan_phat thu/mau/phat_tieng.txt
nut() { python3 thu/thay_nut.py thu/mau/nut_dat_viec.xml "$1" "$2"; }; khong_nut() { ! nut "$@"; }
kiem "phép 'nhìn thấy nút' nhận màn có bảng việc" nut thu/mau/man_bang_viec.raw.gz 'Gõ tên việc cần nhắc'
kiem "phép 'nhìn thấy nút' KHÔNG nhận màn chưa đổi, dù chữ trong trang đã có (xanh oan lượt f53f104)" khong_nut thu/mau/man_chua_doi.raw.gz 'Gõ tên việc cần nhắc'
kiem "phép 'nhìn thấy nút' KHÔNG nhận khi không có chữ đó" khong_nut thu/mau/man_bang_viec.raw.gz 'Bật lại'
ket
