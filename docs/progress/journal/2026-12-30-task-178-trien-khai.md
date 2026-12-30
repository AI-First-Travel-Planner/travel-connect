# TASK-178 — xin quyền xem ảnh, lưới ảnh trong app (RD-36)

- Cỡ L (package, `AndroidManifest.xml`, quyền máy, Data safety), spec ghim `b3bde0d`. Nhánh xếp chồng lên `app/feat/task-177` (PR #259 chưa merge), đã gộp `main` `89e0f80d`.
- Làm: ghim `photo_manager` 3.13.0 (Apache-2.0), chỉ import ở `lib/core/media/photo_library.dart`; tấm giải thích, lưới ảnh `photo_grid_sheet.dart`; lõi thêm `uploadFile` nhận tệp đã chọn; `check-android.sh` gộp dòng trước khi quét, cho ba quyền ảnh, bắt buộc `maxSdkVersion="32"`.
- Dọn cache qua `PhotoCache`, đếm lượt đang làm sạch ở mức app chứ không theo màn: vừa bấm dừng rồi chọn ảnh khác thì lượt cũ xong trước không xoá mất tệp của lượt mới.
- Đọc quyền máy ảnh ngay trong lưới trước khi đóng tấm, cùng cách TASK-177, để chạm đúp không mở hai tấm.
