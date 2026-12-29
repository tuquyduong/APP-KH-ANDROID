# AND-2-7 — trạng thái
Viết trước trong lúc máy chạy lượt cuối của Bước 5 (`b766c99`) và Bước 6 (`d21b444`), chưa tính là đã sang bước.
## Ảnh hưởng
ĐỔI trong mã App, hai chỗ do soát độc lập chỉ ra:
- `CauNoiWeb.maPhienDeMoTrang`: Android 8 trở xuống lấy mã phiên mới cho mỗi lần mở trang; từ Android 9 giữ nguyên 96375.
- `CauNoiWeb.coManTrongMay`: khách đã bấm Lùi thoát thì không coi là còn trang.
PHẢI GIỮ NGUYÊN: hợp đồng tin (dạng tin, tên hàm), phần nhắc, chuông, quyền, thông báo đơn, màn chờ, mở App từ biểu tượng, số bản, main, gói 1.0.1 (chỉ dựng lại để thử). Bài thử Bước 0 đến 6 không bớt ca nào; hàm lái web của Bước 6 chuyển nguyên sang `thu/web.sh` để dùng chung.
## Máy thử
Dò ở lượt d23401c: Android 8 cài được tới Chromium 138; Android 10, 13, 14, 15, 16 cài được Chromium 162. Chrome có sẵn: Android 8 bản 69, 10 bản 74, 13 bản 109, 14 bản 113 (đều dưới 115, chưa nói chuyện được với phần riêng), 15 bản 124, 16 bản 133.
## Soát độc lập
Vòng 1 (41a53bf, đọc mã + chạy lớp giữ cửa của Chrome với vật giả): CHƯA ĐẠT, 1 nặng, 5 vừa, 7 nhẹ.
Nặng: khách bấm Lùi thoát rồi mở lại (Chrome 149 trở xuống), hoặc máy dọn trang nằm nền (Chrome 150 trở lên), thì ô trang mất cửa hẳn, chạm "Bật lại" cũng không cứu. Có từ Bước 1; bài cũ không thấy vì luôn tắt trình duyệt trước khi mở lại → dựng hai cảnh không tắt trình duyệt và ĐO (lượt eeab3e5, bảy máy): mất cửa là có thật, nhưng chạm "Bật lại" ở mã cũ cứu được trên mọi máy. Đã thử "mở lại trong ô mới" rồi BỎ vì thừa; giữ hai cảnh thử.
Vừa: nâng từ 1.0.1 lúc trang cũ còn nằm nền thì phần nhắc không chạy mà không ai biết (bài thử che mất vì tự tắt trình duyệt) → đã thử đóng màn cũ khi cập nhật nhưng BỎ: máy gọi chậm tới 6 giây, khách vừa mở App thì App tự đóng, trông như sập (lượt 7d5867d, Android 13). Không có khách nào đang dùng 1.0.1; đóng App mở lại là chạy. Bài thử nay in rõ cảnh này · phép đo "không tràn" luôn đạt → đo khung cuộn bên trong, có đối chứng · hai chỗ đỏ oan ở Android 8, 10, 13.
Nhẹ: đã sửa trong bài thử (quyền thông báo hỏi ở lần nối riêng, đối chứng khởi động lại thật, trang web được tải thật…) và ở `coManTrongMay`.
Vòng 2 (f966f2c, đọc mã + ghép nhật ký ba lượt máy): CHƯA ĐẠT, 1 nặng, 5 vừa, 7 nhẹ.
Nặng: Android 8, khách vuốt bỏ App rồi mở lại lúc trình duyệt còn sống thì mất nối hẳn: 13 lần App chạy lại, 0 lần cửa mở; việc mới không sang máy, đăng xuất không xoá được nhắc cũ. Mình đọc lại nhật ký eeab3e5 thấy đúng. Do trình duyệt nhớ địa chỉ nhận tin của tiến trình đã chết theo mã phiên → đổi mã phiên, có đột biến `phien`. Lần sửa 1 (đổi mỗi lần App chạy lại, `b59525d`): hết lỗi này (vuốt bỏ rồi mở lại là nối ngay; mã cũ thì chạm "Bật lại" cũng không cứu được), nhưng bấm Lùi rồi mở lại, hay chạm "Bật lại", thì từ trang kế tiếp vẫn mất nối. Lần sửa 2: đổi mã mỗi lần mở trang.
Vừa, đã sửa trong bài thử: ca "nối được ngay" chỉ đọc dấu cũ nên luôn xanh → nay đặt việc thật; mọi ca đều tắt cả trình duyệt trước khi mở lại → thêm cảnh vuốt bỏ App (đặt việc, đăng xuất) và cảnh Lùi thoát rồi máy tắt phần riêng; ca chạm lời nhắc lúc App đang mở đứng sẵn ở Kế hoạch nên luôn xanh → nay đứng ở Trang chủ, chạm thông báo thật; chuông chỉ xem tên nhóm → nay nghe máy phát của Android; thiếu lượt giữ bản 1.0.1 → sẽ chạy.
Nhẹ, đã sửa: `coManTrongMay` bọc từng mục; `sang_may` đọc lại khi sổ trượt một nhịp; ảnh phải vẽ xong mới tính.
## Phát hiện
- Android 10 ảo + Chromium 162: bộ vẽ của trình duyệt sập 25 lần một lượt (các đời khác 0 lần), màn đen kể cả với bản 1.0.1, trang đứng cả chục giây. Lỗi của máy ảo, không phải App → Android 10 chuyển sang Chromium 138.
- Chrome 69 và 74 (có sẵn trên máy ảo Android 8, 10, không cập nhật): App web hiện màn trắng, ở bản 1.0.1 cũng y như vậy. Điện thoại thật tự cập nhật Chrome nên hiếm gặp. Báo App KH.
- Lượt d21b444, Chrome 124, 29.12 20:51 giờ Việt Nam: Trang chủ web thật mất hết kiểu trình bày một lần (1 trong 36 ảnh từ trước tới nay), vài phút sau khi App KH lên web bản mới. Bài Bước 0 đã báo xanh oan, nay siết lại. Nguyên nhân chưa biết. Báo App KH.
## Còn đỏ, chưa rõ
- Android 10: sau khi khởi động lại, nhắc trễ 317 giây (hai lượt đều vậy, 288 giây lượt trước). NGHI: Android 10 giữ nhắc tới khi máy cắm sạc ổn định 10 phút vì coi App là chưa từng dùng. Đọc `b7_logcat_2.txt`, xem điện thoại thật tắt máy bình thường có bị không.
- Android 10, lượt eeab3e5: chạm lời nhắc lúc App đang mở thì mất nối mà không thấy dải "Bật lại". Có thể do chính chỗ sửa vừa bỏ; xem lại ở lượt sau.
## Chưa kiểm
- Đủ mọi bước với các chỗ sửa trên.
- Vân tay thật, đơn đẩy thật từ máy chủ quầy: máy ảo không có tài khoản Google, chỉ so câu trả lời của trình duyệt giữa 1.0.1 và bản mới.
- Trang web cố ý khoá cỡ chữ theo thiết kế, nên cỡ chữ to của máy có thể không ăn vào trang; bài thử in số đo ra.
- Điện thoại thật; máy của hãng hay tắt App chạy nền (Xiaomi, Oppo, Vivo…); Android 5 đến 7, 9, 11, 12.
