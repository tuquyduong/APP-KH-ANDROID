package com.tuquyduong.app;



public class DelegationService extends
        com.google.androidbrowserhelper.trusted.DelegationService {
    /** Chrome gọi dịch vụ này khi trang hỏi quyền hoặc hiện thông báo: phần riêng đang tắt thì đây là lúc nối lại cửa. */
    @Override
    public void onCreate() {
        super.onCreate();
        CauNoiWeb.lay(this).noi(true);
    }
}

