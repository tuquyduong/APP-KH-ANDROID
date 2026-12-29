# AND-2-7-do — trạng thái
## Ảnh hưởng
Không đổi mã App, không đổi bài thử cũ. Nhánh chỉ để đo.
## Kết quả lượt 8e4ec12 (https://github.com/tuquyduong/APP-KH-ANDROID/actions/runs/52572300893)
Android 10, đặt nhắc rồi khởi động lại, không mở App: tắt máy đúng cách (svc power reboot có quyền gốc) trễ 114 ms; bấm nút nguồn chọn Khởi động lại như khách trễ 26 ms; tắt ngang ở lần khởi động lại thứ ba trễ 7 ms. Cả ba lần Android vẫn nhớ khách vừa dùng App (nhóm 10).
Bài Bước 7 cũ tắt ngang ngay ở lần khởi động lại ĐẦU TIÊN thì trễ khoảng 290 giây, bốn lượt đều vậy. Suy ra: chỉ tắt ngang mới bị; khách tắt máy bình thường không bị.
Chạm lời nhắc lúc App đang mở: 3/3 lần vào đúng màn, việc mới sang máy ngay.
## Lượt kế ở nhánh này
Giữ bản 1.0.1, không nâng: bài Bước 7 phải đỏ (nghiệm thu G7).
## Chưa kiểm
Điện thoại Android 10 thật.
