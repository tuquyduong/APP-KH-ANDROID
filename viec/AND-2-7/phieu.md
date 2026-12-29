# AND-2-7 — Thử tổng: nhiều đời Android, máy nhỏ, máy to, chữ to, nâng cấp từ 1.0.1
Chủ quán giao 29.12.2026 07:54. Kế hoạch: `claude/KE_HOACH_ANDROID_29122026.md`, Bước 7. Dựng trên `viec/AND-2-6`.
## Mục tiêu
Từ Bước 0 tới 6 chỉ thử trên Android 15. Bước này xem khách đang dùng bản 1.0.1 nâng lên bản mới có mất gì không, và App chạy ra sao trên Android 8, 10, 13, 14, 15, 16.
## Phạm vi
- `.github/workflows/may_ao.yml`: thêm máy ảo các đời khác, chỉ chạy bài Bước 7. Hai máy Android 15 vẫn chạy đủ mọi bước.
- `thu/buoc_7.sh`, `thu/web_ham.js` (thêm hàm hỏi web), `thu/chromium_moi.sh` (bản trình duyệt theo đời máy), `thu/chay_het.sh`, `thu/do_may.sh`, `thu/web.sh`, `thu/sap_trang.js`, `thu/gia/may_chu.js`, `ci/dung_thu.sh` (dựng thêm bản 1.0.1 từ main để thử nâng cấp), `viec/AND-2-7/`. Bài thử chung `thu/chung.sh`, `thu/tinh.sh`: siết phép "đã vào App" (không nhận trang mất kiểu trình bày), có mẫu phải từ chối.
- Mã App: chỉ sửa khi máy hoặc người soát chỉ ra lỗi thật, ghi rõ vào trạng thái. Đã sửa: `CauNoiWeb.java`, `LauncherActivity.java` (App mở từ đầu là một mã phiên mới, nhớ xuống máy; `coManTrongMay`), `HenGio.java` (Android 9 đến 11, App ít mở thì hẹn kiểu báo thức), chú thích ở `XuongDung.java`; hợp đồng mục 1 thêm một ý.
Không thêm thư viện.
## Cấm
main, Release, tag, `dung_goi.yml`, số bản. Không gọi web thật hay POS thật, khách giả. Không sửa kho App khách ở đây.
## Nghiệm thu
G1. Nâng 1.0.1 lên bản mới: còn đăng nhập, còn việc đã lưu; đóng App mở lại là nhắc tự sang máy, khách không phải làm gì.
G2. App 1.0.1 với web mới: không vỡ, không hiện gì mới.
G3. Thông báo đơn, vị trí, vân tay: bản mới trả lời y như 1.0.1 trên cùng máy. Thanh toán là mã QR do web vẽ, phần riêng không can dự.
G4. Mỗi đời Android: nhắc báo khi đã đóng App, đúng chuông của khách (máy phát thật), sau khi khởi động lại vẫn báo; đăng xuất thì sạch, kể cả khi khách vừa vuốt bỏ App rồi mở lại lúc trình duyệt còn sống.
G5. Trình duyệt quá cũ để nói chuyện với phần riêng: App vẫn mở như 1.0.1, không vỡ.
G6. Màn nhỏ, màn to, chữ to: không tràn ngang, dải nhắc đọc được, đã xem ảnh.
G7. Bài thử đỏ khi giữ bản 1.0.1 (không nâng), đỏ khi trả lại mã phiên cố định trên Chrome đời cũ (đột biến `phien`), và đỏ khi không nhớ mã phiên xuống máy (đột biến `quen_phien`, Android 9 trở lên).
G8 (chủ quán chọn A, 30.12 04:20: sửa thêm ĐÚNG MỘT LẦN). Khách bấm Lùi hay vuốt bỏ App rồi mở lại, sang trang thứ hai: việc mới sang máy NGAY, không phải chạm "Bật lại"; đăng xuất thì máy sạch. Trên mọi đời Android và cả Chrome 124, 138. Chạm lời nhắc lúc App đang mở thì trang không chồng thêm lớp. Còn đỏ vì lỗi này thì dừng hẳn. Bước 0 đến 6 còn xanh.
