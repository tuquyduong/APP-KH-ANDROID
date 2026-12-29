package com.tuquyduong.app;

import android.content.Context;
import android.util.Log;

import org.json.JSONArray;
import org.json.JSONException;
import org.json.JSONObject;

import java.util.ArrayList;
import java.util.List;

/**
 * Nhắc việc trong máy. App web tính lịch rồi gửi danh sách, ở đây chỉ giữ, báo tới giờ và hẹn lần kế. Máy chỉ giữ MỘT lần hẹn: nhắc gần nhất.
 * KHÔNG ghi tên việc ra nhật ký.
 */
final class NhacViec {
    static final int NHIEU_NHAT = 60;
    /** Nhắc lỡ (máy tắt, hết pin) quá lâu thì thôi, App web có mục việc quá hạn. */
    private static final long GIU_NHAC_LO_MS = 24 * 3_600_000L;
    private static final String NHAT_KY = "TQD_NHAC";

    private NhacViec() { }

    /** Hàm `dongBoNhacMay` của hợp đồng: thay TOÀN BỘ nhắc cũ. Một mục sai là không nhận cả danh sách, sổ cũ giữ nguyên. */
    static synchronized JSONObject dongBo(Context app, JSONObject duLieu) throws Exception {
        JSONArray ds = duLieu.getJSONArray("ds");
        if (ds.length() > NHIEU_NHAT) throw new JSONException("qua nhieu nhac");
        List<JSONObject> moi = new ArrayList<>();
        for (int i = 0; i < ds.length(); i++) moi.add(docNhac(ds.getJSONObject(i)));
        // Nhắc vừa tới giờ mà máy chưa kịp gọi dậy thì báo nốt, kẻo bị danh sách mới xoá im lặng. Danh sách rỗng (đổi khách) thì không.
        if (!moi.isEmpty()) chay(app);
        SoNhac so = SoNhac.doc(app);
        so.thay(moi, System.currentTimeMillis());
        if (!so.ghi(app)) throw new HopThu.LoiCauNoi("LOI");
        if (moi.isEmpty()) BaoNhac.xoaHet(app); // đăng xuất, đổi khách: thông báo của người trước cũng không được nằm lại
        chay(app);
        if (!moi.isEmpty() && !BaoNhac.duocBao(app)) throw new HopThu.LoiCauNoi("TU_CHOI"); // sổ vẫn giữ: khách cho phép là nhắc chạy
        return new JSONObject().put("da_dat", moi.size());
    }

    /** Như {@link #chay}, cho chỗ mà lỗi của phần nhắc việc không được làm hỏng việc chính (mở App, Android gọi dậy). */
    static void chayAnToan(Context app) {
        try {
            chay(app);
        } catch (RuntimeException e) {
            Log.w(NHAT_KY, "chay hong: " + e.getClass().getSimpleName());
        }
    }

    /** Báo mọi nhắc đã tới giờ rồi hẹn lần kế. Gọi lúc nào cũng được, gọi thừa không sao. */
    private static synchronized void chay(Context app) {
        SoNhac so = SoNhac.doc(app);
        long nay = System.currentTimeMillis();
        List<JSONObject> toiGio = so.layToiGio(nay);
        for (JSONObject n : toiGio) {
            long tre = nay - n.optLong(SoNhac.MOC);
            boolean daHien = tre <= GIU_NHAC_LO_MS && hien(app, n);
            Log.i(NHAT_KY, (daHien ? "bao" : "bo") + " id=" + n.optInt("id") + " tre=" + tre + " ms");
        }
        // Ghi SAU khi báo: máy tắt đúng lúc này thì thà báo lại còn hơn mất.
        if (!toiGio.isEmpty()) so.ghi(app);
        HenGio.hen(app, nay, so.mocGanNhat());
    }

    /** Một thông báo hỏng không được làm App chết hay chặn các nhắc sau. */
    private static boolean hien(Context app, JSONObject n) {
        try {
            return BaoNhac.hien(app, n);
        } catch (RuntimeException e) {
            Log.w(NHAT_KY, "khong hien duoc: " + e.getClass().getSimpleName());
            return false;
        }
    }

    private static JSONObject docNhac(JSONObject n) throws JSONException {
        boolean dung = n.opt("id") instanceof Integer && n.getInt("id") > 0
                && n.opt("tieu_de") instanceof String && n.opt("noi_dung") instanceof String
                && n.opt("luc") instanceof String && n.opt("duong_dan") instanceof String
                && n.getString("duong_dan").startsWith("/") && !n.getString("duong_dan").startsWith("//");
        if (!dung) throw new JSONException("nhac sai dang"); // không kèm nội dung
        return new JSONObject().put("id", n.getInt("id")).put("tieu_de", n.getString("tieu_de")).put("noi_dung", n.getString("noi_dung"))
                .put("duong_dan", n.getString("duong_dan")).put(SoNhac.MOC, HenGio.mocTuGioVN(n.getString("luc")));
    }
}
