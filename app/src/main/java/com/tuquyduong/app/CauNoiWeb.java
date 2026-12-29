package com.tuquyduong.app;

import android.content.ComponentName;
import android.content.Context;
import android.net.Uri;
import android.os.Bundle;
import android.os.Handler;
import android.os.Looper;
import android.util.Log;

import androidx.browser.customtabs.CustomTabsClient;
import androidx.browser.customtabs.CustomTabsService;
import androidx.browser.customtabs.CustomTabsServiceConnection;
import androidx.browser.customtabs.CustomTabsSession;

import com.google.androidbrowserhelper.trusted.QualityEnforcer;
import com.google.androidbrowserhelper.trusted.TwaLauncher;

import java.util.Arrays;

/**
 * Cửa nói chuyện hai chiều giữa App web (chạy trong Chrome) và phần riêng trong máy.
 * Lớp này chỉ giữ cửa và chuyển chữ; hiểu nội dung tin là việc của {@link NguoiNhan}.
 * Chrome chỉ giao tin cho đúng trang mình (hostName): sang trang khác thì cửa đóng, về lại thì mở cửa mới.
 * Mọi hàm chạy trên luồng chính.
 */
final class CauNoiWeb extends QualityEnforcer {
    interface NguoiNhan {
        void nhan(String tin, CauNoiWeb cua);
    }

    /** Chỉ ghi trạng thái cửa, KHÔNG BAO GIỜ ghi nội dung tin. */
    private static final String NHAT_KY = "TQD_CUA";
    /** Khung mở trang và cửa này phải dùng CHUNG một phiên thì Chrome mới coi là một. */
    static final int MA_PHIEN = 96375;
    private static final int SO_LAN_XIN = 10;
    private static final long NGHI_GIUA_HAI_LAN_XIN_MS = 500;

    private static CauNoiWeb chung;
    static NguoiNhan nguoiNhan = (tin, cua) -> { };

    private final Context app;
    private final Uri trang;
    private final Handler luongChinh = new Handler(Looper.getMainLooper());
    private String trinhDuyet;
    private CustomTabsSession phien;
    private boolean daNoi;
    private boolean trangDaMoSan;

    private final CustomTabsServiceConnection ketNoi = new CustomTabsServiceConnection() {
        /** Chạy lúc nối lần đầu VÀ mỗi lần Chrome bị tắt rồi sống lại. */
        @Override
        public void onCustomTabsServiceConnected(ComponentName ten, CustomTabsClient chrome) {
            chrome.warmup(0);
            phien = chrome.newSession(CauNoiWeb.this, MA_PHIEN);
            Log.i(NHAT_KY, "noi Chrome, phien=" + (phien != null));
            if (trangDaMoSan) xinCua(SO_LAN_XIN);
            trangDaMoSan = false;
        }

        @Override
        public void onServiceDisconnected(ComponentName ten) {
            Log.i(NHAT_KY, "Chrome tat");
            phien = null;
        }
    };

    private CauNoiWeb(Context app) {
        this.app = app;
        this.trang = Uri.parse("https://" + app.getString(R.string.hostName));
    }

    static CauNoiWeb lay(Context c) {
        if (chung == null) chung = new CauNoiWeb(c.getApplicationContext());
        return chung;
    }

    /**
     * @param trangDaMoSan true: trang đang mở từ trước nên sẽ không có tin "tải xong", phải xin cửa ngay khi nối được.
     *                     false: đợi trang tải xong mới xin. Xin hai lần cho một trang là Chrome hỏng cửa ở lần tải sau (đã đo).
     */
    void noi(boolean trangDaMoSan) {
        String trinhDuyet = trinhDuyet();
        if (daNoi || trinhDuyet == null) return;
        this.trangDaMoSan = trangDaMoSan;
        daNoi = CustomTabsClient.bindCustomTabsService(app, trinhDuyet, ketNoi);
    }

    boolean laTrinhDuyet(int uid) {
        String trinhDuyet = trinhDuyet();
        String[] goi = app.getPackageManager().getPackagesForUid(uid);
        return trinhDuyet != null && goi != null && Arrays.asList(goi).contains(trinhDuyet);
    }

    /** Đúng trình duyệt khung sẽ chọn để mở trang. */
    private String trinhDuyet() {
        if (trinhDuyet == null) trinhDuyet = new TwaLauncher(app).getProviderPackage();
        return trinhDuyet;
    }

    void ngat() {
        if (!daNoi) return;
        app.unbindService(ketNoi);
        daNoi = false;
        phien = null;
    }

    /** @return true khi Chrome đã nhận tin. Chưa chắc web đã xử lý: cần chắc thì web phải trả lời. */
    boolean gui(String tin) {
        return phien != null && phien.postMessage(tin, null) == CustomTabsService.RESULT_SUCCESS;
    }

    @Override
    public void onNavigationEvent(int suKien, Bundle them) {
        super.onNavigationEvent(suKien, them);
        if (suKien == NAVIGATION_FINISHED) xinCua(SO_LAN_XIN);
    }

    @Override
    public void onMessageChannelReady(Bundle them) {
        Log.i(NHAT_KY, "cua mo");
    }

    @Override
    public void onPostMessage(String tin, Bundle them) {
        nguoiNhan.nhan(tin, this);
    }

    /** Chrome từ chối khi chưa khởi động xong, nên xin lại vài lần. */
    private void xinCua(int conLai) {
        luongChinh.removeCallbacksAndMessages(null);
        if (phien == null) return;
        boolean nhanLoi = phien.requestPostMessageChannel(trang, trang, new Bundle());
        Log.i(NHAT_KY, "xin cua: " + nhanLoi);
        if (nhanLoi) return;
        if (conLai > 1) luongChinh.postDelayed(() -> xinCua(conLai - 1), NGHI_GIUA_HAI_LAN_XIN_MS);
    }
}
