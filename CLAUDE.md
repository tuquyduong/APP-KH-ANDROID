# App Android Tứ Quý Đường — luật làm việc trong kho này

Luật chung của chủ quán và khuôn lỗi (chép NGUYÊN từ kho POS, không sửa ở đây; `ci/luat.sh` canh):

@LUAT_XAY_APP.md

@KHUON_LOI.md

## 1. App này là gì
Khung Android mở `https://tuquyduong.com` (Trusted Web Activity). **Khung KHÔNG giữ tiền, điểm, ví, giá, khách, đơn** (luật mục 2, 5): không gọi
`/api/kh`, không giữ phiên đăng nhập. Khung chỉ làm việc máy mới làm được: nhắc việc khi đóng App, chuông, quyền. Chữ, màn, luật nhắc nằm ở App web (kho APP-KH).

## 2. Áp luật chung vào kho này (AND-2)
| Luật | Ở đây nghĩa là |
|---|---|
| 1.2, 1.3 đơn giản, dùng lại | giữ khung đang có, thêm phần nhỏ nhất; mỗi lớp Java một việc |
| 2 một nguồn, một chỗ | lịch nhắc tính ở App web (`src/nhacMay.js`); khung chỉ nhận danh sách đã tính và đặt. Không tính lại lịch lặp, âm lịch ở khung |
| 2 giờ Việt Nam | giờ hẹn nhận dạng `YYYY-MM-DDTHH:mm:ss` giờ VN, đổi sang mốc thời gian một chỗ; có ca thử máy đặt múi giờ khác |
| 3 tên, thư viện | tên tiếng Việt không dấu; hằng số có tên, một chỗ; không thêm thư viện nếu phiếu không ghi |
| 4 bảo mật | chỉ nhận tin từ `https://tuquyduong.com`; không ghi tên việc ra log; bí mật không vào kho |
| 6 rà lỗi | bài thử phải ĐỎ trên bản trước khi sửa; có đột biến + đối chứng cho phần bảo mật, xoá dữ liệu khi đổi khách |
| 9 không ảnh hưởng | nhánh `viec/AND-2-*`, không đẩy main; bài thử của mọi bước trước chạy lại; khách đang dùng web, App iPhone không đổi gì |

## 3. Hồ sơ mỗi bước (`ci/luat.sh` canh, thiếu là đỏ)
`viec/<nhánh>/phieu.md` (Mục tiêu, Phạm vi, Cấm, Nghiệm thu), viết TRƯỚC mã · `trang_thai.md` có mục `## Ảnh hưởng` (cái gì đổi, cái gì phải giữ
nguyên) và `## Chưa kiểm` · `bang_chung_do.txt`: bài nào đỏ trên bản trước, dòng `SỐ CA <bài>: N`.

## 4. Chạy
`bash thu/tinh.sh` ở máy nào cũng chạy được. Dựng + điện thoại ảo: commit có `[may]` ở dòng đầu trên nhánh `viec/AND-2-*`, kết quả ở nhánh `ket-qua-may`.
Xem cả ẢNH: bài chữ xanh mà ảnh sai là xanh oan (đã gặp ngay lượt đầu, xem `viec/AND-2-0/bang_chung_do.txt`).
Kế hoạch và tiến độ: tài liệu dự án `claude/KE_HOACH_ANDROID_29122026.md`, `claude/TIEN_DO_ANDROID_TUCHAY.md`; sổ điều phối đọc trước tiên.
