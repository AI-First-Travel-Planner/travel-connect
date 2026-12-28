# 28/12/2026 · TASK-156 triển khai: RD-62 tên theo nhịp đi, câu ngân sách khi ước tính chưa đủ

Nhánh `app/feat/task-156` từ `main` (`bad99d5`, spec `5565d31`). Quy trình cỡ M: test và mã gộp một commit `feat(`, test viết trước và thấy đỏ (mapper "Phương án 1" thay vì "Khám phá nhiều"; TC-T156-6 (a) đỏ khi bỏ thay đổi ở màn). Phần viết phiếu: `2026-12-28-nhip-di-cr-015.md`.

- `PlanOptionDto.pace` đọc bằng `_stringOrNull`: số, object coi như `null`. Mapper đổi tên theo `pace`, chữ ở `L10n` (ba tên nhịp, `optionsRankName`, `optionsWithinBudget`). Màn: "Phần đã tính nằm trong ngân sách" ở chỗ dòng vượt khi `isIncomplete` và không vượt.
- **Ghi nhận: Sang chốt 28/12 "Giữ nguyên câu cũ"** cho hộp thoại chọn: mã ghép "Chọn phương án này? “{tên}”?", PRD AC-AI-20.4 và design RD-62 ghi "Chọn “{tên}”?". Không sửa ở phiếu này; TC-T156-5 chỉ kiểm hộp thoại có “Khám phá nhiều”. Cần phiếu riêng để sửa câu (và `test/itinerary_flow_test.dart:518`). Không treo hard rule.
- TC-T156-9 nạp Roboto từ `FLUTTER_ROOT/bin/cache/artifacts/material_fonts`: phông ô vuông mặc định của test báo tên bị cắt dù máy thật không cắt.
- `build_runner` sinh lại cả các file `.g.dart`, `.freezed.dart` khác nhưng chỉ khác ký tự xuống dòng; commit chỉ gồm `plan_option_dto.*`.
- TC-T156-8 (staging) tự bỏ qua khi thiếu biến; chạy được khi B-30 đóng, với lượt tạo sau khi TASK-140 lên staging.
- Kiểm: `flutter analyze` sạch · `flutter test test/features/itinerary_options` từng file đều xanh (máy thiếu bộ nhớ, chạy cả thư mục một lúc thì máy ảo Dart chết) · `flutter test --concurrency=1`: +2788 ~56, All other tests passed (lần chạy kèm `--coverage` chết vì hết bộ nhớ ở test thứ 797, chưa đo coverage) · `flutter build apk --flavor dev --debug` qua khi tắt Kotlin incremental (`GRADLE_OPTS=-Dorg.gradle.project.kotlin.incremental=false`); bật thì lỗi "Could not close incremental caches" ở plugin, lỗi máy, không do mã.
- Review: APPROVE (bad99d5..bee67c2). Làm theo ghi chú: TC-T156-6(a) thêm kiểm câu ngân sách đứng trên dòng "Ước tính chưa đủ". Giữ: `_loadRoboto` dựa `FLUTTER_ROOT` (lệnh `flutter` luôn đặt biến này).
