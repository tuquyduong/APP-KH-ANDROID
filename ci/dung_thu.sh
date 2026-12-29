#!/usr/bin/env bash
# Dựng gói THỬ (debug, khoá debug tự sinh) + bài thử tĩnh. Không cần máy ảo.
set -euo pipefail
KQ="${1:?thieu thu muc ket qua}"; mkdir -p "$KQ"
bash ci/luat.sh "${GITHUB_REF_NAME:-$(git branch --show-current)}" | tee "$KQ/luat.txt"
bash thu/tinh.sh | tee "$KQ/tinh.txt"
chmod +x gradlew
./gradlew --no-daemon --console=plain assembleDebug
cp app/build/outputs/apk/debug/app-debug.apk app-thu.apk
ls -l app-thu.apk
# TẠM (chỉ lượt này): in khung thư viện thật để viết mã đúng tên hàm.
A=$(find ~/.gradle -name 'androidbrowserhelper-*.aar' | head -1); B=$(find ~/.gradle -name 'browser-1*.aar' | head -1); echo "$A $B"
mkdir -p /tmp/a /tmp/b; unzip -qo "$A" -d /tmp/a; unzip -qo "$B" -d /tmp/b
P=com.google.androidbrowserhelper.trusted
{ javap -p -c -cp /tmp/a/classes.jar:/tmp/b/classes.jar $P.LauncherActivity; javap -p -cp /tmp/a/classes.jar:/tmp/b/classes.jar $P.TwaLauncher $P.QualityEnforcer $P.SharedPreferencesTokenStore $P.SessionStore
  javap -p -cp /tmp/b/classes.jar androidx.browser.customtabs.CustomTabsSession androidx.browser.customtabs.CustomTabsClient androidx.browser.customtabs.PostMessageService androidx.browser.customtabs.CustomTabsCallback; cat /tmp/a/AndroidManifest.xml /tmp/b/AndroidManifest.xml; } > "$KQ/khung.txt" 2>&1 || true
