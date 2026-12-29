package com.tuquyduong.app;

import android.app.AlarmManager;
import android.app.PendingIntent;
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
    /** Còn ngần này thì hẹn thẳng giờ nhắc: trễ nhiều nhất 75% của nó, chưa tới 2 phút. */
    private static final long DA_GAN_MS = 150_000L;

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
        AlarmManagerCompat.setAndAllowWhileIdle(may, AlarmManager.RTC_WAKEUP, lucGoiDay(nay, moc), goi);
    }

    /**
     * Không có quyền giờ chính xác thì Android được gọi trễ tới 75% khoảng chờ, nhiều nhất một giờ. Nên hẹn sớm hơn sao cho trễ hết mức vẫn
     * chưa quá giờ nhắc; dậy sớm thì {@link NhacViec#chay} hẹn tiếp, khoảng chờ ngắn dần.
     */
    private static long lucGoiDay(long nay, long moc) {
        long con = moc - nay;
        return con <= DA_GAN_MS ? moc : moc - Math.min(con * 3 / 7, MOT_GIO_MS);
    }
}
