# 29/12/2026 · Viết phiếu TASK-166: đổi chỗ ở của lịch đã lưu

Sang duyệt 29/12 nguyên văn: "duyệt phiếu TASK-166 và cả ba điểm, mở PR đi". Phiếu và sửa page spec RD-63 ở travel-spec PR #214. PR đã merge (Sang chốt "merge PR #214 rồi mở PR travel-connect đi"), ghim `specs` tại `7b7bf1a` (kèm PR travel-spec #211 của TASK-133).

- Ba điểm: đổi hai giá trị mong đợi cũ (Type B, §10.1); thêm hai câu chữ; tấm "Chỗ ở gợi ý" chọn được, thay chốt chỉ xem 24/12.
- Phát hiện: `ItinerarySaveDraft.undoOnto` bỏ mất `lodgingOptions`, nên Hoàn tác đổi chỗ ở sẽ không trả chỗ cũ; phiếu gồm việc sửa (FR-T166-2).
- `/task-review`: PASS (tự soát, chưa có người thứ hai).
- Dashboard: thêm J29; checklist F-29, RD-18.
