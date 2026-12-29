# Thử App Android 1.1.0 trên điện thoại thật · khoảng 10 phút
Bản mới tự nhắc việc cả khi đã đóng App. Máy ảo đã thử hết; phần này chỉ để chắc điện thoại thật cũng chạy.

## Trước khi thử (chat Android làm cùng chủ quán)
1. App KH gộp nhánh `viec/KH-AND-2` và thêm quyền ở `assetlinks.json`. **Chưa có bước này thì App mở được nhưng không nhắc được.**
2. Ký gói bằng khoá chủ quán giữ, đưa lên Play Console mục Thử nghiệm nội bộ, cài từ đường dẫn mời. Lấy vân tay khoá ký của Google gửi App KH thêm vào `assetlinks.json`, thiếu nó thì App hiện thanh địa chỉ.
3. Điện thoại Android 8 trở lên, Chrome mới, có mạng, pin trên nửa.

## Thử theo thứ tự, thấy đúng thì đánh dấu
| | Làm | Đúng là |
|---|---|---|
| 1 | Mở App | Vào Trang chủ, không có thanh địa chỉ ở trên cùng |
| 2 | Đăng nhập | Vào được như mọi khi |
| 3 | Kế hoạch › chạm thẻ ngày › gõ "Thử 1", chọn giờ sau 3 phút › Nhắc tôi | Điện thoại hỏi quyền thông báo, bấm Cho phép |
| 4 | Vuốt bỏ App khỏi danh sách gần đây, tắt màn hình, đợi | Tới giờ điện thoại kêu, hiện "Thử 1". Trễ vài phút là bình thường nếu chưa làm ca 5 |
| 5 | Mở Kế hoạch, thấy dải "Lời nhắc có thể trễ vài phút" thì chạm Cho phép, bật lên | Quay lại App, dải mất |
| 6 | Đặt "Thử 2" sau 3 phút, bật chế độ máy bay, vuốt bỏ App | Vẫn kêu, đúng phút |
| 7 | Tắt máy bay. Tài khoản › Chuông của bạn › ghi âm một câu, đặt làm mặc định. Đặt "Thử 3" sau 3 phút, vuốt bỏ App | Kêu đúng câu vừa ghi |
| 8 | Chạm vào lời nhắc | Mở thẳng Kế hoạch, đúng ngày |
| 9 | Đặt "Thử 4" sau 6 phút, khởi động lại điện thoại, mở khoá, KHÔNG mở App | Tới giờ vẫn kêu |
| 10 | Đặt "Thử 5" sau 3 phút rồi bấm Đăng xuất ngay | Tới giờ KHÔNG kêu |

## Ca nào sai
Chụp màn hình, ghi số thứ tự, tên máy và giờ. Máy Xiaomi, Oppo, Vivo, Realme hay tự tắt App chạy nền: nếu ca 4 hoặc 9 im lặng thì mở Cài đặt › Ứng dụng › Tứ Quý Đường › Pin, chọn "Không hạn chế", bật "Tự khởi chạy" nếu có, rồi thử lại và ghi rõ đã phải làm vậy.
