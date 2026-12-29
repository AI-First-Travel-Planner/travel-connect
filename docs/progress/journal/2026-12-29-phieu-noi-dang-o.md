# 2026-12-29 — Phiếu tab "nơi đang ở" ở RD-60: TASK-160, 161, 162 (CH-160-noi-dang-o)

## Bối cảnh

Yêu cầu: "ok viết phiếu cỡ L cho tab nơi đang ở". Việc này theo ADR-AP-04 (Accepted 28/12, journal `2026-12-28-rd-60-tab-noi-dang-o-gps.md`) và CR-018 (nháp, chờ Bình xem contract). Spec ghim ở `main` lúc viết phiếu: `461adf0`; sau đó ghim `49d136d` (travel-connect PR #199), nay ghim `b0a7bb6` (travel-spec PR #205, bản TASK-160, 161 đã PASS; bản này gồm cả travel-spec PR #202, #204 của afp-backend TASK-160: `itinerary-api.md` v0.18, CASC-E-042), rồi `8dfeeee` (travel-connect PR #202, BUG-036).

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

Sau khi mở PR spec:
- B-29: "thêm lại B-29"

Sau `/task-review` lượt ba (29/12, TASK-160, 161 đều NEEDS-FIX), hỏi thêm (ba câu đầu cho TASK-161):
- Tên tab đầu khi danh sách chuyến đang tải hoặc lỗi: `"Gần bạn" (Recommended)`.
- `openAppSettings()` trả `false` ở nút "Bật vị trí": `Snackbar như TASK-160 (Recommended)`.
- Đường kiểm thử chính cho F-61: `Thêm SP-30 vào TEST_PLAN (Recommended)`.
- Làm tiếp: `Sửa cả hai, mở PR, review lại (Recommended)`.

Ghi nhận: Sang chốt tab đầu tên "Gần bạn" lúc đang tải, lỗi; mở cài đặt không được thì hiện snackbar như TASK-160; thêm SP-30 vào TEST_PLAN; sửa TASK-160, 161 qua PR travel-spec rồi `/task-review` lượt bốn. Không treo luật nào.

Sau review lần một của PR #201 (bản ghim `b0a7bb6` kéo theo `itinerary-api.md` v0.18 và CASC-E-042 chưa có ACK của app), hỏi thêm:
- ACK CASC-E-042: `ACK, nhãn để sau (Recommended)`.
- Sửa PR #201: `Sửa hết, chạy reviewer lại (Recommended)`.

Ghi nhận: Sang chốt ACK CASC-E-042 phía afp-app (app đọc `isOverBudget`, `overBudgetVnd` như cũ, không sửa mã); nhãn "Tùy chọn, vượt …" để phiếu sau, ghi dashboard J27; sửa hết PR #201 rồi review lại. Không treo luật nào.

## Luật bị treo

- Hard rule #3, chỉ ở hai test kiểm công tắc nền: `test/privacy_delete_test.dart` ca "d: bật, tắt rồi bật lại vị trí" và `test/app/sign_out_test.dart` TC-03, các dòng `locationBackground`. Căn cứ là lời chốt gỡ công tắc ở trên (Type B do người quyết nói ra). TASK-160 §11 A2 ghi lại; giá trị kỳ vọng của `locationOn` giữ nguyên.
- Hard rule #3, ở test TASK-090 `test/features/explore/explore_screen_test.dart`: các ca khẳng định tab "Đà Nẵng" (dòng 107, 114, 125, 142, 198, 225, 353) và thứ tự bài nhánh `nearby` mẫu (dòng 147 và 196-202). Căn cứ: lời chốt bỏ "Đà Nẵng" cố định và dự phòng theo ADR-AP-04 mục 6 ở trên (TASK-161 §11 A2b).
- TASK-162 sẽ đổi kỳ vọng `UnsupportedFailure` của `remote_feed_repository_test.dart:117-122` (TC-T109-4) khi CR-018 ghim; ghi lúc đó (TASK-162 §11 A3b), chưa treo hôm nay.
- ADR-AP-04 dòng 3 (câu "trước đó không thêm mã vị trí cho RD-60"): sửa ở `docs/progress/cr-drafts/ADR-AP-04-vi-tri-thiet-bi.md` (PR này) và `architecture.md` §6 (PR spec). Hard rule #6 không treo: không đổi kiến trúc, chỉ đổi thứ tự phiếu.
- Rule 08 luật 1 cho trạng thái nút "Bật vị trí" đã treo từ 28/12. Design Δ 29/12 ở `rd-60-kham-pha.md`, `rd-47-quyen-rieng-tu.md` ghi chữ của phiếu, cùng PR spec.

## Đã làm

- travel-spec PR #203, đã merge (`49d136d`):
  - `afp-app/docs/specs/tasks/TASK-160.md`, `TASK-161.md`, `TASK-162.md` (`8a6e8b6`, `a3a5e97`, `fb63222`).
  - Design Δ 29/12: RD-60 thêm các trạng thái tab đầu khi chưa có vị trí; RD-47 bỏ công tắc nền và nhãn "Cả khi không mở", thêm phản hồi khi xin quyền (`3e52754`, `ece1925`).
  - `architecture.md` §6: TASK-160, 161 làm trước CR-018. `RELEASE-GOOGLE-PLAY.md`: khai vị trí từ bản có phiếu đầu tiên gửi toạ độ (TASK-162 hoặc TASK-035), TASK-160 chỉ xin quyền; bản có TASK-160, 161 chưa lên production trước TASK-162 hoặc 035 (`e0bcf08`).
- `/task-review` hai lượt (review độc lập):
  - Lượt một: TASK-160, 161 NEEDS-FIX, TASK-162 BLOCKED (contract chưa ghim, đúng dự kiến). Đã sửa: nối cờ bằng `LocationConsentSync`, thêm TC, §12 thêm file test bị ảnh hưởng, Type B test TASK-090, provider family theo `LocalTripSource`, chữ snackbar vào design RD-47, dòng Data safety.
  - Lượt hai (không ra PASS): TASK-160 còn số dòng design RD-47, TASK-161 còn dòng 147 ở Type B, `architecture.md` lặp chữ. Đã sửa; chỉ sửa chữ, chưa review lại (như dòng Trạng thái của hai phiếu). TASK-162 vẫn BLOCKED chỉ vì CR-018.
- travel-connect PR #199:
  - Ghim `specs/` `461adf0` → `49d136d`.
  - ADR-AP-04 dòng 3: phần RD-60 theo toạ độ chờ CR-018, TASK-160, 161 làm trước, production đợi TASK-162 hoặc 035.
  - `BLOCKERS.md`: thêm lại B-29 (Sang chốt "thêm lại B-29"; dòng bị mất khỏi bảng sau 28/12), chặn TASK-162.
  - Dashboard: J26 sang `ready`, ghi TASK-160, 161, 162 và ba route; dòng RD-60, RD-47 ở `SCREENS`; `WAIT` B-29 ghi chặn TASK-162. Checklist F-61, F-10.
- `/task-review` lượt ba đến lượt năm cho TASK-160, 161 (review độc lập), travel-spec PR #205:
  - Lượt ba (`49d136d`): cả hai NEEDS-FIX. TASK-160: bản giả `FakeLocationService` chưa tả, thiếu ca bấm hai lần, dòng Trạng thái ghi đạt điều kiện code. TASK-161: TC-T161-1 trái FR-T161-2, tên tab lúc tải/lỗi chưa định, chưa có SP cho F-61. Sửa ở `e85d2f5`, `65dbd98` sau ba lời chốt ở trên; thêm SP-30 vào `TEST_PLAN.md`.
  - Lượt bốn (`65dbd98`): TASK-160 PASS kèm hai câu làm rõ bản giả; TASK-161 NEEDS-FIX (ca bấm "Bật vị trí" nhiều lần, tên tab lúc mất mạng, coi như lỗi theo lời chốt "Gần bạn"; câu trích SP-30). Sửa ở `8c10375`, `83f76d9`.
  - Lượt năm (`83f76d9`, soát phần đổi): TASK-160 PASS, TASK-161 PASS. Dòng Trạng thái ghi kết quả ở `e6456ce`, `8dd94f4`.
  - PR #205 đã merge (`b0a7bb6`).
- travel-connect PR #201 (đã merge, `b55e761`): ghim `specs/` `49d136d` → `b0a7bb6`. Bản này gồm cả travel-spec PR #202, #204 (afp-backend TASK-160, khác TASK-160 của app: BRULE-ATP-52, `itinerary-api.md` v0.17 → v0.18 §3.8 `isOverBudget`, không đổi field; CASC-E-042). ACK CASC-E-042 phía afp-app ở travel-spec PR #209. PR #201 merge trước khi có bản sửa theo review, nên lời chốt ACK, các sửa journal và dòng dashboard J27 (nhãn phương án vượt ngân sách, RD-62, chưa có phiếu) vào `main` qua PR tiếp theo.

## Còn lại

1. PR #201 đã merge (`b55e761`); `main` nay ghim `8dfeeee`. TASK-160 `/implement-task`; xếp lượt với TASK-035 (`file`: seam vị trí, manifest, `check-android.sh`); TASK-161 chạy sau TASK-160 (`blocks`).
2. CR-018 ghim contract → sửa §5, §7 của TASK-162 theo bản ghim → chạy lại `/task-review` → đóng B-29 khi staging có hai route và TC-T162-7 đạt.
3. Sang merge travel-spec PR #209 (ACK CASC-E-042). Nhãn "Tùy chọn, vượt {overBudgetVnd}" ở RD-62: viết phiếu sau (dashboard J27).
