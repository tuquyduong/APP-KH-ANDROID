package com.tuquyduong.app;

import android.content.Intent;
import android.os.Binder;
import android.os.Bundle;
import android.os.Handler;
import android.os.IBinder;
import android.os.Looper;
import android.support.customtabs.ICustomTabsCallback;
import android.support.customtabs.IPostMessageService;

import androidx.browser.customtabs.PostMessageService;

/**
 * Nơi Chrome giao tin của trang mình. Khác bản gốc của thư viện một điểm: bản gốc giao tin vào địa chỉ Chrome nhớ từ đầu, nên khi máy
 * tắt phần riêng rồi Chrome gọi nó sống lại, tin rơi vào tiến trình đã chết. Ở đây giao thẳng cho cửa đang sống.
 * Dịch vụ này mở cho mọi App gọi, nên phải kiểm người gọi đúng là trình duyệt đang giữ trang.
 */
public final class CuaTin extends PostMessageService {
    private final Handler luongChinh = new Handler(Looper.getMainLooper());

    private final IPostMessageService.Stub noiNhan = new IPostMessageService.Stub() {
        @Override
        public void onMessageChannelReady(ICustomTabsCallback boQua, Bundle them) {
            giao(cua -> cua.onMessageChannelReady(them));
        }

        @Override
        public void onPostMessage(ICustomTabsCallback boQua, String tin, Bundle them) {
            giao(cua -> cua.onPostMessage(tin, them));
        }
    };

    private interface Viec {
        void lam(CauNoiWeb cua);
    }

    private void giao(Viec viec) {
        CauNoiWeb cua = CauNoiWeb.lay(this);
        if (cua.laTrinhDuyet(Binder.getCallingUid())) luongChinh.post(() -> viec.lam(cua));
    }

    /** Lúc bình thường cửa đã nối, gọi lại không làm gì. Chỉ có việc khi phần riêng vừa bị tắt mà trang vẫn đang mở. */
    @Override
    public void onCreate() {
        super.onCreate();
        CauNoiWeb.lay(this).noiLaiTrangDangMo();
    }

    @Override
    public IBinder onBind(Intent y) {
        return noiNhan;
    }
}
