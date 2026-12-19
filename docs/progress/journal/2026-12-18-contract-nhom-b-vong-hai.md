# 2026-12-18 · Contract nhóm B: quyết định vòng hai của Sang

Người chốt: Sang (chủ dự án), 18/12/2026, trả lời câu hỏi chốt cho các câu nhóm B còn mở.
Luật treo: không có. Các quyết định nằm trong phạm vi bản nháp contract RD; phần chạm Backend cần CR.

| Mã | Quyết định | Ảnh hưởng |
|---|---|---|
| CQ-B02 | Câu kể và "kể thêm cho AI" tối đa 500 ký tự, có dòng nhắc đừng nhập thông tin cá nhân | `trip.md` §2.3, `plan.md` §2.1, §3.8, `assistant.md` |
| CQ-B03 | **Bắt buộc chọn ngày đi và số ngày** khi tạo chuyến từ câu kể (khác đề xuất: ngày mai, 3 ngày) | `trip.md` §2.3. PRD FR-AI-16 (chỉ bắt buộc câu kể) và AC-AI-16.1 cần sửa; RD-01 chưa có ô chọn ngày đi, cần vẽ lại |
| CQ-B04 | Chọn "Nhóm bạn" hoặc "Cả nhà" thì **bắt buộc hỏi số người cụ thể** (khác đề xuất: điền sẵn 4) | `trip.md` §2.3. Cách hiểu đang dùng: không chọn mục nào thì vẫn bỏ qua được, chi phí "tạm tính 1 người" như AC-AI-16.7 |
| CQ-B06 | Backend lưu phần sửa của phương án chưa chọn, qua nhóm endpoint riêng | `plan.md` §2.8 (mới), `PlanOption.version`. Cần CR |
| CQ-B07 | Chuyến không có ngân sách: **phương án hợp sở thích nhất đứng trước**, đo bằng tỷ lệ hoạt động khớp nhãn `interestTags`; không có dòng "Vượt ngân sách" | `plan.md` §2.4. Chuyến có ngân sách giữ quy tắc GĐ1 |
| OQ-17 | Phương án chờ chọn tự bỏ sau ngày đi của chuyến | `plan.md` §2.4, §3 Vòng đời. Backend cần việc dọn hằng ngày. PRD AC-AI-20.6, OQ-17 cần cập nhật |
| OQ-18 | Lý do báo phương án không bắt buộc; nhóm phát triển đọc từ cơ sở dữ liệu, không có màn quản trị | `plan.md` §2.5. PRD AC-AI-21.2, OQ-18 cần cập nhật |

## Sửa lỗi của vòng trước

- `spendingBudgetVnd` (CQ-D14) bị đặt nhầm vào body tạo chuyến từ câu kể (`trip.md` §2.3). Đã chuyển về sửa chuyến (`trip.md` §2.5) và ghi rõ là không làm bỏ phương án đang chờ.
- Bảng quyền ở `collab.md` §1.2 còn ghi Chủ chuyến rời bằng cách xoá chuyến. Đã sửa theo CQ-D08.

## Câu hỏi mới phát sinh

- CQ-B08: phương án của lượt lên lịch lại tạo trong lúc đang đi giữ tới lúc nào. Tạm: hết ngày về.
- CQ-B09: phương án chưa chọn có thêm, xoá ngày được không. Tạm: không, vì đổi ngày chuyến làm mọi phương án bị bỏ.
