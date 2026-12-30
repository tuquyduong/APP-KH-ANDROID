# AND-2-7 — trạng thái
Viết trước trong lúc máy chạy lượt cuối của Bước 5 (`b766c99`) và Bước 6 (`d21b444`), chưa tính là đã sang bước.
## Ảnh hưởng
ĐỔI trong mã App, do soát độc lập và máy đo chỉ ra:
- `CauNoiWeb.maPhienDeMoTrang`: App mở từ đầu (màn khung là màn gốc) thì một mã phiên mới; khung mở chồng lên trang đang mở (chạm lời nhắc, "Bật lại") thì giữ mã. Từ Android 9 nhớ mã trong `SharedPreferences` `cua_noi` (một số ngẫu nhiên, không phải dữ liệu khách) để phần riêng sống lại dùng đúng mã. Android 8 trở xuống: App chạy lại cũng là mã mới, như `b59525d`.
- Đã gỡ `xinLaiNeuIm` (vô tác dụng).
- `HenGio.hen`: Android 9 đến 11, khi Android xếp App vào nhóm ít mở thì hẹn kiểu báo thức (thanh trạng thái có biểu tượng báo thức).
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
Nặng: Android 8, khách vuốt bỏ App rồi mở lại lúc trình duyệt còn sống thì mất nối hẳn: 13 lần App chạy lại, 0 lần cửa mở; việc mới không sang máy, đăng xuất không xoá được nhắc cũ. Mình đọc lại nhật ký eeab3e5 thấy đúng. Do trình duyệt nhớ địa chỉ nhận tin của tiến trình đã chết theo mã phiên → đổi mã phiên, có đột biến `phien`. Lần sửa 1 (mã mới mỗi lần App chạy lại, `b59525d`): hết lỗi này trên Android 8; mã cũ thì chạm "Bật lại" cũng không cứu được (đột biến). Còn một lỗi KHÁC, xem vòng 3.
Vừa, đã sửa trong bài thử: ca "nối được ngay" chỉ đọc dấu cũ nên luôn xanh → nay đặt việc thật; mọi ca đều tắt cả trình duyệt trước khi mở lại → thêm cảnh vuốt bỏ App (đặt việc, đăng xuất) và cảnh Lùi thoát rồi máy tắt phần riêng; ca chạm lời nhắc lúc App đang mở đứng sẵn ở Kế hoạch nên luôn xanh → nay đứng ở Trang chủ, chạm thông báo thật; chuông chỉ xem tên nhóm → nay nghe máy phát của Android; thiếu lượt giữ bản 1.0.1 → đã chạy, đỏ 12·4 (`10318be`).
Nhẹ, đã sửa: `coManTrongMay` bọc từng mục; `sang_may` đọc lại khi sổ trượt một nhịp; ảnh phải vẽ xong mới tính.
Vòng 3 (lượt b59525d + mã sau đó): CHƯA ĐẠT, 1 nặng, 3 vừa, 6 nhẹ.
Nặng: Chrome đời cũ (124 trên Android 15, 138 trên Android 8 và 10), khách bấm Lùi hay vuốt bỏ rồi mở lại App lúc Chrome còn sống: trang đầu có cửa, trang tải sau thì mất; đăng xuất lúc đó để lại nhắc và chuông. Chromium 162 không bị. Đã thử đổi mã phiên mỗi lần mở trang (nhánh dò `891f43c`, chỉ Android 8), rồi bỏ: phải kèm lưu mã xuống máy và làm chồng trang. Lần sửa 3: phần riêng không nghe web chào trong 2 giây thì tự xin cửa lại, đúng cho mọi đời Chrome; có đột biến `xin_mot`.
Vừa: chuông ở Android 8, 10 chưa đo được bằng máy phát → đọc nhật ký `891f43c`: máy ảo Android 8 ở lần bật đầu tiên tắt tiếng thông báo của MỌI App, cả Chrome, không phải App mình; sau khi khởi động lại thì có phát. Bài thử nay bắt buộc đo tiếng sau khi khởi động lại trên mọi đời; Android 10 còn phải đọc sổ máy phát · Android 10 khởi động lại xong xếp App vào nhóm 50, nhắc bị giữ tới khi cắm sạc đủ 10 phút → hẹn kiểu báo thức · trang chồng: không còn vì đã bỏ cách đó.
Nhẹ, đã sửa trong bài thử: sổ rỗng cả ba nhịp là hỏng; đếm số giây có tiếng; tắt phần riêng thật và có đối chứng. `coManTrongMay`: vô hại, chưa có ca nào chứng minh có ích.
## Lần sửa 3 KHÔNG đạt, dừng hỏi chủ quán (30.12.2026)
Lượt `37dd5fc` (runs/52590894815): Android 8 95·6, Android 10 97·6, Android 15 Chrome 124 95·5. `xinLaiNeuIm` vô tác dụng: xin đủ 3 lần, Chrome đều trả `true` mà không lần nào có dòng "cua mo". Khách mở lại App lúc Chrome còn sống, sang trang thứ hai là mất nối; đăng xuất lúc đó để lại nhắc và chuông (Android 10, 15). Có lần chạm "Bật lại" cũng không cứu (Chrome 124).
Nguyên nhân, đọc mã Chromium `chrome/android/java/src/org/chromium/chrome/browser/browserservices/PostMessageHandler.java`, thẻ 124.0.6367.219 và 138.0.7179.0 (hai bản cùng cách làm), khớp nhật ký:
- `reset()`: mã phiên đã từng xin cửa (`mPostMessageSourceUri` khác null) thì Chrome gắn người canh; trang thứ hai tải xong là người canh gọi `disconnectChannel()`, đặt `mWebContents = null`.
- `initializeWithPostMessageUri()`: `mWebContents` null thì không mở cửa, nên xin lại bao nhiêu lần cũng vô ích.
- Mã phiên mới tinh thì `reset()` thoát sớm, không gắn người canh: đó là lý do mở App từ đầu luôn chạy. Bản main của Chromium đã viết lại đoạn này; bản nào bắt đầu có thì chưa tra.
**Chủ quán chọn A, 30.12 04:20: sửa thêm ĐÚNG MỘT LẦN, còn đỏ vì lỗi này thì dừng hẳn.** Đường đề xuất lúc đó: mỗi lần MỞ TRANG dùng một mã phiên mới, ở mọi đời Android; từ Android 9 lưu mã xuống máy vì phần riêng bị tắt rồi được gọi dậy phải dùng lại đúng mã đó; gỡ `xinLaiNeuIm`. Đã đo một phần: Android 8 `891f43c` 97·1, đỏ còn lại là tiếng máy ảo.
Lần sửa 4 (chủ quán cho phép) hẹp hơn đề xuất một điểm: chỉ đổi mã khi App mở TỪ ĐẦU, vì Bước 1 đo thấy đổi mã lúc trang đang mở thì trang chồng thêm lớp (đường C, lượt 38af854). Bài thử siết: mọi cảnh mở lại App phải nối được NGAY, không nhận đường "Bật lại" nữa; thêm ca phần riêng bị tắt lúc trang đang mở, ca trang không chồng lớp; đột biến `phien` (mọi đời có Chrome dưới 150), `quen_phien` (Android 9 trở lên); sửa cách nghe lời báo bị sót dòng.
Giới hạn chưa xử lý, có dò trong bài: Chrome đời cũ mất cửa lúc trang đang mở (đổi nền sáng / tối) thì chạm "Bật lại" vẫn giữ mã cũ, có thể chỉ được một trang; đóng App mở lại là hết.
Các ca đỏ khác của lượt này:
- Ba ca "App đang mở ở Trang chủ" đến "chạm lời nhắc lúc App đang mở", cả ba máy: dấu nối cũ vẫn là 1 mà việc mới không sang. Hợp với lỗi trên, chưa chứng minh riêng. Trang chủ không có dải nào báo khách biết đã mất nối.
- Android 8 "đóng App: máy có báo" và "không sớm": ĐỎ OAN, `b7_logcat.txt` có báo lúc 19:18:00, trễ 3 ms; tệp nghe `buoc_7_nhac.txt` sót dòng đó. Phải sửa cách nghe, chưa sửa.
- Tiếng ở Android 8, 10 lần chạy đầu: chưa kết luận; bản đo lại sau khi khởi động lại (`e2179e1`) CHƯA chạy. Android 10 "phần riêng đã bị tắt" là đối chứng hỏng của lệnh tắt cũ, `e2179e1` đã đổi lệnh, chưa chạy.
- ĐẠT trên máy: Android 10 khởi động lại báo trễ 8 ms dù vẫn bị xếp nhóm 50 (trước đó khoảng 5 phút) → chỗ sửa `HenGio` có tác dụng, mới một lượt.
Bước 6 ở `b59525d`: chữ xanh hết cả hai trình duyệt, nhưng ảnh Chrome 124 `b6_cham_mo`, `b6_dung_gio` trắng, `b6_mat_noi` không có dải "Bật lại". Ảnh Chromium 162 đủ. Chưa ghi đạt.
## Kết quả lần sửa 4
Lượt `9a8aba7` (runs/52616906738), bài Bước 7: Android 8 100·0, 14 107·0, 15 Chrome 124 106·0, 15 Chromium 162 104·0, 16 104·0; Android 10 105·4, 13 104·3. Lỗi mất nối khi mở lại App hết trên cả bảy máy, đăng xuất sạch, trang không chồng lớp.
Ca đỏ ở Android 10, 13 là của bài thử: `run-as … kill` không tắt được phần riêng khi trang còn mở (số tiến trình không đổi) → tắt bằng `TatThu`, chỉ có trong gói thử; máy ảo Android 10 ở lần bật đầu không phát tiếng, như Android 8 → máy ảo Android 8, 10 khởi động lại một lần trước khi thử, và BỎ ngoại lệ về tiếng. Lượt dò `f53f104` (runs/52627608557, `[chi 7]`): Android 8 101·0, 10 109·0, 13 107·0; hai đột biến bị bắt.
Xem ảnh lượt đó bắt thêm một xanh oan: `b7_cham_luc_mo` ở Android 10, 13 còn là Trang chủ. Chưa rõ là chụp sớm hay màn không đổi → thêm phép `thay_nut` (nút phải có trên ẢNH), dùng cho cả Bước 6, 7, có mẫu phải từ chối ở `thu/tinh.sh`.
Dò: đổi nền tối lúc App đang mở thì trang đang đứng mất nối (đã ghi ở hợp đồng), sang trang khác là nối lại ngay ở Android 13 đến 16; Android 8 có lần phải chạm "Bật lại". Bỏ phép `baseActivity` ở `coManTrongMay` không làm hỏng gì ở mọi đời: chưa chứng minh được phép đó có ích.
## Lượt đủ 05b3cb7 (runs/52636584541)
Bước 0 đến 6 xanh trên cả hai trình duyệt (9, 51, 17, 81, 44 hoặc 43, 77, 38 · 0). Bài Bước 7: Android 8 102·0, 10 110·0, 13 108·0, 14 108·0, 15 Chrome 124 107·0, 15 Chromium 162 105·0, 16 104·1. Đã xem ảnh: chạm lời nhắc lúc App đang mở ra đúng bảng việc trên cả bảy máy; `b6_cham_mo`, `b6_dung_gio`, `b6_mat_noi` trên Chrome 124 vẽ đủ.
Ca đỏ duy nhất, Android 16 "vuốt bỏ App rồi mở lại: việc mới sang máy", KHÔNG phải lỗi mất nối cũ (lỗi cũ là không có dòng "cua mo"): nhật ký máy có "cua mo" sau cả ba lần tải trang (23:47:24, :32, :38), và Wi-Fi của máy ảo rớt 23:47:37 đến :45 (`CTRL-EVENT-DISCONNECTED`), ngay sau khi trang tải. App web hỏi `/toi` không được thì chưa biết khách là ai nên không đặt nhắc (`App.jsx` `choPhepDat`, `nhacAndroid.js` `dongBoMay`): đúng thiết kế, và lúc đó màn Kế hoạch cũng không cho lưu việc nên khách không mất nhắc âm thầm. Bài thử ghi thẳng việc vào kho nên không thấy câu báo. Phần "`/toi` không trả lời" là suy ra từ mã và giờ rớt mạng, trang không ghi nhật ký.
Đối chứng: nhánh dò `579e4b4` (runs/52645250832) lặp đúng cảnh đó 18 lần mỗi máy, Android 15 và 16: 36/36 nối được ngay.
Sửa bài thử: `noi_ngay` làm lại đúng một lần CHỈ khi nhật ký máy ghi Wi-Fi ngắt giữa ca, có in ra. Mã App không đổi.
Báo App KH: mạng rớt lúc mở App thì web chỉ hỏi lại "khách là ai" ở lần mở sau (`App.jsx`, chỗ gọi `cuaToi.lay()`), trong lúc đó khách không lưu được việc.
## Phát hiện
- Android 10 ảo + Chromium 162: bộ vẽ của trình duyệt sập 25 lần một lượt (các đời khác 0 lần), màn đen kể cả với bản 1.0.1, trang đứng cả chục giây. Lỗi của máy ảo, không phải App → Android 10 chuyển sang Chromium 138.
- Chrome 69 và 74 (có sẵn trên máy ảo Android 8, 10, không cập nhật): App web hiện màn trắng, ở bản 1.0.1 cũng y như vậy. Điện thoại thật tự cập nhật Chrome nên hiếm gặp. Báo App KH.
- Lượt d21b444, Chrome 124, 29.12 20:51 giờ Việt Nam: Trang chủ web thật mất hết kiểu trình bày một lần (1 trong 36 ảnh từ trước tới nay), vài phút sau khi App KH lên web bản mới. Bài Bước 0 đã báo xanh oan, nay siết lại. Nguyên nhân chưa biết. Báo App KH.
## Android 10 khởi động lại
Nhánh dò `8e4ec12` (runs/52572300893): đặt nhắc rồi khởi động lại bằng ba cách, kể cả bấm nút nguồn như khách, đều đúng giờ (7 đến 114 ms, nhóm 10). Trong bài Bước 7 thì năm lượt liền trễ 288 đến 317 giây, nhóm 50 (b59525d, đã tắt máy đúng cách). Chưa rõ vì sao Android quên; đã đổi cách hẹn để không phụ thuộc vào nhóm, và in thêm sổ của Android trước, sau khi khởi động lại.
Hai ca chạm lời nhắc lúc App đang mở trên Android 10: 3/3 lần đạt ở nhánh dò; ca đỏ ở eeab3e5 là do bộ vẽ của Chromium 162 sập trên máy ảo.
## Chưa kiểm
- `noi_ngay` bản làm lại khi Wi-Fi rớt: chưa chạy trên máy.
- Vân tay thật, đơn đẩy thật từ máy chủ quầy: máy ảo không có tài khoản Google, chỉ so câu trả lời của trình duyệt giữa 1.0.1 và bản mới.
- Trang web cố ý khoá cỡ chữ theo thiết kế, nên cỡ chữ to của máy có thể không ăn vào trang; bài thử in số đo ra.
- Điện thoại thật; máy của hãng hay tắt App chạy nền (Xiaomi, Oppo, Vivo…); Android 5 đến 7, 9, 11, 12.
