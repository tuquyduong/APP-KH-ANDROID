# AND-2-1 — trạng thái
## Đo được (Android 15 ảo, Chrome 124)
- Web và phần riêng nói chuyện được hai chiều, 100 tin mỗi chiều đủ và đúng thứ tự: mở App, ra vào, xoay, mất mạng, tải lại, Chrome bị tắt.
- Web thấy người gửi là `android-app://tuquyduong.com/com.tuquyduong.app`, do Chrome xác nhận, dùng để web chỉ tin đúng App mình.
- Chrome chỉ gọi dịch vụ nhận tin theo đúng tên gốc `androidx.browser.customtabs.PostMessageService`; đổi tên là cửa không mở (lượt 5bf7865).
- Xin cửa hai lần cho một trang làm hỏng cửa ở lần tải sau (lượt 767b3a0). Mỗi trang chỉ xin một lần.
- Phần riêng bị tắt: Chrome gọi nó sống lại sau 1 giây, nhưng giao tin vào tiến trình đã chết → `CuaTin` giao thẳng cho cửa đang sống.
- Còn ĐỎ: cả Chrome lẫn phần riêng cùng bị tắt ở nền rồi khách bấm biểu tượng mở lại. Android chỉ dựng lại màn của Chrome, không ai gọi phần riêng dậy, nên web không có cửa.
  Đã thử cho trang hỏi quyền thông báo: sai đường, hiện hộp hỏi của Chrome mà phần riêng vẫn ngủ (lượt e141dcd, ảnh `b1_ca_hai_chet.png`) → đã gỡ.
  Nhắc đã đặt trong máy không mất vì ca này; chỉ là chưa gửi được danh sách mới. Hướng kế tiếp: khi khách chạm (vd nút "Nhắc tôi"), web mở liên kết gọi thẳng phần riêng dậy rồi nối cửa.
## Ảnh hưởng
ĐỔI: khung giữ thêm một kết nối tới Chrome; mã phiên cố định 96375 (bản cũ: thư viện tự sinh theo cửa sổ); thêm dịch vụ nhận tin và `XuongDung`.
PHẢI GIỮ NGUYÊN: mã gói, trang mở, thông báo đơn qua `DelegationService`, màn chờ, chiều dọc, `QualityEnforcer` của thư viện (`CauNoiWeb` kế thừa). Web thật chưa gửi tin gì nên khách không thấy khác.
main, `dung_goi.yml`, Release không đụng.
## Phát hiện
Tệp `assetlinks.json` trên web mới có quyền `handle_all_urls`. Tài liệu Google đòi thêm `delegate_permission/common.use_as_origin` thì App thật mới gửi nhận tin được. Trên máy ảo đang bỏ qua phép kiểm này nên không lộ ra. Cần nhờ App KH thêm ở Bước 6 (giữ mọi vân tay đang có, báo Face ID).
## Chưa kiểm
- App lạ gọi thẳng vào dịch vụ nhận tin (đã chặn trong mã, chưa có bài thử và đột biến).
- Quyền `use_as_origin` thật; điện thoại thật; Android khác bản 15; Chrome khác bản 124.
- Khách đóng hẳn App thì hai bên có buông nhau ra không (pin, bộ nhớ).
- Bản luật so với kho POS: lượt theo lịch không đọc được kho POS. Vẫn dùng bản chép `9ca9986b` ngày 29.12.2026.
- Soát độc lập cuối bước.
