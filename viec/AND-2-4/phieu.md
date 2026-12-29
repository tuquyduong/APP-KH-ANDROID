# AND-2-4 — quyền: hỏi đúng lúc, từ chối thì có đường bật lại
Chủ quán giao 29.12.2026 07:54. Kế hoạch: `claude/KE_HOACH_ANDROID_29122026.md`, Bước 4. Dựng trên `viec/AND-2-3`.
## Mục tiêu
Khách bấm "Nhắc tôi" thì mới hỏi quyền thông báo. App web luôn biết được máy có báo được không, có đúng giờ không, và mở được đúng chỗ trong Cài đặt để bật lại.
## Phạm vi
- `Quyen.java` (mới): hàm `quyenNhacMay` (đang được phép tới đâu), `moCaiDatApp` (mở đúng trang Cài đặt).
- KHÔNG viết hộp hỏi quyền riêng: web gọi `Notification.requestPermission()` có sẵn, Chrome hiện đúng hộp hỏi của App mình (quyền thông báo của web và của phần riêng là MỘT quyền).
- `HenGio.java`: có quyền giờ chính xác thì thêm một lần hẹn đúng giờ, vẫn giữ lần hẹn thường làm lưới đỡ (khách tắt quyền thì Android xoá lần hẹn đúng giờ mà không báo cho App).
- `AndroidManifest.xml`: `SCHEDULE_EXACT_ALARM` (Android 12, 13 cho sẵn; 14 trở lên khách tự bật), nơi nhận lời báo khách vừa bật.
- `HopThu.java`, `HOP_DONG_CAU_NOI_ANDROID.md`, `thu/buoc_4.sh`, `thu/xin_quyen_that.js`, `thu/nhac.sh` (tách hàm chung của bài Bước 3, không đổi ca nào), `thu/chung.sh`, `thu/gia/`, `thu/chay_het.sh` (dòng đầu commit có `[chi N]` thì chỉ chạy một bước để lấy bằng chứng đỏ, không bao giờ tính là đạt), `viec/AND-2-4/`.
Không thêm thư viện.
## Cấm
main, Release, tag, `dung_goi.yml`, số bản. KHÔNG xin `USE_EXACT_ALARM`. Không tự hỏi quyền lúc mở App. Không xin bỏ tối ưu pin.
## Nghiệm thu
D1. Máy mới cài: `quyenNhacMay` nói chưa được phép; gửi nhắc trả `TU_CHOI` nhưng nhắc vẫn được giữ.
D2. Khách bấm nút trên trang: hộp hỏi của App hiện ra; đồng ý thì nhắc đã giữ kêu được mà không phải gửi lại.
D3. Khách từ chối: App không chết, web biết, `moCaiDatApp` mở đúng trang thông báo của App; bật lại thì chạy tiếp.
D4. Có quyền giờ chính xác: kêu đúng giờ (dưới 10 giây) cả khi ngủ sâu. Khách tắt quyền đó: nhắc KHÔNG mất, chỉ kém chính xác. Có đột biến bỏ lưới đỡ.
D5. Khách hạn chế App chạy nền: web biết. (Khách tắt riêng nhóm "Nhắc việc": máy ảo không có lệnh làm việc này, chỉ đọc mã, ghi ở Chưa kiểm.)
D6. Bài thử đỏ trên mã Bước 3. Bước 0 đến 3 còn xanh.
