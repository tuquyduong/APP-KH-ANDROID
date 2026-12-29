package com.tuquyduong.app;

import android.content.Context;
import android.content.Intent;
import android.media.MediaExtractor;
import android.media.MediaFormat;
import android.net.Uri;
import android.util.Base64;

import androidx.core.content.FileProvider;

import org.json.JSONException;
import org.json.JSONObject;

import java.io.File;
import java.io.FileOutputStream;
import java.io.IOException;

/**
 * Tiếng nhắc việc khách tự ghi âm. Web ghi rồi gửi sang, ở đây chỉ giữ và đưa cho Android phát. Nằm ở phần KHÔNG sao lưu lên Google, vì tiếng của
 * khách không được rời điện thoại. Mọi hàm chạy trên luồng chính.
 */
final class KhoTieng {
    /** Tên tệp, tên nhóm thông báo và `am_thanh` của hợp đồng là một: chữ này + mã tiếng của web. */
    static final String DAU_TEN = "tqd_tieng_";
    private static final String TEN_HOP_LE = DAU_TEN + "[A-Za-z0-9_-]{1,40}";
    private static final int NHIEU_NHAT = 10;
    /** Web ghi tối đa 25 giây, để dư một chút. */
    private static final int DAI_NHAT_GIAY = 30;
    private static final long NANG_NHAT = 1_500_000;
    /** Ứng dụng của Android đứng ra phát tiếng thông báo. */
    private static final String MAY_PHAT = "com.android.systemui";

    /** Tiếng đang nhận dở: tên, tổng số phần, phần phải tới kế tiếp. App bị tắt giữa chừng thì web gửi lại từ phần 1. */
    private static String tenDangNhan;
    private static int tongPhan;
    private static int phanKe;

    private KhoTieng() { }

    static boolean laTen(Object ten) {
        return ten instanceof String && ((String) ten).matches(TEN_HOP_LE);
    }

    /** Hàm `luuTiengNhac` của hợp đồng: nhận lần lượt từng phần, phần cuối thì kiểm rồi mới cất. */
    static JSONObject luu(Context app, JSONObject duLieu) throws Exception {
        File tam = tepDangNhan(app);
        try {
            String ten = tenTuMa(duLieu.get("id"));
            int phan = duLieu.getInt("phan"), tong = duLieu.getInt("tong_phan");
            boolean dungKieu = duLieu.get("phan") instanceof Integer && duLieu.get("tong_phan") instanceof Integer;
            if (dungKieu && phan == 1) {
                tam.delete();
                tenDangNhan = ten;
                tongPhan = tong;
                phanKe = 1;
            }
            if (!dungKieu || !ten.equals(tenDangNhan) || tong != tongPhan || phan != phanKe || phan > tong) throw new JSONException("phan sai thu tu");
            if (!tep(app, ten).exists() && soTieng(app) >= NHIEU_NHAT) throw new JSONException("qua nhieu tieng");
            byte[] doan = Base64.decode(duLieu.getString("du_lieu"), Base64.DEFAULT);
            if (doan.length == 0 || tam.length() + doan.length > NANG_NHAT) throw new JSONException("rong hay qua nang");
            try (FileOutputStream ra = new FileOutputStream(tam, true)) {
                ra.write(doan);
                ra.getFD().sync(); // mất điện ngay sau đó thì tệp không được rỗng
            }
            phanKe++;
            if (phan < tong) return new JSONObject().put("nhan", phan);
            JSONObject ket = new JSONObject().put("am_thanh", ten).put("giay", docSoGiay(tam));
            thuMuc(app).mkdirs();
            if (!tam.renameTo(tep(app, ten))) throw new IOException("khong cat duoc tieng");
            tenDangNhan = null;
            return ket;
        } catch (Exception e) {
            boDangNhan(app);
            throw e;
        }
    }

    /** Hàm `xoaTiengNhac` của hợp đồng: có `id` thì xoá một, `tat_ca` thì xoá HẾT (đăng xuất, đổi khách). Nhắc đang chờ vẫn còn, về chuông thường. */
    static JSONObject xoa(Context app, JSONObject duLieu) throws JSONException {
        if (duLieu.has("id")) {
            String ten = tenTuMa(duLieu.get("id"));
            if (ten.equals(tenDangNhan)) boDangNhan(app);
            BaoNhac.xoaNhomTieng(app, ten);
            return new JSONObject().put("da_xoa", tep(app, ten).delete() ? 1 : 0);
        }
        if (!Boolean.TRUE.equals(duLieu.opt("tat_ca"))) throw new JSONException("khong ro xoa gi"); // web lỡ gửi thiếu id thì không được xoá sạch
        BaoNhac.xoaNhomTieng(app, null);
        boDangNhan(app);
        int daXoa = 0;
        File[] ds = thuMuc(app).listFiles();
        if (ds != null) for (File f : ds) if (f.delete()) daXoa++;
        return new JSONObject().put("da_xoa", daXoa);
    }

    static boolean co(Context app, String ten) {
        return laTen(ten) && tep(app, ten).length() > 0;
    }

    /**
     * Địa chỉ để máy phát của Android đọc tiếng này. App khác không đọc được, trừ App mà khách đã tự cho "Truy cập thông báo" (Android tự cấp). Quyền đọc mất khi máy khởi động lại nên lần nào báo cũng cấp.
     */
    static Uri choMayPhat(Context app, String ten) {
        Uri uri = FileProvider.getUriForFile(app, app.getString(R.string.providerAuthority), tep(app, ten));
        app.grantUriPermission(MAY_PHAT, uri, Intent.FLAG_GRANT_READ_URI_PERMISSION);
        return uri;
    }

    /** Đọc hết tệp để chắc máy phát được, và đếm giây: trình duyệt ghi tiếng không kèm độ dài. */
    private static int docSoGiay(File tep) throws HopThu.LoiCauNoi, JSONException {
        MediaExtractor doc = new MediaExtractor();
        long cuoi = 0;
        try {
            doc.setDataSource(tep.getPath());
            for (int i = 0; i < doc.getTrackCount(); i++) {
                String loai = doc.getTrackFormat(i).getString(MediaFormat.KEY_MIME);
                if (loai != null && loai.startsWith("audio/")) doc.selectTrack(i);
            }
            do cuoi = Math.max(cuoi, doc.getSampleTime()); while (doc.advance());
        } catch (IOException | RuntimeException e) {
            throw new HopThu.LoiCauNoi("KHONG_HO_TRO");
        } finally {
            doc.release();
        }
        if (cuoi == 0) throw new HopThu.LoiCauNoi("KHONG_HO_TRO");
        int giay = (int) Math.round(cuoi / 1_000_000.0);
        if (giay > DAI_NHAT_GIAY) throw new JSONException("qua dai");
        return Math.max(1, giay);
    }

    private static String tenTuMa(Object ma) throws JSONException {
        if (!(ma instanceof String) || !laTen(DAU_TEN + ma)) throw new JSONException("ma tieng sai");
        return DAU_TEN + ma;
    }

    private static int soTieng(Context app) {
        String[] ds = thuMuc(app).list();
        return ds == null ? 0 : ds.length;
    }

    /** Phần riêng vừa chạy lại thì tệp nhận dở của lần trước không ai nhận tiếp nữa. */
    static void boDangNhan(Context app) {
        tepDangNhan(app).delete();
        tenDangNhan = null;
    }

    private static File tepDangNhan(Context app) {
        return new File(app.getNoBackupFilesDir(), "tieng_dang_nhan");
    }

    private static File tep(Context app, String ten) {
        return new File(thuMuc(app), ten);
    }

    private static File thuMuc(Context app) {
        return new File(app.getNoBackupFilesDir(), "tieng");
    }
}
