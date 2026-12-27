# 28/12/2026 · TASK-123 triển khai RD-65 tối ưu lịch trình

Tiếp theo `2026-12-27-task-123-toi-uu-lich-trinh.md` (phiếu, duyệt, ghim spec).

- Việc: FR-T123-1 → 6. Gồm xem trước `POST …/optimizations`, màn RD-65 (tấm mục tiêu, đang tính, kết quả, tắt ngày, ba trạng thái rỗng, lỗi), áp dụng qua `save()`, Hoàn tác qua `itineraryEditorProvider`, nút "Tối ưu" ở chân lịch đã lưu. Gỡ nút "Tối ưu" tạm ở chân phương án.
- Test đỏ trước: `add7165`. Sau đó sửa ba chỗ hỏng cơ học của test, không đổi giá trị mong đợi nào:
  - thiếu import `itinerary_mapper.dart` cho `toJson`;
  - `pageBack()` tìm tooltip "Back" mà locale `vi` ghi "Quay lại", đổi sang chạm `BackButton`;
  - một import thừa.
- Lệch §12: thêm `test/support/optimization_fixture.dart`, dữ liệu mẫu dùng chung cho bốn file test.
- Công tắc dùng `Switch` theo §4 của phiếu và page spec ("công tắc"), không theo ô vuông trong export.
- Snackbar RD-65h có `Timer` tự đóng đúng lúc `expiresAt`, vì `duration` của Flutter chỉ đếm sau khi snackbar hiện xong. Thêm `ItineraryEditor.remaining(token)`.
- `422` hay 4xx khác khi áp dụng: báo câu của field hoặc của máy chủ, `reload()`, giữ RD-65, không tự xem trước lại.
- File sinh: chỉ giữ `itinerary_dto.freezed.dart`, `itinerary_dto.g.dart`; các file `build_runner` đổi kiểu xuống dòng đã trả lại.
- TASK-124 (chưa merge) cũng thêm `isManuallyEdited` vào `ItineraryActivity`, `ActivityDto`, `DraftActivity` và mapper. Khai báo giống hệt để dễ gộp.
- Kiểm:
  - `flutter analyze`: sạch.
  - `flutter test --coverage`: 2592 ca qua, 54 bỏ qua. `check-coverage.sh`: toàn hệ 93.4%, tạo chuyến 96.5%.
  - `flutter build apk --flavor dev --debug`: lần đầu hỏng ở cache Kotlin của `vietmap_flutter_gl`, chạy lại với `--android-project-arg=kotlin.incremental=false` thì qua.
  - `check-android.sh devDebug` (JDK 21): đạt.
  - `build.mjs --check`: mã 0, đã thêm TASK-143 mà phiên khác chưa đưa lên.
