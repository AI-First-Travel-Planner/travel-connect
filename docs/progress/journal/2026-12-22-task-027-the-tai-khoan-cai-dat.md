# 2026-12-22 · TASK-027 · Thẻ tài khoản Cài đặt hiện tên thật

## Quyết định

- Ghi nhận: Sang chốt **viết phiếu và làm thẻ tài khoản RD-39 hiện tên thật** trong cùng phiên với TASK-016, TASK-014 → treo **hard rule #4** (`00-authority` §C). Giữ commit riêng, ledger riêng. Câu chốt: "ok làm phiếu thẻ tài khoản Cài đặt hiện tên thật".
- Ghi nhận: Sang chốt **lấy tên từ hồ sơ của Trang cá nhân** (`myProfileControllerProvider`, `GET /community/me/profile`). Không đọc lại `GET /account/me`. Câu chốt (chọn trong hộp hỏi): "Dùng hồ sơ của Trang cá nhân (Recommended)".

## Bối cảnh

- Thẻ đang hiện `AppState.me.name`, tên mẫu "Hoài An" (reviewer TASK-016 ghi chú 5).
- `Account.displayName` (account-api v1.2 §3.1) và `Profile.displayName` (community-api v0.1.3 §3.1, §2.1) là cùng một tên.
- Cài đặt chỉ mở từ Trang cá nhân (`me_screen.dart`), nên dùng chung bản hồ sơ đã tải; đổi tên ở RD-36 thì thẻ đổi ngay.
- Page RD-39 dòng "Tên hiển thị, ảnh đại diện" còn ghi "chưa có trong contract" (viết theo account-api v0.3) ⇒ sửa page bằng commit `design(rd-39)` trước.
- Mã phiếu TASK-027: 019–026 đã có phiếu hoặc nhánh của phiên khác.
