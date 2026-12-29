package com.tuquyduong.app;

import android.app.Activity;
import android.content.Intent;
import android.net.Uri;
import android.os.Bundle;
import android.util.Log;

/** ĐO THỬ, chỉ trong gói thử: khách chạm liên kết trên trang thì phần riêng sống dậy rồi nối cửa. */
public final class NoiLai extends Activity {
    @Override
    protected void onCreate(Bundle b) {
        super.onCreate(b);
        String kieu = getIntent().getData().getHost();
        Log.i("TQD_NOI", "goi day: " + kieu);
        if ("noi".equals(kieu)) CauNoiWeb.lay(this).noi(true);
        if ("moi".equals(kieu)) {
            CauNoiWeb.maPhien += 1;
            startActivity(new Intent(Intent.ACTION_VIEW, Uri.parse("https://tuquyduong.com/?noilai=c"), this, LauncherActivity.class));
        }
        finish();
    }
}
