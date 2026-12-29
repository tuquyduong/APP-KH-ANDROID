# Danh sách bản đột biến (ci/dung_thu.sh dựng, bài thử cài đè để đối chứng).
J=app/src/main/java/com/tuquyduong/app
dot_bien nguoi_goi "$J/CuaTin.java" 's/if (cua.laTrinhDuyet(Binder.getCallingUid())) //'   # bỏ phép kiểm người gọi
dot_bien man_goc "$J/LauncherActivity.java" 's/ && laManGoc//'   # màn tạm đóng cũng ngắt cửa
dot_bien trang_dich "$J/CauNoiWeb.java" 's#requestPostMessageChannel(trang, trang,#requestPostMessageChannel(trang, Uri.parse("https://trang-la.test"),#'   # mở cửa cho trang khác
dot_bien do_dai "$J/HopThu.java" 's/ || tin.length() > TIN_DAI_NHAT//'   # bỏ chặn tin quá dài
dot_bien dau_tqd "$J/HopThu.java" 's/Integer.valueOf(1).equals(goi.opt("tqd"))/goi.has("tqd")/'   # nhận mọi số hiệu hợp đồng
dot_bien giu_cu "$J/SoNhac.java" 's/^        cho.clear();$//'   # danh sách mới không thay danh sách cũ: nhắc của người trước còn kêu
dot_bien con_hien "$J/NhacViec.java" 's/if (moi.isEmpty()) BaoNhac.xoaHet(app);//'   # đổi khách mà thông báo của người trước còn nằm đó
dot_bien bao_doi "$J/SoNhac.java" 's/if (!daBao.contains(khoa(n))) //'   # web gửi lại nhắc vừa báo thì báo lần nữa
dot_bien hen_tho "$J/HenGio.java" 's/^        return con <= DA_GAN_MS.*$/        return moc;/'   # hẹn thẳng giờ nhắc, mặc Android gọi trễ
