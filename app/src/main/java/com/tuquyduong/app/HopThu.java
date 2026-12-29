package com.tuquyduong.app;

import android.content.Context;
import android.util.Log;

import org.json.JSONArray;
import org.json.JSONException;
import org.json.JSONObject;

import java.util.Arrays;
import java.util.HashMap;
import java.util.Map;

/**
 * Hiểu tin của App web theo HOP_DONG_CAU_NOI_ANDROID.md: đọc tin, gọi đúng việc, trả lời đúng một lần.
 * Tin sai dạng thì bỏ, không trả lời. KHÔNG ghi nội dung tin ra nhật ký.
 */
final class HopThu implements CauNoiWeb.NguoiNhan {
    /** Một việc phần riêng làm được. Lỗi nào khác {@link LoiCauNoi} thì web nhận mã LOI. */
    interface Viec {
        JSONObject lam(Context app, JSONObject duLieu) throws Exception;
    }

    /** Lỗi có mã trong hợp đồng mục 3. */
    static final class LoiCauNoi extends Exception {
        final String ma;

        LoiCauNoi(String ma) {
            super(ma);
            this.ma = ma;
        }
    }

    static final int CAU_NOI = 1;
    private static final int TIN_DAI_NHAT = 100_000;
    private static final String NHAT_KY = "TQD_THUTIN";

    private final Context app;
    private final Map<String, Viec> viec = new HashMap<>();

    HopThu(Context app) {
        this.app = app;
        KhoTieng.boDangNhan(app);
        viec.put("thongTinKhung", this::thongTinKhung);
        viec.put("dongBoNhacMay", NhacViec::dongBo);
        viec.put("quyenNhacMay", Quyen::xem);
        viec.put("moCaiDatApp", Quyen::moCaiDat);
        viec.put("luuTiengNhac", KhoTieng::luu);
        viec.put("xoaTiengNhac", KhoTieng::xoa);
    }

    @Override
    public void nhan(String tin, CauNoiWeb cua) {
        JSONObject goi = doc(tin);
        if (goi != null) cua.gui(traLoi(goi).toString());
    }

    /** @return null khi tin sai dạng. */
    private static JSONObject doc(String tin) {
        if (tin == null || tin.length() > TIN_DAI_NHAT) return null;
        try {
            JSONObject goi = new JSONObject(tin);
            boolean dung = Integer.valueOf(1).equals(goi.opt("tqd"))
                    && goi.opt("so") instanceof Integer && goi.getInt("so") > 0
                    && goi.opt("ham") instanceof String;
            return dung ? goi : null;
        } catch (JSONException | StackOverflowError e) { // lồng quá sâu thì bộ đọc JSON của Android tràn bộ nhớ gọi hàm
            return null;
        }
    }

    private JSONObject traLoi(JSONObject goi) {
        Map<String, Object> tra = new HashMap<>();
        tra.put("tqd", 1);
        tra.put("so", goi.opt("so"));
        try {
            Viec v = viec.get(goi.optString("ham"));
            if (v == null) throw new LoiCauNoi("KHONG_CO_PLUGIN");
            Object duLieu = goi.has("du_lieu") ? goi.get("du_lieu") : new JSONObject();
            if (!(duLieu instanceof JSONObject)) throw new LoiCauNoi("LOI");
            tra.put("ket", v.lam(app, (JSONObject) duLieu));
        } catch (LoiCauNoi e) {
            tra.put("loi", e.ma);
        } catch (Exception e) {
            Log.w(NHAT_KY, "viec hong: " + e.getClass().getSimpleName());
            tra.put("loi", "LOI");
        }
        return new JSONObject(tra);
    }

    private JSONObject thongTinKhung(Context app, JSONObject boQua) throws Exception {
        String ban = app.getPackageManager().getPackageInfo(app.getPackageName(), 0).versionName;
        String[] ham = viec.keySet().toArray(new String[0]);
        Arrays.sort(ham);
        return new JSONObject().put("cau_noi", CAU_NOI).put("he", "android").put("phien_ban_app", ban)
                .put("ham", new JSONArray(Arrays.asList(ham)));
    }
}
