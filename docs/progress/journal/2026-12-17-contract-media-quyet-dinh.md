# 2026-12-17 · contract media.md · quyết định của Sang

Ghi nhận: Sang chốt ba câu hỏi của `docs/rd-spec/api-contracts/media.md` và việc kế tiếp. Treo: hard rule #5 (package nén ảnh), theo `00-authority` §C. Hard rule #6 **không** treo.

| Mã | Câu chốt (trả lời AskUserQuestion) | Hệ quả |
|---|---|---|
| CQ-M01 | "Tải thẳng lên Cloudinary, thêm ADR (Recommended)" | Giữ thiết kế tải thẳng. Cần ADR sửa ngoại lệ ở rule 09 (hiện chỉ bản đồ ADR-E05 và đăng nhập Google ADR-E06) trước khi Backend và app làm. Chưa có ADR |
| CQ-M02 | "Cả trên máy lẫn ở Cloudinary" | App bỏ GPS và EXIF trước khi tải; kho ảnh bỏ thêm một lần. Cần một package bỏ GPS trên máy: chưa chọn, nên chưa sửa `02-tech-stack.md`. Khi chọn phải ghim version, thêm một dòng vào rule 02, nêu license và tình trạng bảo trì |
| CQ-M03 | "Mọi loại trừ hoá đơn và ảnh gửi La Cà (Recommended)" | Kiểm nội dung ảnh bìa, kỷ niệm, check-in, đại diện |
| Việc kế | "Viết nhóm E (Recommended)" | Viết nhóm E (FR-KP-58 đến 78) khi Sang duyệt nhóm D và `media.md` |

Còn mở, giữ giá trị tạm: CQ-M04 (định dạng, cạnh dài 2.048 px), CQ-M05 (chữ ký 15 phút, ảnh chưa gắn xoá sau 24 giờ, kiểm quá 60 giây là lỗi), CQ-M06 (URL ký không hết hạn), OQ-12 (giới hạn tần suất).
