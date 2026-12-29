package com.tuquyduong.app;

import android.annotation.TargetApi;
import android.app.ActivityManager;
import android.content.ComponentName;
import android.content.Context;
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
    /**
     * Khung mở trang và cửa này phải dùng CHUNG mã phiên thì Chrome mới coi là một. Android 8 trở xuống không thay được dịch vụ nhận tin (xem {@link XuongDung}):
     * App bị tắt rồi mở lại mà mã phiên như cũ thì Chrome còn sống vẫn giao tin vào tiến trình đã chết, nên mỗi lần App chạy lại phải là một mã mới.
     */
    static final int MA_PHIEN = Build.VERSION.SDK_INT >= Build.VERSION_CODES.P ? 96375 : new Random().nextInt(Integer.MAX_VALUE);
    private static final int SO_LAN_XIN = 10;
    private static final long NGHI_GIUA_HAI_LAN_XIN_MS = 500;
    /**
     * App web có cửa là chào ngay. Trang tải xong ngần này mà chưa nghe gì thì cửa đã rơi: khách mở lại App lúc Chrome còn sống thì Chrome đời cũ (đo ở bản 124, 138)
     * nhận lời xin mà làm rơi cửa từ trang thứ hai. Xin lại; web luôn dùng cửa tới sau cùng nên xin thừa không sao. Phải ngắn hơn 5 giây web đợi trước khi mời "Nối lại".
     */
    private static final long DOI_WEB_CHAO_MS = 2_000;
    private static final int SO_LAN_XIN_LAI = 3;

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
    private boolean daNgheTrangNay;
    private int conXinLai = SO_LAN_XIN_LAI;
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
    }

    static synchronized CauNoiWeb lay(Context c) {
        if (chung == null) chung = new CauNoiWeb(c.getApplicationContext());
        return chung;
    }

    /** Khung sắp mở trang bằng trình duyệt này. Khách vừa đổi trình duyệt mặc định thì bỏ cửa cũ. */
    void noiDeMoTrang(String trinhDuyetSeMo) {
        if (daNoi && !trinhDuyetSeMo.equals(trinhDuyet)) ngat();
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
        daNgheTrangNay = false;
        conXinLai = SO_LAN_XIN_LAI;
        if (chrome == null) noiLaXinCua = true; // trang tải xong trước khi nối được
        xinCua(SO_LAN_XIN);
    }

    @Override
    public void onMessageChannelReady(Bundle them) {
        Log.i(NHAT_KY, "cua mo");
    }

    @Override
    public void onPostMessage(String tin, Bundle them) {
        daNgheTrangNay = true;
        nguoiNhan.nhan(tin, this);
    }

    /** Chrome từ chối khi chưa khởi động xong, khi khách chưa qua màn chào của Chrome, hoặc khi khung vừa đăng ký đè: đăng ký lại rồi xin lại. */
    private void xinCua(int conLai) {
        luongChinh.removeCallbacksAndMessages(null);
        if (chrome == null) return;
        boolean nhanLoi = (phien != null || dangKy()) && thu("xin", () -> phien.requestPostMessageChannel(trang, trang, new Bundle()));
        Log.i(NHAT_KY, "xin cua: " + nhanLoi);
        if (nhanLoi) luongChinh.postDelayed(this::xinLaiNeuIm, DOI_WEB_CHAO_MS);
        if (nhanLoi || conLai <= 1) return;
        luongChinh.postDelayed(() -> {
            lamNong();
            phien = null;
            xinCua(conLai - 1);
        }, NGHI_GIUA_HAI_LAN_XIN_MS);
    }

    private void xinLaiNeuIm() {
        if (daNgheTrangNay || conXinLai <= 0) return;
        conXinLai--;
        Log.i(NHAT_KY, "cua im, xin lai");
        xinCua(1);
    }

    private boolean dangKy() {
        return chrome != null && thu("dang ky", () -> (phien = chrome.newSession(this, MA_PHIEN)) != null);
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
