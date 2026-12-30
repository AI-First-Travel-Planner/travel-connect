# 30/12/2026 · TASK-166: đổi chỗ ở của lịch đã lưu

- Cỡ L theo phiếu, `/task-review` PASS 30/12. Đổi chỗ ở từ tấm "Chỗ ở gợi ý" (RD-63) và từ RD-18 qua `PUT …/itinerary/activities` với `lodgingOptions` của đúng một điểm đến; báo kèm Hoàn tác 5 giây.
- `ItinerarySaveDraft.undoOnto` nay giữ `lodgingOptions`; bỏ dòng sửa này thì 4 ca đỏ (TC-T166-3, 5, 6).
- Tách phần gửi và báo của `_replace` thành `_saveSwap`, dùng chung cho thay nơi, đổi quán, đổi chỗ ở; đường cũ không đổi hành vi.
- Dòng "Đang chọn" ở RD-18 theo ảnh RD-18c: nền xanh nhạt, dấu tích, không có mũi tên.
- Test cũ đổi theo phiếu §10.1 (Sang duyệt 29/12): bỏ bước chạm chỗ ở khỏi TC-26; tấm chỗ ở ở TC-06 có nút "Chọn".
- Giới hạn đã biết: chọn chỗ ngoài danh sách khi đã có ba chỗ, rồi chỗ hạng ba bị máy chủ ẩn, thì Hoàn tác bị từ chối; app báo lỗi và đọc lại lịch.
- Còn lại: TC-T166-13 cần `STAGING_ID_TOKEN`, `STAGING_EDIT_TRIP_ID`; SP-16 ở `TEST_PLAN.md` thêm bước đổi chỗ ở bằng PR travel-spec. Chú thích ở `itinerary_mapper.dart:333` chưa nhắc đổi chỗ ở cũng gửi `lodgingOptions` (file ngoài §12, chờ chốt).
- Kiểm: `flutter analyze` sạch · `flutter test test/features/itinerary test/app/sign_out_test.dart test/core/l10n` 651 ca xanh · `flutter build apk --flavor dev --debug --android-project-arg kotlin.incremental=false` (pub cache khác ổ với dự án) và `check-android.sh devDebug` (JDK 21) đạt · `build.mjs --check` mã 0. Review: APPROVE ở `b36beee5`, bốn điểm nhỏ; sau đó thêm hai ca (số km về chỗ ở, dòng "Đang chọn" chữ 130%), chạy lại 120 ca của hai file sửa, `lib/` không đổi.
