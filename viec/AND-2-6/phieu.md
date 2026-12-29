# AND-2-6 — App web thật nói chuyện với phần riêng thật
Chủ quán giao 29.12.2026 07:54. Kế hoạch: `claude/KE_HOACH_ANDROID_29122026.md`, Bước 6. Dựng trên `viec/AND-2-5`. Phần web nằm ở kho App khách, nhánh `viec/KH-AND-2` (phiếu riêng ở đó).
## Mục tiêu
Từ Bước 1 tới 5, đầu web là trang giả. Bước này dựng App web THẬT của nhánh `viec/KH-AND-2`, chạy trong App trên máy ảo, xem hai bên có khớp nhau không: đặt nhắc, chuông, chạm mở đúng việc, đăng xuất, mất nối.
## Phạm vi
- `thu/web_that.txt` (mã commit của nhánh web), `thu/web_that.sh` (tải mã công khai, dựng), `thu/gia/may_chu.js` (thêm chế độ phục vụ App web + POS giả), `thu/lai_web.js`, `thu/web_ham.js` (lái trang qua cổng gỡ lỗi), `thu/buoc_6.sh`, `ci/dung_thu.sh` (gọi dựng web), `viec/AND-2-6/`.
- `CauNoiWeb.java`: chỉ một chỗ, máy thật chỉ ra ở lượt a35fc5b: đóng App rồi mở từ lời nhắc thì từ lần tải trang thứ hai mất cửa (Chrome 124), vì cửa bị xin lúc không có trang nào.
Không thêm thư viện.
## Cấm
main, Release, tag, `dung_goi.yml`, số bản. Không gọi web thật hay POS thật: mọi địa chỉ trỏ về máy chủ giả, khách giả. Không sửa kho App khách ở đây.
## Nghiệm thu
F1. Đăng nhập (khách giả), có việc nhắc và chuông: máy giữ đúng việc và chuông đó; Uống thuốc không sang máy.
F2. Đóng App: nhắc báo đúng việc, bằng nhóm chuông của khách; chạm thì App mở đúng ngày, hiện bảng việc.
F3. Đăng xuất: máy sạch nhắc, chuông. Đăng xuất lúc phần riêng đã bị tắt: lần mở App sau tự sạch.
F4. Phần riêng bị tắt: màn Kế hoạch hiện "Bật lại", khách chạm là nối lại, nhắc còn.
F5. Bài thử đỏ khi dựng web của main (chưa có phần 2). Bước 0 đến 5 còn xanh.
