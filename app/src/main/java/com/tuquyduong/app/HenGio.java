package com.tuquyduong.app;

import android.annotation.TargetApi;
import android.app.AlarmManager;
import android.app.PendingIntent;
import android.app.usage.UsageStatsManager;
import android.content.Context;
import android.content.Intent;
import android.os.Build;
import android.os.PowerManager;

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

    /** Android 12, 13 cho sẵn; từ 14 khách phải tự bật; đời cũ không cần quyền. */
    static boolean duocDungGio(Context app) {
        return Build.VERSION.SDK_INT < Build.VERSION_CODES.S || may(app).canScheduleExactAlarms();
    }

    /**
     * Hẹn lần gọi dậy kế tiếp, thay lần cũ. `moc` null là bỏ hẹn. Được phép giờ chính xác thì hẹn hai: một đúng giờ, một kiểu thường làm lưới
     * đỡ, vì khách tắt quyền là Android xoá lần hẹn đúng giờ mà không báo cho App. Gọi dậy thừa thì {@link NhacViec#chay} không làm gì.
     */
    static void hen(Context app, long nay, Long moc) {
        PendingIntent thuong = goiDay(app, 0), dungGio = goiDay(app, 1);
        may(app).cancel(dungGio);
        if (moc == null) {
            may(app).cancel(thuong);
            return;
        }
        AlarmManagerCompat.setAndAllowWhileIdle(may(app), AlarmManager.RTC_WAKEUP, duocDungGio(app) ? moc : lucGoiDay(app, nay, moc), thuong);
        if (!duocDungGio(app)) return;
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.P && Build.VERSION.SDK_INT < Build.VERSION_CODES.S && itSuatGoiDay(app)) {
            // Android 9 đến 11 giữ cả lần hẹn đúng giờ của App ít mở, tới một ngày; Android 10 khởi động lại xong có khi quên là khách vừa dùng App (đo: trễ 5 phút,
            // chỉ nhờ máy đang cắm sạc). Hẹn kiểu báo thức thì không bị giữ, đổi lại máy hiện biểu tượng báo thức.
            may(app).setAlarmClock(new AlarmManager.AlarmClockInfo(moc, null), dungGio);
            return;
        }
        try {
            AlarmManagerCompat.setExactAndAllowWhileIdle(may(app), AlarmManager.RTC_WAKEUP, moc, dungGio);
        } catch (SecurityException e) {
            // khách vừa tắt quyền đúng lúc này: đã có lần hẹn thường
        }
    }

    /**
     * Có nên gọi dậy thêm vài lần chỉ để kêu lại không. Android chỉ cho App chạy nền một số suất gọi dậy mỗi giờ, kể cả khi có giờ chính xác, nên chỉ
     * kêu lại khi chắc không ăn vào suất của nhắc sau: khách vừa dùng App, hoặc còn hay dùng mà trong một giờ tới không có nhắc nào khác.
     *
     * @param nhacKe giờ của nhắc kế tiếp, null là không còn
     */
    static boolean duocKeuLai(Context app, long nay, Long nhacKe) {
        PowerManager pin = (PowerManager) app.getSystemService(Context.POWER_SERVICE);
        boolean dangHamPin = pin.isPowerSaveMode() || Build.VERSION.SDK_INT >= Build.VERSION_CODES.M && pin.isDeviceIdleMode();
        if (dangHamPin && (Build.VERSION.SDK_INT < Build.VERSION_CODES.S || !duocDungGio(app))) return false;
        if (Build.VERSION.SDK_INT < Build.VERSION_CODES.P) return true;
        int nhom = nhomHayMo(app);
        if (nhom <= UsageStatsManager.STANDBY_BUCKET_ACTIVE) return true;
        return Build.VERSION.SDK_INT >= Build.VERSION_CODES.Q && nhom <= UsageStatsManager.STANDBY_BUCKET_WORKING_SET
                && (nhacKe == null || nhacKe - nay > MOT_GIO_MS);
    }

    private static PendingIntent goiDay(Context app, int so) {
        return PendingIntent.getBroadcast(app, so, new Intent(app, ChuongHen.class),
                PendingIntent.FLAG_UPDATE_CURRENT | (Build.VERSION.SDK_INT >= Build.VERSION_CODES.M ? PendingIntent.FLAG_IMMUTABLE : 0));
    }

    private static AlarmManager may(Context app) {
        return (AlarmManager) app.getSystemService(Context.ALARM_SERVICE);
    }

    /**
     * Không có quyền giờ chính xác thì Android được gọi trễ tới 75% khoảng chờ, nhiều nhất một giờ. Nên hẹn sớm hơn sao cho trễ hết mức vẫn
     * chưa quá giờ nhắc; dậy sớm thì {@link NhacViec#chay} hẹn tiếp, khoảng chờ ngắn dần.
     * App lâu không mở thì Android chỉ cho gọi dậy rất ít (tệ nhất MỘT lần mỗi ngày): dậy sớm là mất luôn suất đúng giờ. Nên trước hơn một ngày
     * dậy một lần để xem lại, thấy App đang bị hạn chế thì hẹn thẳng giờ nhắc.
     */
    private static long lucGoiDay(Context app, long nay, long moc) {
        long con = moc - nay;
        if (con <= DA_GAN_MS || itSuatGoiDay(app)) return moc;
        if (con > MOT_NGAY_MS + 2 * MOT_GIO_MS) return moc - MOT_NGAY_MS - MOT_GIO_MS;
        return moc - Math.min(con * 3 / 7, MOT_GIO_MS);
    }

    /** Chỉ gọi từ Android 9 trở lên. */
    private static boolean itSuatGoiDay(Context app) {
        return nhomHayMo(app) > UsageStatsManager.STANDBY_BUCKET_WORKING_SET;
    }

    /** Android 9 trở lên xếp App theo mức khách hay mở: số càng lớn càng ít mở. */
    @TargetApi(Build.VERSION_CODES.P)
    private static int nhomHayMo(Context app) {
        return ((UsageStatsManager) app.getSystemService(Context.USAGE_STATS_SERVICE)).getAppStandbyBucket();
    }
}
