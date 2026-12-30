#!/usr/bin/env bash
# Dựng gói THỬ (debug, khoá debug tự sinh) + bài thử tĩnh + App lạ + các bản đột biến. Không cần máy ảo.
set -euo pipefail
KQ="${1:?thieu thu muc ket qua}"; mkdir -p "$KQ"
bash ci/luat.sh "${GITHUB_REF_NAME:-$(git branch --show-current)}" | tee "$KQ/luat.txt"
bash thu/tinh.sh | tee "$KQ/tinh.txt"
bash thu/web_that.sh  # App web thật cho Bước 6
chmod +x gradlew
# Tải thư viện trước, kho Maven bận thì đợi rồi thử lại. Lỗi mã thì vẫn hỏng ở lệnh dựng phía dưới.
for l in 1 2 3 4; do ./gradlew --no-daemon --console=plain -q :app:dependencies --configuration debugRuntimeClasspath >/dev/null && break; echo "tải thư viện hỏng lần $l"; sleep $((l * 40)); done
dung() { ./gradlew --no-daemon --console=plain -p "$1" assembleDebug; }
dung .
cp app/build/outputs/apk/debug/app-debug.apk app-thu.apk
# Bản dựng như phát hành (rút gọn mã), nhưng ký khoá THỬ của máy này. Không phải gói để nộp.
K=$(find "$HOME" -name debug.keystore -not -path "*/node_modules/*" | head -1)
./gradlew --no-daemon --console=plain assembleRelease "-Pandroid.injected.signing.store.file=$K" -Pandroid.injected.signing.store.password=android \
  -Pandroid.injected.signing.key.alias=androiddebugkey -Pandroid.injected.signing.key.password=android
cp app/build/outputs/apk/release/app-release.apk app-rut-gon.apk
# Bản 1.0.1 khách sẽ có trước (main), dựng nguyên mã, ký cùng khoá thử để nâng cấp được (Bước 7). Chỉ đọc main, không sửa.
CU=$(mktemp -d); git fetch -q --depth 1 origin 10f6b434e098c17e5afecb3ee86a75e73e235d70; git worktree add -q --detach "$CU" FETCH_HEAD; dung "$CU"
cp "$CU/app/build/outputs/apk/debug/app-debug.apk" app-cu.apk; git worktree remove --force "$CU"
dung thu/app_la
cp thu/app_la/build/outputs/apk/debug/app_la-debug.apk app-la.apk
# dot_bien <tên> <tệp> <lệnh sed>: dựng một bản App bị phá đúng một chỗ, để chứng minh bài thử bắt được chỗ đó
dot_bien() {
  local goc; goc=$(cat "$2")
  sed -i "$3" "$2"
  [ "$goc" != "$(cat "$2")" ] || { echo "đột biến $1 không đổi được gì"; exit 1; }
  dung .; cp app/build/outputs/apk/debug/app-debug.apk "app-db-$1.apk"
  printf '%s\n' "$goc" > "$2"
}
# Máy chỉ chạy bài Bước 7, 8 thì không cần các bản đột biến của Bước 1 đến 5
if [ "${BUOC:-*}" != "[78]" ] && ! git log -1 --format=%s | grep -qF '[chi 7]'; then . thu/dot_bien.sh; fi
J=app/src/main/java/com/tuquyduong/app
if [ "${BUOC:-*}" = "[78]" ]; then
  dot_bien phien "$J/CauNoiWeb.java" 's/^        return new Random().nextInt(Integer.MAX_VALUE);$/        return 96375;/'   # mở lại App vẫn dùng mã phiên cũ
  dot_bien quen_phien "$J/CauNoiWeb.java" 's/ ? soNho().getInt(MA_DANG_DUNG, maMoi()) : maMoi();/ ? maMoi() : maMoi();/'   # phần riêng sống lại mà quên mã của trang đang mở
  dot_bien xem_man "$J/CauNoiWeb.java" 's/ -> t.getTaskInfo().baseActivity != null)/ -> true)/'   # khách bấm Lùi thoát vẫn coi là còn trang
fi
# NHÁNH DÒ do4
if [[ "${LAN:-e}" == [ef] ]]; then
dot_bien khong_doi_mo "$J/CauNoiWeb.java" 's/^        if (lanNua < 1) return;$/        if (nhanLoi || lanNua < 1) return;/'   # Chrome nhận lời là thôi, không đợi cửa mở (bản cũ)
dot_bien xin_thua "$J/CauNoiWeb.java" 's#^        luongChinh.removeCallbacksAndMessages(null); // cửa đã mở.*$##'   # cửa mở rồi vẫn xin nữa
dot_bien xin_som "$J/CauNoiWeb.java" 's/DOI_CUA_MO_MS = 2000/DOI_CUA_MO_MS = 30/'   # xin lại khi cửa đang mở dở, như điện thoại chậm
fi
bash ci/kiem_goi.sh "$KQ" | tee "$KQ/kiem_goi.txt"
git diff --exit-code --stat -- '*.java' '*/AndroidManifest.xml'  # mã App phải về nguyên như cũ (shortcuts.xml thì lần dựng nào cũng tự sinh)
ls -l ./*.apk
