# AND-2-2 — hợp đồng cầu nối: hai bên nói cùng một thứ tiếng
Chủ quán giao 29.12.2026 07:54. Kế hoạch: `claude/KE_HOACH_ANDROID_29122026.md`, Bước 2. Dựng trên `viec/AND-2-1`.
## Mục tiêu
Có một hợp đồng viết rõ, và phần riêng chỉ hiểu tin đúng hợp đồng: tin sai dạng, quá dài, hàm lạ không làm hỏng gì.
## Phạm vi
- `HOP_DONG_CAU_NOI_ANDROID.md` (mới).
- `app/src/main/java/com/tuquyduong/app/HopThu.java` (mới): đọc tin, gọi đúng việc, trả lời. `ThongTinKhung` là việc đầu tiên. Việc của Bước 3, 4, 5 chưa có thì trả `KHONG_CO_PLUGIN`.
- `CauNoiWeb.java`: người nhận mặc định là `HopThu`. `app/src/debug/DoiTinThu.java`: chỉ dội tin của bài đếm, tin khác đưa cho `HopThu`.
- `thu/buoc_2.sh`, `thu/gia/trang.js`, `thu/dot_bien.sh`, `viec/AND-2-2/`.
Không thêm thư viện (dùng `org.json` có sẵn trong Android).
## Cấm
main, Release, tag, `dung_goi.yml`, số bản. Không đặt nhắc, không xin quyền ở bước này. Không ghi nội dung tin ra nhật ký.
## Nghiệm thu
B1. `thongTinKhung` trả đúng số cầu nối, số bản App, danh sách hàm; đúng `so` đã gửi; mỗi lời gọi trả đúng một lần.
B2. Hàm lạ trả `KHONG_CO_PLUGIN`.
B3. Tin rác (không phải JSON, thiếu `tqd`, `tqd` khác 1, `so` sai, thiếu `ham`, dài quá 100.000 chữ) bị bỏ, không trả lời, App không chết; ngay sau đó lời gọi đúng vẫn được trả. Tin dài ĐÚNG 100.000 chữ vẫn nhận.
B4. Tin từ trang khác, từ App lạ: đã chặn ở Bước 1, chạy lại vẫn xanh.
B5. Bài thử đỏ trên bản Bước 1. Đột biến: bỏ chặn độ dài, bỏ kiểm `tqd` thì bài phải đỏ. Bước 0, 1 còn xanh.
