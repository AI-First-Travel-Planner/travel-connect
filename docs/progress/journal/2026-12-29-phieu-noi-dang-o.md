# 2026-12-29 — Phiếu tab "nơi đang ở" ở RD-60: TASK-160, 161, 162 (CH-160-noi-dang-o)

## Bối cảnh

Yêu cầu: "ok viết phiếu cỡ L cho tab nơi đang ở". Việc này theo ADR-AP-04 (Accepted 28/12, journal `2026-12-28-rd-60-tab-noi-dang-o-gps.md`) và CR-018 (nháp, chờ Bình xem contract). Spec ghim ở `main`: `461adf0`.

Bước 0 của `/task-write` cho thấy một phiếu sẽ vượt ngân sách (>24 file, nhiều hơn 3 endpoint nếu tính cả route chưa ghim, hai màn RD-47 và RD-60). Phương án tách được trình và Sang chọn.

## Lời chốt (Sang, 29/12/2026, nguyên văn lựa chọn)

- Cách tách: "Ba phiếu (Recommended)"
  - TASK-160 (1/3): nền vị trí (seam `geolocator`, `COARSE`, gỡ service plugin, `check-android.sh`, TC-49, nút "Cho phép vị trí" ở RD-47).
  - TASK-161 (2/3): tab đầu khi chưa có vị trí (nút "Bật vị trí", bảng tin `for_you&destinationId` theo chuyến đang đi, bỏ "Đà Nẵng" cố định).
  - TASK-162 (3/3): bảng tin theo toạ độ và tên nơi, chờ ghim contract CR-018.
- Công tắc "Báo trễ khi không mở ứng dụng": "Gộp vào TASK-160 (Recommended)". Gỡ công tắc và field `LaunchStore.locationBackground` trong TASK-160.
- Chọn thành phố khi không có vị trí: "Theo đề xuất ADR (Recommended)". Lấy chuyến đang đi bắt đầu sớm nhất. Trong chuyến đó lấy điểm đến của ngày hôm nay theo lịch, không có thì điểm đến `order = 1`. Không có chuyến đang đi thì hiện trạng thái rỗng có nút "Bật vị trí".

Ghi nhận: Sang chốt tách ba phiếu TASK-160, 161, 162 (CH-160-noi-dang-o), gộp gỡ công tắc báo trễ nền vào TASK-160, dự phòng theo đề xuất ADR-AP-04 mục 6.

Sau review lần một, hỏi thêm hai việc:
- ADR-AP-04 ghi "trước khi CR-018 ký không thêm mã vị trí cho RD-60": "Cho làm trước (Recommended)". TASK-160, 161 code trước, chỉ TASK-162 chờ CR-018.
- Phát hành: "Chờ 162 hoặc 035 (Recommended)". Bản có TASK-160, 161 lên dev, staging, closed testing; track production đợi tới khi có phiếu đọc toạ độ.

Ghi nhận: Sang chốt cho TASK-160, 161 làm trước CR-018, treo câu "trước đó không thêm mã vị trí cho RD-60" của ADR-AP-04; production đợi TASK-162 hoặc TASK-035.

## Luật bị treo

- Hard rule #3, chỉ ở hai test kiểm công tắc nền: `test/privacy_delete_test.dart` ca "d: bật, tắt rồi bật lại vị trí" và `test/app/sign_out_test.dart` TC-03, các dòng `locationBackground`. Căn cứ là lời chốt gỡ công tắc ở trên (Type B do người quyết nói ra). TASK-160 §11 A2 ghi lại; giá trị kỳ vọng của `locationOn` giữ nguyên.
- Hard rule #3, ở test TASK-090 `test/features/explore/explore_screen_test.dart`: các ca khẳng định tab "Đà Nẵng" (dòng 107, 114, 125, 142, 198, 225, 353) và thứ tự bài nhánh `nearby` mẫu (dòng 147 và 196-202). Căn cứ: lời chốt bỏ "Đà Nẵng" cố định và dự phòng theo ADR-AP-04 mục 6 ở trên (TASK-161 §11 A2b).
- TASK-162 sẽ đổi kỳ vọng `UnsupportedFailure` của `remote_feed_repository_test.dart:117-122` (TC-T109-4) khi CR-018 ghim; ghi lúc đó (TASK-162 §11 A3b), chưa treo hôm nay.
- ADR-AP-04 dòng 3 (câu "trước đó không thêm mã vị trí cho RD-60"): sửa ở `docs/progress/cr-drafts/ADR-AP-04-vi-tri-thiet-bi.md` (PR này) và `architecture.md` §6 (PR spec). Hard rule #6 không treo: không đổi kiến trúc, chỉ đổi thứ tự phiếu.
- Rule 08 luật 1 cho trạng thái nút "Bật vị trí" đã treo từ 28/12. Design Δ 29/12 ở `rd-60-kham-pha.md`, `rd-47-quyen-rieng-tu.md` ghi chữ của phiếu, cùng PR spec.

## Đã làm

- travel-spec, nhánh `app/spec/task-160-162-noi-dang-o`:
  - `afp-app/docs/specs/tasks/TASK-160.md`, `TASK-161.md`, `TASK-162.md`.
  - Design Δ 29/12: RD-60 thêm các trạng thái tab đầu khi chưa có vị trí; RD-47 bỏ công tắc nền và nhãn "Cả khi không mở".
  - `RELEASE-GOOGLE-PLAY.md`: dòng Data safety ghi khai vị trí từ bản có phiếu đầu tiên gửi toạ độ (TASK-162 hoặc TASK-035); TASK-160 chỉ xin quyền.
- Dashboard: J26 tách thành ba phiếu (`scripts/dashboard/data.mjs`).

## Ghi chú

- B-29 (Backend `tab=nearby`, tên nơi) đang có ở dashboard `WAIT` và journal 28/12 nhưng không còn dòng trong `BLOCKERS.md`. Sang chốt 29/12 "thêm lại B-29": đã thêm lại, ghi chặn TASK-162.
- TASK-162 chưa đủ điều kiện `/implement-task` tới khi CR-018 ghim contract. Khi ghim: sửa §5, §7, chạy lại `/task-review`.

## Còn lại

1. `/task-review` lần một (review độc lập): TASK-160, 161 NEEDS-FIX, TASK-162 BLOCKED (contract chưa ghim, đúng dự kiến). Đã sửa theo review: nối cờ bằng `LocationConsentSync`, thêm TC, §12 thêm file test bị ảnh hưởng, Type B test TASK-090, provider family theo `LocalTripSource`, chữ snackbar vào design RD-47, dòng Data safety. Sang đã quyết hai việc ở mục Lời chốt. `/task-review` lần hai: sửa số dòng design RD-47 ở TASK-160, thêm dòng 147 vào Type B của TASK-161, bỏ chữ lặp ở `architecture.md`. Kết quả: TASK-160, 161 PASS; TASK-162 BLOCKED chỉ vì CR-018 chưa ghim.
2. Sang chốt "ok commit, push và mở PR travel-spec, thêm lại B-29": travel-spec PR #203 (`3e52754`, `ece1925`, `e0bcf08`, `8a6e8b6`, `a3a5e97`, `fb63222`).
3. Sau khi PR spec merge: ghim `specs/` ở travel-connect.
