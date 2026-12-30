# TASK-177 — xin quyền máy ảnh trước khi chụp (RD-36)

- Cỡ L (quyền máy, `AndroidManifest.xml`), phiếu PASS `/task-review` lượt hai, spec ghim `bd883f8`.
- Làm: khai `CAMERA` kèm hai `uses-feature` không bắt buộc; kênh `vn.travelconnect.app/camera_permission` đọc quyền; `media_permission_sheet.dart` giải thích trước hộp của Android; từ chối thì câu dưới ảnh và nút "Mở Cài đặt", cho quyền rồi quay lại thì câu tự mất.
- Đọc quyền ngay trong tấm "Ảnh đại diện" (tấm chưa đóng), nên chạm đúp không mở hai tấm và đóng tấm giữa chừng thì dừng.
- Dòng dưới ảnh đọc lại quyền cả khi được dựng lại, vì cuộn xa thì `ListView` gỡ dòng này và lỡ lúc app trở lại.
- Chưa làm: SP-41 trên máy thật (Android 8 và 15 hoặc 16), đối chiếu hình thật với mockup. Coverage chưa đo, `CI` đang tắt.
