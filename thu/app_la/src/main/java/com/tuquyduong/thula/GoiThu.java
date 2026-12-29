package com.tuquyduong.thula;

import android.app.Activity;
import android.content.ComponentName;
import android.content.Context;
import android.content.Intent;
import android.content.ServiceConnection;
import android.os.Bundle;
import android.os.IBinder;
import android.os.RemoteException;
import android.support.customtabs.IPostMessageService;
import android.util.Log;

/** Giả làm Chrome: gọi thẳng dịch vụ nhận tin của App, y như Chrome gọi. App phải bỏ qua. */
public final class GoiThu extends Activity implements ServiceConnection {
    private static final String TIN = "{\"loai\":\"thu\",\"ca\":\"APP_LA\",\"so\":1}";

    @Override
    protected void onCreate(Bundle b) {
        super.onCreate(b);
        Intent y = new Intent().setClassName("com.tuquyduong.app", "androidx.browser.customtabs.PostMessageService");
        Log.i("TQD_LA", "noi: " + getApplicationContext().bindService(y, this, Context.BIND_AUTO_CREATE));
    }

    @Override
    public void onServiceConnected(ComponentName ten, IBinder day) {
        IPostMessageService cua = IPostMessageService.Stub.asInterface(day);
        try {
            cua.onMessageChannelReady(null, null);
            cua.onPostMessage(null, TIN, null);
            Log.i("TQD_LA", "da goi xong");
        } catch (RemoteException | RuntimeException e) {
            Log.i("TQD_LA", "loi " + e);
        }
        getApplicationContext().unbindService(this);
        finish();
    }

    @Override
    public void onServiceDisconnected(ComponentName ten) { }
}
