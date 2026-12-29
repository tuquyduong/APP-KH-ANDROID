package com.tuquyduong.app;

import android.content.BroadcastReceiver;
import android.content.Context;
import android.content.Intent;

/** Nơi Android gọi dậy: tới giờ hẹn, máy vừa khởi động lại, App vừa được cập nhật, khách vừa cho giờ chính xác. Tất cả làm cùng một việc. Không mở cho App khác gọi. */
public final class ChuongHen extends BroadcastReceiver {
    @Override
    public void onReceive(Context c, Intent y) {
        NhacViec.chayAnToan(c.getApplicationContext());
    }
}
