package com.tuquyduong.app;

import android.annotation.TargetApi;
import android.app.ActivityManager;
import android.content.ComponentName;
import android.content.Context;
import android.content.SharedPreferences;
import android.net.Uri;
import android.os.Build;
import android.os.Bundle;
import android.os.Handler;
import android.os.Looper;
import android.util.Log;

import androidx.browser.customtabs.CustomTabsClient;
import androidx.browser.customtabs.CustomTabsService;
import androidx.browser.customtabs.CustomTabsServiceConnection;
import androidx.browser.customtabs.CustomTabsSession;

import com.google.androidbrowserhelper.trusted.QualityEnforcer;
import com.google.androidbrowserhelper.trusted.TwaSharedPreferencesManager;

import java.util.Arrays;
import java.util.Random;

/**
 * Cửa nói chuyện hai chiều giữa App web (chạy trong Chrome) và phần riêng trong máy.
 * Lớp này chỉ giữ cửa và chuyển chữ; hiểu nội dung tin là việc của {@link NguoiNhan}.
 * Chrome chỉ giao tin cho đúng trang mình (hostName): sang trang khác thì cửa đóng, về lại thì mở cửa mới.
 * Mọi hàm chạy trên luồng chính, trừ {@link #lay} và {@link #laTrinhDuyet}.
 */
final class CauNoiWeb extends QualityEnforcer {
    interface NguoiNhan {
        void nhan(String tin, CauNoiWeb cua);
    }

    /** Chỉ ghi trạng thái cửa, KHÔNG BAO GIỜ ghi nội dung tin. */
    private static final String NHAT_KY = "TQD_CUA";
    private static final String SO_NHO = "cua_noi", MA_DANG_DUNG = "ma_phien";
    private static final int SO_LAN_XIN = 10;
    private static final long NGHI_GIUA_HAI_LAN_XIN_MS = 500;
    /** Chrome nhận lời rồi mà cửa chưa mở: đợi chừng này thì xin lại, tối đa ngần này lần cho một trang. Chrome nhận lời ngay thì xong ở giây thứ 4, trước lúc web hiện nút "Nối lại" (giây thứ 5). */
    private static final long DOI_CUA_MO_MS = 2000;
    private static final int SO_LAN_DOI_MO = 3;

    private static CauNoiWeb chung;
    /** Bản thử (debug) đặt người nhận khác để đếm tin. */
    static NguoiNhan nguoiNhan;

    private final Context app;
    private final Uri trang;
    private final Handler luongChinh = new Handler(Looper.getMainLooper());
    /** Trình duyệt cửa đang (hoặc vừa) nối. Luồng nhận tin của dịch vụ cũng đọc. */
    private volatile String trinhDuyet;
    private CustomTabsClient chrome;
    private CustomTabsSession phien;
    private boolean daNoi;
    /** Xem {@link #maPhienDeMoTrang}. */
    private int maPhien;
    /** Hai việc phải làm ngay khi nối được Chrome. Bình thường không việc nào: đợi trang tải xong. */
    private boolean noiLaDangKy;
    private boolean noiLaXinCua;

    private final CustomTabsServiceConnection ketNoi = new CustomTabsServiceConnection() {
        /**
         * Chạy lúc nối lần đầu VÀ mỗi lần Chrome bị tắt rồi sống lại. Khung vừa mở trang thì CHƯA đăng ký phiên ở đây: Chrome từ bản 160 chỉ nghe
         * nơi đăng ký SAU CÙNG, giành sớm thì khung mất quyền gửi ảnh màn chờ. Đợi trang tải xong mới đăng ký (xem {@link #xinCua}).
         */
        @Override
        public void onCustomTabsServiceConnected(ComponentName ten, CustomTabsClient client) {
            chrome = client;
            lamNong();
            Log.i(NHAT_KY, "noi Chrome, dang ky=" + noiLaDangKy + " xin=" + noiLaXinCua);
            if (noiLaDangKy) dangKy();
            if (noiLaXinCua) xinCua(SO_LAN_XIN);
            // Từ đây mà nối lại thì là Chrome vừa sống lại: đăng ký ngay để màn được dựng lại tìm thấy phiên, còn xin cửa thì đợi trang tải xong.
            noiLaDangKy = true;
            noiLaXinCua = false;
        }

        @Override
        public void onServiceDisconnected(ComponentName ten) {
            Log.i(NHAT_KY, "Chrome tat");
            luongChinh.removeCallbacksAndMessages(null); // Chrome sống lại thì đợi trang tải xong mới xin, không xin theo hẹn cũ
            chrome = null;
            phien = null;
        }

        /** Chrome được cập nhật: kết nối cũ chết hẳn, phải nối mới. */
        @Override
        public void onBindingDied(ComponentName ten) {
            ngat();
            noi(trinhDuyet, true, false);
        }
    };

    private CauNoiWeb(Context app) {
        this.app = app;
        this.trang = Uri.parse("https://" + app.getString(R.string.hostName));
        if (nguoiNhan == null) nguoiNhan = new HopThu(app);
        // Android 8 trở xuống không thay được dịch vụ nhận tin (xem {@link XuongDung}): dùng lại mã cũ là tin rơi vào tiến trình đã chết, nên không đọc lại
        maPhien = Build.VERSION.SDK_INT >= Build.VERSION_CODES.P ? soNho().getInt(MA_DANG_DUNG, maMoi()) : maMoi();
    }

    private SharedPreferences soNho() {
        return app.getSharedPreferences(SO_NHO, Context.MODE_PRIVATE);
    }

    private static int maMoi() {
        return new Random().nextInt(Integer.MAX_VALUE);
    }

    /**
     * Khung mở trang và cửa này phải dùng CHUNG mã phiên thì Chrome mới coi là một. App mở từ đầu là một mã MỚI: Chrome đời cũ (đọc mã bản 124, 138) gặp lại mã
     * đã từng có cửa thì ngắt cửa từ trang thứ hai và không mở lại nữa. Trang đang mở thì GIỮ mã, đổi là trang chồng thêm một lớp (đo ở Bước 1).
     * Nhớ xuống máy vì phần riêng bị tắt lúc trang đang mở, khi sống lại phải dùng đúng mã của trang đó.
     */
    int maPhienDeMoTrang(boolean moTuDau) {
        if (moTuDau) {
            maPhien = maMoi();
            soNho().edit().putInt(MA_DANG_DUNG, maPhien).apply();
        }
        return maPhien;
    }

    static synchronized CauNoiWeb lay(Context c) {
        if (chung == null) chung = new CauNoiWeb(c.getApplicationContext());
        return chung;
    }

    /** Khung sắp mở trang bằng trình duyệt này. Khách vừa đổi trình duyệt mặc định thì bỏ cửa cũ. */
    void noiDeMoTrang(String trinhDuyetSeMo) {
        if (daNoi && !trinhDuyetSeMo.equals(trinhDuyet)) ngat();
        luongChinh.removeCallbacksAndMessages(null); // lần xin lại của trang cũ mà chạy lúc này là giành đăng ký trước khung
        phien = null; // khung sắp đăng ký đè lên phiên cũ
        if (chrome == null) noiLaDangKy = false; // Chrome đang sống lại thì nhường khung đăng ký trước, khung còn phải gửi ảnh màn chờ
        noi(trinhDuyetSeMo, false, false);
    }

    /**
     * Phần riêng vừa bị tắt rồi được Chrome gọi dậy. Cửa đang nối thì không làm gì. Khách đã đóng App thì Chrome vẫn gọi dậy (nó còn giữ dịch vụ), nhưng lúc đó
     * không có trang nào: xin cửa trước như vậy làm trang mở sau (khách chạm lời nhắc) mất cửa từ lần tải thứ hai (đo trên Chrome 124, lượt e899724).
     */
    void noiLaiTrangDangMo() {
        if (!coManTrongMay()) return;
        noi(new TwaSharedPreferencesManager(app).readLastLaunchedProviderPackageName(), true, true);
    }

    /**
     * App còn màn trong máy (đang mở hay nằm nền). Màn trang của Chrome nằm chung với màn của App nên còn màn là còn trang. Khách bấm Lùi thoát thì App vẫn nằm trong
     * danh sách gần đây nhưng không còn màn nào: `baseActivity` rỗng. Chỉ {@link CuaTin} gọi tới, mà lớp đó có từ Android 9.
     */
    @TargetApi(Build.VERSION_CODES.P)
    private boolean coManTrongMay() {
        ActivityManager may = (ActivityManager) app.getSystemService(Context.ACTIVITY_SERVICE);
        for (ActivityManager.AppTask t : may.getAppTasks()) {
            if (thu("xem man", () -> t.getTaskInfo().baseActivity != null)) return true;
        }
        return false;
    }

    /** Xin cửa hai lần cho một trang là Chrome hỏng cửa ở lần tải sau (đã đo), nên chỉ xin ngay khi chắc trang đã tải xong từ trước. */
    private void noi(String ten, boolean dangKyNgay, boolean xinNgay) {
        if (daNoi || ten == null) return;
        trinhDuyet = ten;
        noiLaDangKy = dangKyNgay;
        noiLaXinCua = xinNgay;
        daNoi = thu("noi", () -> CustomTabsClient.bindCustomTabsService(app, ten, ketNoi));
    }

    /** Chạy ở luồng nhận tin của dịch vụ, không phải luồng chính. */
    boolean laTrinhDuyet(int uid) {
        String dangDung = trinhDuyet;
        String[] goi = app.getPackageManager().getPackagesForUid(uid);
        return dangDung != null && goi != null && Arrays.asList(goi).contains(dangDung);
    }

    void ngat() {
        if (!daNoi) return;
        luongChinh.removeCallbacksAndMessages(null);
        thu("ngat", () -> {
            app.unbindService(ketNoi);
            return true;
        });
        daNoi = false;
        chrome = null;
        phien = null;
    }

    /** @return true khi Chrome đã nhận tin. Web có thể đang ở trang khác hay chưa xử lý: cần chắc thì web phải trả lời. */
    boolean gui(String tin) {
        return phien != null && thu("gui", () -> phien.postMessage(tin, null) == CustomTabsService.RESULT_SUCCESS);
    }

    @Override
    public void onNavigationEvent(int suKien, Bundle them) {
        super.onNavigationEvent(suKien, them);
        if (suKien != NAVIGATION_FINISHED) return;
        if (chrome == null) noiLaXinCua = true; // trang tải xong trước khi nối được
        xinCua(SO_LAN_XIN);
    }

    @Override
    public void onMessageChannelReady(Bundle them) {
        luongChinh.removeCallbacksAndMessages(null); // cửa đã mở thì KHÔNG xin nữa
        Log.i(NHAT_KY, "cua mo");
    }

    @Override
    public void onPostMessage(String tin, Bundle them) {
        nguoiNhan.nhan(tin, this);
    }

    /**
     * Chrome từ chối khi chưa khởi động xong, khi khách chưa qua màn chào của Chrome, hoặc khi khung vừa đăng ký đè: đăng ký lại rồi xin lại.
     * Chrome nhận lời cũng chưa chắc: trang tải xong trước khi màn dựng xong thì Chromium mới bỏ quên lần xin đó (28/120 vòng, lượt f96468d). Nên đợi cửa mở
     * thật ({@link #onMessageChannelReady}), quá hạn thì xin lại trên CÙNG phiên. Ở web lạ Chrome cũng báo "cửa mở" nhưng trang lạ không nhận được cửa (bài Bước 1 canh).
     */
    private void xinCua(int conLai) {
        luongChinh.removeCallbacksAndMessages(null);
        if (chrome == null) return;
        boolean nhanLoi = (phien != null || dangKy()) && thu("xin", () -> phien.requestPostMessageChannel(trang, trang, new Bundle()));
        Log.i(NHAT_KY, "xin cua: " + nhanLoi);
        int lanNua = (nhanLoi ? Math.min(conLai, SO_LAN_DOI_MO) : conLai) - 1;
        if (lanNua < 1) return;
        luongChinh.postDelayed(() -> {
            if (!nhanLoi) {
                lamNong();
                phien = null;
            }
            xinCua(lanNua);
        }, nhanLoi ? DOI_CUA_MO_MS : NGHI_GIUA_HAI_LAN_XIN_MS);
    }

    private boolean dangKy() {
        return chrome != null && thu("dang ky", () -> (phien = chrome.newSession(this, maPhien)) != null);
    }

    private void lamNong() {
        thu("lam nong", () -> chrome != null && chrome.warmup(0));
    }

    private interface Goi {
        boolean lam();
    }

    /** Trình duyệt ném lỗi thì coi như không có cửa; App vẫn mở trang như thường. */
    private static boolean thu(String viec, Goi goi) {
        try {
            return goi.lam();
        } catch (RuntimeException e) {
            Log.w(NHAT_KY, viec + ": " + e.getClass().getSimpleName());
            return false;
        }
    }
}
