package com.tuquyduong.app;

import android.content.ContentProvider;
import android.content.ContentValues;
import android.database.Cursor;
import android.net.Uri;
import android.util.Log;

import org.json.JSONException;
import org.json.JSONObject;

/** CHỈ có trong gói thử: dội lại tin của trang giả để đếm. Là ContentProvider để tự chạy ngay khi App khởi động. */
public final class DoiTinThu extends ContentProvider {
    private static String caCuoi = "";

    @Override
    public boolean onCreate() {
        CauNoiWeb.nguoiNhan = DoiTinThu::nhan;
        return true;
    }

    private static void nhan(String tin, CauNoiWeb cua) {
        try {
            JSONObject o = new JSONObject(tin);
            String ca = o.getString("ca");
            int so = o.getInt("so");
            if (!ca.equals(caCuoi)) Log.i("TQD_THU", "ca=" + ca);
            caCuoi = ca;
            if ("chao".equals(o.getString("loai"))) cua.gui(tra("chao", ca, so));
            if ("thu".equals(o.getString("loai"))) cua.gui(tra("vong", ca, so));
            if ("thu_gui".equals(o.getString("loai"))) for (int i = 1; i <= so; i++) cua.gui(tra("may", ca, i));
        } catch (JSONException e) {
            Log.w("TQD_THU", "tin la");
        }
    }

    private static String tra(String loai, String ca, int so) throws JSONException {
        return new JSONObject().put("loai", loai).put("ca", ca).put("so", so).toString();
    }

    @Override public Cursor query(Uri u, String[] a, String b, String[] c, String d) { return null; }
    @Override public String getType(Uri u) { return null; }
    @Override public Uri insert(Uri u, ContentValues v) { return null; }
    @Override public int delete(Uri u, String a, String[] b) { return 0; }
    @Override public int update(Uri u, ContentValues v, String a, String[] b) { return 0; }
}
