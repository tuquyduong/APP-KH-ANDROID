# Danh sách bản đột biến (ci/dung_thu.sh dựng, bài thử cài đè để đối chứng).
J=app/src/main/java/com/tuquyduong/app
dot_bien nguoi_goi "$J/CuaTin.java" 's/if (cua.laTrinhDuyet(Binder.getCallingUid())) //'   # bỏ phép kiểm người gọi
dot_bien man_goc "$J/LauncherActivity.java" 's/ && laManGoc//'   # màn tạm đóng cũng ngắt cửa
dot_bien trang_dich "$J/CauNoiWeb.java" 's#requestPostMessageChannel(trang, trang,#requestPostMessageChannel(trang, Uri.parse("https://trang-la.test"),#'   # mở cửa cho trang khác
dot_bien do_dai "$J/HopThu.java" 's/ || tin.length() > TIN_DAI_NHAT//'   # bỏ chặn tin quá dài
dot_bien dau_tqd "$J/HopThu.java" 's/Integer.valueOf(1).equals(goi.opt("tqd"))/goi.has("tqd")/'   # nhận mọi số hiệu hợp đồng
