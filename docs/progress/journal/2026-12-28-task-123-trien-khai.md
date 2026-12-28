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

## Review lần 1 (`a95df1e..c6a9581`): REQUEST CHANGES, đã sửa

- A1: snackbar "Thử lại" còn ở RD-63 sau khi rời RD-65, chạm vào thì lỗi. Rời RD-65 nay đóng snackbar và đọc lại lịch; `_apply` kiểm `mounted`.
- A2: đổi công tắc sau lần áp dụng chưa rõ vẫn gửi bản nháp cũ. `toggle` nay bỏ bản nháp chưa rõ; nếu lần trước đã vào thì lần gửi mới gặp `409` và đi §6 luật 8.
- A3: quay lại lúc đang lưu làm mất snackbar và Hoàn tác. Thêm `PopScope(canPop: !applying)`.
- B1: lịch đang giữ khác `baseVersion` (vd đọc lại sau `422`) thì xem trước lại, không dựng bản nháp.
- B2: Hoàn tác gặp `422` hiện câu của field.
- B3: thêm ca widget cho snackbar lỗi Hoàn tác ở RD-63 (TC-07 d, e).
- Mỗi chỗ có ca test tái hiện, thấy đỏ trước khi sửa. A3 đã kiểm thêm bằng cách tạm bỏ chặn: đỏ.
- Hai ca mới viết lượt này được sửa trước khi commit:
  - (d) kỳ vọng 2 `PUT` (áp dụng và một lần hoàn tác), đúng TC-07(d) "không gửi lần hai";
  - A3 chờ bằng `pump` vì nút có vòng quay.
- Để nguyên, đã ghi:
  - B4: Hoàn tác trả `null` khi đang lưu dở, giống TASK-120.
  - B5: ba hằng số cứng trong view (icon 16, cột nhãn 96, độ mờ 0.5); `app_dimens.dart` chưa có token cho các giá trị này, chưa đối chiếu MASTER.
  - B6: `itineraryToDto` không ghi `mismatch`; chỉ bản giả dùng.
  - B7: lối vào tính "hôm nay" lúc dựng RD-63; qua nửa đêm thì máy chủ trả `no_days_left`.
  - B8: journal triển khai là file mới, không sửa file 27/12 như §12 ghi.

## Review lần 2 (`c6a9581..6ef8f91`): REQUEST CHANGES, đã sửa

- A1, A3, B1, B2, B3 sửa đúng. Ghi nhận merge `origin/main` (TASK-124, 143, BUG-030): xung đột chỉ ở chú thích `isManuallyEdited` và dòng RD-65, RD-28 ở dashboard, checklist; gỡ J12 và J13 khỏi `JOBS`.
- Phát hiện 1 (Trung bình): cách sửa A2 lần 1 làm lần áp dụng chưa rõ đã vào bị báo "sửa ở thiết bị khác", mất Hoàn tác. Nay đổi công tắc chỉ bỏ việc gửi lại bản cũ; gặp `409` thì vẫn đối chiếu bản cũ bằng `isReflectedIn`, đúng thì đi §6 luật 9 (đã áp dụng, Hoàn tác khi `version = baseVersion + 1`). Ca A2 viết ở lần 1 chưa qua người duyệt, sửa expected theo §6 luật 9. Phiếu không nói riêng việc đổi công tắc sau lần chưa rõ: chọn theo luật 9; Sang chốt 28/12, xem mục cuối.
- Phát hiện 2: rời RD-65 đọc lại lịch theo việc controller còn bản nháp chưa rõ (`hasUnclear`), không theo snackbar còn hiện. Ca `(R2-2)`.
- Phát hiện 3: lần quay lại bị chặn không xoá tham chiếu snackbar nữa. Sửa một dòng, chưa có ca riêng (cần `save` trả `null` giữa chừng).
- Phát hiện 4: Hoàn tác `422` có câu field trống thì hiện câu chung. Ca `(R2-4)`.
- Phát hiện 5: phần sửa sau review (6ef8f91, f5b3faa) gộp test và code vào commit `feat(`, chưa tách `test(` riêng như hard rule #2 cho cỡ L. Ghi nhận, không phải tiền lệ; test vẫn viết trước và thấy đỏ.

## Review lần 3 (`d29bd9b..f5b3faa`): APPROVE

- Còn một ca Thấp, để nguyên: lần áp dụng đầu đã vào nhưng mất phản hồi, người dùng đổi sang tập ngày khác, lần gửi này cũng chưa rõ, rồi "Thử lại" gặp `409` ⇒ bản nháp đang giữ là bản mới, không khớp, báo "sửa ở thiết bị khác", không có Hoàn tác. Cần hỏng mạng hai lần liên tiếp; fixture chỉ có một ngày `changed` nên chưa có ca. Đã hỏi cùng câu xác nhận, Sang chốt 28/12, xem mục cuối.

## Quyết định 28/12 (PR #169)

- Câu chốt nguyên văn của Sang: "giữ cách theo luật 9, ghi vào journal".
- Ghi nhận: Sang chốt giữ cách theo §6 luật 9 → đổi công tắc sau một lần áp dụng chưa rõ, gặp `409` mà lịch đọc lại khớp bản nháp cũ thì coi là đã áp dụng theo bản cũ, có Hoàn tác khi `version = baseVersion + 1`. Ca hai lần hỏng mạng liên tiếp kèm đổi sang ngày khác giữ như hiện tại (báo "sửa ở thiết bị khác", không có Hoàn tác), đã nêu trong câu hỏi.
- Không treo luật nào: đây là chốt chỗ phiếu chưa nói riêng (`00-authority` §0). Không chạm hệ khác, không ghi `DECISIONS.md`.
- Phiên sau đừng sửa ngược `toggle` về xoá bản nháp chưa rõ, cũng đừng đổi ca A2 trong `itinerary_optimize_controller_test.dart`.
