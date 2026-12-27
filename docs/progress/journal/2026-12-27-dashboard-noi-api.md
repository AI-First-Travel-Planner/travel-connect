# 27/12/2026 · Checklist tính năng, trang tổng hợp và dashboard nối API

Ghi nhận: Sang chốt tại phiên "cho tôi 1 file checklist danh sách tính năng cần làm…", "làm 1 page tổng hợp lại toàn bộ FL, DS màn, tình trạng backend hiện tại", "làm như 1 dashboard website quản trị", "đưa vào repo, tự lấy route từ api-docs" → làm checklist, trang tổng hợp và bộ sinh dashboard trong `scripts/dashboard/`. Treo hard rule #1 theo `00-authority` §A (người quyết nêu miệng, không phiếu). Việc công cụ nội bộ, không chạm `lib/`, không thêm package (chỉ dùng Node có sẵn).

## AC (EARS)

1. Khi chạy `node scripts/dashboard/build.mjs`, bộ sinh lấy danh sách route từ `{API_BASE_URL}/v3/api-docs` trong `config/staging.json` và ghi `build/dashboard/noi-api.html`.
2. Nếu staging không trả lời, bộ sinh dùng bản lưu `build/dashboard/api-docs.json` và trang ghi rõ là bản lưu.
3. Bộ sinh đánh dấu route "Đã gọi" khi `lib/**/*_api.dart` có lời gọi `_client` tới đường dẫn đó cùng method. Route app gọi mà staging không có hiện "Staging chưa có".
4. Khi staging có route chưa có trong `data.mjs` `ROUTE_USE`, trang hiện nhãn "Chưa gắn màn" và bộ sinh in cảnh báo.
5. Mã F lấy từ `docs/progress/CHECKLIST-TINH-NANG.md`; sửa checklist rồi chạy lại là trang đổi theo.

## Kết quả kiểm

- `node --test scripts/dashboard/*.test.mjs`: 6/6 pass.
- Quét trên nhánh `app/feat/task-109` (có `feed_api.dart` chưa commit): 94 route staging, app gọi 41, chưa gọi 53, staging chưa có 1 (`POST …/itinerary/activities`, B-20). Khớp số đếm tay ở `docs/progress/TONG-HOP-NOI-API.md`.
- Quét trên `main` `d82a863`: app gọi 36. Hơn bản đếm tay 1 route vì `GET community/shared-trips/{id}` đã có code từ TASK-108 nhưng chưa gắn vào màn nào.
- Mở trang trên trình duyệt khổ 1440px: đủ 6 trang, bảng chi tiết, bộ lọc, ô tìm và giao diện sáng tối; không lỗi console.

## Tệp

- `docs/progress/CHECKLIST-TINH-NANG.md`: 76 mã F, 41 màn, đánh dấu đã làm.
- `docs/progress/TONG-HOP-NOI-API.md`: bản Markdown của trang tổng hợp (chụp 27/12).
- `scripts/dashboard/`: `build.mjs`, `lib.mjs`, `lib.test.mjs`, `data.mjs`, `template.html`, `README.md`.
