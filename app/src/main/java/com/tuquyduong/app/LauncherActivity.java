/*
 * Copyright 2020 Google Inc.
 *
 * Licensed under the Apache License, Version 2.0 (the "License");
 * you may not use this file except in compliance with the License.
 * You may obtain a copy of the License at
 *
 *      http://www.apache.org/licenses/LICENSE-2.0
 *
 * Unless required by applicable law or agreed to in writing, software
 * distributed under the License is distributed on an "AS IS" BASIS,
 * WITHOUT WARRANTIES OR CONDITIONS OF ANY KIND, either express or implied.
 * See the License for the specific language governing permissions and
 * limitations under the License.
 */
package com.tuquyduong.app;

import android.content.Intent;
import android.content.pm.ActivityInfo;
import android.net.Uri;
import android.os.Build;
import android.os.Bundle;
import android.util.Log;

import com.google.androidbrowserhelper.trusted.SharedPreferencesTokenStore;
import com.google.androidbrowserhelper.trusted.TwaLauncher;

import androidx.browser.customtabs.CustomTabsCallback;



public class LauncherActivity
        extends com.google.androidbrowserhelper.trusted.LauncherActivity {
    /** Mở App bằng liên kết khi App đang chạy sẽ có hai màn này cùng lúc; chỉ ngắt cửa khi màn cuối cùng đóng. */
    private static int soManDangSong;
    /** Màn dưới cùng của App. Khách chạm liên kết tuquyduong.com ở App khác thì có thêm một màn tạm nằm trên, đóng ngay, KHÔNG phải khách đóng App. */
    private boolean laManGoc;

    static boolean coManDangSong() {
        return soManDangSong > 0;
    }
    

    

    @Override
    protected void onCreate(Bundle savedInstanceState) {
        laManGoc = isTaskRoot();
        soManDangSong++; // trước super: super mở trang ngay trong onCreate
        super.onCreate(savedInstanceState);
        // Setting an orientation crashes the app due to the transparent background on Android 8.0
        // Oreo and below. We only set the orientation on Oreo and above. This only affects the
        // splash screen and Chrome will still respect the orientation.
        // See https://github.com/GoogleChromeLabs/bubblewrap/issues/496 for details.
        if (Build.VERSION.SDK_INT > Build.VERSION_CODES.O) {
            setRequestedOrientation(ActivityInfo.SCREEN_ORIENTATION_USER_PORTRAIT);
        } else {
            setRequestedOrientation(ActivityInfo.SCREEN_ORIENTATION_UNSPECIFIED);
        }
        NhacViec.chayAnToan(getApplicationContext()); // khách buộc dừng App trong Cài đặt là Android bỏ mọi lần hẹn: mở App thì hẹn lại
    }

    @Override
    protected Uri getLaunchingUrl() {
        // Get the original launch Url.
        Uri uri = super.getLaunchingUrl();

        

        return uri;
    }

    /** Như bản gốc của thư viện, chỉ khác mã phiên do {@link CauNoiWeb} giữ để cửa nói chuyện dùng chung phiên với trang đang mở. */
    @Override
    protected TwaLauncher createTwaLauncher() {
        CauNoiWeb cua = CauNoiWeb.lay(this);
        TwaLauncher khung = new TwaLauncher(this, null, cua.maPhienDeMoTrang(laManGoc), new SharedPreferencesTokenStore(this));
        if (khung.getProviderPackage() != null) cua.noiDeMoTrang(khung.getProviderPackage());
        choChromeDocAnhManCho();
        return khung;
    }

    /**
     * Chrome từ bản 152 chỉ nhận ảnh màn chờ khi chính App có quyền ghi rõ trên ảnh đó. Thư viện 2.6.2 chưa tự cấp (bản sau của họ có sửa đúng
     * như vậy). Thiếu thì khách không thấy ảnh màn chờ.
     */
    private void choChromeDocAnhManCho() {
        Uri anh = Uri.parse("content://" + getString(R.string.providerAuthority) + "/twa_splash/splash_image.png");
        try {
            grantUriPermission(getPackageName(), anh,
                    Intent.FLAG_GRANT_READ_URI_PERMISSION | Intent.FLAG_GRANT_PERSISTABLE_URI_PERMISSION); // Android chỉ ghi nhận quyền tự cấp khi có cờ thứ hai
        } catch (RuntimeException e) {
            Log.w("TQD_KHUNG", "anh man cho: " + e.getClass().getSimpleName());
        }
    }

    @Override
    protected CustomTabsCallback getCustomTabsCallback() {
        return CauNoiWeb.lay(this);
    }

    /** Khách đóng App thì ngắt. Máy tự dọn màn này (thiếu bộ nhớ) mà trang còn mở thì GIỮ cửa. */
    @Override
    protected void onDestroy() {
        super.onDestroy();
        soManDangSong--;
        if (soManDangSong == 0 && laManGoc && isFinishing()) CauNoiWeb.lay(this).ngat();
    }
}
