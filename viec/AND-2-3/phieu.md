# AND-2-3 — nhắc việc nằm trong máy
Chủ quán giao 29.12.2026 07:54. Kế hoạch: `claude/KE_HOACH_ANDROID_29122026.md`, Bước 3. Dựng trên `viec/AND-2-2`.
## Mục tiêu
App web gửi danh sách nhắc đã tính, máy tự báo đúng giờ kể cả khi khách đã đóng App và không có mạng. Chạm vào là mở đúng việc.
## Phạm vi
- `app/src/main/java/com/tuquyduong/app/`: `NhacViec` (nhận danh sách, báo nhắc tới giờ, hẹn lần kế) · `SoNhac` (sổ nhắc trên máy) · `HenGio` (đổi giờ Việt Nam, hẹn máy gọi dậy) · `BaoNhac` (hiện, xoá thông báo) · `ChuongHen` (nơi máy gọi dậy).
- `HopThu.java`: thêm hàm `dongBoNhacMay`. `LauncherActivity.java`: mở App thì rà lại sổ. `AndroidManifest.xml`: quyền chạy sau khi khởi động lại máy, nơi nhận lời gọi (không mở cho App khác). `strings.xml`: tên nhóm thông báo.
- `HOP_DONG_CAU_NOI_ANDROID.md`: chi tiết `dongBoNhacMay`; bỏ `khiChamNhac` (chạm nhắc thì App mở thẳng đường dẫn, không cần báo riêng).
- `thu/buoc_3.sh`, `thu/hen_toi_da.py`, `thu/do_tre.py`, `thu/gia/trang.js`, `thu/dot_bien.sh`, `thu/gia.sh` + `thu/buoc_1.sh` (dời một hàm chung), `thu/buoc_2.sh` (danh sách hàm có thêm một tên), `may_ao.yml` (thêm giờ chạy), `viec/AND-2-3/`.
Không thêm thư viện.
## Cách làm
Sổ giữ tối đa 60 nhắc; máy chỉ giữ MỘT lần hẹn là nhắc gần nhất. Tới giờ thì báo hết nhắc đã tới, gạch khỏi sổ, hẹn lần kế. Một chỗ làm, nên khởi động lại, cập nhật App, mở App đều gọi đúng hàm đó.
Khi chưa có quyền "giờ chính xác" (Bước 4), Android được phép gọi trễ tới 75% khoảng chờ, nhiều nhất một tiếng. Nên hẹn dậy SỚM hơn, chưa tới giờ thì hẹn tiếp: trễ nhiều nhất khoảng 10 phút khi khách hay mở App. App lâu không mở thì Android cho rất ít suất gọi dậy, nên hẹn thẳng giờ nhắc, có thể trễ tới một giờ (sửa sau soát vòng 1; bản đầu hứa 2 phút là sai).
## Cấm
main, Release, tag, `dung_goi.yml`, số bản. Không xin quyền ở bước này (Bước 4), không chuông riêng (Bước 5). Không xin `USE_EXACT_ALARM`. Không tính lại lịch lặp hay âm lịch. Không ghi tên việc ra nhật ký máy, không để tên việc vào phần sao lưu lên Google.
## Nghiệm thu
C1. Danh sách sai (hơn 60, thiếu trường, giờ sai, đường dẫn lạ) trả `LOI` và KHÔNG đụng sổ cũ. Đúng 60 thì nhận.
C2. Vẫn báo khi: đóng App, tắt mạng, máy ngủ sâu, đổi múi giờ, cập nhật App, khởi động lại máy (kể cả nhắc tới giờ lúc máy đang tắt). Ghi độ trễ thật từng trường hợp; không báo sớm, trễ không quá mức Android cho phép (75% khoảng chờ, tính từ giờ web đã gửi chứ không tin số App tự khai).
C3. Không báo hai lần, kể cả khi web gửi lại nhắc vừa báo. Không mất nhắc: nhắc đã tới giờ mà chưa kịp báo thì báo trước khi thay danh sách; đồng hồ máy bị chỉnh tới rồi chỉnh lại thì nhắc gửi lại vẫn được nhận.
C4. Danh sách mới thay TOÀN BỘ danh sách cũ. Danh sách rỗng (đăng xuất, đổi khách): không còn nhắc nào kêu, thông báo đang hiện cũng mất, sổ bị xoá. Có đột biến cho từng vế.
C5. Chạm thông báo: App mở đúng đường dẫn của việc.
C6. Tên việc chỉ nằm trong phần không sao lưu của App; không có trong nhật ký máy.
C7. Bài thử đỏ trên mã Bước 2. Bước 0, 1, 2 còn xanh. Soát độc lập cuối bước, tối đa ba vòng.
