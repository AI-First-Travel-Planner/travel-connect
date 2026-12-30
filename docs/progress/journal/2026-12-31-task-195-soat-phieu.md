# 31/12/2026 · TASK-195 soát phiếu, ghim spec (F-48, RD-10)

- `/task-review` ba lần (30 và 31/12): hai lần đầu NEEDS-FIX, lần 3 PASS ở bản `6718a9e`. Commit `23aee6f` sửa ba góp ý câu chữ sau đó, chưa soát lại. travel-spec PR #279 đã merge (`8e05b7f`), ghim `specs/` ở đây.
- Đổi chính trong phiếu: giữ link khi phiên bị đóng lúc chuyến chưa mở được; nhận link mới sau khi hệ thống tắt app ở nền; `BROWSABLE` cho `intent-filter`; ca thử bằng Chrome.
- Ghi nhận: Sang chốt "ok A5" (31/12): link giữ qua lần hết phiên thì mở cho tài khoản nào đăng nhập tiếp theo. Không treo luật nào.
- ESC-007 (travel-spec): giao ước `travelconnect://s/{linkToken}` và nơi nút tải dẫn tới chưa có trong `community-api.md` §3.12. Đi cùng B-42, travel-backend #188.
- `task-collision.sh` tìm sai thư mục phiếu khi chạy đúng lệnh trong skill nên ra kết quả rỗng; chạy đúng phải thêm `TASKS_DIR=specs/afp-app/docs/specs/tasks`. Chưa sửa script.
- Phiếu ở đúng trần 24 file, ~8h là sát. Thử app có bị mở thành hai bản (§11 A2) sớm trên máy thật.
