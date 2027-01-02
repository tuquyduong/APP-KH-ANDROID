# AND-2-8 — trạng thái
**ĐẠT 30.12.2026 trên máy ảo** ở `153c6bb` (runs/52742524817), đủ Bước 0 đến 8. Đó là với App web trước KH-AND-4.
**ĐẠT 02.01.2027 trên máy ảo với App web mới `7fe1d8d9` (H9)** ở `07a6a37` (runs/53154156996), đủ Bước 0 đến 8, mã App y nguyên `153c6bb`. Chưa thử điện thoại thật.
**Bước 6 ĐẠT 02.01.2027 tối với App web `e04f7a88` (H10, ẩn phần thể trạng)**, chỉ Bước 6, xem mục cuối.
## Ảnh hưởng
ĐỔI: số bản 1.0.1 (2) thành 1.1.0 (3). `CauNoiWeb.java`: cách xin cửa (H8). PHẢI GIỮ NGUYÊN: mã gói, phần còn lại của mã App Bước 7, hợp đồng tin với web, chữ khách thấy, quyền, main, gói 1.0.1.
Bài thử dùng chung có đổi: `thu/hen_toi_da.py` (đọc được sổ hẹn của Android 8; đời khác cho số như cũ), ba hàm nghe lời báo chuyển từ `buoc_7.sh` sang `nhac.sh`, `buoc_7.sh` gỡ App trước khi cài lại bản 1.0.1 ở cảnh trình duyệt quá cũ. Bước 0 đến 7 không bớt ca nào.
## Soát độc lập
Vòng 1 (8f3c051, 30.12.2026, đọc mã + thư viện 2.6.2 + chạy bộ đọc trên sổ thật): CHƯA ĐẠT, 0 nặng, 3 vừa, 7 nhẹ. Mã App: không có lỗi nặng, vừa. Chưa có kết quả máy lúc soát.
Vừa, đã sửa: bộ đọc sổ hẹn không thấy gì trên Android 8 → "đăng xuất: máy hết hẹn" luôn xanh (thêm hai mẫu sổ thật ở `thu/mau`, bản cũ đỏ 29·1, bản mới 30·0) · đối chứng "có hẹn" luôn xanh vì còn việc ngày mai → đòi lần hẹn ở gần · hướng dẫn thử không báo trước là Đăng xuất xoá sạch Kế hoạch trên máy.
Nhẹ, đã sửa: hướng dẫn theo từng đời máy, tên việc "Thử 3" dễ bị hiểu là thứ Ba, thiếu bước ghi âm · cảnh trình duyệt quá cũ không còn chạy bản 1.0.1 thật · kiểm gói thiếu biểu tượng và phần chỉ để thử.
Vòng 2 (2ffb292, 30.12.2026): ĐẠT phần đọc mã, 0 nặng, 0 vừa, 4 nhẹ; lỗi vòng 1 đã hết. Bốn điều nhẹ đã sửa: `noi_ngay` không làm lại khi web báo mất nối · ghi đúng mức về ca đỏ Android 16 · kiểm gói thêm đối chứng cho bản khai trong gói nộp · hướng dẫn nhắc cả chuyện đăng nhập tài khoản khác.
## Kết quả máy
Lượt `965c0aa` (runs/52649261574): bảy máy bài Bước 7 và 8 xanh hết. Bước 8: 22·0 trên Android 8, 10, 13, 14, 15 (hai trình duyệt), 16. Kiểm gói nộp 12·0. Hai máy chạy Bước 0 đến 6 cũng xanh hết (9, 51, 17, 81, 44 hoặc 43, 77, 38 · 0). Đã xem ảnh `b0_*`, `b6_*`, `b8_*`: Trang chủ đủ, lời báo đúng việc, chạm vào ra đúng bảng việc trên cả bảy máy.
Câu chữ dải giờ chính xác (H6): thêm ca vào `thu/buoc_8.sh`, web `7066eaa6`: XANH trên Android 14, 15 (hai trình duyệt), 16 ở `81a3386` (runs/52660082369), đã xem ảnh, nút mở thẳng công tắc của App. Bảy máy bài Bước 7, 8 xanh lần nữa ở `92a619e` (runs/52666853331; hai máy Bước 0 đến 6 của lượt đó bị dừng giữa chừng vì web đổi).
Web đổi sang `1d420808` (App KH soát, sửa ba chỗ nhẹ và một chỗ vừa: đăng xuất lúc phần riêng bị tắt mà không đóng App thì nhắc cũ nằm lại, không ai biết). Bài Bước 6 thêm cảnh đó: dải "Xoá nốt" ở Tài khoản, chạm một cái là máy sạch. Đã chạy lại đủ, xem dưới.
Lượt `c231594` (runs/52678194043, web `1d420808`): Bước 7, 8 xanh trên cả bảy máy (BUOC_8 25·0 ở Android 14 đến 16, 22·0 ở đời cũ; kiểm gói 13·0). Bước 0 đến 6 trên Chrome 124 xanh hết; BUOC_6 49·0 trên cả hai trình duyệt, có cảnh "Xoá nốt", đã xem ảnh. ĐỎ: BUOC_4 40·3 trên Chromium 162, ba ca cùng một cảnh "phần riêng bị máy tắt, mở lại App, khách chạm Nối lại".
## Chạm "Nối lại" có lúc không ăn trên Chromium mới (dừng hỏi 30.12 14:15, chủ quán trả lời AD4 = A lúc 14:33)
Lặp đúng cảnh đó ở nhánh dò `f96468d` (runs/52694824957), mã App không đổi: Chromium 162 hỏng 11, 10, 7 trên 40 vòng ở ba máy (28/120); Chrome 124 không hỏng vòng nào. Chạm lần hai được 25/28, ba vòng còn lại chạm lần ba mới được. Các lượt trước xanh cảnh này là do may.
Nguyên nhân, đo trên nhật ký: phần riêng xin cửa ngay khi trang báo tải xong. Trang tải quá nhanh thì lúc đó Chromium chưa gắn trang vào màn: nó trả `true` mà không bao giờ mở cửa, và mã App không xin lại. Xin TRƯỚC khi màn dựng xong (dòng `No manager!`) thì hỏng 31/31, xin SAU thì mở 56/56. Vì sao Chromium bỏ yêu cầu đó: suy từ mã `PostMessageHandler` bản main, chưa chứng minh.
App web thật: 2.177 lần xin cửa trong nhật ký Bước 6, 7, 8 của sáu lượt gần nhất, trên cả bảy máy, 0 lần không mở. Trang thử nhỏ, tải gần như tức thì nên mới gặp. Điện thoại nhanh, trang đã lưu sẵn: chưa đo.
Khác nguyên nhân mã phiên của AD3, nhưng cùng triệu chứng (không có dòng "cua mo") và cùng chỗ sửa. Chủ quán chỉ cho sửa thêm một lần họ lỗi này, nên KHÔNG sửa, chờ trả lời.
Đường đề xuất nếu được phép: xin rồi mà quá 2 giây cửa chưa mở thì xin lại, có giới hạn số lần. Gần giống `xinLaiNeuIm` đã gỡ (vô tác dụng với lỗi mã phiên của Chrome 124). Phải đo lại ở nhánh dò, có đột biến, và chắc rằng Chrome 124 không mất cửa ở trang sau (xin hai lần khi cửa ĐÃ mở là hỏng, đo ở Bước 1).
### Đã sửa (H8), đo ở nhánh dò `b6d23fd` (runs/52728778240)
Sửa ở `CauNoiWeb.xinCua`: Chrome nhận lời mà quá 2 giây chưa báo cửa mở thì xin lại trên cùng phiên, tối đa 3 lần một trang; cửa mở thì huỷ hẹn; khung sắp mở trang, Chrome tắt cũng huỷ.
- Chromium 162: ba máy × 40 vòng, 120/120 có cửa; 26 vòng (7, 10, 9) là nhờ tự xin lại. Tải lại 240/240, từ trang lạ về 30/30, trang lạ không nhận cửa lần nào.
- Chrome 124: 40/40, tải lại 80/80, từ trang lạ về 10/10, không vòng nào phải xin lại.
- Đột biến "nhận lời là thôi" (bản cũ): hỏng 5/20, đúng cảnh cũ (xin cửa trước `No manager!`).
- Cố ý xin thừa khi cửa đã mở, và xin lại khi cửa đang mở dở (30 ms, giả điện thoại chậm): cửa vẫn mở, tải lại vẫn có cửa (xin thừa 38/38, xin sớm 48/48, cả hai trình duyệt). Vậy "xin hai lần là hỏng trang sau" đo ở Bước 1 nay không gặp nữa; nhiều khả năng vì mã phiên đã đổi theo AD3, chưa chứng minh.
  Trong các vòng đột biến đó có 8 vòng bài thử không bấm được nút: máy cho mở Cài đặt nên màn Cài đặt che mất, không phải mất cửa (đã xem ảnh). Bài Bước 4 đã đóng Cài đặt trước khi chạm.
- "Xin sớm" trên Chromium hỏng 1 vòng vì cả ba lần xin đều trước lúc màn dựng xong: chờ đủ 2 giây là cần.
### Soát độc lập chỗ sửa: 0 nặng, 2 vừa, 5 nhẹ
Vừa 1 (điện thoại chậm có thể xin đôi): đo như trên, không hại. Còn phép hỏi `assetlinks.json` thật qua mạng yếu thì máy ảo bỏ qua, ghi ở Chưa kiểm. Vừa 2 (đột biến trong bài Bước 4 trông vào may rủi, hỏng kiểu gì cũng tính là bắt): thay bằng gói giả đúng cảnh trình duyệt bỏ quên lần xin đầu, chắc chắn, chạy được trên cả hai trình duyệt.
Nhẹ: đã huỷ hẹn khi Chrome tắt, sửa ba câu chú thích, thêm đột biến `xin_thua`. Trang tải lại giữa lúc đang hẹn thì có thể xin đôi: để nguyên vì đo không hại.
### Lượt đủ sau khi sửa: `153c6bb` (runs/52742524817), chín máy xanh hết
Bước 0 đến 6 trên Chrome 124 và Chromium 162: 9, 51, 17, 81, 51 hoặc 50, 77, 49 · 0. Bước 7: 102, 110, 108, 108, 107, 105, 105 · 0. Bước 8: 25·0 ở Android 14, 15, 16, 22·0 ở 8, 10, 13. Kiểm gói nộp 13·0.
Cảnh AD4: 10 vòng chạm "Nối lại" không hỏng vòng nào ở cả hai trình duyệt; "trình duyệt bỏ quên lần xin đầu" App tự xin lại; đột biến xin thừa bị bắt.
Đã xem ảnh `b0`, `b3` đến `b8`: Trang chủ đủ, lời báo đúng việc, chạm ra đúng bảng việc trên cả bảy máy. `b7_sau_don` trên Android 13, 14, 15, 16 với Chromium 162 hiện dải "Bật lại": đúng hợp đồng mục 1 (máy thiếu bộ nhớ dọn trang nằm nền), chạm một cái là được, y như lượt `965c0aa` và `c231594`.

## Phát hiện
- NGHI, chưa đo: `allowBackup="true"` thì lúc Google đang sao lưu App (ban đêm, vài giây) lời gọi dậy có thể bị bỏ, nhắc im tới lần mở App sau. Có sẵn từ 1.0.1. Đo và cân nhắc tắt ở bản sau.
- NGHI: gập / mở máy gập, chia màn hình, đổi cỡ chữ lúc App đang mở có thể mất nối như đổi nền tối (hợp đồng mục 1). Đóng App mở lại là hết.
- Trên Android 8, phần riêng bị tắt lúc trang đang mở rồi khách chạm "Bật lại": trang có thể chồng một lớp. Chưa kiểm.
- Gộp vào main là máy tự tạo Release v1.1.0: chỉ gộp khi chủ quán đã đồng ý.
## Chưa kiểm
Bản luật so thẳng với kho POS: lượt tự chạy không đọc được kho đó; sổ điều phối ghi `KHUON_LOI.md` ở POS vừa thêm bài ngày 30.12, bản chép ở đây còn là bản 29.12.
Vân tay thật, đơn đẩy thật; Android 5 đến 7, 9, 11, 12; App thật khi web chưa có `use_as_origin`.
Điện thoại thật: chờ chủ quán. Chrome hỏi `assetlinks.json` thật qua mạng yếu mất bao lâu, có quá 2 giây không (xem dòng `TQD_CUA` trong nhật ký máy).

## 01.01.2027 · chat Android
Hợp đồng mục 3.1 thêm câu "`ds` rỗng không bao giờ trả `TU_CHOI`" theo thư App KH 31.12 (khớp `NhacViec.dongBo` đang có). Mã App không đổi, không chạy lại máy ảo. App KH đã gộp phần web (PR #83, #84). Chờ KH-AND-4 rồi chạy lại Bước 6 đến 8 với web mới.

### Chạy lại với web `8e9b4e4f` (H9), 01.01.2027 chiều
ĐỔI: chỉ `thu/` và hồ sơ. PHẢI GIỮ NGUYÊN: mã App, số bản 1.1.0 (3), hợp đồng, main.
Thử trước bằng trình duyệt trên máy chat (máy chủ giả, không có phần riêng thật): web cũ `1d420808` đỏ ở ba cảnh người sau đăng nhập, xoá tài khoản, có mạng lại; web mới xanh cả ba. Kết quả điện thoại ảo (`995eabd`): Bước 0–5, 7, 8 xanh; Bước 6 ĐỎ vì một lỗi thật của App web (dấu "chưa xoá" bị trang nằm nền ghi lại sau khi đăng xuất) và ba chỗ của bài thử (đã sửa). CHƯA ĐẠT: lỗi web đã được App KH sửa (KH-AND-5, main `7fe1d8d9`, thư 2 ngày 01.01 18:25); chạy lại đủ ở `57949ea`: tám máy xanh hết, máy thứ chín đỏ Bước 6 vì máy ảo kẹt Chrome (xem `bang_chung_do.txt`), chạy lại riêng Bước 6 ở `b1903f7`: 86 · 0 trên cả hai trình duyệt. Lượt đủ để chốt `07a6a37`: chín máy xanh hết, ĐẠT.
Gói để ký: `ket-qua-may`, `ket_qua/viec/AND-2-8/07a6a37cf4ba5e61396a185dd28362a6e5888fd2/ket-qua-35-com.android.chrome-b7/tuquyduong-1.1.0-chua-ky.aab`, sha256 `3a234d86fab7974a5bf191fb5d4ff285acb69d9e2f5ba8370836bec535bda07a`.
Soát độc lập lượt 2: ĐẠT phần sửa (0 nặng, 0 vừa, 7 nhẹ), đã sửa các lỗi nhẹ. Lượt dò `91c37a8` sau khi sửa bài thử: 83 · 1 trên cả hai trình duyệt, chỉ còn lỗi của App web. Chi tiết `bang_chung_do.txt`.
Soát độc lập lượt 1: CHƯA ĐẠT, 0 nặng, 1 vừa, 8 nhẹ, đều ở bài thử và hồ sơ; đã sửa, lượt 2 soát lại ĐẠT.
Chưa kiểm: điện thoại Android thật.
Phát hiện (ngoài phạm vi, chưa làm): App đang mở mà Android không gọi được Chrome thì App đứng mãi ở màn chờ, trên máy ảo, tắt cả Chrome lẫn App rồi mở lại thì hết; chưa thử chỉ đóng và mở App. Chưa thấy giờ chờ tối đa nào trong nhật ký. Mới gặp một lần, khi bài thử tắt Chrome dồn dập.

### Chạy lại Bước 6 với web `e04f7a88` (H10), 02.01.2027 tối
ĐỔI: `thu/web_that.txt`, `thu/web_ham.js`, `thu/buoc_6.sh` (thêm 12 ca, không bớt ca nào), hồ sơ. PHẢI GIỮ NGUYÊN: mã App, số bản, gói chờ ký ở `07a6a37`, hợp đồng, main.
Thử trước bằng trình duyệt trên máy chat (máy chủ giả, giả dấu "đang trong App"): web `7fe1d8d9` còn chữ ở cả ba màn và mở được trắc nghiệm, web `e04f7a88` hết ở mọi chỗ, kết quả đã lưu còn nguyên ở cả hai. 
**Bước 6 ĐẠT** trên điện thoại ảo Android 15, hai trình duyệt: nhánh dò `1fe2be6` (run 53284353522), web `e04f7a88`, 98 đạt · 0 hỏng cả hai. Web trước `7fe1d8d9`, `ba81651` (run 53284357854): 90 đạt · 8 hỏng cả hai, đỏ đúng tám ca thể trạng. Dòng "TỔNG: CÓ BÀI HỎNG" của lượt `1fe2be6` là do luật của lượt `[chi 6]`, không phải có ca đỏ.
Đã xem ảnh. Android 15 Chrome 124: ba màn `b6_an_*` đúng. Chromium: Tài khoản, Kế hoạch đúng; `b6_an_trangchu` chụp ra màn Kế hoạch (trang đã ở Trang chủ khoảng 7 giây theo nhật ký máy chủ giả, màn còn hình cũ; nghi máy ảo vẽ chậm như các lượt trước, chưa chứng minh). Trang chủ trên Chromium xem ở `b6_hop_quyen`: không còn ô trắc nghiệm.
Lượt này KHÔNG chạy lại Bước 0 đến 5, 7, 8. Lần đủ gần nhất vẫn là `07a6a37` trên web `7fe1d8d9`.
Phát hiện: `da_ve` không phân biệt được hình màn cũ với màn mới, nên ảnh chụp ngay sau khi chuyển màn có thể là màn trước. Lần sửa bài thử kế tiếp nên chờ thấy chữ riêng của màn mới trên ảnh rồi mới chụp. Ca chữ không dựa vào ảnh nên không bị ảnh hưởng.
