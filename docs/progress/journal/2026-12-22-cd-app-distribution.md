# 2026-12-22 · CD bản staging lên Firebase App Distribution

Cỡ S: một workflow mới + journal, không chạm contract, không thêm package vào app.

## Chốt

Ghi nhận: Sang chốt "làm sau setup ci/cd frontend khi merge sau đó release thì ra build tự up lên firebase app distribution", "có cách nào t không cần làm build thủ công không"; chọn Firebase CLI, versionCode = 100 + `github.run_number` → làm workflow `cd-staging.yml`, treo hard rule #1 (không phiếu, AC dưới đây theo `00-authority` §A).

Căn cứ: ADR-E10 mục 4, dòng "Merge `main`" (build staging → App Distribution) và mục 5, 6 (khoá staging riêng, versionCode do CI sinh).

## AC (EARS)

1. Khi có commit mới trên `main` (merge PR), CI build `flutter build apk --flavor staging --release` trỏ `config/staging.json` và tải APK lên App Distribution cho nhóm người thử đã cấu hình, không cần thao tác tay.
2. Khi đẩy tag `app-vX.Y.Z`, CI chạy cùng luồng với `versionName = X.Y.Z`; các trường hợp khác `versionName` lấy từ `pubspec.yaml`.
3. CI luôn đặt `versionCode = 100 + github.run_number`, lớn hơn mọi bản cài tay trước đó (+2, +3), nên máy thử cài đè được.
4. Nếu thiếu khoá ký staging hoặc APK ký bằng khoá debug thì CI dừng đỏ và không tải lên.
5. Nếu manifest gộp `stagingRelease` có quyền hoặc thư viện cấm (`scripts/ci/check-android.sh`) thì CI dừng đỏ và không tải lên.
6. Mỗi lần chạy lưu APK làm artifact CI và ghi version, SHA vào trang tóm tắt của lần chạy.

## Cần cấu hình trên GitHub (environment `staging`)

| Loại | Tên | Nội dung |
|---|---|---|
| secret | `STAGING_GOOGLE_SERVICES_JSON_BASE64` | `google-services.json` của dự án Firebase staging, base64 |
| secret | `STAGING_KEYSTORE_BASE64` | `staging.jks`, base64 |
| secret | `STAGING_KEYSTORE_PASSWORD`, `STAGING_KEY_ALIAS`, `STAGING_KEY_PASSWORD` | như `android/key.properties` trên máy phát hành |
| secret | `FIREBASE_SERVICE_ACCOUNT_JSON` | khoá service account chỉ có vai trò Firebase App Distribution Admin |
| variable | `FIREBASE_APP_ID_STAGING` | App ID Android của `vn.travelconnect.app.staging` (dạng `1:…:android:…`) |
| variable | `FIREBASE_TESTER_GROUPS` | alias nhóm người thử, cách nhau dấu phẩy |

## Sổ DEPLOYS

CI không ghi được `DEPLOYS.md` (không push thẳng `main`, hard rule #8). Mỗi lần chạy có trang tóm tắt trên GitHub Actions; bản nào gửi người thử ngoài đội thì vẫn ghi một dòng `DEPLOYS.md` qua PR.

## Kết quả

- Workflow: `.github/workflows/cd-staging.yml`. Chưa chạy thật trên GitHub, chờ cấu hình secret ở trên.
