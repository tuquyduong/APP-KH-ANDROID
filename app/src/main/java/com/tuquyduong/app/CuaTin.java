package com.tuquyduong.app;

import androidx.browser.customtabs.PostMessageService;

/**
 * Nơi Chrome giao tin của trang mình. Máy thiếu bộ nhớ tắt phần riêng thì Chrome (đang giữ trang) gọi dịch vụ này sống lại:
 * lúc đó phải nối lại cửa, vì cửa cũ đã mất cùng phần riêng.
 */
public final class CuaTin extends PostMessageService {
    @Override
    public void onCreate() {
        super.onCreate();
        CauNoiWeb.lay(this).noi();
    }
}
