# AND-2-8 — trạng thái
Viết trước trong lúc máy chạy Bước 7, chưa tính là đã sang bước.
## Ảnh hưởng
ĐỔI: số bản 1.0.1 (2) thành 1.1.0 (3). PHẢI GIỮ NGUYÊN: mã gói, mã App của Bước 7, quyền, main, gói 1.0.1.
Bài thử dùng chung có đổi: `thu/hen_toi_da.py` (đọc được sổ hẹn của Android 8; đời khác cho số như cũ), ba hàm nghe lời báo chuyển từ `buoc_7.sh` sang `nhac.sh`, `buoc_7.sh` gỡ App trước khi cài lại bản 1.0.1 ở cảnh trình duyệt quá cũ. Bước 0 đến 7 không bớt ca nào.
## Soát độc lập
Vòng 1 (8f3c051, 30.12.2026, đọc mã + thư viện 2.6.2 + chạy bộ đọc trên sổ thật): CHƯA ĐẠT, 0 nặng, 3 vừa, 7 nhẹ. Mã App: không có lỗi nặng, vừa. Chưa có kết quả máy lúc soát.
Vừa, đã sửa: bộ đọc sổ hẹn không thấy gì trên Android 8 → "đăng xuất: máy hết hẹn" luôn xanh (thêm hai mẫu sổ thật ở `thu/mau`, bản cũ đỏ 29·1, bản mới 30·0) · đối chứng "có hẹn" luôn xanh vì còn việc ngày mai → đòi lần hẹn ở gần · hướng dẫn thử không báo trước là Đăng xuất xoá sạch Kế hoạch trên máy.
Nhẹ, đã sửa: hướng dẫn theo từng đời máy, tên việc "Thử 3" dễ bị hiểu là thứ Ba, thiếu bước ghi âm · cảnh trình duyệt quá cũ không còn chạy bản 1.0.1 thật · kiểm gói thiếu biểu tượng và phần chỉ để thử.
Vòng 2 (2ffb292, 30.12.2026): ĐẠT phần đọc mã, 0 nặng, 0 vừa, 4 nhẹ; lỗi vòng 1 đã hết. Bốn điều nhẹ đã sửa: `noi_ngay` không làm lại khi web báo mất nối · ghi đúng mức về ca đỏ Android 16 · kiểm gói thêm đối chứng cho bản khai trong gói nộp · hướng dẫn nhắc cả chuyện đăng nhập tài khoản khác.
## Kết quả máy
Lượt `965c0aa` (runs/52649261574): bảy máy bài Bước 7 và 8 xanh hết. Bước 8: 22·0 trên Android 8, 10, 13, 14, 15 (hai trình duyệt), 16. Kiểm gói nộp 12·0. Hai máy chạy Bước 0 đến 6 cũng xanh hết (9, 51, 17, 81, 44 hoặc 43, 77, 38 · 0). Đã xem ảnh `b0_*`, `b6_*`, `b8_*`: Trang chủ đủ, lời báo đúng việc, chạm vào ra đúng bảng việc trên cả bảy máy.
Câu chữ dải giờ chính xác (H6): thêm ca vào `thu/buoc_8.sh`, web `7066eaa6`: XANH trên Android 14, 15 (hai trình duyệt), 16 ở `81a3386` (runs/52660082369), đã xem ảnh, nút mở thẳng công tắc của App. Bảy máy bài Bước 7, 8 xanh lần nữa ở `92a619e` (runs/52666853331; hai máy Bước 0 đến 6 của lượt đó bị dừng giữa chừng vì web đổi).
Web đổi sang `1d420808` (App KH soát, sửa ba chỗ nhẹ và một chỗ vừa: đăng xuất lúc phần riêng bị tắt mà không đóng App thì nhắc cũ nằm lại, không ai biết). Bài Bước 6 thêm cảnh đó: dải "Xoá nốt" ở Tài khoản, chạm một cái là máy sạch. Phải chạy lại đủ mọi bước.
## Phát hiện
- NGHI, chưa đo: `allowBackup="true"` thì lúc Google đang sao lưu App (ban đêm, vài giây) lời gọi dậy có thể bị bỏ, nhắc im tới lần mở App sau. Có sẵn từ 1.0.1. Đo và cân nhắc tắt ở bản sau.
- NGHI: gập / mở máy gập, chia màn hình, đổi cỡ chữ lúc App đang mở có thể mất nối như đổi nền tối (hợp đồng mục 1). Đóng App mở lại là hết.
- Trên Android 8, phần riêng bị tắt lúc trang đang mở rồi khách chạm "Bật lại": trang có thể chồng một lớp. Chưa kiểm.
- Gộp vào main là máy tự tạo Release v1.1.0: chỉ gộp khi chủ quán đã đồng ý.
## Chưa kiểm
Web `1d420808` với phần riêng thật: chờ máy chạy. Điện thoại thật: chờ chủ quán.
