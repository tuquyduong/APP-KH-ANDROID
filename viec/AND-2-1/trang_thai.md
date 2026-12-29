# AND-2-1 — trạng thái
## Đo được (Android 15 ảo, Chrome 124 và Chromium 162)
- Web và phần riêng nói chuyện được hai chiều, 100 tin mỗi chiều đủ và đúng thứ tự: mở App, ra vào, xoay, mất mạng, tải lại, Chrome bị tắt.
- Web thấy người gửi do Chrome xác nhận, dùng để web chỉ tin đúng App mình: Chrome 124 ghi `android-app://tuquyduong.com/com.tuquyduong.app`, Chromium 162 ghi `android-app://tuquyduong.com`. Web phải nhận đúng hai tên này, không hơn.
- Chrome chỉ gọi dịch vụ nhận tin theo đúng tên gốc `androidx.browser.customtabs.PostMessageService`; đổi tên là cửa không mở (lượt 5bf7865).
- Xin cửa hai lần cho một trang làm hỏng cửa ở lần tải sau (lượt 767b3a0). Mỗi trang chỉ xin một lần.
- Phần riêng bị tắt: Chrome gọi nó sống lại sau 1 giây, nhưng giao tin vào tiến trình đã chết → `CuaTin` giao thẳng cho cửa đang sống.
- Cả Chrome lẫn phần riêng cùng bị tắt ở nền: Android chỉ dựng lại màn của Chrome, không ai gọi phần riêng dậy. Đo ba đường ở lượt 38af854, mỗi đường có lần đầu, tải lại, và bị tắt lần hai:
  | Đường | Kết quả |
  |---|---|
  | B. gọi phần riêng dậy, giữ nguyên trang | hỏng cả ba: Chrome không gắn cửa vào trang đã dựng từ trước |
  | **A. liên kết `intent://tuquyduong.com/…;scheme=https;package=com.tuquyduong.app` mở lại qua khung đang có** | **đạt cả ba, trang vẫn một lớp, KHÔNG phải thêm mã vào App** |
  | C. như A nhưng đổi mã phiên | hỏng lần hai, trang chồng thêm lớp |
  → CHỌN A. Phải có khách CHẠM (Chrome không cho trang tự gọi App), và trang mở lại từ đầu nên web phải lưu việc trước khi gọi. Nhắc đã đặt trong máy không mất.
- Khách đóng App (phím Lùi, vuốt bỏ): hai bên buông nhau hết, mở lại nối được (lượt 38af854).
- App lạ gọi thẳng dịch vụ nhận tin: bị bỏ qua. Bản gỡ phép kiểm thì tin lọt (lượt 38af854).
## Ảnh hưởng
ĐỔI: khung giữ thêm một kết nối tới Chrome; mã phiên cố định 96375 (bản cũ: thư viện tự sinh theo cửa sổ); thêm dịch vụ nhận tin và `XuongDung`.
PHẢI GIỮ NGUYÊN: mã gói, trang mở, thông báo đơn qua `DelegationService`, màn chờ, chiều dọc, `QualityEnforcer` của thư viện (`CauNoiWeb` kế thừa). Web thật chưa gửi tin gì nên khách không thấy khác.
main, `dung_goi.yml`, Release không đụng.
## Phát hiện
Cho Bước 2, 6: web hỏi "có cửa không" bằng cách chờ; không có thì hiện nút "Nối lại", chạm là đi đường A. Không được im lặng coi như đã đặt nhắc.
Tệp `assetlinks.json` trên web mới có quyền `handle_all_urls`. Tài liệu Google đòi thêm `delegate_permission/common.use_as_origin` thì App thật mới gửi nhận tin được. Trên máy ảo đang bỏ qua phép kiểm này nên không lộ ra. Cần nhờ App KH thêm ở Bước 6 (giữ mọi vân tay đang có, báo Face ID).
## Chưa kiểm
- Quyền `use_as_origin` thật; điện thoại thật; Android khác bản 15 (Bước 7); Samsung Internet và trình duyệt khác.
- Bản luật so với kho POS: lượt theo lịch không đọc được kho POS. Vẫn dùng bản chép `9ca9986b` ngày 29.12.2026.
- Ảnh màn chờ, thông báo đơn, khách đổi trình duyệt, Chrome tự cập nhật: đọc mã thấy giữ nguyên hoặc đã xử lý, chưa đo trên máy (Bước 7). App lạ bị bỏ qua mới đo trên Android 15; Android 8.1 trở xuống dùng dịch vụ gốc của thư viện.
## Soát độc lập
Vòng 1 (bd8ff40): KHÔNG ĐẠT, 1 nặng, 6 vừa, 5 nhẹ. Đã sửa ở lượt kế: đăng ký phiên SAU khi khung mở xong trang (Chrome từ 160 chỉ nghe nơi đăng ký sau cùng) · gọi `warmup` lại khi xin cửa bị từ chối · bọc lỗi trình duyệt ném ra ·
đi theo trình duyệt khung đang dùng khi khách đổi mặc định · Chrome được cập nhật thì nối lại · thử bản rút gọn mã · thử chiều dọc, App lạ gọi không làm App chết.
Để lại có lý do: App lạ nối vào dịch vụ thì đánh thức được phần riêng (tốn chút pin, không lộ gì; App lạ nào cũng tự làm vậy được với mọi dịch vụ mở).
