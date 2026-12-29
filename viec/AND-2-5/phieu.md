# AND-2-5 — chuông của bạn: tiếng khách tự ghi âm, số lần kêu
Chủ quán giao 29.12.2026 07:54. Kế hoạch: `claude/KE_HOACH_ANDROID_29122026.md`, Bước 5. Dựng trên `viec/AND-2-4`.
## Mục tiêu
Nhắc việc kêu đúng tiếng khách đã ghi âm, đủ số lần khách chọn (1 đến 3, cách nhau 30 giây), kể cả khi App đã đóng. Khách xem hay gạt bỏ thông báo thì thôi kêu.
## Phạm vi
- `KhoTieng.java` (mới): hàm `luuTiengNhac` (nhận tiếng từng phần, kiểm là âm thanh thật), `xoaTiengNhac`, và đưa tiếng cho máy phát.
- `BaoNhac.java`: mỗi tiếng một nhóm thông báo (Android 8 trở lên gắn âm thanh vào nhóm, đặt rồi không đổi được). Không còn tiếng thì về nhóm thường.
- `NhacViec.java`, `SoNhac.java`, `HenGio.java`: nhắc có thêm `am_thanh`, `lan`; kêu xong lần này thì ghi sổ lần kêu kế.
- `HopThu.java` (hai hàm), `filepaths.xml` (chỗ để tiếng), `strings.xml` (tên nhóm), `HOP_DONG_CAU_NOI_ANDROID.md` mục 3.3.
- `thu/buoc_5.sh`, `thu/phat_tieng.py`, `thu/buoc_2.sh` (danh sách hàm có thêm hai tên), `thu/gia.sh` (cho thêm cờ trình duyệt), `thu/gia/trang.js`, `thu/dot_bien.sh`, `may_ao.yml` (thêm giờ chạy), `viec/AND-2-5/`.
Không thêm thư viện.
## Cách làm
- Tiếng nằm cạnh sổ nhắc, ở phần Android KHÔNG sao lưu lên Google. Máy phát của Android đọc qua FileProvider đang có, chỉ cấp quyền đọc cho đúng máy phát đó. App mà khách đã cho "Truy cập thông báo" thì Android tự cho đọc, không chặn được.
- Kêu lại là việc của máy, web chỉ gửi MỘT nhắc kèm `lan` (iPhone phải gửi ba nhắc): vẫn là một thông báo, không chồng ba cái, và 60 suất nhắc không bị chia ba.
- Android cho ít suất gọi dậy (ngủ sâu hay Tiết kiệm pin mà chưa có giờ chính xác, App ít mở, App hay dùng vừa mà sắp có nhắc khác): KHÔNG kêu lại, để dành suất cho nhắc sau.
- Sổ không ghi được (máy hết chỗ) thì không kêu lại, kẻo 30 giây reo một lần không dứt.
## Cấm
main, Release, tag, `dung_goi.yml`, số bản. Không ghi âm ở phần riêng (web ghi), không xin quyền micro. Không để tiếng ra chỗ App khác đọc được (thư viện nhạc, bộ nhớ chung). Không ghi tên tiếng ra nhật ký máy.
## Nghiệm thu
E1. Tiếng do trình duyệt ghi thật (MediaRecorder), kể cả dài 25 giây chia nhiều phần: lưu được, báo đúng số giây.
E2. Mã tiếng sai, phần sai thứ tự, quá nặng, quá dài, không phải âm thanh, quá 10 tiếng: từ chối, không để lại tệp dở, tiếng đang có còn nguyên.
E3. App đã đóng: nhắc kêu đúng tiếng đó (đo ở máy phát của Android, không chỉ đọc cài đặt). Khởi động lại máy vẫn vậy.
E4. `lan` 2: kêu hai lần, vẫn một thông báo. Khách gạt bỏ trước lần hai: không kêu nữa.
E5. Xoá tiếng: nhắc vẫn báo, bằng chuông thường; web biết tiếng nào máy không còn. Xoá hết (đổi khách): không còn tệp, không còn nhóm.
E6. Máy để im lặng: vẫn hiện nhắc, không phát tiếng.
E7. Tiếng chỉ nằm ở phần không sao lưu.
E9. Dời giờ một việc khi thông báo cũ còn nằm đó: lần báo mới vẫn kêu (lỗi có từ Bước 3, người soát chỉ ra).
E8. Bài thử đỏ trên mã Bước 4, có đột biến cho phần xoá tiếng và phần thôi kêu. Bước 0 đến 4 còn xanh. Soát độc lập cuối bước.
