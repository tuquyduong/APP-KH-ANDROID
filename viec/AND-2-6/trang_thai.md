# AND-2-6 — trạng thái
Viết trước trong lúc máy chạy đủ mọi bước cho Bước 5 (`viec/AND-2-5` `c81bd0f`), chưa tính là đã sang bước.
## Ảnh hưởng
ĐỔI: bài thử và cách dựng thử (thêm hai bản App web để chạy trên máy ảo). Mã App: một chỗ ở `CauNoiWeb.java`, khách đã đóng App mà Chrome gọi phần riêng dậy thì không nối, không xin cửa nữa.
PHẢI GIỮ NGUYÊN: bài thử Bước 0 đến 5 vẫn dùng trang giả như cũ; web thật, POS thật không bị gọi.
## Chưa kiểm
- Đủ mọi bước với chỗ sửa ở CauNoiWeb. Điện thoại thật; Android khác bản 15.
- `assetlinks.json` trên web thật chưa có `use_as_origin`: máy ảo đang bỏ qua phép kiểm đó, nên xanh ở đây chưa có nghĩa là App thật nói chuyện được.
- Bản luật so với kho POS: lượt theo lịch không đọc được kho POS, vẫn dùng bản chép `9ca9986b`.
