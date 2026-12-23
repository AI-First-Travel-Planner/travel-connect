# 2026-12-22 · CD bản staging lên Firebase App Distribution

Cỡ L theo rule 11 (ký app, flavor): một workflow mới + journal, không chạm contract, không thêm package vào app. Sang chốt bỏ phiếu, treo hard rule #1 (mục Chốt).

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

## Vòng 2 · sửa theo review PR 54 (23/12)

Ghi nhận: Sang chốt 23/12 sửa theo review, chọn kiểm ref ngay trong workflow (không dùng giới hạn nhánh của environment) → sửa `cd-staging.yml`. Không treo thêm luật.

- Bước "Chỉ phát hành từ main" đứng ngay sau checkout, trước mọi bước đọc secret: `refs/heads/main` thì chạy; tag `app-v*` chỉ chạy khi commit đã nằm trong `origin/main` (`git merge-base --is-ancestor`, checkout `fetch-depth: 0`); ref khác (kể cả chạy tay trên nhánh khác) dừng.
- Chạy `flutter analyze` và `flutter test` trước khi đọc secret và build.
- Tên phiên bản (từ tag hoặc `pubspec.yaml`) phải khớp `^[0-9]+\.[0-9]+\.[0-9]+$`; các bước sau đọc qua `env:` thay vì chèn `${{ }}` vào lệnh.
- Cỡ sửa thành L (dòng 3).
- Lưu ý: versionCode = 100 + `run_number`, mà `run_number` tính riêng cho từng workflow. Đổi tên tệp `cd-staging.yml` sẽ làm số này đếm lại từ đầu, versionCode có thể thấp hơn bản đã phát; đổi tên thì phải nâng hằng số 100.
- Đã chạy thử trên máy: đoạn kiểm phiên bản nhận `1.0.0`, chặn `1.2`, `1.0.0$(id)`, `1.0.0;ls`; đoạn kiểm ref nhận main và tag trên commit của main, chặn nhánh khác và tag trên commit chưa vào main. YAML đọc được bằng gói `yaml` 3.1.4. Workflow chưa chạy thật trên GitHub.
