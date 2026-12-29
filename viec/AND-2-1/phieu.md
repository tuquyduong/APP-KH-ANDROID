# AND-2-1 — cửa quyết định: web và máy nói chuyện được với nhau không
Chủ quán giao 29.12.2026 07:54. Kế hoạch: `claude/KE_HOACH_ANDROID_29122026.md`, Bước 1.
## Mục tiêu
Biết chắc Cách 1 (giữ khung Trusted Web Activity, web và phần riêng nói chuyện bằng `postMessage`) có đủ tin cậy để đặt nhắc việc không. Cuối bước ghi rõ: chọn Cách 1, hay dừng hỏi.
## Phạm vi
- `app/src/main/java/com/tuquyduong/app/CauNoiWeb.java` (mới): giữ kết nối với Chrome, mở cửa, gửi và nhận chữ. Chưa hiểu nội dung tin (để Bước 2).
- `LauncherActivity.java`: gắn cửa đó vào khung. `AndroidManifest.xml`: thêm dịch vụ `PostMessageService` của thư viện androidx.browser ĐÃ có sẵn trong khung.
- `app/src/debug/`: phần dội lại tin, CHỈ có trong gói thử.
- `thu/buoc_1.sh`, `thu/gia/` (máy chủ giả, trang giả), hàm chung `dat_chrome` ở `thu/chung.sh`, `viec/AND-2-1/`.
- Lượt 29.12 10:10 thêm: `thu/gia.sh` (phần máy chủ giả dùng chung), `thu/app_la/` (App lạ để thử, dự án riêng, gói phát hành không biết tới), `thu/dot_bien.sh` + `ci/dung_thu.sh` (bản App bị phá một chỗ để đối chứng).
- Sau soát vòng 1: `ci/dung_thu.sh` dựng thêm bản rút gọn mã như phát hành (ký khoá thử); `may_ao.yml` chạy thêm một máy ảo dùng Chromium mới nhất của Google (`thu/chromium_moi.sh`), vì Chrome từ 160 đổi luật phiên.
Không thêm thư viện vào App.
## Cấm
main, Release, tag, `dung_goi.yml`, `twa-manifest.json`, số bản. Không mở trang thật ở bài này: trên máy ảo tên `tuquyduong.com` trỏ về máy chủ giả. Không nới bài thử Bước 0. Không chuyển sang Cách 2.
## Nghiệm thu
A1. Mở App: cửa mở được; 100 tin web → máy → web đủ, đúng thứ tự, không trùng; 100 tin máy → web cũng vậy.
A2. Vẫn đủ 100 cả hai chiều sau khi: ra màn chính rồi vào lại, xoay máy, mất mạng, tải lại trang.
A3. Chrome bị tắt khi ở nền, phần riêng bị tắt khi ở nền: mở lại App thì cửa mở lại được. Cả hai cùng bị tắt: khách chạm một nút trên trang thì cửa mở lại được.
A4. Sang trang lạ trong cùng cửa sổ: trang lạ không nhận được cửa, tin của nó không tới máy. Về lại trang mình thì cửa mở lại.
A5. Bài thử đỏ trên bản Bước 0. Bước 0 còn xanh. App không chết lần nào.
A6. App lạ gọi thẳng dịch vụ nhận tin: bị bỏ qua; bản bị gỡ phép kiểm thì tin lọt (đối chứng). A7. Khách đóng App (phím Lùi, vuốt bỏ) thì hai bên buông nhau; mở lại vẫn có cửa.
A8. Soát độc lập cuối bước, tối đa ba vòng.
