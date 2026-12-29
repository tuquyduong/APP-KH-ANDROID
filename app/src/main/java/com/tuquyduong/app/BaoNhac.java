package com.tuquyduong.app;

import android.app.Notification;
import android.app.NotificationChannel;
import android.app.NotificationManager;
import android.app.PendingIntent;
import android.content.Context;
import android.content.Intent;
import android.net.Uri;
import android.os.Build;
import android.service.notification.StatusBarNotification;

import androidx.core.app.NotificationCompat;
import androidx.core.app.NotificationManagerCompat;

import org.json.JSONObject;

/** Hiện và xoá thông báo nhắc việc. Chạm vào thì App mở thẳng đường dẫn của việc. */
final class BaoNhac {
    private static final String KENH = "nhac_viec";
    /** Phân biệt với thông báo đơn hàng của Chrome cũng hiện dưới tên App. */
    private static final String NHAN = "nhac_viec";

    private BaoNhac() { }

    static boolean duocBao(Context app) {
        if (!NotificationManagerCompat.from(app).areNotificationsEnabled()) return false;
        if (Build.VERSION.SDK_INT < Build.VERSION_CODES.O) return true;
        taoKenh(app);
        return may(app).getNotificationChannel(KENH).getImportance() != NotificationManager.IMPORTANCE_NONE;
    }

    /** @return false khi khách chưa cho phép hiện thông báo. */
    static boolean hien(Context app, JSONObject nhac) {
        if (!duocBao(app)) return false;
        int id = nhac.optInt("id");
        Intent mo = new Intent(Intent.ACTION_VIEW, Uri.parse("https://" + app.getString(R.string.hostName) + nhac.optString("duong_dan")),
                app, LauncherActivity.class);
        PendingIntent cham = PendingIntent.getActivity(app, id, mo,
                PendingIntent.FLAG_UPDATE_CURRENT | (Build.VERSION.SDK_INT >= Build.VERSION_CODES.M ? PendingIntent.FLAG_IMMUTABLE : 0));
        Notification tin = new NotificationCompat.Builder(app, KENH)
                .setSmallIcon(R.drawable.ic_notification_icon)
                .setColor(app.getResources().getColor(R.color.colorPrimary))
                .setContentTitle(nhac.optString("tieu_de"))
                .setContentText(nhac.optString("noi_dung"))
                .setStyle(new NotificationCompat.BigTextStyle().bigText(nhac.optString("noi_dung")))
                .setWhen(nhac.optLong(SoNhac.MOC)).setShowWhen(true)
                .setCategory(NotificationCompat.CATEGORY_REMINDER)
                .setPriority(NotificationCompat.PRIORITY_HIGH)
                .setDefaults(NotificationCompat.DEFAULT_ALL)
                .setContentIntent(cham)
                .setAutoCancel(true)
                .setOnlyAlertOnce(true) // sổ không ghi được (máy hết chỗ) thì có thể báo lại: đừng reo lại
                .setLocalOnly(true) // tên việc không rời điện thoại, kể cả sang đồng hồ
                .build();
        may(app).notify(NHAN, id, tin);
        return true;
    }

    static void xoaHet(Context app) {
        if (Build.VERSION.SDK_INT < Build.VERSION_CODES.M) {
            may(app).cancelAll();
            return;
        }
        for (StatusBarNotification t : may(app).getActiveNotifications()) if (NHAN.equals(t.getTag())) may(app).cancel(NHAN, t.getId());
    }

    private static void taoKenh(Context app) {
        if (Build.VERSION.SDK_INT < Build.VERSION_CODES.O) return;
        may(app).createNotificationChannel(new NotificationChannel(KENH, app.getString(R.string.kenh_nhac_viec), NotificationManager.IMPORTANCE_HIGH));
    }

    private static NotificationManager may(Context app) {
        return (NotificationManager) app.getSystemService(Context.NOTIFICATION_SERVICE);
    }
}
