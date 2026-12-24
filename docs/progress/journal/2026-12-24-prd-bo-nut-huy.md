# 2026-12-24 · Bỏ nút Huỷ lượt lên lịch khỏi đặc tả RD

Ghi nhận: Sang chốt "không" mở lại nút Huỷ lượt AI, rồi "sửa" các tài liệu còn ghi có huỷ. Giữ DX-03 (travel-spec `itinerary-api.md` v0.10 đã gỡ route). Không treo luật nào.

## Đã sửa trong `docs/rd-spec/`

- `PRD.md`: mô tả FR-AI-19, bỏ AC-AI-19.6 (giữ mã), bỏ bước "Đang chạy → Đã huỷ" ở vòng đời Lượt lên lịch.
- `USERFLOW.md`: bỏ hai cạnh RD-61d, 61e ở UF-03; R-03.5 ghi đã bỏ.
- `FEATURE-LIST.md`: F-19. `TECH-ARCHITECTURE.md`: bỏ "huỷ job" khỏi việc cần làm.
- `api-contracts/plan.md`: bỏ §2.3 (giữ số mục), `user_request`, `PLANNER_JOB_NOT_CANCELLABLE`; sửa tham chiếu ở `README.md`, `shared-trip.md`, `trip-manage.md`, `trip.md`.

## Không đổi

- Trạng thái `cancelled` với `trip_changed`: backend vẫn bỏ lượt khi đổi thông tin hoặc xoá chuyến.
- Prototype `spikes/design` vẫn còn khung huỷ (`man-61`), chỉ để tham khảo; không dựng.
