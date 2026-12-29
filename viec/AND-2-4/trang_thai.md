# AND-2-4 — trạng thái
Bài thử viết trước, chạy trên mã Bước 3 để thấy đỏ. Viết sớm trong lúc đợi kết quả Bước 3, chưa tính là đã sang bước.
## Ảnh hưởng
ĐỔI: App khai thêm quyền giờ chính xác; thêm hai hàm cầu nối; có thể có hai lần hẹn thay vì một.
PHẢI GIỮ NGUYÊN: cửa, hợp đồng tin, nhắc việc của Bước 3, thông báo đơn của web (chung quyền thông báo), màn chờ, trang mở, số bản. App web chưa gọi nên khách không thấy khác.
## Chưa kiểm
- Điện thoại thật; Android khác bản 15 (Bước 7).
- `moCaiDatApp` bị Android chặn im lặng ở đời nào: mới đo trên Android 15.
- Khách tắt riêng nhóm "Nhắc việc" trong Cài đặt: chỉ đọc mã, máy ảo không có lệnh làm việc này.
- Bản luật so với kho POS: lượt theo lịch không đọc được kho POS, vẫn dùng bản chép `9ca9986b` ngày 29.12.2026.
## Soát độc lập
Xem trước ở vòng 2 của Bước 3 (a67bbae): 0 nặng, 2 vừa, 6 nhẹ. Đã sửa: trả `da_mo` thật khi Android chặn · hợp đồng bắt web hỏi lại máy sau hộp hỏi · ghi độ trễ sau khi khách tắt giờ chính xác · ca phủ định đòi đọc được máy trước. Để lại: Android dưới 12 cũng hẹn hai lần, thừa mà vô hại, giữ một đường cho gọn.
