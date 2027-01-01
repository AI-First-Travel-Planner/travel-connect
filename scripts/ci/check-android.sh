#!/usr/bin/env bash
# Kiểm manifest gộp và phụ thuộc cấm (ADR-E10 mục 4, ADR-E09). Chạy sau `flutter build` của cùng variant.
# Dùng: bash scripts/ci/check-android.sh <variant>   (devDebug, stagingRelease, prodRelease)
set -euo pipefail
variant="${1:?thiếu variant, ví dụ devDebug}"
fail=0

manifest=$(find build/app/intermediates/merged_manifests/"$variant" -name AndroidManifest.xml 2>/dev/null | head -1)
[ -n "$manifest" ] || { echo "Không thấy manifest gộp của $variant: build trước đã."; exit 2; }

# Quyền cho phép ở GĐ1. Thêm quyền = cập nhật Data safety trước, rồi thêm vào đây và rule 02.
# Gộp dòng trước khi quét: thẻ có nhiều thuộc tính được viết trên nhiều dòng.
permissions=$(tr '\r\n' '  ' <"$manifest" | grep -oE '<uses-permission[^>]*>' || true)
extra=$(echo "$permissions" | sed -nE 's/.*android:name="([^"]+)".*/\1/p' |
  grep -vxE 'android\.permission\.(INTERNET|ACCESS_NETWORK_STATE|ACCESS_COARSE_LOCATION|ACCESS_FINE_LOCATION|CAMERA|POST_NOTIFICATIONS|WAKE_LOCK|VIBRATE|READ_MEDIA_IMAGES|READ_MEDIA_VISUAL_USER_SELECTED|READ_EXTERNAL_STORAGE|WRITE_EXTERNAL_STORAGE)|com\.google\.android\.c2dm\.permission\.RECEIVE|.+\.DYNAMIC_RECEIVER_NOT_EXPORTED_PERMISSION' || true)
if [ -n "$extra" ]; then echo "Quyền ngoài danh sách cho phép trong $variant:"; echo "$extra"; fail=1; fi

# Đọc bộ nhớ chỉ cho Android 12 trở xuống; từ Android 13 dùng READ_MEDIA_IMAGES (TASK-178).
storage=$(echo "$permissions" | grep 'android\.permission\.READ_EXTERNAL_STORAGE"' | grep -v 'android:maxSdkVersion="32"' || true)
if [ -n "$storage" ]; then echo "READ_EXTERNAL_STORAGE phải có maxSdkVersion=\"32\" trong $variant:"; echo "$storage"; fail=1; fi

# Ghi bộ nhớ chỉ cho Android 8, 9, để lưu video vào Thư viện ảnh (ADR-E10 sửa 30/12/2026, TASK-044).
write=$(echo "$permissions" | grep 'android\.permission\.WRITE_EXTERNAL_STORAGE"' | grep -v 'android:maxSdkVersion="28"' || true)
if [ -n "$write" ]; then echo "WRITE_EXTERNAL_STORAGE phải có maxSdkVersion=\"28\" trong $variant:"; echo "$write"; fail=1; fi

# Vị trí chỉ lúc dùng app (AC-TK-10.3, ADR-AP-04): cấm hẳn, kể cả khi danh sách trên được nới.
background=$(grep -oE 'android\.permission\.(ACCESS_BACKGROUND_LOCATION|FOREGROUND_SERVICE_LOCATION)|com\.baseflow\.geolocator\.GeolocatorLocationService' "$manifest" | sort -u || true)
if [ -n "$background" ]; then echo "Vị trí nền bị cấm trong $variant:"; echo "$background"; fail=1; fi

if grep -qE '^  firebase_analytics:' pubspec.lock; then echo "Plugin cấm trong pubspec.lock: firebase_analytics"; fail=1; fi

if ! deps=$(cd android && ./gradlew -q :app:dependencies --configuration "${variant}RuntimeClasspath" 2>&1); then
  echo "$deps"; echo "Không lấy được cây phụ thuộc Android (kiểm JAVA_HOME: cần JDK 17 trở lên)."; exit 2
fi
banned=$(echo "$deps" | grep -oE '(com\.google\.firebase:firebase-analytics|com\.google\.android\.gms:play-services-(measurement|ads)|com\.facebook\.android:audience-network|com\.applovin|com\.unity3d\.ads)[^ ]*' | sort -u || true)
if [ -n "$banned" ]; then echo "Thư viện Android cấm trong $variant:"; echo "$banned"; fail=1; fi

[ "$fail" = 0 ] && echo "$variant: quyền và phụ thuộc đạt"
exit "$fail"
