# 2026-12-26 · TASK-031 triển khai (Vietmap)

- Cỡ L (thêm package, manifest, Gradle/R8). Phiếu ghim `travel-spec` `fc917de`, `/task-review` PASS lần 2.
- Ghi nhận: Sang chốt "Làm trước, K2 sau" → làm FR-T031-2 đến FR-T031-6 khi chưa có máy Android thật, treo thứ tự bước ở FR-T031-1. K2 và AC-22 (logcat bản release không có `apikey=`) phải chạy trên máy thật trước khi merge; không có máy thì PR giữ ở nháp.
- Nhánh `app/feat/task-031-vietmap` từ `origin/main`. Worktree `tc-task-031` (nhánh `app/feat/task-031`, Mapbox, chưa push) là bản cũ, không dùng.
- Probe: kiểu bản đồ trả 401/403 coi là `unavailable` (đúng chữ phiếu: chỉ ô 401/403 mới là `keyRejected`). Chưa gặp thực tế; ghi lại nếu K2 cho thấy khác.

## Kiểm
(điền sau khi chạy)
