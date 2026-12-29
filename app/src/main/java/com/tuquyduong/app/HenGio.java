package com.tuquyduong.app;

import android.app.AlarmManager;
import android.app.PendingIntent;
import android.app.usage.UsageStatsManager;
import android.content.Context;
import android.content.Intent;
import android.os.Build;

import androidx.core.app.AlarmManagerCompat;

import java.text.ParsePosition;
import java.text.SimpleDateFormat;
import java.util.Date;
import java.util.Locale;
import java.util.TimeZone;

/** Đổi giờ Việt Nam sang mốc của máy, và nhờ Android gọi dậy đúng lúc. */
final class HenGio {
    private static final long MOT_GIO_MS = 3_600_000L;
    private static final long MOT_NGAY_MS = 24 * MOT_GIO_MS;
    /** Còn ngần này thì hẹn thẳng giờ nhắc: trễ nhiều nhất 75% của nó, chưa tới 10 phút. Chia nhỏ hơn nữa thì hết suất gọi dậy Android cho mỗi giờ. */
    private static final long DA_GAN_MS = 13 * 60_000L;

    private HenGio() { }

    /** `luc` của hợp đồng: "YYYY-MM-DDTHH:mm" hoặc có ":ss", giờ Việt Nam dù máy đặt múi giờ nào. */
    static long mocTuGioVN(String luc) {
        if (!luc.matches("\\d{4}-\\d\\d-\\d\\dT\\d\\d:\\d\\d(:\\d\\d)?")) throw new IllegalArgumentException("gio sai dang");
        SimpleDateFormat kieu = new SimpleDateFormat("yyyy-MM-dd'T'HH:mm:ss", Locale.US);
        kieu.setTimeZone(TimeZone.getTimeZone("GMT+07:00"));
        kieu.setLenient(false);
        Date moc = kieu.parse(luc.length() == 16 ? luc + ":00" : luc, new ParsePosition(0));
        if (moc == null) throw new IllegalArgumentException("gio khong co that");
        return moc.getTime();
    }

    /** Hẹn đúng một lần gọi dậy, thay lần hẹn cũ. `moc` null là bỏ hẹn. */
    static void hen(Context app, long nay, Long moc) {
        AlarmManager may = (AlarmManager) app.getSystemService(Context.ALARM_SERVICE);
        PendingIntent goi = PendingIntent.getBroadcast(app, 0, new Intent(app, ChuongHen.class),
                PendingIntent.FLAG_UPDATE_CURRENT | (Build.VERSION.SDK_INT >= Build.VERSION_CODES.M ? PendingIntent.FLAG_IMMUTABLE : 0));
        if (moc == null) {
            may.cancel(goi);
            return;
        }
        if (Build.VERSION.SDK_INT < Build.VERSION_CODES.S || may.canScheduleExactAlarms()) {
            try {
                AlarmManagerCompat.setExactAndAllowWhileIdle(may, AlarmManager.RTC_WAKEUP, moc, goi);
                return;
            } catch (SecurityException e) {
                // khách vừa tắt quyền đúng lúc này: hẹn kiểu thường ở dưới
            }
        }
        AlarmManagerCompat.setAndAllowWhileIdle(may, AlarmManager.RTC_WAKEUP, lucGoiDay(app, nay, moc), goi);
    }

    /**
     * Không có quyền giờ chính xác thì Android được gọi trễ tới 75% khoảng chờ, nhiều nhất một giờ. Nên hẹn sớm hơn sao cho trễ hết mức vẫn
     * chưa quá giờ nhắc; dậy sớm thì {@link NhacViec#chay} hẹn tiếp, khoảng chờ ngắn dần.
     * App lâu không mở thì Android chỉ cho gọi dậy rất ít (tệ nhất MỘT lần mỗi ngày): dậy sớm là mất luôn suất đúng giờ. Nên trước hơn một ngày
     * dậy một lần để xem lại, thấy App đang bị hạn chế thì hẹn thẳng giờ nhắc.
     */
    private static long lucGoiDay(Context app, long nay, long moc) {
        long con = moc - nay;
        if (con > MOT_NGAY_MS + 2 * MOT_GIO_MS) return moc - MOT_NGAY_MS - MOT_GIO_MS;
        if (con <= DA_GAN_MS || itSuatGoiDay(app)) return moc;
        return moc - Math.min(con * 3 / 7, MOT_GIO_MS);
    }

    /** Chỉ Android 12 trở lên mới tới đây (đời cũ luôn hẹn đúng giờ được), nên không cần kiểm phiên bản. */
    private static boolean itSuatGoiDay(Context app) {
        return ((UsageStatsManager) app.getSystemService(Context.USAGE_STATS_SERVICE)).getAppStandbyBucket() > UsageStatsManager.STANDBY_BUCKET_WORKING_SET;
    }
}
