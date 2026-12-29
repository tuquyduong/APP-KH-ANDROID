package com.tuquyduong.app;

import android.app.ActivityManager;
import android.content.BroadcastReceiver;
import android.content.Context;
import android.content.Intent;
import android.util.Log;

/** Nơi Android gọi dậy: tới giờ hẹn, máy vừa khởi động lại, App vừa được cập nhật, khách vừa cho giờ chính xác. Không mở cho App khác gọi. */
public final class ChuongHen extends BroadcastReceiver {
    @Override
    public void onReceive(Context c, Intent y) {
        NhacViec.chayAnToan(c.getApplicationContext());
        if (Intent.ACTION_MY_PACKAGE_REPLACED.equals(y.getAction())) dongManCu(c);
    }

    /**
     * App vừa cập nhật mà trang mở từ bản trước còn nằm nền: chạm biểu tượng thì Android chỉ đưa trang đó ra, phần riêng của bản mới không được gọi, nhắc không sang máy
     * mà không ai biết. Đóng đi để lần chạm kế tiếp mở lại từ đầu.
     */
    private static void dongManCu(Context c) {
        try {
            for (ActivityManager.AppTask t : ((ActivityManager) c.getSystemService(Context.ACTIVITY_SERVICE)).getAppTasks()) t.finishAndRemoveTask();
        } catch (RuntimeException e) {
            Log.w("TQD_KHUNG", "dong man cu: " + e.getClass().getSimpleName());
        }
    }
}
