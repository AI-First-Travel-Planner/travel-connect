# 14/12/2026 — foundation: CI/CD cho app

- Ghi nhận: **Sang chốt** "thiết lập repo theo specflow có cả CI/CD" → làm task `foundation` CI/CD theo ADR-E10 và rule 02. Treo: hard rule #1 (chưa có phiếu TASK, AC ghi dưới đây theo `00-authority` §A), #4 (cùng phiên với việc dọn repo, §C).

## AC (EARS)

1. Khi mở PR vào `main`, CI chạy `flutter analyze`, `flutter test --coverage`, build APK `dev` debug, soi manifest gộp và phụ thuộc cấm; bước nào lỗi thì PR đỏ.
2. Nếu manifest gộp có quyền ngoài `INTERNET`, `ACCESS_NETWORK_STATE` (và quyền nội bộ của thư viện), hoặc cây phụ thuộc có analytics hay quảng cáo, CI thất bại (ADR-E10 mục 4, ADR-E09).
3. Coverage dòng toàn hệ dưới 70% thì CI thất bại; luồng tạo chuyến đi và xoá tài khoản dưới 85% thì thất bại khi các thư mục đó đã có mã.
4. Build chọn được ba flavor `dev` / `staging` / `prod` bằng `--flavor`; `compileSdk` và `targetSdk` là 36, `minSdk` là 26 (rule 02).
5. Phiên bản Flutter ghim ở `.fvmrc`, CI đọc đúng tệp này.

## Chốt thêm

- Ghi nhận: **Sang chốt** tên gói `vn.travelconnect.app` (flavor thêm hậu tố `.dev`, `.staging`). ADR-E08 còn ghi tên gói là câu hỏi mở: cần cập nhật ở repo `travel-spec`. Chưa kiểm quyền sở hữu tên miền `travelconnect.vn`.
- Ghi nhận: **Sang chốt** CD "Để sau": PR này chỉ có CI. Việc còn lại khi làm CD: dự án Firebase staging/prod, keystore staging và upload, tài khoản Play Console (B-02).
