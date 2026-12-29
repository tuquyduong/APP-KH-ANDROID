# AND-2-1 — trạng thái
**ĐẠT 29.12.2026, commit `510261c`** (https://github.com/tuquyduong/APP-KH-ANDROID/actions/runs/52461161901): LUAT 9·0, TINH 21·0, BUOC_0 9·0, BUOC_1 51·0 trên cả Chrome 124 và Chromium 162, đã xem 28 ảnh.
**KẾT LUẬN: CHỌN CÁCH 1** (giữ khung đang có, web và phần riêng nói chuyện bằng tin). Tin đủ và đúng thứ tự trong mọi cảnh đã thử; cảnh duy nhất cửa không tự mở lại (cả hai cùng bị máy tắt) thì web biết và một cái chạm của khách là nối lại; nhắc đã đặt trong máy không phụ thuộc cửa. Còn phải thử ở Bước 7: điện thoại thật, Android khác bản 15.
## Đo được (Android 15 ảo, Chrome 124 và Chromium 162)
- Web và phần riêng nói chuyện được hai chiều, 100 tin mỗi chiều đủ và đúng thứ tự: mở App, ra vào, xoay, mất mạng, tải lại, Chrome bị tắt.
- Web thấy người gửi do Chrome xác nhận, dùng để web chỉ tin đúng App mình: Chrome 124 ghi `android-app://tuquyduong.com/com.tuquyduong.app`, Chromium 162 ghi `android-app://tuquyduong.com`. Web phải nhận đúng hai tên này, không hơn.
- Chrome chỉ gọi dịch vụ nhận tin theo đúng tên gốc `androidx.browser.customtabs.PostMessageService`; đổi tên là cửa không mở (lượt 5bf7865).
- Cửa vừa mở thì tin web → máy có thể mất im lặng (lượt a3a5e34). Web phải chào trước, chưa có trả lời thì chào lại mỗi nửa giây; mọi việc sau đó cũng phải có trả lời mới tính là xong.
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
**Bản 1.0.1 đang có nhiều khả năng mất ảnh màn chờ trên Chrome từ bản 152** (cùng thư viện 2.6.2, thư viện chưa tự cấp quyền đọc ảnh). Thấy trên Chromium 162 với mã nhánh này, chưa chạy riêng bản 1.0.1. Nhánh này đã sửa; khách chỉ có bản sửa khi phát hành bản mới.
Cho Bước 2, 6: web hỏi "có cửa không" bằng cách chờ; không có thì hiện nút "Nối lại", chạm là đi đường A. Không được im lặng coi như đã đặt nhắc.
Tệp `assetlinks.json` trên web mới có quyền `handle_all_urls`. Tài liệu Google đòi thêm `delegate_permission/common.use_as_origin` thì App thật mới gửi nhận tin được. Trên máy ảo đang bỏ qua phép kiểm này nên không lộ ra. Cần nhờ App KH thêm ở Bước 6 (giữ mọi vân tay đang có, báo Face ID).
## Chưa kiểm
- Quyền `use_as_origin` thật; điện thoại thật; Android khác bản 15 (Bước 7); Samsung Internet và trình duyệt khác.
- Bản luật so với kho POS: lượt theo lịch không đọc được kho POS. Vẫn dùng bản chép `9ca9986b` ngày 29.12.2026.
- Trình duyệt mới đo bằng Chromium 162 bản cho Android máy bàn (bản duy nhất có cho máy ảo), không phải Chrome điện thoại; 160 và 161 chưa thử. Chưa có đột biến đưa lỗi "phiên sau cùng" trở lại: thứ tự hai kết nối do Android quyết định, dựng không ổn định; bằng chứng là nhật ký 326d2cf (bị từ chối lúc 04:47:43, đăng ký lại thì được).
- Máy chưa từng mở Chrome (còn màn chào): mã có gọi lại, bài thử đang bỏ màn chào nên chưa đo.
- Thông báo đơn, khách đổi trình duyệt, Chrome tự cập nhật: đọc mã thấy giữ nguyên hoặc đã xử lý, chưa đo trên máy (Bước 7). App lạ bị bỏ qua mới đo trên Android 15; Android 8.1 trở xuống dùng dịch vụ gốc của thư viện.
## Soát độc lập
Vòng 1 (bd8ff40): KHÔNG ĐẠT, 1 nặng, 6 vừa, 5 nhẹ. Đã sửa ở lượt kế: đăng ký phiên SAU khi khung mở xong trang (Chrome từ 160 chỉ nghe nơi đăng ký sau cùng) · gọi `warmup` lại khi xin cửa bị từ chối · bọc lỗi trình duyệt ném ra ·
đi theo trình duyệt khung đang dùng khi khách đổi mặc định · Chrome được cập nhật thì nối lại · thử bản rút gọn mã · thử chiều dọc, App lạ gọi không làm App chết.
Để lại có lý do: App lạ nối vào dịch vụ thì đánh thức được phần riêng (tốn chút pin, không lộ gì; App lạ nào cũng tự làm vậy được với mọi dịch vụ mở).
Vòng 2 (4a3246a): KHÔNG ĐẠT, 0 nặng, 2 vừa, 5 nhẹ. Đã sửa: `gui` thôi tự đăng ký lại (có thể làm web tưởng còn cửa) · cấp quyền để Chrome mới nhận ảnh màn chờ · nhường khung đăng ký trước khi Chrome vừa sống lại · đối chứng cho ca chiều dọc · ghim bản Chromium · mẫu phải từ chối cho phép dải hồng.
Vòng 3 (e55af61): 0 nặng, 1 vừa, 1 nhẹ. Đã sửa: khách chạm liên kết ở App khác thì màn tạm đóng không còn ngắt cửa (có ca thử và đột biến) · chỉ nhường đăng ký khi Chrome đang chưa nối. Người soát ghi: không cần soát thêm khi ca liên kết đỏ trên mã cũ, xanh trên mã mới, và lượt cuối xanh cả hai trình duyệt.
Sau vòng 3 (lượt 44efa23, 51·0 và 9·0 trên cả hai trình duyệt): ảnh `b0_mo_lan_3` vẫn trống dù bài báo đạt. Phép "màn đã sáng" nhận nhầm ảnh màn chờ. Đã siết: chỉ đếm màu phần trên hình tròn; so với 56 ảnh cũ thì mọi ảnh Trang chủ còn được nhận (38 màu trở lên), mọi ảnh trống và màn chờ bị loại (1 đến 8 màu).
