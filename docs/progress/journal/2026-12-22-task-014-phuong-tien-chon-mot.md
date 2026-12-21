# 2026-12-22 · TASK-014 · RD-73 phương tiện chọn một

## Quyết định

Ghi nhận: Sang chốt **đổi ô phương tiện của RD-73 Hồ sơ du lịch thành chọn một** để khớp `preferredTransport` (một giá trị `TransportMode`, `account-api.md` v1.2 §3.2). Không mở CR xin mảng. Không treo luật nào.

Câu chốt (chọn trong hộp hỏi): "Đổi UI thành chọn một (Recommended)".

## Bối cảnh

Màn hiện cho chọn nhiều phương tiện ở hai nhóm (liên tỉnh, nội thành) (`lib/core/models/travel_profile.dart`, `far`/`near` là `Set<int>`). Contract chỉ nhận một giá trị. Sở thích, phong cách, tuổi, ngân sách khớp 1-1 với enum `Interest`, `TravelStyle`.

## Việc khi viết TASK-014

- Đổi hành vi màn ⇒ sửa design page `rd-73-ho-so-du-lich.md` trước bằng commit `design(rd-73)` (rule 08).
- TASK-014 chưa có phiếu; chưa làm gì ở mã.
