# AND-2-3 — trạng thái
ĐẠT 29.12.2026 ở `aea6231`, trên Android 15 ảo, cả Chrome 124 và Chromium 162: LUAT 9·0, TINH 23·0, BUOC_0 9·0, BUOC_1 51·0, BUOC_2 17·0, BUOC_3 81·0, đã xem ảnh. https://github.com/tuquyduong/APP-KH-ANDROID/actions/runs/52479389149
Bài thử viết trước, đỏ trên mã Bước 2.
## Ảnh hưởng
ĐỔI: App xin thêm quyền chạy sau khi khởi động lại máy (Android không hỏi khách); thêm nhóm thông báo "Nhắc việc"; hàm `dongBoNhacMay`.
PHẢI GIỮ NGUYÊN: cửa hai chiều (Bước 1), hợp đồng tin (Bước 2), thông báo đơn của web, màn chờ, trang mở, số bản. App web chưa gọi nên khách không thấy khác. main, kho App khách, kho iPhone không đụng.
Android 5 (không phân biệt được thông báo của ai): đăng xuất thì xoá luôn cả thông báo đơn đang hiện.
## Chưa kiểm
- Nhóm "bị hạn chế" của Android thật (App nhiều ngày không mở): mới kiểm là máy hẹn thẳng giờ nhắc, chưa ngồi đợi cả ngày. Khách tự đặt App ở mức pin "Hạn chế" thì nhắc bị giữ tới khi mở App: Bước 4 cho web biết để chỉ đường.
- Android 6 đến 11: hẹn được đúng giờ mà không cần quyền, nhưng khi máy ngủ sâu các nhắc sát nhau có thể cách nhau ít nhất 9 phút; App lâu không mở thì Android 9 cho hai giờ một lần, Android 10 và 11 một lần mỗi giờ (đọc mã Android, chưa đo).
- Điện thoại thật; Android khác bản 15 (Bước 7); máy của hãng hay tắt App chạy nền (Xiaomi, Oppo, Vivo…).
- Bản luật so với kho POS: lượt theo lịch không đọc được kho POS, vẫn dùng bản chép `9ca9986b` ngày 29.12.2026.
## Soát độc lập
Vòng 1 (a60a411): KHÔNG ĐẠT, 2 nặng, 4 vừa, 8 nhẹ. Đã sửa: App lâu không mở mà dậy sớm nhiều lần thì hết suất Android cho, nhắc có thể trễ cả ngày → nhóm hiếm mở hẹn thẳng giờ, nhắc xa thì dậy xem lại một lần trước hơn một ngày, bớt số lần dậy (trễ nhiều nhất khoảng 10 phút thay vì 2) ·
nhắc vừa tới giờ bị danh sách mới xoá im lặng → báo nốt trước khi thay · đồng hồ chỉnh tới rồi chỉnh lại thì nhắc gửi lại bị bỏ → chỉ lọc nhắc đã qua giờ · lỗi phần nhắc không làm App chết lúc mở · không reo lại, không sang đồng hồ đeo tay · độ trễ đo theo giờ web gửi · các ca "không còn" đòi đọc được máy trước · thêm năm đột biến.
Để lại: tên việc hiện trên màn khoá theo cài đặt của máy, giống App iPhone.
Vòng 2 (fcfb7f9): KHÔNG ĐẠT, 0 nặng, 2 vừa, 3 nhẹ. Đã sửa: App đang bị Android hạn chế mà nhắc còn xa thì vẫn dậy xem lại, mất suất của ngày → hỏi nhóm trước, thêm ca nhóm "bị hạn chế" · ca "buộc dừng App" chưa hề chạy lệnh buộc dừng → tách lệnh, thêm đối chứng.
Lượt 117b33f lộ thêm: khách buộc dừng App mà trang còn mở thì mở lại chưa có hẹn, phải chạm Nối lại → ghi vào hợp đồng mục 1, thêm ca thử.
Người soát ghi: có một lượt xanh cả hai trình duyệt thì ĐẠT, không cần soát lại toàn bộ.
