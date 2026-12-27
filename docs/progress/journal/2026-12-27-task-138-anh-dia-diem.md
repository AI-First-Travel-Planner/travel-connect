# 27/12/2026 · TASK-138: RD-06 ảnh địa điểm, ghi công ảnh, ba liên kết ngoài

## Lời chốt

1. Ghi nhận: Sang chốt "Duyệt url_launcher (Đề xuất)" cho câu hỏi làm ảnh địa điểm theo giấy phép CC → một phiếu cỡ L gồm ảnh thật, tác giả, giấy phép, mở được `licenseUrl`, `sourceUrl`. Treo hard rule #5 (`00-authority` §C). Xem mục "Dữ kiện mới": chờ chốt lại.
2. Ghi nhận: Sang chốt "Viết ở phiên này" → phiếu FRS viết bằng `/task-write` trong phiên này, lệch phân công model ở `CLAUDE.md` (Sol viết phiếu). `/task-review` vẫn bắt buộc PASS trước khi code.
3. Ghi nhận: Sang chốt "Dòng dưới ảnh + tấm (Đề xuất)" → ghi công ảnh là một dòng chữ dưới ảnh đang xem, "Ảnh: {tác giả} · {giấy phép} ›"; bấm cả dòng mở tấm "Thông tin ảnh" có dòng giấy phép (mở `licenseUrl`) và "Xem ảnh gốc" (mở `sourceUrl`). Page spec RD-06 ghi "bố cục chưa vẽ, CR-014"; treo rule 08 luật 1 cho phần này.
4. Ghi nhận: Sang chốt "Ảnh + ba liên kết" → TASK-138 làm luôn ba liên kết ẩn của B-23: nguồn bài giới thiệu (`introduction.sourceUrl`), "Xem trên trang nhà cung cấp" (`Place.providerUrl`), nút Chỉ đường mở Google Maps ngoài app.

## Căn cứ

- `place-api.md` v0.4 §3.1 `coverPhoto`, §3.5 `photos`, §3.7 `Photo`: app phải hiện `author`, `license` và mở được `licenseUrl`, `sourceUrl`. CASC-E-037 (v0.3 → v0.4, additive) chưa ACK ở app.
- OpenAPI staging đọc 27/12: `PhotoResponse {url, width, height, author, license, licenseUrl, sourceUrl}`, `PlaceResponse.coverPhoto`, `PlaceDetailResponse.photos`. Chưa xem được dữ liệu ảnh thật vì route cần token; `registry.md` ghi ảnh backend "TASK-115, chưa lên".
- Số phiếu: TASK-126 đến 137 đã giữ cho kế hoạch 6 màn (`2026-12-27-plan-6-man-rd.md`), nên lấy 138.
- `url_launcher` 6.3.3 (pub.dev, phát hành 02/10/2026, Flutter ≥ 3.41, nhóm Flutter). Chưa có trong `docs/tech-stack-deps.md`.

## Dữ kiện mới (27/12, sau lời chốt 1)

App đã mở đường dẫn ngoài không cần package: kênh `vn.travelconnect.app/legal` ở `lib/features/auth/presentation/auth_legal_documents.dart`, phía Android là `openLegalDocument` trong `android/app/src/main/kotlin/vn/travelconnect/app/MainActivity.kt` (chỉ nhận `https`, `ACTION_VIEW`, không có app thì trả `false`). Căn cứ của lời chốt 1 ("mở đường dẫn cần `url_launcher`", B-23, journal TASK-114) chưa tính tới kênh này, nên hỏi lại Sang.

## Review phiếu

- Phiếu: travel-spec nhánh `app/spec/task-138-rd-06-anh`, `afp-app/docs/specs/tasks/TASK-138.md`.
- Ghi nhận: Sang duyệt phiếu ("duyệt, commit rồi mở hai PR") → commit `spec(TASK-138)` kèm ACK CASC-E-037, mở PR travel-spec; mở PR travel-connect cho journal, dashboard, checklist. Chưa code; chờ PR spec merge rồi ghim submodule.
- `/task-review` 27/12, review độc lập chỉ đọc: vòng 1 NEEDS-FIX (dải ảnh lệch prototype chưa ghi lý do, icon dòng nhà cung cấp, hai ca test ảnh thiếu `runAsync`, URL ký có thể vào nhật ký gỡ lỗi, phạm vi B-06, dòng `Parallel`), đã sửa; vòng 2 PASS.

## Lời chốt (tiếp)

5. Ghi nhận: Sang chốt "Vẫn thêm url_launcher" sau khi biết có kênh `legal` → TASK-138 thêm `url_launcher` 6.3.3, mở mọi liên kết ngoài của RD-06 qua một seam ở `lib/core/links/`. Kênh `legal` của Auth, Cài đặt giữ nguyên; gộp hai cách mở link là việc dọn sau, không thuộc phiếu này. Treo hard rule #5 (§C): ghim version, thêm dòng `docs/tech-stack-deps.md`, license BSD-3-Clause, bảo trì nhóm Flutter (pub.dev, đọc 27/12).
