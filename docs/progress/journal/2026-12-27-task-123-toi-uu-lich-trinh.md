# 27/12/2026 · TASK-123 phiếu RD-65 tối ưu lịch trình

- Việc: viết phiếu FRS cho màn RD-65 (tối ưu lịch trình) bằng `/task-write`. Phiếu đặt ở `travel-spec` nhánh `app/spec/task-123-toi-uu`.
- Số phiếu: TASK-121 và TASK-122 đã có phiên khác giữ (nhánh `app/spec/task-121-122-la-ca`), nên phiếu này lấy số 123.
- Cỡ L theo rule 11: phiếu chạm luồng lịch trình (ngưỡng coverage 85%), giống TASK-120.

## Căn cứ backend (staging 27/12)

- `/v3/api-docs` có `POST /api/app/v1/itinerary/trips/{tripId}/itinerary/optimizations` (`previewOptimization`). `OptimizationRequest.goal` chỉ nhận `less_travel_time`.
- Gọi route này khi không có token trả `401 AUTH_TOKEN_MISSING`, không phải 404, nên route có thật.
- `Activity` trong `ActivitiesUpdateRequest` có `isManuallyEdited`, và `ItineraryResponse` có `timezone`.
- Khớp `itinerary-api.md` v0.13 §2.10 và §3.12 (CR-010 phương án A). Staging chưa có bản nháp `docs/rd-spec/api-contracts/optimize.md` (ba mục tiêu, job `202`).

## Quyết định

Ghi nhận: Sang chốt 27/12/2026, trả lời bốn câu hỏi khi viết phiếu:

1. "Chỉ 'Sắp lại điểm dừng' — Đúng với việc backend làm: giữ mọi nơi, chỉ đổi thứ tự. Tấm vẫn giữ để sau thêm mục tiêu. Ẩn 'Gần hơn', 'Rẻ hơn' và tab 'Ít tiền đi lại', ghi handoff backend. Snackbar: 'Đã đổi lịch: sắp lại điểm dừng'." Kéo theo: "Nhờ AI tiết kiệm hơn" ở RD-64 vẫn ẩn (TASK-095 §11 A2).
2. "Ghi 'Tiền đi lại: chưa xác định' — Theo nguyên tắc hiện rõ dữ liệu thiếu (CLAUDE.md, rule 04). Câu này không khẳng định số tiền giảm."
3. "Bỏ ở phương án, thêm ở lịch đã lưu — Đúng design RD-63: chân lịch đã lưu có 'Tối ưu', ẩn khi không còn ngày phía trước hoặc lịch đang lệch. 'Lên lịch lại' ở lịch đã lưu vẫn ngoài phạm vi."
4. "Làm sau khi TASK-120 merge — Ghi phụ thuộc loại file, Parallel: no. Lúc code đỡ phải gộp, và dùng lại được đường Hoàn tác của TASK-120."

Luật bị treo: không treo luật nào. Phiếu vẫn đi đủ FRS, `/task-review`, chờ duyệt rồi mới commit `spec(TASK-123)` (rule 01 #1, rule 11 cỡ L).

## Handoff

- Phần UI đã có mà staging chưa có ("Gần hơn" có đổi quán, "Rẻ hơn", tiền đi lại nội thành) được ghi thêm vào `docs/progress/cr-drafts/HANDOFF-backend-lich-trinh-rd.md` mục E (E1 → E4), chờ Sang duyệt. BLOCKERS thêm dòng B-25. B-24 đã có phiên La Cà giữ.

## Review phiếu

- `/task-review` lần 1: NEEDS-FIX, 14 gap. Bốn gap nặng:
  - `timezone` lạ thì không áp dụng được.
  - `version` của Hoàn tác sau khi thử lại.
  - "Thử lại" không kiểm lại ngày.
  - Kho hoàn tác riêng, trùng với `PendingUndo` của TASK-120.
- Đã sửa cả 14 gap. Phiếu nay dùng lại `itineraryEditorProvider` (FR-T120-5), thêm `activity_detail_controller.dart` vào §12, thành 24/24 file.
- `/task-review` lần 2: **PASS**. Còn 4 điểm nhẹ R1 → R4 (truy vết, hạn của snackbar Hoàn tác, `version` của lần xem trước lại, ca không có Hoàn tác), đã sửa.
- Spec: travel-spec PR #165 (`spec(TASK-123)` `091e7fc`, nhánh `app/spec/task-123-toi-uu`). Merge xong thì ghim submodule `specs/` ở PR riêng.

## Duyệt

Ghi nhận: Sang duyệt phiếu 27/12/2026 với câu "duyệt, commit spec và mở PR cả hai". Quyết định chỉ trong hệ app, nên ghi ở journal, không ghi `DECISIONS.md`. Q1 → Q4 ở §11 B của phiếu làm theo đề xuất.

## Merge và ghim spec

- travel-spec PR #165 đã merge, commit `900138a`. travel-connect PR #134 (journal, handoff mục E, B-25) đã merge, commit `5abf92f`.
- Submodule `specs/` ghim `207e053` → `900138a`, chỉ thêm `spec(TASK-123)`.
- Bước tiếp theo: `/implement-task TASK-123`, sau khi TASK-120 merge.
