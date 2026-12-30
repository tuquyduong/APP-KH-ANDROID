# App Android Tứ Quý Đường (Google Play)

Gói Android bọc trang **https://tuquyduong.com** (Trusted Web Activity — mở trang web trong Chrome, không thanh địa chỉ).
Web đổi gì thì App đổi theo, không phải nộp lại Google Play. Chỉ dựng lại khi: đổi tên / biểu tượng App, hoặc Google bắt nâng
`targetSdkVersion` (mỗi năm một lần, hạn thường 31.08).

Từ bản 1.1.0 gói có thêm phần riêng nằm trong máy: tự báo nhắc việc khi đã đóng App và không có mạng, kêu chuông khách tự ghi âm. Lịch nhắc vẫn do web
tính rồi gửi sang (`HOP_DONG_CAU_NOI_ANDROID.md`); đổi phần này thì phải dựng gói mới. Trình duyệt quá cũ thì App chạy như bản 1.0.1.

- Mã gói: `com.tuquyduong.app` (cố định mãi, không đổi được sau khi lên Google Play).
- Khung sinh bằng Bubblewrap (`twa-manifest.json`); sửa tay `app/build.gradle`: `targetSdkVersion 36` (Google Play bắt từ 31.08.2026).
- Dựng: đẩy lên main → GitHub Actions dựng `tuquyduong-chua-ky.aab` (Release). Nhớ tăng `appVersionCode` / `versionCode` + `versionName` mỗi bản.
- **Khoá ký KHÔNG nằm ở đây.** Khoá tải lên do chủ quán giữ; Google Play giữ khoá ký App (Play App Signing).
- Liên kết web ↔ App: `https://tuquyduong.com/.well-known/assetlinks.json` (kho APP-KH, `public/.well-known/`) phải có vân tay SHA-256
  của khoá tải lên VÀ của khoá ký App do Google Play cấp (xem trong Play Console › Kiểm tra và phát hành › Thiết lập › Tính toàn vẹn của ứng dụng).
