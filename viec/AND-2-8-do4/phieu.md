# AND-2-8-do4 — nhánh DÒ của Bước 8 (không gộp, không tính là đạt)
## Mục tiêu
Đo chỗ sửa H8 của `viec/AND-2-8/phieu.md` (chủ quán trả lời AD4 = A) bằng đúng cảnh đã hỏng 28/120 vòng ở `f96468d`, trước khi chạy đủ mọi bước.
## Phạm vi
`thu/buoc_7.sh` (chỉ ở nhánh này: vòng lặp), `ci/dung_thu.sh` (ba bản đột biến), `.github/workflows/may_ao.yml` (sáu máy), `viec/AND-2-8-do4/`. Kết luận chép về `viec/AND-2-8`.
## Cấm
Mã App khác bản ở `viec/AND-2-8`, main, Release, tag. Không gọi web thật hay POS thật.
## Nghiệm thu
D1. Bản sửa, Chromium 162: 120 vòng, vòng nào chạm "Nối lại" cũng có cửa; đếm được bao nhiêu vòng nhờ tự xin lại mới có.
D2. Bản sửa, Chrome 124: 40 vòng có cửa, tải lại trang hai lần liền vẫn có cửa.
D3. Cứ bốn vòng một lần: sang trang lạ đợi quá hạn xin lại, trang lạ không nhận cửa; về trang mình có cửa, tải lại vẫn có.
D4. Đột biến `khong_doi_mo` (bản cũ): hỏng ít nhất một vòng trên Chromium 162. `xin_thua` (cửa mở rồi vẫn xin), `xin_som` (xin lại khi cửa sắp mở, như điện thoại chậm quá 2 giây): xem trang sau có mất cửa không, để biết phép "cửa mở thì thôi" có cần thật và máy chậm có bị hại không.
