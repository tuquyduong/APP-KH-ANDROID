# Thử App Android 1.1.0 trên điện thoại thật · khoảng 15 phút
Bản mới tự nhắc việc cả khi đã đóng App. Đã thử trên điện thoại ảo (Android 8, 10, 13, 14, 15, 16); phần này để chắc điện thoại thật cũng chạy.

## Đọc trước
**Ca 10 bấm Đăng xuất: việc trong Kế hoạch, kết quả trắc nghiệm, giỏ hàng và chuông tự ghi trên điện thoại đó sẽ mất, App không hỏi lại.** Nên mượn máy, hoặc dùng máy chưa ghi gì quan trọng trong Kế hoạch. Đăng nhập một tài khoản khác với tài khoản đang có trên máy cũng xoá như vậy, ngay từ ca 2. Máy tốt nhất là máy chưa từng đăng nhập Tứ Quý Đường. App và Chrome trên cùng một điện thoại dùng chung dữ liệu.

## Trước khi thử (chat Android làm cùng chủ quán)
1. App KH gộp nhánh `viec/KH-AND-2` và thêm quyền ở `assetlinks.json`. **Chưa có bước này thì App mở được nhưng không nhắc được.**
2. Ký gói bằng khoá chủ quán giữ, đưa lên Play Console mục Thử nghiệm nội bộ, cài từ đường dẫn mời. Lấy vân tay khoá ký của Google gửi App KH thêm vào `assetlinks.json`, thiếu nó thì App hiện thanh địa chỉ.
3. Điện thoại Android 8 trở lên, Chrome mới, có mạng, pin trên nửa, đang bật chuông.

## Thử theo thứ tự, thấy đúng thì đánh dấu
| | Làm | Đúng là |
|---|---|---|
| 1 | Mở App | Vào Trang chủ, không có thanh địa chỉ ở trên cùng |
| 2 | Đăng nhập | Vào được như mọi khi |
| 3 | Kế hoạch › chạm thẻ ngày › gõ "Kiểm 1", chọn giờ sau 3 phút › Nhắc tôi | Android 13 trở lên hỏi quyền thông báo, bấm Cho phép. Máy cũ hơn không hỏi cũng là đúng |
| 4 | Vuốt bỏ App khỏi danh sách gần đây, tắt màn hình, đợi | Tới giờ điện thoại kêu, hiện "Kiểm 1". Trễ vài phút là bình thường nếu chưa làm ca 5 |
| 5 | Mở Kế hoạch. Thấy dải "Cho phép nhận báo thức để App nhắc đúng giờ bạn hẹn" thì chạm Cho phép, bật lên | Quay lại App, dải mất. Không thấy dải nào cũng là đúng, làm tiếp ca 6 |
| 6 | Đặt "Kiểm 2" sau 3 phút, bật chế độ máy bay, vuốt bỏ App | Vẫn kêu, đúng phút |
| 7 | Tắt máy bay. Tài khoản › Chuông của bạn › Bắt đầu ghi âm (máy hỏi micro thì cho phép), nói một câu › Dừng › Lưu › Đặt mặc định. Đặt "Kiểm 3" sau 3 phút, vuốt bỏ App | Kêu đúng câu vừa ghi. Kêu lại lần nữa sau 30 giây là đúng |
| 8 | Chạm vào lời nhắc | Mở thẳng Kế hoạch, đúng ngày |
| 9 | Đặt "Kiểm 4" sau 6 phút, khởi động lại điện thoại, mở khoá, KHÔNG mở App | Tới giờ vẫn kêu |
| 10 | Đặt "Kiểm 5" sau 3 phút rồi vào Tài khoản bấm Đăng xuất ngay (xem phần Đọc trước) | Tới giờ KHÔNG kêu |

## Ca nào sai
Chụp màn hình, ghi số thứ tự, tên máy và giờ. Máy Xiaomi, Oppo, Vivo, Realme hay tự tắt App chạy nền: nếu ca 4 hoặc 9 im lặng thì mở Cài đặt › Ứng dụng › Tứ Quý Đường › Pin, chọn "Không hạn chế", bật "Tự khởi chạy" nếu có, rồi thử lại và ghi rõ đã phải làm vậy.
