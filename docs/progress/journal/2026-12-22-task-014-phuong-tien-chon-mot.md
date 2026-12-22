# 2026-12-22 · TASK-014 · RD-73 phương tiện chọn một

## Quyết định

Ghi nhận: Sang chốt **đổi ô phương tiện của RD-73 Hồ sơ du lịch thành chọn một** để khớp `preferredTransport` (một giá trị `TransportMode`, `account-api.md` v1.2 §3.2). Không mở CR xin mảng. Không treo luật nào.

Câu chốt (chọn trong hộp hỏi): "Đổi UI thành chọn một (Recommended)".

## Bối cảnh

Màn hiện cho chọn nhiều phương tiện ở hai nhóm (liên tỉnh, nội thành) (`lib/core/models/travel_profile.dart`, `far`/`near` là `Set<int>`). Contract chỉ nhận một giá trị. Sở thích, phong cách, tuổi, ngân sách khớp 1-1 với enum `Interest`, `TravelStyle`.

## Quyết định ngày 22/12 (lượt 2)

- Ghi nhận: Sang chốt **làm TASK-014 trong cùng phiên với TASK-016** → treo **hard rule #4** (`00-authority` §C). Giữ commit riêng, ledger riêng. Câu chốt: "ok làm TASK-014 phương tiện chọn một luôn".
- Ghi nhận: Sang chốt **Type B** cho test `phương tiện: chọn hai nhóm, gộp bỏ trùng, xoá từ tấm` (`test/profile_screen_test.dart`) → viết lại theo chọn một, treo **hard rule 3** cho đúng test này. Câu chốt: "Phán Type B, sửa test này (Recommended)".
- "Ô tô cá nhân" ở cả hai nhóm là một giá trị `private_car`: giữ hai nhóm, chọn ở nhóm nào cũng sáng cả hai chip. Câu chốt: "Giữ hai nhóm, sáng cả hai chip (Recommended)".
- Kiểm tuổi giữ 18–120 như màn hiện tại, chờ OQ-06 / CQ-AC-05. Câu chốt: "Giữ 18–120 như màn hiện tại (Recommended)".
- Model `TravelProfile` ở `core` không đổi: `trip_info_screen` (TASK-020) còn dùng `far`/`near` cho bản nháp từng chuyến. RD-73 dùng model riêng trong `profile`, đọc/lưu xong chép sang `AppState.profile` để RD-31 vẫn ghi "Theo hồ sơ".

## Việc khi viết TASK-014

- Đổi hành vi màn ⇒ sửa design page `rd-73-ho-so-du-lich.md` trước bằng commit `design(rd-73)` (rule 08).
- TASK-014 chưa có phiếu; chưa làm gì ở mã.
