package com.tuquyduong.app;

import android.content.BroadcastReceiver;
import android.content.Context;
import android.content.Intent;
import android.os.Process;

/** CHỈ có trong gói thử: tắt ngang phần riêng như máy thiếu bộ nhớ, không dọn dẹp gì. Lệnh tắt từ ngoài bị Android 10, 13 bỏ qua khi trang còn mở (lượt 9a8aba7). */
public final class TatThu extends BroadcastReceiver {
    @Override
    public void onReceive(Context c, Intent y) {
        Process.killProcess(Process.myPid());
    }
}
