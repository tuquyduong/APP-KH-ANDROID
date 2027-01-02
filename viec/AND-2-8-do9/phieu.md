# AND-2-8 — Đóng gói 1.1.0 CHƯA ký, hướng dẫn thử trên điện thoại thật
Chủ quán giao 29.12.2026 07:54. Kế hoạch: `claude/KE_HOACH_ANDROID_29122026.md`, Bước 8. Dựng trên `viec/AND-2-7`.
## Mục tiêu
Có một gói đúng như sẽ nộp Google (rút gọn mã, số bản 1.1.0), đã thử trên máy ảo, chỉ còn thiếu chữ ký của chủ quán. Có trang hướng dẫn thử 10 phút trên điện thoại thật.
## Phạm vi
- `app/build.gradle`, `twa-manifest.json`: số bản 1.1.0 (versionCode 3). Không đổi gì khác.
- `ci/dung_thu.sh`: dựng thêm gói nộp (AAB) chưa ký, kiểm gói; `.github/workflows/may_ao.yml`: chạy thêm bài Bước 8.
- `thu/buoc_8.sh`, `README.md` (một đoạn về phần nhắc việc), `viec/AND-2-8/`.
- Bài thử dùng chung: `thu/chung.sh` (`dung_trinh_duyet`), `thu/nhac.sh` (chuyển ba hàm nghe lời báo từ `thu/buoc_7.sh` sang, không đổi nội dung), `thu/chromium_moi.sh`, `thu/hen_toi_da.py` + mẫu ở `thu/mau/`, `thu/tinh.sh`; `thu/buoc_7.sh` (gỡ App trước khi cài lại 1.0.1); `ci/kiem_goi.sh`, `ci/goc_trong.py`.
Không thêm thư viện. Mã App chỉ sửa khi người soát chỉ ra lỗi, và một chỗ ở H8 (`CauNoiWeb.java`, bài thử ở `thu/buoc_4.sh`, `thu/dot_bien.sh`).
## Cấm
main, Release, tag. KHÔNG ký bằng khoá thật, KHÔNG nộp Google. Không gọi web thật hay POS thật.
## Nghiệm thu
H1. Gói nộp: đúng mã gói, versionCode 3 (lớn hơn 2), 1.1.0, không chữ ký, chỉ ba quyền đã duyệt, không còn địa chỉ máy thử, biểu tượng thông báo trong suốt.
H2. Bản rút gọn mã như phát hành, cài đè lên 1.0.1: còn đăng nhập, còn việc, tới giờ máy báo khi App đã đóng, chạm vào mở đúng ngày.
H3. Bước 0 đến 7 còn xanh trên đúng bản này.
H4. Hướng dẫn thử: chủ quán đọc là làm được, mỗi ca ghi rõ thấy gì là đúng.
H6 (chủ quán trả lời AD1 = B, 30.12 08:37). Web đi kèm lấy bản có câu đã chốt (`thu/web_that.txt`); trên Android 14, 15, 16: dải ghi đúng câu đó, nút mở thẳng công tắc của App này.
H7 (App KH soát web 30.12). Khách đăng xuất lúc phần riêng bị tắt mà không đóng App: Tài khoản hiện "Xoá nốt", chạm là máy sạch nhắc và chuông (`thu/buoc_6.sh`).
H8 (chủ quán trả lời AD4 = A, 30.12 14:33: được sửa thêm MỘT lần). `CauNoiWeb.xinCua`: Chrome nhận lời mà quá 2 giây cửa chưa mở thì tự xin lại, tối đa 3 lần một trang; cửa đã mở thì không xin nữa. Không đổi gì khách thấy, không đổi hợp đồng tin.
  Đạt khi: lặp cảnh `f96468d` 120 vòng trên Chromium 162 không hỏng vòng nào; Chrome 124 không mất cửa ở trang sau; bản đột biến (không xin lại, xin thừa) bị bắt; đủ mọi bước xanh. Không đạt thì DỪNG, báo chủ quán, không sửa tiếp.
H9 (thư App KH 01.01.2027, web `8e9b4e4f`). Chạy lại đủ mọi bước trên App web main đang chạy thật; thêm ca ở `thu/buoc_6.sh` cho bốn chỗ web vừa đổi: mạng rớt lúc mở App rồi có lại · hộp xin quyền (mở Cài đặt, Bật lại) · người sau đăng nhập khi máy còn nhắc của người trước · xoá tài khoản lúc phần riêng bị tắt. Đụng thêm `thu/web_that.*`, `thu/web.sh`, `thu/web_ham.js`, `thu/gia/may_chu.js`, `thu/chung.sh` (chờ 10 giây sau khi tắt Chrome, mọi bước dùng), `thu/buoc_7.sh` (chuyển bốn hàm sang `thu/web.sh`, sửa chữ "web hôm nay" thành "web cũ"). Mã App không đổi.
  Đạt khi: ca mới đỏ trên web `1d420808`, xanh trên `8e9b4e4f`; chín máy xanh đủ Bước 0 đến 8.
H10 (chủ quán 02.01.2027 15:11: tạm ẩn phần thể trạng trong App Android; thư App KH cùng ngày, web `e04f7a88`). Chạy lại Bước 6 trên App web main đang chạy thật; thêm ca ở `thu/buoc_6.sh`: ba màn không còn chữ về trắc nghiệm, thể trạng; gõ thẳng ba đường trắc nghiệm thì về Trang chủ; kết quả khách đã lưu còn nguyên. Chỉ đụng `thu/web_that.txt`, `thu/web_ham.js`, `thu/buoc_6.sh`, hồ sơ. Mã App không đổi, gói không dựng lại.
  Đạt khi: ca mới đỏ trên web `7fe1d8d9`, xanh trên `e04f7a88`; Bước 6 không hỏng ca nào trên cả hai trình duyệt; đã xem ảnh ba màn. Bước 0 đến 5, 7, 8 không chạy lại ở H10.
H5. Soát độc lập không còn lỗi nặng, vừa.
