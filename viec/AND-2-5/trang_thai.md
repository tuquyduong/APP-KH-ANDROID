# AND-2-5 — trạng thái
Bài thử viết trước, chạy trên mã Bước 4 để thấy đỏ. Viết sớm trong lúc đợi máy chạy Bước 3 và 4, chưa tính là đã sang bước.
## Ảnh hưởng
ĐỔI: thêm hai hàm cầu nối; nhắc có thêm hai trường không bắt buộc; mỗi tiếng tự ghi có một nhóm thông báo riêng.
PHẢI GIỮ NGUYÊN: nhắc không có tiếng riêng chạy y như Bước 3, 4 (cùng nhóm "Nhắc việc", báo một lần); cửa, hợp đồng tin, quyền, thông báo đơn của web, màn chờ, trang mở, số bản. App web chưa gọi nên khách không thấy khác.
## Phát hiện
- Máy đổi nền sáng / tối lúc App đang mở thì cửa im, khách phải chạm Bật lại ở màn Kế hoạch (nhắc đã đặt vẫn kêu). Tự xin lại cửa thì phải đo thêm (Bước 1 đo được: xin hai lần cho một trang làm hỏng lần tải sau). Để Bước 7 xem có đáng làm không.
## Chưa kiểm
- Điện thoại thật (tai nghe thấy); Android khác bản 15 (Bước 7), nhất là Android 5 đến 7 chưa có nhóm thông báo.
- Khách tắt riêng một nhóm chuông trong Cài đặt: chỉ đọc mã, máy ảo không có lệnh làm việc này.
- Android 5 đến 14: lúc nào được kêu lại mới chỉ đọc mã (máy ảo Android 15 đã thử ngủ sâu, Tiết kiệm pin, nhóm ít mở, nhóm hay dùng vừa).
- Android 15, 16 có thể giảm âm các thông báo dồn dập, lần kêu hai có thể nhỏ hơn: chỉ đo được độ dài, không đo được độ to. Điện thoại nhân đôi App hay dùng nhiều người dùng: chưa thử.
- Bản luật so với kho POS: lượt theo lịch không đọc được kho POS, vẫn dùng bản chép `9ca9986b` ngày 29.12.2026.
## Soát độc lập
Vòng 1 (771c7ff, đọc mã trong lúc máy chạy): KHÔNG ĐẠT, 2 nặng, 6 vừa. Đã sửa: hết chỗ ghi sổ thì reo hoài 30 giây một lần → ghi không được thì thôi kêu lại · Android 9 đến 11 và App ít mở, Tiết kiệm pin, vẫn kêu lại nên ăn suất của nhắc sau → tính lại lúc nào được kêu lại ·
tắt nhóm thường làm mất cả nhắc có tiếng riêng, tắt nhóm tiếng riêng mà web không biết → kiểm đúng nhóm, trả `tieng_tat` · hợp đồng dặn gửi lại khi lỗi làm tiếng của khách trước quay lại → sửa câu dặn · hai chỗ bài thử xanh oan (nhóm chưa từng có, phép trừ số lần phát).
Nhẹ cũng sửa: tiếng riêng hỏng thì về chuông thường chứ không mất nhắc; tệp gửi dở dọn khi phần riêng chạy lại; xoá hết phải nói rõ `tat_ca`; giờ trên thông báo giữ nguyên khi kêu lại; dời giờ khi thông báo cũ còn đó thì câm (có từ Bước 3).
Vòng 2 (6aeba4c): ĐẠT về mã, 0 nặng, 0 vừa, 4 nhẹ, đã sửa: hai câu hợp đồng, thêm đột biến dời giờ, thêm ca Tiết kiệm pin và nhóm hay dùng vừa. Người soát ghi: còn thiếu một lượt chạy đủ mọi bước.
