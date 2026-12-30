# Danh sách bản đột biến (ci/dung_thu.sh dựng, bài thử cài đè để đối chứng).
J=app/src/main/java/com/tuquyduong/app
dot_bien nguoi_goi "$J/CuaTin.java" 's/if (cua.laTrinhDuyet(Binder.getCallingUid())) //'   # bỏ phép kiểm người gọi
dot_bien man_goc "$J/LauncherActivity.java" 's/ && laManGoc//'   # màn tạm đóng cũng ngắt cửa
dot_bien trang_dich "$J/CauNoiWeb.java" 's#requestPostMessageChannel(trang, trang,#requestPostMessageChannel(trang, Uri.parse("https://trang-la.test"),#'   # mở cửa cho trang khác
dot_bien do_dai "$J/HopThu.java" 's/ || tin.length() > TIN_DAI_NHAT//'   # bỏ chặn tin quá dài
dot_bien dau_tqd "$J/HopThu.java" 's/Integer.valueOf(1).equals(goi.opt("tqd"))/goi.has("tqd")/'   # nhận mọi số hiệu hợp đồng
dot_bien giu_cu "$J/SoNhac.java" 's/^        cho.clear();$//'   # danh sách mới không thay danh sách cũ: nhắc của người trước còn kêu
dot_bien con_hien "$J/NhacViec.java" 's/if (moi.isEmpty()) BaoNhac.xoaHet(app);//'   # đổi khách mà thông báo của người trước còn nằm đó
dot_bien bao_doi "$J/SoNhac.java" 's/if (n.optLong(MOC) > nay || !daBao.contains(khoa(n))) //'   # web gửi lại nhắc vừa báo thì báo lần nữa
dot_bien hen_tho "$J/HenGio.java" 's/^        long con = moc - nay;$/        if (nay > 0) return moc; long con = moc - nay;/'   # hẹn thẳng giờ nhắc, mặc Android gọi trễ
dot_bien con_so "$J/SoNhac.java" 's/^            tep.delete();$//'   # đổi khách mà sổ của người trước còn trên máy
dot_bien con_hen "$J/HenGio.java" 's/^            may(app).cancel(thuong);$//'   # hết nhắc mà vẫn còn hẹn gọi dậy
dot_bien mat_nhac "$J/NhacViec.java" 's/if (!moi.isEmpty()) chay(app);//'   # nhắc tới giờ chưa kịp báo bị danh sách mới xoá
dot_bien chinh_gio "$J/SoNhac.java" 's/n.optLong(MOC) > nay || //'   # đồng hồ chỉnh tới rồi chỉnh lại thì nhắc gửi lại không được nhận
dot_bien moi_bac "$J/HenGio.java" 's/ || itSuatGoiDay(app)//'   # App ít suất gọi dậy vẫn dậy sớm nhiều lần
dot_bien bo_luoi "$J/HenGio.java" 's/^        AlarmManagerCompat.setAndAllowWhileIdle.*$/        if (!duocDungGio(app)) &/'   # có giờ chính xác thì không hẹn thêm lần thường
dot_bien con_tieng "$J/KhoTieng.java" 's/if (f.delete()) daXoa++;/daXoa++;/'   # đổi khách mà tiếng của người trước còn trên máy
dot_bien keu_hoai "$J/NhacViec.java" 's/(!keuLai || BaoNhac.dangHien(app, n.optInt("id")))/true/'   # khách gạt bỏ rồi vẫn kêu
dot_bien xoa_nhom "$J/KhoTieng.java" 's/^        BaoNhac.xoaNhomTieng(app, null);$//'   # đổi khách mà nhóm thông báo của người trước còn trong Cài đặt
dot_bien con_do "$J/KhoTieng.java" 's/^        boDangNhan(app);$//'   # đổi khách giữa lúc đang gửi tiếng, phần sau vẫn được nhận
dot_bien so_hong "$J/NhacViec.java" 's/ && !so.ghi(app)) so.boKeuLai();/) so.ghi(app);/'   # sổ không ghi được mà vẫn hẹn kêu lại: reo hoài
dot_bien luon_keu "$J/HenGio.java" 's/^        if (nhom <= UsageStatsManager.STANDBY_BUCKET_ACTIVE) return true;$/        if (nhom > 0) return true;/'   # App ít mở vẫn kêu lại, ăn vào suất của nhắc sau
dot_bien cam "$J/BaoNhac.java" 's/^        if (cu != null .*may(app).cancel(NHAN, id);$//'   # khách dời giờ mà thông báo cũ còn nằm đó: báo lần nữa nhưng câm
NUOT='s/ thu("xin", () -> phien.requestPostMessageChannel(trang, trang, new Bundle()));/ (conLai == SO_LAN_XIN || thu("xin", () -> phien.requestPostMessageChannel(trang, trang, new Bundle())));/'
dot_bien nuot "$J/CauNoiWeb.java" "$NUOT"   # KHÔNG phải lỗi của App: giả trình duyệt nhận lời lần xin đầu rồi bỏ quên
dot_bien nuot_khong_doi "$J/CauNoiWeb.java" "$NUOT; s/^        if (lanNua < 1) return;\$/        if (nhanLoi || lanNua < 1) return;/"   # cũng cảnh đó mà App nhận lời là thôi, không đợi cửa mở thật
dot_bien xin_thua "$J/CauNoiWeb.java" 's#^        luongChinh.removeCallbacksAndMessages(null); // cửa đã mở.*$##'   # cửa mở rồi vẫn xin nữa
