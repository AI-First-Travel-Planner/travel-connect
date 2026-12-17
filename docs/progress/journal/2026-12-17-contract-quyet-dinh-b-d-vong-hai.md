# 2026-12-17 · Contract nhóm B, D: quyết định vòng hai của Sang

Người chốt: Sang (chủ dự án), 17/12/2026, trả lời câu hỏi chốt tiếp sau nhóm E.
Luật treo: không có. Các quyết định nằm trong phạm vi bản nháp contract RD.

| Mã | Quyết định | Ảnh hưởng |
|---|---|---|
| CQ-D08 | **Chủ chuyến phải chuyển quyền trước khi rời; còn một mình thì xoá chuyến.** Khác bản nháp đầu (chỉ cho xoá chuyến) | `collab.md` §2.11 sửa lỗi `TRIP_OWNER_CANNOT_LEAVE`; thêm §2.18 `POST …/ownership-transfer`. PRD v0.8 chưa có yêu cầu chuyển quyền, RD chưa có màn chọn Chủ chuyến mới: cần thêm vào PRD và vẽ màn (rule 08) trước khi dựng. Câu mới CQ-D25 (thông báo đẩy cho người mới nhận quyền) |
| CQ-D02 | Xoá chuyến là xoá hẳn; ảnh xoá khỏi kho sau 7 ngày | `trip-manage.md` §2.3, `expense.md`, `media.md` |
| CQ-B05 | Hạn mức AI do quản trị đổi ở AD-08; app hiện "còn n lượt" | `plan.md` §2.1, §2.7; `assistant.md` |
| CQ-B01 | Điểm đến ngoài 6 nơi (`limited`) vẫn chọn được, AI lên ít phương án, app nhắc dữ liệu còn ít | `trip.md` §2.1, `plan.md` |

Chưa quyết, vẫn mở: OQ-25, OQ-27; CQ-B02 đến B04, B06, B07; CQ-C01 đến C12; CQ-D01, D03 đến D07, D09 đến D20, D22 đến D25; CQ-M04 đến M06; OQ-03 đến OQ-06, OQ-09, OQ-12 đến OQ-15, OQ-17, OQ-18, OQ-28, OQ-29.
