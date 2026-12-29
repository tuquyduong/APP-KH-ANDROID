# Bản đột biến của Bước 7 (máy nào cũng dựng, xem ci/dung_thu.sh)
J=app/src/main/java/com/tuquyduong/app
dot_bien o_cu "$J/LauncherActivity.java" 's/^        moLaiTuDau = .*$/        moLaiTuDau = false;/'   # mở lại trong ô trang cũ, như trước khi sửa: ô đã mất cửa thì không cứu được
