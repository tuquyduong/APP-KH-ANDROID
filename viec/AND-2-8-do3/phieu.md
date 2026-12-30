# AND-2-8-do3 — nhánh DÒ của Bước 8 (không gộp, không tính là đạt)
## Mục tiêu
Lượt c231594, Android 15 + Chromium 162, bài Bước 4: máy tắt phần riêng lúc App nằm nền, mở lại App, khách chạm "Nối lại máy" mà 90 giây sau vẫn không có cửa (43 ca thì 3 đỏ, cùng một cảnh). Các lượt trước cảnh này xanh. Lặp đúng cảnh đó nhiều lần, có nhật ký máy, để biết nguyên nhân và gặp bao nhiêu phần; xem chạm lần hai có cứu được không.
## Phạm vi
`thu/buoc_7.sh` (chỉ ở nhánh này: vòng lặp), `.github/workflows/may_ao.yml` (bốn máy), `viec/AND-2-8-do3/`. Kết luận chép về `viec/AND-2-8`.
## Cấm
Mã App, main, Release, tag. Không gọi web thật hay POS thật.
## Nghiệm thu
Đếm được số vòng hỏng; vòng hỏng nào cũng có nhật ký.
