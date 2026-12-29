package com.tuquyduong.app;

import android.app.Notification;
import android.app.NotificationChannel;
import android.app.NotificationManager;
import android.app.PendingIntent;
import android.content.Context;
import android.content.Intent;
import android.media.AudioAttributes;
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
        return moNhom(app, KENH, null);
    }

    /** @return false khi khách chưa cho phép hiện thông báo, hoặc đã tắt riêng nhóm này. */
    static boolean hien(Context app, JSONObject nhac) {
        if (!duocBao(app)) return false;
        String ten = nhac.optString(SoNhac.AM_THANH);
        Uri tieng = KhoTieng.co(app, ten) ? KhoTieng.choMayPhat(app, ten) : null; // khách đã xoá tiếng thì về chuông thường
        String nhom = tieng == null ? KENH : ten;
        if (!moNhom(app, nhom, tieng)) return false;
        int id = nhac.optInt("id");
        Intent mo = new Intent(Intent.ACTION_VIEW, Uri.parse("https://" + app.getString(R.string.hostName) + nhac.optString("duong_dan")),
                app, LauncherActivity.class);
        PendingIntent cham = PendingIntent.getActivity(app, id, mo,
                PendingIntent.FLAG_UPDATE_CURRENT | (Build.VERSION.SDK_INT >= Build.VERSION_CODES.M ? PendingIntent.FLAG_IMMUTABLE : 0));
        Notification tin = new NotificationCompat.Builder(app, nhom)
                .setSmallIcon(R.drawable.ic_notification_icon)
                .setColor(app.getResources().getColor(R.color.colorPrimary))
                .setContentTitle(nhac.optString("tieu_de"))
                .setContentText(nhac.optString("noi_dung"))
                .setStyle(new NotificationCompat.BigTextStyle().bigText(nhac.optString("noi_dung")))
                .setWhen(nhac.optLong(SoNhac.MOC)).setShowWhen(true)
                .setCategory(NotificationCompat.CATEGORY_REMINDER)
                .setPriority(NotificationCompat.PRIORITY_HIGH)
                .setDefaults(tieng == null ? NotificationCompat.DEFAULT_ALL : NotificationCompat.DEFAULT_ALL & ~NotificationCompat.DEFAULT_SOUND)
                .setSound(tieng) // cho Android 7 trở xuống; từ Android 8 tiếng nằm ở nhóm
                .setContentIntent(cham)
                .setAutoCancel(true)
                .setOnlyAlertOnce(!nhac.has(SoNhac.KEU_LAI)) // sổ không ghi được (máy hết chỗ) thì có thể báo lại: đừng reo lại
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

    /** Nhắc này còn nằm trên thanh thông báo không. Android 5 không cho hỏi: coi như còn. */
    static boolean dangHien(Context app, int id) {
        if (Build.VERSION.SDK_INT < Build.VERSION_CODES.M) return true;
        for (StatusBarNotification t : may(app).getActiveNotifications()) if (NHAN.equals(t.getTag()) && t.getId() == id) return true;
        return false;
    }

    /** `ten` null là xoá nhóm của mọi tiếng tự ghi. Android gỡ luôn thông báo đang hiện của nhóm đó. */
    static void xoaNhomTieng(Context app, String ten) {
        if (Build.VERSION.SDK_INT < Build.VERSION_CODES.O) return;
        for (NotificationChannel k : may(app).getNotificationChannels()) {
            if (ten == null ? k.getId().startsWith(KhoTieng.DAU_TEN) : k.getId().equals(ten)) may(app).deleteNotificationChannel(k.getId());
        }
    }

    /**
     * Từ Android 8, tiếng kêu gắn vào nhóm và đặt rồi là không đổi được, nên mỗi tiếng tự ghi một nhóm (mã tiếng không bao giờ dùng lại).
     * @return false khi khách đã tắt nhóm này trong Cài đặt.
     */
    private static boolean moNhom(Context app, String nhom, Uri tieng) {
        if (Build.VERSION.SDK_INT < Build.VERSION_CODES.O) return true;
        NotificationChannel k = new NotificationChannel(nhom, app.getString(tieng == null ? R.string.kenh_nhac_viec : R.string.kenh_tieng_rieng), NotificationManager.IMPORTANCE_HIGH);
        if (tieng != null) k.setSound(tieng, new AudioAttributes.Builder().setUsage(AudioAttributes.USAGE_NOTIFICATION).setContentType(AudioAttributes.CONTENT_TYPE_SONIFICATION).build());
        may(app).createNotificationChannel(k);
        return may(app).getNotificationChannel(nhom).getImportance() != NotificationManager.IMPORTANCE_NONE;
    }

    private static NotificationManager may(Context app) {
        return (NotificationManager) app.getSystemService(Context.NOTIFICATION_SERVICE);
    }
}
