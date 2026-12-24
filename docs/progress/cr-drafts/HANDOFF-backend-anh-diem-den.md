# Handoff cho Backend · Ảnh điểm đến

> **Sang duyệt 25/12/2026, đã gửi: travel-backend issue #119.** Gửi: Backend TL (`travel-backend`). Ghi vết: `docs/progress/journal/2026-12-25-rd-61-thiet-ke-lai-man-cho.md`.
> Đối chiếu trên staging `/v3/api-docs` ngày 24/12/2026.

## Vì sao cần

Màn chờ AI (RD-61) bản mới lấy ảnh nơi đến làm phần chính. App chỉ đóng gói ảnh riêng cho chín nơi, trong khi điểm đến là mọi nơi ở Việt Nam. Trang chủ, so sánh phương án (RD-62) và lịch từng ngày (RD-63) cũng dùng ảnh điểm đến.

Staging hiện trả `DestinationResponse` gồm `id`, `code`, `name`, `timezone`, không có ảnh.

## Đề xuất

Thêm một field vào `DestinationResponse` (`GET /api/app/v1/trip/destinations`). Chỉ thêm, không phá client cũ.

| Field | Kiểu | Khi không có | Ghi chú |
|---|---|---|---|
| `photos` | `MediaRef[]` | Mảng rỗng | Tối đa 4, ảnh đại diện đứng đầu. `MediaRef` theo `docs/rd-spec/api-contracts/media.md`: `mediaId`, `url`, `thumbUrl`, `width`, `height` |

- Ảnh ngang tối thiểu 1200 px, cắt dọc được ở giữa.
- Cần Backend trả lời: ảnh điểm đến lấy từ nguồn nào. RD mới chốt ảnh địa điểm lấy từ bài check-in (CQ-E11).
- Cần chốt cách trả tên tác giả và giấy phép: ảnh CC BY, CC BY-SA phải ghi công, `MediaRef` chưa có field này.
- Ảnh địa điểm (`Place.photos`) là việc riêng, theo B-06.

## Khi chưa có

App dùng ảnh đóng gói sẵn; nơi không có ảnh thì hiện cảnh vẽ. RD-61 không chờ việc này.

## Việc contract

Thêm field vào contract là thay đổi ở travel-spec (`afp-ecosystem/api-contracts/`): tăng phiên bản, ghi changelog, `CASC-E`.
