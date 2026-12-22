# 2026-12-22 · TASK-014 · RD-73 phương tiện chọn một

## Quyết định

Ghi nhận: Sang chốt **đổi ô phương tiện của RD-73 Hồ sơ du lịch thành chọn một** để khớp `preferredTransport` (một giá trị `TransportMode`, `account-api.md` v1.2 §3.2). Không mở CR xin mảng. Không treo luật nào.

Câu chốt (chọn trong hộp hỏi): "Đổi UI thành chọn một (Recommended)".

## Bối cảnh

Màn hiện cho chọn nhiều phương tiện ở hai nhóm (liên tỉnh, nội thành) (`lib/core/models/travel_profile.dart`, `far`/`near` là `Set<int>`). Contract chỉ nhận một giá trị. Sở thích, phong cách, tuổi, ngân sách khớp 1-1 với enum `Interest`, `TravelStyle`.

## Quyết định ngày 22/12 (lượt 2)

- Ghi nhận: Sang chốt **làm TASK-014 trong cùng phiên với TASK-016** → treo **hard rule #4** (`00-authority` §C). Giữ commit riêng, ledger riêng. Câu chốt: "ok làm TASK-014 phương tiện chọn một luôn".
- Ghi nhận: Sang chốt **Type B** cho test `phương tiện: chọn hai nhóm, gộp bỏ trùng, xoá từ tấm` (`test/profile_screen_test.dart`) → viết lại theo chọn một, treo **hard rule 3** cho đúng test này. Câu chốt: "Phán Type B, sửa test này (Recommended)".
- "Ô tô cá nhân" ở cả hai nhóm là một giá trị `private_car`: giữ hai nhóm, chọn ở nhóm nào cũng sáng cả hai chip. Câu chốt: "Giữ hai nhóm, sáng cả hai chip (Recommended)".
- Kiểm tuổi giữ 18–120 như màn hiện tại, chờ OQ-06 / CQ-AC-05. Câu chốt: "Giữ 18–120 như màn hiện tại (Recommended)".
- Model `TravelProfile` ở `core` không đổi: `trip_info_screen` (TASK-020) còn dùng `far`/`near` cho bản nháp từng chuyến. RD-73 dùng model riêng trong `profile`, đọc/lưu xong chép sang `AppState.profile` để RD-31 vẫn ghi "Theo hồ sơ".

## Đã làm

- `design(rd-73)` 0293095 và `spec(TASK-014)` fecb4ae ở `travel-spec` nhánh `app/spec/task-014` (tách từ `app/spec/task-016`); thêm SP-10. Ghim ở 0011604. Tự soát theo checklist `/task-review`: PASS (18 file, 5 FR, 2 endpoint, 1 màn).
- `test(TASK-014)` c85dbb3 đỏ trước (thiếu lớp).
- Code: `domain/travel_preferences.dart` (enum theo §3.3, hồ sơ bất biến, `toLegacy()` chép sang `AppState.profile`), `domain/travel_profile_repository.dart`, `data/` (DTO freezed không có `updatedAt`, `TravelProfileApi`, repository thật và giả), `state/travel_profile_controller.dart` (autoDispose), `profile_screen.dart` đọc/lưu qua controller với 4 trạng thái, lỗi 422 dưới đúng mục, tấm phương tiện chọn một. `data_overrides.dart` gắn repository thật cho bản dev và staging.
- `test/settings_screen_test.dart`: helper `_test` bọc thêm `_withProfile`, thêm repository giả hồ sơ du lịch; chỉ đổi phần dựng.
- Kết quả: `flutter analyze` sạch · toàn suite 556 xanh (11 bỏ qua, test staging) · coverage toàn hệ 91.2%, tạo chuyến 97.3%, hồ sơ và xoá tài khoản 93.6% · build debug và `check-android.sh devDebug` đạt.

## Review vòng 1: REQUEST CHANGES → sửa

- Chạm form trong lúc đang lưu bị mất khi lưu xong mà không báo ⇒ khoá form (`AbsorbPointer`) trong lúc lưu.
- Thêm test: bấm Lưu hai lần chỉ gửi một lần; Thử lại hiện đang tải. Hai hành vi này code đã đúng, chỉ thiếu test.
- Toàn suite xanh.

## Còn mở

- RD-31 chỉ thấy hồ sơ máy chủ khi RD-73 đã mở trong phiên (A2).
- Export RD-73c còn vẽ chọn nhiều (A4).
- Chưa chạy SP-10 trên máy thật với staging.
