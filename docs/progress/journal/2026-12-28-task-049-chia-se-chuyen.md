# 2026-12-28 · TASK-049 RD-14 Chia sẻ chuyến đi

Nhánh `app/feat/task-049` (worktree `tc-task-049`, tách từ `origin/main` cf2f2ea). Spec ghim `specs/` faced10; phiếu TASK-049 bản `c4124fd`. Quyết định trước đó: `2026-12-22-phieu-rd22-rd14.md`.

## `/task-review` vòng 3 (28/12)

Đối chiếu phiếu với mã `origin/main` cf2f2ea và `travel-backend` `origin/main` 0334072.

- Kết quả: **NEEDS-FIX** nhẹ. A–E, G–N đạt; F lệch: SP chia sẻ đề xuất ở §10 (A6) chưa có trong `TEST_PLAN.md`.
- Backend 0334072 khớp phiếu: ba endpoint (`TripShareController.java`), `TripShareRequest` (`level`, `showDates`, `showCost`, `caption` có cờ có mặt), `TripShareResponse` đủ 10 khoá, mã lỗi như §7. Chưa có route `/s/`, `WEB_BASE_URL` mặc định `http://localhost:8080` (`application.yaml:66`): Q1 vẫn đúng, cờ `SHARE_LEVELS_ENABLED` vẫn cần.
- `task-collision.sh` mặc định đọc `docs/specs/tasks` (không tồn tại ở repo này) nên báo rỗng; chạy lại với `TASKS_DIR=specs/afp-app/docs/specs/tasks`. Thêm TASK-021, TASK-022 so với bản ghi trong phiếu, cả hai đã vào main. Nhánh đang mở chạm file chung (chỉ thêm dòng): `tc-task-122`, `tc-task-124` (`app_vi.arb`), `tc-task-123` (`data_overrides.dart`, `strings.dart`).

Mã đổi từ 22/12, khác giả định của phiếu:
1. TASK-041 đã vào: `share_plus` 13.3.1 đã ghim, seam `lib/core/export/file_export_service.dart` có `FileExportService`, chưa có `TextShareService`; TASK-037 chưa vào. Đi nhánh "TASK-037 chưa vào" của §5: thêm `TextShareService` có `subject` vào file seam. Không sửa `pubspec.yaml`, `pubspec.lock`.
2. TASK-041 vào nhưng `_menu` của `trips_screen.dart` vẫn trả `bool?` (dòng 183). Phiếu này đổi sang enum như FR-T049-1, A7.
3. Bảng dependency đã chuyển sang `docs/tech-stack-deps.md` (rule 02), đã có dòng `share_plus`. Không sửa `.claude/rules/02-tech-stack.md`.
4. Rule 13 (27/12): cùng PR sửa `scripts/dashboard/data.mjs` và `docs/progress/CHECKLIST-TINH-NANG.md`.
5. Số dòng dẫn chiếu lệch (`trips_screen.dart:164` → 183, `data_overrides.dart:23` → 71): chỉ là tham chiếu.

## Quyết định

- Ghi nhận: Sang chốt **coi `/task-review` vòng 3 của TASK-049 là PASS, code luôn theo mã hiện tại; năm chỗ lệch trên xử lý lúc code; SP chia sẻ thêm vào `TEST_PLAN.md` bằng PR nhỏ ở travel-spec** → treo yêu cầu "`/task-review` PASS trước `/implement-task`" của rule 11 cho riêng phiếu này (`00-authority` §A). Câu chốt: "Chốt PASS, code luôn (Đề xuất)".
- §12 thực tế: 21 file mã (bỏ `pubspec.yaml`, `pubspec.lock`, `.claude/rules/02-tech-stack.md`), cộng `scripts/dashboard/data.mjs`, `docs/progress/CHECKLIST-TINH-NANG.md` và journal này.

## Triển khai

- Cỡ M: test và code gộp một commit `feat(TASK-049)` (rule 11 §B). Test viết trước, đã thấy đỏ (thiếu module, TC-11 chưa có override, TC-07 snackbar che nút) rồi mới code.
- Lệch phiếu có chủ ý:
  - Tấm mở bằng `showModalBottomSheet` + khung có `ScaffoldMessenger` riêng (khuôn `PostSheetFrame`), không dùng `showAppSheet`, để snackbar hiện trên tấm.
  - DTO không khai `linkToken`, vì app chỉ dùng `linkUrl` và field lạ được bỏ qua an toàn. Mã của feature không ghi log `linkUrl`; nhật ký gỡ lỗi dev/staging vẫn lộ, xem cuối file và B-33.
  - Câu giải thích chỉ hiện cho mức đang chọn, không gắn dưới từng nút.
  - Thêm một ca widget cho `TRIP_NOT_FOUND`: đóng tấm, báo, làm mới danh sách.
- Snackbar có "Hoàn tác" đặt `persist: false` như cả app. Mặc định Flutter 3.47 giữ mãi snackbar có action và che "Chép link" ở đáy tấm (TC-07 bắt được).
- Sự cố: `dart run build_runner build --build-filter=…` xoá rồi sinh lại 49 file `*.g.dart`/`*.freezed.dart` ngoài phiếu. Sau khi sinh lại, các file đó chỉ còn khác HEAD về xuống dòng (LF/CRLF) và định dạng. Lệnh khôi phục bị chặn trong phiên nên chúng vẫn nằm unstaged trong worktree, **không commit**.
- Kiểm (28/12):
  - `flutter analyze`: No issues found.
  - `flutter test --coverage`: 2813 đạt, 57 bỏ qua. `check-coverage.sh`: toàn hệ 93,5%, tạo chuyến 96,5%, hồ sơ và xoá tài khoản 94,7%.
  - `flutter build apk --flavor dev --debug`: đạt. Cần `JAVA_HOME` JDK 21 và `--android-project-arg=kotlin.incremental=false`, vì cache tăng dần của Kotlin lỗi khi pub cache và dự án nằm khác ổ. Không sửa Gradle.
  - `check-android.sh devDebug`: quyền và phụ thuộc đạt.
  - `build.mjs --check`: mã 0.
- Chưa làm:
  - TC-13 (staging) tự bỏ qua vì không truyền `STAGING_ID_TOKEN`.
  - Chưa thử tay bản dev/staging có cờ bật (tấm hiện đủ ba mức) và chưa xem `linkUrl` staging có trỏ localhost không (Q1). Thấy localhost thì ghi BLOCKERS.

## Review 57ab6ed: REQUEST CHANGES, đã sửa

Review 57ab6ed: REQUEST CHANGES, 1 major, 6 minor, 4 nit. Đã sửa:

- **Major:** gạt công tắc trong lúc đổi link thì công tắc đổi trên máy nhưng không có PUT. Sửa: các lần gạt trong lúc đổi mức hoặc đổi link được xếp hàng. Khi lượt ghi đó xong thì gửi vị trí cuối, và lần gạt nhận lỗi nếu có (lỗi 1, 4). Nếu đổi mức lỗi, lần gạt nhận chính lỗi đó.
- **Đọc lại lỗi sau `COMMUNITY_SHARE_PRIVATE`:** tấm hiện khối lỗi có Thử lại, không giữ dữ liệu cũ đang khoá (lỗi 2).
- **Key đổi link:** đổi mức thành công thì sinh key mới. Key được giữ khi `COMMON_IDEMPOTENCY_IN_PROGRESS`, 5xx hoặc mất mạng; lỗi khác thì sinh key mới (lỗi 3).
- **`TRIP_NOT_FOUND` khi gạt công tắc:** đóng cả hai tấm và làm mới RD-11 (lỗi 5).
- **Test thêm:** bấm Hoàn tác trên snackbar (lỗi 7); assert chặt hơn ở TC-06, TC-08 và TC-12 (nit 8).
- **Lỗi thật lộ ra khi siết TC-12:** cờ tắt mà mức đang chọn là link/public thì trước đây thiếu mô tả "Chưa mở ở bản này" (AC-11). Đã sửa.
- **Controller tự chặn mức link/public khi cờ tắt** (nit 9). Vì vậy controller test nay bật cờ ở `setUp`; ca "mặc định tắt" dùng container riêng. Chỉ đổi phần chuẩn bị, không đổi giá trị kỳ vọng.
- **Khoảng cách:** đổi 20 sang `AppSpace.s4 + AppSpace.s1` theo `post_sheets.dart`, giao diện không đổi (nit 10).
- **TC-13 staging:** trả chuyến thử về mức ban đầu sau khi chạy (nit 11).

Các ca mới đều đỏ trên mã của 57ab6ed rồi xanh sau khi sửa: 6 ca ở controller, 3 ca ở tấm.

Chưa sửa: lỗi 6. `debug_log_redactor.dart` chưa che `linkUrl` trong nhật ký gỡ lỗi của bản dev và staging; bản prod không có nhật ký này. File này nằm ngoài §12, cần một việc cỡ S riêng; theo dõi ở BLOCKERS B-33.

## Review 7b1ac04: REQUEST CHANGES, đã sửa (e008f71)

- Ca staging: teardown trả về mức ban đầu cả khi là Riêng tư; bỏ qua chuyến đang Công khai để không gỡ bài khỏi Khám phá.
- Thêm 2 ca controller: gạt khi đổi mức thành công thì lần gạt nhận `null` và PUT mang vị trí cuối; gạt khi đổi link gặp `COMMUNITY_SHARE_PRIVATE` thì lần gạt nhận đúng lỗi đó. Cả hai xanh ngay trên 7b1ac04 (mã đã đúng, chỉ thiếu test bảo vệ).
- Nit: dòng "Người xem thấy gì" khoá khi đang ghi, tránh lượt ghi trả 404 đóng nhầm tấm; ca widget mới đỏ trước, xanh sau. Sửa doc comment hàng đợi.
- Chưa sửa (nit): Completer xếp hàng không complete khi provider đã huỷ; công cụ link cũ còn hiện trong lúc đọc lại sau `COMMUNITY_SHARE_PRIVATE`.
- Gộp `origin/main` (4eec118) vào nhánh, ghim spec theo main `b741705`.
- Việc hoãn che `linkUrl`: BLOCKERS B-33.
