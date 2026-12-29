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
import com.google.androidbrowserhelper.trusted.TwaSharedPreferencesManager;

import java.util.Arrays;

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
    /** Khung mở trang và cửa này phải dùng CHUNG mã phiên thì Chrome mới coi là một. */
    static final int MA_PHIEN = 96375;
    private static final int SO_LAN_XIN = 10;
    private static final long NGHI_GIUA_HAI_LAN_XIN_MS = 500;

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
    /** Hai việc phải làm ngay khi nối được Chrome. Bình thường không việc nào: đợi trang tải xong. */
    private boolean noiLaDangKy;
    private boolean noiLaXinCua;
    /** Đã xin cửa lúc chưa biết có trang nào không (Chrome vừa sống lại, chưa mở trang): cửa đó sẽ mở cho trang đầu tiên tải sau này. */
    private boolean xinTruoc;
    private boolean trangDangTai;
    /** Trang đang tải đã có cửa nhờ lần xin trước, tải xong thì không được xin nữa. */
    private boolean trangCoCuaSan;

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
            if (noiLaXinCua) {
                xinTruoc = true;
                xinCua(SO_LAN_XIN);
            }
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

    /** Phần riêng vừa bị tắt rồi được gọi dậy trong khi trang vẫn mở. Cửa đang nối thì không làm gì. */
    void noiLaiTrangDangMo() {
        noi(new TwaSharedPreferencesManager(app).readLastLaunchedProviderPackageName(), true, true);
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
        if (suKien == NAVIGATION_STARTED) {
            trangDangTai = true;
            trangCoCuaSan = false;
        }
        if (suKien != NAVIGATION_FINISHED) return;
        trangDangTai = false;
        if (trangCoCuaSan) {
            Log.i(NHAT_KY, "trang da co cua, khong xin them");
            return;
        }
        xinTruoc = false;
        if (chrome == null) noiLaXinCua = true; // trang tải xong trước khi nối được
        xinCua(SO_LAN_XIN);
    }

    @Override
    public void onMessageChannelReady(Bundle them) {
        Log.i(NHAT_KY, "cua mo");
        trangCoCuaSan = xinTruoc && trangDangTai;
        xinTruoc = false;
    }

    @Override
    public void onPostMessage(String tin, Bundle them) {
        nguoiNhan.nhan(tin, this);
    }

    /** Chrome từ chối khi chưa khởi động xong, khi khách chưa qua màn chào của Chrome, hoặc khi khung vừa đăng ký đè: đăng ký lại rồi xin lại. */
    private void xinCua(int conLai) {
        luongChinh.removeCallbacksAndMessages(null);
        if (chrome == null) return;
        boolean nhanLoi = (phien != null || dangKy()) && thu("xin", () -> phien.requestPostMessageChannel(trang, trang, new Bundle()));
        Log.i(NHAT_KY, "xin cua: " + nhanLoi);
        if (nhanLoi || conLai <= 1) return;
        luongChinh.postDelayed(() -> {
            lamNong();
            phien = null;
            xinCua(conLai - 1);
        }, NGHI_GIUA_HAI_LAN_XIN_MS);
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
