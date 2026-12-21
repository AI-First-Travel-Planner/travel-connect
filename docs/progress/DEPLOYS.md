# DEPLOYS — afp-app

> Ghi **trong lượt deploy** (ledger-first). Production cần gõ `CONFIRM PROD` (skill `deploy`).

| Ngày giờ | Môi trường | Version / SHA | Task / Bug | Người | Rollback về | Kết quả |
|---|---|---|---|---|---|---|
| 2026-12-20 22:00 | staging (Firebase App Distribution) | 1.0.0+2 · 0eeca24 + thay đổi chưa commit (nối backend staging, Firebase) | — | | APK staging+1 (versionCode 1, khoá debug) | Build xong, ký khoá staging (SHA-1 2d30f59a…, khớp Firebase). Chờ tải lên App Distribution |
