package com.tuquyduong.app;

import android.content.Context;
import android.util.AtomicFile;
import android.util.Log;

import org.json.JSONArray;
import org.json.JSONException;
import org.json.JSONObject;

import java.io.File;
import java.io.FileNotFoundException;
import java.io.FileOutputStream;
import java.io.IOException;
import java.nio.charset.StandardCharsets;
import java.util.ArrayList;
import java.util.Collections;
import java.util.List;

/** Sổ nhắc trên máy: nhắc đang chờ và nhắc vừa báo. Nằm ở phần Android KHÔNG sao lưu lên Google, vì tên việc không được rời điện thoại. */
final class SoNhac {
    /** Giờ kêu, đã đổi sang mốc thời gian của máy. */
    static final String MOC = "moc";
    /** Tên tiếng khách tự ghi âm ({@link KhoTieng}); không có là chuông thường. */
    static final String AM_THANH = "am_thanh";
    /** Còn phải kêu mấy lần, tính cả lần này. */
    static final String LAN = "lan";
    /** Đánh dấu mục này là lần kêu thêm của một nhắc đã báo. */
    static final String KEU_LAI = "keu_lai";
    /** Giờ nhắc thật, để thông báo không đổi giờ khi kêu lại. */
    static final String MOC_GOC = "moc_goc";
    private static final String TEP = "nhac_viec.json";
    private static final int NHO_DA_BAO = 2 * NhacViec.NHIEU_NHAT;

    private final List<JSONObject> cho = new ArrayList<>();
    /** Đồng hồ máy có thể nhanh hơn giờ của quán: web còn gửi nhắc mà máy vừa báo xong. Nhớ lại để không báo hai lần. */
    private final List<String> daBao = new ArrayList<>();

    private SoNhac() { }

    /** Sổ chưa có hoặc hỏng thì coi như trống; App web gửi lại cả danh sách ở lần mở App kế tiếp. */
    static SoNhac doc(Context app) {
        SoNhac so = new SoNhac();
        try {
            JSONObject o = new JSONObject(new String(tep(app).readFully(), StandardCharsets.UTF_8));
            JSONArray c = o.getJSONArray("cho"), b = o.getJSONArray("da_bao");
            for (int i = 0; i < c.length(); i++) so.cho.add(c.getJSONObject(i));
            for (int i = 0; i < b.length(); i++) so.daBao.add(b.getString(i));
        } catch (FileNotFoundException e) {
            return so;
        } catch (IOException | JSONException e) {
            Log.w("TQD_NHAC", "so hong: " + e.getClass().getSimpleName());
            return new SoNhac();
        }
        return so;
    }

    /** @return false khi máy không cho ghi (hết chỗ). Sổ trống thì xoá hẳn tệp, việc này không cần chỗ. */
    boolean ghi(Context app) {
        AtomicFile tep = tep(app);
        if (cho.isEmpty() && daBao.isEmpty()) {
            tep.delete();
            return true;
        }
        FileOutputStream ra = null;
        try {
            ra = tep.startWrite();
            ra.write(new JSONObject().put("cho", new JSONArray(cho)).put("da_bao", new JSONArray(daBao)).toString().getBytes(StandardCharsets.UTF_8));
            tep.finishWrite(ra);
            return true;
        } catch (IOException | JSONException e) {
            if (ra != null) tep.failWrite(ra);
            Log.w("TQD_NHAC", "khong ghi duoc so: " + e.getClass().getSimpleName());
            return false;
        }
    }

    void thay(List<JSONObject> moi, long nay) {
        cho.clear();
        if (moi.isEmpty()) daBao.clear();
        for (JSONObject n : moi) if (n.optLong(MOC) > nay || !daBao.contains(khoa(n))) cho.add(n); // giờ còn ở phía trước thì luôn nhận: đồng hồ máy có thể vừa bị chỉnh tới rồi chỉnh lại
        xep();
    }

    /** Nhắc vừa báo xong, kêu thêm một lần nữa lúc `moc`. Danh sách mới của web tới thì lần kêu thêm này cũng bỏ. */
    void henKeuLai(JSONObject n, long moc) throws JSONException {
        cho.add(new JSONObject(n.toString()).put(MOC, moc).put(LAN, n.optInt(LAN) - 1).put(KEU_LAI, true).put(MOC_GOC, gioNhac(n)));
        xep();
    }

    void boKeuLai() {
        for (int i = cho.size() - 1; i >= 0; i--) if (cho.get(i).has(KEU_LAI)) cho.remove(i);
    }

    static long gioNhac(JSONObject n) {
        return n.optLong(MOC_GOC, n.optLong(MOC));
    }

    private void xep() {
        Collections.sort(cho, (a, b) -> Long.compare(a.optLong(MOC), b.optLong(MOC)));
    }

    /** Lấy ra khỏi sổ mọi nhắc đã tới giờ. */
    List<JSONObject> layToiGio(long nay) {
        List<JSONObject> ra = new ArrayList<>();
        while (!cho.isEmpty() && cho.get(0).optLong(MOC) <= nay) {
            JSONObject n = cho.remove(0);
            daBao.add(khoa(n));
            if (daBao.size() > NHO_DA_BAO) daBao.remove(0);
            ra.add(n);
        }
        return ra;
    }

    /** @return null khi không còn nhắc nào. */
    Long mocGanNhat() {
        return cho.isEmpty() ? null : cho.get(0).optLong(MOC);
    }

    private static String khoa(JSONObject n) {
        return n.optInt("id") + "@" + n.optLong(MOC);
    }

    private static AtomicFile tep(Context app) {
        return new AtomicFile(new File(app.getNoBackupFilesDir(), TEP));
    }
}
