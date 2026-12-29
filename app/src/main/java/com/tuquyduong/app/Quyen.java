package com.tuquyduong.app;

import android.app.ActivityManager;
import android.content.Context;
import android.content.Intent;
import android.net.Uri;
import android.os.Build;
import android.provider.Settings;

import org.json.JSONException;
import org.json.JSONObject;

/**
 * Máy đang cho App báo nhắc tới đâu, và mở đúng chỗ trong Cài đặt để khách bật lại. KHÔNG tự hỏi quyền: web gọi Notification.requestPermission()
 * lúc khách bấm, Chrome hiện hộp hỏi của chính App này (quyền thông báo của web và của phần riêng là một).
 */
final class Quyen {
    private Quyen() { }

    /** Hàm `quyenNhacMay` của hợp đồng. */
    static JSONObject xem(Context app, JSONObject boQua) throws JSONException {
        boolean biHanChe = Build.VERSION.SDK_INT >= Build.VERSION_CODES.P
                && ((ActivityManager) app.getSystemService(Context.ACTIVITY_SERVICE)).isBackgroundRestricted();
        return new JSONObject().put("quyen", BaoNhac.duocBao(app) ? "cho_phep" : "chua_cho")
                .put("dung_gio", HenGio.duocDungGio(app)).put("bi_han_che", biHanChe);
    }

    /**
     * Hàm `moCaiDatApp` của hợp đồng. Từ Android 10, App chỉ mở được màn khác khi còn giữ một màn của mình trong App đang hiện; phần riêng vừa bị
     * máy tắt rồi được gọi dậy thì không còn, và Android chặn mà không báo lỗi. Lúc đó trả `da_mo: false` để web mời khách nối lại.
     */
    static JSONObject moCaiDat(Context app, JSONObject duLieu) throws JSONException {
        Uri goi = Uri.parse("package:" + app.getPackageName());
        Intent mo;
        switch (duLieu.getString("muc")) {
            case "thong_bao":
                mo = Build.VERSION.SDK_INT >= Build.VERSION_CODES.O
                        ? new Intent(Settings.ACTION_APP_NOTIFICATION_SETTINGS).putExtra(Settings.EXTRA_APP_PACKAGE, app.getPackageName())
                        : new Intent(Settings.ACTION_APPLICATION_DETAILS_SETTINGS, goi);
                break;
            case "dung_gio":
                mo = Build.VERSION.SDK_INT >= Build.VERSION_CODES.S
                        ? new Intent(Settings.ACTION_REQUEST_SCHEDULE_EXACT_ALARM, goi)
                        : new Intent(Settings.ACTION_APPLICATION_DETAILS_SETTINGS, goi);
                break;
            case "app":
                mo = new Intent(Settings.ACTION_APPLICATION_DETAILS_SETTINGS, goi);
                break;
            default:
                throw new JSONException("muc la");
        }
        app.startActivity(mo.addFlags(Intent.FLAG_ACTIVITY_NEW_TASK));
        return new JSONObject().put("da_mo", Build.VERSION.SDK_INT < Build.VERSION_CODES.Q || LauncherActivity.coManDangSong());
    }
}
