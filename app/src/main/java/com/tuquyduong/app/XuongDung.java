package com.tuquyduong.app;

import android.annotation.TargetApi;
import android.app.AppComponentFactory;
import android.app.Service;
import android.content.Intent;
import android.os.Build;

import androidx.browser.customtabs.PostMessageService;

/**
 * Chrome chỉ gọi dịch vụ nhận tin theo ĐÚNG tên gốc của thư viện (đổi tên là Chrome từ chối mở cửa). Nên bản khai giữ tên gốc,
 * còn ở đây dựng {@link CuaTin} thay vào. Android 8 trở xuống không có cơ chế này: cửa vẫn mở, chỉ không tự nối lại khi phần riêng bị tắt.
 */
@TargetApi(Build.VERSION_CODES.P)
public final class XuongDung extends AppComponentFactory {
    @Override
    public Service instantiateService(ClassLoader cl, String ten, Intent y)
            throws InstantiationException, IllegalAccessException, ClassNotFoundException {
        if (PostMessageService.class.getName().equals(ten)) return new CuaTin();
        return super.instantiateService(cl, ten, y);
    }
}
