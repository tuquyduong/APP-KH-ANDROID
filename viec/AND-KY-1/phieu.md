# AND-KY-1 · Chủ quán tự ký gói 1.1.0 trên máy Windows
## Mục tiêu
Dán một dòng vào PowerShell, gõ mật khẩu, ra tệp đã ký để tải lên Play Console. Khoá và mật khẩu không rời máy chủ quán, chat không thấy.
## Phạm vi
`ky/ky_goi.ps1`, `ky/thu_ky.ps1`, `.github/workflows/ky_thu.yml`, hồ sơ này.
## Cấm
Mã App (`app/`), main, khoá thật, mật khẩu thật ở bất cứ đâu, tải gì lên Google.
## Nghiệm thu
Máy Windows của GitHub, PowerShell 5.1, khoá GIẢ tự sinh: ký được và `jarsigner -verify` nhận; nội dung gói không đổi; sai mật khẩu, sai khoá, gói bị sửa, thiếu tệp khoá thì KHÔNG ra tệp; khoá tạm bị xoá trong mọi trường hợp; chạy được khi tên người dùng có dấu, có khoảng trắng. Đột biến bỏ từng phép kiểm phải bị bắt.
