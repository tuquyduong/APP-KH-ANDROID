# AND-2-7-do4 — nhánh DÒ của Bước 7 (không gộp, không tính là đạt)
## Mục tiêu
Lượt 05b3cb7, Android 16: một ca đỏ "vuốt bỏ App rồi mở lại: việc mới sang máy". Lặp đúng cảnh đó 18 lần, in nhật ký, để biết là lỗi App hay của máy ảo, và gặp bao nhiêu phần.
## Phạm vi
`thu/buoc_7.sh` (chỉ ở nhánh này: vòng lặp), `.github/workflows/may_ao.yml` (hai máy), `viec/AND-2-7-do4/`. Kết luận chép về `viec/AND-2-7`.
## Cấm
Mã App, main, Release, tag. Không gọi web thật hay POS thật.
## Nghiệm thu
Đếm được số vòng hỏng; vòng hỏng nào cũng có nhật ký.
